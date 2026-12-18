package com.aeidolon.vaultexplorer.bridge

import com.aeidolon.vaultexplorer.automation.VaultAutomationProgress
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicLong

/**
 * The progress bookkeeping [ImportProgressBridge] and [ExportProgressBridge] both need, kept in one
 * place so the two cannot drift: which operations are tracked, the throttled `done/total` event, and
 * the mid-file byte-chunk overlay that keeps the bar moving while one big file is copied.
 *
 * Each bridge keeps its own instance (its own event name and its own opIds) and its own `channel`,
 * and exposes the same static methods to JNI and Kotlin callers as before.
 */
internal class TransferProgressTracker(private val progressEvent: String) {
    private val lastReportTimes = ConcurrentHashMap<Int, Long>()

    /** Which opIds currently belong to a tracked operation -- see [isTracking]. */
    private val trackedIds = ConcurrentHashMap.newKeySet<Int>()

    /** Cached from the most recent explicit [reportProgress] call for this
     *  opId, so [reportChunk] -- fired mid-file, with only a byte
     *  delta to go on -- can still emit a full progress event. */
    private data class LastContext(
        val done: Int,
        val total: Int,
        val currentName: String,
        val totalBytes: Long,
    )
    private val lastContext = ConcurrentHashMap<Int, LastContext>()

    /** Bytes transferred across every entry in this operation *before* the
     *  file currently being transferred -- see [beginFileChunks]. */
    private val chunkBaseline = ConcurrentHashMap<Int, Long>()

    /** Bytes reported so far for the file currently being transferred -- see
     *  [beginFileChunks] and [reportChunk]. */
    private val chunkAccumulated = ConcurrentHashMap<Int, AtomicLong>()

    /** Marks [opId] as a tracked operation. */
    fun begin(opId: Int) {
        trackedIds.add(opId)
    }

    fun isTracking(opId: Int): Boolean = trackedIds.contains(opId)

    /**
     * Sends the progress event for [opId], at most every 50 ms unless this is the last one (all items
     * done, or all bytes transferred). The context is remembered even when nothing is sent, so a later
     * [reportChunk] has something to build on, and the byte count always reaches
     * [VaultAutomationProgress].
     */
    fun reportProgress(
        channel: MethodChannel?,
        opId: Int,
        done: Int,
        total: Int,
        currentName: String,
        transferredBytes: Long,
        totalBytes: Long,
    ) {
        lastContext[opId] = LastContext(done, total, currentName, totalBytes)
        VaultAutomationProgress.reportAbsoluteBytes(opId, transferredBytes)

        if (channel == null) return
        val now = System.currentTimeMillis()
        val isTerminal = (done == total && total > 0) || (totalBytes > 0L && transferredBytes >= totalBytes)
        val lastTime = lastReportTimes[opId] ?: 0L

        if (!isTerminal && (now - lastTime < 50)) {
            return
        }
        lastReportTimes[opId] = now

        DartEvents.post(channel, progressEvent) {
            mapOf(
                "opId" to opId,
                "done" to done,
                "total" to total,
                "currentName" to currentName,
                "transferredBytes" to transferredBytes,
                "totalBytes" to totalBytes,
            )
        }
    }

    /**
     * Called once, from Kotlin, right before transferring one entry --
     * establishes the byte baseline (bytes transferred across every
     * *previous* entry) that [reportChunk] layers each chunk's delta on
     * top of. Callers should already have called [reportProgress] for
     * this file's done/total/currentName beforehand so [reportChunk] has
     * a [LastContext] to reuse.
     */
    fun beginFileChunks(opId: Int, baselineTransferredBytes: Long) {
        chunkBaseline[opId] = baselineTransferredBytes
        chunkAccumulated[opId] = AtomicLong(0)
    }

    /**
     * Fired per buffer batch while one file is transferred.
     *
     * Reuses whatever done/total/currentName/totalBytes context the most
     * recent [reportProgress] call cached and adds bytesDelta on top of
     * the baseline captured there, then just calls [reportProgress] again.
     * Purely a UI-smoothing overlay: the post-completion [reportProgress]
     * call for each entry, driven by its own known file size, is still what
     * finalizes the true total once that entry completes -- so any drift
     * here self-corrects.
     */
    fun reportChunk(channel: MethodChannel?, opId: Int, bytesDelta: Long) {
        if (bytesDelta <= 0) return
        val ctx = lastContext[opId] ?: return
        val accumulated = chunkAccumulated[opId]?.addAndGet(bytesDelta) ?: return
        val baseline = chunkBaseline[opId] ?: 0L
        reportProgress(channel, opId, ctx.done, ctx.total, ctx.currentName, baseline + accumulated, ctx.totalBytes)
    }

    /** Drops everything remembered for [opId]. */
    fun clear(opId: Int) {
        trackedIds.remove(opId)
        lastReportTimes.remove(opId)
        lastContext.remove(opId)
        chunkBaseline.remove(opId)
        chunkAccumulated.remove(opId)
    }
}
