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
import android.widget.HorizontalScrollView
import android.widget.LinearLayout
import android.widget.ListView
import android.widget.SectionIndexer
import android.widget.TextView
import com.aeidolon.vaultexplorer.R
import com.aeidolon.vaultexplorer.credentials.core.Entry
import com.aeidolon.vaultexplorer.credentials.core.ItemKind
import com.aeidolon.vaultexplorer.credentials.keyboard.LetterPad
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

    /**
     * A searchable list; returns a function that replaces its contents.
     * Items can also be narrowed by kind or recent use, and jumped to by
     * initial, so picking one needs no typing.
     */
    protected fun showEntries(title: String, onPick: (Entry) -> Unit): (List<Entry>) -> Unit {
        var all = emptyList<Entry>()
        var visible = emptyList<Entry>()
        var initials = emptyList<String>()
        var sections = emptyList<String>()
        var filterKey: Any? = null // null = all, RECENT, or an ItemKind
        val adapter = object : ArrayAdapter<Entry>(this, android.R.layout.simple_list_item_2, android.R.id.text1),
            SectionIndexer {
            override fun getView(position: Int, convertView: View?, parent: ViewGroup): View {
                val row = convertView
                    ?: layoutInflater.inflate(android.R.layout.simple_list_item_2, parent, false)
                val entry = getItem(position)!!
                row.findViewById<TextView>(android.R.id.text1).text = entry.title
                row.findViewById<TextView>(android.R.id.text2).text =
                    listOfNotNull(entry.username.ifEmpty { null }, entry.hosts.firstOrNull()).joinToString(" · ")
                return row
            }

            override fun getSections(): Array<Any> = sections.toTypedArray()

            override fun getPositionForSection(section: Int): Int =
                initials.indexOf(sections.getOrNull(section)).coerceAtLeast(0)

            override fun getSectionForPosition(position: Int): Int =
                sections.indexOf(initials.getOrNull(position)).coerceAtLeast(0)
        }
        val search = EditText(this).apply {
            hint = getString(R.string.credential_search)
            isSingleLine = true
            privateImeOptions = LetterPad.SEARCH_FIELD
        }
        val list = ListView(this).apply {
            this.adapter = adapter
            isFastScrollEnabled = true
            setOnItemClickListener { _, _, position, _ ->
                visible.getOrNull(position)?.let {
                    remember(it)
                    onPick(it)
                }
            }
        }
        val filters = LinearLayout(this)
        val jumps = LinearLayout(this)

        fun chip(row: LinearLayout, label: String, onClick: () -> Unit) = button(label, onClick).also {
            it.minWidth = dp(44)
            it.minimumWidth = dp(44)
            row.addView(it, ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT)
        }

        fun filter() {
            val terms = search.text.toString().lowercase().split(' ').filter { it.isNotEmpty() }
            val base = when (val key = filterKey) {
                null -> all
                RECENT -> recent.mapNotNull { id -> all.find { idOf(it) == id } }
                else -> all.filter { it.kind == key }
            }
            visible = base.filter { entry ->
                terms.all {
                    entry.title.lowercase().contains(it) || entry.username.lowercase().contains(it) ||
                        entry.hosts.any { host -> host.contains(it) }
                }
            }
            // Matches listed ahead of the alphabetical part share one "★" section.
            var sorted = visible.lastIndex
            while (sorted > 0 && visible[sorted - 1].title.lowercase() <= visible[sorted].title.lowercase()) sorted--
            initials = visible.mapIndexed { index, entry ->
                val first = entry.title.firstOrNull()
                when {
                    index < sorted -> "★"
                    first?.isLetter() == true -> first.uppercase()
                    else -> "#"
                }
            }
            sections = initials.distinct()

            adapter.setNotifyOnChange(false)
            adapter.clear()
            adapter.addAll(visible)
            adapter.notifyDataSetChanged()
            list.isFastScrollAlwaysVisible = visible.size > FAST_SCROLL_FROM

            jumps.removeAllViews()
            if (visible.size > FAST_SCROLL_FROM && sections.size > 1) {
                for (section in sections) {
                    chip(jumps, section) { list.setSelection(initials.indexOf(section)) }
                }
            }
        }

        fun showFilters() {
            filters.removeAllViews()
            val options = mutableListOf<Pair<Any?, String>>(null to "✱ ${all.size}")
            if (all.any { idOf(it) in recent }) options.add(RECENT to "🕘")
            val kinds = all.groupingBy { it.kind }.eachCount()
            if (kinds.size > 1) {
                for ((kind, count) in kinds.entries.sortedBy { it.key.ordinal }) {
                    options.add(kind to "${icon(kind)} $count")
                }
            }
            if (options.size == 1) return
            for ((key, label) in options) {
                val view = chip(filters, label) {
                    filterKey = key
                    showFilters()
                    filter()
                }
                view.alpha = if (key == filterKey) 1f else 0.5f
                view.isSelected = key == filterKey
            }
        }

        search.addTextChangedListener(object : TextWatcher {
            override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) {}
            override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) = filter()
            override fun afterTextChanged(s: Editable?) {}
        })
        fun scrolling(row: View) = HorizontalScrollView(this).apply {
            isHorizontalScrollBarEnabled = false
            addView(row)
        }
        val column = column(title)
        column.addView(search)
        column.addView(scrolling(filters))
        column.addView(scrolling(jumps))
        val height = minOf(dp(360), resources.displayMetrics.heightPixels * 2 / 5)
        column.addView(list, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, height))
        show(column)
        return { entries ->
            all = entries
            showFilters()
            filter()
        }
    }

    private fun idOf(entry: Entry) = entry.vaultId to entry.path

    private fun remember(entry: Entry) {
        recent.remove(idOf(entry))
        recent.add(0, idOf(entry))
        if (recent.size > MAX_RECENT) recent.removeAt(recent.lastIndex)
    }

    private fun icon(kind: ItemKind) = when (kind) {
        ItemKind.LOGIN -> "🔑"
        ItemKind.AUTHENTICATOR -> "⏱"
        ItemKind.CARD -> "💳"
        ItemKind.IDENTITY -> "🪪"
        ItemKind.BANK -> "🏦"
        ItemKind.LICENSE -> "📜"
        ItemKind.NOTE -> "📝"
    }

    companion object {
        private const val REQUEST_CONFIRM = 4101
        private const val FAST_SCROLL_FROM = 12
        private const val MAX_RECENT = 8
        private const val RECENT = "recent"

        // Memory only: which items were picked is never written to disk.
        private val recent = mutableListOf<Pair<String, String>>()
    }
}
