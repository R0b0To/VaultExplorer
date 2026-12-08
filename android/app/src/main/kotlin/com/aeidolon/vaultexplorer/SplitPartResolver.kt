package com.aeidolon.vaultexplorer

import java.io.File

/**
 * Resolves an on-disk split-container part sequence by naming convention (`<name>.NNN` / `<name>.partN`).
 * The naming rules are the native splitter's (cpp/xfer, `xfer::resolvePartSequence`) -- the same code that
 * writes the parts and that joins them, on Android and on desktop -- so this is only the [File] shaped door to
 * it for the callers that mount a split container without joining it
 * ([com.aeidolon.vaultexplorer.LocalSplitFuseCallback]).
 */
object SplitPartResolver {
    /**
     * Resolves [firstFile]'s sibling chunk sequence in its own folder. Returns just [firstFile] itself when its
     * name doesn't match the ".NNN"/".partN" shape (a plain, unsplit file was picked) or when part 1 of the
     * sequence doesn't exist -- callers still do something sensible with what was picked.
     */
    fun resolvePartSequence(firstFile: File): List<File> {
        val dir = firstFile.parentFile ?: return listOf(firstFile)
        val names = NativeEngine.xferPartSequenceNative(firstFile.path)
        if (names.isNullOrEmpty()) return listOf(firstFile)
        return names.map { File(dir, it) }
    }
}
