package com.aeidolon.vaultexplorer.camera

import com.aeidolon.vaultexplorer.VeLog
import java.io.BufferedOutputStream
import java.io.File
import java.io.FileOutputStream
import java.security.SecureRandom
import javax.crypto.Cipher
import javax.crypto.SecretKey
import javax.crypto.spec.IvParameterSpec

private const val TAG = "ScratchpadChunkWriter"

// AES-CTR uses a 16-byte IV and true streaming without buffering. It is also
// seekable, which [ScratchpadReader] relies on to play and trim the scratchpad
// without a plaintext copy. CTR is not authenticated: the scratchpad is a
// short-lived local cache under a RAM-only key, not an integrity boundary.
internal const val SCRATCHPAD_IV_BYTES = 16
internal const val SCRATCHPAD_TRANSFORMATION = "AES/CTR/NoPadding"

/**
 * Encrypts everything written to it into [file] as `[IV][ciphertext]`.
 *
 * The file is opened on the first [write] (or [finish]), not at construction:
 * the camera session registers a writer when a recording starts, long before
 * anything is encrypted, and a recording that is aborted must not leave an
 * open file handle or an IV-only file behind.
 *
 * [finish] flushes and fsyncs before returning true, because callers wipe the
 * plaintext source as soon as it succeeds.
 *
 * [token] is the scratchpad session this file belongs to, so the camera
 * session can hand Dart a handle for it (see [SCRATCHPAD_HANDLE_PREFIX]).
 */
class ScratchpadChunkWriter(
    val file: File,
    private val key: SecretKey,
    val token: String? = null,
) : ChunkSink {
    private var raw: FileOutputStream? = null
    private var out: BufferedOutputStream? = null
    private var cipher: Cipher? = null
    private var closed = false
    private var aborted = false

    private fun openIfNeeded() {
        if (out != null) return
        val stream = FileOutputStream(file)
        try {
            val buffered = BufferedOutputStream(stream, 64 * 1024)
            val iv = ByteArray(SCRATCHPAD_IV_BYTES).also { SecureRandom().nextBytes(it) }
            buffered.write(iv)
            val c = Cipher.getInstance(SCRATCHPAD_TRANSFORMATION)
            c.init(Cipher.ENCRYPT_MODE, key, IvParameterSpec(iv))
            raw = stream
            out = buffered
            cipher = c
        } catch (e: Exception) {
            try { stream.close() } catch (_: Exception) {}
            throw e
        }
    }

    override fun write(data: ByteArray): Boolean {
        if (closed) return false
        return try {
            openIfNeeded()
            val encrypted = cipher!!.update(data)
            if (encrypted != null && encrypted.isNotEmpty()) out!!.write(encrypted)
            true
        } catch (e: Exception) {
            VeLog.e(TAG, e) { "write failed" }
            false
        }
    }

    override fun finish(): Boolean {
        if (closed) return !aborted
        closed = true
        return try {
            openIfNeeded()
            val tail = cipher!!.doFinal()
            if (tail != null && tail.isNotEmpty()) out!!.write(tail)
            out!!.flush()
            raw!!.fd.sync()
            out!!.close()
            true
        } catch (e: Exception) {
            VeLog.e(TAG, e) { "finish failed" }
            abort()
            false
        }
    }

    /** Closes the file without finishing it. The caller deletes the partial file. */
    fun abort() {
        closed = true
        aborted = true
        try { out?.close() } catch (_: Exception) {}
        try { raw?.close() } catch (_: Exception) {}
        out = null
        raw = null
        cipher = null
    }
}
