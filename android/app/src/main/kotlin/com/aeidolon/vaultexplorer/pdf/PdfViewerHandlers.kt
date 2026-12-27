package com.aeidolon.vaultexplorer.pdf

import com.aeidolon.vaultexplorer.AppExecutors
import com.aeidolon.vaultexplorer.ChannelRouter
import com.aeidolon.vaultexplorer.container.ContainerSessionRegistry
import com.aeidolon.vaultexplorer.OpenDiagnostics
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.errorOnUi
import com.aeidolon.vaultexplorer.invalidArgs
import com.aeidolon.vaultexplorer.successOnUi
import com.aeidolon.vaultexplorer.util.quietly
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import android.annotation.SuppressLint
import android.content.Context
import android.net.Uri
import android.os.Bundle
import android.os.CancellationSignal
import android.os.ParcelFileDescriptor
import android.print.PageRange
import android.print.PrintAttributes
import android.print.PrintDocumentAdapter
import android.print.PrintDocumentInfo
import android.print.PrintManager
import java.io.FileInputStream
import java.io.FileOutputStream

class PdfViewerHandlers(
    private val activity: MainActivity,
    private val pdfExecutor: ExecutorService,
) {
    /** The channel methods this group serves; see [ChannelRouter]. */
    fun registerRoutes(router: ChannelRouter) {
        router.route("openPdf", ::handleOpenPdf)
        router.route("getPdfPageSize", ::handleGetPdfPageSize)
        router.route("renderPdfPage", ::handleRenderPdfPage)
        router.route("closePdf", ::handleClosePdf)
        router.route("renderPdfThumbnail", ::handleRenderPdfThumbnail)
        router.route("isJetpackPdfViewerSupported") { _, result -> handleIsJetpackPdfViewerSupported(result) }
        router.route("registerJetpackPdfSession", ::handleRegisterJetpackPdfSession)
        router.route("revokeJetpackPdfSession", ::handleRevokeJetpackPdfSession)
        router.route("printPdf", ::handlePrintPdf)
    }

    private companion object {
        /** Dart shows the "renderer stopped unexpectedly" state for this code. Keep in sync with
         *  kPdfRendererCrashedCode in lib/core/widgets/pdf_viewer_load_controller.dart. */
        const val CODE_RENDERER_CRASHED = "PDF_RENDERER_CRASHED"
        const val CODE_FALLBACK_FORBIDDEN = "PDF_FALLBACK_FORBIDDEN"
    }

    /**
     * Failures of the legacy (isolated-process) renderer. The error message is only a class/errno tag: nothing
     * the renderer process said and no path or file name ever reaches Dart, which shows fixed strings anyway.
     */
    private fun reportFailure(result: MethodChannel.Result, e: Throwable, defaultCode: String) {
        val code = when (e) {
            is PdfFallbackForbiddenException -> CODE_FALLBACK_FORBIDDEN
            is RendererTerminatedException -> CODE_RENDERER_CRASHED
            else -> defaultCode
        }
        result.errorOnUi(activity, code, OpenDiagnostics.failureTag(e), null)
    }

    fun handleOpenPdf(call: MethodCall, result: MethodChannel.Result) {
        val localUri = call.argument<String>("localUri")
        if (localUri != null) {
            pdfExecutor.execute {
                try {
                    val opened = PdfRendererRegistry.openLocal(activity, localUri)
                    result.successOnUi(activity, mapOf("handle" to opened.handle, "pageCount" to opened.pageCount))
                } catch (e: Exception) {
                    reportFailure(result, e, "PDF_OPEN_FAILED")
                }
            }
            return
        }

        val uriString = call.argument<String>("filePath")
        val fileName = call.argument<String>("fileName")
        if (uriString == null || fileName == null) {
            result.invalidArgs("filePath and fileName (or localUri) required")
            return
        }
        val volId = ContainerSessionRegistry.getVolumeIdByUri(uriString)
        if (volId == null) {
            result.error("NOT_MOUNTED", "Container not mounted", null)
            return
        }
        pdfExecutor.execute {
            try {
                val opened = PdfRendererRegistry.open(activity, volId, fileName)
                result.successOnUi(activity, mapOf("handle" to opened.handle, "pageCount" to opened.pageCount))
            } catch (e: Exception) {
                reportFailure(result, e, "PDF_OPEN_FAILED")
            }
        }
    }

    fun handleGetPdfPageSize(call: MethodCall, result: MethodChannel.Result) {
        val handle = call.argument<Int>("handle")
        val pageIndex = call.argument<Int>("pageIndex")
        if (handle == null || pageIndex == null) {
            result.invalidArgs("handle and pageIndex required")
            return
        }
        pdfExecutor.execute {
            try {
                val size = PdfRendererRegistry.getPageSize(handle, pageIndex)
                result.successOnUi(activity, mapOf("width" to size.widthPts, "height" to size.heightPts))
            } catch (e: Exception) {
                reportFailure(result, e, "PDF_PAGE_SIZE_FAILED")
            }
        }
    }

    fun handleRenderPdfPage(call: MethodCall, result: MethodChannel.Result) {
        val handle = call.argument<Int>("handle")
        val pageIndex = call.argument<Int>("pageIndex")
        val width = call.argument<Int>("width")
        val height = call.argument<Int>("height")
        if (handle == null || pageIndex == null || width == null || height == null) {
            result.invalidArgs("handle, pageIndex, width and height required")
            return
        }
        pdfExecutor.execute {
            try {
                val png = PdfRendererRegistry.renderPage(handle, pageIndex, width, height)
                result.successOnUi(activity, png)
            } catch (e: Exception) {
                reportFailure(result, e, "PDF_RENDER_FAILED")
            }
        }
    }

    fun handleClosePdf(call: MethodCall, result: MethodChannel.Result) {
        val handle = call.argument<Int>("handle")
        if (handle == null) {
            result.invalidArgs("handle required")
            return
        }
        pdfExecutor.execute {
            PdfRendererRegistry.close(handle)
            result.successOnUi(activity, null)
        }
    }

    fun handleIsJetpackPdfViewerSupported(result: MethodChannel.Result) {
        result.success(isJetpackPdfViewerSupported())
    }

    fun handleRegisterJetpackPdfSession(call: MethodCall, result: MethodChannel.Result) {
        val localUri = call.argument<String>("localUri")
        if (localUri != null) {
            result.success(mapOf("contentUri" to localUri))
            return
        }

        val uriString = call.argument<String>("filePath")
        val fileName = call.argument<String>("fileName")
        if (uriString == null || fileName == null) {
            result.invalidArgs("filePath and fileName (or localUri) required")
            return
        }
        val volId = ContainerSessionRegistry.getVolumeIdByUri(uriString)
        if (volId == null) {
            result.error("NOT_MOUNTED", "Container not mounted", null)
            return
        }
        val token = VaultPdfSessionRegistry.register(volId, fileName)
        val contentUri = "content://${activity.packageName}.pdfprovider/$token"
        result.success(mapOf("contentUri" to contentUri, "token" to token))
    }

    /** Devices with the sandboxed viewer only; others render thumbnails through [handleOpenPdf]. */
    @SuppressLint("NewApi") // guarded by isJetpackPdfViewerSupported()
    fun handleRenderPdfThumbnail(call: MethodCall, result: MethodChannel.Result) {
        if (!isJetpackPdfViewerSupported()) {
            result.error("PDF_THUMBNAIL_UNSUPPORTED", "No sandboxed PDF renderer", null)
            return
        }
        val targetSize = call.argument<Int>("targetSize") ?: 180
        val quality = call.argument<Int>("quality") ?: 80
        val localUri = call.argument<String>("localUri")
        var token: String? = null
        val contentUri = if (localUri != null) {
            Uri.parse(localUri)
        } else {
            val uriString = call.argument<String>("filePath")
            val fileName = call.argument<String>("fileName")
            if (uriString == null || fileName == null) {
                result.invalidArgs("filePath and fileName (or localUri) required")
                return
            }
            val volId = ContainerSessionRegistry.getVolumeIdByUri(uriString)
            if (volId == null) {
                result.error("NOT_MOUNTED", "Container not mounted", null)
                return
            }
            // Revoked below, and by a lock of this volume in the meantime.
            val session = VaultPdfSessionRegistry.register(volId, fileName)
            token = session
            Uri.parse("content://${activity.packageName}.pdfprovider/$session")
        }
        AppExecutors.pdfThumbnail.execute {
            try {
                val jpeg = PdfThumbnailRenderer.render(activity, contentUri, targetSize, quality)
                result.successOnUi(activity, jpeg)
            } catch (e: Exception) {
                reportFailure(result, e, "PDF_THUMBNAIL_FAILED")
            } finally {
                token?.let(VaultPdfSessionRegistry::revoke)
            }
        }
    }

    fun handlePrintPdf(call: MethodCall, result: MethodChannel.Result) {
    val uriString = call.argument<String>("filePath")
    val fileName = call.argument<String>("fileName") ?: "Document.pdf"
    val localUri = call.argument<String>("localUri")

    val printManager = activity.getSystemService(Context.PRINT_SERVICE) as? PrintManager
    if (printManager == null) {
        result.error("PRINT_FAILED", "PrintManager unavailable", null)
        return
    }

    try {
        val jobName = "${activity.getString(com.aeidolon.vaultexplorer.R.string.app_name)} - $fileName"

        printManager.print(jobName, object : PrintDocumentAdapter() {
            override fun onLayout(
                oldAttributes: PrintAttributes?,
                newAttributes: PrintAttributes,
                cancellationSignal: CancellationSignal?,
                callback: LayoutResultCallback,
                extras: Bundle?
            ) {
                if (cancellationSignal?.isCanceled == true) {
                    callback.onLayoutCancelled()
                    return
                }
                val info = PrintDocumentInfo.Builder(fileName)
                    .setContentType(PrintDocumentInfo.CONTENT_TYPE_DOCUMENT)
                    .build()
                callback.onLayoutFinished(info, true)
            }

            override fun onWrite(
                pages: Array<out PageRange>?,
                destination: ParcelFileDescriptor,
                cancellationSignal: CancellationSignal?,
                callback: WriteResultCallback
            ) {
                pdfExecutor.execute {
                    var inputPfd: ParcelFileDescriptor? = null
                    try {
                        // Open decrypted stream straight from session registry or local URI
                        inputPfd = if (localUri != null) {
                            activity.contentResolver.openFileDescriptor(android.net.Uri.parse(localUri), "r")
                        } else {
                            val volId = ContainerSessionRegistry.getVolumeIdByUri(uriString!!)
                                ?: throw IllegalStateException("Container not mounted")
                            val token = VaultPdfSessionRegistry.register(volId, fileName)
                            VaultPdfSessionRegistry.open(activity, token)
                        }

                        if (inputPfd == null) throw IllegalStateException("Could not open source PDF stream")

                        FileInputStream(inputPfd.fileDescriptor).use { input ->
                            FileOutputStream(destination.fileDescriptor).use { output ->
                                val buffer = ByteArray(64 * 1024)
                                var bytesRead: Int
                                while (input.read(buffer).also { bytesRead = it } != -1) {
                                    if (cancellationSignal?.isCanceled == true) {
                                        activity.runOnUiThread { callback.onWriteCancelled() }
                                        return@execute
                                    }
                                    output.write(buffer, 0, bytesRead)
                                }
                            }
                        }

                        activity.runOnUiThread {
                            callback.onWriteFinished(arrayOf(PageRange.ALL_PAGES))
                        }
                    } catch (e: Exception) {
                        activity.runOnUiThread { callback.onWriteFailed(e.message) }
                    } finally {
                        quietly { inputPfd?.close() }
                    }
                }
            }
        }, null)

        result.success(true)
    } catch (e: Exception) {
        result.error("PRINT_FAILED", e.message, null)
    }
}

    fun handleRevokeJetpackPdfSession(call: MethodCall, result: MethodChannel.Result) {
        call.argument<String>("token")?.let { VaultPdfSessionRegistry.revoke(it) }
        result.success(null)
    }

    
}