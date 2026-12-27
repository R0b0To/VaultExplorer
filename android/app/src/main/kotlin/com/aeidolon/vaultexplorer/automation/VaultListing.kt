package com.aeidolon.vaultexplorer.automation

/** Builds a LIST_DIR reply from a vault's raw directory entries. */
internal object VaultListing {
    const val MAX_ENTRIES = 5000
    private const val MAX_DEPTH = 64

    /**
     * [entries] are `F|size|unixSecs|path` or `D|0|unixSecs|path`, with paths
     * relative to the listed folder. A listed file is its own only entry.
     */
    data class Listing(val isDirectory: Boolean, val entries: List<String>, val truncated: Boolean)

    private class Entry(val details: String, val name: String) {
        val isDirectory get() = details.startsWith("D|")
    }

    /** `type|size|unixSecs|name`; the name may itself contain '|'. */
    private fun parse(raw: String): Entry? {
        var end = -1
        repeat(3) {
            end = raw.indexOf('|', end + 1)
            if (end < 0) return null
        }
        return Entry(raw.substring(0, end + 1), raw.substring(end + 1))
    }

    /** [path] without surrounding or doubled slashes, or null if it contains "..". */
    fun normalize(path: String?): String? {
        val parts = (path ?: "").split('/').filter { it.isNotEmpty() && it != "." }
        return if (parts.any { it == ".." }) null else parts.joinToString("/")
    }

    private fun join(dir: String, name: String) = if (dir.isEmpty()) name else "$dir/$name"

    /**
     * Lists [path], which must already be normalized. [list] returns one
     * folder's raw entries, or null if it cannot be read. Returns null if
     * there is nothing at [path].
     */
    fun collect(
        path: String,
        recursive: Boolean,
        limit: Int = MAX_ENTRIES,
        list: (String) -> Array<String>?,
    ): Listing? {
        if (path.isNotEmpty()) {
            // Looked up in its parent: listing a missing folder is not reliably an error.
            val name = path.substringAfterLast('/')
            val found = list(path.substringBeforeLast('/', ""))
                ?.firstNotNullOfOrNull { raw -> parse(raw)?.takeIf { it.name == name } }
                ?: return null
            if (!found.isDirectory) return Listing(false, listOf(found.details + found.name), false)
        }

        val lines = ArrayList<String>()
        var truncated = false

        fun walk(dir: String, shownDir: String, depth: Int): Boolean {
            val raw = list(dir) ?: return false
            for (item in raw) {
                // "System:TRUNCATED": the engine's own listing was cut short.
                if (item.startsWith("System:")) {
                    truncated = true
                    continue
                }
                val entry = parse(item) ?: continue
                if (lines.size >= limit) {
                    truncated = true
                    break
                }
                val shown = join(shownDir, entry.name)
                lines.add(entry.details + shown)
                if (recursive && entry.isDirectory) {
                    if (depth >= MAX_DEPTH || !walk(join(dir, entry.name), shown, depth + 1)) truncated = true
                }
            }
            return true
        }

        return if (walk(path, "", 0)) Listing(true, lines, truncated) else null
    }
}
