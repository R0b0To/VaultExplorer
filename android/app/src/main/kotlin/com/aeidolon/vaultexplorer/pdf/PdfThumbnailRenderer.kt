@file:OptIn(androidx.pdf.ExperimentalPdfApi::class)

package com.aeidolon.vaultexplorer.pdf

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.util.Size
import androidx.annotation.RequiresExtension
import androidx.pdf.SandboxedPdfLoader
import java.io.ByteArrayOutputStream
import java.io.IOException
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlin.math.max
import kotlin.math.roundToInt

/**
 * Page 1 of a PDF as a picture, for file-manager thumbnails on devices with the sandboxed viewer.
 *
 * Goes through [SandboxedPdfLoader], the same loader `PdfViewerFragment` uses, so the file is parsed in the
 * sandboxed renderer and never in this process. Devices without it use [PdfRendererRegistry] instead.
 */
internal object PdfThumbnailRenderer {
    private const val TIMEOUT_MS = 20_000L
    private const val MAX_EDGE = 1024

    /** JPEG bytes, long edge at most [targetSize]. Blocks: call off the main thread. */
    @RequiresExtension(extension = Build.VERSION_CODES.S, version = 13)
    fun render(context: Context, uri: Uri, targetSize: Int, quality: Int): ByteArray = runBlocking {
        withTimeout(TIMEOUT_MS) {
            SandboxedPdfLoader(context).openDocument(uri, null).use { document ->
                if (document.pageCount < 1) throw IOException("no pages")
                val page = document.getPageInfo(0)
                val longEdge = max(page.width, page.height)
                if (page.width <= 0 || page.height <= 0) throw IOException("empty page")
                val scale = targetSize.coerceIn(1, MAX_EDGE).toFloat() / longEdge
                val size = Size(
                    (page.width * scale).roundToInt().coerceAtLeast(1),
                    (page.height * scale).roundToInt().coerceAtLeast(1),
                )
                document.getPageBitmapSource(0).use { source ->
                    encode(source.getBitmap(size), quality)
                }
            }
        }
    }

    /** Flattens onto white (JPEG has no transparency) and recycles [page]. */
    private fun encode(page: Bitmap, quality: Int): ByteArray {
        val flat = Bitmap.createBitmap(page.width, page.height, Bitmap.Config.ARGB_8888)
        try {
            Canvas(flat).apply {
                drawColor(Color.WHITE)
                drawBitmap(page, 0f, 0f, null)
            }
            val out = ByteArrayOutputStream()
            if (!flat.compress(Bitmap.CompressFormat.JPEG, quality.coerceIn(10, 100), out)) {
                throw IOException("JPEG encoding failed")
            }
            return out.toByteArray()
        } finally {
            flat.recycle()
            page.recycle()
        }
    }
}
