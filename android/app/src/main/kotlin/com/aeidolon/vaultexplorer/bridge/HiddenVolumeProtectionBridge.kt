package com.aeidolon.vaultexplorer.bridge

import io.flutter.plugin.common.MethodChannel

object HiddenVolumeProtectionBridge {
    @Volatile
    var channel: MethodChannel? = null

    @JvmStatic
    fun reportTriggered(volId: Int) {
        DartEvents.post(channel, "onHiddenVolumeProtectionTriggered") { mapOf("volId" to volId) }
    }
}
