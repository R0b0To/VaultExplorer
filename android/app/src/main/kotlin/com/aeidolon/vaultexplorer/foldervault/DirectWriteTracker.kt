package com.aeidolon.vaultexplorer.foldervault

import java.util.concurrent.ConcurrentHashMap

/**
 * The writes of a [SafFolderVaultStorage] that go straight to the real
 * document instead of being staged in the mirror, by normalised path, each
 * with the real document it opens.
 *
 * Why this is bookkeeping worth its own class: a direct write leaves the mirror
 * file as an EMPTY placeholder, so pushing it -- which is what a staged write's
 * publish does -- would overwrite the real file with nothing. An entry must
 * therefore survive whatever happens between "write begins" and "publish": in
 * particular a rename of the file or of a folder above it, which re-keys the
 * path ([renamed]). It is plain JVM (no Android types) so that is unit-tested.
 */
internal class DirectWriteTracker<T : Any> {
    private val targets = ConcurrentHashMap<String, T>()

    val size: Int get() = targets.size

    fun begin(path: String, target: T) {
        targets[path] = target
    }

    fun targetOf(path: String): T? = targets[path]

    fun isActive(path: String): Boolean = targets.containsKey(path)

    /** The write at [path] is complete (or being given up): returns its target, or null if it was not direct. */
    fun finish(path: String): T? = targets.remove(path)

    /** A file or folder at [from] was renamed to [to]: carries every write at or under it along. */
    fun renamed(from: String, to: String) {
        val prefix = "$from/"
        // Collected by iterating the live view, not `keys.toList()`, which can
        // throw when an entry is removed concurrently (see MirrorCacheLedger.retainIf).
        val affected = ArrayList<String>()
        for (key in targets.keys) if (key == from || key.startsWith(prefix)) affected.add(key)
        for (key in affected) {
            val moved = if (key == from) to else "$to/${key.substring(prefix.length)}"
            targets.remove(key)?.let { targets[moved] = it }
        }
    }

    /** The file or folder at [path] was deleted: forgets every write at or under it. */
    fun removed(path: String) {
        val prefix = "$path/"
        targets.keys.removeIf { it == path || it.startsWith(prefix) }
    }

    fun clear() = targets.clear()
}
