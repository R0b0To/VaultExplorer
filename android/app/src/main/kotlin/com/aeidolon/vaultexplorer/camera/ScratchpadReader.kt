package com.aeidolon.vaultexplorer.camera

import android.media.MediaDataSource
import java.io.Closeable
import java.io.File
import java.io.IOException
import java.io.RandomAccessFile
import javax.crypto.Cipher
import javax.crypto.SecretKey
import javax.crypto.spec.IvParameterSpec

/**
 * Prefix of the opaque handle Dart keeps for an encrypted Quick Capture
 * video: `scratchpad://<token>/<version>`. The handle stands in for a file
 * path everywhere a video is passed around (player, thumbnails, discard), so
 * no plaintext path ever exists for it. The `<version>` only changes when the
 * scratchpad is replaced (a trim), so that a player holding the old handle
 * knows to reopen.
 */
internal const val SCRATCHPAD_HANDLE_PREFIX = "scratchpad://"

private const val SCRATCHPAD_TOKEN_LENGTH = 32

/** Tokens are 16 random bytes as lowercase hex (see [ScratchpadKeyStore.createSession]). */
internal fun isValidScratchpadToken(token: String): Boolean =
    token.length == SCRATCHPAD_TOKEN_LENGTH &&
        token.all { it in '0'..'9' || it in 'a'..'f' }

/** The token inside a `scratchpad://<token>/<version>` handle, or null if [handle] is not one. */
internal fun scratchpadTokenOf(handle: String): String? {
    if (!handle.startsWith(SCRATCHPAD_HANDLE_PREFIX)) return null
    val token = handle.substring(SCRATCHPAD_HANDLE_PREFIX.length)
        .substringBefore('/')
        .substringBefore('?')
    return token.takeIf { isValidScratchpadToken(it) }
}

/**
 * AES-CTR is a seekable stream cipher: the keystream for byte N depends only
 * on the IV and N / 16, so any range of the scratchpad can be decrypted
 * without reading what comes before it. That is what lets the review player,
 * the filmstrip and the trimmer read the encrypted scratchpad directly
 * instead of working from a plaintext copy.
 */
internal object ScratchpadCtr {
    /** A cipher positioned so that its next output byte is plaintext byte [plainOffset]. */
    fun cipherAt(key: SecretKey, iv: ByteArray, plainOffset: Long): Cipher {
        require(plainOffset >= 0) { "negative offset" }
        val counter = addToCounter(iv, plainOffset / 16)
        val cipher = Cipher.getInstance(SCRATCHPAD_TRANSFORMATION)
        cipher.init(Cipher.DECRYPT_MODE, key, IvParameterSpec(counter))
        val skip = (plainOffset % 16).toInt()
        if (skip > 0) cipher.update(ByteArray(skip))
        return cipher
    }

    /** [iv] + [blocks] as a 128-bit big-endian integer (wrapping), which is how CTR advances its counter. */
    fun addToCounter(iv: ByteArray, blocks: Long): ByteArray {
        val out = iv.copyOf()
        var carry = blocks
        var i = out.size - 1
        while (i >= 0 && carry != 0L) {
            val sum = (out[i].toInt() and 0xFF) + (carry and 0xFF).toInt()
            out[i] = sum.toByte()
            carry = (carry ushr 8) + (sum ushr 8)
            i--
        }
        return out
    }
}

/**
 * Random-access reader over a scratchpad file written by
 * [ScratchpadChunkWriter] (`[16-byte IV][AES-256-CTR ciphertext]`). Reads
 * decrypt in memory only; nothing is ever written back to disk.
 *
 * Sequential reads keep one streaming cipher going; a seek re-keys it at the
 * new offset. Thread-safe (calls are serialised).
 */
class ScratchpadReader(file: File, private val key: SecretKey) : Closeable {
    private val raf = RandomAccessFile(file, "r")
    private val iv = ByteArray(SCRATCHPAD_IV_BYTES)

    /** Length of the decrypted content in bytes. */
    val size: Long

    private val chunk = ByteArray(64 * 1024)
    private var cipher: Cipher? = null
    private var cipherPosition = -1L

    init {
        val length = raf.length()
        if (length < SCRATCHPAD_IV_BYTES) {
            raf.close()
            throw IOException("scratchpad too short")
        }
        try {
            raf.seek(0)
            raf.readFully(iv)
        } catch (e: Exception) {
            raf.close()
            throw e
        }
        size = length - SCRATCHPAD_IV_BYTES
    }

    /** Decrypts up to [length] bytes at plaintext [position]; returns the count, or -1 at/after the end. */
    @Synchronized
    fun readAt(position: Long, dst: ByteArray, dstOffset: Int, length: Int): Int {
        if (length <= 0) return 0
        if (position < 0 || position >= size) return -1
        val wanted = minOf(length.toLong(), size - position).toInt()
        var done = 0
        while (done < wanted) {
            val at = position + done
            val n = minOf(wanted - done, chunk.size)
            raf.seek(SCRATCHPAD_IV_BYTES + at)
            val read = raf.read(chunk, 0, n)
            if (read <= 0) break
            val c = if (cipher != null && cipherPosition == at) {
                cipher!!
            } else {
                ScratchpadCtr.cipherAt(key, iv, at).also { cipher = it }
            }
            val produced = c.update(chunk, 0, read, dst, dstOffset + done)
            if (produced != read) throw IOException("unexpected cipher output length")
            cipherPosition = at + read
            done += read
        }
        return if (done == 0) -1 else done
    }

    @Synchronized
    override fun close() {
        cipher = null
        try {
            raf.close()
        } catch (_: Exception) {
        }
    }
}

/**
 * [MediaDataSource] over an encrypted scratchpad, for the platform's
 * `MediaExtractor` / `MediaMetadataRetriever` (trimming, filmstrip frames,
 * the scrub-preview decoder), which can read straight from it.
 */
class ScratchpadMediaDataSource(file: File, key: SecretKey) : MediaDataSource() {
    private val reader = ScratchpadReader(file, key)

    override fun getSize(): Long = reader.size

    override fun readAt(position: Long, buffer: ByteArray, offset: Int, size: Int): Int =
        reader.readAt(position, buffer, offset, size)

    override fun close() = reader.close()
}
