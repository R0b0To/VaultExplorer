package com.aeidolon.vaultexplorer.pdf

import java.io.IOException
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sqrt

/** The isolated renderer process is gone (crashed / killed), hung and was killed by the watchdog, or was closed. */
class RendererTerminatedException(val reason: Reason) : IOException("isolated PDF renderer terminated: $reason") {
    enum class Reason { CRASHED, TIMED_OUT, CLOSED }
}

/** The renderer answered with something the host refuses to trust (bad page count, wrong bitmap size/config...). */
class RendererProtocolException(message: String) : IOException(message)

/**
 * Thrown when the legacy fallback is asked for on a device where the sandboxed AndroidX viewer exists.
 * This is the native half of "fail closed": whatever the Dart side decides, an in-process-free fallback
 * is never reachable as a downgrade on a device that has the sandboxed viewer.
 */
class PdfFallbackForbiddenException : IllegalStateException(
    "fallback PDF renderer is not available where the sandboxed viewer is supported",
)

/** Bounds shared by the host and the isolated service (same APK, so both see the same constants). */
internal object PdfRenderLimits {
    const val MAX_PAGES = 100_000
    const val MAX_EDGE = 16_384
    const val MAX_PIXELS = 24_000_000L

    /**
     * Scales ([width], [height]) down, keeping the aspect ratio, until both limits hold. Page sizes come
     * from the (untrusted) PDF, so a 1 x 1000 pt page must not turn into a multi-gigabyte bitmap.
     */
    fun fit(width: Int, height: Int): Pair<Int, Int> {
        val w = max(width, 1)
        val h = max(height, 1)
        val byEdge = min(1.0, MAX_EDGE.toDouble() / max(w, h))
        val byPixels = min(1.0, sqrt(MAX_PIXELS.toDouble() / (w.toDouble() * h)))
        val s = min(byEdge, byPixels)
        if (s >= 1.0) return w to h
        return max((w * s).toInt(), 1) to max((h * s).toInt(), 1)
    }

    fun isAcceptable(width: Int, height: Int): Boolean =
        width in 1..MAX_EDGE && height in 1..MAX_EDGE && width.toLong() * height <= MAX_PIXELS
}
