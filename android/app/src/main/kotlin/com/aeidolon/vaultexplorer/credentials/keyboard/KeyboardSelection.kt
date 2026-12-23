package com.aeidolon.vaultexplorer.credentials.keyboard

import android.os.SystemClock
import com.aeidolon.vaultexplorer.credentials.CredentialRepository

/**
 * Which item the keyboard types from. Holds only where the item is, never its
 * values, and expires after [LIFETIME_MILLIS] or when its vault locks.
 */
object KeyboardSelection {
    private const val LIFETIME_MILLIS = 5 * 60_000L

    class Ref(val vaultId: String, val path: String, val chosenAt: Long)

    @Volatile
    private var ref: Ref? = null

    fun select(vaultId: String, path: String) {
        ref = Ref(vaultId, path, SystemClock.elapsedRealtime())
    }

    fun current(): Ref? {
        val value = ref ?: return null
        val expired = SystemClock.elapsedRealtime() - value.chosenAt > LIFETIME_MILLIS
        if (expired || CredentialRepository.access.vaults().none { it.id == value.vaultId }) {
            ref = null
        }
        return ref
    }

    fun clear() {
        ref = null
    }
}
