package com.aeidolon.vaultexplorer.camera

import com.aeidolon.vaultexplorer.VeLog
import java.io.BufferedInputStream
import java.io.File
import java.io.FileInputStream
import javax.crypto.Cipher
import javax.crypto.SecretKey
import javax.crypto.spec.IvParameterSpec

private const val TAG = "ScratchpadTransfer"
internal const val SCRATCHPAD_FILE_PREFIX = "quickcapture_"
internal const val SCRATCHPAD_FILE_SUFFIX = ".enc"

/** Replacement being built next to a scratchpad (a trim). Same prefix/suffix, so an orphan sweep still finds it. */
internal const val SCRATCHPAD_NEXT_INFIX = ".next"

/** The previous version, kept for the instant between swapping in a replacement and wiping it. */
internal const val SCRATCHPAD_PREVIOUS_INFIX = ".prev"

/**
 * File-level operations on Quick Capture scratchpads (see
 * [ScratchpadKeyStore] for the keys and docs/architecture.md, "Capture-First
 * + Encrypted Scratchpad").
 *
 * Saving is a two-stage commit and this object only does the first stage:
 *
 *  1. [finalizeIntoVault] decrypts the scratchpad into the destination vault.
 *     It never deletes the scratchpad, whatever happens.
 *  2. The caller completes the vault-specific `finishWrite`, and only after
 *     that succeeds calls [destroy], which wipes the scratchpad and forgets
 *     its key.
 *
 * If either stage fails the encrypted original and its key stay, so the save
 * can be retried without recording again.
 */
object ScratchpadTransfer {

    fun scratchpadFile(cacheDir: File, token: String): File =
        File(cacheDir, "$SCRATCHPAD_FILE_PREFIX$token$SCRATCHPAD_FILE_SUFFIX")

    /** Where a replacement for [token]'s scratchpad is built. */
    internal fun nextFile(cacheDir: File, token: String): File =
        File(cacheDir, "$SCRATCHPAD_FILE_PREFIX$token$SCRATCHPAD_NEXT_INFIX$SCRATCHPAD_FILE_SUFFIX")

    internal fun previousFile(cacheDir: File, token: String): File =
        File(cacheDir, "$SCRATCHPAD_FILE_PREFIX$token$SCRATCHPAD_PREVIOUS_INFIX$SCRATCHPAD_FILE_SUFFIX")

    /**
     * Stage one of a save: decrypts [file] into the already-mounted vault at
     * [virtualPath]. Returns true only when every chunk was written and the
     * sink finished.
     *
     * The scratchpad is left exactly as it was, success or not. A failure can
     * leave a partial file at [virtualPath]; removing it is the caller's job
     * (it owns the vault session), and must happen before a retry.
     */
    fun finalizeIntoVault(file: File, key: SecretKey, volId: Int, virtualPath: String): Boolean {
        val totalStart = System.currentTimeMillis()
        VeLog.i(TAG) { "[PERF] finalizeIntoVault START: file=${file.length()} bytes, volId=$volId, path=$virtualPath" }

        val drainStart = System.currentTimeMillis()
        val ok = try {
            decryptAndDrain(file, key, VaultChunkWriter(volId, virtualPath))
        } catch (e: Exception) {
            VeLog.e(TAG, e) { "[PERF] finalizeIntoVault failed" }
            false
        }
        val drainDuration = System.currentTimeMillis() - drainStart
        VeLog.i(TAG) { "[PERF] decryptAndDrain completed in ${drainDuration}ms (ok=$ok)" }
        VeLog.i(TAG) { "[PERF] finalizeIntoVault TOTAL: ${System.currentTimeMillis() - totalStart}ms (scratchpad kept)" }
        return ok
    }

    internal fun decryptAndDrain(file: File, key: SecretKey, sink: ChunkSink): Boolean {
        if (!file.exists() || file.length() <= SCRATCHPAD_IV_BYTES) {
            VeLog.e(TAG) { "decryptAndDrain: scratchpad missing or too short" }
            return false
        }

        var chunkCount = 0
        var totalSinkWriteTime = 0L
        var maxSinkWriteTime = 0L

        BufferedInputStream(FileInputStream(file), 64 * 1024).use { bis ->
            val iv = ByteArray(SCRATCHPAD_IV_BYTES)
            if (bis.read(iv) != iv.size) return false

            val cipher = Cipher.getInstance(SCRATCHPAD_TRANSFORMATION)
            cipher.init(Cipher.DECRYPT_MODE, key, IvParameterSpec(iv))

            // 64KB buffers. By decrypting directly, we bypass CipherInputStream's
            // hardcoded 512-byte fragmentation and write true 64KB chunks to the vault.
            val inBuffer = ByteArray(64 * 1024)
            val outBuffer = ByteArray(64 * 1024)
            var bytesRead: Int

            while (bis.read(inBuffer).also { bytesRead = it } != -1) {
                if (bytesRead > 0) {
                    val outLen = cipher.update(inBuffer, 0, bytesRead, outBuffer, 0)
                    if (outLen > 0) {
                        chunkCount++
                        val chunk = if (outLen == outBuffer.size) outBuffer else outBuffer.copyOf(outLen)
                        val writeStart = System.currentTimeMillis()
                        val wrote = sink.write(chunk)
                        val writeElapsed = System.currentTimeMillis() - writeStart
                        totalSinkWriteTime += writeElapsed
                        if (writeElapsed > maxSinkWriteTime) maxSinkWriteTime = writeElapsed
                        if (!wrote) {
                            VeLog.e(TAG) { "[PERF] sink.write failed on chunk #$chunkCount" }
                            return false
                        }
                    }
                }
            }

            val finalBytes = cipher.doFinal()
            if (finalBytes != null && finalBytes.isNotEmpty()) {
                chunkCount++
                if (!sink.write(finalBytes)) {
                    return false
                }
            }
        }

        val finishStart = System.currentTimeMillis()
        val finished = sink.finish()
        val finishElapsed = System.currentTimeMillis() - finishStart

        VeLog.i(TAG) {
            "[PERF] decryptAndDrain stats: $chunkCount chunks, total vault write time=${totalSinkWriteTime}ms " +
            "(avg=${if (chunkCount > 0) totalSinkWriteTime / chunkCount else 0}ms/chunk, max=${maxSinkWriteTime}ms), " +
            "sink.finish()=${finishElapsed}ms"
        }
        return finished
    }

    /**
     * Encrypts the plaintext file [source] into [destination] under [key],
     * leaving [source] untouched (the caller wipes it once this returns true
     * and not before: a failed encryption must never cost the only copy).
     * A partial [destination] is removed on failure.
     */
    internal fun encryptFile(source: File, destination: File, key: SecretKey, token: String?): Boolean {
        val writer = ScratchpadChunkWriter(destination, key, token)
        val ok = try {
            VaultVideoRecorder.streamFileToSink(source, writer)
        } catch (e: Exception) {
            VeLog.e(TAG, e) { "encryptFile failed" }
            false
        }
        if (!ok) {
            writer.abort()
            VaultVideoRecorder.secureDeleteFile(destination)
        }
        return ok
    }

    /**
     * Ends a scratchpad for good: forgets its key, then wipes its file (and
     * any half-built replacement or previous version). Used after a
     * successful save and on discard; it is deliberately the only way a
     * scratchpad's key is dropped, so a failed save can always be retried.
     * Safe to call for a token that is already gone.
     *
     * The key goes first: from that instant the ciphertext is unreadable by
     * anyone, and the zero-fill of a large file that follows is only extra
     * hygiene (see [wipeFiles], which callers that must not wait for it can
     * run on their own).
     */
    fun destroy(cacheDir: File, token: String) {
        ScratchpadKeyStore.forget(token)
        wipeFiles(cacheDir, token)
    }

    /** Zero-fills and deletes every file of [token]'s scratchpad. Does not touch the key. */
    fun wipeFiles(cacheDir: File, token: String) {
        VaultVideoRecorder.secureDeleteFile(scratchpadFile(cacheDir, token))
        VaultVideoRecorder.secureDeleteFile(nextFile(cacheDir, token))
        VaultVideoRecorder.secureDeleteFile(previousFile(cacheDir, token))
    }

    /** Wipes one scratchpad file by name (no key involved). */
    fun discard(file: File) {
        VaultVideoRecorder.secureDeleteFile(file)
    }

    /**
     * Wipes scratchpad files that no live key can open: left by a previous
     * process (keys are RAM-only and die with it) or by an interrupted trim.
     * A file whose key is still held in this process belongs to a capture in
     * progress -- another activity of this app may have started, and its
     * sweep must not touch it.
     */
    fun sweepOrphaned(cacheDir: File?): Int {
        val dir = cacheDir ?: return 0
        val orphans = dir.listFiles { f ->
            f.isFile && f.name.startsWith(SCRATCHPAD_FILE_PREFIX) && f.name.endsWith(SCRATCHPAD_FILE_SUFFIX)
        } ?: return 0
        var wiped = 0
        for (file in orphans) {
            val token = file.name.removePrefix(SCRATCHPAD_FILE_PREFIX).substringBefore('.')
            if (ScratchpadKeyStore.isLive(token)) continue
            if (VaultVideoRecorder.secureDeleteFile(file)) wiped++
        }
        if (wiped > 0) {
            VeLog.i(TAG) { "sweepOrphaned: wiped $wiped orphaned scratchpad file(s)" }
        }
        return wiped
    }
}
