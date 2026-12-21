package com.aeidolon.vaultexplorer.handlers

import com.aeidolon.vaultexplorer.ChannelRouter
import android.content.Intent
import androidx.core.content.ContextCompat
import com.aeidolon.vaultexplorer.HeadlessUiPolicy
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.VeLog
import com.aeidolon.vaultexplorer.invalidArgs
import com.aeidolon.vaultexplorer.container.ContainerSessionRegistry
import com.aeidolon.vaultexplorer.service.VaultKeepAliveService
import com.aeidolon.vaultexplorer.service.VaultCameraRecordingService
import com.aeidolon.vaultexplorer.service.VaultAutomationRecordingService
import com.aeidolon.vaultexplorer.util.NotificationLocale
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class BackgroundServiceHandlers(private val activity: MainActivity) {
    /** The channel methods this group serves; see [ChannelRouter]. */
    fun registerRoutes(router: ChannelRouter) {
        router.route("syncBackgroundService", ::handleSyncBackgroundService)
        router.route("scheduleContainerAutoClose", ::handleScheduleContainerAutoClose)
        router.route("updateBackgroundServiceProgress", ::handleUpdateProgress)
        router.route("setNotificationLocale", ::handleSetNotificationLocale)
    }

    fun handleSetNotificationLocale(call: MethodCall, result: MethodChannel.Result) {
        NotificationLocale.save(activity, call.argument<String>("languageCode"))
        VaultKeepAliveService.refreshNotification()
        VaultCameraRecordingService.refreshNotification()
        VaultAutomationRecordingService.refreshNotification()
        result.success(null)
    }

    fun handleSyncBackgroundService(call: MethodCall, result: MethodChannel.Result) {
        val enabled = call.argument<Boolean>("enabled") ?: false
        VaultKeepAliveService.updateLockOnAppBackgroundUris(
            call.argument<List<String>>("lockOnAppBackgroundUris"),
        )
        // Containers to lock on a genuine screen-off while no UI exists (absent keeps the last list).
        VaultKeepAliveService.updateLockOnScreenOffUris(
            call.argument<List<String>>("lockOnScreenOffUris"),
        )
        // Dart's verdict on whether releasing the UI is safe for the mounted vaults
        // (absent when the settings-screen toggle calls this: keeps the last one).
        HeadlessUiPolicy.updateDartAllows(call.argument<Boolean>("allowHeadlessUi"))
        // The user's Light-mode delay in ms (0 = off); absent keeps the current one.
        HeadlessUiPolicy.updateReleaseDelayMs(call.argument<Number>("headlessReleaseDelayMs")?.toLong())
        val hasSessions = ContainerSessionRegistry.hasAnyActiveSessions()
        // A vault exposed to other apps (DocumentsProvider root / mounted sub-folders)
        // needs its process protected regardless of the "keep vaults running in
        // background" setting: other apps can read it while the UI is hidden, and
        // an unprotected process is the first thing the OS reclaims under pressure.
        val providerExposed = ContainerSessionRegistry.hasProviderExposedSession()
        val intent = Intent(activity, VaultKeepAliveService::class.java)
        if ((enabled || providerExposed) && hasSessions) {
            VeLog.d(TAG) {
                "handleSyncBackgroundService: enabled=$enabled, providerExposed=$providerExposed, " +
                    "hasSessions=true -> startForegroundService"
            }
            ContextCompat.startForegroundService(activity, intent)
        } else {
            VeLog.d(TAG) {
                "handleSyncBackgroundService: enabled=$enabled, providerExposed=$providerExposed, " +
                    "hasSessions=$hasSessions -> stopService " +
                    "(activeSessions=${ContainerSessionRegistry.activeSessions.keys.toList()})"
            }
            activity.stopService(intent)
        }
        result.success(null)
    }

    fun handleScheduleContainerAutoClose(call: MethodCall, result: MethodChannel.Result) {
        val vaultUri = call.argument<String>("vaultUri")
        if (vaultUri.isNullOrBlank()) {
            result.invalidArgs("vaultUri is required")
            return
        }
        val deadlineMillis = call.argument<Number>("deadlineMillis")?.toLong()
        VaultKeepAliveService.scheduleContainerAutoClose(activity, vaultUri, deadlineMillis)
        result.success(null)
    }

    fun handleUpdateProgress(call: MethodCall, result: MethodChannel.Result) {
        val hasActive = call.argument<Boolean>("hasActive") ?: false
        val title = call.argument<String>("title")
        val text = call.argument<String>("text")
        val progress = call.argument<Number>("progress")?.toInt()
        val max = call.argument<Number>("max")?.toInt() ?: 1000
        val indeterminate = call.argument<Boolean>("indeterminate") ?: false

        VaultKeepAliveService.updateOperationProgress(
            context = activity,
            hasActive = hasActive,
            title = title,
            text = text,
            progress = progress,
            max = max,
            indeterminate = indeterminate,
        )
        result.success(null)
    }

    private companion object {
        const val TAG = "BackgroundServiceHandlers"
    }
}
