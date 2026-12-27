package com.aeidolon.vaultexplorer.credentials

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.view.autofill.AutofillManager
import android.view.inputmethod.InputMethodManager
import com.aeidolon.vaultexplorer.ChannelRouter
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Lets the Flutter settings screen show and open the system's autofill, passkey and keyboard settings. */
class CredentialSettingsHandlers(private val activity: Activity) {
    fun registerRoutes(router: ChannelRouter) {
        router.route("getCredentialServicesStatus", ::handleStatus)
        router.route("openCredentialServiceSettings", ::handleOpen)
        router.route("setCredentialVerification", ::handleSetVerification)
        router.route("setKeyboardLetters", ::handleSetKeyboardLetters)
    }

    private fun handleStatus(@Suppress("UNUSED_PARAMETER") call: MethodCall, result: MethodChannel.Result) {
        val autofill = activity.getSystemService(AutofillManager::class.java)
        val keyboards = activity.getSystemService(InputMethodManager::class.java)?.enabledInputMethodList
        result.success(
            mapOf(
                "autofillSupported" to (autofill?.isAutofillSupported == true),
                "autofillEnabled" to (autofill?.hasEnabledAutofillServices() == true),
                "keyboardEnabled" to (keyboards?.any { it.packageName == activity.packageName } == true),
                "passkeysSupported" to (Build.VERSION.SDK_INT >= 34),
                "requireVerification" to CredentialSettings.requireVerification(activity),
                "keyboardLetters" to CredentialSettings.keyboardLetters(activity),
                "blocked" to CredentialSettings.blocked(activity),
            ),
        )
    }

    private fun handleOpen(call: MethodCall, result: MethodChannel.Result) {
        val autofillOn =
            activity.getSystemService(AutofillManager::class.java)?.hasEnabledAutofillServices() == true
        val intent = when (call.argument<String>("service")) {
            // The "set as autofill service" request does nothing once we already are.
            "autofill" -> if (!autofillOn) {
                Intent(Settings.ACTION_REQUEST_SET_AUTOFILL_SERVICE)
                    .setData(Uri.parse("package:${activity.packageName}"))
            } else if (Build.VERSION.SDK_INT >= 34) {
                Intent(Settings.ACTION_CREDENTIAL_PROVIDER)
                    .setData(Uri.parse("package:${activity.packageName}"))
            } else {
                Intent(Settings.ACTION_SETTINGS)
            }
            "keyboard" -> Intent(Settings.ACTION_INPUT_METHOD_SETTINGS)
            "passkeys" -> if (Build.VERSION.SDK_INT >= 34) {
                Intent(Settings.ACTION_CREDENTIAL_PROVIDER)
                    .setData(Uri.parse("package:${activity.packageName}"))
            } else {
                null
            }
            else -> null
        }
        val opened = intent != null && try {
            // The autofill request identifies the caller only when started for a result.
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, REQUEST_SETTINGS)
            true
        } catch (_: ActivityNotFoundException) {
            false
        }
        result.success(opened)
    }

    private fun handleSetVerification(call: MethodCall, result: MethodChannel.Result) {
        CredentialSettings.setRequireVerification(activity, call.argument<Boolean>("required") != false)
        result.success(null)
    }

    private fun handleSetKeyboardLetters(call: MethodCall, result: MethodChannel.Result) {
        CredentialSettings.setKeyboardLetters(activity, call.argument<Boolean>("enabled") == true)
        result.success(null)
    }

    private companion object {
        const val REQUEST_SETTINGS = 0x5A71
    }
}
