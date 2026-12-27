package com.aeidolon.vaultexplorer.automation

import java.io.File
import java.io.IOException

/**
 * A private way to get an action's result back, for a caller that cannot
 * listen for the result broadcast.
 *
 * A shell (Termux, `adb shell`) can send a broadcast with `am` but cannot
 * register a receiver, and Android 14+ no longer hands `am` the result of an
 * ordered broadcast. Such a caller passes `reply_file`, the path of a file in
 * shared storage that does not exist yet, and reads the result from it. The
 * result is then not broadcast.
 *
 * Only reached once the API token has been checked. The path is restricted
 * anyway, because this app may write to far more places than its caller: it
 * has to be a new file ending in [SUFFIX] inside shared storage.
 *
 * The format is one `name=value` per line, so that a POSIX shell can read it.
 * The names are those of the result broadcast's extras.
 */
internal object AutomationReplyFile {
    const val SUFFIX = ".veresult"

    /** The file [requested] names, or null if a reply must not be written there. */
    fun resolve(requested: String?, storageRoot: File): File? {
        if (requested == null || !requested.startsWith("/") || requested.contains('\u0000')) return null
        val raw = File(requested)
        val name = raw.name
        if (!name.endsWith(SUFFIX) || name.length == SUFFIX.length) return null
        return try {
            // Canonical, so that neither ".." nor a link leads outside.
            val parent = raw.parentFile?.canonicalFile ?: return null
            val root = storageRoot.canonicalPath
            val inside = parent.path == root || parent.path.startsWith(root + File.separator)
            val target = File(parent, name)
            if (inside && parent.isDirectory && !target.exists()) target else null
        } catch (_: IOException) {
            null
        }
    }

    /** Fields with a null value are left out. A name may repeat. */
    fun encode(fields: List<Pair<String, Any?>>): String = buildString {
        for ((name, value) in fields) {
            if (value == null) continue
            append(name).append('=')
            append(value.toString().replace('\r', ' ').replace('\n', ' '))
            append('\n')
        }
    }

    /** Writes [content] to [target] so that a reader never sees part of a reply. */
    fun write(target: File, content: String): Boolean {
        val part = File(target.parentFile, "${target.name}.part")
        var created = false
        return try {
            created = part.createNewFile()
            if (!created) return false
            part.writeText(content, Charsets.UTF_8)
            !target.exists() && part.renameTo(target)
        } catch (_: IOException) {
            false
        } catch (_: SecurityException) {
            false
        } finally {
            if (created && part.exists()) part.delete()
        }
    }
}
