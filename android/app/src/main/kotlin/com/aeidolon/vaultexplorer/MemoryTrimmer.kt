package com.aeidolon.vaultexplorer

import android.content.ComponentCallbacks2
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Hands freed native memory back to the OS while the vault process is only
 * serving files to other apps.
 *
 * Why this exists: lmkd ranks kill candidates by resident set size, and the
 * allocator keeps freed pages resident (2 MB I/O buffers in each filesystem
 * backend, decoder scratch, thumbnail buffers...). Dart-side caches already
 * shrink on memory pressure, but nothing in the Kotlin/native layer did, and
 * once the Activity is gone nobody even received the callback. Two triggers:
 *
 *  1. [onTrimMemory] -- forwarded by VaultKeepAliveService (which outlives the
 *     UI) and by MainActivity. Fires on UI-hidden and on real pressure.
 *  2. [scheduleIdlePurge] -- the DocumentsProvider calls this when the last open
 *     proxy descriptor closes, so a burst of access by a gallery or backup
 *     app is followed by a purge once it has gone quiet.
 *
 * Everything here is best-effort and must never throw: it runs from system
 * callbacks, and it is inert (no-ops) on a plain JVM / when the native
 * library isn't loaded.
 */
internal object MemoryTrimmer {
    private const val TAG = "MemoryTrimmer"

    /** A purge costs some madvise work and makes the next allocations page-fault again. */
    private const val MIN_PURGE_INTERVAL_MS = 5_000L

    /** How long the provider must stay quiet before its leftovers are purged. */
    private const val IDLE_PURGE_DELAY_MS = 10_000L

    private val handler by lazy { Handler(Looper.getMainLooper()) }
    private val idlePurge = Runnable { purge("provider idle") }
    private val purgeRunning = AtomicBoolean(false)

    @Volatile
    private var lastPurgeAtMs = -MIN_PURGE_INTERVAL_MS

    /**
     * RUNNING_CRITICAL (15) and everything above it, which includes UI_HIDDEN
     * (20): the UI just went away or the system is genuinely short of memory.
     * RUNNING_MODERATE/LOW are skipped -- the app is in the foreground and about
     * to need those buffers again.
     */
    fun onTrimMemory(level: Int) {
        if (level < ComponentCallbacks2.TRIM_MEMORY_RUNNING_CRITICAL) return
        purge("onTrimMemory($level)")
    }

    /** (Re)starts the quiet-period countdown; the previous one is discarded. */
    fun scheduleIdlePurge() {
        runCatching {
            handler.removeCallbacks(idlePurge)
            handler.postDelayed(idlePurge, IDLE_PURGE_DELAY_MS)
        }
    }

    /** Provider traffic resumed: purging now would just be undone, so skip it. */
    fun cancelIdlePurge() {
        runCatching { handler.removeCallbacks(idlePurge) }
    }

    private fun purge(reason: String) {
        if (!NativeEngine.isLoaded) return
        val now = runCatching { SystemClock.elapsedRealtime() }.getOrNull() ?: return
        if (now - lastPurgeAtMs < MIN_PURGE_INTERVAL_MS) return
        if (!purgeRunning.compareAndSet(false, true)) return
        lastPurgeAtMs = now
        // Off the calling thread: trim callbacks arrive on the main thread.
        Thread({
            try {
                NativeEngine.purgeAllocatorNative()
                VeLog.d(TAG) { "allocator purged ($reason)" }
            } catch (_: UnsatisfiedLinkError) {
                // Stale native library without the symbol; nothing to do.
            } catch (e: Throwable) {
                VeLog.w(TAG, e) { "allocator purge failed ($reason): ${e.message}" }
            } finally {
                purgeRunning.set(false)
            }
        }, "ve-trim").apply { isDaemon = true }.start()
    }
}
