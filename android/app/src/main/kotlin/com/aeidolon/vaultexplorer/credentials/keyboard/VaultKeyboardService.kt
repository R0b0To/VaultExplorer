package com.aeidolon.vaultexplorer.credentials.keyboard

import android.content.res.Configuration
import android.graphics.Color
import android.inputmethodservice.InputMethodService
import android.os.Build
import android.os.Looper
import android.os.Handler
import android.os.Bundle
import android.util.Size
import android.view.ContextThemeWrapper
import android.view.Gravity
import android.view.KeyEvent
import android.view.MotionEvent
import android.view.HapticFeedbackConstants
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InlineSuggestionsRequest
import android.view.inputmethod.InlineSuggestionsResponse
import android.view.inputmethod.InputMethodManager
import android.widget.Button
import android.widget.FrameLayout
import android.widget.HorizontalScrollView
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.inline.InlinePresentationSpec
import androidx.autofill.inline.UiVersions
import androidx.autofill.inline.v1.InlineSuggestionUi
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
    private var inlineSuggestionsRow: LinearLayout? = null
    private var inlineGeneration = 0
    private var enterKeys = emptyList<Button>()
    private var letterPad: LetterPad? = null
    private var fieldKeys: View? = null
    private var lettersKey: Button? = null
    private var lettersForSearch = false
    private var forgetKey: Button? = null

    private val handler = Handler(Looper.getMainLooper())
    private var repeats = 0

    // Held backspace: characters first, then whole words.
    private val repeatDelete = object : Runnable {
        override fun run() {
            val words = repeats++ >= WORD_AFTER_REPEATS
            delete(words)
            handler.postDelayed(this, if (words) 150L else 50L)
        }
    }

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
        fun key(
            label: String,
            description: String,
            weight: Float,
            onHold: (() -> Unit)? = null,
            onClick: () -> Unit,
        ) = Button(context).apply {
            text = label
            contentDescription = description
            isAllCaps = false
            setOnClickListener {
                tick(it)
                onClick()
            }
            if (onHold != null) {
                setOnLongClickListener {
                    onHold()
                    true
                }
            }
            layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, weight)
        }

        val header = TextView(context).apply {
            setPadding(32, 20, 32, 8)
            isSingleLine = true
        }
        val suggestions = row().apply {
            gravity = Gravity.CENTER_VERTICAL
            visibility = View.GONE
        }
        val suggestionsScroll = HorizontalScrollView(context).apply {
            isHorizontalScrollBarEnabled = false
            overScrollMode = View.OVER_SCROLL_NEVER
            addView(
                suggestions,
                FrameLayout.LayoutParams(
                    ViewGroup.LayoutParams.WRAP_CONTENT,
                    ViewGroup.LayoutParams.WRAP_CONTENT,
                ),
            )
        }
        val fields = row()
        val scroll = HorizontalScrollView(context).apply { addView(fields) }
        fun performEnter() {
            if (!sendDefaultEditorAction(true)) sendDownUpKeyEvents(KeyEvent.KEYCODE_ENTER)
        }
        fun backspaceKey() = key("⌫", strings.getString(R.string.keyboard_delete), 1f) { delete(false) }.apply {
            // The touch listener handles fingers; the click listener stays for accessibility services.
            setOnTouchListener { view, event ->
                when (event.actionMasked) {
                    MotionEvent.ACTION_DOWN -> {
                        view.isPressed = true
                        tick(view)
                        startDelete()
                    }
                    MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                        view.isPressed = false
                        stopRepeat()
                    }
                }
                true
            }
        }
        val enter = key("⏎", strings.getString(R.string.keyboard_enter), 1f) { performEnter() }
        val backspace = backspaceKey()
        val landscape = resources.configuration.orientation == Configuration.ORIENTATION_LANDSCAPE
        val pad = LetterPad(
            context, strings, this, night, dp(if (landscape) 36 else 48),
            onClose = { showLetters(false) },
            onDeleteDown = ::startDelete,
            onDeleteUp = ::stopRepeat,
            onEnter = ::performEnter,
        )
        val abc = key("ABC", "ABC", 1f) { showLetters(true) }.apply {
            contentDescription = null
            setPadding(0, paddingTop, 0, paddingBottom)
        }
        val keys = row().apply {
            addView(key("⌨", strings.getString(R.string.keyboard_switch), 1f, ::showPicker) { switchAway() })
            addView(abc)
            val chooseLabel = strings.getString(R.string.credential_choose_item)
            addView(key(chooseLabel, chooseLabel, 2.5f) { choose() })
            addView(backspace)
            addView(enter)
        }
        val forget = key("✕", strings.getString(android.R.string.cancel), 0f) {
            KeyboardSelection.clear()
            refresh()
        }.apply {
            layoutParams = LinearLayout.LayoutParams(dp(48), dp(40))
            visibility = View.GONE
        }
        val headerRow = row().apply {
            gravity = Gravity.CENTER_VERTICAL
            addView(header, LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f))
            addView(forget)
        }
        enterKeys = listOf(enter, pad.enterKey)
        letterPad = pad
        fieldKeys = keys
        lettersKey = abc
        forgetKey = forget
        title = header
        fieldRow = fields
        inlineSuggestionsRow = suggestions
        return LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT,
            )
            // Let the IME window fit this whole input view around its system
            // controls, as well as reserving a little breathing room below keys.
            fitsSystemWindows = true
            val density = resources.displayMetrics.density
            setPadding(0, (4 * density).toInt(), 0, (8 * density).toInt())
            setBackgroundColor(if (night) Color.rgb(28, 28, 30) else Color.rgb(236, 237, 240))
            addView(headerRow)
            addView(suggestionsScroll)
            addView(scroll)
            addView(keys)
            addView(pad.view)
        }
    }

    override fun onCreateInlineSuggestionsRequest(uiExtras: Bundle): InlineSuggestionsRequest {
        val style = UiVersions.newStylesBuilder()
            .addStyle(InlineSuggestionUi.newStyleBuilder().build())
            .build()
        val spec = InlinePresentationSpec.Builder(
            Size(dp(48), dp(40)),
            Size(dp(256), dp(48)),
        ).setStyle(style).build()
        return InlineSuggestionsRequest.Builder(listOf(spec))
            .setMaxSuggestionCount(MAX_INLINE_SUGGESTIONS)
            .build()
    }

    override fun onInlineSuggestionsResponse(response: InlineSuggestionsResponse): Boolean {
        val row = inlineSuggestionsRow ?: return false
        val suggestions = response.inlineSuggestions
        val generation = ++inlineGeneration
        row.removeAllViews()
        if (suggestions.isEmpty()) {
            row.visibility = View.GONE
            return true
        }

        row.visibility = View.VISIBLE
        val inflated = arrayOfNulls<View>(suggestions.size)
        suggestions.forEachIndexed { index, suggestion ->
            suggestion.inflate(
                this,
                Size(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT),
                mainExecutor,
            ) { view ->
                if (generation != inlineGeneration || inlineSuggestionsRow !== row) return@inflate
                inflated[index] = view
                // Inflation is asynchronous; add only the ready prefix so the
                // suggestions stay in the order supplied by Autofill.
                row.removeAllViews()
                for (inlineView in inflated) {
                    if (inlineView == null) break
                    val original = inlineView.layoutParams
                    val params = LinearLayout.LayoutParams(original.width, original.height).apply {
                        marginEnd = dp(4)
                    }
                    row.addView(inlineView, params)
                }
            }
        }
        return true
    }

    override fun onFinishInputView(finishingInput: Boolean) {
        letterPad?.cancel()
        stopRepeat()
        clearInlineSuggestions()
        super.onFinishInputView(finishingInput)
    }

    private fun clearInlineSuggestions() {
        inlineGeneration++
        inlineSuggestionsRow?.apply {
            removeAllViews()
            visibility = View.GONE
        }
    }

    private fun dp(value: Int): Int = (value * resources.displayMetrics.density + 0.5f).toInt()

    override fun onStartInputView(info: EditorInfo?, restarting: Boolean) {
        super.onStartInputView(info, restarting)
        clearInlineSuggestions()
        showEnterAction(info?.imeOptions ?: 0)
        showLettersFor(info)
        refresh()
    }

    private fun showLettersFor(info: EditorInfo?) {
        val enabled = CredentialSettings.keyboardLetters(this)
        lettersKey?.visibility = if (enabled) View.VISIBLE else View.GONE
        // The item list's search box has nothing to fill, so it opens on letters.
        val search = enabled && info?.privateImeOptions == LetterPad.SEARCH_FIELD
        if (!enabled || search || lettersForSearch) showLetters(search)
        lettersForSearch = search
        // The pad may already be open from the previous field.
        letterPad?.start(info)
    }

    private fun showLetters(show: Boolean) {
        val pad = letterPad ?: return
        stopRepeat()
        if (!show) pad.reset()
        pad.view.visibility = if (show) View.VISIBLE else View.GONE
        fieldKeys?.visibility = if (show) View.GONE else View.VISIBLE
        if (show) pad.start(currentInputEditorInfo)
    }

    override fun onUpdateSelection(
        oldSelStart: Int,
        oldSelEnd: Int,
        newSelStart: Int,
        newSelEnd: Int,
        candidatesStart: Int,
        candidatesEnd: Int,
    ) {
        super.onUpdateSelection(oldSelStart, oldSelEnd, newSelStart, newSelEnd, candidatesStart, candidatesEnd)
        letterPad?.updateShift()
    }

    override fun onWindowHidden() {
        showLetters(false)
        lettersForSearch = false
        super.onWindowHidden()
    }

    private fun showEnterAction(options: Int) {
        val action = if (options and EditorInfo.IME_FLAG_NO_ENTER_ACTION != 0) {
            EditorInfo.IME_ACTION_NONE
        } else {
            options and EditorInfo.IME_MASK_ACTION
        }
        val icon = when (action) {
            EditorInfo.IME_ACTION_GO, EditorInfo.IME_ACTION_SEND -> "➤"
            EditorInfo.IME_ACTION_SEARCH -> "🔍"
            EditorInfo.IME_ACTION_NEXT -> "↦"
            EditorInfo.IME_ACTION_DONE -> "✓"
            else -> "⏎"
        }
        enterKeys.forEach { it.text = icon }
    }

    private fun tick(view: View) {
        view.performHapticFeedback(HapticFeedbackConstants.KEYBOARD_TAP)
    }

    private fun startDelete() {
        stopRepeat()
        delete(false)
        handler.postDelayed(repeatDelete, REPEAT_DELAY_MILLIS)
    }

    private fun stopRepeat() {
        handler.removeCallbacks(repeatDelete)
        repeats = 0
    }

    private fun delete(word: Boolean) {
        val connection = currentInputConnection ?: return
        val before = if (word) connection.getTextBeforeCursor(64, 0) else null
        if (before.isNullOrEmpty()) {
            sendDownUpKeyEvents(KeyEvent.KEYCODE_DEL)
            return
        }
        val start = before.trimEnd().indexOfLast { it.isWhitespace() } + 1
        connection.deleteSurroundingText(before.length - start, 0)
    }

    private fun refresh() {
        val header = title ?: return
        val row = fieldRow ?: return
        row.removeAllViews()
        forgetKey?.visibility = View.GONE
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
            forgetKey?.visibility = View.VISIBLE
            row.removeAllViews()
            for ((key, label) in labels(item)) {
                row.addView(Button(row.context).apply {
                    text = label
                    isAllCaps = false
                    setOnClickListener {
                        tick(it)
                        type(selection, key)
                    }
                    // Hold: type, then move on to the next field.
                    setOnLongClickListener {
                        type(selection, key, thenTab = true)
                        true
                    }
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
    private fun type(selection: KeyboardSelection.Ref, key: String, thenTab: Boolean = false) {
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
                if (thenTab) sendDownUpKeyEvents(KeyEvent.KEYCODE_TAB)
            }
        }
    }

    private fun choose() {
        startActivity(CredentialPickerActivity.selectIntent(this, currentInputEditorInfo?.packageName))
    }

    private fun switchAway() {
        if (Build.VERSION.SDK_INT >= 28 && switchToPreviousInputMethod()) return
        showPicker()
    }

    private fun showPicker() {
        getSystemService(InputMethodManager::class.java)?.showInputMethodPicker()
    }

    private companion object {
        const val MAX_INLINE_SUGGESTIONS = 5
        const val REPEAT_DELAY_MILLIS = 400L
        const val WORD_AFTER_REPEATS = 25
    }
}
