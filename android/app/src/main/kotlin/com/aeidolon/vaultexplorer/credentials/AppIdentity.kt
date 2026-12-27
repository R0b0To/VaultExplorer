package com.aeidolon.vaultexplorer.credentials

import android.content.Context
import android.content.pm.PackageManager
import android.content.pm.Signature
import android.os.Build
import org.json.JSONObject
import java.security.MessageDigest

/**
 * Who is asking. Only browsers on the bundled allow lists (package name and
 * signing certificate both matching) are believed about which website they show.
 */
object AppIdentity {
    val ALLOW_LISTS = listOf("passkeys_privileged_apps_google.json", "passkeys_privileged_apps_community.json")

    fun label(context: Context, packageName: String): String = try {
        val pm = context.packageManager
        pm.getApplicationLabel(pm.getApplicationInfo(packageName, 0)).toString()
    } catch (_: PackageManager.NameNotFoundException) {
        packageName
    }

    @Suppress("DEPRECATION")
    private fun signatures(context: Context, packageName: String): List<Signature> = try {
        val pm = context.packageManager
        if (Build.VERSION.SDK_INT >= 28) {
            val info = pm.getPackageInfo(packageName, PackageManager.GET_SIGNING_CERTIFICATES).signingInfo
            when {
                info == null -> emptyList()
                info.hasMultipleSigners() -> info.apkContentsSigners.toList()
                else -> info.signingCertificateHistory.toList()
            }
        } else {
            pm.getPackageInfo(packageName, PackageManager.GET_SIGNATURES).signatures?.toList().orEmpty()
        }
    } catch (_: PackageManager.NameNotFoundException) {
        emptyList()
    }

    fun isTrustedBrowser(context: Context, packageName: String): Boolean {
        val fingerprints = signatures(context, packageName).map { signature ->
            MessageDigest.getInstance("SHA-256").digest(signature.toByteArray())
                .joinToString(":") { "%02X".format(it) }
        }.toSet()
        if (fingerprints.isEmpty()) return false
        return ALLOW_LISTS.any { asset -> listed(context, asset, packageName, fingerprints) }
    }

    fun allowList(context: Context, asset: String): String =
        context.assets.open(asset).bufferedReader().use { it.readText() }

    private fun listed(context: Context, asset: String, packageName: String, mine: Set<String>): Boolean = try {
        val apps = JSONObject(allowList(context, asset)).getJSONArray("apps")
        (0 until apps.length()).any { i ->
            val info = apps.getJSONObject(i).getJSONObject("info")
            if (info.getString("package_name") != packageName) return@any false
            val signatures = info.getJSONArray("signatures")
            (0 until signatures.length()).any { j ->
                val entry = signatures.getJSONObject(j)
                // "userdebug" keys are public test keys: never trust them on a normal build.
                (entry.optString("build") != "userdebug" || Build.TYPE == "userdebug") &&
                    entry.getString("cert_fingerprint_sha256").uppercase() in mine
            }
        }
    } catch (_: Exception) {
        false
    }
}
