package com.aeidolon.vaultexplorer.handlers

import com.aeidolon.vaultexplorer.ChannelRouter
import android.content.Context
import android.os.Handler
import android.os.Looper
import com.aeidolon.vaultexplorer.panic.PanicBootTriggerSettings
import com.aeidolon.vaultexplorer.panic.PanicKitSettings
import com.aeidolon.vaultexplorer.panic.PanicManager
import com.aeidolon.vaultexplorer.panic.PanicSettings
import com.aeidolon.vaultexplorer.panic.PanicTier
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import com.aeidolon.vaultexplorer.invalidArgs

class PanicSettingsHandlers(
    private val context: Context,
    private val ioExecutor: ExecutorService,
) {
    /** The channel methods this group serves; see [ChannelRouter]. */
    fun registerRoutes(router: ChannelRouter) {
        router.route("getPanicSettings", ::handleGetPanicSettings)
        router.route("setPanicTier", ::handleSetPanicTier)
        router.route("setPanicLevel2ShredsAppVaults", ::handleSetPanicLevel2ShredsAppVaults)
        router.route("setQuickTileEnabled", ::handleSetQuickTileEnabled)
        router.route("getPanicKitStatus", ::handleGetPanicKitStatus)
        router.route("setPanicKitEnabled", ::handleSetPanicKitEnabled)
        router.route("setPanicKitPairingEnforcement", ::handleSetPanicKitPairingEnforcement)
        router.route("unpairPanicKit", ::handleUnpairPanicKit)
        router.route("triggerPanic", ::handleTriggerPanic)
        router.route("getPanicBootTriggerSettings", ::handleGetPanicBootTriggerSettings)
        router.route("setPanicBootTriggerTier", ::handleSetPanicBootTriggerTier)
        router.route("setPanicBootTriggerArmed", ::handleSetPanicBootTriggerArmed)
    }

    private val mainHandler = Handler(Looper.getMainLooper())

    fun handleGetPanicSettings(call: MethodCall, result: MethodChannel.Result) {
        result.success(
            mapOf(
                "configuredTier" to PanicSettings.getConfiguredTier(context).level,
                "quickTileEnabled" to PanicSettings.isQuickTileEnabled(context),
                "level2ShredsAppVaults" to PanicSettings.shredsAppVaultsOnCredentialPurge(context),
            )
        )
    }

    fun handleSetPanicLevel2ShredsAppVaults(call: MethodCall, result: MethodChannel.Result) {
        val enabled = call.argument<Boolean>("enabled") ?: false
        PanicSettings.setShredsAppVaultsOnCredentialPurge(context, enabled)
        result.success(true)
    }

    fun handleSetPanicTier(call: MethodCall, result: MethodChannel.Result) {
        val level = call.argument<Int>("level")
        val tier = level?.let { PanicTier.fromLevel(it) }
        if (tier == null) {
            result.invalidArgs("Valid level (1, 2, 3) required")
            return
        }
        PanicSettings.setConfiguredTier(context, tier)
        result.success(true)
    }

    fun handleSetQuickTileEnabled(call: MethodCall, result: MethodChannel.Result) {
        val enabled = call.argument<Boolean>("enabled") ?: false
        PanicSettings.setQuickTileEnabled(context, enabled)
        result.success(true)
    }

    fun handleGetPanicBootTriggerSettings(call: MethodCall, result: MethodChannel.Result) {
        result.success(
            mapOf(
                "armed" to PanicBootTriggerSettings.isArmed(context),
                "armedTier" to PanicBootTriggerSettings.getArmedTier(context).level,
            )
        )
    }

    fun handleSetPanicBootTriggerTier(call: MethodCall, result: MethodChannel.Result) {
        val level = call.argument<Int>("level")
        val tier = level?.let { PanicTier.fromLevel(it) }
        if (tier == null) {
            result.invalidArgs("Valid level (1, 2, 3) required")
            return
        }
        PanicBootTriggerSettings.setArmedTier(context, tier)
        result.success(true)
    }

    fun handleSetPanicBootTriggerArmed(call: MethodCall, result: MethodChannel.Result) {
        val armed = call.argument<Boolean>("armed") ?: false
        PanicBootTriggerSettings.setArmed(context, armed)
        result.success(true)
    }

    fun handleGetPanicKitStatus(call: MethodCall, result: MethodChannel.Result) {
        result.success(
            mapOf(
                "responderEnabled" to PanicKitSettings.isResponderEnabled(context),
                "pairingEnforcementEnabled" to PanicKitSettings.isPairingEnforcementEnabled(context),
                "trustedPackage" to PanicKitSettings.getTrustedPackage(context),
                "hasTrustedCert" to (PanicKitSettings.getTrustedCertSha256(context) != null),
            )
        )
    }

    fun handleSetPanicKitEnabled(call: MethodCall, result: MethodChannel.Result) {
        val enabled = call.argument<Boolean>("enabled") ?: false
        PanicKitSettings.setResponderEnabled(context, enabled)
        result.success(true)
    }

    fun handleSetPanicKitPairingEnforcement(call: MethodCall, result: MethodChannel.Result) {
        val enabled = call.argument<Boolean>("enabled") ?: true
        PanicKitSettings.setPairingEnforcementEnabled(context, enabled)
        result.success(true)
    }

    fun handleUnpairPanicKit(call: MethodCall, result: MethodChannel.Result) {
        PanicKitSettings.clearTrustedTrigger(context)
        result.success(true)
    }

    fun handleTriggerPanic(call: MethodCall, result: MethodChannel.Result) {
        val level = call.argument<Int>("level")
        val tier = level?.let { PanicTier.fromLevel(it) } ?: PanicSettings.getConfiguredTier(context)
        ioExecutor.execute {
            val outcome = PanicManager.execute(context, tier, source = "in_app")
            mainHandler.post {
                result.success(
                    mapOf(
                        "success" to outcome.success,
                        "containersLocked" to outcome.containersLocked,
                        "keystoreAliasesPurged" to outcome.keystoreAliasesPurged,
                        "filesWiped" to outcome.filesWiped,
                    )
                )
            }
        }
    }
}