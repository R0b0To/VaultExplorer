package com.aeidolon.vaultexplorer.credentials.keyboard

import android.content.Context
import android.view.View
import android.widget.Button
import android.widget.LinearLayout
import com.aeidolon.vaultexplorer.R

/**
 * Optional QWERTY and symbol pad, off unless turned on in settings. It commits
 * exactly what is tapped: no suggestions, no learning, nothing stored.
 */
class LetterPad(
    context: Context,
    strings: Context,
    private val keyHeight: Int,
    private val newKey: (String, String, Float, (() -> Unit)?, () -> Unit) -> Button,
    private val onText: (String) -> Unit,
    onClose: () -> Unit,
    backspace: Button,
    enter: Button,
) {
    private enum class Shift { OFF, ONCE, LOCKED }

    private var shift = Shift.OFF
    private var symbols = false

    private val characters = List(3) { List(10) { characterKey() } }
    private val shiftKey = sized(
        newKey("⇧", strings.getString(R.string.keyboard_shift), 1f, { setShift(Shift.LOCKED) }) {
            setShift(if (shift == Shift.OFF) Shift.ONCE else Shift.OFF)
        },
        1.5f,
    )
    private val modeKey: Button = sized(
        newKey("?123", "?123", 1f, null) {
            symbols = !symbols
            shift = Shift.OFF
            render()
        },
        1.5f,
    ).apply { contentDescription = null }

    val view = LinearLayout(context).apply {
        orientation = LinearLayout.VERTICAL
        visibility = View.GONE
        fun row(keys: List<View>) = addView(LinearLayout(context).apply { keys.forEach { addView(it) } })
        row(characters[0])
        row(characters[1])
        row(listOf(shiftKey) + characters[2] + sized(backspace, 1.5f))
        val space = strings.getString(R.string.keyboard_space)
        row(
            listOf(
                sized(newKey("🔑", strings.getString(R.string.keyboard_fields), 1f, null, onClose), 1.2f),
                modeKey,
                fixedKey(",", ",", 1f),
                fixedKey("␣", " ", 4f).apply { contentDescription = space },
                fixedKey(".", ".", 1f),
                sized(enter, 1.5f),
            ),
        )
    }

    init {
        render()
    }

    fun reset() {
        symbols = false
        setShift(Shift.OFF)
    }

    private fun sized(button: Button, weight: Float) = button.apply {
        setPadding(0, 0, 0, 0)
        minWidth = 0
        minimumWidth = 0
        minHeight = 0
        minimumHeight = 0
        layoutParams = LinearLayout.LayoutParams(0, keyHeight, weight)
    }

    private fun fixedKey(label: String, text: String, weight: Float) =
        sized(newKey(label, label, 1f, null) { type(text) }, weight).apply { contentDescription = null }

    private fun characterKey(): Button {
        lateinit var button: Button
        button = sized(newKey("", "", 1f, null) { type(button.text.toString()) }, 1f)
        button.contentDescription = null
        button.textSize = 18f
        return button
    }

    private fun type(text: String) {
        onText(text)
        if (shift == Shift.ONCE) setShift(Shift.OFF)
    }

    private fun setShift(value: Shift) {
        shift = value
        render()
    }

    private fun render() {
        val rows = when {
            !symbols -> if (shift == Shift.OFF) LETTERS else LETTERS.map { it.uppercase() }
            shift == Shift.OFF -> SYMBOLS
            else -> MORE_SYMBOLS
        }
        characters.forEachIndexed { row, keys ->
            keys.forEachIndexed { column, key ->
                val character = rows[row].getOrNull(column)
                key.text = character?.toString().orEmpty()
                key.visibility = if (character == null) View.GONE else View.VISIBLE
            }
        }
        shiftKey.text = when (shift) {
            Shift.OFF -> "⇧"
            Shift.ONCE -> "⬆"
            Shift.LOCKED -> "⇪"
        }
        modeKey.text = if (symbols) "ABC" else "?123"
    }

    companion object {
        /** `privateImeOptions` of the item list's search box. */
        const val SEARCH_FIELD = "com.aeidolon.vaultexplorer.search"

        private val LETTERS = listOf("qwertyuiop", "asdfghjkl", "zxcvbnm")
        private val SYMBOLS = listOf("1234567890", "@#\$_&-+()/", "*\"':;!?")
        private val MORE_SYMBOLS = listOf("~`|^=%{}[]", "<>\\€£¥§°•…", "«»¿¡±×÷")
    }
}
