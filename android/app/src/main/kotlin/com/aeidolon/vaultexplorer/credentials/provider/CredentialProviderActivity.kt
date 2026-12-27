package com.aeidolon.vaultexplorer.credentials.provider

import android.content.Intent
import android.os.Bundle
import android.widget.Toast
import androidx.annotation.RequiresApi
import androidx.credentials.CreatePasswordRequest
import androidx.credentials.CreatePasswordResponse
import androidx.credentials.CreatePublicKeyCredentialRequest
import androidx.credentials.CreatePublicKeyCredentialResponse
import androidx.credentials.GetCredentialResponse
import androidx.credentials.GetPublicKeyCredentialOption
import androidx.credentials.PasswordCredential
import androidx.credentials.PublicKeyCredential
import androidx.credentials.exceptions.CreateCredentialException
import androidx.credentials.exceptions.CreateCredentialUnknownException
import androidx.credentials.exceptions.GetCredentialUnknownException
import androidx.credentials.exceptions.domerrors.InvalidStateError
import androidx.credentials.exceptions.publickeycredential.CreatePublicKeyCredentialDomException
import androidx.credentials.provider.PendingIntentHandler
import androidx.credentials.provider.ProviderCreateCredentialRequest
import com.aeidolon.vaultexplorer.R
import com.aeidolon.vaultexplorer.credentials.AppIdentity
import com.aeidolon.vaultexplorer.credentials.CredentialActivity
import com.aeidolon.vaultexplorer.credentials.CredentialRepository
import com.aeidolon.vaultexplorer.credentials.CredentialSettings
import com.aeidolon.vaultexplorer.credentials.core.DomainMatcher
import com.aeidolon.vaultexplorer.credentials.core.Entry
import com.aeidolon.vaultexplorer.credentials.core.Item
import com.aeidolon.vaultexplorer.credentials.core.ItemKind
import com.aeidolon.vaultexplorer.credentials.core.Keys
import com.aeidolon.vaultexplorer.credentials.core.LoginFields
import com.aeidolon.vaultexplorer.credentials.core.WebAuthn

/** Finishes a Credential Manager request after the user confirms. */
@RequiresApi(34)
class CredentialProviderActivity : CredentialActivity() {
    private val vaultExtra: String? by lazy { intent.getStringExtra(EXTRA_VAULT) }
    private val pathExtra: String? by lazy { intent.getStringExtra(EXTRA_PATH) }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (isFinishing) return
        when (intent.action) {
            ACTION_UNLOCK -> whenUnlocked(::finishUnlock)
            ACTION_PASSKEY -> whenUnlocked { guardGet(::signWithPasskey) }
            ACTION_PASSWORD -> whenUnlocked { guardGet(::givePassword) }
            ACTION_CREATE -> whenUnlocked { guardCreate(::create) }
            else -> finish()
        }
    }

    private fun finishUnlock() {
        val request = PendingIntentHandler.retrieveBeginGetCredentialRequest(intent) ?: return finish()
        CredentialRepository.load({ ProviderResponses.get(this, request) }) { response ->
            if (response != null) {
                val result = Intent()
                PendingIntentHandler.setBeginGetCredentialResponse(result, response)
                setResult(RESULT_OK, result)
            }
            finish()
        }
    }

    // ── Sign in ────────────────────────────────────────────────────────────

    private fun signWithPasskey() {
        val request = PendingIntentHandler.retrieveProviderGetCredentialRequest(intent)
            ?: error("No request")
        val option = request.credentialOptions.filterIsInstance<GetPublicKeyCredentialOption>().first()
        val wanted = WebAuthn.parseGet(option.requestJson)
        val caller = CallerOrigin.resolve(this, request.callingAppInfo)
        val rpId = wanted.rpId ?: caller.webHost ?: error("No relying party")
        caller.webHost?.let { require(DomainMatcher.isValidRpId(rpId, it)) { "Wrong site" } }
        val vaultId = vaultExtra!!
        val path = pathExtra!!
        show(column(getString(R.string.passkey_sign_in, rpId)))
        val chosen = intent.getStringExtra(EXTRA_CREDENTIAL)
        withItem(vaultId, path) { item ->
            val passkey = LoginFields.passkeys(item.fields())
                .first { it.rpId == rpId && (chosen == null || it.credentialId == chosen) }
            val id = passkey.credentialId
            require(wanted.allowedIds.isEmpty() || id in wanted.allowedIds)
            val app = if (caller.webOrigin == null) AppIdentity.label(this, caller.packageName) else null
            verify(getString(R.string.passkey_sign_in, rpId), app) { verified ->
                guardGet {
                    check(verified || wanted.userVerification != "required") { "Set a screen lock first" }
                    // A browser hashes its own client data; for an app we build it.
                    val hash = if (caller.webOrigin != null) option.clientDataHash else null
                    val clientData = if (hash != null) null else WebAuthn.clientData(
                        "webauthn.get", wanted.challenge, caller.origin,
                        caller.packageName.takeIf { caller.webOrigin == null },
                    )
                    val json = WebAuthn.assert(item, rpId, verified, clientData, hash, id)
                    succeedGet(GetCredentialResponse(PublicKeyCredential(json)))
                }
            }
        }
    }

    private fun withItem(vaultId: String, path: String, then: (Item) -> Unit) {
        CredentialRepository.load({ CredentialRepository.store.load(vaultId, path) }) { item ->
            if (isFinishing) return@load
            guardGet { then(item ?: error("Item unavailable")) }
        }
    }

    private fun givePassword() {
        val request = PendingIntentHandler.retrieveProviderGetCredentialRequest(intent) ?: error("No request")
        fun deliver(vaultId: String, path: String) {
            val send = {
                withItem(vaultId, path) { item ->
                    succeedGet(
                        GetCredentialResponse(PasswordCredential(item.field(Keys.USERNAME), item.field(Keys.PASSWORD))),
                    )
                }
            }
            if (CredentialSettings.requireVerification(this)) {
                verify(getString(R.string.credential_verify_title)) { send() }
            } else {
                send()
            }
        }

        val vaultId = vaultExtra
        val path = pathExtra
        if (vaultId != null && path != null) {
            show(column(getString(R.string.app_name)))
            deliver(vaultId, path)
            return
        }
        // "Search": nothing matched this app, so the user chooses knowing who is asking.
        val app = AppIdentity.label(this, request.callingAppInfo.packageName)
        val update = showEntries(getString(R.string.credential_choose_for, app)) { deliver(it.vaultId, it.path) }
        fun publish(entries: List<Entry>) = update(entries.filter { it.kind == ItemKind.LOGIN && it.hasPassword })
        publish(CredentialRepository.cached())
        CredentialRepository.load({ CredentialRepository.query(waitMillis = 60_000, maxAgeMillis = 0) }) {
            if (it != null && !isFinishing) publish(it)
        }
    }

    // ── Create ─────────────────────────────────────────────────────────────

    private fun create() {
        val request = PendingIntentHandler.retrieveProviderCreateCredentialRequest(intent) ?: error("No request")
        show(column(getString(R.string.app_name)))
        // Excluded and replaceable credentials must be known before anything is created.
        CredentialRepository.load({ CredentialRepository.query(waitMillis = 60_000, maxAgeMillis = 0) }) { entries ->
            if (isFinishing) return@load
            guardCreate {
                val vaults = CredentialRepository.access.vaults().filter { it.writable }
                val vault = vaults.firstOrNull { it.id == vaultExtra } ?: vaults.firstOrNull()
                    ?: error(getString(R.string.credential_no_writable_vault))
                when (val calling = request.callingRequest) {
                    is CreatePublicKeyCredentialRequest ->
                        createPasskey(request, calling, vault.id, entries.orEmpty())
                    is CreatePasswordRequest -> createPassword(request, calling, vault.id, entries.orEmpty())
                    else -> error("Unsupported request")
                }
            }
        }
    }

    private fun createPasskey(
        request: ProviderCreateCredentialRequest,
        calling: CreatePublicKeyCredentialRequest,
        vaultId: String,
        entries: List<Entry>,
    ) {
        val options = WebAuthn.parseCreate(calling.requestJson)
        val caller = CallerOrigin.resolve(this, request.callingAppInfo)
        val rpId = options.rpId ?: caller.webHost ?: error("No relying party")
        caller.webHost?.let { require(DomainMatcher.isValidRpId(rpId, it)) { "Wrong site" } }

        if (entries.any { e -> e.passkeys.any { it.rpId == rpId && it.credentialId in options.excludedIds } }) {
            failCreate(CreatePublicKeyCredentialDomException(InvalidStateError()))
            return
        }
        val logins = entries.filter { it.vaultId == vaultId && it.kind == ItemKind.LOGIN }
        val userHandle = WebAuthn.b64(WebAuthn.unb64(options.userId))
        // Same site and account: WebAuthn expects the old passkey to be replaced.
        val replaced = logins.firstOrNull { e -> e.passkeys.any { it.rpId == rpId && it.userHandle == userHandle } }
        // Otherwise a login for this site and account can take it, beside any passkeys it has.
        val existing = replaced ?: logins.firstOrNull { e ->
            e.username == options.userName &&
                (DomainMatcher.score(e.hosts, rpId) > 0 || e.passkeys.any { it.rpId == rpId })
        }

        val app = if (caller.webOrigin == null) AppIdentity.label(this, caller.packageName) else null
        fun save(into: Entry?) = verify(getString(R.string.passkey_create_title), app) { verified ->
            guardCreate {
                check(verified || options.userVerification != "required") { "Set a screen lock first" }
                val hash = if (caller.webOrigin != null) calling.clientDataHash else null
                val clientData = if (hash != null) null else WebAuthn.clientData(
                    "webauthn.create", options.challenge, caller.origin,
                    caller.packageName.takeIf { caller.webOrigin == null },
                )
                val registration = WebAuthn.register(options, rpId, verified, clientData)
                // Never tell the site it has a passkey that was not written.
                writeThen({
                    if (into != null) {
                        CredentialRepository.store.addPasskey(into.vaultId, into.path, registration.fields)
                    } else {
                        val fields = LinkedHashMap(registration.fields)
                        fields[Keys.USERNAME] = options.userName
                        fields[Keys.URL] = "https://$rpId"
                        CredentialRepository.store.createLogin(vaultId, rpId, fields) != null
                    }
                }) { succeedCreate(CreatePublicKeyCredentialResponse(registration.responseJson)) }
            }
        }

        val column = column(getString(R.string.passkey_create_title))
        column.addView(text(listOf(rpId, options.userName).filter { it.isNotEmpty() }.joinToString("\n")))
        if (existing != null) {
            val label = if (replaced != null) R.string.passkey_replace_in else R.string.passkey_add_to
            column.addView(button(getString(label, existing.title)) { save(existing) })
        }
        if (replaced == null) column.addView(button(getString(R.string.credential_save_new)) { save(null) })
        column.addView(button(getString(android.R.string.cancel)) { finish() })
        show(column)
    }

    private fun createPassword(
        request: ProviderCreateCredentialRequest,
        calling: CreatePasswordRequest,
        vaultId: String,
        entries: List<Entry>,
    ) {
        val caller = CallerOrigin.resolve(this, request.callingAppInfo)
        val host = caller.webHost
        val existing = DomainMatcher.matches(
            entries.filter { it.vaultId == vaultId && it.kind == ItemKind.LOGIN }, host, caller.packageName,
        ).firstOrNull { it.username == calling.id }

        val column = column(getString(R.string.credential_save_title))
        val name = host ?: AppIdentity.label(this, caller.packageName)
        column.addView(text(listOf(name, calling.id).filter { it.isNotEmpty() }.joinToString("\n")))
        if (existing != null) {
            column.addView(button(getString(R.string.credential_update_named, existing.title)) {
                writeThen({
                    CredentialRepository.store.update(
                        existing.vaultId, existing.path, mapOf(Keys.PASSWORD to calling.password),
                    )
                }) { succeedCreate(CreatePasswordResponse()) }
            })
        }
        column.addView(button(getString(R.string.credential_save_new)) {
            val fields = linkedMapOf(
                Keys.USERNAME to calling.id,
                Keys.PASSWORD to calling.password,
                Keys.URL to if (host != null) "https://$host" else DomainMatcher.APP_SCHEME + caller.packageName,
            )
            writeThen({ CredentialRepository.store.createLogin(vaultId, name, fields) != null }) {
                succeedCreate(CreatePasswordResponse())
            }
        })
        column.addView(button(getString(android.R.string.cancel)) { finish() })
        show(column)
    }

    // ── Results ────────────────────────────────────────────────────────────

    private var writing = false

    private fun writeThen(write: () -> Boolean, done: () -> Unit) {
        if (writing) return
        writing = true
        CredentialRepository.load(write) { saved ->
            guardCreate {
                check(saved == true) { getString(R.string.credential_save_failed) }
                CredentialRepository.reindex()
                done()
            }
        }
    }

    private fun succeedGet(response: GetCredentialResponse) {
        val result = Intent()
        PendingIntentHandler.setGetCredentialResponse(result, response)
        setResult(RESULT_OK, result)
        finish()
    }

    private fun succeedCreate(response: androidx.credentials.CreateCredentialResponse) {
        val result = Intent()
        PendingIntentHandler.setCreateCredentialResponse(result, response)
        setResult(RESULT_OK, result)
        finish()
    }

    private fun failCreate(exception: CreateCredentialException) {
        val result = Intent()
        PendingIntentHandler.setCreateCredentialException(result, exception)
        setResult(RESULT_OK, result)
        finish()
    }

    private fun guardGet(block: () -> Unit) = try {
        block()
    } catch (e: Exception) {
        Toast.makeText(this, R.string.credential_request_failed, Toast.LENGTH_SHORT).show()
        val result = Intent()
        PendingIntentHandler.setGetCredentialException(result, GetCredentialUnknownException(e.message))
        setResult(RESULT_OK, result)
        finish()
    }

    private fun guardCreate(block: () -> Unit) = try {
        block()
    } catch (e: Exception) {
        Toast.makeText(this, R.string.credential_request_failed, Toast.LENGTH_SHORT).show()
        failCreate(CreateCredentialUnknownException(e.message))
    }

    companion object {
        const val ACTION_UNLOCK = "com.aeidolon.vaultexplorer.credentials.UNLOCK"
        const val ACTION_PASSKEY = "com.aeidolon.vaultexplorer.credentials.PASSKEY"
        const val ACTION_PASSWORD = "com.aeidolon.vaultexplorer.credentials.PASSWORD"
        const val ACTION_CREATE = "com.aeidolon.vaultexplorer.credentials.CREATE"
        const val EXTRA_VAULT = "vault"
        const val EXTRA_PATH = "path"
        const val EXTRA_CREDENTIAL = "credential"
    }
}
