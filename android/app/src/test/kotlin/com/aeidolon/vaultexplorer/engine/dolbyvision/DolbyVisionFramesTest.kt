package com.aeidolon.vaultexplorer.engine.dolbyvision

import android.media.MediaFormat
import io.github.anilbeesetti.nextlib.media3ext.ffdecoder.FfmpegStillDecoder
import java.nio.ByteBuffer
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class DolbyVisionFramesTest {

    @Test
    fun yuvPictureToBitmapDoesNotDoubleToneMapSt2084() {
        val y = ByteBuffer.wrap(byteArrayOf(143.toByte(), 143.toByte(), 143.toByte(), 143.toByte()))
        val cb = ByteBuffer.wrap(byteArrayOf(128.toByte()))
        val cr = ByteBuffer.wrap(byteArrayOf(128.toByte()))
        val picture = FfmpegStillDecoder.Picture(
            width = 2,
            height = 2,
            planes = arrayOf(y, cb, cr),
            strides = intArrayOf(2, 1, 1),
        )

        val expectedSdr = DolbyVisionFrames.limitedBt709Argb(143, 128, 128)
        val doubleToneMapped = DolbyVisionColor.pqToSdrArgb(143, 128, 128)
        val decoded = DolbyVisionFrames.yuvPictureToBitmap(
            picture = picture,
            maxEdge = 64,
            colorTransfer = MediaFormat.COLOR_TRANSFER_ST2084,
            limitedRange = true,
        )
        try {
            assertEquals(expectedSdr, decoded.getPixel(0, 0))
            assertTrue(expectedSdr != doubleToneMapped)
        } finally {
            decoded.recycle()
        }
    }
}
