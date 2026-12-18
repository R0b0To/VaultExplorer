package com.aeidolon.vaultexplorer.handlers

import android.graphics.Bitmap
import android.graphics.Matrix
import androidx.exifinterface.media.ExifInterface
import java.io.BufferedInputStream

/**
 * Image-orientation helpers for the thumbnailer: reading the EXIF `Orientation` tag cheaply (JPEG APP1
 * walk, WebP RIFF walk, [ExifInterface] only as a last resort), cheaply ruling out formats that cannot
 * carry EXIF, and applying the resulting [Matrix]. Pure functions over streams and bitmaps -- no
 * dependence on [ImageThumbnailHandlers] state.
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
        if (header[0] == 'G'.code.toByte() && header[1] == 'I'.code.toByte() &&
            header[2] == 'F'.code.toByte() && header[3] == '8'.code.toByte()
        ) return ExifSniff(mightHaveExif = false)
        if (header[0] == 'B'.code.toByte() && header[1] == 'M'.code.toByte()) {
            return ExifSniff(mightHaveExif = false)
        }

        // RIFF WebP: EXIF only exists in extended VP8X when flag bit 0x08 is set.
        if (header[0] == 'R'.code.toByte() && header[1] == 'I'.code.toByte() &&
            header[2] == 'F'.code.toByte() && header[3] == 'F'.code.toByte() &&
            header[8] == 'W'.code.toByte() && header[9] == 'E'.code.toByte() &&
            header[10] == 'B'.code.toByte() && header[11] == 'P'.code.toByte()
        ) {
            val isVp8x = read >= 21 &&
                header[12] == 'V'.code.toByte() && header[13] == 'P'.code.toByte() &&
                header[14] == '8'.code.toByte() && header[15] == 'X'.code.toByte()
            if (!isVp8x) return ExifSniff(mightHaveExif = false)
            val flags = header[20].toInt()
            val hasExif = (flags and 0x08) != 0
            val isAnim = (flags and 0x02) != 0
            return ExifSniff(mightHaveExif = hasExif, isAnimWebp = isAnim, hasWebpExifBit = hasExif)
        }

        // PNG: ExifInterface scans through IDAT to EOF when no eXIf chunk exists.
        if (header[0] == 0x89.toByte() && header[1] == 0x50.toByte() &&
            header[2] == 0x4E.toByte() && header[3] == 0x47.toByte() &&
            header[4] == 0x0D.toByte() && header[5] == 0x0A.toByte() &&
            header[6] == 0x1A.toByte() && header[7] == 0x0A.toByte()
        ) return ExifSniff(mightHaveExif = false)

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
        if (!readFully(stream, riffHeader, 12)) return ExifInterface.ORIENTATION_NORMAL
        if (riffHeader[0] != 'R'.code.toByte() || riffHeader[1] != 'I'.code.toByte() ||
            riffHeader[2] != 'F'.code.toByte() || riffHeader[3] != 'F'.code.toByte() ||
            riffHeader[8] != 'W'.code.toByte() || riffHeader[9] != 'E'.code.toByte() ||
            riffHeader[10] != 'B'.code.toByte() || riffHeader[11] != 'P'.code.toByte()
        ) return ExifInterface.ORIENTATION_NORMAL

        val chunkHeader = ByteArray(8)
        while (readFully(stream, chunkHeader, 8)) {
            val chunkSize = (chunkHeader[4].toLong() and 0xFFL) or
                ((chunkHeader[5].toLong() and 0xFFL) shl 8) or
                ((chunkHeader[6].toLong() and 0xFFL) shl 16) or
                ((chunkHeader[7].toLong() and 0xFFL) shl 24)
            if (chunkSize < 0L || chunkSize > 256L * 1024L * 1024L) break

            val isExif = chunkHeader[0] == 'E'.code.toByte() &&
                chunkHeader[1] == 'X'.code.toByte() &&
                chunkHeader[2] == 'I'.code.toByte() &&
                chunkHeader[3] == 'F'.code.toByte()
            if (isExif) {
                if (chunkSize < 8L || chunkSize > 512L * 1024L) {
                    return ExifInterface.ORIENTATION_NORMAL
                }
                val payloadLen = chunkSize.toInt()
                val paddedLen = payloadLen + (payloadLen and 1)
                val wrapper = ByteArray(20 + paddedLen)
                val riffPayloadLen = 12 + paddedLen
                wrapper[0] = 'R'.code.toByte(); wrapper[1] = 'I'.code.toByte()
                wrapper[2] = 'F'.code.toByte(); wrapper[3] = 'F'.code.toByte()
                wrapper[4] = (riffPayloadLen and 0xFF).toByte()
                wrapper[5] = ((riffPayloadLen ushr 8) and 0xFF).toByte()
                wrapper[6] = ((riffPayloadLen ushr 16) and 0xFF).toByte()
                wrapper[7] = ((riffPayloadLen ushr 24) and 0xFF).toByte()
                wrapper[8] = 'W'.code.toByte(); wrapper[9] = 'E'.code.toByte()
                wrapper[10] = 'B'.code.toByte(); wrapper[11] = 'P'.code.toByte()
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
        val peekLimit = 16 * 1024
        stream.mark(peekLimit)
        val buf = ByteArray(peekLimit)
        var totalRead = 0
        while (totalRead < buf.size) {
            val n = stream.read(buf, totalRead, buf.size - totalRead)
            if (n <= 0) break
            totalRead += n
        }
        try {
            stream.reset()
        } catch (_: Exception) {
            return null
        }
        if (totalRead < 4) return null
        if ((buf[0].toInt() and 0xFF) != 0xFF || (buf[1].toInt() and 0xFF) != 0xD8) {
            return null
        }

        var pos = 2
        while (pos + 4 <= totalRead) {
            if ((buf[pos].toInt() and 0xFF) != 0xFF) return null
            while (pos < totalRead && (buf[pos].toInt() and 0xFF) == 0xFF) {
                pos++
            }
            if (pos >= totalRead) return null
            val marker = buf[pos++].toInt() and 0xFF
            if (marker == 0xDA || marker == 0xD9) return null

            if (pos + 2 > totalRead) return null
            val segLen = ((buf[pos].toInt() and 0xFF) shl 8) or (buf[pos + 1].toInt() and 0xFF)
            pos += 2
            val payloadLen = segLen - 2
            if (payloadLen < 0) return null

            if (marker == 0xE1) {
                if (payloadLen >= 14 && pos + payloadLen <= totalRead) {
                    if (buf[pos] == 'E'.code.toByte() &&
                        buf[pos + 1] == 'x'.code.toByte() &&
                        buf[pos + 2] == 'i'.code.toByte() &&
                        buf[pos + 3] == 'f'.code.toByte() &&
                        buf[pos + 4] == 0.toByte() &&
                        buf[pos + 5] == 0.toByte()
                    ) {
                        val tiff = pos + 6
                        val tiffLen = payloadLen - 6
                        if (tiffLen >= 8) {
                            val isLE = buf[tiff] == 'I'.code.toByte() && buf[tiff + 1] == 'I'.code.toByte()
                            val isBE = buf[tiff] == 'M'.code.toByte() && buf[tiff + 1] == 'M'.code.toByte()
                            if (isLE || isBE) {
                                val magic = if (isLE) {
                                    (buf[tiff + 2].toInt() and 0xFF) or ((buf[tiff + 3].toInt() and 0xFF) shl 8)
                                } else {
                                    ((buf[tiff + 2].toInt() and 0xFF) shl 8) or (buf[tiff + 3].toInt() and 0xFF)
                                }
                                if (magic == 42) {
                                    val ifd0Offset = if (isLE) {
                                        (buf[tiff + 4].toLong() and 0xFFL) or
                                            ((buf[tiff + 5].toLong() and 0xFFL) shl 8) or
                                            ((buf[tiff + 6].toLong() and 0xFFL) shl 16) or
                                            ((buf[tiff + 7].toLong() and 0xFFL) shl 24)
                                    } else {
                                        ((buf[tiff + 4].toLong() and 0xFFL) shl 24) or
                                            ((buf[tiff + 5].toLong() and 0xFFL) shl 16) or
                                            ((buf[tiff + 6].toLong() and 0xFFL) shl 8) or
                                            (buf[tiff + 7].toLong() and 0xFFL)
                                    }
                                    val ifd0 = tiff + ifd0Offset.toInt()
                                    if (ifd0 >= tiff && ifd0 + 2 <= pos + payloadLen) {
                                        val count = if (isLE) {
                                            (buf[ifd0].toInt() and 0xFF) or ((buf[ifd0 + 1].toInt() and 0xFF) shl 8)
                                        } else {
                                            ((buf[ifd0].toInt() and 0xFF) shl 8) or (buf[ifd0 + 1].toInt() and 0xFF)
                                        }
                                        var entryPos = ifd0 + 2
                                        for (i in 0 until count) {
                                            if (entryPos + 12 > pos + payloadLen) break
                                            val tag = if (isLE) {
                                                (buf[entryPos].toInt() and 0xFF) or ((buf[entryPos + 1].toInt() and 0xFF) shl 8)
                                            } else {
                                                ((buf[entryPos].toInt() and 0xFF) shl 8) or (buf[entryPos + 1].toInt() and 0xFF)
                                            }
                                            if (tag == 0x0112) {
                                                val orientation = if (isLE) {
                                                    (buf[entryPos + 8].toInt() and 0xFF) or ((buf[entryPos + 9].toInt() and 0xFF) shl 8)
                                                } else {
                                                    ((buf[entryPos + 8].toInt() and 0xFF) shl 8) or (buf[entryPos + 9].toInt() and 0xFF)
                                                }
                                                if (orientation in 1..8) {
                                                    return orientation
                                                }
                                            }
                                            entryPos += 12
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            pos += payloadLen
        }
        return null
    }
}
