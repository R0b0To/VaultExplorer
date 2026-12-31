package com.aeidolon.vaultexplorer.container

import android.content.Context
import com.aeidolon.vaultexplorer.VeLog

/**
 * Persisted toggle for [ExternalReadCopy] compatibility mode, kept in plain
 * `SharedPreferences` with an in-memory cache (mirroring `MirrorCacheSettings`).
 *
 * Stored natively rather than inside Flutter's `app_settings.json` on purpose:
 * - [ContainerDocumentsProvider] and [ContainerShareProvider] can read it on a
 *   cold process start before the Flutter engine has booted (or after Light
 *   mode released the UI).
 * - It works around a device-specific Android AppFuse `ENOBUFS` bug, so it must
 *   not travel in cross-device settings backups to unaffected devices.
 *
 * Default: `false` (direct AppFuse streaming, no decrypted bytes on storage).
 */
object ExternalReadCopySettings {
    private const val TAG = "ExternalReadCopySettings"
    internal const val PREFS = "vault_external_read_copy"
    internal const val KEY_ENABLED = "enabled"

    @Volatile
    private var current: Boolean? = null

    fun isEnabled(context: Context): Boolean {
        current?.let { return it }
        val stored = try {
            context.applicationContext
                .getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .getBoolean(KEY_ENABLED, false)
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "could not read external read compatibility setting, defaulting to off" }
            false
        }
        return stored.also { current = it }
    }

    fun setEnabled(context: Context, enabled: Boolean) {
        current = enabled
        try {
            context.applicationContext
                .getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .edit()
                .putBoolean(KEY_ENABLED, enabled)
                .apply()
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "could not save external read compatibility setting" }
        }
    }

    /** Forgets the in-memory copy so the next [isEnabled] re-reads storage (tests). */
    internal fun forgetCachedValue() {
        current = null
    }
}
