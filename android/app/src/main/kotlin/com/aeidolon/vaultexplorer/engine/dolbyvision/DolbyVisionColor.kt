package com.aeidolon.vaultexplorer.engine.dolbyvision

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
        var r = max(o[0] * l + o[1] * mid + o[2] * s, 0f)
        var g = max(o[3] * l + o[4] * mid + o[5] * s, 0f)
        var b = max(o[6] * l + o[7] * mid + o[8] * s, 0f)

        // Compress highlights on the largest channel, which keeps the hue.
        val peak = max(max(r, g), b)
        val scale = toneMapped(peak) / max(peak, 1e-7f) * (10000f / 203f)
        r *= scale
        g *= scale
        b *= scale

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

    /** BT.2390 roll-off from the shot's peak down to SDR white, in linear light. */
    private fun toneMapped(linear: Float): Float {
        val maxLum = SDR_WHITE_PQ / rpu.peakPq
        var e = min(linearToPq(linear) / rpu.peakPq, 1f)
        val knee = 1.5f * maxLum - 0.5f
        if (maxLum < 1f && e > knee) {
            val t = (e - knee) / (1f - knee)
            val t2 = t * t
            val t3 = t2 * t
            e = (2f * t3 - 3f * t2 + 1f) * knee +
                (t3 - 2f * t2 + t) * (1f - knee) +
                (-2f * t3 + 3f * t2) * maxLum
        }
        return pqToLinear(e * rpu.peakPq)
    }

    private companion object {
        const val M1 = 0.1593017578125f
        const val M2 = 78.84375f
        const val C1 = 0.8359375f
        const val C2 = 18.8515625f
        const val C3 = 18.6875f
        const val SDR_WHITE_PQ = 0.5806f // 203 nits
        const val STEPS = 16384

        // Tables, because pow() six times a pixel is slow on a phone CPU.
        val PQ_TO_LINEAR = FloatArray(STEPS + 1) { i ->
            val p = (i.toFloat() / STEPS).pow(1f / M2)
            (max(p - C1, 0f) / (C2 - C3 * p)).pow(1f / M1)
        }
        val GAMMA = IntArray(STEPS + 1) { i ->
            ((i.toFloat() / STEPS).pow(1f / 2.2f) * 255f + 0.5f).toInt()
        }

        fun pqToLinear(e: Float): Float {
            val at = e.coerceIn(0f, 1f) * STEPS
            val i = at.toInt().coerceAtMost(STEPS - 1)
            return PQ_TO_LINEAR[i] + (PQ_TO_LINEAR[i + 1] - PQ_TO_LINEAR[i]) * (at - i)
        }

        fun linearToPq(l: Float): Float {
            val p = max(l, 0f).pow(M1)
            return ((C1 + C2 * p) / (1f + C3 * p)).pow(M2)
        }

        fun encode(v: Float): Int = GAMMA[(v.coerceIn(0f, 1f) * STEPS + 0.5f).toInt()]
    }
}
