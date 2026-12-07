package com.aeidolon.vaultexplorer.handlers

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import androidx.activity.ComponentActivity
import androidx.activity.result.ActivityResultLauncher
import com.aeidolon.vaultexplorer.VeLog
import java.util.Locale

/**
 * Tracks activity-result request codes whose latest `startActivityForResult`
 * threw synchronously (such as `ActivityNotFoundException` / `-91`). Android's
 * `ActivityStarter` can still queue an asynchronous `(RESULT_CANCELED, null)`
 * callback for that failed launch, which would otherwise cancel or evict
 * AndroidX `ActivityResultRegistry` entries if left to dispatch. Main thread only.
 */
internal class FailedActivityLaunchGuard {
    private val taintedRequestCodes = HashSet<Int>()

    fun beforeLaunch(requestCode: Int) {
        if (requestCode >= 0) {
            taintedRequestCodes.remove(requestCode)
        }
    }

    fun onLaunchFailed(requestCode: Int) {
        if (requestCode >= 0) {
            taintedRequestCodes.add(requestCode)
        }
    }

    fun shouldConsumeSyntheticCancel(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (resultCode != Activity.RESULT_CANCELED || data != null) return false
        return taintedRequestCodes.remove(requestCode)
    }
}

/**
 * Isolated set of `ActivityResultLauncher` slots backed by the same result
 * callback. If a launch throws synchronously (e.g. `ActivityNotFoundException`),
 * retrying on the *next* slot ensures any delayed `RESULT_CANCELED` queued by
 * Android's `ActivityStarter` for the failed request code cannot cancel or
 * evict the real picker's `ActivityResultRegistry` entry.
 */
internal class RoutedPickerLauncher(
    private val slots: List<ActivityResultLauncher<Intent>>,
) {
    init {
        require(slots.isNotEmpty()) { "RoutedPickerLauncher requires at least one launcher slot" }
    }

    fun slotAt(index: Int): ActivityResultLauncher<Intent> =
        slots[index.coerceIn(0, slots.lastIndex)]
}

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
 * Check `PackageManager.resolveActivity` before calling `launcher.launch(...)`
 * for each AOSP package candidate (backed by `<queries>` in
 * `AndroidManifest.xml`): calling `startActivityForResult` with a non-existent
 * package returns `-91` (`ActivityNotFoundException`), which still causes Android
 * `ActivityStarter` to queue a delayed `RESULT_CANCELED` for that request code.
 * Reusing the same launcher immediately afterward then cancels the real picker
 * milliseconds after it opens. Pre-resolving avoids launching missing packages,
 * and [RoutedPickerLauncher] isolates request codes if an unexpected launch
 * failure still occurs.
 *
 * Only one pick is ever in flight (PendingActivityResult enforces it), so a
 * single set of fields is enough. Construct this as part of the eager
 * activity property chain: the SharedPreferences are read lazily for the
 * same "don't touch Context in a constructor" reason as [VaultPickerHandlers].
 */
internal class SystemPickerRouter(
    private val activity: ComponentActivity,
    private val sdkInt: Int = Build.VERSION.SDK_INT,
    private val manufacturer: String = Build.MANUFACTURER,
    private val brand: String = Build.BRAND,
) {

    private val prefs by lazy {
        activity.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    }

    private var launcher: RoutedPickerLauncher? = null
    private var slotIndex = 0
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
    fun launch(launcher: RoutedPickerLauncher, intent: Intent, needsWrite: Boolean) {
        val fallbackSlot: ActivityResultLauncher<Intent>
        synchronized(this) {
            this.launcher = launcher
            this.slotIndex = 0
            this.baseIntent = Intent(intent)
            this.needsWrite = needsWrite
            route = ROUTE_DEFAULT
            defaultRouteReadOnly = false
            retryUsed = false
        }
        if (needsWrite && startsWithAosp() && launchThroughAosp()) return
        synchronized(this) {
            fallbackSlot = launcher.slotAt(slotIndex)
        }
        fallbackSlot.launch(intent)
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
    fun relaunchThroughAosp(): Boolean {
        synchronized(this) {
            slotIndex = 0
        }
        return launchThroughAosp()
    }

    private fun launchThroughAosp(): Boolean {
        val base: Intent
        val target: RoutedPickerLauncher
        synchronized(this) {
            base = baseIntent ?: return false
            target = launcher ?: return false
        }
        for (pkg in AOSP_PICKER_PACKAGES) {
            val explicit = Intent(base).setPackage(pkg)
            if (!canHandleIntent(explicit)) {
                VeLog.i(TAG) { "$pkg has no handler for ${base.action}" }
                continue
            }
            val currentSlot = synchronized(this) {
                route = ROUTE_AOSP_PREFIX + pkg
                target.slotAt(slotIndex)
            }
            try {
                currentSlot.launch(explicit)
                VeLog.i(TAG) { "launched picker through $pkg" }
                return true
            } catch (e: ActivityNotFoundException) {
                synchronized(this) { slotIndex++ }
                VeLog.i(TAG) { "$pkg failed to launch for ${base.action}" }
            } catch (e: SecurityException) {
                synchronized(this) { slotIndex++ }
                VeLog.w(TAG, e) { "$pkg refused to start for ${base.action}" }
            } catch (e: Exception) {
                synchronized(this) { slotIndex++ }
                VeLog.w(TAG, e) { "launching $pkg for ${base.action} failed" }
            }
        }
        synchronized(this) { route = ROUTE_DEFAULT }
        return false
    }

    private fun canHandleIntent(intent: Intent): Boolean {
        val pm = activity.packageManager
        val resolved = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.resolveActivity(
                intent,
                PackageManager.ResolveInfoFlags.of(PackageManager.MATCH_DEFAULT_ONLY.toLong()),
            )
        } else {
            @Suppress("DEPRECATION")
            pm.resolveActivity(intent, PackageManager.MATCH_DEFAULT_ONLY)
        } ?: return false
        val info = resolved.activityInfo ?: return true
        return info.enabled && info.exported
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
        if (sdkInt < ANDROID_16_API) return false
        val maker = manufacturer.lowercase(Locale.ROOT)
        val deviceBrand = brand.lowercase(Locale.ROOT)
        return XIAOMI_FAMILY.any { maker.contains(it) || deviceBrand.contains(it) }
    }

    companion object {
        private const val TAG = "SystemPickerRouter"
        private const val PREFS_NAME = "system_picker_router"
        private const val KEY_FORCE_AOSP = "force_aosp_picker"
        private const val ROUTE_DEFAULT = "default"
        private const val ROUTE_AOSP_PREFIX = "aosp:"
        private const val ANDROID_16_API = 36

        /** Number of isolated launcher slots needed (one per AOSP candidate plus default fallback). */
        const val ROUTED_SLOT_COUNT = 3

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
