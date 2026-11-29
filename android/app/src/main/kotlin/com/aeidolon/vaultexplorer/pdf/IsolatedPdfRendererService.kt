package com.aeidolon.vaultexplorer.pdf

import android.app.Service
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.Matrix
import android.graphics.pdf.PdfRenderer
import android.os.IBinder
import android.os.ParcelFileDescriptor
import android.os.Process

/**
 * Runs `android.graphics.pdf.PdfRenderer` (PDFium, C++) for the legacy PDF path, declared in the manifest as
 * `android:isolatedProcess="true"` + `android:exported="false"`.
 *
 * This is the ONLY file allowed to import PdfRenderer (scripts/check_code_boundaries.py enforces it): a
 * memory-corruption bug in PDFium must land in a process with no permissions, no file access, no network and
 * none of the vault's keys or decrypted buffers, never in the main process.
 *
 * The instance is single-use. The first [IIsolatedPdfRenderer.openDocument] call, successful or not, consumes
 * it; once PDFium has parsed an untrusted file this process is treated as tainted and is never reused for a
 * second document. [onDestroy] kills the process so the system cannot hand it to the next binder either.
 */
class IsolatedPdfRendererService : Service() {

    private val lock = Any()
    private var renderer: PdfRenderer? = null
    private var source: ParcelFileDescriptor? = null
    private var used = false

    /** Kept only so its native memory is released as soon as the next render starts (see [renderPage]). */
    private var lastBitmap: Bitmap? = null

    private val binder = object : IIsolatedPdfRenderer.Stub() {
        override fun openDocument(pfd: ParcelFileDescriptor?): Int = guarded("open") {
            synchronized(lock) {
                check(!used) { "renderer instance already used" }
                used = true
                requireNotNull(pfd) { "missing descriptor" }
                source = pfd
                val opened = PdfRenderer(pfd)
                renderer = opened
                opened.pageCount
            }
        }

        override fun getPageCount(): Int = guarded("pageCount") {
            synchronized(lock) { openRenderer().pageCount }
        }

        override fun getPageSize(pageIndex: Int): IntArray = guarded("pageSize") {
            synchronized(lock) {
                openRenderer().openPage(pageIndex).use { page -> intArrayOf(page.width, page.height) }
            }
        }

        override fun renderPage(pageIndex: Int, width: Int, height: Int): Bitmap = guarded("render") {
            synchronized(lock) {
                require(PdfRenderLimits.isAcceptable(width, height)) { "unacceptable bitmap size" }
                // The previous reply was fully written before the host could send this request.
                lastBitmap?.recycle()
                lastBitmap = null

                val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
                bitmap.eraseColor(Color.WHITE)
                openRenderer().openPage(pageIndex).use { page ->
                    val matrix = Matrix().apply {
                        setScale(width.toFloat() / page.width, height.toFloat() / page.height)
                    }
                    page.render(bitmap, null, matrix, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)
                }
                lastBitmap = bitmap
                bitmap
            }
        }

        override fun closeDocument() = guarded("close") {
            synchronized(lock) { releaseLocked() }
        }
    }

    override fun onBind(intent: Intent?): IBinder = binder

    override fun onUnbind(intent: Intent?): Boolean = false

    override fun onDestroy() {
        synchronized(lock) { releaseLocked() }
        super.onDestroy()
        // Never let a process that parsed an untrusted PDF be reused.
        Process.killProcess(Process.myPid())
    }

    private fun openRenderer(): PdfRenderer =
        checkNotNull(renderer) { "no document open" }

    private fun releaseLocked() {
        lastBitmap?.recycle()
        lastBitmap = null
        runCatching { renderer?.close() }
        renderer = null
        runCatching { source?.close() }
        source = null
    }

    /**
     * An exception type Binder cannot marshal (IOException, a PDFium-reported error...) would escape the
     * binder thread and crash this process. That is survivable, but it makes every ordinary "this file is
     * corrupt" look like an attack, so everything is folded into marshalable types here. Only the class name
     * is kept: no message ever travels back, and none is shown to the user.
     */
    private inline fun <T> guarded(op: String, block: () -> T): T = try {
        block()
    } catch (e: SecurityException) {
        throw e // PdfRenderer: password-protected document
    } catch (e: IllegalArgumentException) {
        throw e
    } catch (e: IllegalStateException) {
        throw e
    } catch (e: Throwable) {
        throw IllegalStateException("$op failed: ${e.javaClass.simpleName}")
    }
}
