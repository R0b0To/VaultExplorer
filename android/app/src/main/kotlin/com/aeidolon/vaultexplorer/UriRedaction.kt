package com.aeidolon.vaultexplorer

import android.net.Uri

/**
 * Log-safe form of a document URI or file path: keeps what helps diagnose a report (the provider's
 * authority, whether it is a tree or a document, the file extension) and drops everything that
 * names the user's files.
 *
 * One copy for every log line that mentions a container or document URI. It used to be pasted into
 * both ContainerLifecycleCore and VaultUnlockHandlers, so a change to what counts as sensitive had
 * to be made twice.
 */
internal fun censorUri(rawUri: String?): String {
    if (rawUri.isNullOrEmpty()) return "<null>"
    if (rawUri.startsWith("content://")) {
        return try {
            val u = Uri.parse(rawUri)
            val authority = u.authority ?: "unknown"
            val lastPath = u.lastPathSegment ?: ""
            val ext = if (lastPath.contains(".")) "." + lastPath.substringAfterLast(".") else ""
            val isTree = rawUri.contains("/tree/")
            val isDoc = rawUri.contains("/document/")
            val kind = if (isTree && isDoc) "tree+doc" else if (isTree) "tree" else "doc"
            "content://$authority/[$kind${if (ext.isNotEmpty()) "*$ext" else ""}]"
        } catch (_: Exception) {
            "content://[REDACTED_URI]"
        }
    }
    val ext = if (rawUri.contains(".")) "." + rawUri.substringAfterLast(".") else ""
    return "file://[path]/***$ext"
}
