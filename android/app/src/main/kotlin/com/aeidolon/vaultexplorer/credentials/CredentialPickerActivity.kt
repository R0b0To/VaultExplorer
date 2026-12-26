package com.aeidolon.vaultexplorer.credentials

import android.app.AlertDialog
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.autofill.AutofillManager
import android.widget.CheckBox
import android.widget.Toast
import com.aeidolon.vaultexplorer.R
import com.aeidolon.vaultexplorer.credentials.autofill.Datasets
import com.aeidolon.vaultexplorer.credentials.autofill.ParsedForm
import com.aeidolon.vaultexplorer.credentials.core.DomainMatcher
import com.aeidolon.vaultexplorer.credentials.core.Entry
import com.aeidolon.vaultexplorer.credentials.core.ItemKind
import com.aeidolon.vaultexplorer.credentials.keyboard.KeyboardSelection

/** Picks an item for an autofill request or for the keyboard. */
class CredentialPickerActivity : CredentialActivity() {
    private val target: String? by lazy { intent.getStringExtra(EXTRA_PACKAGE) }
    private val host: String? by lazy { intent.getStringExtra(EXTRA_HOST) }
    private val browser: Boolean by lazy { intent.getBooleanExtra(EXTRA_BROWSER, false) }
    private val fields by lazy { intent.getBundleExtra(EXTRA_FORM)?.let { Datasets.fields(it) } }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (isFinishing) return
        whenUnlocked(::start)
    }

    private fun start() {
        val vaultId = intent.getStringExtra(EXTRA_VAULT)
        val path = intent.getStringExtra(EXTRA_PATH)
        if (vaultId != null && path != null) {
            // Already matched by the service when it built the suggestion.
            show(column(getString(R.string.app_name)))
            unlockThen(vaultId, path, rememberApp = false)
            return
        }
        val form = fields
        val update = showEntries(getString(R.string.credential_choose_item), ::confirm)
        fun publish(entries: List<Entry>) {
            val usable = if (form == null) entries else entries.filter { Datasets.usable(it, form) }
            val matches = DomainMatcher.matches(usable, host, target)
            update(matches + (usable - matches.toSet()))
        }
        publish(CredentialRepository.cached())
        CredentialRepository.load({ CredentialRepository.query(waitMillis = 60_000, maxAgeMillis = 0) }) {
            if (it != null && !isFinishing) publish(it)
        }
    }

    /** Asks before putting a login somewhere it has not been saved for. */
    private fun confirm(entry: Entry) {
        val app = target
        val site = host
        val login = fields != null && entry.kind == ItemKind.LOGIN
        val otherSite = login && site != null && entry.hosts.isNotEmpty() && DomainMatcher.score(entry.hosts, site) == 0
        val otherApp = login && !browser && app != null && app !in entry.apps
        if (!otherSite && !otherApp) {
            unlockThen(entry.vaultId, entry.path, rememberApp = false)
            return
        }
        val writable = CredentialRepository.access.vaults().any { it.id == entry.vaultId && it.writable }
        val remember = if (otherApp && writable) {
            CheckBox(this).apply { text = getString(R.string.credential_remember_app) }
        } else {
            null
        }
        val message = if (otherSite) {
            getString(R.string.credential_other_site, entry.title, entry.hosts.first(), site)
        } else {
            getString(R.string.credential_other_app, entry.title, AppIdentity.label(this, app!!))
        }
        AlertDialog.Builder(this)
            .setMessage(message)
            .setView(remember)
            .setPositiveButton(R.string.credential_fill) { _, _ ->
                unlockThen(entry.vaultId, entry.path, rememberApp = remember?.isChecked == true)
            }
            .setNegativeButton(android.R.string.cancel, null)
            .show()
    }

    private fun unlockThen(vaultId: String, path: String, rememberApp: Boolean) {
        val deliver = { deliver(vaultId, path, rememberApp) }
        if (CredentialSettings.requireVerification(this)) {
            verify(getString(R.string.credential_verify_title)) { deliver() }
        } else {
            deliver()
        }
    }

    private fun deliver(vaultId: String, path: String, rememberApp: Boolean) {
        val form = fields
        if (form == null) {
            KeyboardSelection.select(vaultId, path)
            finish()
            return
        }
        CredentialRepository.load({
            val item = CredentialRepository.store.load(vaultId, path)
            if (item != null && rememberApp) {
                target?.let { CredentialRepository.store.addApp(vaultId, path, it) }
                CredentialRepository.reindex()
            }
            item
        }) { item ->
            val dataset = item?.let { Datasets.dataset(this, form, it, it.title, "") }
            if (dataset == null) {
                Toast.makeText(this, R.string.credential_nothing_to_fill, Toast.LENGTH_SHORT).show()
            } else {
                setResult(RESULT_OK, Intent().putExtra(AutofillManager.EXTRA_AUTHENTICATION_RESULT, dataset))
            }
            finish()
        }
    }

    companion object {
        private const val EXTRA_FORM = "form"
        private const val EXTRA_PACKAGE = "package"
        private const val EXTRA_HOST = "host"
        private const val EXTRA_BROWSER = "browser"
        private const val EXTRA_VAULT = "vault"
        private const val EXTRA_PATH = "path"

        fun fillIntent(context: Context, form: ParsedForm, host: String?, browser: Boolean, entry: Entry?): Intent =
            Intent(context, CredentialPickerActivity::class.java)
                .putExtra(EXTRA_FORM, Bundle().also { Datasets.put(it, form.fields) })
                .putExtra(EXTRA_PACKAGE, form.packageName)
                .putExtra(EXTRA_HOST, host)
                .putExtra(EXTRA_BROWSER, browser)
                .putExtra(EXTRA_VAULT, entry?.vaultId)
                .putExtra(EXTRA_PATH, entry?.path)

        /** For the keyboard: choose an item to type from. */
        fun selectIntent(context: Context, targetPackage: String?): Intent =
            Intent(context, CredentialPickerActivity::class.java)
                .putExtra(EXTRA_PACKAGE, targetPackage)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
    }
}
