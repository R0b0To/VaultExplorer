package com.aeidolon.vaultexplorer.handlers

import com.aeidolon.vaultexplorer.handlers.ImageExif.applyExifOrientation
import com.aeidolon.vaultexplorer.handlers.ImageExif.exifOrientationMatrix
import com.aeidolon.vaultexplorer.handlers.ImageExif.mightHaveExif
import com.aeidolon.vaultexplorer.handlers.ImageExif.readFully
import com.aeidolon.vaultexplorer.handlers.ImageExif.readJpegExifOrientation
import com.aeidolon.vaultexplorer.handlers.ImageExif.readWebpExifOrientation
import com.aeidolon.vaultexplorer.handlers.ImageExif.sniffExif
import android.graphics.Bitmap
import android.net.Uri
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.ImageDecoder
import android.graphics.Matrix
import android.os.Build
import androidx.exifinterface.media.ExifInterface
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.BufferedInputStream
import java.io.ByteArrayOutputStream
import java.util.concurrent.ExecutorService
import com.aeidolon.vaultexplorer.container.ContainerDocumentsProvider
import com.aeidolon.vaultexplorer.container.ContainerSessionRegistry
import com.aeidolon.vaultexplorer.container.ContainerInputStream
import com.aeidolon.vaultexplorer.container.VideoThumbnailCoordinator
import com.aeidolon.vaultexplorer.ImageDecodeGuard
import com.aeidolon.vaultexplorer.JpegDcPreview
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.NativeOpSupport
import com.aeidolon.vaultexplorer.PerfLog
import com.aeidolon.vaultexplorer.VeLog
import com.aeidolon.vaultexplorer.invalidArgs
import com.aeidolon.vaultexplorer.handlers.ThumbnailHandlers.BytesThumbnail
import com.aeidolon.vaultexplorer.handlers.ThumbnailHandlers.BytesThumbnailException

/**
 * Still-image thumbnails: decoding (including animated WebP and progressive JPEG previews), dimension
 * probes, and thumbnails built from bytes already in memory. Split out of [ThumbnailHandlers], which
 * forwards its channel methods here.
 */
class ImageThumbnailHandlers(
    private val activity: MainActivity,
    private val imageExecutor: ExecutorService,
    private val nativeOps: NativeOpSupport,
) {
    companion object {
        private const val TAG = "ThumbnailHandlers"

        private const val IMAGE_BUFFER_SIZE = 64 * 1024 // read buffer for still-image decodes
    }

    /** Outcome of [extractImageThumbnail] (TD-15) — a sealed result instead
     *  of a nullable so the two specific failure reasons that existed
     *  before this was shared (bad bounds vs. failed decode) still reach
     *  the caller with their original code/message, not a collapsed
     *  generic one. */
    private sealed class ImageThumbnailOutcome {
        data class Success(val bytes: ByteArray, val sourceWidth: Int, val sourceHeight: Int) : ImageThumbnailOutcome()
        data class Failure(val code: String, val message: String) : ImageThumbnailOutcome()
    }

    private class StreamReadStats {
        var bytesRead: Long = 0L
        var readCalls: Int = 0
        var readNanos: Long = 0L
    }

    private class TimedInputStream(
        inner: java.io.InputStream,
        private val stats: StreamReadStats,
    ) : java.io.FilterInputStream(inner) {
        override fun read(): Int {
            val t0 = System.nanoTime()
            val b = super.read()
            stats.readNanos += System.nanoTime() - t0
            stats.readCalls++
            if (b >= 0) stats.bytesRead++
            return b
        }

        override fun read(b: ByteArray, off: Int, len: Int): Int {
            val t0 = System.nanoTime()
            val n = super.read(b, off, len)
            stats.readNanos += System.nanoTime() - t0
            stats.readCalls++
            if (n > 0) stats.bytesRead += n
            return n
        }

        override fun skip(n: Long): Long {
            val t0 = System.nanoTime()
            val skipped = super.skip(n)
            stats.readNanos += System.nanoTime() - t0
            stats.readCalls++
            return skipped
        }
    }

    /**
     * Reads only up to the end of the first `ANMF` frame of an animated WebP
     * and patches the RIFF length + VP8X trailing-metadata flags so
     * [BitmapFactory] decodes Frame 1 from memory without draining all
     * remaining frames from a slow/encrypted stream. Returns null on any
     * unexpected layout so the caller falls back to streaming decode.
     */
    private fun readAnimatedWebpFirstFrame(
        stream: java.io.InputStream,
        maxBytes: Int = 2 * 1024 * 1024,
    ): ByteArray? {
        val fileHeader = ByteArray(12)
        if (!readFully(stream, fileHeader, 12)) return null
        if (fileHeader[0] != 'R'.code.toByte() || fileHeader[1] != 'I'.code.toByte() ||
            fileHeader[2] != 'F'.code.toByte() || fileHeader[3] != 'F'.code.toByte() ||
            fileHeader[8] != 'W'.code.toByte() || fileHeader[9] != 'E'.code.toByte() ||
            fileHeader[10] != 'B'.code.toByte() || fileHeader[11] != 'P'.code.toByte()
        ) return null

        val out = ByteArrayOutputStream(262144)
        out.write(fileHeader)

        val chunkHeader = ByteArray(8)
        val scratch = ByteArray(65536)
        var vp8xPayloadOffset = -1
        var seenExif = false
        var seenXmp = false
        var foundFirstFrame = false

        while (out.size() < maxBytes) {
            if (!readFully(stream, chunkHeader, 8)) break
            val c0 = chunkHeader[0].toInt() and 0xFF
            val c1 = chunkHeader[1].toInt() and 0xFF
            val c2 = chunkHeader[2].toInt() and 0xFF
            val c3 = chunkHeader[3].toInt() and 0xFF
            val chunkSize = (chunkHeader[4].toLong() and 0xFFL) or
                ((chunkHeader[5].toLong() and 0xFFL) shl 8) or
                ((chunkHeader[6].toLong() and 0xFFL) shl 16) or
                ((chunkHeader[7].toLong() and 0xFFL) shl 24)
            if (chunkSize < 0L || out.size().toLong() + 8L + chunkSize > maxBytes.toLong()) {
                return null
            }

            val isVp8x = c0 == 'V'.code && c1 == 'P'.code && c2 == '8'.code && c3 == 'X'.code
            val isExif = c0 == 'E'.code && c1 == 'X'.code && c2 == 'I'.code && c3 == 'F'.code
            val isXmp  = c0 == 'X'.code && c1 == 'M'.code && c2 == 'P'.code && c3 == ' '.code
            val isAnmf = c0 == 'A'.code && c1 == 'N'.code && c2 == 'M'.code && c3 == 'F'.code

            if (isVp8x && chunkSize == 10L && vp8xPayloadOffset < 0) {
                vp8xPayloadOffset = out.size() + 8
            }
            if (isExif) seenExif = true
            if (isXmp) seenXmp = true

            out.write(chunkHeader)
            var remaining = chunkSize.toInt()
            while (remaining > 0) {
                val n = stream.read(scratch, 0, minOf(scratch.size, remaining))
                if (n <= 0) return null
                out.write(scratch, 0, n)
                remaining -= n
            }
            if ((chunkSize.toInt() and 1) != 0) {
                val pad = stream.read()
                out.write(if (pad >= 0) pad else 0)
            }
            if (isAnmf) {
                foundFirstFrame = true
                break
            }
        }

        if (!foundFirstFrame) return null
        val bytes = out.toByteArray()
        val riffSize = bytes.size - 8
        bytes[4] = (riffSize and 0xFF).toByte()
        bytes[5] = ((riffSize ushr 8) and 0xFF).toByte()
        bytes[6] = ((riffSize ushr 16) and 0xFF).toByte()
        bytes[7] = ((riffSize ushr 24) and 0xFF).toByte()
        if (vp8xPayloadOffset >= 0 && vp8xPayloadOffset < bytes.size) {
            var flags = bytes[vp8xPayloadOffset].toInt()
            if (!seenExif) flags = flags and 0x08.inv()
            if (!seenXmp) flags = flags and 0x04.inv()
            bytes[vp8xPayloadOffset] = flags.toByte()
        }
        return bytes
    }

    /** Opens the stream [extractImageThumbnail] reads from: a plain
     *  [java.io.FileInputStream] for real on-disk files ([isLocalStorage],
     *  mirroring [extractVideoFrameSoftware]'s `isLocalStorage && localFile
     *  != null` bypass), or the usual decrypting [ContainerInputStream]
     *  otherwise. Always wrapped in the same 64 KB [BufferedInputStream]
     *  either way, since callers rely on mark()/reset() being available. */
    private fun openRawImageInputStream(
        fileName: String,
        volId: Int,
        isLocalStorage: Boolean,
        localFile: java.io.File?,
    ): java.io.InputStream = if (isLocalStorage && localFile != null) {
        java.io.FileInputStream(localFile)
    } else {
        ContainerInputStream(fileName, volId).apply { mark(0) }
    }

    private fun openImageInputStream(
        fileName: String,
        volId: Int,
        isLocalStorage: Boolean,
        localFile: java.io.File?,
        stats: StreamReadStats? = null,
    ): BufferedInputStream {
        val raw = openRawImageInputStream(fileName, volId, isLocalStorage, localFile)
        val tracked = if (stats != null) TimedInputStream(raw, stats) else raw
        return BufferedInputStream(tracked, IMAGE_BUFFER_SIZE)
    }

    /** Single-pass native scaling + EXIF orientation via API 28+ [ImageDecoder]
     *  for local files. Returns null if [ImageDecoder] cannot handle the format
     *  so the caller falls back to [BitmapFactory]. */
    private fun tryLocalImageDecoder(
        fileName: String,
        localFile: java.io.File,
        targetSize: Int,
        quality: Int,
        preserveAlpha: Boolean,
    ): ImageThumbnailOutcome? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return null
        var rawWidth = 0
        var rawHeight = 0
        var permit: ImageDecodeGuard.Permit? = null
        var refused: ImageDecodeGuard.RefusedException? = null
        var headerCache: ByteArray? = null
        var headerMs = 0L
        var guardMs = 0L

        val decodeT0 = PerfLog.begin()
        val localWallT0 = if (VeLog.enabled) System.nanoTime() else 0L
        val decoded: Bitmap = try {
            val source = ImageDecoder.createSource(localFile)
            ImageDecoder.decodeBitmap(source) { decoder, info, _ ->
                rawWidth = info.size.width
                rawHeight = info.size.height
                if (rawWidth <= 0 || rawHeight <= 0) {
                    throw java.io.IOException("Failed to read image bounds")
                }
                val worstCaseBytes = rawWidth.toLong() * rawHeight.toLong() *
                    ImageDecodeGuard.WORST_CASE_BYTES_PER_PIXEL
                if (worstCaseBytes >= ImageDecodeGuard.HEAVY_ESTIMATE_BYTES) {
                    val hdrT0 = if (localWallT0 != 0L) System.nanoTime() else 0L
                    headerCache = readImageHeader(fileName, -1, true, localFile)
                    if (hdrT0 != 0L) headerMs = (System.nanoTime() - hdrT0) / 1_000_000L
                }
                val guardStart = PerfLog.begin()
                val guardT0 = if (localWallT0 != 0L) System.nanoTime() else 0L
                try {
                    permit = ImageDecodeGuard.admit(activity, rawWidth, rawHeight, headerCache)
                } catch (e: ImageDecodeGuard.RefusedException) {
                    refused = e
                    throw e
                } finally {
                    PerfLog.end("thumb.img.guard", guardStart)
                    if (guardT0 != 0L) guardMs = (System.nanoTime() - guardT0) / 1_000_000L
                }
                decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
                if (!preserveAlpha) {
                    decoder.setMemorySizePolicy(ImageDecoder.MEMORY_POLICY_LOW_RAM)
                }
                val maxDim = maxOf(rawWidth, rawHeight)
                if (maxDim > targetSize) {
                    val scale = targetSize.toFloat() / maxDim
                    val dstW = (rawWidth * scale).toInt().coerceAtLeast(1)
                    val dstH = (rawHeight * scale).toInt().coerceAtLeast(1)
                    decoder.setTargetSize(dstW, dstH)
                }
            }
        } catch (t: Throwable) {
            PerfLog.end("thumb.img.decode", decodeT0)
            val refEx = refused ?: (t as? ImageDecodeGuard.RefusedException)
            if (refEx != null) {
                VeLog.w(TAG) { "Not fully decoding ${rawWidth}x$rawHeight image: ${refEx.message}" }
                val dcPreview = decodeProgressiveJpegDcPreview(
                    headerCache, targetSize, fileName, -1, true, localFile,
                )
                if (dcPreview != null) {
                    val orientation = runCatching {
                        ExifInterface(localFile).getAttributeInt(
                            ExifInterface.TAG_ORIENTATION,
                            ExifInterface.ORIENTATION_NORMAL,
                        )
                    }.getOrDefault(ExifInterface.ORIENTATION_NORMAL)
                    return finishThumbnail(
                        dcPreview, orientation, rawWidth, rawHeight, targetSize, quality, preserveAlpha,
                    )
                }
                return ImageThumbnailOutcome.Failure(
                    refEx.code,
                    refEx.message ?: "Image is too large to decode",
                )
            }
            if (t is OutOfMemoryError) {
                return ImageThumbnailOutcome.Failure(
                    ImageDecodeGuard.CODE_OUT_OF_MEMORY,
                    "Not enough memory to decode image",
                )
            }
            return null
        } finally {
            permit?.close()
        }
        PerfLog.end("thumb.img.decode", decodeT0)

        return try {
            val encodeStart = PerfLog.begin()
            val stream = ByteArrayOutputStream(32768)
            val format = if (preserveAlpha) {
                Bitmap.CompressFormat.WEBP
            } else {
                Bitmap.CompressFormat.JPEG
            }
            decoded.compress(format, quality.coerceIn(1, 100), stream)
            PerfLog.end("thumb.img.encode", encodeStart)
            decoded.recycle()
            val outBytes = stream.toByteArray()
            if (localWallT0 != 0L) {
                val totalLocalMs = (System.nanoTime() - localWallT0) / 1_000_000L
                if (totalLocalMs >= 150L) {
                    val ext = fileName.substringAfterLast('.', "").lowercase()
                    VeLog.i("VE_PERF") {
                        "[native] SLOW thumb.img.local ext=$ext target=$targetSize src=${rawWidth}x$rawHeight hdr=${headerMs}ms guard=${guardMs}ms total=${totalLocalMs}ms"
                    }
                }
            }
            ImageThumbnailOutcome.Success(outBytes, rawWidth, rawHeight)
        } catch (e: OutOfMemoryError) {
            decoded.recycle()
            ImageThumbnailOutcome.Failure(
                ImageDecodeGuard.CODE_OUT_OF_MEMORY,
                "Not enough memory to decode image",
            )
        }
    }

    /** First [ImageDecodeGuard.HEADER_SNIFF_BYTES] of the image, from a stream
     *  of its own, so [ImageDecodeGuard] can tell a cheap streaming decode
     *  (baseline JPEG, non-interlaced PNG) from one that needs memory
     *  proportional to the whole image. Null if it can't be read -- the guard
     *  then falls back to its worst-case assumption. */
    private fun readImageHeader(
        fileName: String,
        volId: Int,
        isLocalStorage: Boolean,
        localFile: java.io.File?,
    ): ByteArray? = try {
        openImageInputStream(fileName, volId, isLocalStorage, localFile).use { stream ->
            val buffer = ByteArray(ImageDecodeGuard.HEADER_SNIFF_BYTES)
            var filled = 0
            while (filled < buffer.size) {
                val n = stream.read(buffer, filled, buffer.size - filled)
                if (n <= 0) break
                filled += n
            }
            if (filled == buffer.size) buffer else buffer.copyOf(filled)
        }
    } catch (e: Exception) {
        null
    }

    /** Shared body for [handleGetImageThumbnail] and
     *  [handleGetImageThumbnailWithSize] (TD-15): decode bounds, pick a
     *  sample size, decode, scale, compress, recycle — previously
     *  copy-pasted between the two handlers with only the success payload
     *  differing.
     *
     *  One deliberate behavior change while unifying: the `width <= 0 ||
     *  height <= 0` bounds-validity check previously only existed in
     *  [handleGetImageThumbnailWithSize]. [handleGetImageThumbnail] didn't
     *  have it, so a 0x0-bounds file would fall through into
     *  `calculateInSampleSize(0, 0, targetSize)` and only fail later at the
     *  null-bitmap check — same eventual "DECODE_FAILED" outcome, just
     *  later and less precisely diagnosed. Both callers now get the
     *  earlier, more precise check.
     *
     *  Also applies EXIF `Orientation` correction (see [exifOrientationMatrix]) —
     *  previously missing here, which is why a portrait phone photo's
     *  thumbnail displayed sideways (landscape sensor data, uncorrected)
     *  even though the full-res image looked correct (Flutter/Skia applies
     *  EXIF orientation itself when decoding JPEG bytes on the Dart side). */
    private fun extractImageThumbnail(
        fileName: String,
        volId: Int,
        targetSize: Int,
        quality: Int,
        isLocalStorage: Boolean = false,
        localFile: java.io.File? = null,
        preserveAlpha: Boolean = false,
    ): ImageThumbnailOutcome {
        // One stream serves the EXIF read, the bounds pass and the decode.
        // The EXIF read used to get a stream of its own, because ExifInterface
        // consumes whatever it is given; but that meant every thumbnail opened
        // the file twice (a size query, a lock acquisition, and decrypting the
        // file's first blocks all over again) and that read was measured at
        // ~4.9 ms of a ~24 ms thumbnail. The stream is a BufferedInputStream,
        // so it is rewound with reset() afterwards, exactly as it already is
        // between the bounds and decode passes below.
        //
        // If the rewind fails (ExifInterface read past the mark limit, e.g. a
        // PNG whose eXIf chunk follows its pixel data, or a large HEIF), a
        // fresh stream is opened: the same cost as before, never a wrong
        // result.
         if (isLocalStorage && localFile != null) {
            tryLocalImageDecoder(
                fileName, localFile, targetSize, quality, preserveAlpha,
            )?.let { return it }
        }

       val streamStats = StreamReadStats()
        val streamBufSize = IMAGE_BUFFER_SIZE
        val rawStream = openRawImageInputStream(fileName, volId, isLocalStorage, localFile)
        var inputStream = BufferedInputStream(TimedInputStream(rawStream, streamStats), streamBufSize)
        val exifMarkLimit = 128 * 1024
        val boundsMarkLimit = streamBufSize

        // Camera phones almost universally store portrait photos as landscape
        // sensor data plus an EXIF orientation tag -- BitmapFactory below
        // knows nothing about it and decodes the raw (landscape) pixels, so
        // skipping this step is exactly what left thumbnails sideways while
        // the full-res viewer (decoded by Flutter/Skia, which *does* apply
        // EXIF orientation for JPEG) looked correct.
        val exifStart = PerfLog.begin()
        var exifResetFailed = false
        val exifSniff = sniffExif(inputStream)
        val exifOrientation = if (exifSniff.hasWebpExifBit) {
            if (rawStream is ContainerInputStream) {
                rawStream.reset()
                val orientation = readWebpExifOrientation(TimedInputStream(rawStream, streamStats))
                rawStream.reset()
                inputStream = BufferedInputStream(TimedInputStream(rawStream, streamStats), streamBufSize)
                orientation
            } else {
                inputStream.close()
                val orientation = openRawImageInputStream(fileName, volId, isLocalStorage, localFile).use { s ->
                    readWebpExifOrientation(TimedInputStream(s, streamStats))
                }
                inputStream = openImageInputStream(fileName, volId, isLocalStorage, localFile, streamStats)
                orientation
            }
        } else if (exifSniff.mightHaveExif) {
            val fastJpegOrientation = readJpegExifOrientation(inputStream)
            if (fastJpegOrientation != null) {
                fastJpegOrientation
            } else {
                inputStream.mark(exifMarkLimit)
                val orientation = runCatching {
                    ExifInterface(inputStream).getAttributeInt(
                        ExifInterface.TAG_ORIENTATION,
                        ExifInterface.ORIENTATION_NORMAL,
                    )
                }.getOrDefault(ExifInterface.ORIENTATION_NORMAL)
                try {
                    inputStream.reset()
                } catch (e: Exception) {
                    exifResetFailed = true
                    inputStream.close()
                    inputStream = openImageInputStream(fileName, volId, isLocalStorage, localFile, streamStats)
                }
                orientation
            }
        } else {
            ExifInterface.ORIENTATION_NORMAL
        }
        val exifEndNs = if (exifStart != 0L) System.nanoTime() else 0L
        val afterExifBytes = streamStats.bytesRead
        val afterExifIoNs = streamStats.readNanos
        PerfLog.end("thumb.img.exif", exifStart)
        inputStream.mark(boundsMarkLimit)

        val boundsStart = PerfLog.begin()
        val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeStream(inputStream, null, options)
        PerfLog.end("thumb.img.bounds", boundsStart)

        // outWidth/outHeight are the raw decoded frame's bounds, i.e.
        // *before* EXIF rotation -- this is what extractImageThumbnail has
        // always returned as the "source" size (see handleGetImageThumbnailWithSize's
        // doc comment), so a 90/270 rotation below means the thumbnail
        // bytes' actual aspect ratio no longer matches these two numbers.
        // Swap them here so callers deriving an aspect ratio from this
        // Success's width/height (MediaAspectRatioCache) see the same
        // upright ratio the thumbnail/full-res image will actually render
        // at, instead of laying out a grid tile sideways.
        val rawWidth = options.outWidth
        val rawHeight = options.outHeight

        if (rawWidth <= 0 || rawHeight <= 0) {
            inputStream.close()
            return ImageThumbnailOutcome.Failure("DECODE_FAILED", "Failed to read image bounds")
        }

        // Refuse (or serialize) decodes whose *source* is huge before touching
        // the real decoder -- see ImageDecodeGuard for why inSampleSize alone
        // doesn't bound the decoder's memory.
        //
        // The header is only worth a third stream (and up to 1 MB of
        // decryption) when even the worst-case estimate would be heavy; every
        // ordinary-sized image skips straight past it.
        val worstCaseBytes = rawWidth.toLong() * rawHeight.toLong() *
            ImageDecodeGuard.WORST_CASE_BYTES_PER_PIXEL
        val header = if (worstCaseBytes >= ImageDecodeGuard.HEAVY_ESTIMATE_BYTES) {
            readImageHeader(fileName, volId, isLocalStorage, localFile)
        } else {
            null
        }
        val guardStart = PerfLog.begin()
        val permit = try {
            ImageDecodeGuard.admit(activity, rawWidth, rawHeight, header)
        } catch (e: ImageDecodeGuard.RefusedException) {
            inputStream.close()
            VeLog.w(TAG) { "Not fully decoding ${rawWidth}x$rawHeight image: ${e.message}" }
            // A progressive JPEG too big to decode normally can still be
            // previewed from its first (DC) scan alone: 1/8 scale, from a
            // small slice of the file, in memory proportional to the output.
            val dcPreview = decodeProgressiveJpegDcPreview(
                header, targetSize, fileName, volId, isLocalStorage, localFile,
            )
            if (dcPreview != null) {
                VeLog.w(TAG) { "Using DC-scan preview (${dcPreview.width}x${dcPreview.height}) instead" }
                return finishThumbnail(
                    dcPreview, exifOrientation, rawWidth, rawHeight, targetSize, quality, preserveAlpha,
                )
            }
            return ImageThumbnailOutcome.Failure(e.code, e.message ?: "Image is too large to decode")
        }

        PerfLog.end("thumb.img.guard", guardStart)

        try {
            val inSampleSize = calculateInSampleSize(rawWidth, rawHeight, targetSize)
            fun decodeOptionsFor(sampleSize: Int) = BitmapFactory.Options().apply {
                this.inSampleSize = sampleSize
                this.inPreferredConfig = if (preserveAlpha) {
                    Bitmap.Config.ARGB_8888
                } else {
                    Bitmap.Config.RGB_565
                }
            }

            try {
                inputStream.reset()
            } catch (e: Exception) {
                inputStream.close()
                inputStream = openImageInputStream(fileName, volId, isLocalStorage, localFile, streamStats)
            }

            val beforeDecodeBytes = streamStats.bytesRead
            val beforeDecodeCalls = streamStats.readCalls
            val beforeDecodeIoNs = streamStats.readNanos
            val decodeT0 = if (exifStart != 0L) System.nanoTime() else 0L
          val decodeStart = PerfLog.begin()
            val firstFrameBytes = if (exifSniff.isAnimWebp) {
                readAnimatedWebpFirstFrame(inputStream)
            } else {
                null
            }
            val decodedBitmap: Bitmap? = if (firstFrameBytes != null) {
                inputStream.close()
                try {
                    BitmapFactory.decodeByteArray(
                        firstFrameBytes,
                        0,
                        firstFrameBytes.size,
                        decodeOptionsFor(inSampleSize),
                    )
                } catch (e: OutOfMemoryError) {
                    VeLog.w(TAG) { "OOM decoding ${rawWidth}x$rawHeight at sample $inSampleSize; retrying coarser" }
                    System.gc()
                    BitmapFactory.decodeByteArray(
                        firstFrameBytes,
                        0,
                        firstFrameBytes.size,
                        decodeOptionsFor(inSampleSize * 2),
                    )
                } ?: run {
                    val fallbackStream = openImageInputStream(fileName, volId, isLocalStorage, localFile, streamStats)
                    try {
                        BitmapFactory.decodeStream(fallbackStream, null, decodeOptionsFor(inSampleSize))
                    } finally {
                        fallbackStream.close()
                    }
                }
            } else {
                if (exifSniff.isAnimWebp) {
                    inputStream.close()
                    inputStream = openImageInputStream(fileName, volId, isLocalStorage, localFile, streamStats)
                }
                try {
                    BitmapFactory.decodeStream(inputStream, null, decodeOptionsFor(inSampleSize))
                } catch (e: OutOfMemoryError) {
                    // One coarser retry (half the linear resolution) before giving
                    // up; a fresh stream is needed since this one is mid-decode.
                    VeLog.w(TAG) { "OOM decoding ${rawWidth}x$rawHeight at sample $inSampleSize; retrying coarser" }
                    inputStream.close()
                    System.gc()
                    val retryStream = openImageInputStream(fileName, volId, isLocalStorage, localFile, streamStats)
                    try {
                        BitmapFactory.decodeStream(retryStream, null, decodeOptionsFor(inSampleSize * 2))
                    } finally {
                        retryStream.close()
                    }
                } finally {
                    inputStream.close()
                }
            }
            PerfLog.end("thumb.img.decode", decodeStart)
            val decodeT1 = if (exifStart != 0L) System.nanoTime() else 0L

            if (decodedBitmap == null) {
                return ImageThumbnailOutcome.Failure("DECODE_FAILED", "Failed to decode image bytes")
            }

            val outcome = finishThumbnail(
                decodedBitmap, exifOrientation, rawWidth, rawHeight, targetSize, quality, preserveAlpha,
            )
             if (exifStart != 0L) {
                val totalMs = (System.nanoTime() - exifStart) / 1_000_000L
                val exifMs = (exifEndNs - exifStart) / 1_000_000L
                if (exifMs >= 50L || totalMs >= 200L || exifResetFailed) {
                    val ext = fileName.substringAfterLast('.', "").lowercase()
                    val decodeTotalMs = (decodeT1 - decodeT0) / 1_000_000L
                    val decodeIoMs = (streamStats.readNanos - beforeDecodeIoNs) / 1_000_000L
                    val decodeCpuMs = (decodeTotalMs - decodeIoMs).coerceAtLeast(0L)
                    val decodeBytes = streamStats.bytesRead - beforeDecodeBytes
                    val decodeCalls = streamStats.readCalls - beforeDecodeCalls
                    val exifIoMs = afterExifIoNs / 1_000_000L
                    val totalIoMs = streamStats.readNanos / 1_000_000L
                    VeLog.i("VE_PERF") {
                        "[native] SLOW thumb.img ext=$ext target=$targetSize src=${rawWidth}x$rawHeight " +
                            "sample=$inSampleSize exif=${exifMs}ms(io=${exifIoMs}ms,${afterExifBytes}B,might=${exifSniff.mightHaveExif},anim=${exifSniff.isAnimWebp},exifBit=${exifSniff.hasWebpExifBit}) " +
                            "decode=${decodeTotalMs}ms(io=${decodeIoMs}ms,cpu=${decodeCpuMs}ms,${decodeBytes}B/${decodeCalls}c) " +
                            "ioTotal=${totalIoMs}ms/${streamStats.bytesRead}B/${streamStats.readCalls}c resetFailed=$exifResetFailed total=${totalMs}ms"
                    }
                }
            }
            return outcome
        } catch (e: OutOfMemoryError) {
            // OutOfMemoryError is an Error, not an Exception: without this it
            // sails past every `catch (e: Exception)` up the stack and kills
            // the whole app instead of just failing this one decode.
            VeLog.w(TAG) { "Out of memory decoding ${rawWidth}x$rawHeight image" }
            return ImageThumbnailOutcome.Failure(
                ImageDecodeGuard.CODE_OUT_OF_MEMORY,
                "Not enough memory to decode image",
            )
        } finally {
            permit.close()
        }
    }

    /** Orients, fits and compresses an already-decoded [decoded] bitmap into
     *  the thumbnail result. [rawWidth]/[rawHeight] are the *source* image's
     *  size (not [decoded]'s, which may be a reduced-scale decode); the
     *  reported size has them swapped for sideways EXIF orientations. */
    private fun finishThumbnail(
        decoded: Bitmap,
        exifOrientation: Int,
        rawWidth: Int,
        rawHeight: Int,
        targetSize: Int,
        quality: Int,
        preserveAlpha: Boolean,
    ): ImageThumbnailOutcome {
        val orientationMatrix = exifOrientationMatrix(exifOrientation)
        val isSideways = exifOrientation == ExifInterface.ORIENTATION_ROTATE_90 ||
            exifOrientation == ExifInterface.ORIENTATION_ROTATE_270 ||
            exifOrientation == ExifInterface.ORIENTATION_TRANSPOSE ||
            exifOrientation == ExifInterface.ORIENTATION_TRANSVERSE
        val width = if (isSideways) rawHeight else rawWidth
        val height = if (isSideways) rawWidth else rawHeight

       return try {
            val scaleStart = PerfLog.begin()
            val srcW = decoded.width
            val srcH = decoded.height
            val maxDim = maxOf(srcW, srcH)
            val needsScale = maxDim > targetSize && maxDim > 0
            val scale = if (needsScale) targetSize.toFloat() / maxDim else 1f
            val scaledBitmap = if (needsScale && (srcW * scale < 1f || srcH * scale < 1f)) {
                val fitted = scaledToFit(decoded, targetSize)
                if (fitted != decoded) decoded.recycle()
                applyExifOrientation(fitted, orientationMatrix)
            } else {
                val combined = Matrix(orientationMatrix)
                if (needsScale) combined.preScale(scale, scale)
                if (combined.isIdentity) {
                    decoded
                } else {
                    Bitmap.createBitmap(decoded, 0, 0, srcW, srcH, combined, true).also {
                        if (it != decoded) decoded.recycle()
                    }
                }
            }
            PerfLog.end("thumb.img.orient_scale", scaleStart)

            val stream = ByteArrayOutputStream(32768)
            val format = if (preserveAlpha) {
                Bitmap.CompressFormat.WEBP
            } else {
                Bitmap.CompressFormat.JPEG
            }
            val encodeStart = PerfLog.begin()
            scaledBitmap.compress(format, quality.coerceIn(1, 100), stream)
            PerfLog.end("thumb.img.encode", encodeStart)
            val bytes = stream.toByteArray()
            scaledBitmap.recycle()

            ImageThumbnailOutcome.Success(bytes, width, height)
        } catch (e: OutOfMemoryError) {
            VeLog.w(TAG) { "Out of memory finishing ${rawWidth}x$rawHeight thumbnail" }
            ImageThumbnailOutcome.Failure(
                ImageDecodeGuard.CODE_OUT_OF_MEMORY,
                "Not enough memory to decode image",
            )
        }
    }

    /** DC-scan-only preview of a progressive JPEG (see [JpegDcPreview]), as a
     *  bitmap, or null if [header] isn't a progressive JPEG or the decoder
     *  can't handle the file. */
    private fun decodeProgressiveJpegDcPreview(
        header: ByteArray?,
        targetSize: Int,
        fileName: String,
        volId: Int,
        isLocalStorage: Boolean,
        localFile: java.io.File?,
    ): Bitmap? {
        if (header == null || ImageDecodeGuard.sniffJpeg(header)?.progressive != true) return null
        return try {
            openImageInputStream(fileName, volId, isLocalStorage, localFile).use { stream ->
                JpegDcPreview.decode(stream, targetSize)?.let { preview ->
                    Bitmap.createBitmap(preview.argb, preview.width, preview.height, Bitmap.Config.ARGB_8888)
                }
            }
        } catch (e: OutOfMemoryError) {
            VeLog.w(TAG) { "Out of memory building DC-scan preview" }
            null
        } catch (e: Exception) {
            VeLog.w(TAG) { "DC-scan preview failed: ${e.message}" }
            null
        }
    }

    private fun runImageThumbnail(
        call: MethodCall,
        result: MethodChannel.Result,
        onSuccess: (ImageThumbnailOutcome.Success) -> Any,
    ) {
        val uriString  = call.argument<String>("filePath")
        val fileName   = call.argument<String>("fileName")
        val targetSize = call.argument<Int>("targetSize") ?: 180
        val quality = call.argument<Int>("quality") ?: 70
        val isLocalStorage = call.argument<Boolean>("isLocalStorage") ?: false
        val preserveAlpha = call.argument<Boolean>("preserveAlpha") ?: false

        if (uriString == null || fileName == null) {
            result.invalidArgs("filePath and fileName required")
            return
        }

        val sentAtMs = call.argument<Number>("sentAtMs")?.toLong() ?: 0L
        val channelHopMs = if (VeLog.enabled && sentAtMs > 0L) {
            (System.currentTimeMillis() - sentAtMs).coerceAtLeast(0L)
        } else 0L
        val wallStartNs = if (VeLog.enabled) System.nanoTime() else 0L
        val enqueuedAt = PerfLog.begin()
        imageExecutor.execute {
            PerfLog.end("thumb.img.queue_wait", enqueuedAt)
            try {
                // Same isLocalStorage guard as runVideoThumbnail above, and
                // for the identical reason: uriString is the *container's*
                // URI for a mounted vault, not necessarily fileName's own
                // directly-openable document, so a bare content:// scheme
                // check isn't enough to say this is genuine raw-SAF
                // browsing.
                if (isLocalStorage && uriString.startsWith("content://")) {
                    val thumb = activity.safStorageManager.getThumbnail(
                        Uri.parse(uriString),
                        fileName,
                        targetSize,
                        quality,
                        isVideo = false,
                        preserveAlpha = preserveAlpha,
                    )
                    if (thumb != null) {
                        val bytes = thumb["bytes"] as ByteArray
                        val w = thumb["width"] as Int
                        val h = thumb["height"] as Int
                        activity.runOnUiThread {
                            result.success(onSuccess(ImageThumbnailOutcome.Success(bytes, w, h)))
                        }
                    } else {
                        activity.runOnUiThread { result.error("DECODE_FAILED", "Failed to extract SAF image thumbnail", null) }
                    }
                    return@execute
                }

                var volId = -1
                var localFile: java.io.File? = null
                if (isLocalStorage) {
                    val file = if (fileName.startsWith("/")) java.io.File(fileName) else java.io.File(uriString, fileName)
                    if (!file.exists()) {
                        activity.runOnUiThread {
                            result.error("NOT_FOUND", "Local file not found", null)
                        }
                        return@execute
                    }
                    localFile = file
                } else {
                    volId = ContainerSessionRegistry.getVolumeIdByUri(uriString)
                        ?: run {
                            activity.runOnUiThread { result.error("NOT_MOUNTED", "Container not mounted", null) }
                            return@execute
                        }
                }

                val preRunMs = if (wallStartNs != 0L) (System.nanoTime() - wallStartNs) / 1_000_000L else 0L
                val runStart = PerfLog.begin()
                val extracted = extractImageThumbnail(
                    fileName,
                    volId,
                    targetSize,
                    quality,
                    isLocalStorage,
                    localFile,
                    preserveAlpha,
                )
                PerfLog.end("thumb.img.run", runStart)
                val postStartNs = if (wallStartNs != 0L) System.nanoTime() else 0L
                val runMs = if (wallStartNs != 0L) (postStartNs - wallStartNs) / 1_000_000L - preRunMs else 0L
                when (val outcome = extracted) {
                    is ImageThumbnailOutcome.Success ->
                        activity.runOnUiThread {
                            if (postStartNs != 0L) {
                                val totalMs = (System.nanoTime() - wallStartNs) / 1_000_000L
                                if (totalMs >= 250L || channelHopMs >= 100L) {
                                    val uiDelayMs = (System.nanoTime() - postStartNs) / 1_000_000L
                                    val ext = fileName.substringAfterLast('.', "").lowercase()
                                    VeLog.i("VE_PERF") {
                                        "[native] SLOW thumb.img.wall ext=$ext local=$isLocalStorage target=$targetSize hop=${channelHopMs}ms pre=${preRunMs}ms run=${runMs}ms ui=${uiDelayMs}ms total=${totalMs}ms"
                                    }
                                }
                            }
                            result.success(onSuccess(outcome))
                        }
                    is ImageThumbnailOutcome.Failure ->
                        activity.runOnUiThread { result.error(outcome.code, outcome.message, null) }
                }
            } catch (e: OutOfMemoryError) {
                // Backstop for anything outside extractImageThumbnail (EXIF
                // read, the SAF thumbnail path, ...): fail this request, not
                // the process.
                VeLog.w(TAG) { "Image thumbnail request ran out of memory" }
                activity.runOnUiThread {
                    result.error(ImageDecodeGuard.CODE_OUT_OF_MEMORY, "Not enough memory to decode image", null)
                }
            } catch (e: Exception) {
                nativeOps.failOnUi(e, result)
            }
        }
    }

    fun handleGetImageThumbnail(call: MethodCall, result: MethodChannel.Result) {
        runImageThumbnail(call, result) { outcome -> outcome.bytes }
    }

    /** Same extraction as [handleGetImageThumbnail] (see
     *  [extractImageThumbnail]/[runImageThumbnail]); the only difference is
     *  the result shape: `{"bytes": ByteArray, "width": Int, "height": Int}`
     *  instead of a bare `ByteArray`. `width`/`height` are the *source*
     *  frame's bounds (from the `inJustDecodeBounds` pass that already runs
     *  to pick `inSampleSize`) — i.e. the true content aspect ratio, not the
     *  downscaled thumbnail's own dimensions (though scaledToFit preserves
     *  the ratio, so they agree up to rounding).
     *
     *  A second method rather than changing [handleGetImageThumbnail]'s
     *  return type, so the four existing callers that only want bytes
     *  (file grid, media viewer, playlist carousel) are unaffected. */
    fun handleGetImageThumbnailWithSize(call: MethodCall, result: MethodChannel.Result) {
        runImageThumbnail(call, result) { outcome ->
            mapOf(
                "bytes" to outcome.bytes,
                "width" to outcome.sourceWidth,
                "height" to outcome.sourceHeight,
            )
        }
    }

    /**
     * Header-only dimension probe for a *batch* of images, so the gallery can
     * lay a folder out with the right tile shapes before a single thumbnail
     * has been decoded.
     *
     * Reads only what [BitmapFactory]'s bounds pass and [ExifInterface] need
     * (a few KB per file, decrypted on the fly) -- no pixel decode, no
     * thumbnail, nothing cached or written anywhere. The result is
     * `[w0, h0, w1, h1, ...]`, one pair per requested name in the same order,
     * with `0, 0` for a file whose size could not be read (not an image this
     * device can parse, unreadable, or SAF-backed browsing, which has no
     * stream to open from here). Sizes are the *upright* ones: swapped when
     * the EXIF orientation turns the image sideways, exactly as
     * [finishThumbnail] reports them, so a tile is never laid out sideways.
     *
     * One executor task per batch (the caller sends modest batches and keeps
     * at most one in flight) so a large folder cannot flood [imageExecutor]
     * ahead of the thumbnail requests that are actually on screen.
     */
    fun handleProbeImageDimensions(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("filePath")
        val fileNames = call.argument<List<String>>("fileNames")
        val isLocalStorage = call.argument<Boolean>("isLocalStorage") ?: false

        if (uriString == null || fileNames == null) {
            result.invalidArgs("filePath and fileNames required")
            return
        }

       VideoThumbnailCoordinator.probeExecutor.execute {
            try {
                val out = IntArray(fileNames.size * 2)
                val safBacked = isLocalStorage && uriString.startsWith("content://")
                var volId = -1
                if (!isLocalStorage) {
                    volId = ContainerSessionRegistry.getVolumeIdByUri(uriString)
                        ?: run {
                            activity.runOnUiThread { result.error("NOT_MOUNTED", "Container not mounted", null) }
                            return@execute
                        }
                }
                if (!safBacked) {
                    for ((i, fileName) in fileNames.withIndex()) {
                        var localFile: java.io.File? = null
                        if (isLocalStorage) {
                            val file = if (fileName.startsWith("/")) java.io.File(fileName) else java.io.File(uriString, fileName)
                            if (!file.exists()) continue
                            localFile = file
                        }
                        val dims = probeImageDimensions(fileName, volId, isLocalStorage, localFile)
                        if (dims != null) {
                            out[i * 2] = dims.first
                            out[i * 2 + 1] = dims.second
                        }
                    }
                }
                activity.runOnUiThread { result.success(out) }
            } catch (e: Exception) {
                nativeOps.failOnUi(e, result)
            }
        }
    }

    /** Upright (width, height) of one image from its headers, or null. Blocking. */
    private fun probeImageDimensions(
        fileName: String,
        volId: Int,
        isLocalStorage: Boolean,
        localFile: java.io.File?,
    ): Pair<Int, Int>? {
        return try {
            var stream = openImageInputStream(fileName, volId, isLocalStorage, localFile)
            val markLimit = 1024 * 1024
            val exifOrientation = if (mightHaveExif(stream)) {
                val fastJpegOrientation = readJpegExifOrientation(stream)
                if (fastJpegOrientation != null) {
                    fastJpegOrientation
                } else {
                    stream.mark(markLimit)
                    val orientation = runCatching {
                        ExifInterface(stream).getAttributeInt(
                            ExifInterface.TAG_ORIENTATION,
                            ExifInterface.ORIENTATION_NORMAL,
                        )
                    }.getOrDefault(ExifInterface.ORIENTATION_NORMAL)
                    try {
                        stream.reset()
                    } catch (e: Exception) {
                        stream.close()
                        stream = openImageInputStream(fileName, volId, isLocalStorage, localFile)
                    }
                    orientation
                }
            } else {
                ExifInterface.ORIENTATION_NORMAL
            }
            val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            stream.use { BitmapFactory.decodeStream(it, null, options) }
            val rawWidth = options.outWidth
            val rawHeight = options.outHeight
            if (rawWidth <= 0 || rawHeight <= 0) return null
            val isSideways = exifOrientation == ExifInterface.ORIENTATION_ROTATE_90 ||
                exifOrientation == ExifInterface.ORIENTATION_ROTATE_270 ||
                exifOrientation == ExifInterface.ORIENTATION_TRANSPOSE ||
                exifOrientation == ExifInterface.ORIENTATION_TRANSVERSE
            if (isSideways) Pair(rawHeight, rawWidth) else Pair(rawWidth, rawHeight)
        } catch (e: Exception) {
            null
        }
    }

    /**
     * Same result as [extractImageThumbnail], but from image bytes already in
     * memory instead of a file or vault path. Used for images that live
     * *inside* another file -- a book's cover inside its ZIP -- and so have no
     * path of their own to hand to the stream-based decoder. Nothing is written
     * to disk.
     *
     * Goes through the same memory admission ([ImageDecodeGuard]), sample-size
     * choice, EXIF correction and scale/compress step ([finishThumbnail]) as an
     * ordinary image thumbnail, so a cover looks exactly like one and a huge
     * source is refused (or retried coarser) the same way instead of taking the
     * process down. Unlike the file-based path there is no progressive-JPEG
     * DC-scan fallback for an over-large source: that works from a stream, and
     * a cover that big simply gets no thumbnail.
     *
     * Decodes at full colour depth (the file path's RGB_565 saves memory but
     * bands on the gradients covers are full of), and flattens transparency
     * onto white since the output is JPEG, which would otherwise render it
     * black.
     *
     * Blocking; call from the image executor, never the main thread.
     *
     * @throws BytesThumbnailException
     */
    fun thumbnailFromImageBytes(data: ByteArray, targetSize: Int, quality: Int): BytesThumbnail {
        val bytesStart = PerfLog.begin()
        try {
        val exifOrientation = runCatching {
            ExifInterface(java.io.ByteArrayInputStream(data))
                .getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL)
        }.getOrDefault(ExifInterface.ORIENTATION_NORMAL)

        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(data, 0, data.size, bounds)
        val rawWidth = bounds.outWidth
        val rawHeight = bounds.outHeight
        if (rawWidth <= 0 || rawHeight <= 0) {
            throw BytesThumbnailException("DECODE_FAILED", "Failed to read image bounds")
        }

        // As in extractImageThumbnail: the header only matters (to spot a
        // progressive JPEG) when the worst-case estimate is already heavy.
        val header = if (rawWidth.toLong() * rawHeight.toLong() * ImageDecodeGuard.WORST_CASE_BYTES_PER_PIXEL >=
            ImageDecodeGuard.HEAVY_ESTIMATE_BYTES
        ) {
            data.copyOf(minOf(data.size, ImageDecodeGuard.HEADER_SNIFF_BYTES))
        } else {
            null
        }
        val permit = try {
            ImageDecodeGuard.admit(activity, rawWidth, rawHeight, header)
        } catch (e: ImageDecodeGuard.RefusedException) {
            VeLog.w(TAG) { "Not decoding ${rawWidth}x$rawHeight embedded image: ${e.message}" }
            throw BytesThumbnailException(e.code, e.message ?: "Image is too large to decode")
        }

        try {
            val inSampleSize = calculateInSampleSize(rawWidth, rawHeight, targetSize)
            fun decodeAt(sampleSize: Int): Bitmap? = BitmapFactory.decodeByteArray(
                data,
                0,
                data.size,
                BitmapFactory.Options().apply {
                    this.inSampleSize = sampleSize
                    inPreferredConfig = Bitmap.Config.ARGB_8888
                },
            )

            val decodedOrNull: Bitmap? = try {
                decodeAt(inSampleSize)
            } catch (e: OutOfMemoryError) {
                VeLog.w(TAG) { "OOM decoding ${rawWidth}x$rawHeight at sample $inSampleSize; retrying coarser" }
                System.gc()
                decodeAt(inSampleSize * 2)
            }
            val decoded = decodedOrNull
                ?: throw BytesThumbnailException("DECODE_FAILED", "Failed to decode image bytes")

            val opaque = if (decoded.hasAlpha()) {
                val flat = Bitmap.createBitmap(decoded.width, decoded.height, Bitmap.Config.ARGB_8888)
                Canvas(flat).apply {
                    drawColor(android.graphics.Color.WHITE)
                    drawBitmap(decoded, 0f, 0f, null)
                }
                decoded.recycle()
                flat
            } else {
                decoded
            }

            return when (val outcome = finishThumbnail(
                opaque, exifOrientation, rawWidth, rawHeight, targetSize, quality, preserveAlpha = false,
            )) {
                is ImageThumbnailOutcome.Success ->
                    BytesThumbnail(outcome.bytes, outcome.sourceWidth, outcome.sourceHeight)
                is ImageThumbnailOutcome.Failure ->
                    throw BytesThumbnailException(outcome.code, outcome.message)
            }
        } catch (e: OutOfMemoryError) {
            VeLog.w(TAG) { "Out of memory decoding ${rawWidth}x$rawHeight embedded image" }
            throw BytesThumbnailException(ImageDecodeGuard.CODE_OUT_OF_MEMORY, "Not enough memory to decode image")
        } finally {
            permit.close()
        }
        } finally {
            PerfLog.end("thumb.bytes.run", bytesStart)
        }
    }

    // calculateInSampleSize and scaledToFit live on [VideoThumbnailCoordinator], shared with the SAF
    // thumbnail pipeline in ContainerDocumentsProvider (each used to have its own copy). Small
    // forwarders keep the call sites in this class unchanged.
    private fun calculateInSampleSize(width: Int, height: Int, targetSize: Int): Int =
        VideoThumbnailCoordinator.calculateInSampleSize(width, height, targetSize)

    private fun scaledToFit(src: Bitmap, maxEdge: Int): Bitmap =
        VideoThumbnailCoordinator.scaledToFit(src, maxEdge)
}
