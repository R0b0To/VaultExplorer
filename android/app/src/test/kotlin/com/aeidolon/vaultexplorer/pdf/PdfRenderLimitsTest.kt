package com.aeidolon.vaultexplorer.pdf

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * The page size in a PDF is attacker-controlled, and Dart derives the bitmap height from it. These limits are
 * what keep "a 1 x 1000 pt page" from becoming a multi-gigabyte allocation in either process.
 */
class PdfRenderLimitsTest {

    @Test
    fun ordinarySizesPassThroughUnchanged() {
        assertEquals(2200 to 3112, PdfRenderLimits.fit(2200, 3112))
        assertTrue(PdfRenderLimits.isAcceptable(2200, 3112))
    }

    @Test
    fun veryTallPageIsScaledDownKeepingItsAspectRatio() {
        val (w, h) = PdfRenderLimits.fit(2200, 44_000)
        assertTrue(PdfRenderLimits.isAcceptable(w, h))
        // 1:20 before, still ~1:20 after (allow for the integer floor).
        assertEquals(20.0, h.toDouble() / w, 0.1)
    }

    @Test
    fun hugePixelCountIsScaledBelowTheLimit() {
        val (w, h) = PdfRenderLimits.fit(10_000, 10_000)
        assertTrue(w.toLong() * h <= PdfRenderLimits.MAX_PIXELS)
        assertEquals(w, h)
    }

    @Test
    fun degenerateSizesAreRaisedToOnePixel() {
        assertEquals(1 to 1, PdfRenderLimits.fit(0, -5))
    }

    @Test
    fun fitAlwaysProducesAnAcceptableSize() {
        val extremes = listOf(1, 2, 7, 2200, 16_384, 16_385, 100_000, Int.MAX_VALUE)
        for (w in extremes) for (h in extremes) {
            val (fw, fh) = PdfRenderLimits.fit(w, h)
            assertTrue("fit($w, $h) = ($fw, $fh)", PdfRenderLimits.isAcceptable(fw, fh))
        }
    }

    @Test
    fun serviceSideCheckRejectsWhatTheHostWouldNeverSend() {
        assertFalse(PdfRenderLimits.isAcceptable(0, 100))
        assertFalse(PdfRenderLimits.isAcceptable(100, -1))
        assertFalse(PdfRenderLimits.isAcceptable(PdfRenderLimits.MAX_EDGE + 1, 1))
        assertFalse(PdfRenderLimits.isAcceptable(PdfRenderLimits.MAX_EDGE, PdfRenderLimits.MAX_EDGE))
    }
}
