package com.aeidolon.vaultexplorer.credentials.core

/** What Android tells us about one view, without any Android types. */
data class FieldSignals(
    val autofillHints: List<String> = emptyList(),
    val htmlTag: String? = null,
    val htmlAttributes: Map<String, String> = emptyMap(),
    val inputType: Int = 0,
    val hint: String? = null,
    val idEntry: String? = null,
    val isTextInput: Boolean = true,
)

enum class FieldKind {
    USERNAME, PASSWORD, NEW_PASSWORD, OTP, EMAIL, PHONE, NAME, ADDRESS, BIRTH_DATE,
    CARD_NUMBER, CARD_EXPIRY, CARD_EXP_MONTH, CARD_EXP_YEAR, CARD_CVV, CARD_HOLDER,
    /** A plain text box that becomes the username if a password field follows it. */
    TEXT,
    NONE,
}

object FormClassifier {
    // android.text.InputType values, repeated here to keep this file JVM-testable.
    private const val CLASS_MASK = 0x0f
    private const val CLASS_TEXT = 1
    private const val CLASS_NUMBER = 2
    private const val VARIATION_MASK = 0xff0

    private val exactHints = mapOf(
        "username" to FieldKind.USERNAME, "newusername" to FieldKind.USERNAME, "newUsername".lowercase() to FieldKind.USERNAME,
        "password" to FieldKind.PASSWORD, "current-password" to FieldKind.PASSWORD,
        "new-password" to FieldKind.NEW_PASSWORD, "newpassword" to FieldKind.NEW_PASSWORD,
        "one-time-code" to FieldKind.OTP, "smsotpcode" to FieldKind.OTP, "2faappotpcode" to FieldKind.OTP,
        "email" to FieldKind.EMAIL, "emailaddress" to FieldKind.EMAIL,
        "tel" to FieldKind.PHONE, "phone" to FieldKind.PHONE, "phonenumber" to FieldKind.PHONE,
        "tel-national" to FieldKind.PHONE, "phonenational" to FieldKind.PHONE,
        "name" to FieldKind.NAME, "personname" to FieldKind.NAME,
        "street-address" to FieldKind.ADDRESS, "postaladdress" to FieldKind.ADDRESS,
        "streetaddress" to FieldKind.ADDRESS, "address-line1" to FieldKind.ADDRESS,
        "bday" to FieldKind.BIRTH_DATE, "birthdatefull" to FieldKind.BIRTH_DATE,
        "cc-number" to FieldKind.CARD_NUMBER, "creditcardnumber" to FieldKind.CARD_NUMBER,
        "cc-exp" to FieldKind.CARD_EXPIRY, "creditcardexpirationdate" to FieldKind.CARD_EXPIRY,
        "cc-exp-month" to FieldKind.CARD_EXP_MONTH, "creditcardexpirationmonth" to FieldKind.CARD_EXP_MONTH,
        "cc-exp-year" to FieldKind.CARD_EXP_YEAR, "creditcardexpirationyear" to FieldKind.CARD_EXP_YEAR,
        "cc-csc" to FieldKind.CARD_CVV, "creditcardsecuritycode" to FieldKind.CARD_CVV,
        "cc-name" to FieldKind.CARD_HOLDER,
    )

    // Order matters: the most specific words first.
    private val keywords: List<Pair<FieldKind, Regex>> = listOf(
        FieldKind.NONE to Regex("search|captcha|coupon|promo"),
        FieldKind.OTP to Regex("otp|totp|2fa|mfa|two.?factor|one.?time|verification.?code|auth.?code"),
        FieldKind.CARD_CVV to Regex("cvv|cvc|csc|security.?code"),
        FieldKind.CARD_NUMBER to Regex("card.?num|cc.?num|creditcard"),
        FieldKind.CARD_HOLDER to Regex("card.?holder|name.?on.?card"),
        FieldKind.CARD_EXPIRY to Regex("card.?exp|cc.?exp|expir"),
        FieldKind.NEW_PASSWORD to Regex("new.?pass|confirm.?pass|repeat.?pass"),
        FieldKind.PASSWORD to Regex("passw|passwd|pwd|kennwort|passwort|contrase|mot.?de.?passe|senha|parola|пароль|密码|密碼|パスワード|비밀번호"),
        FieldKind.EMAIL to Regex("e.?mail|courriel|correo"),
        FieldKind.USERNAME to Regex("user.?name|user.?id|login|userid|benutzer|usuario|utente|identifiant|identifier|account.?name|логин|账号|帐号"),
        FieldKind.PHONE to Regex("phone|mobile.?num|telefon"),
        FieldKind.ADDRESS to Regex("street|address.?line|postal.?address"),
        FieldKind.NAME to Regex("full.?name|your.?name"),
    )

    fun classify(s: FieldSignals): FieldKind {
        for (raw in s.autofillHints) {
            exactHints[raw.lowercase()]?.let { return it }
        }
        val attrs = s.htmlAttributes
        val isHtml = s.htmlTag != null
        if (isHtml) {
            if (!s.htmlTag.equals("input", true) && !s.htmlTag.equals("select", true)) return FieldKind.NONE
            val type = attrs["type"]?.lowercase()
            if (type in setOf("submit", "button", "checkbox", "radio", "hidden", "search", "file", "reset")) {
                return FieldKind.NONE
            }
            for (token in attrs["autocomplete"]?.lowercase()?.split(' ').orEmpty()) {
                exactHints[token]?.let { return it }
            }
        } else if (!s.isTextInput) {
            return FieldKind.NONE
        }

        val words = listOfNotNull(attrs["name"], attrs["id"], attrs["placeholder"], attrs["label"], s.idEntry, s.hint)
            .joinToString(" ").lowercase()
        val byWord = keywords.firstOrNull { it.second.containsMatchIn(words) }?.first
        if (byWord == FieldKind.NONE) return FieldKind.NONE

        if (isHtml) {
            when (attrs["type"]?.lowercase()) {
                "password" -> return when (byWord) {
                    FieldKind.NEW_PASSWORD, FieldKind.CARD_CVV, FieldKind.OTP -> byWord
                    else -> FieldKind.PASSWORD
                }
                "email" -> return FieldKind.EMAIL
                "tel" -> return byWord ?: FieldKind.PHONE
            }
        }

        val variation = s.inputType and VARIATION_MASK
        when (s.inputType and CLASS_MASK) {
            CLASS_TEXT -> when (variation) {
                0x80, 0xe0 -> return if (byWord == FieldKind.NEW_PASSWORD) byWord else FieldKind.PASSWORD
                0x20, 0xd0 -> return FieldKind.EMAIL
                0x70 -> return byWord ?: FieldKind.ADDRESS
                0x60 -> return byWord ?: FieldKind.NAME
                0x10, 0x30, 0x40, 0x50, 0xb0 -> return byWord ?: FieldKind.NONE
            }
            CLASS_NUMBER -> if (variation == 0x10) {
                return if (byWord == FieldKind.CARD_CVV || byWord == FieldKind.OTP) byWord else FieldKind.PASSWORD
            }
        }
        return byWord ?: if (s.isTextInput) FieldKind.TEXT else FieldKind.NONE
    }

    /**
     * Turns per-view guesses (in screen order) into the fields to fill: the
     * box just before a password is the username, and a lone email box counts
     * as one so two-step sign-ins work.
     */
    fun resolve(kinds: List<FieldKind>): Map<Int, FieldKind> {
        val out = LinkedHashMap<Int, FieldKind>()
        kinds.forEachIndexed { i, kind -> if (kind != FieldKind.NONE && kind != FieldKind.TEXT) out[i] = kind }
        val password = kinds.indexOfFirst { it == FieldKind.PASSWORD || it == FieldKind.NEW_PASSWORD }
        if (password >= 0 && FieldKind.USERNAME !in out.values) {
            val before = (password - 1 downTo 0).firstOrNull {
                kinds[it] == FieldKind.EMAIL || kinds[it] == FieldKind.TEXT || kinds[it] == FieldKind.PHONE
            }
            if (before != null) out[before] = FieldKind.USERNAME
        }
        return out
    }

    private val cardKinds = setOf(
        FieldKind.CARD_NUMBER, FieldKind.CARD_EXPIRY, FieldKind.CARD_EXP_MONTH,
        FieldKind.CARD_EXP_YEAR, FieldKind.CARD_CVV, FieldKind.CARD_HOLDER,
    )
    private val identityKinds = setOf(
        FieldKind.NAME, FieldKind.ADDRESS, FieldKind.PHONE, FieldKind.BIRTH_DATE, FieldKind.EMAIL,
    )

    /** Which item types can fill a form with these fields. */
    fun itemKinds(fields: Collection<FieldKind>): Set<ItemKind> {
        val out = LinkedHashSet<ItemKind>()
        if (fields.any { it in setOf(FieldKind.USERNAME, FieldKind.PASSWORD, FieldKind.EMAIL) }) out.add(ItemKind.LOGIN)
        if (FieldKind.OTP in fields) out.addAll(listOf(ItemKind.LOGIN, ItemKind.AUTHENTICATOR))
        if (fields.any { it in cardKinds }) out.add(ItemKind.CARD)
        if (fields.any { it in identityKinds } && FieldKind.PASSWORD !in fields) out.add(ItemKind.IDENTITY)
        return out
    }

    /** The text to put in a field of [kind] from [item], or null to leave it alone. */
    fun valueFor(kind: FieldKind, item: Item, epochSeconds: Long): String? {
        val value = when (item.kind) {
            ItemKind.LOGIN -> when (kind) {
                FieldKind.USERNAME, FieldKind.EMAIL -> item.field(Keys.USERNAME)
                FieldKind.PASSWORD -> item.field(Keys.PASSWORD)
                FieldKind.OTP -> OtpCode.current(item.fields(), epochSeconds)
                else -> null
            }
            ItemKind.AUTHENTICATOR -> if (kind == FieldKind.OTP) OtpCode.current(item.fields(), epochSeconds) else null
            ItemKind.CARD -> when (kind) {
                FieldKind.CARD_NUMBER -> item.field("number").filter { !it.isWhitespace() && it != '-' }
                FieldKind.CARD_HOLDER, FieldKind.NAME -> item.field("cardholder")
                FieldKind.CARD_CVV -> item.field("cvv")
                FieldKind.CARD_EXPIRY -> expiry(item)?.let { "%02d/%02d".format(it.first, it.second % 100) }
                FieldKind.CARD_EXP_MONTH -> expiry(item)?.let { "%02d".format(it.first) }
                FieldKind.CARD_EXP_YEAR -> expiry(item)?.second?.toString()
                else -> null
            }
            ItemKind.IDENTITY -> when (kind) {
                FieldKind.NAME -> item.field("full_name")
                FieldKind.EMAIL, FieldKind.USERNAME -> item.field("email")
                FieldKind.PHONE -> item.field("phone")
                FieldKind.ADDRESS -> item.field("address")
                FieldKind.BIRTH_DATE -> item.field("dob")
                else -> null
            }
            else -> null
        }
        return value?.takeIf { it.isNotEmpty() }
    }

    /** (month, four-digit year) from the free-text MM/YY field. */
    fun expiry(item: Item): Pair<Int, Int>? {
        val parts = item.field("expiry").split(Regex("[^0-9]+")).filter { it.isNotEmpty() }
        val (m, y) = when {
            parts.size >= 2 -> parts[0] to parts[1]
            parts.size == 1 && parts[0].length in 4..6 -> parts[0].take(2) to parts[0].drop(2)
            else -> return null
        }
        val month = m.toIntOrNull()?.takeIf { it in 1..12 } ?: return null
        val year = y.toIntOrNull() ?: return null
        return month to (if (year < 100) 2000 + year else year)
    }
}
