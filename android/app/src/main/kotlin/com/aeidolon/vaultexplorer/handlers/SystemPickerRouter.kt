package com.aeidolon.vaultexplorer.handlers

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import androidx.activity.result.ActivityResultLauncher
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.VeLog
import java.util.Locale

/**
 * Chooses which system document picker a write-needing pick is sent to.
 *
 * Why this exists: Android 16 based OEM builds (HyperOS 3, ColorOS 16,
 * OriginOS 6, MagicOS 10) ship their own "File Picker" for
 * ACTION_OPEN_DOCUMENT. Xiaomi's developer documentation describes it as a
 * way to let apps *read* the files the user selects, and on HyperOS 3 the
 * grant it hands back has no write access. A container picked through it
 * then fails the `rw` open in SafContainerProbe and is mounted read-only
 * (READ_ONLY_REASON_WRITE_NOT_GRANTED), and a picked folder vault cannot be
 * written either.
 *
 * The AOSP / Google DocumentsUI keeps granting read+write, so for picks that
 * need to write:
 *
 *  1. devices known to ship the OEM picker go straight to the AOSP picker
 *     ([startsWithAosp]), and
 *  2. any other device is first sent through the default picker; if that
 *     returned a grant we cannot write with, [shouldRetryThroughAosp] asks
 *     for exactly one retry through the AOSP picker, and when that retry does
 *     give write access the device is remembered, so later picks go straight
 *     there.
 *
 * Reads never go through here: keyfiles, hash/crypto sources and the decoy
 * archive picker keep using the default picker.
 *
 * Nothing here gates on resolveActivity()/queryIntentActivities(): since
 * Android 11 those only see packages the app may see, and some devices hide
 * the system picker from them even though it can be started. Launching and
 * handling ActivityNotFoundException is the reliable check. The manifest
 * `<queries>` entries are only a second safeguard.
 *
 * Only one pick is ever in flight (PendingActivityResult enforces it), so a
 * single set of fields is enough. Construct this as part of the eager
 * MainActivity property chain: the SharedPreferences are read lazily for the
 * same "don't touch Context in a constructor" reason as [VaultPickerHandlers].
 */
internal class SystemPickerRouter(private val activity: MainActivity) {

    private val prefs by lazy {
        activity.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    }

    private var launcher: ActivityResultLauncher<Intent>? = null
    private var baseIntent: Intent? = null
    private var needsWrite = false
    private var route = ROUTE_DEFAULT
    private var defaultRouteReadOnly = false
    private var retryUsed = false

    /** Which route the pick that is on screen (or just finished) took, for log lines. */
    @Synchronized
    fun currentRoute(): String = route

    /**
     * Starts [intent] through [launcher]. With [needsWrite] the AOSP picker is
     * preferred where it is known to be the better choice; otherwise this is a
     * plain `launcher.launch(intent)`. Exceptions from the default route
     * propagate exactly as they did before this router existed.
     */
    fun launch(launcher: ActivityResultLauncher<Intent>, intent: Intent, needsWrite: Boolean) {
        synchronized(this) {
            this.launcher = launcher
            this.baseIntent = Intent(intent)
            this.needsWrite = needsWrite
            route = ROUTE_DEFAULT
            defaultRouteReadOnly = false
            retryUsed = false
        }
        if (needsWrite && startsWithAosp() && launchThroughAosp()) return
        launcher.launch(intent)
    }

    /**
     * Called with the outcome of a pick once its grant has been persisted.
     * [writeUsable] is true when the app can actually write to [uri]: a write
     * grant (persisted or temporary) or raw-path access via All Files Access.
     *
     * Returns true when the caller should park its Flutter result again and
     * call [relaunchThroughAosp]. Also records the "this device needs the AOSP
     * picker" lesson when a retry just gave write access.
     */
    @Synchronized
    fun shouldRetryThroughAosp(uri: Uri, writeUsable: Boolean): Boolean {
        if (!needsWrite) return false
        val viaAosp = route.startsWith(ROUTE_AOSP_PREFIX)
        if (writeUsable) {
            if (viaAosp && defaultRouteReadOnly) rememberAospPicker()
            return false
        }
        // Already on the AOSP picker: nothing better is left to offer.
        if (viaAosp) return false
        defaultRouteReadOnly = true
        if (retryUsed) return false
        // Only local providers that always allow writing are worth a second
        // prompt. A genuinely read-only provider (a shared cloud file, the
        // media provider) would otherwise make the user pick twice for nothing.
        if (uri.authority !in LOCAL_WRITABLE_AUTHORITIES) return false
        retryUsed = true
        VeLog.w(TAG) {
            "default picker gave no write access for authority=${uri.authority}; retrying through the AOSP picker"
        }
        return true
    }

    /** Re-launches the pick in progress through the AOSP picker. UI thread only. */
    fun relaunchThroughAosp(): Boolean = launchThroughAosp()

    private fun launchThroughAosp(): Boolean {
        val base: Intent
        val target: ActivityResultLauncher<Intent>
        synchronized(this) {
            base = baseIntent ?: return false
            target = launcher ?: return false
        }
        for (pkg in AOSP_PICKER_PACKAGES) {
            val explicit = Intent(base).setPackage(pkg)
            try {
                synchronized(this) { route = ROUTE_AOSP_PREFIX + pkg }
                target.launch(explicit)
                VeLog.i(TAG) { "launched picker through $pkg" }
                return true
            } catch (e: ActivityNotFoundException) {
                VeLog.i(TAG) { "$pkg has no handler for ${base.action}" }
            } catch (e: SecurityException) {
                VeLog.w(TAG, e) { "$pkg refused to start for ${base.action}" }
            } catch (e: Exception) {
                VeLog.w(TAG, e) { "launching $pkg for ${base.action} failed" }
            }
        }
        synchronized(this) { route = ROUTE_DEFAULT }
        return false
    }

    private fun startsWithAosp(): Boolean =
        prefs.getBoolean(KEY_FORCE_AOSP, false) || isOemFilePickerDevice()

    private fun rememberAospPicker() {
        if (prefs.getBoolean(KEY_FORCE_AOSP, false)) return
        prefs.edit().putBoolean(KEY_FORCE_AOSP, true).apply()
        VeLog.w(TAG) { "AOSP picker gave write access where the default one did not; using it first from now on" }
    }

    /** Xiaomi family on Android 16+, i.e. HyperOS 3, where the OEM picker is known to be read-only. */
    private fun isOemFilePickerDevice(): Boolean {
        if (Build.VERSION.SDK_INT < ANDROID_16_API) return false
        val maker = Build.MANUFACTURER.lowercase(Locale.ROOT)
        val brand = Build.BRAND.lowercase(Locale.ROOT)
        return XIAOMI_FAMILY.any { maker.contains(it) || brand.contains(it) }
    }

    companion object {
        private const val TAG = "SystemPickerRouter"
        private const val PREFS_NAME = "system_picker_router"
        private const val KEY_FORCE_AOSP = "force_aosp_picker"
        private const val ROUTE_DEFAULT = "default"
        private const val ROUTE_AOSP_PREFIX = "aosp:"
        private const val ANDROID_16_API = 36

        /** Google's Mainline build first, then the plain AOSP one. */
        private val AOSP_PICKER_PACKAGES = listOf(
            "com.google.android.documentsui",
            "com.android.documentsui",
        )

        private val XIAOMI_FAMILY = listOf("xiaomi", "redmi", "poco")

        private val LOCAL_WRITABLE_AUTHORITIES = setOf(
            "com.android.externalstorage.documents",
            "com.android.providers.downloads.documents",
        )
    }
}
