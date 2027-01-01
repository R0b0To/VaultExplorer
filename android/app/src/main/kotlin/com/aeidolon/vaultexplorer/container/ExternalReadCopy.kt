package com.aeidolon.vaultexplorer.container

import android.content.Context
import android.os.Binder
import android.os.CancellationSignal
import android.os.OperationCanceledException
import android.os.ParcelFileDescriptor
import android.os.Process
import android.os.SystemClock
import android.system.Os
import com.aeidolon.vaultexplorer.DirEntryWire
import com.aeidolon.vaultexplorer.VeLog
import java.io.File
import java.io.FileNotFoundException
import java.io.FileOutputStream
import java.io.IOException

/**
 * Gives another app an ordinary read-only file holding a decrypted copy, instead
 * of an AppFuse descriptor. Opt-in via [ExternalReadCopySettings] (default: off).
 *
 * Some devices cannot deliver AppFuse's 128 KB read replies ("ENOBUFS retries
 * are failed"), and the app cannot make those replies smaller. A plain file
 * involves no FUSE at all.
 *
 * The file is unlinked as soon as its descriptor(s) are opened, before any
 * plaintext is written. It has no name to be left behind, and the kernel frees
 * it when the last descriptor closes, also if this process is killed. Locking
 * the vault (or turning the setting off) truncates the copies still held here,
 * which ends other apps' access.
 *
 * In-app "Open with" / "Share" / "Install APK" call [prepare] first so the
 * user sees progress (with cancellation) before the app picker opens, turning
 * the subsequent provider open into an instant cache hit. Direct external
 * opens through the providers still call [open] as a fallback.
 */
internal object ExternalReadCopy {
    private const val TAG = "ExternalReadCopy"
    const val MAX_KEPT_BYTES = 2L * 1024 * 1024 * 1024
    private const val MAX_KEPT_COPIES = 8
    private const val FREE_SPACE_MARGIN = 256L * 1024 * 1024
    private const val CHUNK_BYTES = 1024 * 1024
    private const val PROGRESS_INTERVAL_MS = 50L

    data class CacheUsage(val usedBytes: Long, val count: Int)

    enum class PrepareResult(val wire: String) {
        SKIPPED("skipped"),
        CACHED("cached"),
        READY("ready"),
        CANCELLED("cancelled"),
        FALLBACK("fallback"),
        NOT_MOUNTED("notMounted"),
    }

    private class Outcome(val result: PrepareResult, val descriptor: ParcelFileDescriptor? = null)

    private data class Key(val volId: Int, val path: String, val size: Long, val mtime: Long)

    /** Copies kept for reuse and for wiping on lock, least recently used first. Guarded by itself. */
    private val kept = LinkedHashMap<Key, ParcelFileDescriptor>(8, 0.75f, true)

    /** One decrypt at a time: a player often opens the same file several times at once. */
    private val buildLock = Any()

    init {
        ContainerSessionRegistry.addSessionRemovedListener { wipe(it) }
    }

    /** False for this app's own reads (thumbnails, imports), which stay on demand. */
    fun isForeignCaller(): Boolean = Binder.getCallingUid() != Process.myUid()

    /**
     * Decrypts and caches [path] ahead of launching the app picker, reporting
     * progress on [onProgress] (`bytesDone`, `bytesTotal`). Does not return a
     * descriptor; the external app's subsequent [open] gets a cache hit.
     */
    fun prepare(
        context: Context,
        volId: Int,
        path: String,
        signal: CancellationSignal?,
        onProgress: ((bytesDone: Long, bytesTotal: Long) -> Unit)? = null,
    ): PrepareResult {
        if (!ExternalReadCopySettings.isEnabled(context)) return PrepareResult.SKIPPED
        if (signal?.isCanceled == true) return PrepareResult.CANCELLED
        return try {
            prepareOrOpen(context, volId, path, signal, wantDescriptor = false, onProgress = onProgress).result
        } catch (_: OperationCanceledException) {
            VeLog.diag(TAG) { "Copy preparation cancelled" }
            PrepareResult.CANCELLED
        }
    }

    /**
     * Returns a read-only descriptor backed by an unlinked decrypted copy, or
     * null when no copy could be made (the caller then falls back to AppFuse).
     */
    fun open(
        context: Context,
        volId: Int,
        path: String,
        signal: CancellationSignal?,
    ): ParcelFileDescriptor? =
        prepareOrOpen(context, volId, path, signal, wantDescriptor = true, onProgress = null).descriptor

    private fun prepareOrOpen(
        context: Context,
        volId: Int,
        path: String,
        signal: CancellationSignal?,
        wantDescriptor: Boolean,
        onProgress: ((bytesDone: Long, bytesTotal: Long) -> Unit)?,
    ): Outcome = synchronized(buildLock) {
        var master: ParcelFileDescriptor? = null
        var reader: ParcelFileDescriptor? = null
        var lease: ContainerDocumentIoRegistry.HandleLease? = null
        try {
            signal?.throwIfCanceled()
            if (!ExternalReadCopySettings.isEnabled(context)) {
                return Outcome(PrepareResult.SKIPPED)
            }
            val session = ContainerFileSystem.requireSession(volId)
            val size = ContainerFileSystem.getFileSize(volId, path)
            if (size < 0) {
                VeLog.diagW(TAG) { "Could not determine file size; using AppFuse" }
                return Outcome(PrepareResult.FALLBACK)
            }
            val sizeText = sizeLabel(size)
            val key = Key(volId, path, size, modifiedTime(volId, path))
            synchronized(kept) {
                if (ContainerSessionRegistry.activeSessions[volId] !== session) {
                    VeLog.diag(TAG) { "Vault locked before copy; discarding" }
                    return Outcome(PrepareResult.NOT_MOUNTED)
                }
                val existing = kept[key]
                if (existing != null) {
                    if (!wantDescriptor) {
                        VeLog.diag(TAG) { "Prepared copy already cached ($sizeText)" }
                        return Outcome(PrepareResult.CACHED)
                    }
                    try {
                        val reopened = reopen(existing)
                        VeLog.diag(TAG) { "Serving cached $sizeText copy" }
                        return Outcome(PrepareResult.CACHED, reopened)
                    } catch (e: IOException) {
                        // Drop the entry and rebuild via a direct-path read-only pair below.
                        VeLog.diagW(TAG) {
                            "Could not reopen cached copy (${e.javaClass.simpleName}); rebuilding"
                        }
                        kept.remove(key)
                        existing.close()
                    }
                }
            }

            signal?.throwIfCanceled()
            val directory = context.noBackupFilesDir
            if (directory.usableSpace - FREE_SPACE_MARGIN < size) {
                VeLog.diag(TAG) { "Not enough free space for a $sizeText copy; using AppFuse" }
                return Outcome(PrepareResult.FALLBACK)
            }
            lease = ContainerDocumentIoRegistry.acquireHandle(volId) ?: run {
                VeLog.diag(TAG) { "Vault is locking; using AppFuse" }
                return Outcome(PrepareResult.FALLBACK)
            }

            val started = SystemClock.elapsedRealtime()
            val file = File.createTempFile("external_", null, directory)
            val (copy, handOut) = try {
                val rw = ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_WRITE)
                val ro = if (wantDescriptor) {
                    try {
                        ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY)
                    } catch (e: Exception) {
                        rw.close()
                        throw e
                    }
                } else {
                    null
                }
                rw to ro
            } finally {
                file.delete()
            }
            master = copy
            reader = handOut

            decrypt(volId, path, size, copy, signal, onProgress)
            VeLog.diag(TAG) {
                "${if (wantDescriptor) "Serving" else "Prepared"} a $sizeText copy " +
                    "(${SystemClock.elapsedRealtime() - started} ms)"
            }

            synchronized(kept) {
                if (ContainerSessionRegistry.activeSessions[volId] !== session) {
                    VeLog.diag(TAG) { "Vault locked during copy; discarding" }
                    master = null
                    truncateAndClose(copy)
                    return Outcome(PrepareResult.NOT_MOUNTED)
                }
                if (!ExternalReadCopySettings.isEnabled(context)) {
                    VeLog.diag(TAG) { "Setting disabled during copy; discarding" }
                    master = null
                    truncateAndClose(copy)
                    return Outcome(PrepareResult.SKIPPED)
                }
                if (signal?.isCanceled == true) {
                    master = null
                    truncateAndClose(copy)
                    throw OperationCanceledException()
                }
                kept.put(key, copy)?.close()
                master = null
                trim()
            }
            reader = null
            Outcome(PrepareResult.READY, handOut)
        } catch (e: OperationCanceledException) {
            throw e
        } catch (e: FileNotFoundException) {
            if (ContainerSessionRegistry.activeSessions[volId] == null) {
                VeLog.diag(TAG) { "Vault is not mounted; skipping copy" }
                Outcome(PrepareResult.NOT_MOUNTED)
            } else {
                VeLog.diagW(TAG) { "Copy failed (${e.javaClass.simpleName}); using AppFuse" }
                Outcome(PrepareResult.FALLBACK)
            }
        } catch (e: Exception) {
            VeLog.diagW(TAG) { "Copy failed (${e.javaClass.simpleName}); using AppFuse" }
            Outcome(PrepareResult.FALLBACK)
        } finally {
            reader?.close()
            master?.close()
            lease?.close()
        }
    }

    /** Bytes and copy count currently tracked in [kept]. */
    fun cacheUsage(): CacheUsage = synchronized(kept) {
        CacheUsage(usedBytes = kept.keys.sumOf { it.size }, count = kept.size)
    }

    private var retired = 0L

    /**
     * Stops serving the copies of a file that has just been written to; its size and time alone may not show the
     * change. They stay tracked, so an app still reading one is not cut off and locking the vault still wipes it.
     */
    fun invalidate(volId: Int, path: String) = synchronized(kept) {
        val stale = kept.keys.filter { it.volId == volId && it.path == path && it.mtime >= 0 }
        for (key in stale) {
            val copy = kept.remove(key) ?: continue
            // A negative time matches no file.
            kept[key.copy(mtime = -(++retired))] = copy
        }
    }

    /** Truncates and closes every kept copy immediately; returns the bytes freed. */
    fun wipeAll(reason: String = "setting disabled"): Long {
        var freedBytes = 0L
        val wiped = synchronized(kept) {
            val count = kept.size
            val entries = kept.entries.iterator()
            while (entries.hasNext()) {
                val entry = entries.next()
                freedBytes += entry.key.size
                entries.remove()
                truncateAndClose(entry.value)
            }
            count
        }
        if (wiped > 0) VeLog.diag(TAG) { "Wiped $wiped copy/copies ($reason)" }
        return freedBytes
    }

    private fun decrypt(
        volId: Int,
        path: String,
        size: Long,
        target: ParcelFileDescriptor,
        signal: CancellationSignal?,
        onProgress: ((bytesDone: Long, bytesTotal: Long) -> Unit)?,
    ) {
        signal?.throwIfCanceled()
        val stream = ContainerFileSystem.openStream(volId, path)
        if (stream == 0L) throw IOException("openStream failed")
        val buffer = ByteArray(CHUNK_BYTES)
        try {
            // Not closed here: the descriptor belongs to [target].
            val output = FileOutputStream(target.fileDescriptor)
            var offset = 0L
            var lastProgressMs = SystemClock.elapsedRealtime()
            if (onProgress != null && size > 0L) onProgress(0L, size)
            while (offset < size) {
                signal?.throwIfCanceled()
                if (ContainerDocumentIoRegistry.isLockPending(volId)) {
                    throw IOException("vault is locking")
                }
                val wanted = minOf(CHUNK_BYTES.toLong(), size - offset).toInt()
                val read = ContainerFileSystem.readStream(volId, stream, offset, buffer, wanted)
                if (read <= 0) throw IOException("read failed")
                output.write(buffer, 0, read)
                offset += read
                if (onProgress != null) {
                    val now = SystemClock.elapsedRealtime()
                    if (offset == size || now - lastProgressMs >= PROGRESS_INTERVAL_MS) {
                        lastProgressMs = now
                        onProgress(offset, size)
                    }
                }
            }
        } finally {
            buffer.fill(0)
            ContainerFileSystem.closeStream(volId, stream)
        }
    }

    /** A new read-only open file description on the unlinked copy, with its own read position. */
    private fun reopen(master: ParcelFileDescriptor): ParcelFileDescriptor =
        ParcelFileDescriptor.open(File("/proc/self/fd/${master.fd}"), ParcelFileDescriptor.MODE_READ_ONLY)

    private fun modifiedTime(volId: Int, path: String): Long {
        val name = path.substringAfterLast('/')
        val siblings = ContainerFileSystem.listDirectory(volId, path.substringBeforeLast('/', ""))
        return siblings?.firstNotNullOfOrNull { raw ->
            DirEntryWire.parse(raw)?.takeIf { it.name == name }?.mtimeUnixSecs
        } ?: 0L
    }

    /**
     * Drops the oldest kept master descriptors when over [MAX_KEPT_COPIES] or
     * [MAX_KEPT_BYTES]. An external reader that already holds a descriptor for
     * an evicted copy can still read it until that descriptor closes (when the
     * kernel frees the unlinked inode), but locking the vault can no longer
     * truncate that evicted copy.
     */
    private fun trim() {
        var total = kept.keys.sumOf { it.size }
        val oldestFirst = kept.entries.iterator()
        while (kept.size > 1 && (kept.size > MAX_KEPT_COPIES || total > MAX_KEPT_BYTES)) {
            val oldest = oldestFirst.next()
            total -= oldest.key.size
            val copy = oldest.value
            oldestFirst.remove()
            copy.close()
        }
    }

    private fun wipe(volId: Int) {
        val wiped = synchronized(kept) {
            var count = 0
            val entries = kept.entries.iterator()
            while (entries.hasNext()) {
                val entry = entries.next()
                if (entry.key.volId != volId) continue
                val copy = entry.value
                entries.remove()
                truncateAndClose(copy)
                count++
            }
            count
        }
        if (wiped > 0) VeLog.diag(TAG) { "Wiped $wiped copy/copies (vault locked)" }
    }

    private fun truncateAndClose(copy: ParcelFileDescriptor) {
        try {
            Os.ftruncate(copy.fileDescriptor, 0)
        } catch (e: Exception) {
            VeLog.diagW(TAG) { "Could not wipe a copy (${e.javaClass.simpleName})" }
        } finally {
            copy.close()
        }
    }

    private fun sizeLabel(bytes: Long): String = when {
        bytes >= 1024L * 1024L -> "${bytes shr 20} MB"
        bytes > 0L -> "${(bytes + 1023L) shr 10} KB"
        else -> "0 B"
    }
}
