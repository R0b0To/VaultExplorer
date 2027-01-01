package com.aeidolon.vaultexplorer.saf

import android.graphics.Bitmap
import android.graphics.Color
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class SafThumbnailEncodeTest {

    @Test
    fun `scales oversized bitmap preserves explicit source dimensions and recycles input`() {
        val bitmap = Bitmap.createBitmap(200, 100, Bitmap.Config.ARGB_8888)
        bitmap.eraseColor(Color.RED)

        val encoded = encodeSafThumbnail(
            decoded = bitmap,
            targetSize = 64,
            quality = 80,
            format = Bitmap.CompressFormat.JPEG,
            sourceWidth = 1920,
            sourceHeight = 1080,
        )

        assertTrue((encoded["bytes"] as ByteArray).isNotEmpty())
        assertEquals(1920, encoded["width"])
        assertEquals(1080, encoded["height"])
        assertTrue(bitmap.isRecycled)
    }

    @Test
    fun `falls back to decoded dimensions for small bitmap and supports webp`() {
        val bitmap = Bitmap.createBitmap(32, 24, Bitmap.Config.ARGB_8888)
        bitmap.eraseColor(Color.BLUE)

        @Suppress("DEPRECATION")
        val encoded = encodeSafThumbnail(
            decoded = bitmap,
            targetSize = 128,
            quality = 75,
            format = Bitmap.CompressFormat.WEBP,
        )

        assertTrue((encoded["bytes"] as ByteArray).isNotEmpty())
        assertEquals(32, encoded["width"])
        assertEquals(24, encoded["height"])
        assertTrue(bitmap.isRecycled)
    }
}
