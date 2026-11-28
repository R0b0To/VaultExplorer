package com.aeidolon.vaultexplorer

import java.util.concurrent.LinkedBlockingQueue
import java.util.concurrent.ThreadFactory
import java.util.concurrent.ThreadPoolExecutor
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger

/**
 * Process-scoped worker pools shared by [MainActivity] and its subclasses
 * (VaultShareActivity, VaultQuickCaptureActivity).
 *
 * These used to be instance fields of the Activity, built with
 * `Executors.newFixedThreadPool`. That combination leaks: nothing shut the
 * pools down in `onDestroy`, and a fixed pool's core threads never time out,
 * so every Activity re-creation inside a still-alive process (which is the
 * normal case while VaultKeepAliveService / the DocumentsProvider keep the
 * process around) stranded another batch of idle threads together with
 * whatever sat in their ThreadLocals and allocator caches.
 *
 * Pools here exist once per process and their idle threads exit after
 * [IDLE_KEEP_ALIVE_SECONDS], so a backgrounded vault process holds no worker
 * threads at all until something actually needs one.
 *
 * Deliberately free of Android APIs so JVM unit tests can touch it.
 */
internal object AppExecutors {

    /** Native/vault I/O (resized per device tier by `MainActivity.resizeExecutorPools`). */
    val io: ThreadPoolExecutor = fixedPool(4, "ve-io")

    /** Full-resolution decode work (resized per device tier as well). */
    val fullRes: ThreadPoolExecutor = fixedPool(2, "ve-fullres")

    /** PDF rendering. */
    val pdf: ThreadPoolExecutor = fixedPool(2, "ve-pdf")

    /** Cheap metadata queries (size, listDirectory, symlinks...) from `FileOperationHandlers`. */
    val query: ThreadPoolExecutor = fixedPool(4, "ve-query")

    private fun fixedPool(size: Int, name: String): ThreadPoolExecutor {
        val seq = AtomicInteger()
        return ThreadPoolExecutor(
            size, size,
            0L, TimeUnit.MILLISECONDS,
            LinkedBlockingQueue(),
            ThreadFactory { r -> Thread(r, "$name-${seq.incrementAndGet()}") },
        ).releaseIdleThreads()
    }
}

/** Idle threads in a pool's normal "core" range may exit after this long. */
internal const val IDLE_KEEP_ALIVE_SECONDS = 30L

/**
 * Lets this pool's core threads die after [keepAliveSeconds] of idleness
 * (they are re-created on demand when work arrives).
 *
 * `allowCoreThreadTimeOut(true)` throws if the keep-alive is zero, which is
 * what `Executors.newFixedThreadPool` configures, so the keep-alive has to be
 * set first -- the reason this lives in one helper instead of at each call
 * site. Pool-size changes via `corePoolSize`/`maximumPoolSize` keep working.
 */
internal fun ThreadPoolExecutor.releaseIdleThreads(
    keepAliveSeconds: Long = IDLE_KEEP_ALIVE_SECONDS,
): ThreadPoolExecutor {
    setKeepAliveTime(keepAliveSeconds, TimeUnit.SECONDS)
    allowCoreThreadTimeOut(true)
    return this
}
