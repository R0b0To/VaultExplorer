package com.aeidolon.vaultexplorer.streaming

import android.content.ContentProvider
import android.content.ContentValues
import android.content.Context
import android.database.Cursor
import android.database.MatrixCursor
import android.net.Uri
import android.os.Handler
import android.os.HandlerThread
import android.os.ParcelFileDescriptor
import android.os.storage.StorageManager
import android.provider.OpenableColumns
import com.aeidolon.vaultexplorer.MimeTypeHelper
import com.aeidolon.vaultexplorer.VeLog
import com.aeidolon.vaultexplorer.container.ContainerFileSystem
import com.aeidolon.vaultexplorer.container.ProxyFdReadahead
import com.aeidolon.vaultexplorer.container.ReadOnlyStreamCallback
import com.aeidolon.vaultexplorer.saf.VaultPathUtils
import java.io.FileNotFoundException
import java.security.SecureRandom
import java.util.concurrent.ConcurrentHashMap

class VaultStreamProvider : ContentProvider() {
    companion object {
        private const val TAG = "VaultStreamProvider"
        const val AUTHORITY = "com.aeidolon.vaultexplorer.stream"
        private const val STREAM_TIMEOUT_MS = 300_000L // 5 minutes validity
        private const val MAX_CONCURRENT_STREAMS = 16
        private val secureRandom = SecureRandom()

        data class StreamSession(
            val volId: Int,
            val vaultPath: String,
            val fileSize: Long,
            val displayName: String,
            val mimeType: String,
            val createdAt: Long,
        )

        private val activeSessions = ConcurrentHashMap<String, StreamSession>()

        fun registerStream(volId: Int, vaultPath: String): Uri? {
            purgeExpired()
            if (activeSessions.size >= MAX_CONCURRENT_STREAMS) {
                VeLog.w(TAG) { "Max concurrent streams ($MAX_CONCURRENT_STREAMS) reached" }
                return null
            }
            val size = ContainerFileSystem.getFileSize(volId, vaultPath)
            if (size < 0) {
                VeLog.w(TAG) { "Cannot stream non-existent file: $vaultPath in volId=$volId" }
                return null
            }
            val displayName = VaultPathUtils.nameOf(VaultPathUtils.normalize(vaultPath))
            val mimeType = MimeTypeHelper.getMimeType(displayName) ?: "application/octet-stream"
            val tokenBytes = ByteArray(16)
            secureRandom.nextBytes(tokenBytes)
            val token = tokenBytes.joinToString("") { "%02x".format(it) }
            val session = StreamSession(
                volId = volId,
                vaultPath = vaultPath,
                fileSize = size,
                displayName = displayName,
                mimeType = mimeType,
                createdAt = System.currentTimeMillis(),
            )
            activeSessions[token] = session
            return Uri.parse("content://$AUTHORITY/stream/$token")
        }

        fun purgeExpired() {
            val now = System.currentTimeMillis()
            val iterator = activeSessions.entries.iterator()
            while (iterator.hasNext()) {
                val entry = iterator.next()
                if (now - entry.value.createdAt > STREAM_TIMEOUT_MS) {
                    iterator.remove()
                }
            }
        }
    }

    override fun onCreate(): Boolean = true

    override fun openFile(uri: Uri, mode: String): ParcelFileDescriptor {
        if (mode != "r") {
            throw SecurityException("VaultStreamProvider only supports read mode ('r')")
        }
        val token = uri.lastPathSegment
            ?: throw FileNotFoundException("Invalid stream URI: missing token")
        val session = activeSessions[token]
            ?: throw FileNotFoundException("Stream session not found or has expired")
        if (System.currentTimeMillis() - session.createdAt > STREAM_TIMEOUT_MS) {
            activeSessions.remove(token)
            throw FileNotFoundException("Stream session has expired")
        }

        val storageManager = context?.getSystemService(Context.STORAGE_SERVICE) as? StorageManager
            ?: throw FileNotFoundException("Could not obtain StorageManager")

        val handlerThread = HandlerThread("vault_stream_${session.volId}_${System.nanoTime()}").apply { start() }
        val handler = Handler(handlerThread.looper)

        return try {
            val callback = ReadOnlyStreamCallback(session.volId, session.vaultPath, session.fileSize, handlerThread, TAG)
            ProxyFdReadahead.disable(
                storageManager.openProxyFileDescriptor(
                    ParcelFileDescriptor.MODE_READ_ONLY, callback, handler
                )
            )
        } catch (e: Exception) {
            handlerThread.quitSafely()
            VeLog.e(TAG, e) { "Failed to open proxy file descriptor for ${session.vaultPath}" }
            throw FileNotFoundException("Failed to open stream: ${e.message}")
        }
    }

    override fun getType(uri: Uri): String? {
        val token = uri.lastPathSegment ?: return null
        return activeSessions[token]?.mimeType ?: "application/octet-stream"
    }

    override fun query(
        uri: Uri,
        projection: Array<out String>?,
        selection: String?,
        selectionArgs: Array<out String>?,
        sortOrder: String?
    ): Cursor {
        val token = uri.lastPathSegment
            ?: throw FileNotFoundException("Invalid stream URI")
        val session = activeSessions[token]
            ?: throw FileNotFoundException("Stream session not found")
        val cols = projection ?: arrayOf(
            OpenableColumns.DISPLAY_NAME,
            OpenableColumns.SIZE
        )
        val cursor = MatrixCursor(cols, 1)
        val row = cursor.newRow()
        for (col in cols) {
            when (col) {
                OpenableColumns.DISPLAY_NAME -> row.add(session.displayName)
                OpenableColumns.SIZE -> row.add(session.fileSize)
                else -> row.add(null)
            }
        }
        return cursor
    }

    override fun insert(uri: Uri, values: ContentValues?): Uri? =
        throw UnsupportedOperationException("Insert not supported on VaultStreamProvider")
    override fun update(uri: Uri, values: ContentValues?, selection: String?, selectionArgs: Array<out String>?): Int =
        throw UnsupportedOperationException("Update not supported on VaultStreamProvider")
    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<out String>?): Int =
        throw UnsupportedOperationException("Delete not supported on VaultStreamProvider")
}
