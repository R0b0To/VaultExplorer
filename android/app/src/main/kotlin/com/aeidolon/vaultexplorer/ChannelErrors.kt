package com.aeidolon.vaultexplorer

import io.flutter.plugin.common.MethodChannel

/**
 * A failure that already has the error code Dart should see.
 *
 * Throw it from inside a background op (or a helper it calls) instead of posting `result.error(...)`
 * to the UI thread and then `return@execute`ing out of several nested blocks. The op's own
 * `catch (e: Exception)` hands it to [NativeOpSupport.dispatchNativeError], which turns it into
 * `result.error(code, message, null)`; the op's `finally` still runs, so file descriptors and
 * temporary files are released on this path exactly as on any other failure.
 *
 * It is an expected, caller-visible outcome (a missing file, a bad destination), so it is not logged.
 */
class ChannelException(val code: String, message: String) : Exception(message)

/** The argument-validation error every handler group reports for a missing or malformed argument. */
fun MethodChannel.Result.invalidArgs(message: String) {
    error("INVALID_ARGS", message, null)
}
