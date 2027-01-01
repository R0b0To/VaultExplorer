package com.aeidolon.vaultexplorer.container

import android.content.Context
import android.os.Handler
import android.os.HandlerThread
import android.os.ProxyFileDescriptorCallback
import android.provider.DocumentsContract
import android.system.ErrnoException
import android.system.OsConstants
import java.io.FileNotFoundException
import com.aeidolon.vaultexplorer.DocumentId
import com.aeidolon.vaultexplorer.VeLog

/**
 * Zero-copy proxy-file-descriptor bridge onto a decrypted container/vault
 * stream. Originally lived as an inner class of [ContainerDocumentsProvider];
 * pulled out to a top-level class (taking [context] explicitly instead of
 * capturing it implicitly) so [ContainerShareProvider] can reuse the exact
 * same read/write/cache logic instead of duplicating it.
 *
 * Both callers stream decrypted bytes straight out of [ContainerFileSystem]
 * on every read; nothing is ever written to disk here.
 *
 * A vault lock can revoke the descriptor while the other app still holds it
 * (see [ContainerDocumentIoRegistry]). From then on every read and write
 * fails with EIO, so [handlerThread] stays alive until the app closes it.
 *
 * [context] is only touched from the write-completion notifyChange calls in
 * [onRelease], which never run for a read-only (isWrite=false) instance --
 * the only kind [ContainerShareProvider] ever creates.
 */
class ContainerProxyCallback(
    private val context: Context?,
    private val volId: Int,
    private val fatPath: String,
    private val isWrite: Boolean,
    private val handlerThread: HandlerThread,
    private val ioLease: ContainerDocumentIoRegistry.HandleLease,
    /** The mode the document was opened with ("r", "w", "wt", "wa", "rw", "rwt"). */
    private val mode: String = if (isWrite) "w" else "r",
) : ProxyFileDescriptorCallback() {

    companion object {
        private const val TAG = "ContainerProxyCallback"
    }

    private var hasChanges = false
    // Only touched on [handlerThread] once the constructor has returned.
    private var sessionClosed = false
    private var fileSizeCached: Long = -1L
    private var streamPtr: Long = 0L

    // 1 MB Read-Ahead Cache
    private val isCacheEnabled = !isWrite
    private val readCacheCapacity = 1024 * 1024
    private val readCache = if (isCacheEnabled) ByteArray(readCacheCapacity) else null
    private var readCacheOffset: Long = -1L
    private var readCacheLength: Int = 0

    // 2 MB Write-Behind Cache
    private val writeCacheCapacity = 2 * 1024 * 1024
    private val writeCache = if (isWrite) ByteArray(writeCacheCapacity) else null
    private var writeCacheOffset: Long = -1L
    private var writeCacheLength: Int = 0

    // Null for a read-only descriptor. Set once in the constructor.
    private var writer: ProxyWriter? = null

    private inner class ContainerStore : ProxyStore {
        override fun size(): Long = ContainerFileSystem.getFileSize(volId, fatPath)

        override fun read(offset: Long, length: Int): ByteArray? =
            ContainerFileSystem.readFileChunk(volId, fatPath, offset, length)

        override fun writeChunk(offset: Long, data: ByteArray): Boolean =
            ContainerFileSystem.writeFileChunk(volId, fatPath, offset, data)

        override fun writeAt(offset: Long, data: ByteArray): Boolean =
            ContainerFileSystem.writeFileAt(volId, fatPath, offset, data)

        override fun truncate(size: Long): Boolean = ContainerFileSystem.truncateFile(volId, fatPath, size)

        override fun finish(): Boolean =
            ContainerFileSystem.withWriteLock(volId) { ContainerEngine.finishWrite(fatPath, volId) }
    }

    init {
        try {
            ContainerFileSystem.withReadLock(volId) {
                fileSizeCached = ContainerFileSystem.getFileSize(volId, fatPath)
                if (fileSizeCached < 0) fileSizeCached = 0L
                if (!isWrite) {
                    streamPtr = ContainerFileSystem.openStream(volId, fatPath)
                } else {
                    writer = ProxyWriter(ContainerStore(), ContainerFileSystem.supportsInPlaceWrites(volId), mode)
                }
            }
            VeLog.d(TAG) { "ContainerProxyCallback initialized for $fatPath (isWrite=$isWrite, initialSize=$fileSizeCached)" }
            val handler = Handler(handlerThread.looper)
            ioLease.setRevoker(writable = isWrite) { isStillIdle ->
                handler.post { if (isStillIdle()) revoke() }
            }
        } catch (e: Exception) {
            VeLog.e(TAG, e) { "Container stream init failed for $fatPath: ${e.message}" }
            handlerThread.quitSafely()
            throw FileNotFoundException("Container stream init failed for $fatPath: ${e.message}")
        }
    }

    private fun <T> asErrno(operation: String, block: () -> T): T = try {
        block()
    } catch (e: ProxyWriteException) {
        VeLog.w(TAG) { "$operation refused for $fatPath (mode=$mode): ${e.error}" }
        throw ErrnoException(
            operation,
            when (e.error) {
                ProxyWriteError.NOT_SEQUENTIAL -> OsConstants.ESPIPE
                ProxyWriteError.TOO_LARGE_TO_EDIT -> OsConstants.EFBIG
                ProxyWriteError.IO -> OsConstants.EIO
            },
        )
    }

    private val bufferedEnd: Long?
        get() = if (writeCacheLength > 0) writeCacheOffset + writeCacheLength else null

    private fun flushWriteCache() {
        val target = writer ?: return
        if (writeCache != null && writeCacheLength > 0) {
            val chunk = writeCache.copyOf(writeCacheLength)
            try {
                asErrno("flushWriteCache") { target.write(writeCacheOffset, chunk) }
            } finally {
                chunk.fill(0)
            }
            writeCacheLength = 0
            writeCacheOffset = -1L
        }
    }

    override fun onGetSize(): Long {
        val target = writer ?: return fileSizeCached
        return maxOf(target.size, bufferedEnd ?: 0L)
    }

    override fun onRead(offset: Long, size: Int, data: ByteArray): Int {
        requireOpen("onRead")
        writer?.let { target ->
            flushWriteCache()
            return asErrno("onRead") { target.read(offset, size, data) }
        }
        if (offset >= fileSizeCached || streamPtr == 0L) return 0
        val readSize = minOf(size.toLong(), fileSizeCached - offset).toInt()
        if (readSize <= 0) return 0

        if (readCache != null) {
            if (offset >= readCacheOffset && offset + readSize <= readCacheOffset + readCacheLength) {
                val relativeOffset = (offset - readCacheOffset).toInt()
                System.arraycopy(readCache, relativeOffset, data, 0, readSize)
                return readSize
            }

            if (readSize <= readCacheCapacity) {
                val fetchSize = minOf(readCacheCapacity.toLong(), fileSizeCached - offset).toInt()
                val actualRead = ContainerFileSystem.withReadLock(volId) {
                    ContainerFileSystem.readStream(volId, streamPtr, offset, readCache, fetchSize)
                }
                if (actualRead < 0) throw ErrnoException("onRead", OsConstants.EIO)

                readCacheOffset = offset
                readCacheLength = actualRead

                val copySize = minOf(readSize, readCacheLength)
                if (copySize > 0) {
                    System.arraycopy(readCache, 0, data, 0, copySize)
                }
                return copySize
            }
        }

        val actualRead = ContainerFileSystem.withReadLock(volId) {
            ContainerFileSystem.readStream(volId, streamPtr, offset, data, readSize)
        }
        if (actualRead < 0) throw ErrnoException("onRead", OsConstants.EIO)
        return actualRead
    }

    override fun onWrite(offset: Long, size: Int, data: ByteArray): Int {
        val target = writer
        if (target == null || writeCache == null) throw ErrnoException("onWrite", OsConstants.EBADF)
        requireOpen("onWrite")
        ioLease.noteWrite()

        // Refuse here, while the app can still be told: a failure on release would be silent.
        asErrno("onWrite") { target.requireWritable(offset, size, bufferedEnd) }

        if (writeCacheLength > 0 && (offset != writeCacheOffset + writeCacheLength || writeCacheLength + size > writeCacheCapacity)) {
            flushWriteCache()
        }

        if (size >= writeCacheCapacity || target.editsInMemory) {
            val chunkData = data.copyOf(size)
            try {
                asErrno("onWrite") { target.write(offset, chunkData) }
            } finally {
                chunkData.fill(0)
            }
        } else {
            if (writeCacheLength == 0) writeCacheOffset = offset
            System.arraycopy(data, 0, writeCache, writeCacheLength, size)
            writeCacheLength += size
        }

        hasChanges = true
        ioLease.noteWrite()
        return size
    }

    override fun onFsync() {
        requireOpen("onFsync")
        ioLease.noteWrite()
        flushWriteCache()
        asErrno("onFsync") { writer?.sync() }
        ioLease.noteWrite()
    }

    override fun onRelease() {
        try {
            closeSession()
        } finally {
            ioLease.close()
            handlerThread.quitSafely()
        }
    }

    private fun requireOpen(operation: String) {
        if (sessionClosed) throw ErrnoException(operation, OsConstants.EIO)
    }

    /** Saves what was written, lets go of the container and wipes the buffered plaintext. */
    private fun revoke() {
        if (sessionClosed) return
        VeLog.i(TAG) { "Revoking an open descriptor on volId=$volId for a vault lock (isWrite=$isWrite)" }
        try {
            closeSession()
        } finally {
            ioLease.close()
        }
    }

    private fun closeSession() {
        if (sessionClosed) return
        sessionClosed = true
        try {
            releaseProxySession()
        } finally {
            readCache?.fill(0)
            writeCache?.fill(0)
        }
    }

    private fun releaseProxySession() {
        VeLog.d(TAG) { "ContainerProxyCallback releasing for $fatPath (hasChanges=$hasChanges)" }
        try {
            flushWriteCache()
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "Error flushing write cache on release for $fatPath" }
        }

        try {
            writer?.close()
        } catch (e: Exception) {
            VeLog.e(TAG, e) { "Error finishing write on release for $fatPath" }
        }

        try {
            ContainerFileSystem.withReadLock(volId) {
                if (streamPtr != 0L) {
                    ContainerFileSystem.closeStream(volId, streamPtr)
                    streamPtr = 0L
                }
            }
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "Error closing stream on release for $fatPath" }
        }

        try {
            if (isWrite && (hasChanges || mode.contains('t'))) {
            ExternalReadCopy.invalidate(volId, fatPath)
                val parentPath = if (fatPath.contains("/")) fatPath.substringBeforeLast("/") else ""
                val parentDocId = DocumentId(volId, "dir", parentPath).toString()

                context?.contentResolver?.notifyChange(
                    DocumentsContract.buildChildDocumentsUri(ContainerDocumentsProvider.AUTHORITY, parentDocId), null
                )
                context?.contentResolver?.notifyChange(
                    DocumentsContract.buildDocumentUri(ContainerDocumentsProvider.AUTHORITY, parentDocId), null
                )

                val fileDocId = DocumentId(volId, "file", fatPath).toString()
                context?.contentResolver?.notifyChange(
                    DocumentsContract.buildDocumentUri(ContainerDocumentsProvider.AUTHORITY, fileDocId), null
                )
            }
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "Error notifying change on release for $fatPath" }
        }
    }
}
