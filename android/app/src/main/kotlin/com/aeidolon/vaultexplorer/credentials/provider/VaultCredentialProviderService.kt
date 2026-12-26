package com.aeidolon.vaultexplorer.credentials.provider

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.CancellationSignal
import android.os.OutcomeReceiver
import androidx.annotation.RequiresApi
import androidx.credentials.exceptions.ClearCredentialException
import androidx.credentials.exceptions.CreateCredentialException
import androidx.credentials.exceptions.CreateCredentialUnknownException
import androidx.credentials.exceptions.GetCredentialException
import androidx.credentials.exceptions.GetCredentialUnknownException
import androidx.credentials.provider.AuthenticationAction
import androidx.credentials.provider.BeginCreateCredentialRequest
import androidx.credentials.provider.BeginCreateCredentialResponse
import androidx.credentials.provider.BeginCreatePasswordCredentialRequest
import androidx.credentials.provider.BeginCreatePublicKeyCredentialRequest
import androidx.credentials.provider.BeginGetCredentialRequest
import androidx.credentials.provider.BeginGetCredentialResponse
import androidx.credentials.provider.BeginGetPasswordOption
import androidx.credentials.provider.BeginGetPublicKeyCredentialOption
import androidx.credentials.provider.CreateEntry
import androidx.credentials.provider.CredentialEntry
import androidx.credentials.provider.CredentialProviderService
import androidx.credentials.provider.PasswordCredentialEntry
import androidx.credentials.provider.ProviderClearCredentialStateRequest
import androidx.credentials.provider.PublicKeyCredentialEntry
import com.aeidolon.vaultexplorer.R
import com.aeidolon.vaultexplorer.credentials.CredentialRepository
import com.aeidolon.vaultexplorer.credentials.CredentialSettings
import com.aeidolon.vaultexplorer.credentials.core.DomainMatcher
import com.aeidolon.vaultexplorer.credentials.core.ItemKind
import com.aeidolon.vaultexplorer.credentials.core.WebAuthn
import com.aeidolon.vaultexplorer.util.NotificationLocale
import java.util.concurrent.atomic.AtomicInteger

/** What the system's credential sheet shows. Holds no secrets: each entry opens [CredentialProviderActivity]. */
@RequiresApi(34)
object ProviderResponses {
    private val requestCodes = AtomicInteger((System.currentTimeMillis() % 1_000_000).toInt())

    fun pending(
        context: Context,
        action: String,
        vaultId: String? = null,
        path: String? = null,
        credentialId: String? = null,
    ): PendingIntent {
        val intent = Intent(context, CredentialProviderActivity::class.java)
            .setAction(action)
            .putExtra(CredentialProviderActivity.EXTRA_VAULT, vaultId)
            .putExtra(CredentialProviderActivity.EXTRA_PATH, path)
            .putExtra(CredentialProviderActivity.EXTRA_CREDENTIAL, credentialId)
        // Credential Manager adds the request to the intent, so it must be mutable.
        return PendingIntent.getActivity(
            context, requestCodes.incrementAndGet(), intent,
            PendingIntent.FLAG_MUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }

    /** Call from a background thread, with a vault unlocked. */
    fun get(context: Context, request: BeginGetCredentialRequest): BeginGetCredentialResponse {
        val index = CredentialRepository.query(waitMillis = 3000)
        val caller = request.callingAppInfo?.let { CallerOrigin.resolve(context, it) }
        val out = ArrayList<CredentialEntry>()
        for (option in request.beginGetCredentialOptions) {
            when (option) {
                is BeginGetPublicKeyCredentialOption -> {
                    val wanted = WebAuthn.parseGet(option.requestJson)
                    val rpId = wanted.rpId ?: caller?.webHost ?: continue
                    // One choice per passkey: a login may hold several, even for one site.
                    for (entry in index) {
                        for (passkey in entry.passkeys) {
                            val id = passkey.credentialId ?: continue
                            if (passkey.rpId != rpId) continue
                            if (wanted.allowedIds.isNotEmpty() && id !in wanted.allowedIds) continue
                            out.add(
                                PublicKeyCredentialEntry(
                                    context = context,
                                    username = passkey.username.ifEmpty { entry.username.ifEmpty { entry.title } },
                                    pendingIntent = pending(
                                        context, CredentialProviderActivity.ACTION_PASSKEY, entry.vaultId, entry.path, id,
                                    ),
                                    beginGetPublicKeyCredentialOption = option,
                                    displayName = entry.title,
                                ),
                            )
                        }
                    }
                }
                is BeginGetPasswordOption -> {
                    val logins = index.filter { it.kind == ItemKind.LOGIN && it.hasPassword }
                    val matches = DomainMatcher.matches(logins, caller?.webHost, caller?.packageName)
                        .filter { option.allowedUserIds.isEmpty() || it.username in option.allowedUserIds }
                    matches.forEach {
                        out.add(
                            PasswordCredentialEntry(
                                context = context,
                                username = it.username.ifEmpty { it.title },
                                pendingIntent = pending(context, CredentialProviderActivity.ACTION_PASSWORD, it.vaultId, it.path),
                                beginGetPasswordOption = option,
                                displayName = it.title,
                            ),
                        )
                    }
                    if (matches.isEmpty()) {
                        out.add(
                            PasswordCredentialEntry(
                                context = context,
                                username = NotificationLocale.wrap(context).getString(R.string.credential_search_action),
                                pendingIntent = pending(context, CredentialProviderActivity.ACTION_PASSWORD),
                                beginGetPasswordOption = option,
                            ),
                        )
                    }
                }
            }
        }
        return BeginGetCredentialResponse(credentialEntries = out)
    }
}

@RequiresApi(34)
class VaultCredentialProviderService : CredentialProviderService() {

    override fun onBeginGetCredentialRequest(
        request: BeginGetCredentialRequest,
        cancellationSignal: CancellationSignal,
        callback: OutcomeReceiver<BeginGetCredentialResponse, GetCredentialException>,
    ) {
        CredentialRepository.background {
            try {
                callback.onResult(
                    when {
                        CredentialSettings.blocked(this) -> BeginGetCredentialResponse()
                        !CredentialRepository.isUnlocked() -> BeginGetCredentialResponse(
                            authenticationActions = listOf(
                                AuthenticationAction(
                                    NotificationLocale.wrap(this).getString(R.string.credential_unlock_action),
                                    ProviderResponses.pending(this, CredentialProviderActivity.ACTION_UNLOCK),
                                ),
                            ),
                        )
                        else -> ProviderResponses.get(this, request)
                    },
                )
            } catch (_: Exception) {
                callback.onError(GetCredentialUnknownException())
            }
        }
    }

    override fun onBeginCreateCredentialRequest(
        request: BeginCreateCredentialRequest,
        cancellationSignal: CancellationSignal,
        callback: OutcomeReceiver<BeginCreateCredentialResponse, CreateCredentialException>,
    ) {
        try {
            val supported = request is BeginCreatePublicKeyCredentialRequest ||
                request is BeginCreatePasswordCredentialRequest
            if (!supported || CredentialSettings.blocked(this)) {
                callback.onResult(BeginCreateCredentialResponse())
                return
            }
            // One entry per writable vault; with none unlocked, a single one that unlocks first.
            val vaults = CredentialRepository.access.vaults().filter { it.writable }
                .map { it.name to it.id }
                .ifEmpty { listOf(getString(R.string.app_name) to null) }
            callback.onResult(
                BeginCreateCredentialResponse(
                    createEntries = vaults.map { (name, id) ->
                        CreateEntry(name, ProviderResponses.pending(this, CredentialProviderActivity.ACTION_CREATE, id))
                    },
                ),
            )
        } catch (_: Exception) {
            callback.onError(CreateCredentialUnknownException())
        }
    }

    override fun onClearCredentialStateRequest(
        request: ProviderClearCredentialStateRequest,
        cancellationSignal: CancellationSignal,
        callback: OutcomeReceiver<Void?, ClearCredentialException>,
    ) {
        callback.onResult(null)
    }
}
