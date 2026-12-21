package com.aeidolon.vaultexplorer.util

import java.io.BufferedInputStream
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ImageExifTest {

    private fun stream(bytes: ByteArray) = BufferedInputStream(ByteArrayInputStream(bytes), 64 * 1024)

    /** SOI, one APP1/Exif segment whose IFD0 holds a single Orientation entry, then start-of-scan. */
    private fun jpegWithOrientation(orientation: Int, littleEndian: Boolean): ByteArray {
        fun u16(v: Int) = if (littleEndian) byteArrayOf(v.toByte(), (v shr 8).toByte()) else byteArrayOf((v shr 8).toByte(), v.toByte())
        fun u32(v: Int) = if (littleEndian) {
            byteArrayOf(v.toByte(), (v shr 8).toByte(), 0, 0)
        } else {
            byteArrayOf(0, 0, (v shr 8).toByte(), v.toByte())
        }
        val tiff = ByteArrayOutputStream().apply {
            write(if (littleEndian) "II".toByteArray() else "MM".toByteArray())
            write(u16(42))
            write(u32(8))
            write(u16(1)) // one IFD entry
            write(u16(0x0112)) // Orientation
            write(u16(3)) // SHORT
            write(u32(1))
            write(u16(orientation))
            write(u16(0))
            write(u32(0)) // no next IFD
        }.toByteArray()
        val payload = "Exif".toByteArray() + byteArrayOf(0, 0) + tiff
        return ByteArrayOutputStream().apply {
            write(byteArrayOf(0xFF.toByte(), 0xD8.toByte()))
            write(byteArrayOf(0xFF.toByte(), 0xE1.toByte()))
            val length = payload.size + 2
            write(byteArrayOf((length shr 8).toByte(), length.toByte()))
            write(payload)
            write(byteArrayOf(0xFF.toByte(), 0xDA.toByte(), 0, 2))
        }.toByteArray()
    }

    @Test
    fun jpegOrientationIsReadInBothByteOrders() {
        for (orientation in 1..8) {
            assertEquals(orientation, ImageExif.readJpegExifOrientation(stream(jpegWithOrientation(orientation, true))))
            assertEquals(orientation, ImageExif.readJpegExifOrientation(stream(jpegWithOrientation(orientation, false))))
        }
    }

    @Test
    fun jpegOrientationOutsideOneToEightIsIgnored() {
        assertNull(ImageExif.readJpegExifOrientation(stream(jpegWithOrientation(9, true))))
        assertNull(ImageExif.readJpegExifOrientation(stream(jpegWithOrientation(0, false))))
    }

    @Test
    fun nonJpegAndTruncatedInputGiveNull() {
        assertNull(ImageExif.readJpegExifOrientation(stream(ByteArray(40) { 7 })))
        assertNull(ImageExif.readJpegExifOrientation(stream(ByteArray(0))))
        val whole = jpegWithOrientation(6, true)
        assertNull(ImageExif.readJpegExifOrientation(stream(whole.copyOf(whole.size - 12))))
    }

    @Test
    fun theStreamIsRewoundAfterPeeking() {
        val bytes = jpegWithOrientation(6, true)
        val s = stream(bytes)
        ImageExif.readJpegExifOrientation(s)
        assertEquals(0xFF, s.read())
        assertEquals(0xD8, s.read())
    }

    @Test
    fun sniffRulesOutFormatsThatCannotCarryExif() {
        fun sniff(bytes: ByteArray) = ImageExif.sniffExif(stream(bytes.copyOf(32)))
        assertFalse(sniff("GIF89a".toByteArray() + ByteArray(20)).mightHaveExif)
        assertFalse(sniff("BM".toByteArray() + ByteArray(20)).mightHaveExif)
        assertFalse(sniff(byteArrayOf(0x89.toByte(), 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A) + ByteArray(20)).mightHaveExif)
        assertTrue(sniff(byteArrayOf(0xFF.toByte(), 0xD8.toByte()) + ByteArray(20)).mightHaveExif)
    }

    @Test
    fun sniffReadsTheVp8xFlagsOfAWebp() {
        fun webp(flags: Int, fourCc: String = "VP8X"): ByteArray =
            "RIFF".toByteArray() + ByteArray(4) + "WEBP".toByteArray() + fourCc.toByteArray() + ByteArray(4) +
                byteArrayOf(flags.toByte()) + ByteArray(11)

        val withExif = ImageExif.sniffExif(stream(webp(0x08)))
        assertTrue(withExif.mightHaveExif)
        assertTrue(withExif.hasWebpExifBit)
        assertFalse(withExif.isAnimWebp)

        val animated = ImageExif.sniffExif(stream(webp(0x02)))
        assertFalse(animated.mightHaveExif)
        assertTrue(animated.isAnimWebp)

        assertFalse(ImageExif.sniffExif(stream(webp(0x08, fourCc = "VP8 "))).mightHaveExif) // simple WebP
    }

    @Test
    fun byteHelpersMatchAndEncodeLittleEndian() {
        val buf = "xxRIFFabcdWEBP".toByteArray()
        assertTrue(ImageExif.hasAscii(buf, 2, "RIFF"))
        assertFalse(ImageExif.hasAscii(buf, 2, "RIFX"))
        assertTrue(ImageExif.hasBytes(buf, 0, byteArrayOf('x'.code.toByte(), 'x'.code.toByte())))

        val header = "RIFF".toByteArray() + ByteArray(4) + "WEBP".toByteArray()
        assertTrue(ImageExif.isRiffWebp(header))
        header[10] = 'X'.code.toByte()
        assertFalse(ImageExif.isRiffWebp(header))

        val word = ByteArray(8)
        ImageExif.putLe32(word, 2, 0x01020304)
        assertEquals(listOf<Byte>(0, 0, 4, 3, 2, 1, 0, 0), word.toList())
        assertEquals(0x01020304L, ImageExif.le32(word, 2))
        ImageExif.putLe32(word, 0, -1)
        assertEquals(0xFFFFFFFFL, ImageExif.le32(word, 0))
    }
}
