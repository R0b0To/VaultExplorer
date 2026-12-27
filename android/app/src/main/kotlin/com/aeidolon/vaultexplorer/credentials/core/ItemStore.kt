package com.aeidolon.vaultexplorer.credentials.core

import java.time.LocalDateTime
import java.util.UUID

/** Reads and writes single item files for autofill, the keyboard and passkeys. */
class ItemStore(private val access: VaultAccess) {

    fun load(vaultId: String, path: String): Item? {
        val kind = ItemKind.fromFileName(path) ?: return null
        return access.read(vaultId, path)?.let { Item.parse(kind, it) }
    }

    /** Creates a login in the vault root under a free file name; returns its path or null. */
    fun createLogin(vaultId: String, title: String, fields: Map<String, String>): String? {
        val existing = access.list(vaultId, "")?.map { it.name.lowercase() }?.toSet() ?: return null
        val base = safeName(title)
        var name = "$base.${ItemKind.LOGIN.ext}"
        var n = 2
        while (name.lowercase() in existing) name = "$base (${n++}).${ItemKind.LOGIN.ext}"
        val item = Item.create(ItemKind.LOGIN, base, fields, UUID.randomUUID().toString(), now())
        return if (access.write(vaultId, name, item.bytes())) name else null
    }

    /** Re-reads before writing, so an edit made meanwhile is not overwritten with a stale copy. */
    fun update(vaultId: String, path: String, changes: Map<String, String>): Boolean {
        val item = load(vaultId, path) ?: return false
        return access.write(vaultId, path, item.with(changes, now()).bytes())
    }

    /**
     * Writes a new passkey into a login. It takes the place of a passkey for the
     * same site and account, as WebAuthn expects, and is otherwise kept beside
     * the ones already there. [passkey] uses the unnumbered field names.
     */
    fun addPasskey(vaultId: String, path: String, passkey: Map<String, String>): Boolean {
        val item = load(vaultId, path) ?: return false
        val fields = item.fields()
        val existing = LoginFields.passkeys(fields)
        val rpId = passkey[Keys.PK_RP_ID]
        val handle = passkey[Keys.PK_USER_HANDLE]?.let(WebAuthn::normalizeId)
        val slot = existing.firstOrNull { it.rpId == rpId && it.userHandle == handle }?.slot
            ?: generateSequence(1) { it + 1 }.first { n -> existing.none { it.slot == n } }
        // Nothing of an earlier passkey in this place may survive, its PRF secret above all.
        val stale = fields.keys.filter { LoginFields.passkeySlot(it) == slot }
        val changes = passkey.mapKeys { LoginFields.passkeyKey(it.key, slot) }
        return access.write(vaultId, path, item.with(changes, now(), removals = stale).bytes())
    }

    fun addApp(vaultId: String, path: String, packageName: String): Boolean {
        val item = load(vaultId, path) ?: return false
        val apps = item.field(Keys.ANDROID_APPS).split(',').map { it.trim() }.filter { it.isNotEmpty() }
        if (packageName in apps) return true
        return update(vaultId, path, mapOf(Keys.ANDROID_APPS to (apps + packageName).joinToString(",")))
    }

    private fun now() = LocalDateTime.now().toString()

    companion object {
        fun safeName(title: String): String {
            val cleaned = title.map { if (it.code < 0x20 || it in "/\\:*?\"<>|") '_' else it }
                .joinToString("").trim().trim('.').trim()
            return cleaned.take(60).ifEmpty { "Login" }
        }
    }
}
