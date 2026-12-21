package com.aeidolon.vaultexplorer.handlers

import com.aeidolon.vaultexplorer.ChannelRouter
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.VeLog
import com.aeidolon.vaultexplorer.saf.MirrorCacheLimit
import com.aeidolon.vaultexplorer.saf.MirrorCacheSettings
import com.aeidolon.vaultexplorer.saf.MirrorSyncCoordinator
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * Settings-screen access to the SAF mirror's read cache: what it holds, the
 * size limit, and clearing it. Only vaults reached through SAF have a cache, so
 * the numbers are zero when none is unlocked.
 */
class MirrorCacheHandlers(private val activity: MainActivity) {
    /** The channel methods this group serves; see [ChannelRouter]. */
    fun registerRoutes(router: ChannelRouter) {
        router.route("getMirrorCacheInfo") { _, result -> handleGetInfo(result) }
        router.route("setMirrorCacheLimit", ::handleSetLimit)
        router.route("clearMirrorCache") { _, result -> handleClear(result) }
    }

    // Clearing renames thousands of files in the worst case: never on the main thread.
    private val worker = Executors.newSingleThreadExecutor { r -> Thread(r, "MirrorCacheWorker").apply { isDaemon = true } }

    /** `{limit, usedBytes, budgetBytes, sessions, limits: [{id, bytes}]}`; a limit's `bytes` is 0 for automatic. */
    fun handleGetInfo(result: MethodChannel.Result) {
        worker.execute {
            val reply = try {
                val usage = MirrorSyncCoordinator.cacheUsage()
                mapOf(
                    "limit" to MirrorCacheSettings.limit(activity).id,
                    "usedBytes" to usage.cachedBytes,
                    "budgetBytes" to MirrorSyncCoordinator.processBudget(activity),
                    "sessions" to usage.sessions,
                    "limits" to MirrorCacheLimit.values().map { mapOf("id" to it.id, "bytes" to (it.bytes ?: 0L)) },
                )
            } catch (e: Exception) {
                VeLog.w(TAG, e) { "getMirrorCacheInfo failed" }
                null
            }
            activity.runOnUiThread {
                if (reply != null) result.success(reply) else result.error("MIRROR_CACHE", "Could not read the cache info", null)
            }
        }
    }

    fun handleSetLimit(call: MethodCall, result: MethodChannel.Result) {
        val limit = MirrorCacheLimit.fromId(call.argument<String>("limit"))
        MirrorCacheSettings.setLimit(activity, limit)
        // Lowering the limit takes effect now, not at the next pull.
        worker.execute { try { MirrorSyncCoordinator.trimAllToBudget() } catch (e: Exception) { VeLog.w(TAG, e) { "trim failed" } } }
        result.success(null)
    }

    /** Replies with the bytes released. */
    fun handleClear(result: MethodChannel.Result) {
        worker.execute {
            val freed = try {
                MirrorSyncCoordinator.clearAllCaches()
            } catch (e: Exception) {
                VeLog.w(TAG, e) { "clearMirrorCache failed" }
                -1L
            }
            activity.runOnUiThread {
                if (freed >= 0L) result.success(freed) else result.error("MIRROR_CACHE", "Could not clear the cache", null)
            }
        }
    }

    private companion object {
        const val TAG = "MirrorCacheHandlers"
    }
}
