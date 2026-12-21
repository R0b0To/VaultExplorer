package com.aeidolon.vaultexplorer.automation

import com.aeidolon.vaultexplorer.ChannelRouter
import android.content.Context
import com.aeidolon.vaultexplorer.container.ContainerLifecycleCore.DirectoryVaultFormat
import com.aeidolon.vaultexplorer.handlers.ScheduledSyncHandlers
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import com.aeidolon.vaultexplorer.invalidArgs

/**
 * MethodChannel-facing wrapper around AutomationSettings, so the Dart
 * settings UI can manage the automation token and each vault's
 * automation tier/format/stored-password without Dart ever touching
 * AutomationSettings' storage directly -- that file is Kotlin-only by
 * design (see its own doc comment). This is the only class that bridges
 * the two; VaultAutomationReceiver reads AutomationSettings directly and
 * has no need to go through here.
 *
 * Deliberately has no handleGetAutomationPassword: the UI only ever needs
 * to know WHETHER a password is stored (see hasStoredPassword in
 * handleGetAutomationVaultConfig's response) so it can show "Set" vs
 * "Change" -- there is no legitimate reason for Dart to read the stored
 * password back out.
 */
class AutomationSettingsHandlers(private val context: Context) {
    /** The channel methods this group serves; see [ChannelRouter]. */
    fun registerRoutes(router: ChannelRouter) {
        router.route("getAutomationToken", ::handleGetAutomationToken)
        router.route("regenerateAutomationToken", ::handleRegenerateAutomationToken)
        router.route("getAutomationVaultConfig", ::handleGetAutomationVaultConfig)
        router.route("setAutomationTier", ::handleSetAutomationTier)
        router.route("setAutomationPassword", ::handleSetAutomationPassword)
        router.route("getAutomationKeyfiles", ::handleGetAutomationKeyfiles)
        router.route("setAutomationKeyfiles", ::handleSetAutomationKeyfiles)
        router.route("getAutomationPim", ::handleGetAutomationPim)
        router.route("setAutomationPim", ::handleSetAutomationPim)
        router.route("setAutomationCaptureEnabled", ::handleSetAutomationCaptureEnabled)
    }

    fun handleGetAutomationToken(call: MethodCall, result: MethodChannel.Result) {
        result.success(mapOf("token" to AutomationSettings.getOrCreateToken(context)))
    }

    fun handleRegenerateAutomationToken(call: MethodCall, result: MethodChannel.Result) {
        result.success(mapOf("token" to AutomationSettings.regenerateToken(context)))
    }

    fun handleGetAutomationVaultConfig(call: MethodCall, result: MethodChannel.Result) {
        val vaultUri = call.argument<String>("vaultUri")
        if (vaultUri == null) {
            result.invalidArgs("vaultUri is required")
            return
        }
        result.success(
            mapOf(
                "tier" to AutomationSettings.getTier(context, vaultUri).name,
                "format" to directoryFormatToWire(AutomationSettings.getFormat(context, vaultUri)),
                "hasStoredPassword" to (AutomationSettings.getStoredPassword(context, vaultUri) != null),
                "hasStoredKeyfiles" to (AutomationSettings.getStoredKeyfiles(context, vaultUri) != null),
                "storedPim" to AutomationSettings.getStoredPim(context, vaultUri),
                "captureEnabled" to AutomationSettings.getCaptureEnabled(context, vaultUri),
            )
        )
    }

    fun handleGetAutomationKeyfiles(call: MethodCall, result: MethodChannel.Result) {
        val vaultUri = call.argument<String>("vaultUri")
        if (vaultUri == null) {
            result.invalidArgs("vaultUri is required")
            return
        }
        val keyfiles = AutomationSettings.getStoredKeyfiles(context, vaultUri)
        result.success(keyfiles)
    }

    fun handleSetAutomationKeyfiles(call: MethodCall, result: MethodChannel.Result) {
        val vaultUri = call.argument<String>("vaultUri")
        if (vaultUri == null) {
            result.invalidArgs("vaultUri is required")
            return
        }
        val paths = call.argument<List<String>>("keyfilePaths")
        AutomationSettings.setStoredKeyfiles(context, vaultUri, paths)
        result.success(true)
    }

    fun handleGetAutomationPim(call: MethodCall, result: MethodChannel.Result) {
        val vaultUri = call.argument<String>("vaultUri")
        if (vaultUri == null) {
            result.invalidArgs("vaultUri is required")
            return
        }
        val pim = AutomationSettings.getStoredPim(context, vaultUri)
        result.success(pim)
    }

    fun handleSetAutomationPim(call: MethodCall, result: MethodChannel.Result) {
        val vaultUri = call.argument<String>("vaultUri")
        if (vaultUri == null) {
            result.invalidArgs("vaultUri is required")
            return
        }
        val pim = call.argument<Int>("pim")
        AutomationSettings.setStoredPim(context, vaultUri, pim)
        result.success(true)
    }

    /**
     * Only meaningful while the vault is at FULL tier -- see
     * AutomationSettings.canCapture's doc comment. The UI should keep this
     * switch hidden/disabled outside FULL rather than relying on this call
     * to reject it, since setTier(..., FULL) already clears any stale
     * capture opt-in from a previous FULL period (see setTier's doc
     * comment), so there's nothing unsafe about accepting the write here
     * unconditionally.
     */
    fun handleSetAutomationCaptureEnabled(call: MethodCall, result: MethodChannel.Result) {
        val vaultUri = call.argument<String>("vaultUri")
        val enabled = call.argument<Boolean>("enabled")
        if (vaultUri == null || enabled == null) {
            result.invalidArgs("vaultUri and enabled are required")
            return
        }
        AutomationSettings.setCaptureEnabled(context, vaultUri, enabled)
        result.success(true)
    }

    fun handleSetAutomationTier(call: MethodCall, result: MethodChannel.Result) {
        val vaultUri = call.argument<String>("vaultUri")
        val tierName = call.argument<String>("tier")
        if (vaultUri == null || tierName == null) {
            result.invalidArgs("vaultUri and tier are required")
            return
        }
        val tier = try {
            AutomationSettings.AutomationTier.valueOf(tierName)
        } catch (e: Exception) {
            result.invalidArgs("Unknown tier: $tierName")
            return
        }
        AutomationSettings.setTier(context, vaultUri, tier, wireFormatToDirectoryFormat(call.argument<String>("format")))
        if (tier != AutomationSettings.AutomationTier.FULL) {
            ScheduledSyncHandlers.cancelSchedulesForVault(context, vaultUri)
        }
        result.success(true)
    }

    fun handleSetAutomationPassword(call: MethodCall, result: MethodChannel.Result) {
        val vaultUri = call.argument<String>("vaultUri")
        if (vaultUri == null) {
            result.invalidArgs("vaultUri is required")
            return
        }
        val password = call.argument<String>("password")
        AutomationSettings.setStoredPassword(context, vaultUri, password)
        if (password.isNullOrEmpty()) {
            ScheduledSyncHandlers.cancelSchedulesForVault(context, vaultUri)
        }
        result.success(true)
    }

    private fun wireFormatToDirectoryFormat(wire: String?): DirectoryVaultFormat? = when (wire) {
        "cryptomator" -> DirectoryVaultFormat.CRYPTOMATOR
        "gocryptfs" -> DirectoryVaultFormat.GOCRYPTFS
        "cryfs" -> DirectoryVaultFormat.CRYFS
        else -> null
    }

    private fun directoryFormatToWire(format: DirectoryVaultFormat?): String? = format?.wireName
}
