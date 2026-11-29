package com.aeidolon.vaultexplorer.pdf

import android.content.Context
import android.graphics.Bitmap
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.os.ParcelFileDescriptor
import android.os.storage.StorageManager
import com.aeidolon.vaultexplorer.VeLog
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.ExecutionException
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.Semaphore
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger

/**
 * Handle table for the LEGACY PDF path (devices without the sandboxed AndroidX viewer: API < 31 or SDK
 * extension < 13).
 *
 * Nothing here parses a PDF. Every document is handed, as a read-only file descriptor, to its own
 * [IsolatedPdfRendererService] process through [IsolatedPdfRendererClient]; this object only tracks handles,
 * serializes calls per document and turns the answers into PNG bytes for Dart.
 *
 * It is also the native half of "fail closed": [open] and [openLocal] refuse outright on a device where the
 * sandboxed viewer is supported ([PdfFallbackForbiddenException]), so a malformed PDF that makes AndroidX PDF
 * fail can never be re-tried through this path, whatever the Dart side does.
 */
object PdfRendererRegistry {
    private const val TAG = "PdfRendererRegistry"

    private const val CONNECT_TIMEOUT_MS = 10_000L
    private const val OPEN_TIMEOUT_MS = 20_000L
    private const val PAGE_TIMEOUT_MS = 20_000L
    private const val CLOSE_TIMEOUT_MS = 1_000L
    private const val SHARED_PROCESS_WAIT_MS = 3_000L
    private const val SHARED_PROCESS_RETRY_DELAY_MS = 300L

    private class OpenDoc(
        val client: IsolatedPdfRendererClient,
        /** The host's own copy of the descriptor; the service holds a dup that dies with its process. */
        val pfd: ParcelFileDescriptor,
        val executor: ExecutorService,
        val volId: Int?,
        val holdsSharedProcessSlot: Boolean,
    ) {
        val released = AtomicBoolean(false)
    }

    private val nextHandle = AtomicInteger(1)
    private val openDocs = ConcurrentHashMap<Int, OpenDoc>()

    /**
     * Before API 29 there is no `bindIsolatedService`, so every bind shares one service instance (one
     * process). The service is single-document, hence one document at a time on those devices.
     */
    private val sharedProcessSlot = Semaphore(1)

    data class OpenResult(val handle: Int, val pageCount: Int)
    data class PageSize(val widthPts: Int, val heightPts: Int)

    /** Runs on the calling (background) thread -- opening the proxy fd and binding the service block. */
    fun open(context: Context, volId: Int, fatPath: String): OpenResult {
        requireFallbackAllowed()
        val storageManager = context.getSystemService(Context.STORAGE_SERVICE) as? StorageManager
            ?: throw IOException("Could not obtain StorageManager")

        val handlerThread = HandlerThread("vault_pdf_${volId}_${System.nanoTime()}").apply { start() }
        val handler = Handler(handlerThread.looper)

        var pfd: ParcelFileDescriptor? = null
        var releasedByCallback = false
        try {
            val callback = VaultPdfProxyCallback(volId, fatPath, handlerThread) {
                releasedByCallback = true
            }
            pfd = storageManager.openProxyFileDescriptor(
                ParcelFileDescriptor.MODE_READ_ONLY, callback, handler,
            )
            return openInIsolatedProcess(context, pfd, volId)
        } catch (e: Exception) {
            VeLog.e(TAG, e) { "open: failed (volId=$volId)" }
            // If the proxy callback already released itself (e.g. init failure inside VaultPdfProxyCallback),
            // closing pfd again would double-release the handler thread.
            if (!releasedByCallback) runCatching { pfd?.close() }
            else runCatching { handlerThread.quitSafely() }
            throw e
        }
    }

    /** Opens a PDF that isn't inside a vault -- a plain local `file://` path or a SAF `content://` Uri the app
     *  already has a grant for. Read-only in both cases. */
    fun openLocal(context: Context, uriString: String): OpenResult {
        requireFallbackAllowed()
        val uri = android.net.Uri.parse(uriString)
        val pfd: ParcelFileDescriptor = if (uri.scheme == null || uri.scheme == "file") {
            val path = uri.path ?: uriString
            ParcelFileDescriptor.open(java.io.File(path), ParcelFileDescriptor.MODE_READ_ONLY)
        } else {
            context.contentResolver.openFileDescriptor(uri, "r")
                ?: throw IOException("Could not open the document")
        }
        try {
            return openInIsolatedProcess(context, pfd, volId = null)
        } catch (e: Exception) {
            VeLog.e(TAG, e) { "openLocal: failed" }
            runCatching { pfd.close() }
            throw e
        }
    }

    /**
     * Never a fallback on a device that has the sandboxed viewer. The Dart router already routes by the same
     * check; this makes the guarantee hold even if some other caller (or a bug) asks for the legacy path.
     */
    private fun requireFallbackAllowed() {
        if (isJetpackPdfViewerSupported()) throw PdfFallbackForbiddenException()
    }

    /** Binds a fresh isolated process, passes it [pfd], and registers the document. The caller still owns
     *  [pfd] if this throws. */
    private fun openInIsolatedProcess(context: Context, pfd: ParcelFileDescriptor, volId: Int?): OpenResult {
        val sharedProcess = Build.VERSION.SDK_INT < Build.VERSION_CODES.Q
        if (sharedProcess && !sharedProcessSlot.tryAcquire(SHARED_PROCESS_WAIT_MS, TimeUnit.MILLISECONDS)) {
            throw IOException("PDF renderer busy")
        }
        val handle = nextHandle.getAndIncrement()
        var client: IsolatedPdfRendererClient? = null
        var registered = false
        try {
            val connected = connectClient(context, handle, sharedProcess)
            client = connected
            val pageCount = connected.call(OPEN_TIMEOUT_MS) { it.openDocument(pfd) }
            if (pageCount < 0 || pageCount > PdfRenderLimits.MAX_PAGES) {
                throw RendererProtocolException("implausible page count")
            }
            val executor = Executors.newSingleThreadExecutor { r -> Thread(r, "ve-pdf-doc-$handle") }
            openDocs[handle] = OpenDoc(connected, pfd, executor, volId, sharedProcess)
            registered = true
            return OpenResult(handle, pageCount)
        } finally {
            if (!registered) {
                client?.terminate()
                if (sharedProcess) sharedProcessSlot.release()
            }
        }
    }

    private fun connectClient(context: Context, handle: Int, sharedProcess: Boolean): IsolatedPdfRendererClient {
        var attempt = 0
        while (true) {
            val client = IsolatedPdfRendererClient(context.applicationContext, "pdf$handle") {
                onRendererDied(handle)
            }
            try {
                client.connect(CONNECT_TIMEOUT_MS)
                return client
            } catch (e: RendererTerminatedException) {
                client.terminate()
                // API 26-28 share one service instance. A bind that races the previous document's teardown
                // (the service kills its own process on destroy) can land on the dying process: retry once.
                if (!sharedProcess || ++attempt >= 2) throw e
                Thread.sleep(SHARED_PROCESS_RETRY_DELAY_MS)
            } catch (e: Exception) {
                client.terminate()
                throw e
            }
        }
    }

    /** Every call below is dispatched onto the handle's own single-thread executor and blocks the caller until it
     *  completes: the renderer handles one page at a time, and the service serializes anyway. */
    private fun <T> runOnDocExecutor(handle: Int, block: (OpenDoc) -> T): T {
        val doc = openDocs[handle] ?: throw IOException("Unknown PDF handle $handle")
        // Died (or was killed) while the viewer was open: report it as such, not as a generic failure.
        if (doc.client.isTerminated) throw doc.client.terminatedException()
        try {
            return doc.executor.submit<T> { block(doc) }.get()
        } catch (e: ExecutionException) {
            throw e.cause ?: e
        }
    }

    fun getPageSize(handle: Int, pageIndex: Int): PageSize = runOnDocExecutor(handle) { doc ->
        val size = doc.client.call(PAGE_TIMEOUT_MS) { it.getPageSize(pageIndex) }
        if (size == null || size.size != 2) throw RendererProtocolException("malformed page size")
        PageSize(size[0], size[1])
    }

    /** Renders [pageIndex] at (at most) [widthPx] x [heightPx] and returns PNG bytes. */
    fun renderPage(handle: Int, pageIndex: Int, widthPx: Int, heightPx: Int): ByteArray =
        runOnDocExecutor(handle) { doc ->
            val (w, h) = PdfRenderLimits.fit(widthPx, heightPx)
            val bitmap = doc.client.call(PAGE_TIMEOUT_MS) { it.renderPage(pageIndex, w, h) }
            try {
                // The bitmap was built by a process we do not trust: check it is what we asked for before
                // spending memory on it.
                if (bitmap == null || bitmap.width != w || bitmap.height != h ||
                    bitmap.config != Bitmap.Config.ARGB_8888
                ) {
                    throw RendererProtocolException("unexpected bitmap")
                }
                val out = ByteArrayOutputStream(w * h / 2)
                if (!bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)) {
                    throw IOException("PNG encoding failed")
                }
                out.toByteArray()
            } finally {
                bitmap?.recycle()
            }
        }

    /** Viewer closed: ask the renderer to let go of the document, then kill its process and unbind. */
    fun close(handle: Int) {
        val doc = openDocs.remove(handle) ?: return
        doc.client.closePolitely(CLOSE_TIMEOUT_MS)
        releaseHostSide(doc)
    }

    /** Same end state as [close] without waiting on the renderer; for locks, panic and shutdown. */
    private fun closeNow(handle: Int) {
        val doc = openDocs.remove(handle) ?: return
        doc.client.terminate()
        releaseHostSide(doc)
    }

    /** Called from the client's death callback when the isolated process went away unexpectedly. */
    private fun onRendererDied(handle: Int) {
        val doc = openDocs[handle] ?: return
        // No file name, path or exception text: those can be attacker-chosen.
        VeLog.diagW(TAG) { "isolated PDF renderer terminated unexpectedly (volId=${doc.volId})" }
        // Free the descriptor and thread now; the entry stays so later calls on this handle report the crash.
        releaseHostSide(doc)
    }

    /** Closes the host's descriptor only after the renderer process is gone, so the vault proxy file can release. */
    private fun releaseHostSide(doc: OpenDoc) {
        if (!doc.released.compareAndSet(false, true)) return
        runCatching { doc.pfd.close() }
        doc.executor.shutdownNow()
        if (doc.holdsSharedProcessSlot) sharedProcessSlot.release()
    }

    /** Called when a container locks -- tears down every PDF handle still open against that volume so nothing
     *  keeps calling into [com.aeidolon.vaultexplorer.container.ContainerFileSystem] once the session underneath
     *  it is gone, and no isolated process keeps a decrypted page in memory. */
    fun closeAllForVolume(volId: Int) {
        val handles = openDocs.entries.filter { it.value.volId != null && it.value.volId == volId }.map { it.key }
        for (handle in handles) closeNow(handle)
    }

    /** Called from [MainActivity.onDestroy] as a final safety net. */
    fun closeAll() {
        for (handle in openDocs.keys.toList()) closeNow(handle)
    }
}
