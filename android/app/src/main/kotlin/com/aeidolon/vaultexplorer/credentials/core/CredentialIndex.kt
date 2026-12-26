package com.aeidolon.vaultexplorer.credentials.core

import java.util.concurrent.ConcurrentHashMap

/** What the pickers need to list an item. Holds no passwords, keys, card numbers or OTP secrets. */
data class Entry(
    val vaultId: String,
    val path: String,
    val kind: ItemKind,
    val title: String,
    val username: String,
    val host: String?,
    val apps: Set<String>,
    val hasPassword: Boolean,
    val hasTotp: Boolean,
    val passkeys: List<PasskeyRef> = emptyList(),
    /** Hosts of the login's further websites. */
    val otherHosts: List<String> = emptyList(),
) {
    /** Every host this item is saved for, the main one first. */
    val hosts: List<String> get() = listOfNotNull(host) + otherHosts
}

/**
 * In-memory index of the item files in every unlocked vault.
 *
 * Walking is incremental: a file is only read again when its size or mtime
 * changed. Nothing is written to disk, and entries for a locked vault are
 * dropped on the next [snapshot].
 */
class CredentialIndex(
    private val access: VaultAccess,
    private val clock: () -> Long = System::currentTimeMillis,
) {
    private class Cached(val size: Long, val mtime: Long, val entry: Entry?)

    private val cache = ConcurrentHashMap<String, ConcurrentHashMap<String, Cached>>()
    private val scannedAt = ConcurrentHashMap<String, Long>()

    fun snapshot(): List<Entry> {
        val open = access.vaults().map { it.id }.toSet()
        cache.keys.retainAll(open)
        scannedAt.keys.retainAll(open)
        return cache.values.flatMap { files -> files.values.mapNotNull { it.entry } }
            .sortedBy { it.title.lowercase() }
    }

    fun invalidate() = scannedAt.clear()

    fun clear() {
        cache.clear()
        scannedAt.clear()
    }

    /** Re-walks vaults not scanned in the last [maxAgeMillis]. Safe to call from any thread. */
    @Synchronized
    fun refresh(maxAgeMillis: Long = 30_000) {
        for (vault in access.vaults()) {
            val last = scannedAt[vault.id]
            if (last != null && clock() - last < maxAgeMillis) continue
            val files = cache.getOrPut(vault.id) { ConcurrentHashMap() }
            val seen = HashSet<String>()
            if (walk(vault.id, "", 0, files, seen, intArrayOf(0))) {
                files.keys.retainAll(seen)
                scannedAt[vault.id] = clock()
            }
        }
    }

    /** False when the root listing failed, so a half-locked vault is not cached as empty. */
    private fun walk(
        vaultId: String,
        dir: String,
        depth: Int,
        files: ConcurrentHashMap<String, Cached>,
        seen: MutableSet<String>,
        folders: IntArray,
    ): Boolean {
        val children = access.list(vaultId, dir) ?: return false
        for (child in children) {
            val path = if (dir.isEmpty()) child.name else "$dir/${child.name}"
            if (child.isDir) {
                if (depth < MAX_DEPTH && folders[0]++ < MAX_FOLDERS) {
                    walk(vaultId, path, depth + 1, files, seen, folders)
                }
                continue
            }
            val kind = ItemKind.fromFileName(child.name) ?: continue
            if (child.size <= 0 || child.size > MAX_ITEM_BYTES) continue
            seen.add(path)
            val old = files[path]
            if (old != null && old.size == child.size && old.mtime == child.mtime) continue
            val item = access.read(vaultId, path)?.let { Item.parse(kind, it) } ?: continue
            files[path] = Cached(child.size, child.mtime, entryOf(vaultId, path, item))
        }
        return true
    }

    private fun entryOf(vaultId: String, path: String, item: Item): Entry {
        val fields = item.fields()
        val websites = if (item.kind == ItemKind.LOGIN) {
            LoginFields.websites(fields, item.hiddenFields())
        } else {
            listOf(item.field(Keys.URL))
        }
        val username = when (item.kind) {
            ItemKind.LOGIN -> item.field(Keys.USERNAME).ifBlank { item.field(Keys.PK_USERNAME) }
            ItemKind.AUTHENTICATOR -> item.field("account")
            ItemKind.CARD -> item.field("number").filter { it.isDigit() }.takeLast(4)
                .let { if (it.length == 4) "•••• $it" else "" }
            ItemKind.IDENTITY -> item.field("full_name")
            else -> ""
        }
        val apps = item.field(Keys.ANDROID_APPS).split(',').map { it.trim() }.filter { it.isNotEmpty() }.toMutableSet()
        apps.addAll(websites.mapNotNull(DomainMatcher::appOf))
        val hosts = websites.mapNotNull(DomainMatcher::hostOf).distinct()
        val host = hosts.firstOrNull()
            ?: if (item.kind == ItemKind.AUTHENTICATOR) DomainMatcher.hostOf(item.field("issuer")) else null
        return Entry(
            vaultId = vaultId,
            path = path,
            kind = item.kind,
            title = item.title.ifBlank { path.substringAfterLast('/').substringBeforeLast('.') },
            username = username,
            host = host,
            apps = apps,
            hasPassword = item.field(Keys.PASSWORD).isNotEmpty(),
            hasTotp = item.field(Keys.TOTP).isNotBlank(),
            passkeys = LoginFields.passkeys(fields),
            otherHosts = hosts.drop(1),
        )
    }

    companion object {
        private const val MAX_DEPTH = 16
        private const val MAX_FOLDERS = 20_000
    }
}
