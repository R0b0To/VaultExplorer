package com.aeidolon.vaultexplorer.bridge

import io.flutter.plugin.common.MethodChannel
import com.aeidolon.vaultexplorer.cancellation.SplitJoinCancellation
import com.aeidolon.vaultexplorer.handlers.SplitJoinHandlers

/**
 * Pushes Container Splitter/Joiner byte-progress from [SplitJoinHandlers]
 * to Dart, mirroring [ImportProgressBridge]. Kept as its own event
 * (`"onSplitJoinProgress"`) rather than reusing `"onImportProgress"` since
 * the two carry different shapes (bytes-only here; import also tracks a
 * per-entry `done`/`total` count and `currentName`) and belong to
 * independent opId spaces (see [SplitJoinCancellation]'s doc comment).
 */
object SplitJoinProgressBridge {
    @Volatile
    var channel: MethodChannel? = null

    @JvmStatic
    fun reportProgress(opId: Int, bytesDone: Long, bytesTotal: Long) {
        DartEvents.post(channel, "onSplitJoinProgress") {
            mapOf(
                "opId" to opId,
                "bytesDone" to bytesDone,
                "bytesTotal" to bytesTotal,
            )
        }
    }
}
