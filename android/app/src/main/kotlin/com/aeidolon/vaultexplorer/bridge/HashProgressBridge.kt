package com.aeidolon.vaultexplorer.bridge

import com.aeidolon.vaultexplorer.handlers.HashVerifierHandlers

/**
 * Pushes [HashVerifierHandlers.handleComputeExternalFileHash] byte-progress
 * to Dart as `"onHashProgress"`, mirroring [SplitJoinProgressBridge]. Vault
 * (non-external) hashing never reaches this bridge at all -- it runs
 * entirely in Dart via [readFileChunk] and reports progress through a
 * plain callback, with no platform-channel event needed.
 */
object HashProgressBridge {
    @JvmStatic
    fun reportProgress(opId: Int, bytesDone: Long, bytesTotal: Long) {
        DartEvents.post(EngineChannels.forOperation(opId), "onHashProgress") {
            mapOf(
                "opId" to opId,
                "bytesDone" to bytesDone,
                "bytesTotal" to bytesTotal,
            )
        }
    }
}
