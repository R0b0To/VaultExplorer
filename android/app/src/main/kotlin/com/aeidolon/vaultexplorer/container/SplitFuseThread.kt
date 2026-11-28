package com.aeidolon.vaultexplorer.container

import android.os.Handler
import android.os.HandlerThread

/**
 * The thread that serves `SplitFuseCallback` -- the proxy file descriptor behind
 * every unlocked container whose backing file(s) can only be reached through
 * SAF (split containers, cloud/non-random-access sources).
 *
 * It used to be owned by the Activity-scoped `VaultUnlockHandlers` and quit in
 * `onDestroy`. But those vaults outlive the Activity: with the keep-alive
 * service running, the user can swipe the app away (or the UI can be released
 * on purpose, see HeadlessUiPolicy) while the container stays unlocked and
 * other apps keep reading it through the DocumentsProvider. Quitting the thread
 * then strands every read of the container's backing file, so the thread is
 * process-scoped instead. It costs one idle thread, and is never quit.
 */
internal object SplitFuseThread {
    val handler: Handler by lazy {
        val thread = HandlerThread("split-container-fuse")
        thread.start()
        Handler(thread.looper)
    }
}
