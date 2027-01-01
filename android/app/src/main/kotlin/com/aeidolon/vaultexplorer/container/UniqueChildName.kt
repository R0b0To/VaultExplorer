package com.aeidolon.vaultexplorer.container

/**
 * What two names have in common when a volume may treat them as one file: FAT, exFAT and NTFS ignore case, and
 * FatFs drops trailing dots and spaces. Erring towards "same" only costs a number on the new name.
 */
fun childNameKey(name: String): String = name.trimEnd(' ', '.').lowercase()

/** The name a new document gets: [requested], or "stem (n).ext" if that is taken. */
fun uniqueChildName(requested: String, isDirectory: Boolean, isTaken: (String) -> Boolean): String {
    if (!isTaken(requested)) return requested
    val dot = if (isDirectory) -1 else requested.lastIndexOf('.')
    var stem = if (dot > 0) requested.substring(0, dot) else requested
    val extension = if (dot > 0) requested.substring(dot) else ""
    for (number in 1..9999) {
        val suffix = " ($number)$extension"
        // Stay within the 255 bytes a name may have.
        while (stem.length > 1 && (stem + suffix).toByteArray().size > 255) {
            stem = stem.dropLast(if (stem.last().isLowSurrogate()) 2 else 1)
        }
        val candidate = stem + suffix
        if (!isTaken(candidate)) return candidate
    }
    throw IllegalStateException("No free name for $requested")
}
