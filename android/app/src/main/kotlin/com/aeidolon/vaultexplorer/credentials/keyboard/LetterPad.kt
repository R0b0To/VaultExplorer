package com.aeidolon.vaultexplorer.credentials.keyboard

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.InsetDrawable
import android.graphics.drawable.StateListDrawable
import android.inputmethodservice.InputMethodService
import android.os.SystemClock
import android.text.InputType
import android.view.HapticFeedbackConstants
import android.view.KeyEvent
import android.view.MotionEvent
import android.view.View
import android.view.inputmethod.EditorInfo
import android.widget.Button
import android.widget.LinearLayout
import com.aeidolon.vaultexplorer.R
import kotlin.math.abs

/**
 * Optional QWERTY and symbol pad, off unless turned on in settings. It commits
 * exactly what is tapped: no suggestions, no learning, nothing stored.
 *
 * The keys are plain buttons (so accessibility services can use them), but the
 * pad handles all finger input itself: no dead gaps between keys, correct
 * order when typing fast, long-press accents and cursor swipes on space.
 * There is deliberately no key preview, which would help shoulder surfing.
 */
class LetterPad(
    context: Context,
    strings: Context,
    private val service: InputMethodService,
    night: Boolean,
    keyHeight: Int,
    onClose: () -> Unit,
    private val onDeleteDown: () -> Unit,
    private val onDeleteUp: () -> Unit,
    onEnter: () -> Unit,
) {
    private enum class Shift { OFF, ONCE, LOCKED }

    private var shift = Shift.OFF
    private var symbols = false
    private var prose = false
    private var lastSpaceAt = 0L
    private var lastShiftAt = 0L

    private val density = context.resources.displayMetrics.density
    private fun dp(value: Int) = (value * density + 0.5f).toInt()

    private val textColor = if (night) Color.WHITE else Color.BLACK
    private val letterColor = if (night) Color.rgb(68, 68, 72) else Color.WHITE
    private val specialColor = if (night) Color.rgb(46, 46, 50) else Color.rgb(205, 208, 215)
    private val pressedColor = if (night) Color.rgb(108, 108, 116) else Color.rgb(160, 168, 184)

    private val area = KeyArea(context)
    val view: View get() = area

    private val numbers = "1234567890".map { digit ->
        charKey(context, (keyHeight * 0.85f).toInt()).apply { text = digit.toString() }
    }
    private val characters = List(3) { List(10) { charKey(context, keyHeight) } }
    private val spacers = List(2) {
        View(context).apply { layoutParams = LinearLayout.LayoutParams(0, keyHeight, 0.5f) }
    }

    private fun key(context: Context, height: Int, weight: Float, color: Int, label: String, onClick: () -> Unit) =
        Button(context).apply {
            text = label
            isAllCaps = false
            textSize = 16f
            setTextColor(textColor)
            background = skin(color)
            stateListAnimator = null
            setPadding(0, 0, 0, 0)
            minWidth = 0
            minimumWidth = 0
            minHeight = 0
            minimumHeight = 0
            layoutParams = LinearLayout.LayoutParams(0, height, weight)
            setOnClickListener { onClick() }
        }

    private fun charKey(context: Context, height: Int): Button {
        lateinit var button: Button
        button = key(context, height, 1f, letterColor, "") { type(button.text.toString()) }
        button.textSize = 21f
        return button
    }

    private fun skin(color: Int): InsetDrawable {
        fun shape(fill: Int) = GradientDrawable().apply {
            setColor(fill)
            cornerRadius = dp(6).toFloat()
        }
        val states = StateListDrawable().apply {
            addState(intArrayOf(android.R.attr.state_pressed), shape(pressedColor))
            addState(intArrayOf(), shape(color))
        }
        return InsetDrawable(states, dp(2), dp(4), dp(2), dp(4))
    }

    private val shiftKey = key(context, keyHeight, 1.5f, specialColor, "⇧") { tapShift() }.apply {
        contentDescription = strings.getString(R.string.keyboard_shift)
        setOnLongClickListener {
            setShift(Shift.LOCKED)
            true
        }
    }
    private val deleteKey = key(context, keyHeight, 1.5f, specialColor, "⌫") {
        // Only reached through accessibility services; fingers go through KeyArea.
        onDeleteDown()
        onDeleteUp()
    }.apply { contentDescription = strings.getString(R.string.keyboard_delete) }
    private val modeKey: Button = key(context, keyHeight, 1.5f, specialColor, "?123") {
        symbols = !symbols
        shift = Shift.OFF
        render()
        updateShift()
    }
    private val fieldsKey = key(context, keyHeight, 1f, specialColor, "🔑", onClose).apply {
        contentDescription = strings.getString(R.string.keyboard_fields)
    }
    private val commaKey = charKey(context, keyHeight)
    private val spaceKey = key(context, keyHeight, 4f, letterColor, "␣") { space() }.apply {
        contentDescription = strings.getString(R.string.keyboard_space)
    }
    private val periodKey = charKey(context, keyHeight).apply { text = "." }
    val enterKey: Button = key(context, keyHeight, 1.5f, specialColor, "⏎", onEnter).apply {
        contentDescription = strings.getString(R.string.keyboard_enter)
    }

    init {
        fun row(keys: List<View>) = area.addView(LinearLayout(context).apply { keys.forEach { addView(it) } })
        row(numbers)
        row(characters[0])
        row(listOf(spacers[0]) + characters[1] + spacers[1])
        row(listOf(shiftKey) + characters[2] + deleteKey)
        row(listOf(modeKey, fieldsKey, commaKey, spaceKey, periodKey, enterKey))
        area.visibility = View.GONE
        render()
    }

    /** Adapts the pad to the field being typed into. */
    fun start(info: EditorInfo?) {
        val type = info?.inputType ?: 0
        val isText = type and InputType.TYPE_MASK_CLASS == InputType.TYPE_CLASS_TEXT
        val variation = if (isText) type and InputType.TYPE_MASK_VARIATION else 0
        val email = variation == InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS ||
            variation == InputType.TYPE_TEXT_VARIATION_WEB_EMAIL_ADDRESS
        val uri = variation == InputType.TYPE_TEXT_VARIATION_URI
        val password = variation == InputType.TYPE_TEXT_VARIATION_PASSWORD ||
            variation == InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD ||
            variation == InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD
        prose = isText && !email && !uri && !password
        commaKey.text = if (email) "@" else if (uri) "/" else ","
        lastSpaceAt = 0L
        // A capital left over from the last field must not leak into a password.
        setShift(Shift.OFF)
        updateShift()
    }

    /** Auto-capitalization, only for fields that ask for it. */
    fun updateShift() {
        if (area.visibility != View.VISIBLE || symbols || shift == Shift.LOCKED) return
        val type = service.currentInputEditorInfo?.inputType ?: return
        // Most fields, passwords included, ask for none: skip the call into the app.
        if (type and CAPS_FLAGS == 0) return
        val caps = service.currentInputConnection?.getCursorCapsMode(type) ?: 0
        val next = if (caps != 0) Shift.ONCE else Shift.OFF
        if (next != shift) setShift(next)
    }

    fun reset() {
        cancel()
        symbols = false
        shift = Shift.OFF
        render()
    }

    fun cancel() = area.cancel()

    private fun type(text: String) {
        service.currentInputConnection?.commitText(text, 1)
        lastSpaceAt = 0L
        if (shift == Shift.ONCE) setShift(Shift.OFF)
    }

    /** A quick second space turns into ". " in ordinary text. */
    private fun space() {
        val now = SystemClock.uptimeMillis()
        if (prose && lastSpaceAt != 0L && now - lastSpaceAt < DOUBLE_SPACE_MILLIS) {
            val connection = service.currentInputConnection
            val before = connection?.getTextBeforeCursor(2, 0)
            if (before != null && before.length == 2 && before[1] == ' ' && before[0].isLetterOrDigit()) {
                connection.deleteSurroundingText(1, 0)
                type(". ")
                return
            }
        }
        type(" ")
        lastSpaceAt = now
    }

    private fun moveCursor(left: Boolean) {
        val connection = service.currentInputConnection ?: return
        // Past either end, an arrow key would move focus out of the field.
        val next = if (left) connection.getTextBeforeCursor(1, 0) else connection.getTextAfterCursor(1, 0)
        if (next.isNullOrEmpty()) return
        service.sendDownUpKeyEvents(if (left) KeyEvent.KEYCODE_DPAD_LEFT else KeyEvent.KEYCODE_DPAD_RIGHT)
        lastSpaceAt = 0L
    }

    /** Tap for one capital, double tap for caps lock. */
    private fun tapShift() {
        val now = SystemClock.uptimeMillis()
        val double = now - lastShiftAt < DOUBLE_TAP_MILLIS
        lastShiftAt = now
        setShift(
            when {
                double -> Shift.LOCKED
                shift == Shift.OFF -> Shift.ONCE
                else -> Shift.OFF
            },
        )
    }

    private fun setShift(value: Shift) {
        if (shift == value) return
        shift = value
        render()
    }

    private fun alternatives(key: Button): String? {
        if (key === commaKey && key.text.toString() != ",") return ","
        val typed = key.text.singleOrNull() ?: return null
        val found = ALTERNATIVES[typed.lowercaseChar()] ?: return null
        return if (typed.isUpperCase()) String(CharArray(found.length) { found[it].uppercaseChar() }) else found
    }

    private fun render() {
        val rows = when {
            !symbols -> if (shift == Shift.OFF) LETTERS else UPPERCASE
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
        // The nine-letter home row sits half a key in, as on a physical keyboard.
        spacers.forEach { it.visibility = if (symbols) View.GONE else View.VISIBLE }
        shiftKey.text = when {
            symbols -> if (shift == Shift.OFF) "=\\<" else "?123"
            shift == Shift.OFF -> "⇧"
            shift == Shift.ONCE -> "⬆"
            else -> "⇪"
        }
        modeKey.text = if (symbols) "ABC" else "?123"
    }

    /** Takes every touch on the pad and gives it to the nearest key. */
    private inner class KeyArea(context: Context) : LinearLayout(context) {
        private var pointer = -1
        private var pressed: Button? = null
        private var startX = 0f
        private var consumed = false

        private var popup: String? = null
        private var selected = 0
        private var popupMoved = false
        private var popupLeft = 0f
        private var popupTop = 0f
        private var cell = 0f
        private val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            textAlign = Paint.Align.CENTER
            textSize = 22f * density
        }

        private val longPress = Runnable {
            val key = pressed ?: return@Runnable
            if (key === shiftKey) {
                setShift(Shift.LOCKED)
                consumed = true
            } else {
                val choices = alternatives(key) ?: return@Runnable
                val row = key.parent as View
                cell = width / 10f
                popupLeft = minOf((row.left + key.left).toFloat(), width - choices.length * cell).coerceAtLeast(0f)
                popupTop = (row.top + key.top - key.height).toFloat().coerceAtLeast(0f)
                popup = choices
                selected = 0
                popupMoved = false
                invalidate()
            }
            key.performHapticFeedback(HapticFeedbackConstants.LONG_PRESS)
        }

        init {
            orientation = VERTICAL
        }

        override fun onInterceptTouchEvent(event: MotionEvent) = true

        override fun onTouchEvent(event: MotionEvent): Boolean {
            val index = event.actionIndex
            when (event.actionMasked) {
                MotionEvent.ACTION_DOWN, MotionEvent.ACTION_POINTER_DOWN -> {
                    // A second finger commits the first key, so fast typing keeps its order.
                    release()
                    pointer = event.getPointerId(index)
                    press(event.getX(index), event.getY(index))
                }
                MotionEvent.ACTION_MOVE -> {
                    val moving = event.findPointerIndex(pointer)
                    if (moving >= 0) move(event.getX(moving), event.getY(moving))
                }
                MotionEvent.ACTION_UP, MotionEvent.ACTION_POINTER_UP ->
                    if (event.getPointerId(index) == pointer) release()
                MotionEvent.ACTION_CANCEL -> cancel()
            }
            return true
        }

        private fun keyAt(x: Float, y: Float): Button? {
            var row: LinearLayout? = null
            for (i in 0 until childCount) {
                row = getChildAt(i) as LinearLayout
                if (y < row.bottom) break
            }
            if (row == null) return null
            var best: Button? = null
            var distance = Float.MAX_VALUE
            for (i in 0 until row.childCount) {
                val key = row.getChildAt(i) as? Button ?: continue
                if (key.visibility != View.VISIBLE) continue
                val left = row.left + key.left
                val d = if (x < left) left - x else maxOf(0f, x - (left + key.width))
                if (d < distance) {
                    best = key
                    distance = d
                }
            }
            return best
        }

        private fun press(x: Float, y: Float) {
            val key = keyAt(x, y) ?: return
            pressed = key
            startX = x
            consumed = false
            key.isPressed = true
            key.performHapticFeedback(HapticFeedbackConstants.KEYBOARD_TAP)
            if (key === deleteKey) {
                lastSpaceAt = 0L
                onDeleteDown()
            } else {
                postDelayed(longPress, LONG_PRESS_MILLIS)
            }
        }

        private fun move(x: Float, y: Float) {
            val key = pressed ?: return
            val choices = popup
            if (choices != null) {
                // The first choice stays selected until the finger really moves.
                if (!popupMoved && abs(x - startX) < dp(10)) return
                popupMoved = true
                val next = ((x - popupLeft) / cell).toInt().coerceIn(0, choices.length - 1)
                if (next != selected) {
                    selected = next
                    invalidate()
                }
            } else if (key === spaceKey) {
                val step = dp(if (consumed) 10 else 18).toFloat()
                if (abs(x - startX) >= step) {
                    removeCallbacks(longPress)
                    consumed = true
                    moveCursor(x < startX)
                    startX = x
                }
            } else if (isCharacter(key)) {
                // Sliding onto a neighbouring character corrects the tap.
                val next = keyAt(x, y) ?: return
                if (next !== key && isCharacter(next)) {
                    removeCallbacks(longPress)
                    key.isPressed = false
                    next.isPressed = true
                    pressed = next
                    startX = x
                    postDelayed(longPress, LONG_PRESS_MILLIS)
                }
            }
        }

        private fun isCharacter(key: Button) =
            key === commaKey || key === periodKey || key in numbers || characters.any { key in it }

        private fun release() {
            val key = pressed ?: return
            val choice = popup?.get(selected)
            val handled = consumed
            cancel()
            when {
                key === deleteKey -> Unit
                choice != null -> type(choice.toString())
                !handled -> key.performClick()
            }
        }

        /** Lets go of the current key without typing it. */
        fun cancel() {
            removeCallbacks(longPress)
            val key = pressed ?: return
            pressed = null
            key.isPressed = false
            if (key === deleteKey) onDeleteUp()
            if (popup != null) {
                popup = null
                invalidate()
            }
        }

        override fun dispatchDraw(canvas: Canvas) {
            super.dispatchDraw(canvas)
            val choices = popup ?: return
            val height = pressed?.height?.toFloat() ?: return
            val radius = dp(6).toFloat()
            paint.color = specialColor
            canvas.drawRoundRect(
                popupLeft, popupTop, popupLeft + choices.length * cell, popupTop + height, radius, radius, paint,
            )
            val selectedLeft = popupLeft + selected * cell
            paint.color = pressedColor
            canvas.drawRoundRect(selectedLeft, popupTop, selectedLeft + cell, popupTop + height, radius, radius, paint)
            paint.color = textColor
            val baseline = popupTop + height / 2 - (paint.ascent() + paint.descent()) / 2
            for (i in choices.indices) {
                canvas.drawText(choices, i, i + 1, popupLeft + (i + 0.5f) * cell, baseline, paint)
            }
        }
    }

    companion object {
        /** `privateImeOptions` of the item list's search box. */
        const val SEARCH_FIELD = "com.aeidolon.vaultexplorer.search"

        private const val LONG_PRESS_MILLIS = 300L
        private const val DOUBLE_TAP_MILLIS = 300L
        private const val DOUBLE_SPACE_MILLIS = 1100L
        private const val CAPS_FLAGS = InputType.TYPE_TEXT_FLAG_CAP_CHARACTERS or
            InputType.TYPE_TEXT_FLAG_CAP_WORDS or InputType.TYPE_TEXT_FLAG_CAP_SENTENCES

        private val LETTERS = listOf("qwertyuiop", "asdfghjkl", "zxcvbnm")
        private val UPPERCASE = LETTERS.map { it.uppercase() }
        private val SYMBOLS = listOf("@#\$_&-+()/", "=%{}[]<>\\|", "*\"':;!?")
        private val MORE_SYMBOLS = listOf("~`^€£¥§°•…", "«»¿¡±×÷¢©®", "–—„“”’·")

        private val ALTERNATIVES = mapOf(
            'a' to "àáâäãåæ",
            'c' to "ç",
            'e' to "èéêëę",
            'i' to "ìíîï",
            'n' to "ñ",
            'o' to "òóôöõøœ",
            's' to "ßśš",
            'u' to "ùúûü",
            'y' to "ýÿ",
            'z' to "žż",
            '.' to "?!,'\"-:;@_",
        )
    }
}
