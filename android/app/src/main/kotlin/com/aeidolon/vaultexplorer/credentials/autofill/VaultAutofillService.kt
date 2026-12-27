package com.aeidolon.vaultexplorer.credentials.autofill

import android.app.PendingIntent
import android.content.Intent
import android.os.Build
import android.os.CancellationSignal
import android.service.autofill.AutofillService
import android.service.autofill.FillCallback
import android.service.autofill.FillRequest
import android.service.autofill.FillResponse
import android.service.autofill.SaveCallback
import android.service.autofill.SaveInfo
import android.service.autofill.SaveRequest
import com.aeidolon.vaultexplorer.R
import com.aeidolon.vaultexplorer.credentials.AppIdentity
import com.aeidolon.vaultexplorer.credentials.CredentialPickerActivity
import com.aeidolon.vaultexplorer.credentials.CredentialRepository
import com.aeidolon.vaultexplorer.credentials.CredentialSettings
import com.aeidolon.vaultexplorer.credentials.core.DomainMatcher
import com.aeidolon.vaultexplorer.credentials.core.Entry
import com.aeidolon.vaultexplorer.credentials.core.FieldKind
import com.aeidolon.vaultexplorer.credentials.core.ItemKind
import com.aeidolon.vaultexplorer.util.NotificationLocale
import java.util.concurrent.atomic.AtomicInteger

class VaultAutofillService : AutofillService() {

    override fun onFillRequest(request: FillRequest, cancellationSignal: CancellationSignal, callback: FillCallback) {
        CredentialRepository.background {
            val response = runCatching { respond(request) }.getOrNull()
            callback.onSuccess(response)
        }
    }

    private fun respond(request: FillRequest): FillResponse? {
        if (CredentialSettings.blocked(this)) return null
        val structure = request.fillContexts.lastOrNull()?.structure ?: return null
        val form = AssistParser.parse(structure)
        if (form.packageName == packageName || form.fields.isEmpty()) return null

        val strings = NotificationLocale.wrap(this)
        val browser = AppIdentity.isTrustedBrowser(this, form.packageName)
        val host = if (browser) form.webHost else null
        val inlineSpecs = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            request.inlineSuggestionsRequest?.inlinePresentationSpecs.orEmpty()
        } else {
            emptyList()
        }
        val response = FillResponse.Builder()
        var hasContent = false
        var nextInlineSpec = 0

        fun add(title: String, subtitle: String, entry: Entry?) {
            val intent = CredentialPickerActivity.fillIntent(this, form, host, browser, entry)
            // Use each size spec in order; the IME's final spec also applies to
            // any suggestions beyond the number of specs it supplied.
            val inlineSpec = inlineSpecs.getOrNull(nextInlineSpec) ?: inlineSpecs.lastOrNull()
            val dataset = Datasets.dataset(
                this,
                form.fields,
                null,
                title,
                subtitle,
                pending(intent),
                inlineSpec,
            ) ?: return
            if (inlineSpec != null) nextInlineSpec++
            response.addDataset(dataset)
            hasContent = true
        }

        if (!CredentialRepository.isUnlocked()) {
            add(strings.getString(R.string.credential_unlock_action), "", null)
        } else {
            val usable = CredentialRepository.query(waitMillis = 2000).filter { Datasets.usable(it, form.fields) }
            val logins = usable.filter { it.kind == ItemKind.LOGIN || it.kind == ItemKind.AUTHENTICATOR }
            // Cards and identities are not tied to a site, so all of them are offered.
            val others = usable - logins.toSet()
            val suggestions = DomainMatcher.matches(logins, host, form.packageName) + others
            suggestions.take(MAX_SUGGESTIONS).forEach { add(it.title, it.username, it) }
            add(strings.getString(R.string.credential_search_action), "", null)
        }

        val passwords = form.fields.filter { it.kind == FieldKind.PASSWORD || it.kind == FieldKind.NEW_PASSWORD }
        if (passwords.isNotEmpty()) {
            val info = SaveInfo.Builder(
                SaveInfo.SAVE_DATA_TYPE_USERNAME or SaveInfo.SAVE_DATA_TYPE_PASSWORD,
                passwords.map { it.id }.toTypedArray(),
            ).setFlags(SaveInfo.FLAG_SAVE_ON_ALL_VIEWS_INVISIBLE)
            val usernames = form.fields.filter { it.kind == FieldKind.USERNAME || it.kind == FieldKind.EMAIL }
            if (usernames.isNotEmpty()) info.setOptionalIds(usernames.map { it.id }.toTypedArray())
            response.setSaveInfo(info.build())
            hasContent = true
        }
        return if (hasContent) response.build() else null
    }

    private fun pending(intent: Intent) = PendingIntent.getActivity(
        this,
        requestCodes.incrementAndGet(),
        intent,
        // The framework adds the screen structure to the intent, so it must be mutable.
        PendingIntent.FLAG_CANCEL_CURRENT or
            (if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0),
    ).intentSender

    override fun onSaveRequest(request: SaveRequest, callback: SaveCallback) {
        if (CredentialSettings.blocked(this)) {
            callback.onSuccess()
            return
        }
        // A two-step sign-in leaves the username on an earlier screen of the same session.
        val forms = request.fillContexts.map { AssistParser.parse(it.structure) }
        val values = forms.flatMap { it.values }
        fun last(vararg kinds: FieldKind) =
            kinds.firstNotNullOfOrNull { kind -> values.lastOrNull { it.first == kind }?.second }.orEmpty()
        val password = last(FieldKind.NEW_PASSWORD, FieldKind.PASSWORD)
        val form = forms.lastOrNull()
        if (password.isEmpty() || form == null || form.packageName == packageName) {
            callback.onSuccess()
            return
        }
        val host = if (AppIdentity.isTrustedBrowser(this, form.packageName)) form.webHost else null
        val token = PendingSaves.put(
            PendingSave(form.packageName, host, last(FieldKind.USERNAME, FieldKind.EMAIL), password),
        )
        val intent = CredentialSaveActivity.intent(this, token)
        if (Build.VERSION.SDK_INT >= 28) {
            callback.onSuccess(pending(intent))
        } else {
            startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            callback.onSuccess()
        }
    }

    private companion object {
        const val MAX_SUGGESTIONS = 5
        val requestCodes = AtomicInteger((System.currentTimeMillis() % 1_000_000).toInt())
    }
}
