package com.aeidolon.vaultexplorer.quickcapture

import android.content.Context

/**
 * Whether the Quick Capture Quick Settings tile is meant to be active.
 * Mirrors [com.aeidolon.vaultexplorer.panic.PanicSettings] -- a plain,
 * unencrypted SharedPreferences store, since knowing "this device has a
 * Quick Capture tile enabled" gives an observer nothing beyond what
 * seeing the tile itself (or the app being installed) already reveals.
 *
 * Deliberately its own store rather than reusing PanicSettings' prefs
 * file, for the same narrow-blast-radius reasoning PanicSettings' own
 * doc comment gives for keeping PanicKit/duress settings separate.
 */
object QuickCaptureSettings {
    private const val PREFS_NAME = "vaultexplorer_quick_capture_settings"
    private const val PREF_TILE_ENABLED = "tile_enabled"
    private const val PREF_INBOX_ENABLED = "save_target_inbox_enabled"
    private const val PREF_DEVICE_ENABLED = "save_target_device_enabled"
    private const val PREF_DEVICE_TREE_URI = "save_target_device_tree_uri"
    private const val PREF_DEVICE_FOLDER_NAME = "save_target_device_folder_name"
    private const val PREF_DEFAULT_MODE = "save_default_mode"
    private const val PREF_LAST_TARGET = "save_last_target"
    private const val PREF_STASH_ON_SHUTTER = "save_stash_on_shutter"

    /** What Save does without asking: [MODE_ASK] shows the sheet, [MODE_LAST] repeats the last pick, the rest name a target. */
    const val MODE_ASK = "ask"
    const val MODE_LAST = "last"
    private val DEFAULT_MODES = setOf(MODE_ASK, MODE_LAST, "vault", "app", "device")
    private val TARGET_KEYS = setOf("vault", "app", "device")

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    /** Off by default -- [CaptureTileService] checks this before treating
     *  a tile click as a real request, and the Settings screen flips it
     *  once the person has actually opted in. */
    fun isTileEnabled(context: Context): Boolean =
        prefs(context).getBoolean(PREF_TILE_ENABLED, false)

    fun setTileEnabled(context: Context, enabled: Boolean) {
        prefs(context).edit().putBoolean(PREF_TILE_ENABLED, enabled).apply()
    }

    // ---- "Save without unlocking" targets ------------------------------------
    // Where a capture may go when the person has no time to unlock a vault. Same
    // plain store as the tile flag: these only say which options the save sheet
    // offers (and the name of a folder the person picked), never any content.

    /** Encrypted app-storage inbox. On by default: it never writes plaintext. */
    fun isInboxEnabled(context: Context): Boolean =
        prefs(context).getBoolean(PREF_INBOX_ENABLED, true)

    /** Plain files in a device folder. Off until the person opts in *and* picks a folder. */
    fun isDeviceSaveEnabled(context: Context): Boolean =
        prefs(context).getBoolean(PREF_DEVICE_ENABLED, false) && deviceFolderTreeUri(context) != null

    fun deviceFolderTreeUri(context: Context): String? =
        prefs(context).getString(PREF_DEVICE_TREE_URI, null)?.takeIf { it.isNotBlank() }

    fun deviceFolderName(context: Context): String? =
        prefs(context).getString(PREF_DEVICE_FOLDER_NAME, null)?.takeIf { it.isNotBlank() }

    /** [MODE_ASK] unless a known mode was stored. */
    fun defaultSaveMode(context: Context): String =
        prefs(context).getString(PREF_DEFAULT_MODE, MODE_ASK)?.takeIf { it in DEFAULT_MODES } ?: MODE_ASK

    /** "vault", "app" or "device": what the person picked in the save sheet last time. */
    fun lastSaveTarget(context: Context): String? =
        prefs(context).getString(PREF_LAST_TARGET, null)?.takeIf { it in TARGET_KEYS }

    fun setLastSaveTarget(context: Context, target: String) {
        if (target !in TARGET_KEYS) return
        prefs(context).edit().putString(PREF_LAST_TARGET, target).apply()
    }

    /**
     * Capture-and-stash: every photo and finished video is sealed into the app-
     * storage inbox at once, with no review and no sheet. It can only work with
     * the inbox on, so it reads as off otherwise.
     */
    fun isStashOnShutter(context: Context): Boolean =
        prefs(context).getBoolean(PREF_STASH_ON_SHUTTER, false) && isInboxEnabled(context)

    /**
     * Changes only *how* Save behaves, for the quick switch on the camera
     * screen. That screen is open without the app lock, so this is deliberately
     * narrower than [setSaveTargets]: it can neither switch a target on nor
     * touch the device folder, and a default that names a target that is not
     * switched on is stored as "ask". The person can therefore only choose among
     * what they enabled behind the lock.
     */
    fun setSaveBehavior(context: Context, defaultMode: String, stashOnShutter: Boolean) {
        val mode = if (defaultMode in DEFAULT_MODES) defaultMode else MODE_ASK
        val allowed = when (mode) {
            "app" -> isInboxEnabled(context)
            "device" -> isDeviceSaveEnabled(context)
            else -> true
        }
        prefs(context).edit()
            .putString(PREF_DEFAULT_MODE, if (allowed) mode else MODE_ASK)
            .putBoolean(PREF_STASH_ON_SHUTTER, stashOnShutter && isInboxEnabled(context))
            .apply()
    }

    /**
     * Stores all save targets at once. A device save without a folder cannot
     * work, so it is stored as off rather than as a switch that does nothing;
     * the same goes for capture-and-stash without the inbox, and an unknown
     * default mode falls back to asking.
     */
    fun setSaveTargets(
        context: Context,
        inboxEnabled: Boolean,
        deviceSaveEnabled: Boolean,
        deviceFolderTreeUri: String?,
        deviceFolderName: String?,
        defaultMode: String,
        stashOnShutter: Boolean,
    ) {
        val hasFolder = !deviceFolderTreeUri.isNullOrBlank()
        prefs(context).edit()
            .putBoolean(PREF_INBOX_ENABLED, inboxEnabled)
            .putBoolean(PREF_DEVICE_ENABLED, deviceSaveEnabled && hasFolder)
            .putString(PREF_DEVICE_TREE_URI, if (hasFolder) deviceFolderTreeUri else null)
            .putString(PREF_DEVICE_FOLDER_NAME, if (hasFolder) deviceFolderName else null)
            .putString(PREF_DEFAULT_MODE, if (defaultMode in DEFAULT_MODES) defaultMode else MODE_ASK)
            .putBoolean(PREF_STASH_ON_SHUTTER, stashOnShutter && inboxEnabled)
            .apply()
    }
}
