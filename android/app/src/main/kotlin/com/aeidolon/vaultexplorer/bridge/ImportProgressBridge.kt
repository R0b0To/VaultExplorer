package com.aeidolon.vaultexplorer.bridge

object ImportProgressBridge {
    private val tracker = TransferProgressTracker("onImportProgress")

    /** Marks opId as a tracked import. */
    @JvmStatic
    fun begin(opId: Int) {
        if (opId > 0) tracker.begin(opId)
    }

    @JvmStatic
    fun isTracking(opId: Int): Boolean = tracker.isTracking(opId)

    @JvmStatic
    fun reportProgress(
        opId: Int,
        done: Int,
        total: Int,
        currentName: String,
        transferredBytes: Long = 0L,
        totalBytes: Long = 0L,
    ) {
        tracker.reportProgress(EngineChannels.forOperation(opId), opId, done, total, currentName, transferredBytes, totalBytes)
    }

    /** See [TransferProgressTracker.beginFileChunks]. */
    @JvmStatic
    fun beginFileChunks(opId: Int, baselineTransferredBytes: Long) {
        tracker.beginFileChunks(opId, baselineTransferredBytes)
    }

    /** See [TransferProgressTracker.reportChunk]. */
    @JvmStatic
    fun reportChunk(opId: Int, bytesDelta: Long) {
        tracker.reportChunk(EngineChannels.forOperation(opId), opId, bytesDelta)
    }

    /**
     * What an import is going to write: every file and folder of one picked
     * item, parent before its contents, as `[path relative to the item ('' for
     * the item itself), isDir (0/1), size in bytes]`. Sent in chunks, so a
     * big folder is not one huge message. The Dart side keeps it as the
     * record of what is still to do.
     */
    @JvmStatic
    fun reportImportPlan(opId: Int, itemIndex: Int, entries: List<List<Any>>) {
        val ch = EngineChannels.forOperation(opId) ?: return
        val chunks = if (entries.isEmpty()) listOf(emptyList()) else entries.chunked(2000)
        for ((i, chunk) in chunks.withIndex()) {
            val last = i == chunks.size - 1
            DartEvents.post(ch, "onImportPlan") {
                mapOf(
                    "opId" to opId,
                    "itemIndex" to itemIndex,
                    "entries" to chunk,
                    "last" to last,
                )
            }
        }
    }

    /** Results of single files, held back and sent in batches. */
    private val fileResults = java.util.concurrent.ConcurrentHashMap<Int, MutableList<List<Any?>>>()
    private val lastFileFlush = java.util.concurrent.ConcurrentHashMap<Int, Long>()

    /**
     * One file or folder of an import is done ([success]) or could not be
     * written ([errorCode], a short stable code, never a path). A file counts
     * as done once it is written into the container's write batch; the batch
     * is committed when the import ends, which the Dart side waits for before
     * it believes anything.
     */
    @JvmStatic
    fun reportFileFinished(
        opId: Int,
        itemIndex: Int,
        srcRel: String,
        itemDest: String,
        isDir: Boolean,
        success: Boolean,
        errorCode: String? = null,
    ) {
        if (opId <= 0 || itemIndex < 0) return
        val list = fileResults.getOrPut(opId) { java.util.Collections.synchronizedList(mutableListOf()) }
        list.add(listOf(itemIndex, srcRel, itemDest, if (isDir) 1 else 0, if (success) 1 else 0, errorCode))
        val now = System.currentTimeMillis()
        val last = lastFileFlush[opId] ?: 0L
        if (list.size >= 200 || now - last >= 300) flushFileResults(opId)
    }

    /** Sends what is held for [opId]. Called before the import's reply, so the results arrive first. */
    @JvmStatic
    fun flushFileResults(opId: Int) {
        lastFileFlush[opId] = System.currentTimeMillis()
        val list = fileResults[opId] ?: return
        val batch: List<List<Any?>>
        synchronized(list) {
            if (list.isEmpty()) return
            batch = list.toList()
            list.clear()
        }
        DartEvents.post(EngineChannels.forOperation(opId), "onImportFilesFinished") { mapOf("opId" to opId, "files" to batch) }
    }

    @JvmStatic
    fun clear(opId: Int) {
        fileResults.remove(opId)
        lastFileFlush.remove(opId)
        tracker.clear(opId)
    }

    @JvmStatic
    fun reportSkippedInvalidName(opId: Int, name: String, reasons: List<String>) {
        DartEvents.post(EngineChannels.forOperation(opId), "onImportItemSkipped") {
            mapOf(
                "opId" to opId,
                "name" to name,
                "reason" to reasons.joinToString("; "),
            )
        }
    }

    @JvmStatic
    fun reportItemFinished(
        opId: Int,
        sourceName: String,
        resolvedName: String,
        isDir: Boolean,
        success: Boolean,
    ) {
        DartEvents.post(EngineChannels.forOperation(opId), "onImportItemFinished") {
            mapOf(
                "opId" to opId,
                "sourceName" to sourceName,
                "resolvedName" to resolvedName,
                "isDir" to isDir,
                "success" to success,
            )
        }
    }
}
