package com.aeidolon.vaultexplorer.credentials.provider

import android.content.Context
import androidx.annotation.RequiresApi
import androidx.credentials.provider.CallingAppInfo
import com.aeidolon.vaultexplorer.credentials.AppIdentity
import com.aeidolon.vaultexplorer.credentials.core.WebAuthn
import java.net.URI

/** [webOrigin] is set only when a browser on the allow list is asking on a website's behalf. */
class Caller(val packageName: String, val webOrigin: String?, val appOrigin: String) {
    val origin get() = webOrigin ?: appOrigin
    val webHost: String? get() = webOrigin?.let { runCatching { URI(it).host?.lowercase() }.getOrNull() }
}

@RequiresApi(34)
object CallerOrigin {
    /** Throws [SecurityException] for an app that names a website but is not a trusted browser. */
    fun resolve(context: Context, info: CallingAppInfo): Caller {
        val certificate = info.signingInfo.apkContentsSigners.first().toByteArray()
        val appOrigin = "android:apk-key-hash:" + WebAuthn.b64(WebAuthn.sha256(certificate))
        if (!info.isOriginPopulated()) return Caller(info.packageName, null, appOrigin)
        val web = AppIdentity.ALLOW_LISTS.firstNotNullOfOrNull { asset ->
            runCatching { info.getOrigin(AppIdentity.allowList(context, asset)) }.getOrNull()
        } ?: throw SecurityException("Untrusted caller")
        return Caller(info.packageName, web.trimEnd('/'), appOrigin)
    }
}
