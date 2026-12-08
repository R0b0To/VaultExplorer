package com.aeidolon.vaultexplorer.bridge

import java.io.OutputStream

/**
 * What the native container splitter / joiner (`cpp/xfer`, via `NativeEngine.xferSplitNative` /
 * `xferJoinNative`) asks of Android: where its outputs go. The native code decides *which* files exist --
 * part names, the manifest, the joined file -- and does all the copying; this only creates and removes
 * files in the destination folder, which on Android may be a plain folder or a SAF document tree.
 *
 * Called from native code on the thread that made the call. None of the methods may throw: the native side
 * clears a pending exception and fails the operation, losing its message -- so an implementation catches,
 * remembers the reason and answers null (see [com.aeidolon.vaultexplorer.handlers.SplitJoinHandlers]).
 * This interface is in the `bridge` package, which the R8 rules keep, because native code looks its methods up
 * by name.
 */
interface XferHost {
    /** Creates the output [name] in the destination folder, replacing one of that name; null if it cannot. */
    fun createOutput(name: String): OutputStream?

    /** Removes [name] again (an unfinished part, a cancelled join's output); best effort. */
    fun deleteOutput(name: String)

    /** The native side's reason for a failure, for a host that has no better one of its own. */
    fun reportError(message: String)
}

/** Result codes of the native split / join entry points. */
object XferResult {
    const val OK = 0
    const val FAILED = 1
    const val CANCELLED = 2
}
