package com.aeidolon.vaultexplorer.credentials.core

/** One passkey of a login, without its secret. [slot] numbers its field names, from 1. */
data class PasskeyRef(
    val slot: Int,
    val rpId: String,
    val credentialId: String?,
    val userHandle: String?,
    val username: String,
)

/**
 * A login's further websites and passkeys, which are ordinary fields with
 * numbered names. Mirrors `login_extras.dart`.
 */
object LoginFields {
    /** Further websites use the attribute names KeePassXC reads. */
    private val ADDITIONAL_URL = Regex("^KP2A_URL(?:_(\\d+))?$")

    /** "URL 2", "URL 3"…, which earlier imports stored as custom fields. */
    private val LEGACY_URL = Regex("^URL (\\d+)(?: \\(\\d+\\))?$")

    /** The first passkey has the plain KeePass names; the others add "_2", "_3"… */
    private val PASSKEY_KEY = Regex("^(KPEX_PASSKEY_.*?)(?:_([2-9]|[1-9]\\d{1,3}))?$")

    private val BARE_DOMAIN = Regex("^[^/@:]+\\.[A-Za-z]{2,}(?::\\d+)?(?:/.*)?$")

    /** Every website of a login, the main one first. */
    fun websites(fields: Map<String, String>, hidden: Set<String> = emptySet()): List<String> {
        fun numbered(pattern: Regex): List<Triple<Int, String, String>> = fields.entries.mapNotNull { (key, value) ->
            pattern.find(key)?.let { Triple(it.groupValues[1].toIntOrNull() ?: 0, key, value) }
        }.sortedBy { it.first }

        val extra = numbered(ADDITIONAL_URL).map { it.third }
        // A hidden field, or one that is no address, is the user's own data.
        val legacy = numbered(LEGACY_URL)
            .filter { (n, key, value) -> n >= 2 && key !in hidden && looksLikeWebsite(value) }
            .map { it.third }
        return (listOf(fields[Keys.URL].orEmpty()) + extra + legacy)
            .map { it.trim() }.filter { it.isNotEmpty() }.distinct()
    }

    private fun looksLikeWebsite(value: String): Boolean {
        val v = value.trim()
        if (v.isEmpty() || v.any { it.isWhitespace() }) return false
        return "://" in v || BARE_DOMAIN.matches(v)
    }

    /** The field name of [baseKey] for passkey number [slot]. */
    fun passkeyKey(baseKey: String, slot: Int): String = if (slot == 1) baseKey else "${baseKey}_$slot"

    /** The passkey number [key] belongs to, or null when it is not a passkey field. */
    fun passkeySlot(key: String): Int? =
        PASSKEY_KEY.find(key)?.let { it.groupValues[2].toIntOrNull() ?: 1 }

    /** The passkeys stored in [fields], in order. */
    fun passkeys(fields: Map<String, String>): List<PasskeyRef> {
        val identifying = setOf(Keys.PK_PRIVATE_KEY, Keys.PK_RP_ID, Keys.PK_CREDENTIAL_ID)
        val slots = fields.entries.mapNotNull { (key, value) ->
            val base = PASSKEY_KEY.find(key)?.groupValues?.get(1)
            if (value.isNotEmpty() && base in identifying) passkeySlot(key) else null
        }.distinct().sorted()
        return slots.map { slot ->
            fun value(base: String) = fields[passkeyKey(base, slot)].orEmpty()
            PasskeyRef(
                slot = slot,
                rpId = value(Keys.PK_RP_ID),
                credentialId = value(Keys.PK_CREDENTIAL_ID).ifBlank { null }?.let(WebAuthn::normalizeId),
                userHandle = value(Keys.PK_USER_HANDLE).ifBlank { null }?.let(WebAuthn::normalizeId),
                username = value(Keys.PK_USERNAME),
            )
        }
    }
}
