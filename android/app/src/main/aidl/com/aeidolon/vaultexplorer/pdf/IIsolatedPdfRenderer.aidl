package com.aeidolon.vaultexplorer.pdf;

import android.graphics.Bitmap;
import android.os.ParcelFileDescriptor;

/**
 * Binder boundary between the main app process and IsolatedPdfRendererService,
 * which runs android.graphics.pdf.PdfRenderer (PDFium) in an isolated process.
 *
 * One document per service instance: openDocument may succeed or fail exactly
 * once, after which the host discards the instance (and its process).
 *
 * Errors cross this boundary only as IllegalStateException /
 * IllegalArgumentException / SecurityException (the types Binder can marshal).
 * The host never shows their messages to the user: they come from a process
 * that is assumed to be attacker-influenced.
 */
interface IIsolatedPdfRenderer {
    /** [pfd] must be read-only and seekable. Returns the page count. */
    int openDocument(in ParcelFileDescriptor pfd);

    int getPageCount();

    /** Page size in PDF points as {width, height}. */
    int[] getPageSize(int pageIndex);

    /**
     * Renders to an ARGB_8888 bitmap of exactly [width] x [height]. The bitmap
     * travels over Binder in shared memory, so there is no 1 MB transaction
     * limit to hit.
     */
    Bitmap renderPage(int pageIndex, int width, int height);

    void closeDocument();
}
