package com.aeidolon.vaultexplorer.bridge

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodChannel

/**
 * How native code sends an event to Dart. Progress arrives on worker and JNI threads, and a
 * MethodChannel may only be invoked on the main thread, so every bridge posts there. This is the one
 * place that does it: each bridge used to carry its own `Handler(Looper.getMainLooper())` and the same
 * `val ch = channel ?: return; mainHandler.post { ch.invokeMethod(...) }` body.
 *
 * All the handlers share the main looper's queue, so events from different bridges still reach Dart in
 * the order they were posted.
 */
internal object DartEvents {
    private val mainHandler = Handler(Looper.getMainLooper())

    /**
     * Sends [event] to Dart through [channel]. Does nothing when there is no channel (Dart is not
     * listening yet). [arguments] runs on the main thread, after the post, so a caller that has no
     * channel builds nothing.
     */
    fun post(channel: MethodChannel?, event: String, arguments: () -> Any?) {
        val ch = channel ?: return
        mainHandler.post { ch.invokeMethod(event, arguments()) }
    }

    /** Runs [block] at once when already on the main thread, otherwise posts it there. */
    fun runOnMain(block: () -> Unit) {
        if (Looper.myLooper() == mainHandler.looper) block() else mainHandler.post { block() }
    }

    /** Runs [block] on the main thread, after everything already posted. */
    fun postToMain(block: () -> Unit) {
        mainHandler.post { block() }
    }
}
