package com.aeidolon.vaultexplorer.camera

import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import com.aeidolon.vaultexplorer.SecureFileWipe
import com.aeidolon.vaultexplorer.VeLog
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import java.security.KeyStore
import java.security.SecureRandom
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.IvParameterSpec
import javax.crypto.spec.SecretKeySpec

private const val TAG = "CaptureInbox"

private const val KEYSTORE = "AndroidKeyStore"
private const val MASTER_KEY_ALIAS = "vaultexplorer_capture_inbox_key"
private const val GCM_IV_BYTES = 12
private const val GCM_TAG_BITS = 128
private const val DATA_KEY_BYTES = 32

/** Folder under `filesDir` that holds the inbox. */
internal const val INBOX_DIR_NAME = "capture_inbox"

/** Ids are 16 random bytes as lowercase hex, like scratchpad tokens. */
internal const val INBOX_ID_LENGTH = 32

internal const val INBOX_KIND_PHOTO = "photo"
internal const val INBOX_KIND_VIDEO = "video"
private const val INBOX_KIND_UNKNOWN = "unknown"

/** A new entry whose files are not all there yet is left alone for this long before it counts as debris. */
private const val INCOMPLETE_GRACE_MS = 10L * 60L * 1000L

internal fun isValidInboxId(id: String): Boolean =
    id.length == INBOX_ID_LENGTH && id.all { it in '0'..'9' || it in 'a'..'f' }

/** What the Dart side gets to see of one waiting capture. Never any key material. */
data class InboxEntry(
    val id: String,
    val kind: String,
    val createdAtMs: Long,
    val extension: String,
    val durationMs: Long,
    val sizeBytes: Long,
    val hasThumbnail: Boolean,
    /** False when the entry's wrapped key can no longer be opened (the Keystore key is gone). */
    val readable: Boolean,
)

/** The sealed part of an entry: everything needed to read it back, including its data key. */
internal class InboxMeta(
    val kind: String,
    val createdAtMs: Long,
    val extension: String,
    val durationMs: Long,
    val sizeBytes: Long,
    val hasThumbnail: Boolean,
    val dataKey: ByteArray,
) {
    fun toJsonBytes(): ByteArray = JSONObject()
        .put("v", 1)
        .put("kind", kind)
        .put("createdAt", createdAtMs)
        .put("ext", extension)
        .put("durationMs", durationMs)
        .put("size", sizeBytes)
        .put("thumb", hasThumbnail)
        .put("key", java.util.Base64.getEncoder().encodeToString(dataKey))
        .toString()
        .toByteArray(Charsets.UTF_8)

    companion object {
        fun fromJsonBytes(bytes: ByteArray): InboxMeta? = try {
            val o = JSONObject(String(bytes, Charsets.UTF_8))
            val key = java.util.Base64.getDecoder().decode(o.getString("key"))
            val kind = o.getString("kind")
            if (key.size != DATA_KEY_BYTES || (kind != INBOX_KIND_PHOTO && kind != INBOX_KIND_VIDEO)) {
                null
            } else {
                InboxMeta(
                    kind = kind,
                    createdAtMs = o.optLong("createdAt", 0L),
                    extension = o.optString("ext", ""),
                    durationMs = o.optLong("durationMs", 0L),
                    sizeBytes = o.optLong("size", 0L),
                    hasThumbnail = o.optBoolean("thumb", false),
                    dataKey = key,
                )
            }
        } catch (e: Exception) {
            null
        }
    }
}

/**
 * The app-storage inbox of Quick Capture: captures that were made without a
 * vault (the person had no time to unlock one) and wait, encrypted, in the
 * app's private storage until they are moved into a vault later.
 *
 * See docs/architecture.md, "Capture-First + Encrypted Scratchpad" -- the
 * inbox is the *persistent* sibling of the scratchpad. The scratchpad keeps
 * its key in RAM only, so a capture there dies with the process; that is the
 * right trade for a capture that is saved or discarded within seconds, and
 * the wrong one for "I'll sort this out when I have a minute". The inbox
 * therefore keeps each capture's key on disk, but only sealed by an
 * Android Keystore key that never leaves the Keystore and needs no user
 * authentication (nothing may be asked of the person at capture time -- that
 * is the whole point).
 *
 * Layout, per entry `<id>` under `<filesDir>/capture_inbox/`:
 *  - `<id>.enc`   `[16-byte IV][AES-256-CTR ciphertext]`, the exact scratchpad
 *                 format, so a scratchpad file can be adopted by a rename.
 *  - `<id>.thumb` same format and key; a small JPEG for the inbox list.
 *  - `<id>.meta`  `[12-byte IV][AES-GCM(Keystore key) of JSON]`: kind, time,
 *                 size and the entry's own random data key. Sealing the whole
 *                 record, not only the key, keeps even "this is a video
 *                 taken at 10:42" out of the clear and makes tampering with
 *                 the key detectable (GCM tag).
 *
 * An entry exists exactly when its `.meta` and `.enc` both exist. Writers
 * make the `.meta` last (photos) or first (adopted scratchpads, whose key is
 * RAM-only until sealed) and [list] removes whatever a crash left half-made.
 *
 * Reading an entry back is not gated here: like everything native, that is
 * the Dart side's job (the inbox screen sits behind the app lock). Writing is
 * deliberately ungated, which makes the inbox a drop box: anyone holding the
 * unlocked phone can add to it, nobody can read it without passing the lock.
 *
 * A Tier 2+ panic purge deletes every Keystore alias ([panic.KeystorePurge]),
 * which leaves these files undecryptable; Tier 3 also shreds `filesDir`.
 */
object CaptureInbox {

    // ---- Keystore ------------------------------------------------------------

    @Volatile
    private var cachedMasterKey: SecretKey? = null

    /** The Keystore key handle (non-exportable). Creates it only when [create]. */
    @Synchronized
    private fun masterKey(create: Boolean): SecretKey? {
        cachedMasterKey?.let { return it }
        val keyStore = KeyStore.getInstance(KEYSTORE).apply { load(null) }
        val existing = keyStore.getEntry(MASTER_KEY_ALIAS, null) as? KeyStore.SecretKeyEntry
        val key = existing?.secretKey ?: if (create) {
            val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, KEYSTORE)
            generator.init(
                KeyGenParameterSpec.Builder(
                    MASTER_KEY_ALIAS,
                    KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
                )
                    .setKeySize(256)
                    .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                    .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                    // Nothing may be asked of the person at capture time.
                    .setUserAuthenticationRequired(false)
                    .build()
            )
            generator.generateKey()
        } else {
            null
        }
        cachedMasterKey = key
        return key
    }

    /** Runs [block] with the master key; a stale handle (key purged underneath us) is dropped and retried once. */
    private fun <T> withMasterKey(create: Boolean, block: (SecretKey) -> T): T? {
        for (attempt in 0..1) {
            try {
                val key = masterKey(create) ?: return null
                return block(key)
            } catch (e: Exception) {
                cachedMasterKey = null
                if (attempt == 1) VeLog.w(TAG, e) { "master key operation failed" }
            }
        }
        return null
    }

    internal fun seal(plain: ByteArray): ByteArray? = withMasterKey(create = true) { key ->
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE, key)
        cipher.iv + cipher.doFinal(plain)
    }

    internal fun unseal(blob: ByteArray): ByteArray? {
        if (blob.size <= GCM_IV_BYTES + GCM_TAG_BITS / 8) return null
        return withMasterKey(create = false) { key ->
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(GCM_TAG_BITS, blob, 0, GCM_IV_BYTES))
            cipher.doFinal(blob, GCM_IV_BYTES, blob.size - GCM_IV_BYTES)
        }
    }

    // ---- Files ---------------------------------------------------------------

    fun dir(filesDir: File): File = File(filesDir, INBOX_DIR_NAME).also { it.mkdirs() }

    internal fun encFile(dir: File, id: String) = File(dir, "$id.enc")
    internal fun thumbFile(dir: File, id: String) = File(dir, "$id.thumb")
    internal fun metaFile(dir: File, id: String) = File(dir, "$id.meta")
    private fun metaTmpFile(dir: File, id: String) = File(dir, "$id.meta.tmp")

    internal fun newId(): String {
        val bytes = ByteArray(INBOX_ID_LENGTH / 2).also { SecureRandom().nextBytes(it) }
        return bytes.joinToString("") { "%02x".format(it) }
    }

    private fun newDataKey(): SecretKey =
        SecretKeySpec(ByteArray(DATA_KEY_BYTES).also { SecureRandom().nextBytes(it) }, "AES")

    private fun writeMeta(dir: File, id: String, meta: InboxMeta): Boolean {
        val blob = seal(meta.toJsonBytes()) ?: return false
        val tmp = metaTmpFile(dir, id)
        return try {
            FileOutputStream(tmp).use { out ->
                out.write(blob)
                out.flush()
                out.fd.sync()
            }
            // Same directory, same filesystem: the rename is atomic, so a
            // `.meta` is either whole or absent.
            tmp.renameTo(metaFile(dir, id)).also { if (!it) tmp.delete() }
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "writeMeta failed" }
            tmp.delete()
            false
        }
    }

    private fun readMeta(dir: File, id: String): InboxMeta? {
        val file = metaFile(dir, id)
        if (!file.isFile) return null
        return try {
            unseal(file.readBytes())?.let { InboxMeta.fromJsonBytes(it) }
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "readMeta failed" }
            null
        }
    }

    private fun encryptBytes(file: File, key: SecretKey, bytes: ByteArray): Boolean {
        val writer = ScratchpadChunkWriter(file, key)
        val ok = try {
            writer.write(bytes) && writer.finish()
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "encryptBytes failed" }
            false
        }
        if (!ok) {
            writer.abort()
            SecureFileWipe.secureDeleteFile(file)
        }
        return ok
    }

    private fun removeEntryFiles(dir: File, id: String) {
        SecureFileWipe.secureDeleteFile(encFile(dir, id))
        SecureFileWipe.secureDeleteFile(thumbFile(dir, id))
        metaFile(dir, id).delete()
        metaTmpFile(dir, id).delete()
    }

    // ---- Adding --------------------------------------------------------------

    /** Seals a photo (already in memory) into the inbox. Returns the entry id, or null on failure. */
    fun savePhoto(filesDir: File, bytes: ByteArray, thumbnail: ByteArray?, createdAtMs: Long): String? {
        val dir = dir(filesDir)
        val id = newId()
        val key = newDataKey()
        if (!encryptBytes(encFile(dir, id), key, bytes)) return null
        val hasThumb = thumbnail != null && thumbnail.isNotEmpty() &&
            encryptBytes(thumbFile(dir, id), key, thumbnail)
        val meta = InboxMeta(
            kind = INBOX_KIND_PHOTO,
            createdAtMs = createdAtMs,
            extension = "jpg",
            durationMs = 0L,
            sizeBytes = bytes.size.toLong(),
            hasThumbnail = hasThumb,
            dataKey = key.encoded,
        )
        if (!writeMeta(dir, id, meta)) {
            removeEntryFiles(dir, id)
            return null
        }
        return id
    }

    /**
     * Adopts the encrypted scratchpad of [token] as an inbox entry. Nothing is
     * re-encrypted: the file is moved (same filesystem, so instant however
     * long the video) and the session key, which until now lived only in RAM,
     * is sealed under the Keystore key. The scratchpad session ends here.
     */
    fun adoptScratchpad(
        filesDir: File,
        cacheDir: File,
        token: String,
        thumbnail: ByteArray?,
        durationMs: Long,
        createdAtMs: Long,
    ): String? {
        val sessionKey = ScratchpadKeyStore.get(token) ?: return null
        val keyBytes = sessionKey.encoded ?: return null
        val source = ScratchpadTransfer.scratchpadFile(cacheDir, token)
        if (!source.isFile || source.length() <= SCRATCHPAD_IV_BYTES) return null

        val dir = dir(filesDir)
        val id = newId()
        val target = encFile(dir, id)
        val hasThumb = thumbnail != null && thumbnail.isNotEmpty() &&
            encryptBytes(thumbFile(dir, id), sessionKey, thumbnail)
        val meta = InboxMeta(
            kind = INBOX_KIND_VIDEO,
            createdAtMs = createdAtMs,
            extension = "mp4",
            durationMs = durationMs,
            sizeBytes = source.length() - SCRATCHPAD_IV_BYTES,
            hasThumbnail = hasThumb,
            dataKey = keyBytes,
        )
        // The key is sealed *before* the file moves: until then the capture is
        // still a plain scratchpad and is unaffected if sealing fails.
        if (!writeMeta(dir, id, meta)) {
            removeEntryFiles(dir, id)
            return null
        }
        if (!moveFile(source, target)) {
            removeEntryFiles(dir, id)
            return null
        }
        ScratchpadTransfer.destroy(cacheDir, token)
        return id
    }

    /**
     * Seals a plaintext video file into the inbox and wipes it. Only used when
     * the recording could not be encrypted into a scratchpad in the first place.
     * [source] must live in [cacheDir]; a path from anywhere else is refused.
     */
    fun saveVideoFile(
        filesDir: File,
        cacheDir: File,
        source: File,
        thumbnail: ByteArray?,
        durationMs: Long,
        createdAtMs: Long,
    ): String? {
        if (!isInside(cacheDir, source) || !source.isFile) return null
        val dir = dir(filesDir)
        val id = newId()
        val key = newDataKey()
        if (!ScratchpadTransfer.encryptFile(source, encFile(dir, id), key, null)) return null
        val hasThumb = thumbnail != null && thumbnail.isNotEmpty() &&
            encryptBytes(thumbFile(dir, id), key, thumbnail)
        val meta = InboxMeta(
            kind = INBOX_KIND_VIDEO,
            createdAtMs = createdAtMs,
            extension = "mp4",
            durationMs = durationMs,
            sizeBytes = source.length(),
            hasThumbnail = hasThumb,
            dataKey = key.encoded,
        )
        if (!writeMeta(dir, id, meta)) {
            removeEntryFiles(dir, id)
            return null
        }
        // Only now, with the sealed copy safely in place, is the plaintext wiped.
        SecureFileWipe.secureDeleteFile(source)
        return id
    }

    private fun isInside(parent: File, child: File): Boolean = try {
        child.canonicalPath.startsWith(parent.canonicalPath + File.separator)
    } catch (e: Exception) {
        false
    }

    private fun moveFile(source: File, target: File): Boolean {
        if (source.renameTo(target)) return true
        return try {
            // Different filesystems: copy the (already encrypted) bytes, make
            // sure they are on disk, and only then drop the original.
            source.inputStream().use { input ->
                FileOutputStream(target).use { out ->
                    input.copyTo(out, 64 * 1024)
                    out.flush()
                    out.fd.sync()
                }
            }
            SecureFileWipe.secureDeleteFile(source)
            true
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "moveFile failed" }
            SecureFileWipe.secureDeleteFile(target)
            false
        }
    }

    // ---- Reading -------------------------------------------------------------

    /** Newest first. Also clears debris a crash left behind (see class doc). */
    fun list(filesDir: File): List<InboxEntry> {
        val dir = dir(filesDir)
        val now = System.currentTimeMillis()
        val files = dir.listFiles() ?: return emptyList()
        val entries = ArrayList<InboxEntry>()
        val ids = HashSet<String>()

        for (file in files) {
            val id = file.name.substringBefore('.')
            if (!isValidInboxId(id)) continue
            ids.add(id)
        }

        for (id in ids) {
            val enc = encFile(dir, id)
            val metaPath = metaFile(dir, id)
            val recent = now - maxOf(enc.lastModified(), metaPath.lastModified()) < INCOMPLETE_GRACE_MS
            if (!metaPath.isFile || !enc.isFile) {
                if (!recent) removeEntryFiles(dir, id)
                continue
            }
            val meta = readMeta(dir, id)
            entries.add(
                if (meta != null) {
                    InboxEntry(
                        id = id,
                        kind = meta.kind,
                        createdAtMs = meta.createdAtMs,
                        extension = meta.extension,
                        durationMs = meta.durationMs,
                        sizeBytes = meta.sizeBytes,
                        hasThumbnail = meta.hasThumbnail && thumbFile(dir, id).isFile,
                        readable = true,
                    )
                } else {
                    InboxEntry(
                        id = id,
                        kind = INBOX_KIND_UNKNOWN,
                        createdAtMs = enc.lastModified(),
                        extension = "",
                        durationMs = 0L,
                        sizeBytes = enc.length(),
                        hasThumbnail = false,
                        readable = false,
                    )
                }
            )
        }
        return entries.sortedByDescending { it.createdAtMs }
    }

    /** How many entries wait. Cheap: no decryption. */
    fun count(filesDir: File): Int =
        dir(filesDir).listFiles { f -> f.isFile && f.name.endsWith(".meta") }?.size ?: 0

    /**
     * The decrypted thumbnail or photo of [id], in memory only. Capped, so a
     * request can never pull a huge file into the heap (videos are never read
     * this way). Null when missing, unreadable or over [maxBytes].
     */
    fun readPayload(filesDir: File, id: String, thumbnail: Boolean, maxBytes: Long): ByteArray? {
        if (!isValidInboxId(id)) return null
        val dir = dir(filesDir)
        val meta = readMeta(dir, id) ?: return null
        if (!thumbnail && meta.kind != INBOX_KIND_PHOTO) return null
        val file = if (thumbnail) thumbFile(dir, id) else encFile(dir, id)
        if (!file.isFile || file.length() > maxBytes) return null
        return try {
            val data = file.readBytes()
            if (data.size < SCRATCHPAD_IV_BYTES) return null
            val cipher = Cipher.getInstance(SCRATCHPAD_TRANSFORMATION)
            cipher.init(
                Cipher.DECRYPT_MODE,
                SecretKeySpec(meta.dataKey, "AES"),
                IvParameterSpec(data, 0, SCRATCHPAD_IV_BYTES),
            )
            cipher.doFinal(data, SCRATCHPAD_IV_BYTES, data.size - SCRATCHPAD_IV_BYTES)
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "readPayload failed" }
            null
        }
    }

    /**
     * Stage one of moving an entry into a vault: decrypts it into the mounted
     * vault at [virtualPath]. Never deletes the entry -- like
     * [ScratchpadTransfer.finalizeIntoVault], so a failed move can be retried;
     * the caller runs the vault's finishWrite and then [delete].
     */
    fun finalizeIntoVault(filesDir: File, id: String, volId: Int, virtualPath: String): Boolean {
        if (!isValidInboxId(id)) return false
        val dir = dir(filesDir)
        val meta = readMeta(dir, id) ?: return false
        val file = encFile(dir, id)
        if (!file.isFile) return false
        return ScratchpadTransfer.finalizeIntoVault(file, SecretKeySpec(meta.dataKey, "AES"), volId, virtualPath)
    }

    /** Decrypts [id] into [sink] (used for the device-folder export). The entry is left as it was. */
    internal fun drainTo(filesDir: File, id: String, sink: ChunkSink): Boolean {
        if (!isValidInboxId(id)) return false
        val dir = dir(filesDir)
        val meta = readMeta(dir, id) ?: return false
        val file = encFile(dir, id)
        if (!file.isFile) return false
        return ScratchpadTransfer.decryptAndDrain(file, SecretKeySpec(meta.dataKey, "AES"), sink)
    }

    /** Wipes entry [id] for good. Safe to call for one that is already gone. */
    fun delete(filesDir: File, id: String): Boolean {
        if (!isValidInboxId(id)) return false
        removeEntryFiles(dir(filesDir), id)
        return true
    }
}
