package com.aeidolon.vaultexplorer.util

import android.graphics.Bitmap
import android.graphics.Matrix
import androidx.exifinterface.media.ExifInterface
import java.io.BufferedInputStream

/**
 * Image-orientation helpers for the thumbnailer: reading the EXIF `Orientation` tag cheaply (JPEG APP1
 * walk, WebP RIFF walk, [ExifInterface] only as a last resort), cheaply ruling out formats that cannot
 * carry EXIF, and applying the resulting [Matrix]. Pure functions over streams and bitmaps -- no
 * dependence on any handler state.
 */
internal object ImageExif {
    /** Reads the EXIF `Orientation` tag (defaulting to
     *  [ExifInterface.ORIENTATION_NORMAL] for images with no tag, e.g. PNG)
     *  and returns the [Matrix] needed to display the pixel data upright.
     *  Identity for the normal/undefined case so callers can skip the
     *  `createBitmap` copy entirely when nothing needs rotating. */
    fun exifOrientationMatrix(orientation: Int): Matrix {
        val matrix = Matrix()
        when (orientation) {
            ExifInterface.ORIENTATION_ROTATE_90 -> matrix.postRotate(90f)
            ExifInterface.ORIENTATION_ROTATE_180 -> matrix.postRotate(180f)
            ExifInterface.ORIENTATION_ROTATE_270 -> matrix.postRotate(270f)
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> matrix.postScale(-1f, 1f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> matrix.postScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> {
                matrix.postRotate(90f)
                matrix.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_TRANSVERSE -> {
                matrix.postRotate(270f)
                matrix.postScale(-1f, 1f)
            }
            // NORMAL, UNDEFINED, or anything unrecognized: no-op identity.
        }
        return matrix
    }

    /** Applies [matrix] to [src], recycling [src] once the rotated/flipped
     *  copy exists. Returns [src] unchanged (no copy, no recycle) if
     *  [matrix] is the identity -- the common case for the vast majority
     *  of photos, which already have EXIF orientation 1/Normal or no tag
     *  at all, so this stays a no-op cost for them. */
    fun applyExifOrientation(src: Bitmap, matrix: Matrix): Bitmap {
        if (matrix.isIdentity) return src
        val rotated = Bitmap.createBitmap(src, 0, 0, src.width, src.height, matrix, true)
        if (rotated != src) src.recycle()
        return rotated
    }

    internal data class ExifSniff(
        val mightHaveExif: Boolean,
        val isAnimWebp: Boolean = false,
        val hasWebpExifBit: Boolean = false,
    )

    /**
     * Peeks the first 32 bytes of [stream] (must support mark/reset, e.g.
     * [BufferedInputStream]) and returns false when the format cannot hold
     * EXIF orientation (simple WebP or VP8X without the 0x08 EXIF flag, GIF,
     * BMP, PNG). Avoids letting [ExifInterface] scan megabytes of pixel data
     * to EOF and blow the stream's mark limit.
     */
    fun sniffExif(stream: BufferedInputStream): ExifSniff {
        stream.mark(32)
        val header = ByteArray(32)
        var read = 0
        while (read < header.size) {
            val n = stream.read(header, read, header.size - read)
            if (n <= 0) break
            read += n
        }
        stream.reset()
        if (read < 12) return ExifSniff(mightHaveExif = true)

        // GIF / BMP never have EXIF orientation.
        if (hasAscii(header, 0, "GIF8") || hasAscii(header, 0, "BM")) return ExifSniff(mightHaveExif = false)

        // RIFF WebP: EXIF only exists in extended VP8X when flag bit 0x08 is set.
        if (isRiffWebp(header)) {
            val isVp8x = read >= 21 && hasAscii(header, 12, "VP8X")
            if (!isVp8x) return ExifSniff(mightHaveExif = false)
            val flags = header[20].toInt()
            val hasExif = (flags and 0x08) != 0
            val isAnim = (flags and 0x02) != 0
            return ExifSniff(mightHaveExif = hasExif, isAnimWebp = isAnim, hasWebpExifBit = hasExif)
        }

        // PNG: ExifInterface scans through IDAT to EOF when no eXIf chunk exists.
        if (hasBytes(header, 0, PNG_SIGNATURE)) return ExifSniff(mightHaveExif = false)

        return ExifSniff(mightHaveExif = true)
    }

    fun mightHaveExif(stream: BufferedInputStream): Boolean =
        sniffExif(stream).mightHaveExif

    fun readFully(stream: java.io.InputStream, buf: ByteArray, len: Int): Boolean {
        var offset = 0
        while (offset < len) {
            val n = stream.read(buf, offset, len - offset)
            if (n <= 0) return false
            offset += n
        }
        return true
    }

    private val PNG_SIGNATURE = byteArrayOf(0x89.toByte(), 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A)

    /** True when `buf[at until at + expected.size]` equals [expected]. */
    fun hasBytes(buf: ByteArray, at: Int, expected: ByteArray): Boolean {
        for (i in expected.indices) if (buf[at + i] != expected[i]) return false
        return true
    }

    /** True when [buf] holds the ASCII text [tag] at [at] (a four-character RIFF chunk id, say). */
    fun hasAscii(buf: ByteArray, at: Int, tag: String): Boolean {
        for (i in tag.indices) if (buf[at + i] != tag[i].code.toByte()) return false
        return true
    }

    /** True for the 12-byte header of a RIFF WebP file: `RIFF`, a 4-byte size, `WEBP`. */
    fun isRiffWebp(header: ByteArray): Boolean = hasAscii(header, 0, "RIFF") && hasAscii(header, 8, "WEBP")

    /** The little-endian unsigned 32-bit value at [at], e.g. a RIFF chunk size. */
    fun le32(buf: ByteArray, at: Int): Long =
        (buf[at].toLong() and 0xFFL) or
            ((buf[at + 1].toLong() and 0xFFL) shl 8) or
            ((buf[at + 2].toLong() and 0xFFL) shl 16) or
            ((buf[at + 3].toLong() and 0xFFL) shl 24)

    /** Writes the ASCII text [tag] over `buf[at until at + tag.length]`. */
    fun putAscii(buf: ByteArray, at: Int, tag: String) {
        for (i in tag.indices) buf[at + i] = tag[i].code.toByte()
    }

    /** Writes [value] little-endian over `buf[at until at + 4]`. */
    fun putLe32(buf: ByteArray, at: Int, value: Int) {
        for (i in 0 until 4) buf[at + i] = ((value ushr (8 * i)) and 0xFF).toByte()
    }

    private fun skipExact(stream: java.io.InputStream, bytes: Long): Boolean {
        var remaining = bytes
        while (remaining > 0L) {
            val skipped = stream.skip(remaining)
            if (skipped > 0L) {
                remaining -= skipped
                continue
            }
            if (stream.read() < 0) return false
            remaining--
        }
        return true
    }

    /** Walks RIFF WebP chunks on an unmarked [stream] using `skip()` so pixel
     *  chunks (`VP8 `, `VP8L`, `ANMF`) are skipped without decryption, then
     *  hands only the `EXIF` chunk to [ExifInterface] inside a minimal RIFF
     *  WebP wrapper. */
    fun readWebpExifOrientation(stream: java.io.InputStream): Int {
        val riffHeader = ByteArray(12)
        if (!readFully(stream, riffHeader, 12) || !isRiffWebp(riffHeader)) return ExifInterface.ORIENTATION_NORMAL

        val chunkHeader = ByteArray(8)
        while (readFully(stream, chunkHeader, 8)) {
            val chunkSize = le32(chunkHeader, 4)
            if (chunkSize < 0L || chunkSize > 256L * 1024L * 1024L) break

            if (hasAscii(chunkHeader, 0, "EXIF")) {
                if (chunkSize < 8L || chunkSize > 512L * 1024L) {
                    return ExifInterface.ORIENTATION_NORMAL
                }
                val payloadLen = chunkSize.toInt()
                val paddedLen = payloadLen + (payloadLen and 1)
                val wrapper = ByteArray(20 + paddedLen)
                putAscii(wrapper, 0, "RIFF")
                putLe32(wrapper, 4, 12 + paddedLen)
                putAscii(wrapper, 8, "WEBP")
                System.arraycopy(chunkHeader, 0, wrapper, 12, 8)
                var read = 0
                while (read < payloadLen) {
                    val n = stream.read(wrapper, 20 + read, payloadLen - read)
                    if (n <= 0) return ExifInterface.ORIENTATION_NORMAL
                    read += n
                }
                return runCatching {
                    ExifInterface(java.io.ByteArrayInputStream(wrapper)).getAttributeInt(
                        ExifInterface.TAG_ORIENTATION,
                        ExifInterface.ORIENTATION_NORMAL,
                    )
                }.getOrDefault(ExifInterface.ORIENTATION_NORMAL)
            }

            if (!skipExact(stream, chunkSize + (chunkSize and 1L))) break
        }
        return ExifInterface.ORIENTATION_NORMAL
    }

    /**
     * Fast-path EXIF orientation reader for JPEGs.
     * Scans the APP1 segment in the first 16 KB of [stream] (must support mark/reset)
     * and extracts the TIFF IFD0 orientation tag (0x0112) without invoking
     * [ExifInterface] or scanning through megabytes of pixel data.
     * Returns null if not a JPEG, if APP1 is absent or beyond 16 KB, or if parsing fails.
     */
    fun readJpegExifOrientation(stream: BufferedInputStream): Int? {
        val buf = ByteArray(JPEG_PEEK_LIMIT)
        stream.mark(JPEG_PEEK_LIMIT)
        var len = 0
        while (len < buf.size) {
            val n = stream.read(buf, len, buf.size - len)
            if (n <= 0) break
            len += n
        }
        try {
            stream.reset()
        } catch (_: Exception) {
            return null
        }
        return jpegExifOrientation(buf, len)
    }

    private const val JPEG_PEEK_LIMIT = 16 * 1024

    /** Walks the JPEG markers in `buf[0 until len]` and returns the orientation of the first Exif APP1 that has one. */
    private fun jpegExifOrientation(buf: ByteArray, len: Int): Int? {
        if (len < 4 || u8(buf, 0) != 0xFF || u8(buf, 1) != 0xD8) return null

        var pos = 2
        while (pos + 4 <= len) {
            if (u8(buf, pos) != 0xFF) return null
            while (pos < len && u8(buf, pos) == 0xFF) pos++
            if (pos >= len) return null
            val marker = u8(buf, pos++)
            if (marker == 0xDA || marker == 0xD9) return null // start of scan / end of image: no APP1 after this

            if (pos + 2 > len) return null
            val payloadLen = ((u8(buf, pos) shl 8) or u8(buf, pos + 1)) - 2
            pos += 2
            if (payloadLen < 0) return null

            if (marker == 0xE1 && payloadLen >= 14 && pos + payloadLen <= len) {
                exifOrientation(buf, pos, payloadLen)?.let { return it }
            }
            pos += payloadLen
        }
        return null
    }

    /** Orientation (1..8) from the Exif APP1 payload at `buf[app1 until app1 + payloadLen]`, or null. */
    private fun exifOrientation(buf: ByteArray, app1: Int, payloadLen: Int): Int? {
        val isExif = buf[app1] == 'E'.code.toByte() && buf[app1 + 1] == 'x'.code.toByte() &&
            buf[app1 + 2] == 'i'.code.toByte() && buf[app1 + 3] == 'f'.code.toByte() &&
            buf[app1 + 4] == 0.toByte() && buf[app1 + 5] == 0.toByte()
        val tiff = app1 + 6
        if (!isExif || payloadLen - 6 < 8) return null

        val littleEndian = when {
            buf[tiff] == 'I'.code.toByte() && buf[tiff + 1] == 'I'.code.toByte() -> true
            buf[tiff] == 'M'.code.toByte() && buf[tiff + 1] == 'M'.code.toByte() -> false
            else -> return null
        }
        if (u16(buf, tiff + 2, littleEndian) != 42) return null

        val end = app1 + payloadLen
        val ifd0 = tiff + u32(buf, tiff + 4, littleEndian).toInt()
        if (ifd0 < tiff || ifd0 + 2 > end) return null

        var entry = ifd0 + 2
        repeat(u16(buf, ifd0, littleEndian)) {
            if (entry + 12 > end) return null
            if (u16(buf, entry, littleEndian) == 0x0112) {
                val orientation = u16(buf, entry + 8, littleEndian)
                if (orientation in 1..8) return orientation
            }
            entry += 12
        }
        return null
    }

    private fun u8(buf: ByteArray, at: Int): Int = buf[at].toInt() and 0xFF

    private fun u16(buf: ByteArray, at: Int, littleEndian: Boolean): Int =
        if (littleEndian) u8(buf, at) or (u8(buf, at + 1) shl 8) else (u8(buf, at) shl 8) or u8(buf, at + 1)

    private fun u32(buf: ByteArray, at: Int, littleEndian: Boolean): Long {
        val b0 = u8(buf, at).toLong()
        val b1 = u8(buf, at + 1).toLong()
        val b2 = u8(buf, at + 2).toLong()
        val b3 = u8(buf, at + 3).toLong()
        return if (littleEndian) b0 or (b1 shl 8) or (b2 shl 16) or (b3 shl 24) else (b0 shl 24) or (b1 shl 16) or (b2 shl 8) or b3
    }
}
