package com.aeidolon.vaultexplorer

import android.util.Log

/**
 * Master switch for verbose native-side diagnostic logging.
 *
 * Mirrors the Dart-side `VeLog` (lib/core/utils/ve_log.dart) and is kept in
 * sync with the "Debug logging" settings toggle via MethodChannel --
 * see MainActivity's ChannelMethods.SET_DEBUG_LOGGING handler, and
 * VaultExplorerApi.setDebugLogging() on the Dart side which calls it at
 * app startup, on toggle change, and after a settings import.
 *
 * [enabled] starts `false` so nothing extra hits logcat in normal use.
 * Call sites should prefer the lambda-taking helpers below over building
 * a message string and guarding it with `if (VeLog.enabled)` themselves --
 * the lambda is only invoked when logging is actually on, so a disabled
 * profiling block (string formatting, etc.) costs nothing.
 */
object VeLog {
    @Volatile
    var enabled: Boolean = false

    inline fun d(tag: String, msg: () -> String) {
        if (enabled) Log.d(tag, msg())
    }

    inline fun i(tag: String, msg: () -> String) {
        if (enabled) Log.i(tag, msg())
    }

    inline fun w(tag: String, error: Throwable? = null, msg: () -> String) {
        if (!enabled) return
        if (error != null) Log.w(tag, msg(), error) else Log.w(tag, msg())
    }

    /**
     * Always-on diagnostic line, NOT gated by [enabled].
     *
     * Reserved for the handful of decisions a "container opens but cannot be written"
     * report is impossible to diagnose without (how the file was opened, why a write
     * path was refused). Everything else stays behind [enabled] so normal use is quiet.
     * Keep each call to one short line, rate-limit anything that can repeat, and never
     * put paths, file names, URIs or credentials in the message: use
     * [OpenDiagnostics.failureTag] rather than an exception's message, which carries paths.
     */
    inline fun diag(tag: String, msg: () -> String) {
        Log.i(tag, msg())
    }

    /** Warning-level counterpart of [diag] (same rules). Pass the caught [error] for a stack trace. */
    inline fun diagW(tag: String, error: Throwable? = null, msg: () -> String) {
        if (error != null) Log.w(tag, msg(), error) else Log.w(tag, msg())
    }

    /**
     * Error-level counterpart of [diag] (same rules), for failures that must reach logcat even when
     * "Debug logging" is off, such as a scheduled sync that runs with no app UI to switch it on.
     * Pass the caught [error] for a stack trace.
     */
    inline fun diagE(tag: String, error: Throwable? = null, msg: () -> String) {
        if (error != null) Log.e(tag, msg(), error) else Log.e(tag, msg())
    }

    /** Error (matches Dart's `VeLog.e`).  Pass the caught [error] for a stack trace in logcat. */
    inline fun e(tag: String, error: Throwable? = null, msg: () -> String) {
        if (!enabled) return
        if (error != null) Log.e(tag, msg(), error) else Log.e(tag, msg())
    }
}
