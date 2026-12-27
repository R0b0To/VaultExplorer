package com.aeidolon.vaultexplorer

import android.app.Activity
import io.flutter.plugin.common.MethodChannel

/*
 * A MethodChannel.Result must be completed on the UI thread, and every handler that hands its I/O
 * to an executor ends by posting back. These are that last step; handlers that already run on the
 * UI thread call result.success / result.error directly.
 */

fun MethodChannel.Result.successOnUi(activity: Activity, value: Any?) {
    activity.runOnUiThread { success(value) }
}

fun MethodChannel.Result.errorOnUi(activity: Activity, code: String, message: String?, details: Any?) {
    activity.runOnUiThread { error(code, message, details) }
}
