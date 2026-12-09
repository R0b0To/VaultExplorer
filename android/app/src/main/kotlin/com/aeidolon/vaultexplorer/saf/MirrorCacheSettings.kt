package com.aeidolon.vaultexplorer.saf

import android.content.Context
import com.aeidolon.vaultexplorer.VeLog

/**
 * The read-cache size the user picked ([MirrorCacheLimit]), kept in app
 * preferences and read through an in-memory copy: the budget is consulted on
 * every pull, which must not touch SharedPreferences each time.
 *
 * Native-only on purpose: it describes how this device's SAF mirror behaves,
 * not something to carry in a settings backup to another device.
 */
object MirrorCacheSettings {
    private const val TAG = "MirrorCacheSettings"
    private const val PREFS = "vault_mirror_cache"
    private const val KEY_LIMIT = "limit"

    @Volatile
    private var current: MirrorCacheLimit? = null

    fun limit(context: Context): MirrorCacheLimit {
        current?.let { return it }
        val stored = try {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY_LIMIT, null)
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "could not read the mirror cache limit, using automatic" }
            null
        }
        return MirrorCacheLimit.fromId(stored).also { current = it }
    }

    /** Forgets the in-memory copy so the next [limit] re-reads storage (tests). */
    internal fun forgetCachedValue() {
        current = null
    }

    fun setLimit(context: Context, limit: MirrorCacheLimit) {
        current = limit
        try {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(KEY_LIMIT, limit.id).apply()
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "could not save the mirror cache limit" }
        }
    }
}
