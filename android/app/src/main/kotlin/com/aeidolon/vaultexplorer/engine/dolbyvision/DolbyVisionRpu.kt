package com.aeidolon.vaultexplorer.engine.dolbyvision

import java.nio.ByteBuffer
import kotlin.math.max
import kotlin.math.min

/**
 * The parts of one Dolby Vision RPU (the per-frame metadata NAL unit) needed
 * to turn a profile 5 picture back into normal colours. Arrays are laid out
 * the way the fragment shader in [DolbyVisionSurfaceBridge] declares them.
 *
 * Bitstream layout follows FFmpeg's libavcodec/dovi_rpudec.c; the maths that
 * consumes it follows libplacebo.
 */
class DolbyVisionRpu(
    /** First and last reshaping pivot of each of the three components. */
    val pivotLo: FloatArray,
    val pivotHi: FloatArray,
    /** 8 per component: the inner pivots, padded with an unreachable value. */
    val pivots: FloatArray,
    /** 8 pieces x vec4 per component. Polynomial: (c0, c1, c2, 0). MMR: (constant, 0, 0, order). */
    val coeffs: FloatArray,
    /** 8 pieces x 3 orders x 8 floats per component. */
    val mmr: FloatArray,
    /** Row-major 3x3, applied to (reshaped signal - [yccOffset]). */
    val yccToRgb: FloatArray,
    val yccOffset: FloatArray,
    /** Row-major 3x3, linear LMS to linear BT.2020 RGB. */
    val lmsToRgb: FloatArray,
    /** Brightest value of the current shot, PQ encoded, 0..1. */
    val peakPq: Float,
) {
    companion object {
        private const val NAL_RPU_BYTE0 = 0x7C // nal_unit_type 62
        private const val NAL_RPU_BYTE1 = 0x01
        private const val RPU_PREFIX = 25
        private const val PQ_203_NITS = 0.5806f
        private const val PQ_1000_NITS = 0.7518f
        private const val NO_PIVOT = 1e9f

        /** Inverse of the BT.2020 to Hunt-Pointer-Estevez LMS matrix Dolby Vision uses. */
        private val HPE_LMS_TO_BT2020 = floatArrayOf(
            3.06441879f, -2.16597676f, 0.10155818f,
            -0.65612108f, 1.78554118f, -0.12943749f,
            0.01736321f, -0.04725154f, 1.03004253f,
        )

        /** The standard profile 5 (IPT-PQ-c2) constants, used until a frame's own RPU is read. */
        val DEFAULT: DolbyVisionRpu by lazy {
            val coeffs = FloatArray(96)
            for (piece in 0 until 24) coeffs[piece * 4 + 1] = 1f
            DolbyVisionRpu(
                pivotLo = FloatArray(3),
                pivotHi = floatArrayOf(1f, 1f, 1f),
                pivots = FloatArray(24) { NO_PIVOT },
                coeffs = coeffs,
                mmr = FloatArray(576),
                yccToRgb = intArrayOf(8192, 799, 1681, 8192, -933, 1091, 8192, 267, -5545)
                    .let { m -> FloatArray(9) { m[it] / 8192f } },
                yccOffset = floatArrayOf(0f, 0.5f, 0.5f),
                lmsToRgb = multiply(
                    HPE_LMS_TO_BT2020,
                    intArrayOf(17081, -349, -349, -349, 17081, -349, -349, -349, 17081)
                        .let { m -> FloatArray(9) { m[it] / 16384f } },
                ),
                peakPq = PQ_1000_NITS,
            )
        }

        /**
         * Reads the RPU of one Annex B access unit, or null when it has none or
         * uses a feature that profile 5 streams do not. [data] is only read
         * with absolute gets, so its position is left alone.
         */
        fun fromAccessUnit(data: ByteBuffer): DolbyVisionRpu? {
            val payload = rpuPayload(data) ?: return null
            return try {
                parse(payload)
            } catch (_: IndexOutOfBoundsException) {
                null // truncated or damaged
            }
        }

        /** The RPU NAL's payload with the emulation prevention bytes removed. */
        private fun rpuPayload(data: ByteBuffer): ByteArray? {
            val begin = data.position()
            val end = data.limit()
            // The RPU is normally the last NAL unit, so search from the back.
            var start = -1
            var i = end - 5
            while (i >= begin) {
                if (data.get(i + 3).toInt() == NAL_RPU_BYTE0 && data.get(i + 2).toInt() == 1 &&
                    data.get(i + 4).toInt() == NAL_RPU_BYTE1 &&
                    data.get(i).toInt() == 0 && data.get(i + 1).toInt() == 0
                ) {
                    start = i + 5
                    break
                }
                i--
            }
            if (start < 0) return null

            val out = ByteArray(end - start)
            var n = 0
            var zeros = 0
            for (p in start until end) {
                val b = data.get(p)
                if (zeros >= 2 && b.toInt() == 1) { // next start code
                    n -= zeros
                    break
                }
                if (zeros >= 2 && b.toInt() == 3) { // emulation prevention
                    zeros = 0
                    continue
                }
                zeros = if (b.toInt() == 0) zeros + 1 else 0
                out[n++] = b
            }
            while (n > 0 && out[n - 1].toInt() == 0) n--
            return out.copyOf(n)
        }

        private fun parse(bytes: ByteArray): DolbyVisionRpu? {
            val r = BitReader(bytes)
            if (r.bits(8) != RPU_PREFIX.toLong()) return null
            if (r.bits(6) != 2L) return null // rpu_type
            val rpuFormat = r.bits(11).toInt()
            r.bits(8) // vdr_rpu_profile, vdr_rpu_level
            if (!r.flag()) return null // vdr_seq_info_present
            r.flag() // chroma_resampling_explicit_filter_flag
            val floatCoeffs = r.bits(2) == 1L
            val log2Denom = if (floatCoeffs) 32 else r.ue().toInt()
            if (log2Denom !in 13..32) return null
            r.bits(3) // vdr_rpu_normalized_idc, bl_video_full_range_flag
            if (rpuFormat and 0x700 != 0) return null
            val blBits = r.ue().toInt() + 8
            val elBits = (r.ue().toInt() and 0xFF) + 8
            r.ue() // vdr_bit_depth
            r.flag() // spatial_resampling_filter_flag
            val dmCompression = r.bits(3).toInt()
            r.flag() // el_spatial_resampling_filter_flag
            val disableResidual = r.flag()
            val hasDm = r.flag()
            // Both only exist in compressed metadata, which profile 5 does not use.
            if (r.flag() || dmCompression != 0) return null // use_prev_vdr_rpu
            if (blBits > 16 || elBits > 16) return null

            fun coefficient(signed: Boolean): Float {
                if (floatCoeffs) return java.lang.Float.intBitsToFloat(r.bits(32).toInt())
                val integer = if (signed) r.se() else r.ue()
                return (integer + r.bits(log2Denom).toDouble() / (1L shl log2Denom)).toFloat()
            }

            r.ue() // vdr_rpu_id
            r.ue() // mapping_color_space
            r.ue() // mapping_chroma_format_idc

            val pivotLo = FloatArray(3)
            val pivotHi = FloatArray(3)
            val pivots = FloatArray(24) { NO_PIVOT }
            val pieces = IntArray(3)
            val scale = 1f / (1 shl blBits)
            for (c in 0 until 3) {
                val count = r.ue().toInt() + 2
                if (count > 9) return null
                var pivot = 0L
                for (i in 0 until count) {
                    pivot += r.bits(blBits)
                    val value = pivot * scale
                    if (i == 0) pivotLo[c] = value
                    if (i == count - 1) pivotHi[c] = value
                    if (i in 1 until count - 1) pivots[c * 8 + i - 1] = value
                }
                pieces[c] = count - 1
            }

            val useNlq = !disableResidual
            if (useNlq) r.bits(3 + 2 * blBits)
            r.ue() // num_x_partitions
            r.ue() // num_y_partitions

            val coeffs = FloatArray(96)
            val mmr = FloatArray(576)
            for (c in 0 until 3) {
                for (piece in 0 until pieces[c]) {
                    val at = (c * 8 + piece) * 4
                    when (r.ue()) {
                        0L -> { // polynomial
                            val order = r.ue().toInt() + 1
                            if (order > 2) return null
                            if (order == 1 && r.flag()) return null // linear interpolation
                            for (k in 0..order) coeffs[at + k] = coefficient(signed = true)
                        }
                        1L -> { // multivariate multiple regression
                            val order = r.bits(2).toInt() + 1
                            if (order > 3) return null
                            coeffs[at] = coefficient(signed = true)
                            coeffs[at + 3] = order.toFloat()
                            for (j in 0 until order) {
                                val base = ((c * 8 + piece) * 3 + j) * 8
                                // Seven weights as two vec4s: (0,1,2,-) and (3,4,5,6).
                                for (k in 0 until 7) {
                                    mmr[base + if (k < 3) k else k + 1] = coefficient(signed = true)
                                }
                            }
                        }
                        else -> return null
                    }
                }
            }
            if (useNlq) {
                for (c in 0 until 3) {
                    r.bits(elBits)
                    repeat(3) { coefficient(signed = false) }
                }
            }

            if (!hasDm) return null
            r.ue() // affected_dm_metadata_id
            r.ue() // current_dm_metadata_id
            r.ue() // scene_refresh_flag
            val yccToRgb = FloatArray(9) { r.signed16() / 8192f }
            val yccOffset = FloatArray(3) { (r.bits(32) / (1L shl 28).toDouble()).toFloat() }
            val rgbToLms = FloatArray(9) { r.signed16() / 16384f }
            r.bits(16 + 16 + 16 + 16) // signal_eotf and its first parameters
            r.bits(16) // rest of signal_eotf_param2
            r.bits(5 + 2 + 2 + 2) // bit depth, colour space, chroma format, range
            r.bits(12) // source_min_pq
            val sourceMax = r.bits(12) / 4095f
            r.bits(10) // source_diagonal

            var peak = sourceMax
            val blocks = r.ue().toInt()
            r.alignToByte()
            for (b in 0 until min(blocks, 254)) {
                val length = r.ue().toInt()
                val level = r.bits(8).toInt()
                val next = r.position + length * 8
                if (level == 1) {
                    r.bits(12) // min_pq
                    peak = r.bits(12) / 4095f
                }
                r.position = next
            }

            return DolbyVisionRpu(
                pivotLo, pivotHi, pivots, coeffs, mmr,
                yccToRgb, yccOffset,
                lmsToRgb = multiply(HPE_LMS_TO_BT2020, rgbToLms),
                peakPq = max(PQ_203_NITS, min(peak, max(sourceMax, PQ_203_NITS))),
            )
        }

        private fun multiply(a: FloatArray, b: FloatArray) = FloatArray(9) { i ->
            val row = i / 3
            val col = i % 3
            a[row * 3] * b[col] + a[row * 3 + 1] * b[3 + col] + a[row * 3 + 2] * b[6 + col]
        }
    }

    private class BitReader(private val bytes: ByteArray) {
        var position = 0

        fun flag(): Boolean {
            val bit = (bytes[position ushr 3].toInt() shr (7 - (position and 7))) and 1
            position++
            return bit == 1
        }

        /** Up to 64 bits, most significant first. */
        fun bits(count: Int): Long {
            var value = 0L
            repeat(count) { value = (value shl 1) or if (flag()) 1L else 0L }
            return value
        }

        fun signed16(): Int = bits(16).toShort().toInt()

        /** Unsigned Exp-Golomb. */
        fun ue(): Long {
            var zeros = 0
            while (!flag()) {
                if (++zeros > 32) throw IndexOutOfBoundsException("bad Exp-Golomb code")
            }
            return (1L shl zeros) - 1 + bits(zeros)
        }

        /** Signed Exp-Golomb. */
        fun se(): Long {
            val k = ue()
            return if (k and 1L == 1L) (k + 1) / 2 else -(k / 2)
        }

        fun alignToByte() {
            position = (position + 7) and 7.inv()
        }
    }
}
