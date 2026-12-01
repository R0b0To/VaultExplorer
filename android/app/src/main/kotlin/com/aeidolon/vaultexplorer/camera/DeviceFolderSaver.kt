package com.aeidolon.vaultexplorer.camera

import android.content.Context
import android.net.Uri
import androidx.documentfile.provider.DocumentFile
import com.aeidolon.vaultexplorer.VeLog
import java.io.BufferedOutputStream
import java.io.File
import java.io.OutputStream
import javax.crypto.SecretKey

private const val TAG = "DeviceFolderSaver"

/**
 * Writes a Quick Capture result as an ordinary, **unencrypted** file into a
 * folder the person picked on the device (via the Storage Access Framework, so
 * no storage permission is involved).
 *
 * This is the one place Quick Capture knowingly puts plaintext on shared
 * storage. It exists because the person asked for it ("I have no time to
 * unlock anything, just put it in my gallery folder"), it is off until they
 * turn it on and pick a folder in Quick Capture settings, and the save sheet
 * says plainly what it does. It never runs for a capture the person sent to a
 * vault or to app storage.
 *
 * Like the vault save, it writes only. The scratchpad (and its RAM key) stays
 * until the caller has seen this succeed and discards it, so a failed write
 * can be retried or sent somewhere else without recording again; a partial
 * file is removed here.
 */
object DeviceFolderSaver {

    /**
     * The picked folder, if the persisted write grant is still there and the
     * folder still exists. Null otherwise -- a folder that was deleted, or
     * whose grant the system revoked, must fail the save loudly rather than
     * quietly writing somewhere else.
     */
    fun resolveFolder(context: Context, treeUri: String): DocumentFile? {
        return try {
            val uri = Uri.parse(treeUri)
            val granted = context.contentResolver.persistedUriPermissions.any {
                it.isWritePermission && it.uri.toString() == uri.toString()
            }
            if (!granted) return null
            val folder = DocumentFile.fromTreeUri(context, uri) ?: return null
            if (folder.exists() && folder.isDirectory && folder.canWrite()) folder else null
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "resolveFolder failed" }
            null
        }
    }

    /** True when [treeUri] can be written to right now. */
    fun isUsable(context: Context, treeUri: String): Boolean = resolveFolder(context, treeUri) != null

    fun writeBytes(context: Context, treeUri: String, displayName: String, mimeType: String, bytes: ByteArray): Boolean =
        writeWith(context, treeUri, displayName, mimeType) { sink ->
            sink.write(bytes) && sink.finish()
        }

    /** Decrypts the scratchpad [file] with [key] straight into the new document (no plaintext temp file). */
    fun writeScratchpad(
        context: Context,
        treeUri: String,
        displayName: String,
        mimeType: String,
        file: File,
        key: SecretKey,
    ): Boolean = writeWith(context, treeUri, displayName, mimeType) { sink ->
        ScratchpadTransfer.decryptAndDrain(file, key, sink)
    }

    /** Copies the plaintext file [file] (a recording that could not be encrypted) into the new document. */
    fun writePlainFile(context: Context, treeUri: String, displayName: String, mimeType: String, file: File): Boolean =
        writeWith(context, treeUri, displayName, mimeType) { sink ->
            file.inputStream().use { input ->
                val buffer = ByteArray(64 * 1024)
                var ok = true
                while (ok) {
                    val read = input.read(buffer)
                    if (read < 0) break
                    ok = sink.write(if (read == buffer.size) buffer else buffer.copyOf(read))
                }
                ok
            } && sink.finish()
        }

    private fun writeWith(
        context: Context,
        treeUri: String,
        displayName: String,
        mimeType: String,
        body: (ChunkSink) -> Boolean,
    ): Boolean {
        val folder = resolveFolder(context, treeUri) ?: return false
        val document = try {
            folder.createFile(mimeType, displayName)
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "createFile failed" }
            null
        } ?: return false

        val ok = try {
            val raw = context.contentResolver.openOutputStream(document.uri, "wt")
            if (raw == null) {
                false
            } else {
                BufferedOutputStream(raw, 64 * 1024).use { out ->
                    body(StreamChunkSink(out))
                }
            }
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "write failed" }
            false
        }
        if (!ok) {
            try {
                document.delete()
            } catch (e: Exception) {
                VeLog.w(TAG, e) { "could not remove the partial document" }
            }
        }
        return ok
    }

    /** Adapts an [OutputStream] to the chunk interface the decrypting drain writes to. */
    private class StreamChunkSink(private val out: OutputStream) : ChunkSink {
        override fun write(data: ByteArray): Boolean = try {
            out.write(data)
            true
        } catch (e: Exception) {
            false
        }

        override fun finish(): Boolean = try {
            out.flush()
            true
        } catch (e: Exception) {
            false
        }
    }
}
