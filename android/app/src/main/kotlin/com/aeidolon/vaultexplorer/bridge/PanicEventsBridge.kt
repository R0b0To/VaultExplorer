package com.aeidolon.vaultexplorer.bridge

import android.content.Context
import com.aeidolon.vaultexplorer.panic.PanicHooks

/**
 * Tells every running engine that a panic wipe purged sessions or credentials.
 *
 * Installed once per process, not per window: a window that closed used to take the hooks with it,
 * or leave them pointing at its dead engine.
 */
object PanicEventsBridge : PanicHooks {
    override fun onAfterSessionPurge(context: Context) {
        EngineChannels.broadcast("onPanicSessionPurged", sendNowOnMain = true) { null }
    }

    override fun onAfterCredentialPurge(context: Context) {
        EngineChannels.broadcast("onPanicCredentialsPurged", sendNowOnMain = true) { null }
    }
}
