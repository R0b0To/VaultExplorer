package com.aeidolon.vaultexplorer.credentials

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import com.aeidolon.vaultexplorer.credentials.autofill.VaultAutofillService
import com.aeidolon.vaultexplorer.credentials.keyboard.VaultKeyboardService
import com.aeidolon.vaultexplorer.handlers.DisguiseModeHandlers

object CredentialSettings {
    private const val PREFS = "credential_services"
    private const val VERIFY = "require_verification"
    private const val LETTERS = "keyboard_letters"
    private const val PROVIDER_CLASS =
        "com.aeidolon.vaultexplorer.credentials.provider.VaultCredentialProviderService"

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun requireVerification(context: Context) = prefs(context).getBoolean(VERIFY, true)

    fun setRequireVerification(context: Context, value: Boolean) {
        prefs(context).edit().putBoolean(VERIFY, value).apply()
    }

    fun keyboardLetters(context: Context) = prefs(context).getBoolean(LETTERS, false)

    fun setKeyboardLetters(context: Context, value: Boolean) {
        prefs(context).edit().putBoolean(LETTERS, value).apply()
    }

    /** Mask Mode must not reveal that this app holds passwords. */
    fun blocked(context: Context) = DisguiseModeHandlers.isDecoyActive(context)

    /** Removes the three services from system settings while Mask Mode is on. */
    fun syncComponents(context: Context) {
        val state = if (blocked(context)) {
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED
        } else {
            PackageManager.COMPONENT_ENABLED_STATE_DEFAULT
        }
        val names = mutableListOf(VaultAutofillService::class.java.name, VaultKeyboardService::class.java.name)
        if (Build.VERSION.SDK_INT >= 34) names.add(PROVIDER_CLASS)
        val pm = context.packageManager
        for (name in names) {
            val component = ComponentName(context.packageName, name)
            if (pm.getComponentEnabledSetting(component) != state) {
                pm.setComponentEnabledSetting(component, state, PackageManager.DONT_KILL_APP)
            }
        }
    }
}
