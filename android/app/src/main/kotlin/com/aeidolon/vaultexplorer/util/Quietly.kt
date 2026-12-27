package com.aeidolon.vaultexplorer.util

/**
 * Runs a best-effort [block] (closing, releasing or deleting something that is already being
 * discarded) and ignores any [Exception]: a failure here changes nothing the caller could act on.
 *
 * Use it only where swallowing is right. Anything whose failure matters needs its own handling.
 */
inline fun quietly(block: () -> Unit) {
    try {
        block()
    } catch (_: Exception) {
        // Deliberately ignored; see the KDoc.
    }
}
