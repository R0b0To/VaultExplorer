package com.aeidolon.vaultexplorer

import android.content.ComponentCallbacks2
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import com.aeidolon.vaultexplorer.container.ContainerDocumentIoRegistry
import com.aeidolon.vaultexplorer.service.VaultKeepAliveService
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Hands memory back to the OS while the vault process is only serving files to
 * other apps.
 *
 * Why this exists: lmkd ranks kill candidates by resident set size, and a
 * process keeps pages resident long after it stops needing them: the allocator
 * retains freed buffers (2 MB I/O buffers, decoder scratch, thumbnail
 * buffers...), and once the Flutter engine is destroyed its heap, the Dart
 * snapshot, libflutter and libapp pages all stay mapped and resident. Android
 * compacts *cached* processes on its own, but ours is a foreground-service
 * process while it serves the DocumentsProvider, so nobody ever does it for us.
 *
 * Three triggers, in increasing order of cost:
 *
 *  1. [onTrimMemory] (forwarded by VaultKeepAliveService, which outlives the
 *     UI, and by MainActivity): purge the allocator on UI-hidden / real pressure.
 *  2. [onUiGone]: a few seconds after the last UI instance is destroyed,
 *     everything the engine just freed is sitting in the allocator and in
 *     mapped pages, so run a full headless reclaim (GC, purge, compaction).
 *  3. [scheduleIdlePurge]: the DocumentsProvider calls this when the last open
 *     proxy descriptor closes, so a burst of access by a gallery or backup
 *     app is followed by the same reclaim once things go quiet.
 *
 * The headless reclaim deliberately refuses to run while any UI instance is
 * alive (it would hitch the UI and the pages would fault straight back) or
 * while another app has files open. The GC and allocator purge always run once
 * the UI is gone; the kernel page-out only while the keep-alive service is
 * protecting the process (a plain cached process is compacted by Android).
 *
 * Everything here is best-effort and must never throw: it runs from system
 * callbacks, and it is inert (no-ops) on a plain JVM / when the native
 * library isn't loaded.
 */
internal object MemoryTrimmer {
    private const val TAG = "MemoryTrimmer"

    /** A purge costs some madvise work and makes the next allocations page-fault again. */
    private const val MIN_PURGE_INTERVAL_MS = 5_000L

    /** How long the provider must stay quiet before its leftovers are reclaimed. */
    private const val IDLE_PURGE_DELAY_MS = 10_000L

    /** Lets the Flutter engine finish tearing down (it frees on its own threads) before reclaiming. */
    private const val UI_GONE_SETTLE_MS = 4_000L

    /** Compaction makes hot pages fault back in; don't repeat it more than this often. */
    private const val MIN_RECLAIM_INTERVAL_MS = 60_000L

    private val handler by lazy { Handler(Looper.getMainLooper()) }
    private val idlePurge = Runnable { onProviderIdle() }
    private val uiGoneReclaim = Runnable { reclaimHeadless("UI released") }
    private val purgeRunning = AtomicBoolean(false)
    private val reclaimRunning = AtomicBoolean(false)

    @Volatile
    private var lastPurgeAtMs = -MIN_PURGE_INTERVAL_MS

    @Volatile
    private var lastReclaimAtMs = -MIN_RECLAIM_INTERVAL_MS

    /**
     * Whether any UI instance (MainActivity or a subclass) currently exists.
     * Installed by MainActivity's companion when that class loads. The default
     * is "no UI", which is correct for a process the service restarted headless
     * (MainActivity was never loaded) and avoids loading it just to ask.
     */
    @Volatile
    var uiAlive: () -> Boolean = { false }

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

    /** The last UI instance was destroyed: schedule the headless reclaim. */
    fun onUiGone() {
        runCatching {
            handler.removeCallbacks(uiGoneReclaim)
            handler.postDelayed(uiGoneReclaim, UI_GONE_SETTLE_MS)
        }
    }

    /** (Re)starts the quiet-period countdown; the previous one is discarded. */
    fun scheduleIdlePurge() {
        runCatching {
            handler.removeCallbacks(idlePurge)
            handler.postDelayed(idlePurge, IDLE_PURGE_DELAY_MS)
        }
    }

    /** Provider traffic resumed: reclaiming now would just be undone, so skip it. */
    fun cancelIdlePurge() {
        runCatching { handler.removeCallbacks(idlePurge) }
    }

    private fun onProviderIdle() {
        if (uiAlive()) purge("provider idle") else reclaimHeadless("provider idle")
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

    /**
     * Full reclaim for the headless state: collect the Java heap, return the
     * allocator's retained pages, then ask the kernel to page out what's left
     * idle. Safe to call repeatedly; conditions are re-checked here.
     */
    private fun reclaimHeadless(reason: String) {
        if (uiAlive()) return
        if (ContainerDocumentIoRegistry.hasActiveHandles()) {
            // Someone is reading or writing right now; try again once it's quiet.
            scheduleIdlePurge()
            return
        }
        if (!NativeEngine.isLoaded) return
        val now = runCatching { SystemClock.elapsedRealtime() }.getOrNull() ?: return
        if (now - lastReclaimAtMs < MIN_RECLAIM_INTERVAL_MS) return
        if (!reclaimRunning.compareAndSet(false, true)) return
        lastReclaimAtMs = now
        Thread({
            try {
                val startedAt = SystemClock.elapsedRealtime()
                Runtime.getRuntime().gc()
                NativeEngine.purgeAllocatorNative()
                // Re-check: a provider call or the UI may have arrived while we collected.
                // Page-out only while the service is protecting the process.
                val advisedBytes = if (
                    uiAlive() ||
                    ContainerDocumentIoRegistry.hasActiveHandles() ||
                    !VaultKeepAliveService.hasRunningInstance()
                ) {
                    0L
                } else {
                    NativeEngine.compactProcessNative()
                }
                VeLog.d(TAG) {
                    "headless reclaim ($reason): gc + purge, ${advisedBytes / (1024 * 1024)} MB paged out " +
                        "in ${SystemClock.elapsedRealtime() - startedAt} ms"
                }
            } catch (_: UnsatisfiedLinkError) {
                // Stale native library without the symbols; nothing to do.
            } catch (e: Throwable) {
                VeLog.w(TAG, e) { "headless reclaim failed ($reason): ${e.message}" }
            } finally {
                reclaimRunning.set(false)
            }
        }, "ve-reclaim").apply { isDaemon = true }.start()
    }
}
