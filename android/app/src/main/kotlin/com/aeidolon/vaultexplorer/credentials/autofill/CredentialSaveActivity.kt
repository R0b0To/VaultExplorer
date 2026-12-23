package com.aeidolon.vaultexplorer.credentials.autofill

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.widget.ArrayAdapter
import android.widget.EditText
import android.widget.Spinner
import android.widget.Toast
import com.aeidolon.vaultexplorer.R
import com.aeidolon.vaultexplorer.credentials.AppIdentity
import com.aeidolon.vaultexplorer.credentials.CredentialActivity
import com.aeidolon.vaultexplorer.credentials.CredentialRepository
import com.aeidolon.vaultexplorer.credentials.core.DomainMatcher
import com.aeidolon.vaultexplorer.credentials.core.ItemKind
import com.aeidolon.vaultexplorer.credentials.core.Keys
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicLong

class PendingSave(val packageName: String, val host: String?, val username: String, val password: String)

/** Keeps captured passwords in this process instead of in an intent. */
object PendingSaves {
    private val next = AtomicLong(1)
    private val saves = ConcurrentHashMap<Long, PendingSave>()

    fun put(save: PendingSave): Long {
        saves.clear()
        return next.getAndIncrement().also { saves[it] = save }
    }

    fun get(token: Long) = saves[token]

    fun remove(token: Long) {
        saves.remove(token)
    }
}

class CredentialSaveActivity : CredentialActivity() {
    private var token = 0L

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (isFinishing) return
        token = intent.getLongExtra(EXTRA_TOKEN, 0)
        val save = PendingSaves.get(token) ?: return finish()
        whenUnlocked { showForm(save) }
    }

    override fun onDestroy() {
        if (isFinishing) PendingSaves.remove(token)
        super.onDestroy()
    }

    private fun showForm(save: PendingSave) {
        show(column(getString(R.string.credential_save_title)))
        CredentialRepository.load({ CredentialRepository.query(waitMillis = 3000, maxAgeMillis = 0) }) { entries ->
            val vaults = CredentialRepository.access.vaults().filter { it.writable }
            if (vaults.isEmpty()) {
                toast(R.string.credential_no_writable_vault)
                finish()
                return@load
            }
            val existing = DomainMatcher.matches(
                entries.orEmpty().filter { it.kind == ItemKind.LOGIN }, save.host, save.packageName,
            ).firstOrNull { it.username == save.username && vaults.any { v -> v.id == it.vaultId } }

            val column = column(getString(R.string.credential_save_title))
            val title = EditText(this).apply {
                setText(save.host ?: AppIdentity.label(this@CredentialSaveActivity, save.packageName))
                isSingleLine = true
            }
            val vaultPicker = Spinner(this).apply {
                adapter = ArrayAdapter(
                    this@CredentialSaveActivity,
                    android.R.layout.simple_spinner_dropdown_item,
                    vaults.map { it.name },
                )
            }
            column.addView(title)
            if (save.username.isNotEmpty()) column.addView(text(save.username))
            if (vaults.size > 1) column.addView(vaultPicker)
            if (existing != null) {
                column.addView(button(getString(R.string.credential_update_named, existing.title)) {
                    write { CredentialRepository.store.update(existing.vaultId, existing.path, mapOf(Keys.PASSWORD to save.password)) }
                })
            }
            column.addView(button(getString(R.string.credential_save_new)) {
                val vault = vaults[vaultPicker.selectedItemPosition.coerceAtLeast(0)]
                val fields = linkedMapOf(Keys.USERNAME to save.username, Keys.PASSWORD to save.password)
                if (save.host != null) {
                    fields[Keys.URL] = "https://${save.host}"
                } else {
                    fields[Keys.URL] = DomainMatcher.APP_SCHEME + save.packageName
                }
                val name = title.text.toString()
                write { CredentialRepository.store.createLogin(vault.id, name, fields) != null }
            })
            column.addView(button(getString(android.R.string.cancel)) { finish() })
            show(column)
        }
    }

    private fun write(work: () -> Boolean) {
        CredentialRepository.load(work) { ok ->
            if (ok == true) CredentialRepository.reindex()
            toast(if (ok == true) R.string.credential_saved else R.string.credential_save_failed)
            finish()
        }
    }

    private fun toast(message: Int) = Toast.makeText(this, getString(message), Toast.LENGTH_SHORT).show()

    companion object {
        private const val EXTRA_TOKEN = "token"

        fun intent(context: Context, token: Long): Intent =
            Intent(context, CredentialSaveActivity::class.java).putExtra(EXTRA_TOKEN, token)
    }
}
