package com.aeidolon.vaultexplorer.bridge

object UnlockProgressBridge {
    @JvmStatic
    fun reportProgress(volId: Int, attempted: Int, total: Int, hashId: Int, cipherId: Int, format: Int, slot: Int) {
        val formatStr = when (format) {
            1 -> "luks1"
            2 -> "luks2"
            3 -> "bitlocker"
            else -> "veracrypt"
        }
        DartEvents.post(EngineChannels.front(), "onUnlockProgress") {
            mapOf(
                "volId" to volId,
                "attempted" to attempted,
                "total" to total,
                "hashId" to hashId,
                "cipherId" to cipherId,
                "containerFormat" to formatStr,
                "slot" to slot,
            )
        }
    }
}