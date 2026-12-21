package com.aeidolon.vaultexplorer.handlers

import com.aeidolon.vaultexplorer.ChannelRouter
import android.content.Context
import com.aeidolon.vaultexplorer.bridge.QuickCaptureBridge
import com.aeidolon.vaultexplorer.camera.DeviceFolderSaver
import com.aeidolon.vaultexplorer.quickcapture.QuickCaptureSettings
import com.aeidolon.vaultexplorer.quickcapture.QuickCaptureShortcuts
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import com.aeidolon.vaultexplorer.invalidArgs

/**
 * Dart-facing settings + pending-request surface for Quick Capture
 * (see quickcapture/CaptureTileService.kt, quickcapture/QuickCaptureShortcuts.kt,
 * bridge/QuickCaptureBridge.kt). Mirrors PanicSettingsHandlers' shape.
 */
class QuickCaptureSettingsHandlers(private val context: Context) {
    /** The channel methods this group serves; see [ChannelRouter]. */
    fun registerRoutes(router: ChannelRouter) {
        router.route("checkPendingQuickCaptureRequest", ::handleCheckPendingQuickCaptureRequest)
        router.route("getQuickCaptureSettings", ::handleGetQuickCaptureSettings)
        router.route("setQuickCaptureTileEnabled", ::handleSetQuickCaptureTileEnabled)
        router.route("getQuickCaptureSaveTargets", ::handleGetQuickCaptureSaveTargets)
        router.route("setQuickCaptureSaveTargets", ::handleSetQuickCaptureSaveTargets)
        router.route("setQuickCaptureSaveBehavior", ::handleSetQuickCaptureSaveBehavior)
        router.route("setQuickCaptureLastSaveTarget", ::handleSetQuickCaptureLastSaveTarget)
        router.route("requestPinQuickCaptureShortcut", ::handleRequestPinQuickCaptureShortcut)
    }

    fun handleCheckPendingQuickCaptureRequest(call: MethodCall, result: MethodChannel.Result) {
        result.success(QuickCaptureBridge.takePending())
    }

    fun handleGetQuickCaptureSettings(call: MethodCall, result: MethodChannel.Result) {
        result.success(
            mapOf(
                "tileEnabled" to QuickCaptureSettings.isTileEnabled(context),
            )
        )
    }

    fun handleSetQuickCaptureTileEnabled(call: MethodCall, result: MethodChannel.Result) {
        val enabled = call.argument<Boolean>("enabled") ?: false
        QuickCaptureSettings.setTileEnabled(context, enabled)
        QuickCaptureShortcuts.refreshDynamicShortcut(context)
        result.success(true)
    }

    fun handleGetQuickCaptureSaveTargets(call: MethodCall, result: MethodChannel.Result) {
        val treeUri = QuickCaptureSettings.deviceFolderTreeUri(context)
        result.success(
            mapOf(
                "inboxEnabled" to QuickCaptureSettings.isInboxEnabled(context),
                "deviceSaveEnabled" to QuickCaptureSettings.isDeviceSaveEnabled(context),
                "deviceFolderName" to QuickCaptureSettings.deviceFolderName(context),
                "deviceFolderUri" to treeUri,
                "defaultMode" to QuickCaptureSettings.defaultSaveMode(context),
                "lastTarget" to QuickCaptureSettings.lastSaveTarget(context),
                "stashOnShutter" to QuickCaptureSettings.isStashOnShutter(context),
                // A folder that was deleted, or whose grant was revoked, is
                // reported as unusable so the save sheet can say so up front
                // instead of failing after the capture.
                "deviceFolderUsable" to (treeUri != null && DeviceFolderSaver.isUsable(context, treeUri)),
            )
        )
    }

    fun handleSetQuickCaptureSaveTargets(call: MethodCall, result: MethodChannel.Result) {
        QuickCaptureSettings.setSaveTargets(
            context = context,
            inboxEnabled = call.argument<Boolean>("inboxEnabled") ?: true,
            deviceSaveEnabled = call.argument<Boolean>("deviceSaveEnabled") ?: false,
            deviceFolderTreeUri = call.argument<String>("deviceFolderUri"),
            deviceFolderName = call.argument<String>("deviceFolderName"),
            defaultMode = call.argument<String>("defaultMode") ?: QuickCaptureSettings.MODE_ASK,
            stashOnShutter = call.argument<Boolean>("stashOnShutter") ?: false,
        )
        result.success(true)
    }

    fun handleSetQuickCaptureSaveBehavior(call: MethodCall, result: MethodChannel.Result) {
        QuickCaptureSettings.setSaveBehavior(
            context = context,
            defaultMode = call.argument<String>("defaultMode") ?: QuickCaptureSettings.MODE_ASK,
            stashOnShutter = call.argument<Boolean>("stashOnShutter") ?: false,
        )
        result.success(true)
    }

    fun handleSetQuickCaptureLastSaveTarget(call: MethodCall, result: MethodChannel.Result) {
        val target = call.argument<String>("target")
        if (target == null) {
            result.invalidArgs("target is required")
            return
        }
        QuickCaptureSettings.setLastSaveTarget(context, target)
        result.success(true)
    }

    fun handleRequestPinQuickCaptureShortcut(call: MethodCall, result: MethodChannel.Result) {
        result.success(QuickCaptureShortcuts.requestPinShortcut(context))
    }
}
