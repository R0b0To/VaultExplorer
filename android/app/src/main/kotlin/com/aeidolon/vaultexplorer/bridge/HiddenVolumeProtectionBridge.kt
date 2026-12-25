package com.aeidolon.vaultexplorer.bridge

object HiddenVolumeProtectionBridge {
    @JvmStatic
    fun reportTriggered(volId: Int) {
        EngineChannels.broadcast("onHiddenVolumeProtectionTriggered") { mapOf("volId" to volId) }
    }
}
