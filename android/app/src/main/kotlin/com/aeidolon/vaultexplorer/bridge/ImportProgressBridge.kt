package com.aeidolon.vaultexplorer.bridge

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodChannel
import com.aeidolon.vaultexplorer.automation.VaultAutomationProgress

object ImportProgressBridge {
    @Volatile
    var channel: MethodChannel? = null

    private val mainHandler = Handler(Looper.getMainLooper())

    private val lastReportTimes = java.util.concurrent.ConcurrentHashMap<Int, Long>()

    /** Which opIds currently belong to a tracked import. */
    private val trackedIds = java.util.concurrent.ConcurrentHashMap.newKeySet<Int>()

    @JvmStatic
    fun begin(opId: Int) {
        if (opId > 0) trackedIds.add(opId)
    }

    @JvmStatic
    fun isTracking(opId: Int): Boolean = trackedIds.contains(opId)

    private data class LastContext(
        val done: Int,
        val total: Int,
        val currentName: String,
        val totalBytes: Long,
    )
    private val lastContext = java.util.concurrent.ConcurrentHashMap<Int, LastContext>()

    private val chunkBaseline = java.util.concurrent.ConcurrentHashMap<Int, Long>()
    private val chunkAccumulated = java.util.concurrent.ConcurrentHashMap<Int, java.util.concurrent.atomic.AtomicLong>()

    @JvmStatic
    fun reportProgress(
        opId: Int,
        done: Int,
        total: Int,
        currentName: String,
        transferredBytes: Long = 0L,
        totalBytes: Long = 0L,
    ) {
        lastContext[opId] = LastContext(done, total, currentName, totalBytes)
        VaultAutomationProgress.reportAbsoluteBytes(opId, transferredBytes)

        val ch = channel ?: return
        val now = System.currentTimeMillis()
        val isTerminal = (done == total && total > 0) || (totalBytes > 0L && transferredBytes >= totalBytes)
        val lastTime = lastReportTimes[opId] ?: 0L

        if (!isTerminal && (now - lastTime < 50)) {
            return
        }
        lastReportTimes[opId] = now

        mainHandler.post {
            ch.invokeMethod(
                "onImportProgress",
                mapOf(
                    "opId" to opId,
                    "done" to done,
                    "total" to total,
                    "currentName" to currentName,
                    "transferredBytes" to transferredBytes,
                    "totalBytes" to totalBytes,
                ),
            )
        }
    }

    @JvmStatic
    fun beginFileChunks(opId: Int, baselineTransferredBytes: Long) {
        chunkBaseline[opId] = baselineTransferredBytes
        chunkAccumulated[opId] = java.util.concurrent.atomic.AtomicLong(0)
    }

    @JvmStatic
    fun reportChunk(opId: Int, bytesDelta: Long) {
        if (bytesDelta <= 0) return
        val ctx = lastContext[opId] ?: return
        val accumulated = chunkAccumulated[opId]?.addAndGet(bytesDelta) ?: return
        val baseline = chunkBaseline[opId] ?: 0L
        reportProgress(opId, ctx.done, ctx.total, ctx.currentName, baseline + accumulated, ctx.totalBytes)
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
        val ch = channel ?: return
        val chunks = if (entries.isEmpty()) listOf(emptyList()) else entries.chunked(2000)
        for ((i, chunk) in chunks.withIndex()) {
            val last = i == chunks.size - 1
            mainHandler.post {
                ch.invokeMethod(
                    "onImportPlan",
                    mapOf(
                        "opId" to opId,
                        "itemIndex" to itemIndex,
                        "entries" to chunk,
                        "last" to last,
                    ),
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
        val ch = channel ?: return
        mainHandler.post {
            ch.invokeMethod("onImportFilesFinished", mapOf("opId" to opId, "files" to batch))
        }
    }

    @JvmStatic
    fun clear(opId: Int) {
        fileResults.remove(opId)
        lastFileFlush.remove(opId)
        trackedIds.remove(opId)
        lastReportTimes.remove(opId)
        lastContext.remove(opId)
        chunkBaseline.remove(opId)
        chunkAccumulated.remove(opId)
    }

    @JvmStatic
    fun reportSkippedInvalidName(opId: Int, name: String, reasons: List<String>) {
        val ch = channel ?: return
        mainHandler.post {
            ch.invokeMethod(
                "onImportItemSkipped",
                mapOf(
                    "opId" to opId,
                    "name" to name,
                    "reason" to reasons.joinToString("; "),
                ),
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
        val ch = channel ?: return
        mainHandler.post {
            ch.invokeMethod(
                "onImportItemFinished",
                mapOf(
                    "opId" to opId,
                    "sourceName" to sourceName,
                    "resolvedName" to resolvedName,
                    "isDir" to isDir,
                    "success" to success,
                ),
            )
        }
    }
}
