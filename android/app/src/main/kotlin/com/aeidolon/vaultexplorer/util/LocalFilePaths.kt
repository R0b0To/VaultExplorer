package com.aeidolon.vaultexplorer.util

import com.aeidolon.vaultexplorer.internalvault.AppVaultStore
import java.io.File

/**
 * Turns the "path or URI" strings the Dart side sends for local files into a
 * [File], without ever running a plain path through URI parsing.
 *
 * A raw path such as `/storage/emulated/0/abc#123.txt` is not a URI. Handing it
 * to `android.net.Uri.parse` reads `#123.txt` as a fragment (the name is cut
 * to `abc`) and percent-decodes the rest (`%25` becomes `%`, an invalid
 * `%zz` becomes U+FFFD), so the file that is opened or created is a different
 * one from the one that was asked for. Names containing `#` or `%` are legal
 * on f2fs and exFAT, so this has to hold for every name.
 *
 * Rules, in order:
 *  - a string starting with `/` is a path and is used exactly as given;
 *  - a `file://` URI is decoded the way every other `file://` URI in the app
 *    is ([AppVaultStore.pathFromFileUri]); Dart builds them with `Uri.file`,
 *    which percent-encodes `#`, `%` and `?`;
 *  - a string with any other scheme (`content://`, `usb:` ...) is not a local
 *    file: the result is null and the caller resolves it its own way;
 *  - anything else has no scheme and is taken as a path as given.
 */
object LocalFilePaths {
    private val SCHEME = Regex("^[A-Za-z][A-Za-z0-9+.\\-]*:")

    /** The file [pathOrUri] names, or null when it is a URI that does not point at a local file. */
    fun fileOrNull(pathOrUri: String): File? {
        if (pathOrUri.startsWith("/")) return File(pathOrUri)
        if (pathOrUri.startsWith("file:")) {
            // `file:/x` and `file:///x` name the same file.
            val normalized = if (pathOrUri.startsWith("file://")) pathOrUri else "file://" + pathOrUri.removePrefix("file:")
            return AppVaultStore.pathFromFileUri(normalized)?.let { File(it) }
        }
        return if (SCHEME.containsMatchIn(pathOrUri)) null else File(pathOrUri)
    }

    /** True when [pathOrUri] is a `content://` document or tree URI. */
    fun isContentUri(pathOrUri: String): Boolean = pathOrUri.startsWith("content://")
}
