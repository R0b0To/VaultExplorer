package com.aeidolon.vaultexplorer.credentials

import android.app.Activity
import android.app.KeyguardManager
import android.content.Context
import android.content.Intent
import android.graphics.Typeface
import android.hardware.biometrics.BiometricManager
import android.hardware.biometrics.BiometricPrompt
import android.os.Build
import android.os.Bundle
import android.os.CancellationSignal
import android.text.Editable
import android.text.TextWatcher
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import android.widget.ArrayAdapter
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.ListView
import android.widget.TextView
import com.aeidolon.vaultexplorer.R
import com.aeidolon.vaultexplorer.credentials.core.Entry
import com.aeidolon.vaultexplorer.util.NotificationLocale

/** Small dialog-style screens shared by autofill, keyboard and passkeys. */
abstract class CredentialActivity : Activity() {
    private var confirmed: (() -> Unit)? = null
    private var afterUnlock: (() -> Unit)? = null

    override fun attachBaseContext(newBase: Context) {
        super.attachBaseContext(NotificationLocale.wrap(newBase))
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        setResult(RESULT_CANCELED)
        if (CredentialSettings.blocked(this)) finish()
    }

    override fun onResume() {
        super.onResume()
        val next = afterUnlock
        if (next != null && CredentialRepository.isUnlocked()) {
            afterUnlock = null
            next()
        }
    }

    // ── Unlock and verification ────────────────────────────────────────────

    /** Runs [then] once a vault is open, offering to open the app when none is. */
    protected fun whenUnlocked(then: () -> Unit) {
        if (CredentialRepository.isUnlocked()) {
            then()
            return
        }
        afterUnlock = then
        val column = column(getString(R.string.credential_locked_title))
        column.addView(text(getString(R.string.credential_locked_body)))
        column.addView(button(getString(R.string.credential_open_app)) {
            packageManager.getLaunchIntentForPackage(packageName)?.let {
                startActivity(it.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            }
        })
        show(column)
    }

    /**
     * Fingerprint, face or screen lock. [onOk] gets false only when the device
     * has no screen lock, so there was nothing to check against.
     */
    protected fun verify(title: String, subtitle: String? = null, onOk: (Boolean) -> Unit) {
        // A prompt raised before the window is attached is cancelled on some devices.
        window.decorView.post { if (!isFinishing) prompt(title, subtitle, onOk) }
    }

    private fun prompt(title: String, subtitle: String?, onOk: (Boolean) -> Unit) {
        val keyguard = getSystemService(KeyguardManager::class.java)
        if (keyguard?.isDeviceSecure != true) {
            onOk(false)
            return
        }
        if (Build.VERSION.SDK_INT >= 29) {
            val builder = BiometricPrompt.Builder(this).setTitle(title)
            if (subtitle != null) builder.setSubtitle(subtitle)
            if (Build.VERSION.SDK_INT >= 30) {
                builder.setAllowedAuthenticators(
                    BiometricManager.Authenticators.BIOMETRIC_WEAK or
                        BiometricManager.Authenticators.DEVICE_CREDENTIAL,
                )
            } else {
                @Suppress("DEPRECATION")
                builder.setDeviceCredentialAllowed(true)
            }
            builder.build().authenticate(
                CancellationSignal(),
                mainExecutor,
                object : BiometricPrompt.AuthenticationCallback() {
                    override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult) = onOk(true)
                    override fun onAuthenticationError(errorCode: Int, errString: CharSequence) = finish()
                },
            )
        } else {
            confirmed = { onOk(true) }
            @Suppress("DEPRECATION")
            startActivityForResult(keyguard.createConfirmDeviceCredentialIntent(title, subtitle), REQUEST_CONFIRM)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == REQUEST_CONFIRM) {
            if (resultCode == RESULT_OK) confirmed?.invoke() else finish()
        }
    }

    // ── Views ──────────────────────────────────────────────────────────────

    protected fun dp(value: Int) = (value * resources.displayMetrics.density).toInt()

    protected fun column(title: String): LinearLayout = LinearLayout(this).apply {
        orientation = LinearLayout.VERTICAL
        setPadding(dp(20), dp(16), dp(20), dp(12))
        addView(text(title).apply {
            textSize = 18f
            setTypeface(typeface, Typeface.BOLD)
        })
    }

    protected fun text(value: String) = TextView(this).apply {
        text = value
        setPadding(0, dp(4), 0, dp(8))
    }

    protected fun button(label: String, onClick: () -> Unit) = Button(this).apply {
        text = label
        isAllCaps = false
        setOnClickListener { onClick() }
    }

    protected fun show(view: View) {
        setContentView(view)
        window.setLayout(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
    }

    /** A searchable list; returns a function that replaces its contents. */
    protected fun showEntries(title: String, onPick: (Entry) -> Unit): (List<Entry>) -> Unit {
        var all = emptyList<Entry>()
        var visible = emptyList<Entry>()
        val adapter = object : ArrayAdapter<Entry>(this, android.R.layout.simple_list_item_2, android.R.id.text1) {
            override fun getView(position: Int, convertView: View?, parent: ViewGroup): View {
                val row = convertView
                    ?: layoutInflater.inflate(android.R.layout.simple_list_item_2, parent, false)
                val entry = getItem(position)!!
                row.findViewById<TextView>(android.R.id.text1).text = entry.title
                row.findViewById<TextView>(android.R.id.text2).text =
                    listOfNotNull(entry.username.ifEmpty { null }, entry.host).joinToString(" · ")
                return row
            }
        }
        val search = EditText(this).apply {
            hint = getString(R.string.credential_search)
            isSingleLine = true
        }
        fun filter() {
            val query = search.text.toString().trim().lowercase()
            visible = if (query.isEmpty()) all else all.filter {
                it.title.lowercase().contains(query) || it.username.lowercase().contains(query) ||
                    it.host?.contains(query) == true
            }
            adapter.clear()
            adapter.addAll(visible)
        }
        search.addTextChangedListener(object : TextWatcher {
            override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) {}
            override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) = filter()
            override fun afterTextChanged(s: Editable?) {}
        })
        val list = ListView(this).apply {
            this.adapter = adapter
            setOnItemClickListener { _, _, position, _ -> visible.getOrNull(position)?.let(onPick) }
        }
        val column = column(title)
        column.addView(search)
        column.addView(list, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(320)))
        show(column)
        return { entries ->
            all = entries
            filter()
        }
    }

    companion object {
        private const val REQUEST_CONFIRM = 4101
    }
}
