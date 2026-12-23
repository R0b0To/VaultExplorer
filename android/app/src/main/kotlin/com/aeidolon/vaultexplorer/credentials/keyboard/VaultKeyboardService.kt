package com.aeidolon.vaultexplorer.credentials.keyboard

import android.content.res.Configuration
import android.graphics.Color
import android.inputmethodservice.InputMethodService
import android.os.Build
import android.view.ContextThemeWrapper
import android.view.KeyEvent
import android.view.View
import android.view.ViewGroup
import android.view.WindowInsets
import android.view.WindowManager
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputMethodManager
import android.widget.Button
import android.widget.HorizontalScrollView
import android.widget.LinearLayout
import android.widget.TextView
import com.aeidolon.vaultexplorer.R
import com.aeidolon.vaultexplorer.credentials.CredentialPickerActivity
import com.aeidolon.vaultexplorer.credentials.CredentialRepository
import com.aeidolon.vaultexplorer.credentials.CredentialSettings
import com.aeidolon.vaultexplorer.credentials.core.Item
import com.aeidolon.vaultexplorer.credentials.core.ItemKind
import com.aeidolon.vaultexplorer.credentials.core.Keys
import com.aeidolon.vaultexplorer.credentials.core.OtpCode
import com.aeidolon.vaultexplorer.util.NotificationLocale

/**
 * A field-typing keyboard: pick an item, then tap a field to type it. Nothing
 * goes through the clipboard, autofill support or not.
 */
class VaultKeyboardService : InputMethodService() {
    private var title: TextView? = null
    private var fieldRow: LinearLayout? = null

    private val strings get() = NotificationLocale.wrap(this)

    // A full-screen landscape editor would echo what is typed; the keys are small enough without it.
    override fun onEvaluateFullscreenMode() = false

    override fun onCreateInputView(): View {
        window?.window?.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        val night = resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK == Configuration.UI_MODE_NIGHT_YES
        val context = ContextThemeWrapper(
            this,
            if (night) android.R.style.Theme_DeviceDefault else android.R.style.Theme_DeviceDefault_Light,
        )

        fun row() = LinearLayout(context).apply { orientation = LinearLayout.HORIZONTAL }
        fun key(label: String, description: String, weight: Float, onClick: () -> Unit) = Button(context).apply {
            text = label
            contentDescription = description
            isAllCaps = false
            setOnClickListener { onClick() }
            layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, weight)
        }

        val header = TextView(context).apply {
            setPadding(32, 20, 32, 8)
            isSingleLine = true
        }
        val fields = row()
        val scroll = HorizontalScrollView(context).apply { addView(fields) }
        val keys = row().apply {
            addView(key("⌨", strings.getString(R.string.keyboard_switch), 1f) { switchAway() })
            addView(key(strings.getString(R.string.credential_choose_item), "", 2.5f) { choose() })
            addView(key("⇥", strings.getString(R.string.keyboard_tab), 1f) { sendDownUpKeyEvents(KeyEvent.KEYCODE_TAB) })
            addView(key("⌫", strings.getString(R.string.keyboard_delete), 1f) { sendDownUpKeyEvents(KeyEvent.KEYCODE_DEL) })
            addView(key("⏎", strings.getString(R.string.keyboard_enter), 1f) { sendDownUpKeyEvents(KeyEvent.KEYCODE_ENTER) })
        }
        title = header
        fieldRow = fields
        return LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(if (night) Color.rgb(28, 28, 30) else Color.rgb(236, 237, 240))
            addView(header)
            addView(scroll)
            addView(keys)
            // Keep the keys above the navigation bar on edge-to-edge releases.
            setOnApplyWindowInsetsListener { view, insets ->
                if (Build.VERSION.SDK_INT >= 30) {
                    view.setPadding(0, 0, 0, insets.getInsets(WindowInsets.Type.navigationBars()).bottom)
                }
                insets
            }
        }
    }

    override fun onStartInputView(info: EditorInfo?, restarting: Boolean) {
        super.onStartInputView(info, restarting)
        refresh()
    }

    private fun refresh() {
        val header = title ?: return
        val row = fieldRow ?: return
        row.removeAllViews()
        val selection = if (CredentialSettings.blocked(this)) null else KeyboardSelection.current()
        if (selection == null) {
            header.text = strings.getString(
                if (CredentialRepository.isUnlocked()) R.string.keyboard_no_item else R.string.credential_locked_title,
            )
            return
        }
        header.text = ""
        CredentialRepository.load({ CredentialRepository.store.load(selection.vaultId, selection.path) }) { item ->
            if (item == null || KeyboardSelection.current() !== selection) return@load
            header.text = item.title
            row.removeAllViews()
            for ((key, label) in labels(item)) {
                row.addView(Button(row.context).apply {
                    text = label
                    isAllCaps = false
                    setOnClickListener { type(selection, key) }
                })
            }
        }
    }

    /** The values this item offers, as (field key, button label). */
    private fun labels(item: Item): List<Pair<String, String>> {
        val names = when (item.kind) {
            ItemKind.LOGIN -> listOf(
                Keys.USERNAME to R.string.keyboard_username, Keys.PASSWORD to R.string.keyboard_password,
                Keys.TOTP to R.string.keyboard_code, Keys.URL to R.string.keyboard_url,
            )
            ItemKind.AUTHENTICATOR -> listOf("account" to R.string.keyboard_username, Keys.TOTP to R.string.keyboard_code)
            ItemKind.CARD -> listOf(
                "cardholder" to R.string.keyboard_name, "number" to R.string.keyboard_card_number,
                "expiry" to R.string.keyboard_expiry, "cvv" to R.string.keyboard_cvv, "pin" to R.string.keyboard_pin,
            )
            ItemKind.IDENTITY -> listOf(
                "full_name" to R.string.keyboard_name, "email" to R.string.keyboard_email,
                "phone" to R.string.keyboard_phone, "address" to R.string.keyboard_address,
                "dob" to R.string.keyboard_birth_date, "passport_no" to R.string.keyboard_passport,
                "national_id" to R.string.keyboard_national_id, "drivers_license" to R.string.keyboard_license,
            )
            ItemKind.BANK -> listOf(
                "account_holder" to R.string.keyboard_name, "account_number" to R.string.keyboard_account,
                "routing_number" to R.string.keyboard_routing, "iban" to R.string.keyboard_iban,
                "swift" to R.string.keyboard_swift, "pin" to R.string.keyboard_pin,
            )
            ItemKind.LICENSE -> listOf(
                "license_key" to R.string.keyboard_license_key, "registered_to" to R.string.keyboard_name,
                "email" to R.string.keyboard_email,
            )
            ItemKind.NOTE -> listOf("content" to R.string.keyboard_note)
        }
        return names.filter { item.field(it.first).isNotBlank() }.map { it.first to strings.getString(it.second) }
    }

    /** Reads the value at the moment of typing, so a locked vault types nothing. */
    private fun type(selection: KeyboardSelection.Ref, key: String) {
        if (KeyboardSelection.current() !== selection) {
            refresh()
            return
        }
        val editor = currentInputEditorInfo?.packageName
        CredentialRepository.load({
            val item = CredentialRepository.store.load(selection.vaultId, selection.path)
            if (key == Keys.TOTP) {
                item?.let { OtpCode.current(it.fields(), System.currentTimeMillis() / 1000) }
            } else {
                item?.field(key)
            }
        }) { value ->
            // The read is asynchronous: do not type into an app the user switched to meanwhile.
            if (!value.isNullOrEmpty() && currentInputEditorInfo?.packageName == editor) {
                currentInputConnection?.commitText(value, 1)
            }
        }
    }

    private fun choose() {
        startActivity(CredentialPickerActivity.selectIntent(this, currentInputEditorInfo?.packageName))
    }

    private fun switchAway() {
        if (Build.VERSION.SDK_INT >= 28 && switchToPreviousInputMethod()) return
        getSystemService(InputMethodManager::class.java)?.showInputMethodPicker()
    }
}
