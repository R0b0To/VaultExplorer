package com.aeidolon.vaultexplorer.pdf

import android.os.HandlerThread
import com.aeidolon.vaultexplorer.container.ReadOnlyStreamCallback

/** Serves a vault PDF to [android.graphics.pdf.PdfRenderer] / the Jetpack viewer as a read-only file descriptor. */
class VaultPdfProxyCallback(
    volId: Int,
    fatPath: String,
    handlerThread: HandlerThread,
    onReleased: () -> Unit,
) : ReadOnlyStreamCallback(volId, fatPath, null, handlerThread, "VaultPdfProxyCallback", onReleased)
