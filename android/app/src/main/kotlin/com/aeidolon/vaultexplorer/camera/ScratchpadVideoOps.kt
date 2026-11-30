package com.aeidolon.vaultexplorer.camera

import android.graphics.Bitmap
import android.graphics.Matrix
import android.media.MediaExtractor
import android.media.MediaMetadataRetriever
import com.aeidolon.vaultexplorer.VeLog
import java.io.ByteArrayOutputStream
import java.io.File
import javax.crypto.SecretKey

private const val TAG = "ScratchpadVideoOps"

/**
 * Video operations that read an encrypted Quick Capture scratchpad directly
 * (through [ScratchpadMediaDataSource]) rather than from a decrypted copy.
 */
object ScratchpadVideoOps {

    /** Length of the decrypted content, or -1 if there is no scratchpad for [token]. */
    fun plaintextSize(cacheDir: File, token: String): Long {
        val file = ScratchpadTransfer.scratchpadFile(cacheDir, token)
        if (!file.exists()) return -1L
        return maxOf(0L, file.length() - SCRATCHPAD_IV_BYTES)
    }

    /**
     * Cuts the scratchpad for [token] down to [startMs]..[endMs] and replaces
     * it with the result, re-encrypted under the same key (fresh IV). Returns
     * the new duration in milliseconds, or null on failure, in which case the
     * existing scratchpad is untouched.
     *
     * The muxer needs a seekable output file, so the trimmed MP4 exists in
     * plaintext in the app cache for exactly as long as it takes to encrypt
     * it; it is wiped as soon as the encryption has finished (or failed) and
     * on every other exit, and `vx_vid_trim_*` files are swept at startup if
     * the process dies in between. The *source* is never decrypted to disk.
     */
    fun trim(cacheDir: File, token: String, key: SecretKey, startMs: Long, endMs: Long): Long? {
        val current = ScratchpadTransfer.scratchpadFile(cacheDir, token)
        if (!current.exists() || startMs < 0L || endMs <= startMs) return null

        val plain = try {
            File.createTempFile(VaultVideoRecorder.TEMP_PREFIX + "trim_", VaultVideoRecorder.TEMP_SUFFIX, cacheDir)
        } catch (e: Exception) {
            VeLog.e(TAG, e) { "trim: could not create temp file" }
            return null
        }
        val next = ScratchpadTransfer.nextFile(cacheDir, token)
        val previous = ScratchpadTransfer.previousFile(cacheDir, token)
        var committed = false
        try {
            val source = ScratchpadMediaDataSource(current, key)
            val extractor = MediaExtractor()
            try {
                extractor.setDataSource(source)
                VaultVideoRecorder.muxTrimmedRange(extractor, plain, startMs, endMs)
            } finally {
                try { extractor.release() } catch (_: Exception) {}
                try { source.close() } catch (_: Exception) {}
            }
            val durationMs = readDurationMs(plain)

            val encrypted = ScratchpadTransfer.encryptFile(plain, next, key, token)
            // The plaintext is no longer needed whether or not that worked: on
            // failure the original scratchpad is still intact.
            VaultVideoRecorder.secureDeleteFile(plain)
            if (!encrypted) return null

            // Swap the replacement in. Both files are ciphertext in the same
            // directory, so each rename is atomic, and the original is only
            // dropped once the replacement is in its place. It is unlinked
            // rather than zero-filled on purpose: it is ciphertext whose key
            // is forgotten when this session ends (that is the erasure), and
            // a player still reading the old file must keep seeing valid data
            // until the review screen reopens it.
            previous.delete()
            if (!current.renameTo(previous)) return null
            if (!next.renameTo(current)) {
                previous.renameTo(current)
                return null
            }
            committed = true
            previous.delete()
            return durationMs
        } catch (e: Exception) {
            VeLog.e(TAG, e) { "trim failed" }
            return null
        } finally {
            VaultVideoRecorder.secureDeleteFile(plain)
            if (!committed) VaultVideoRecorder.secureDeleteFile(next)
        }
    }

    private fun readDurationMs(file: File): Long {
        val retriever = MediaMetadataRetriever()
        return try {
            retriever.setDataSource(file.absolutePath)
            retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull() ?: 0L
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "could not read trimmed duration" }
            0L
        } finally {
            try { retriever.release() } catch (_: Exception) {}
        }
    }

    /**
     * A JPEG of the frame at [timeUs], longest side [targetSize] pixels, for
     * the review filmstrip. Decoded from the encrypted scratchpad in memory.
     */
    fun frameJpeg(cacheDir: File, token: String, key: SecretKey, timeUs: Long, targetSize: Int, quality: Int): ByteArray? {
        val file = ScratchpadTransfer.scratchpadFile(cacheDir, token)
        if (!file.exists()) return null
        var source: ScratchpadMediaDataSource? = null
        val retriever = MediaMetadataRetriever()
        var frame: Bitmap? = null
        return try {
            source = ScratchpadMediaDataSource(file, key)
            retriever.setDataSource(source)
            val rotation = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_ROTATION)
                ?.toIntOrNull() ?: 0
            frame = retriever.getFrameAtTime(maxOf(0L, timeUs), MediaMetadataRetriever.OPTION_CLOSEST_SYNC)
                ?: retriever.frameAtTime
                ?: return null
            var bitmap: Bitmap = frame
            if (rotation != 0) {
                val rotated = Bitmap.createBitmap(
                    bitmap, 0, 0, bitmap.width, bitmap.height,
                    Matrix().apply { postRotate(rotation.toFloat()) }, true,
                )
                if (rotated !== bitmap) {
                    bitmap.recycle()
                    bitmap = rotated
                    frame = rotated
                }
            }
            val longest = maxOf(bitmap.width, bitmap.height)
            val scaled = if (targetSize > 0 && longest > targetSize) {
                val ratio = targetSize.toFloat() / longest
                Bitmap.createScaledBitmap(
                    bitmap,
                    maxOf(1, (bitmap.width * ratio).toInt()),
                    maxOf(1, (bitmap.height * ratio).toInt()),
                    true,
                )
            } else {
                bitmap
            }
            val out = ByteArrayOutputStream()
            scaled.compress(Bitmap.CompressFormat.JPEG, quality.coerceIn(1, 100), out)
            if (scaled !== bitmap) scaled.recycle()
            out.toByteArray()
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "frameJpeg failed" }
            null
        } finally {
            frame?.let { if (!it.isRecycled) it.recycle() }
            try { retriever.release() } catch (_: Exception) {}
            try { source?.close() } catch (_: Exception) {}
        }
    }
}
