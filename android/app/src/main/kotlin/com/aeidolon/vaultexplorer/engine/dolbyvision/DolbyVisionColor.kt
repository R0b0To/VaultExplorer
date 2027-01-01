package com.aeidolon.vaultexplorer.engine.dolbyvision

import kotlin.math.exp
import kotlin.math.max
import kotlin.math.min
import kotlin.math.pow

/**
 * The conversion in [DolbyVisionSurfaceBridge]'s fragment shader, on the CPU,
 * for thumbnails and seek previews where one small frame is wanted as a bitmap.
 * Keep the two in step.
 *
 * One instance per RPU; not thread safe.
 */
internal class DolbyVisionColor(private val rpu: DolbyVisionRpu) {
    private val shaped = FloatArray(3)
    private val signal = FloatArray(3)
    private val terms = FloatArray(7)
    private val power = FloatArray(7)

    /** The opaque ARGB colour of one pixel, given its raw samples scaled to 0..1. */
    fun argb(y: Float, cb: Float, cr: Float): Int {
        signal[0] = y.coerceIn(rpu.pivotLo[0], rpu.pivotHi[0])
        signal[1] = cb.coerceIn(rpu.pivotLo[1], rpu.pivotHi[1])
        signal[2] = cr.coerceIn(rpu.pivotLo[2], rpu.pivotHi[2])
        for (c in 0 until 3) shaped[c] = reshape(c) - rpu.yccOffset[c]

        val m = rpu.yccToRgb
        val l = pqToLinear(m[0] * shaped[0] + m[1] * shaped[1] + m[2] * shaped[2])
        val mid = pqToLinear(m[3] * shaped[0] + m[4] * shaped[1] + m[5] * shaped[2])
        val s = pqToLinear(m[6] * shaped[0] + m[7] * shaped[1] + m[8] * shaped[2])

        val o = rpu.lmsToRgb
        val r = max(o[0] * l + o[1] * mid + o[2] * s, 0f)
        val g = max(o[3] * l + o[4] * mid + o[5] * s, 0f)
        val b = max(o[6] * l + o[7] * mid + o[8] * s, 0f)
        return linearBt2020ToSdrArgb(r, g, b, rpu.peakPq)
    }

    private fun reshape(c: Int): Float {
        val s = signal[c]
        var piece = 0
        for (k in 0 until 7) if (s >= rpu.pivots[c * 8 + k]) piece = k + 1
        val at = (c * 8 + piece) * 4
        val co = rpu.coeffs
        val order = co[at + 3].toInt()
        if (order == 0) {
            return ((co[at + 2] * s + co[at + 1]) * s + co[at]).coerceIn(0f, 1f)
        }
        val x = signal[0]
        val y = signal[1]
        val z = signal[2]
        terms[0] = x
        terms[1] = y
        terms[2] = z
        terms[3] = x * y
        terms[4] = x * z
        terms[5] = y * z
        terms[6] = x * y * z
        terms.copyInto(power)
        var sum = co[at]
        for (j in 0 until order) {
            val base = ((c * 8 + piece) * 3 + j) * 8
            for (k in 0 until 7) {
                sum += rpu.mmr[base + if (k < 3) k else k + 1] * power[k]
                power[k] *= terms[k]
            }
        }
        return sum.coerceIn(0f, 1f)
    }

    companion object {
        private const val M1 = 0.1593017578125f
        private const val M2 = 78.84375f
        private const val C1 = 0.8359375f
        private const val C2 = 18.8515625f
        private const val C3 = 18.6875f
        private const val SDR_WHITE_PQ = 0.5806f // 203 nits
        const val PQ_1000_NITS = 0.7518f
        private const val STEPS = 16384

        // Tables, because pow() six times a pixel is slow on a phone CPU.
        private val PQ_TO_LINEAR = FloatArray(STEPS + 1) { i ->
            val p = (i.toFloat() / STEPS).pow(1f / M2)
            (max(p - C1, 0f) / (C2 - C3 * p)).pow(1f / M1)
        }
        private val GAMMA = IntArray(STEPS + 1) { i ->
            ((i.toFloat() / STEPS).pow(1f / 2.2f) * 255f + 0.5f).toInt()
        }

        /** Extracts peak PQ luminance from CTA-861.3 Type 1 HDR static metadata, defaulting to 1000 nits. */
        fun peakPqFromHdrStaticInfo(hdrStaticInfo: ByteArray?): Float {
            if (hdrStaticInfo == null || hdrStaticInfo.size < 25) return PQ_1000_NITS
            fun u16le(offset: Int): Int =
                (hdrStaticInfo[offset].toInt() and 0xFF) or
                    ((hdrStaticInfo[offset + 1].toInt() and 0xFF) shl 8)
            val maxCll = u16le(21)
            val maxMastering = u16le(17)
            val nits = when {
                maxCll > 0 -> maxCll.toFloat()
                maxMastering > 0 -> maxMastering.toFloat()
                else -> 1000f
            }.coerceIn(203f, 10000f)
            return linearToPq(nits / 10000f)
        }

        /** Converts one 8-bit BT.2020 NCL ST.2084/PQ pixel (e.g. HDR10 or DV P8.1) to SDR BT.709 ARGB. */
        fun pqToSdrArgb(
            y: Int,
            cb: Int,
            cr: Int,
            limitedRange: Boolean = true,
            peakPq: Float = PQ_1000_NITS,
        ): Int {
            val (rPrime, gPrime, bPrime) = bt2020YcbcrToRgbPrime(y, cb, cr, limitedRange)
            return linearBt2020ToSdrArgb(pqToLinear(rPrime), pqToLinear(gPrime), pqToLinear(bPrime), peakPq)
        }

        /** Converts one 8-bit BT.2020 NCL HLG pixel (e.g. HLG or DV P8.4) to SDR BT.709 ARGB. */
        fun hlgToSdrArgb(
            y: Int,
            cb: Int,
            cr: Int,
            limitedRange: Boolean = true,
            peakPq: Float = PQ_1000_NITS,
        ): Int {
            val (rPrime, gPrime, bPrime) = bt2020YcbcrToRgbPrime(y, cb, cr, limitedRange)
            val rs = hlgToSceneChannel(rPrime)
            val gs = hlgToSceneChannel(gPrime)
            val bs = hlgToSceneChannel(bPrime)
            val ys = 0.2627f * rs + 0.6780f * gs + 0.0593f * bs
            val gain = max(ys, 1e-7f).pow(0.2f) * (1000f / 10000f)
            return linearBt2020ToSdrArgb(max(rs * gain, 0f), max(gs * gain, 0f), max(bs * gain, 0f), peakPq)
        }

        private fun bt2020YcbcrToRgbPrime(y: Int, cb: Int, cr: Int, limitedRange: Boolean): Triple<Float, Float, Float> {
            val luma: Float
            val u: Float
            val v: Float
            if (limitedRange) {
                luma = ((y - 16) / 219f).coerceIn(0f, 1f)
                u = (cb - 128) / 224f
                v = (cr - 128) / 224f
            } else {
                luma = (y / 255f).coerceIn(0f, 1f)
                u = (cb - 128) / 255f
                v = (cr - 128) / 255f
            }
            val r = (luma + 1.4746f * v).coerceIn(0f, 1f)
            val g = (luma - 0.1645531268f * u - 0.5713531268f * v).coerceIn(0f, 1f)
            val b = (luma + 1.8814f * u).coerceIn(0f, 1f)
            return Triple(r, g, b)
        }

        private fun hlgToSceneChannel(e: Float): Float {
            val c = e.coerceIn(0f, 1f)
            return if (c <= 0.5f) {
                (c * c) / 3f
            } else {
                (exp((c - 0.55991073f) / 0.17883277f) + 0.28466892f) / 12f
            }
        }

        private fun linearBt2020ToSdrArgb(rIn: Float, gIn: Float, bIn: Float, peakPq: Float): Int {
            // Compress highlights on the largest channel, which keeps the hue.
            val peak = max(max(rIn, gIn), bIn)
            val scale = toneMapped(peak, peakPq) / max(peak, 1e-7f) * (10000f / 203f)
            val r = rIn * scale
            val g = gIn * scale
            val b = bIn * scale

            var red = 1.660491f * r - 0.587641f * g - 0.072850f * b
            var green = -0.124550f * r + 1.132900f * g - 0.008349f * b
            var blue = -0.018151f * r - 0.100579f * g + 1.118730f * b
            // Desaturate what BT.709 cannot show instead of clipping it.
            val luma = 0.2126f * red + 0.7152f * green + 0.0722f * blue
            val low = min(min(red, green), blue)
            if (low < 0f && luma > low) {
                val t = -low / (luma - low)
                red += (luma - red) * t
                green += (luma - green) * t
                blue += (luma - blue) * t
            }
            return (0xFF shl 24) or (encode(red) shl 16) or (encode(green) shl 8) or encode(blue)
        }

        /** BT.2390 roll-off from the shot's peak down to SDR white, in linear light. */
        private fun toneMapped(linear: Float, peakPq: Float): Float {
            val maxLum = SDR_WHITE_PQ / peakPq
            var e = min(linearToPq(linear) / peakPq, 1f)
            val knee = 1.5f * maxLum - 0.5f
            if (maxLum < 1f && e > knee) {
                val t = (e - knee) / (1f - knee)
                val t2 = t * t
                val t3 = t2 * t
                e = (2f * t3 - 3f * t2 + 1f) * knee +
                    (t3 - 2f * t2 + t) * (1f - knee) +
                    (-2f * t3 + 3f * t2) * maxLum
            }
            return pqToLinear(e * peakPq)
        }

        private fun pqToLinear(e: Float): Float {
            val at = e.coerceIn(0f, 1f) * STEPS
            val i = at.toInt().coerceAtMost(STEPS - 1)
            return PQ_TO_LINEAR[i] + (PQ_TO_LINEAR[i + 1] - PQ_TO_LINEAR[i]) * (at - i)
        }

        private fun linearToPq(l: Float): Float {
            val p = max(l, 0f).pow(M1)
            return ((C1 + C2 * p) / (1f + C3 * p)).pow(M2)
        }

        private fun encode(v: Float): Int = GAMMA[(v.coerceIn(0f, 1f) * STEPS + 0.5f).toInt()]
    }
}
