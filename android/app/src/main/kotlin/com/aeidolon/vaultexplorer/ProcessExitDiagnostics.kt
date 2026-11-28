package com.aeidolon.vaultexplorer

import android.app.ActivityManager
import android.app.ApplicationExitInfo
import android.content.Context
import android.os.Build
import androidx.annotation.RequiresApi
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Logs why this app's previous process(es) died, once per process start.
 *
 * "The app got killed in the background" has very different causes with very
 * different fixes, and nothing else distinguishes them:
 *
 *  - LOW_MEMORY            the low-memory killer; shrinking RSS helps.
 *  - USER_REQUESTED/STOPPED, or SIGNALED/OTHER with importance SERVICE/CACHED
 *                          swipe-from-recents or an OEM battery manager that
 *                          force-stops the app. No amount of RAM tuning helps;
 *                          only battery-optimisation / auto-start guidance does.
 *  - CRASH / CRASH_NATIVE / ANR   a bug, not a resource problem.
 *
 * `importance` is the process state at the moment of death: FOREGROUND_SERVICE
 * means the keep-alive service was doing its job, CACHED means it was not
 * running (or protecting anything) at all.
 *
 * Uses [VeLog.diag] (always on, not gated by the debug-logging toggle) because
 * a report of "my vault vanished in the background" cannot be diagnosed
 * afterwards without it. One short line per entry, no paths or URIs.
 * API 30+; a no-op below that.
 */
internal object ProcessExitDiagnostics {
    private const val TAG = "ProcessExit"
    private const val MAX_ENTRIES = 5
    private const val MAX_DESCRIPTION_CHARS = 80

    private val logged = AtomicBoolean(false)

    fun logOncePerProcess(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return
        if (!logged.compareAndSet(false, true)) return
        val appContext = context.applicationContext
        // The system call is a Binder round-trip; keep it off the main thread.
        AppExecutors.io.execute {
            try {
                logNow(appContext)
            } catch (e: Exception) {
                VeLog.w(TAG, e) { "could not read historical process exit reasons: ${e.message}" }
            }
        }
    }

    @RequiresApi(Build.VERSION_CODES.R)
    private fun logNow(context: Context) {
        val am = context.getSystemService(ActivityManager::class.java) ?: return
        val now = System.currentTimeMillis()
        for (info in am.getHistoricalProcessExitReasons(context.packageName, 0, MAX_ENTRIES)) {
            VeLog.diag(TAG) {
                "died ${(now - info.timestamp) / 1000}s ago: reason=${reasonName(info.reason)} " +
                    "importance=${importanceName(info.importance)} status=${info.status} " +
                    "rssKb=${info.rss} pssKb=${info.pss} process=${info.processName} " +
                    "desc=${info.description?.take(MAX_DESCRIPTION_CHARS)}"
            }
        }
    }

    internal fun reasonName(reason: Int): String = when (reason) {
        ApplicationExitInfo.REASON_UNKNOWN -> "UNKNOWN"
        ApplicationExitInfo.REASON_EXIT_SELF -> "EXIT_SELF"
        ApplicationExitInfo.REASON_SIGNALED -> "SIGNALED"
        ApplicationExitInfo.REASON_LOW_MEMORY -> "LOW_MEMORY"
        ApplicationExitInfo.REASON_CRASH -> "CRASH"
        ApplicationExitInfo.REASON_CRASH_NATIVE -> "CRASH_NATIVE"
        ApplicationExitInfo.REASON_ANR -> "ANR"
        ApplicationExitInfo.REASON_INITIALIZATION_FAILURE -> "INITIALIZATION_FAILURE"
        ApplicationExitInfo.REASON_PERMISSION_CHANGE -> "PERMISSION_CHANGE"
        ApplicationExitInfo.REASON_EXCESSIVE_RESOURCE_USAGE -> "EXCESSIVE_RESOURCE_USAGE"
        ApplicationExitInfo.REASON_USER_REQUESTED -> "USER_REQUESTED"
        ApplicationExitInfo.REASON_USER_STOPPED -> "USER_STOPPED"
        ApplicationExitInfo.REASON_DEPENDENCY_DIED -> "DEPENDENCY_DIED"
        ApplicationExitInfo.REASON_OTHER -> "OTHER"
        else -> "reason#$reason" // newer additions (FREEZER, PACKAGE_UPDATED, ...)
    }

    internal fun importanceName(importance: Int): String = when (importance) {
        ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND -> "FOREGROUND"
        ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND_SERVICE -> "FOREGROUND_SERVICE"
        ActivityManager.RunningAppProcessInfo.IMPORTANCE_VISIBLE -> "VISIBLE"
        ActivityManager.RunningAppProcessInfo.IMPORTANCE_PERCEPTIBLE -> "PERCEPTIBLE"
        ActivityManager.RunningAppProcessInfo.IMPORTANCE_SERVICE -> "SERVICE"
        ActivityManager.RunningAppProcessInfo.IMPORTANCE_CACHED -> "CACHED"
        else -> "importance#$importance"
    }
}
