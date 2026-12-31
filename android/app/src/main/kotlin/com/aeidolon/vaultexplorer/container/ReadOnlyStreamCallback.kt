package com.aeidolon.vaultexplorer.container

import android.os.HandlerThread
import android.os.ProxyFileDescriptorCallback
import android.system.ErrnoException
import android.system.OsConstants
import com.aeidolon.vaultexplorer.VeLog
import java.io.FileNotFoundException

/**
 * Read-only [ProxyFileDescriptorCallback] over one file of an unlocked container, with a 1 MB read-ahead
 * cache (viewers issue many small sequential reads). It backs both the PDF viewer and the streaming
 * content provider. It owns [handlerThread]: the thread is quit when the descriptor is released, or if
 * opening the stream fails.
 *
 * @param knownSize the file's size, or null to read it from the container while opening the stream.
 * @param tag log tag of the owning component.
 * @param onReleased called once the descriptor has been released and the stream closed.
 */
open class ReadOnlyStreamCallback(
    private val volId: Int,
    private val fatPath: String,
    knownSize: Long?,
    private val handlerThread: HandlerThread,
    private val tag: String,
    private val onReleased: () -> Unit = {},
) : ProxyFileDescriptorCallback() {

    private companion object {
        const val READ_CACHE_CAPACITY = 1024 * 1024 // 1 MB
    }

    private var fileSize: Long = knownSize ?: -1L
    private var streamPtr: Long = 0L
    private var largeReadLogged = false

    private val readCache = ByteArray(READ_CACHE_CAPACITY)
    private var readCacheOffset: Long = -1L
    private var readCacheLength: Int = 0

    init {
        try {
            ContainerFileSystem.withReadLock(volId) {
                if (knownSize == null) fileSize = ContainerFileSystem.getFileSize(volId, fatPath).coerceAtLeast(0L)
                streamPtr = ContainerFileSystem.openStream(volId, fatPath)
            }
        } catch (e: Exception) {
            VeLog.e(tag, e) { "init: stream init failed for $fatPath (volId=$volId)" }
            handlerThread.quitSafely()
            throw FileNotFoundException("Stream init failed for $fatPath: ${e.message}")
        }
    }

    override fun onGetSize(): Long = fileSize

    @Synchronized
    override fun onRead(offset: Long, size: Int, data: ByteArray): Int {
        if (!largeReadLogged) largeReadLogged = ProxyFdReadahead.logIfLarge(tag, size)
        if (offset >= fileSize || streamPtr == 0L) return 0
        val readSize = minOf(size.toLong(), fileSize - offset).toInt()
        if (readSize <= 0) return 0

        // 1. Served from the read-ahead cache.
        if (offset >= readCacheOffset && offset + readSize <= readCacheOffset + readCacheLength) {
            val relativeOffset = (offset - readCacheOffset).toInt()
            System.arraycopy(readCache, relativeOffset, data, 0, readSize)
            return readSize
        }

        // 2. Small read: fetch a whole cache block ahead.
        if (readSize <= READ_CACHE_CAPACITY) {
            val fetchSize = minOf(READ_CACHE_CAPACITY.toLong(), fileSize - offset).toInt()
            val actualRead = ContainerFileSystem.withReadLock(volId) {
                ContainerFileSystem.readStream(volId, streamPtr, offset, readCache, fetchSize)
            }
            if (actualRead < 0) throw ErrnoException("onRead", OsConstants.EIO)

            readCacheOffset = offset
            readCacheLength = actualRead

            val copySize = minOf(readSize, readCacheLength)
            if (copySize > 0) System.arraycopy(readCache, 0, data, 0, copySize)
            return copySize
        }

        // 3. Large read: straight into the caller's buffer.
        val actualRead = ContainerFileSystem.withReadLock(volId) {
            ContainerFileSystem.readStream(volId, streamPtr, offset, data, readSize)
        }
        if (actualRead < 0) throw ErrnoException("onRead", OsConstants.EIO)
        return actualRead
    }

    override fun onWrite(offset: Long, size: Int, data: ByteArray): Int {
        throw ErrnoException("onWrite", OsConstants.EROFS)
    }

    override fun onFsync() {
        // Read-only: nothing to flush.
    }

    @Synchronized
    override fun onRelease() {
        try {
            ContainerFileSystem.withReadLock(volId) {
                if (streamPtr != 0L) {
                    ContainerFileSystem.closeStream(volId, streamPtr)
                    streamPtr = 0L
                }
            }
        } catch (e: Exception) {
            VeLog.w(tag, e) { "onRelease: failed to close stream for $fatPath (volId=$volId)" }
        }
        handlerThread.quitSafely()
        onReleased()
    }
}
