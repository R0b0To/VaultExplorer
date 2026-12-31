package com.aeidolon.vaultexplorer.container

import android.os.ParcelFileDescriptor
import com.aeidolon.vaultexplorer.NativeEngine
import com.aeidolon.vaultexplorer.VeLog

/**
 * Turns off kernel readahead on an AppFuse proxy descriptor that another app will read.
 *
 * Readahead turns any sequential reader, even one asking for 4 KB at a time, into 128 KB FUSE
 * reads. libappfuse sends each answer to system_server as one SEQPACKET message, and a message that
 * size needs a 64 KB physically contiguous kernel buffer. With fragmented memory that allocation
 * fails ("Failed to write a FUSE message: ENOBUFS retries are failed"). The framework then breaks
 * this process's FuseAppLoop, and the reading app is left with a dead file (black screen).
 *
 * POSIX_FADV_RANDOM is stored on the open file description, so it travels with the descriptor to
 * the receiving app, whose reads then arrive at the size it asks for. An app that reads more than
 * about 100 KB per call, or maps the file, still causes large requests. They cannot be split here:
 * a short reply from [android.os.ProxyFileDescriptorCallback.onRead] means end of file.
 */
internal object ProxyFdReadahead {
    private const val TAG = "ProxyFdReadahead"

    /** Above this, the reply's kernel buffer needs more than 32 KB of contiguous memory. */
    private const val LARGE_READ_BYTES = 100 * 1024

    fun disable(pfd: ParcelFileDescriptor): ParcelFileDescriptor {
        if (NativeEngine.isLoaded) {
            val error = nativeAdviseRandom(pfd.fd)
            if (error != 0) VeLog.diagW(TAG) { "posix_fadvise failed (errno=$error)" }
        }
        return pfd
    }

    /** Logs a large request. Returns true once it has, so a descriptor reports only once. */
    fun logIfLarge(tag: String, size: Int): Boolean {
        if (size <= LARGE_READ_BYTES) return false
        VeLog.diag(tag) { "AppFuse read of ${size / 1024} KB requested" }
        return true
    }

    private external fun nativeAdviseRandom(fd: Int): Int
}
