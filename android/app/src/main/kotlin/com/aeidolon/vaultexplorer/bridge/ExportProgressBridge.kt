package com.aeidolon.vaultexplorer.bridge

import io.flutter.plugin.common.MethodChannel

/**
 * Export-side counterpart to [ImportProgressBridge]. Reports progress for
 * exportFilesToFolder (see ImportExportHandlers.kt) back to Dart so bulk or
 * large exports get the same "still working, not frozen" feedback that
 * import already has, instead of the UI just blocking on a single opaque
 * native call with no signal until it returns.
 *
 * One real difference from import: a folder-vault (Cryptomator/gocryptfs/
 * cryFS) extractFile call already reports its own chunk-level progress to
 * [CopyProgressBridge], because that code path is shared with
 * cross-container copy's extract half. Copy halves every reported chunk
 * (see the comment in ChunkedFileEngine.writeBackFile/extractFile) since a
 * copy's byte budget covers two passes -- but export is a single pass, so
 * halved chunks would stall its progress at 50%. [isTracking] lets
 * ChunkedFileEngine.extractFile tell, from the opId alone, whether a given
 * call belongs to a tracked export (route the *full* chunk here via
 * [reportChunk]) or an ordinary copy (route to CopyProgressBridge,
 * unchanged). For the native block-device formats (VeraCrypt/LUKS/
 * BitLocker/VHD), NativeEngine.extractFile has no such per-chunk hook at
 * all -- those only get the coarser per-file progress this bridge also
 * reports via [reportProgress]/[reportItemFinished].
 */
object ExportProgressBridge {
    @Volatile
    var channel: MethodChannel? = null

    private val tracker = TransferProgressTracker("onExportProgress")

    /** Marks opId as a tracked export -- called once when
     *  handleExportFilesFolder starts working through its item list. */
    @JvmStatic
    fun begin(opId: Int) {
        tracker.begin(opId)
    }

    /** Whether [opId] belongs to a running export -- see the class comment. */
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
        tracker.reportProgress(channel, opId, done, total, currentName, transferredBytes, totalBytes)
    }

    /** Called once, from Kotlin, right before extracting one entry -- see [TransferProgressTracker.beginFileChunks]. */
    @JvmStatic
    fun beginFileChunks(opId: Int, baselineTransferredBytes: Long) {
        tracker.beginFileChunks(opId, baselineTransferredBytes)
    }

    /**
     * Fired from ChunkedFileEngine.extractFile per buffer batch when
     * [isTracking] says the opId belongs to an export, with the *full*
     * decrypted batch size (unlike CopyProgressBridge's halved amount --
     * export is a single decrypt-only pass, not decrypt-then-encrypt).
     * See [TransferProgressTracker.reportChunk].
     */
    @JvmStatic
    fun reportChunk(opId: Int, bytesDelta: Long) {
        tracker.reportChunk(channel, opId, bytesDelta)
    }

    /** Drops all state for a finished/cancelled export -- see the `finally`
     *  blocks in ImportExportHandlers.kt, alongside ExportCancellation.clear(). */
    @JvmStatic
    fun clear(opId: Int) {
        tracker.clear(opId)
    }

    /**
     * Fired when a single top-level entry in an export operation finishes
     * writing to device storage (or fails). Lets the Dart side mark that
     * item done/failed immediately rather than waiting for the whole
     * export call to return.
     */
    @JvmStatic
    fun reportItemFinished(
        opId: Int,
        sourceName: String,
        isDir: Boolean,
        success: Boolean,
    ) {
        DartEvents.post(channel, "onExportItemFinished") {
            mapOf(
                "opId" to opId,
                "sourceName" to sourceName,
                "isDir" to isDir,
                "success" to success,
            )
        }
    }
}
