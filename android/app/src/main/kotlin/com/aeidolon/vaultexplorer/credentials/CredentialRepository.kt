package com.aeidolon.vaultexplorer.credentials

import android.os.Handler
import android.os.Looper
import com.aeidolon.vaultexplorer.DirEntryWire
import com.aeidolon.vaultexplorer.container.ContainerFileSystem
import com.aeidolon.vaultexplorer.container.ContainerSessionRegistry
import com.aeidolon.vaultexplorer.credentials.core.CredentialIndex
import com.aeidolon.vaultexplorer.credentials.core.DirItem
import com.aeidolon.vaultexplorer.credentials.core.Entry
import com.aeidolon.vaultexplorer.credentials.core.ItemStore
import com.aeidolon.vaultexplorer.credentials.core.MAX_ITEM_BYTES
import com.aeidolon.vaultexplorer.credentials.core.VaultAccess
import com.aeidolon.vaultexplorer.credentials.core.VaultRef
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

/** [VaultAccess] over the vaults unlocked in this process. */
private object MountedVaultAccess : VaultAccess {
    override fun vaults(): List<VaultRef> = ContainerSessionRegistry.activeSessions.values
        .sortedBy { it.volId }
        .map { VaultRef(it.stableId, it.displayName ?: "Vault ${it.volId + 1}", !it.readOnly) }

    /** Null when the vault is locked or the engine refuses; a lock can happen at any moment. */
    private fun <T> volume(vaultId: String, block: (Int) -> T?): T? {
        val volId = ContainerSessionRegistry.getVolumeIdByStableId(vaultId) ?: return null
        return try {
            block(volId)
        } catch (_: Exception) {
            null
        }
    }

    override fun list(vaultId: String, dir: String): List<DirItem>? = volume(vaultId) { volId ->
        ContainerFileSystem.listDirectory(volId, dir)
            ?.filter { !it.startsWith("System:") }
            ?.mapNotNull { DirEntryWire.parse(it) }
            ?.map { DirItem(it.name, it.isDir, it.sizeBytes, it.mtimeUnixSecs) }
    }

    override fun read(vaultId: String, path: String): ByteArray? = volume(vaultId) { volId ->
        val size = ContainerFileSystem.getFileSize(volId, path)
        if (size in 1..MAX_ITEM_BYTES) ContainerFileSystem.readFileChunk(volId, path, 0, size.toInt()) else null
    }

    /** Same temp-file, commit, replace sequence as the Dart `VaultItemsService`. */
    override fun write(vaultId: String, path: String, data: ByteArray): Boolean = volume(vaultId) { volId ->
        if (ContainerSessionRegistry.activeSessions[volId]?.readOnly != false) return@volume false
        val tmp = "$path.tmp"
        runCatching { ContainerFileSystem.deleteFile(volId, tmp) }
        if (!ContainerFileSystem.writeFileChunk(volId, tmp, 0, data) || !ContainerFileSystem.finishWrite(volId, tmp)) {
            return@volume false
        }
        val replaced = runCatching { ContainerFileSystem.deleteFile(volId, path) }.getOrDefault(false)
        val renamed = ContainerFileSystem.renameFile(volId, tmp, path)
        // If the old item is already gone, the temp file is the only copy: keep it.
        if (!renamed && !replaced) ContainerFileSystem.deleteFile(volId, tmp)
        renamed
    } == true
}

/** Process-wide entry point for the autofill service, keyboard and credential provider. */
object CredentialRepository {
    val access: VaultAccess = MountedVaultAccess
    val store = ItemStore(access)
    private val index = CredentialIndex(access)

    private val scanner = Executors.newSingleThreadExecutor { Thread(it, "credential-scan") }
    private val worker = Executors.newCachedThreadPool { Thread(it, "credential-work") }
    private val main = Handler(Looper.getMainLooper())

    init {
        // Drop a locked vault's titles and usernames from memory straight away.
        ContainerSessionRegistry.addSessionRemovedListener {
            index.snapshot()
            index.invalidate()
        }
    }

    fun isUnlocked() = access.vaults().isNotEmpty()

    /** What is indexed right now, without touching the vaults. */
    fun cached(): List<Entry> = index.snapshot()

    /**
     * Refreshes the index, waiting at most [waitMillis]; a large vault keeps
     * scanning afterwards. Call from a background thread.
     */
    fun query(waitMillis: Long, maxAgeMillis: Long = 30_000): List<Entry> {
        val scan = scanner.submit { index.refresh(maxAgeMillis) }
        try {
            scan.get(waitMillis, TimeUnit.MILLISECONDS)
        } catch (_: Exception) {
            // Timed out or a vault vanished mid-walk: answer with what there is.
        }
        return index.snapshot()
    }

    /** Picks up items this code has just written. */
    fun reindex() {
        scanner.execute {
            index.invalidate()
            index.refresh(0)
        }
    }

    fun background(block: () -> Unit) {
        worker.execute(block)
    }

    /** Runs [work] off the main thread and hands its result (null on failure) back to it. */
    fun <T> load(work: () -> T, done: (T?) -> Unit) {
        worker.execute {
            val result = runCatching(work).getOrNull()
            main.post { done(result) }
        }
    }
}
