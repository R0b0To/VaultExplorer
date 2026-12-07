package com.aeidolon.vaultexplorer.handlers

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.Uri
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.result.ActivityResult
import androidx.activity.result.ActivityResultLauncher
import androidx.activity.result.contract.ActivityResultContract
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.app.ActivityOptionsCompat
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/**
 * Regression tests for [SystemPickerRouter], [RoutedPickerLauncher], and
 * [FailedActivityLaunchGuard].
 *
 * Covers the tablet bug where `com.google.android.documentsui` is absent on an
 * Android 16 Xiaomi/AOSP ROM (`MI_PAD_4_PLUS`): previously `SystemPickerRouter`
 * called `startActivityForResult` against the missing package anyway, caught
 * `ActivityNotFoundException`, and immediately launched `com.android.documentsui`
 * on the same `ActivityResultLauncher`. Android's `ActivityStarter` then sent a
 * delayed `RESULT_CANCELED` for that `-91` failure, prematurely cancelling the
 * live picker and dropping the user's actual pick.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class SystemPickerRouterTest {

    @Before
    fun clearRouterPrefs() {
        Robolectric.buildActivity(PickerHostActivity::class.java).get()
            .getSharedPreferences("system_picker_router", Context.MODE_PRIVATE)
            .edit()
            .clear()
            .commit()
    }

    private fun xiaomiAndroid16Router(activity: ComponentActivity): SystemPickerRouter =
        SystemPickerRouter(
            activity = activity,
            sdkInt = 36,
            manufacturer = "Xiaomi",
            brand = "Xiaomi",
        )

    private fun installPickerPackage(
        context: Context,
        packageName: String,
        exported: Boolean = true,
        enabled: Boolean = true,
    ) {
        val spm = shadowOf(context.packageManager)
        val component = ComponentName(packageName, "$packageName.picker.PickActivity")
        val activityInfo = spm.addActivityIfNotPresent(component).apply {
            this.exported = exported
            this.enabled = enabled
            this.applicationInfo?.enabled = true
        }
        spm.addOrUpdateActivity(activityInfo)

        val openDocFilter = IntentFilter(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_DEFAULT)
            addCategory(Intent.CATEGORY_OPENABLE)
            addDataType("*/*")
        }
        spm.addIntentFilterForActivity(component, openDocFilter)

        val openTreeFilter = IntentFilter(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
            addCategory(Intent.CATEGORY_DEFAULT)
        }
        spm.addIntentFilterForActivity(component, openTreeFilter)
    }

    @Test
    fun `skips absent Google DocumentsUI and launches AOSP DocumentsUI once without -91`() {
        val controller = Robolectric.buildActivity(PickerHostActivity::class.java).setup()
        val activity = controller.get()
        installPickerPackage(activity, "com.android.documentsui")

        val router = xiaomiAndroid16Router(activity)
        val launched = mutableListOf<Pair<Int, Intent>>()
        val slots = listOf(
            recordingLauncher(0, launched),
            recordingLauncher(1, launched),
            recordingLauncher(2, launched),
        )

        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "*/*"
        }
        router.launch(RoutedPickerLauncher(slots), intent, needsWrite = true)

        assertEquals(1, launched.size)
        assertEquals(0, launched[0].first)
        assertEquals("com.android.documentsui", launched[0].second.`package`)
        assertEquals("aosp:com.android.documentsui", router.currentRoute())
    }

    @Test
    fun `skips unexported or disabled Google picker and resolves AOSP DocumentsUI`() {
        val controller = Robolectric.buildActivity(PickerHostActivity::class.java).setup()
        val activity = controller.get()
        installPickerPackage(activity, "com.google.android.documentsui", exported = false)
        installPickerPackage(activity, "com.android.documentsui", exported = true)

        val router = xiaomiAndroid16Router(activity)
        val launched = mutableListOf<Pair<Int, Intent>>()
        val slots = listOf(recordingLauncher(0, launched), recordingLauncher(1, launched), recordingLauncher(2, launched))

        router.launch(RoutedPickerLauncher(slots), Intent(Intent.ACTION_OPEN_DOCUMENT_TREE), needsWrite = true)

        assertEquals(1, launched.size)
        assertEquals("com.android.documentsui", launched[0].second.`package`)
        assertEquals("aosp:com.android.documentsui", router.currentRoute())
    }

    @Test
    fun `falls back cleanly to default picker once when neither AOSP package resolves`() {
        val controller = Robolectric.buildActivity(PickerHostActivity::class.java).setup()
        val activity = controller.get()

        val router = xiaomiAndroid16Router(activity)
        val launched = mutableListOf<Pair<Int, Intent>>()
        val slots = listOf(recordingLauncher(0, launched), recordingLauncher(1, launched), recordingLauncher(2, launched))

        val base = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE)
        router.launch(RoutedPickerLauncher(slots), base, needsWrite = true)

        assertEquals(1, launched.size)
        assertNull(launched[0].second.`package`)
        assertEquals("default", router.currentRoute())
    }

    @Test
    fun `relaunchThroughAosp after read-only pick skips absent Google package and remembers AOSP`() {
        val controller = Robolectric.buildActivity(PickerHostActivity::class.java).setup()
        val activity = controller.get()
        installPickerPackage(activity, "com.android.documentsui")

        val router = SystemPickerRouter(activity, sdkInt = 33, manufacturer = "Google", brand = "Pixel")
        val launched = mutableListOf<Pair<Int, Intent>>()
        val slots = listOf(recordingLauncher(0, launched), recordingLauncher(1, launched), recordingLauncher(2, launched))

        // Non-Xiaomi starts on default route.
        router.launch(RoutedPickerLauncher(slots), Intent(Intent.ACTION_OPEN_DOCUMENT_TREE), needsWrite = true)
        assertEquals(1, launched.size)
        assertNull(launched[0].second.`package`)

        val treeUri = Uri.parse("content://com.android.externalstorage.documents/tree/primary%3AVault")
        assertTrue(router.shouldRetryThroughAosp(treeUri, writeUsable = false))
        assertTrue(router.relaunchThroughAosp())

        assertEquals(2, launched.size)
        assertEquals(0, launched[1].first)
        assertEquals("com.android.documentsui", launched[1].second.`package`)
        assertFalse(router.shouldRetryThroughAosp(treeUri, writeUsable = true))

        // Next pick goes straight to AOSP without trying default first.
        launched.clear()
        router.launch(RoutedPickerLauncher(slots), Intent(Intent.ACTION_OPEN_DOCUMENT_TREE), needsWrite = true)
        assertEquals(1, launched.size)
        assertEquals("com.android.documentsui", launched[0].second.`package`)
    }

    @Test
    fun `read-only picks bypass AOSP routing even on Xiaomi Android 16`() {
        val controller = Robolectric.buildActivity(PickerHostActivity::class.java).setup()
        val activity = controller.get()
        installPickerPackage(activity, "com.google.android.documentsui")
        installPickerPackage(activity, "com.android.documentsui")

        val router = xiaomiAndroid16Router(activity)
        val launched = mutableListOf<Pair<Int, Intent>>()
        val slots = listOf(recordingLauncher(0, launched), recordingLauncher(1, launched), recordingLauncher(2, launched))

        router.launch(RoutedPickerLauncher(slots), Intent(Intent.ACTION_OPEN_DOCUMENT), needsWrite = false)

        assertEquals(1, launched.size)
        assertEquals(0, launched[0].first)
        assertNull(launched[0].second.`package`)
        assertEquals("default", router.currentRoute())
    }

    @Test
    fun `end-to-end ActivityResultRegistry with FailedActivityLaunchGuard drops synthetic cancel and delivers OK`() {
        val controller = Robolectric.buildActivity(PickerHostActivity::class.java).create()
        val activity = controller.get()
        installPickerPackage(activity, "com.google.android.documentsui")
        installPickerPackage(activity, "com.android.documentsui")
        activity.throwOnPackages.add("com.google.android.documentsui")

        val results = mutableListOf<ActivityResult>()
        val routedLauncher = RoutedPickerLauncher(
            List(SystemPickerRouter.ROUTED_SLOT_COUNT) {
                activity.registerForActivityResult(ActivityResultContracts.StartActivityForResult()) { res ->
                    results.add(res)
                }
            },
        )
        controller.start().resume()

        val router = xiaomiAndroid16Router(activity)
        router.launch(routedLauncher, Intent(Intent.ACTION_OPEN_DOCUMENT_TREE), needsWrite = true)

        // Two startActivityForResult calls happened: slot 0 failed with SecurityException,
        // slot 1 succeeded on com.android.documentsui with a DIFFERENT request code.
        assertEquals(2, activity.launchedRequestCodes.size)
        val failedRc = activity.launchedRequestCodes[0]
        val liveRc = activity.launchedRequestCodes[1]
        assertTrue(failedRc != liveRc)
        assertEquals("aosp:com.android.documentsui", router.currentRoute())

        // Simulate ATMS delivering the delayed synthetic RESULT_CANCELED for the failed launch
        // while the live picker is open. Must be absorbed and deliver nothing.
        activity.deliverResult(failedRc, Activity.RESULT_CANCELED, null)
        assertTrue(results.isEmpty())

        // Now user finishes picking in the live picker; STOP -> deliverResult -> START mirrors real OS flow.
        controller.pause().stop()
        val pickedUri = Uri.parse("content://com.android.externalstorage.documents/tree/primary%3ACryptom")
        activity.deliverResult(liveRc, Activity.RESULT_OK, Intent().setData(pickedUri))
        controller.start().resume()

        assertEquals(1, results.size)
        assertEquals(Activity.RESULT_OK, results[0].resultCode)
        assertEquals(pickedUri, results[0].data?.data)
    }

    @Test
    fun `FailedActivityLaunchGuard clears taint on subsequent clean launch so real user cancel still arrives`() {
        val guard = FailedActivityLaunchGuard()
        val rc = 4242

        guard.beforeLaunch(rc)
        guard.onLaunchFailed(rc)
        assertTrue(guard.shouldConsumeSyntheticCancel(rc, Activity.RESULT_CANCELED, null))
        // Consumed only once.
        assertFalse(guard.shouldConsumeSyntheticCancel(rc, Activity.RESULT_CANCELED, null))

        // If ATMS never sent the cancel, starting a clean launch on that rc clears stale taint.
        guard.beforeLaunch(rc)
        guard.onLaunchFailed(rc)
        guard.beforeLaunch(rc)
        assertFalse(guard.shouldConsumeSyntheticCancel(rc, Activity.RESULT_CANCELED, null))

        // Non-null data or RESULT_OK is never treated as a synthetic launch cancel.
        guard.onLaunchFailed(rc)
        assertFalse(guard.shouldConsumeSyntheticCancel(rc, Activity.RESULT_OK, null))
        assertFalse(guard.shouldConsumeSyntheticCancel(rc, Activity.RESULT_CANCELED, Intent()))
    }

    @Test
    fun `RoutedPickerLauncher throws when constructed empty`() {
        assertThrows(IllegalArgumentException::class.java) {
            RoutedPickerLauncher(emptyList())
        }
    }

    private fun recordingLauncher(
        slot: Int,
        sink: MutableList<Pair<Int, Intent>>,
    ): ActivityResultLauncher<Intent> = object : ActivityResultLauncher<Intent>() {
        override fun launch(input: Intent, options: ActivityOptionsCompat?) {
            sink.add(slot to Intent(input))
        }

        override fun unregister() {}

        override fun getContract(): ActivityResultContract<Intent, *> =
            ActivityResultContracts.StartActivityForResult()
    }

    private class PickerHostActivity : ComponentActivity() {
        val launchGuard = FailedActivityLaunchGuard()
        val throwOnPackages = mutableSetOf<String>()
        val launchedRequestCodes = mutableListOf<Int>()

        @Deprecated("Deprecated in Java")
        @Suppress("DEPRECATION")
        override fun startActivityForResult(intent: Intent, requestCode: Int, options: Bundle?) {
            launchedRequestCodes.add(requestCode)
            launchGuard.beforeLaunch(requestCode)
            val pkg = intent.`package`
            if (pkg != null && pkg in throwOnPackages) {
                launchGuard.onLaunchFailed(requestCode)
                throw ActivityNotFoundException("Simulated missing/blocked package $pkg")
            }
            super.startActivityForResult(intent, requestCode, options)
        }

        fun deliverResult(requestCode: Int, resultCode: Int, data: Intent?) {
            @Suppress("DEPRECATION")
            onActivityResult(requestCode, resultCode, data)
        }

        @Deprecated("Deprecated in Java")
        @Suppress("DEPRECATION")
        override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
            if (launchGuard.shouldConsumeSyntheticCancel(requestCode, resultCode, data)) return
            super.onActivityResult(requestCode, resultCode, data)
        }
    }
}
