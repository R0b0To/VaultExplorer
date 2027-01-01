package com.aeidolon.vaultexplorer.engine.dolbyvision

import kotlin.math.abs
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class DolbyVisionColorTest {

    private val color = DolbyVisionColor(DolbyVisionRpu.DEFAULT)

    private fun channels(argb: Int) =
        intArrayOf((argb shr 16) and 0xFF, (argb shr 8) and 0xFF, argb and 0xFF)

    /** In IPT, equal middle values for P and T mean "no colour". */
    private fun grey(intensity: Float) = channels(color.argb(intensity, 0.5f, 0.5f))

    @Test
    fun neutralSamplesStayNeutralAndGetBrighter() {
        var previous = -1
        for (intensity in floatArrayOf(0.1f, 0.3f, 0.5f, 0.7f)) {
            val (r, g, b) = grey(intensity)
            assertTrue("$r $g $b", abs(r - g) <= 2 && abs(g - b) <= 2)
            assertTrue(g > previous)
            previous = g
        }
    }

    @Test
    fun blackAndPeakWhiteReachTheEndsOfTheRange() {
        assertEquals(0xFF000000.toInt(), color.argb(0f, 0.5f, 0.5f))
        for (channel in grey(DolbyVisionRpu.DEFAULT.peakPq)) assertTrue(channel >= 253)
    }

    @Test
    fun limitedRangeSamplesMapBackToUnitRange() {
        assertEquals(0f, DolbyVisionFrames.limitedLuma(16), 1e-6f)
        assertEquals(1f, DolbyVisionFrames.limitedLuma(235), 1e-6f)
        assertEquals(0f, DolbyVisionFrames.limitedChroma(16), 1e-6f)
        assertEquals(0.5f, DolbyVisionFrames.limitedChroma(128), 1e-6f)
        assertEquals(1f, DolbyVisionFrames.limitedChroma(240), 1e-6f)
        assertEquals(
            0xFF000000.toInt(),
            color.argb(
                DolbyVisionFrames.limitedLuma(16),
                DolbyVisionFrames.limitedChroma(128),
                DolbyVisionFrames.limitedChroma(128),
            ),
        )
    }

    @Test
    fun limitedBt709ConvertsBlackWhiteAndNeutralGrey() {
        assertEquals(0xFF000000.toInt(), DolbyVisionFrames.limitedBt709Argb(16, 128, 128))
        assertEquals(0xFFFFFFFF.toInt(), DolbyVisionFrames.limitedBt709Argb(235, 128, 128))
        var previous = -1
        for (luma in intArrayOf(32, 96, 160, 220)) {
            val (r, g, b) = channels(DolbyVisionFrames.limitedBt709Argb(luma, 128, 128))
            assertTrue("$r $g $b", r == g && g == b)
            assertTrue(g > previous)
            previous = g
        }
    }

    @Test
    fun pqAndHlgToneMapBlackAndReferenceWhiteNeutral() {
        assertEquals(0xFF000000.toInt(), DolbyVisionColor.pqToSdrArgb(16, 128, 128))
        assertEquals(0xFF000000.toInt(), DolbyVisionColor.hlgToSdrArgb(16, 128, 128))

        // PQ 203 nits in 8-bit limited range: 16 + round(0.5806 * 219) = 143.
        val pqWhite = channels(DolbyVisionColor.pqToSdrArgb(143, 128, 128))
        assertTrue(pqWhite.contentToString(), abs(pqWhite[0] - pqWhite[1]) <= 2 && abs(pqWhite[1] - pqWhite[2]) <= 2)
        assertTrue(pqWhite.contentToString(), pqWhite[1] >= 225)

        // HLG 75% reference white in 8-bit limited range: 16 + round(0.75 * 219) = 180.
        val hlgWhite = channels(DolbyVisionColor.hlgToSdrArgb(180, 128, 128))
        assertTrue(hlgWhite.contentToString(), abs(hlgWhite[0] - hlgWhite[1]) <= 2 && abs(hlgWhite[1] - hlgWhite[2]) <= 2)
        assertTrue(hlgWhite.contentToString(), hlgWhite[1] >= 225)
    }

    @Test
    fun peakPqFromHdrStaticInfoReadsMaxCllOrMasteringAndDefaultsTo1000Nits() {
        assertEquals(DolbyVisionColor.PQ_1000_NITS, DolbyVisionColor.peakPqFromHdrStaticInfo(null), 1e-4f)
        val info = ByteArray(25)
        // Mastering display max luminance = 4000 nits at bytes 17..18 (LE).
        info[17] = (4000 and 0xFF).toByte()
        info[18] = (4000 ushr 8).toByte()
        val pq4000 = DolbyVisionColor.peakPqFromHdrStaticInfo(info)
        assertTrue("expected pq4000 > pq1000, got $pq4000", pq4000 > DolbyVisionColor.PQ_1000_NITS)
        // MaxCLL = 1000 nits at bytes 21..22 (LE) takes precedence over mastering luminance.
        info[21] = (1000 and 0xFF).toByte()
        info[22] = (1000 ushr 8).toByte()
        assertEquals(DolbyVisionColor.PQ_1000_NITS, DolbyVisionColor.peakPqFromHdrStaticInfo(info), 1e-3f)
    }
}
