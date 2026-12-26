package com.aeidolon.vaultexplorer.credentials.core

import org.json.JSONObject

/** One unlocked vault, as the credential code sees it. [id] survives lock/unlock. */
data class VaultRef(val id: String, val name: String, val writable: Boolean)

data class DirItem(val name: String, val isDir: Boolean, val size: Long, val mtime: Long)

/** The few vault operations credentials need, so the logic runs in a plain JVM test. */
interface VaultAccess {
    fun vaults(): List<VaultRef>
    /** Null when the folder cannot be read (for example because the vault was locked). */
    fun list(vaultId: String, dir: String): List<DirItem>?
    fun read(vaultId: String, path: String): ByteArray?
    /** Replaces [path] with [data] without ever leaving a half-written item behind. */
    fun write(vaultId: String, path: String, data: ByteArray): Boolean
}

/** Item types; [ext] is the Dart `VaultItemType.name`, which is also the file extension. */
enum class ItemKind(val ext: String) {
    LOGIN("password"),
    CARD("paymentCard"),
    IDENTITY("identity"),
    NOTE("secureNote"),
    BANK("bankAccount"),
    LICENSE("softwareLicense"),
    AUTHENTICATOR("authenticator");

    companion object {
        fun fromFileName(name: String): ItemKind? {
            val ext = name.substringAfterLast('.', "")
            return entries.firstOrNull { it.ext.equals(ext, ignoreCase = true) }
        }
    }
}

/**
 * The largest item file read here. Attachments live inside the item: the app
 * allows 10 MB of them (`kMaxAttachmentBytes`), about 14 MB once encoded.
 */
const val MAX_ITEM_BYTES = 16L * 1024 * 1024

/** Field keys shared with the Dart templates (`vault_item.dart`). */
object Keys {
    const val USERNAME = "username"
    const val PASSWORD = "password"
    const val URL = "url"
    const val TOTP = "totp_secret"
    /** Comma-separated Android package names this login may be offered to. */
    const val ANDROID_APPS = "android_apps"

    // Passkey fields use the names KeePassXC and KeePassDX use, so KDBX export/import keeps passkeys working.
    const val PK_USERNAME = "KPEX_PASSKEY_USERNAME"
    const val PK_PRIVATE_KEY = "KPEX_PASSKEY_PRIVATE_KEY_PEM"
    const val PK_CREDENTIAL_ID = "KPEX_PASSKEY_CREDENTIAL_ID"
    const val PK_USER_HANDLE = "KPEX_PASSKEY_USER_HANDLE"
    const val PK_RP_ID = "KPEX_PASSKEY_RELYING_PARTY"
    const val PK_FLAG_BE = "KPEX_PASSKEY_FLAG_BE"
    const val PK_FLAG_BS = "KPEX_PASSKEY_FLAG_BS"
}

/** A parsed item file. The original JSON is kept so saving never drops keys this code does not know. */
class Item(val kind: ItemKind, private val json: JSONObject) {
    val title: String get() = json.optString("title")

    fun field(key: String): String = json.optJSONObject("fields")?.optString(key).orEmpty()

    fun fields(): Map<String, String> {
        val obj = json.optJSONObject("fields") ?: return emptyMap()
        val out = LinkedHashMap<String, String>()
        for (key in obj.keys()) out[key.toString()] = obj.optString(key.toString())
        return out
    }

    /** Names of the custom fields the user marked hidden. */
    fun hiddenFields(): Set<String> {
        val array = json.optJSONArray("hiddenFields") ?: return emptySet()
        return (0 until array.length()).mapTo(HashSet()) { array.optString(it) }
    }

    fun with(changes: Map<String, String>, now: String, removals: Collection<String> = emptyList()): Item {
        val copy = JSONObject(json.toString())
        val obj = copy.optJSONObject("fields") ?: JSONObject().also { copy.put("fields", it) }
        for (key in removals) obj.remove(key)
        for ((key, value) in changes) obj.put(key, value)
        copy.put("updatedAt", now)
        return Item(kind, copy)
    }

    // Android's JSON writer escapes every "/", which can double the size of base64 attachment data.
    // Inside its output a "\/" is always that escape, so undoing it is safe.
    fun bytes(): ByteArray = json.toString().replace("\\/", "/").toByteArray(Charsets.UTF_8)

    companion object {
        fun parse(kind: ItemKind, bytes: ByteArray): Item? = try {
            Item(kind, JSONObject(String(bytes, Charsets.UTF_8)))
        } catch (_: Exception) {
            null
        }

        fun create(kind: ItemKind, title: String, fields: Map<String, String>, id: String, now: String): Item {
            val obj = JSONObject()
            for ((key, value) in fields) obj.put(key, value)
            val json = JSONObject()
                .put("id", id)
                .put("type", kind.ext)
                .put("title", title)
                .put("fields", obj)
                .put("createdAt", now)
                .put("updatedAt", now)
                .put("bookmark", false)
            return Item(kind, json)
        }
    }
}
