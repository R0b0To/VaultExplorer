package com.aeidolon.vaultexplorer.handlers

import com.aeidolon.vaultexplorer.ChannelRouter
import android.net.Uri
import android.os.ParcelFileDescriptor
import android.system.ErrnoException
import android.system.Os
import com.aeidolon.vaultexplorer.ChannelException
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.NativeEngine
import com.aeidolon.vaultexplorer.NativeOpSupport
import com.aeidolon.vaultexplorer.PerfLog
import com.aeidolon.vaultexplorer.SecureFileWipe
import com.aeidolon.vaultexplorer.VeLog
import com.aeidolon.vaultexplorer.errorOnUi
import com.aeidolon.vaultexplorer.invalidArgs
import com.aeidolon.vaultexplorer.container.ContainerFileSystem
import com.aeidolon.vaultexplorer.container.ContainerSessionRegistry
import com.aeidolon.vaultexplorer.container.VaultBackendRegistry
import com.aeidolon.vaultexplorer.successOnUi
import com.aeidolon.vaultexplorer.foldervault.NativeVaultSession
import com.aeidolon.vaultexplorer.util.LocalFilePaths
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.ExecutorService

class ArchiveHandlers(
    private val activity: MainActivity,
    private val ioExecutor: ExecutorService,
    private val nativeOps: NativeOpSupport,
) {
    /** The channel methods this group serves; see [ChannelRouter]. */
    fun registerRoutes(router: ChannelRouter) {
        router.route("archiveScanVault", ::handleArchiveScanVault)
        router.route("archiveExtractVaultEntry", ::handleArchiveExtractVaultEntry)
        router.route("archiveExtractVaultAll", ::handleArchiveExtractVaultAll)
        router.route("archiveScanLocal", ::handleArchiveScanLocal)
        router.route("archiveExtractLocalEntry", ::handleArchiveExtractLocalEntry)
        router.route("archiveStageBrowseEntry", ::handleArchiveStageBrowseEntry)
        router.route("archiveDiscardBrowseFile", ::handleArchiveDiscardBrowseFile)
        router.route("archiveCreate", ::handleArchiveCreate)
    }

    companion object {
        private const val TAG = "ArchiveHandlers"
        private const val PERF_TAG = "VE_PERF"

        /** Wire value of the engine's ArchiveOpenStatus::NoSpace (and Dart's ArchiveOpenStatus.noSpace). */
        private const val ARCHIVE_STATUS_NO_SPACE = 5
        private const val ARCHIVE_STATUS_IO_ERROR = 4

        /** Room a folder-vault write needs beyond the file itself (headers, chunk MACs, directory entries). */
        private const val VAULT_SPACE_SLACK_BYTES = 1024L * 1024L

        /**
         * Absolute paths of `arch_scan_*.tmp` files a live in-vault archive scan is still
         * using. The startup sweep deletes leftovers of a killed process (they hold decrypted
         * archive bytes) but must skip these.
         */
        private val activeScanTempFiles: MutableSet<String> = ConcurrentHashMap.newKeySet()

        fun isActiveScanTempFile(file: File): Boolean =
            activeScanTempFiles.contains(file.absolutePath)
    }

    // ── Opt-in timing (see PerfLog / VeLog) ─────────────────────────────────
    // Active only while "Debug logging" is on; otherwise each of these is one volatile read. Rows show up in the
    // `VE_PERF` window summary as `[native] archive.<name>`; `[archive-kt]` lines are one per operation. The
    // native engine's own lines (`[archive-native]`) come out under the same tag. Only counts, sizes and
    // durations are logged, never a path or a name.

    private inline fun <T> timed(name: String, block: () -> T): T {
        val t0 = PerfLog.begin()
        try {
            return block()
        } finally {
            PerfLog.end(name, t0)
        }
    }

    /**
     * `ioExecutor.execute`, plus how long the task waited in the queue before it started
     * (`archive.queue_wait.<label>`). Same label for `return@execute` as the plain call.
     */
    private fun ExecutorService.execute(label: String, task: () -> Unit) {
        val enqueuedAt = PerfLog.begin()
        execute {
            PerfLog.end("archive.queue_wait.$label", enqueuedAt)
            task()
        }
    }

    /**
     * Copies an archive out of a folder vault (gocryptfs, Cryptomator, CryFS) into [dest]. Those vaults have no
     * stream the native engine can read, so every scan, single-entry extract and preview copies the WHOLE archive
     * first; the size and the time of that copy are what this logs.
     */
    private fun stageVaultArchive(kind: String, volId: Int, vaultPath: String, dest: File, opId: Int = 0): Boolean {
        val t0 = PerfLog.begin()
        val ok = ContainerFileSystem.extractToFile(volId, vaultPath, dest.absolutePath, opId)
        if (t0 != 0L) {
            val micros = (System.nanoTime() - t0) / 1_000L
            PerfLog.record("archive.stage_copy.$kind", micros)
            VeLog.i(PERF_TAG) {
                "[archive-kt] stage-copy kind=$kind ok=$ok bytes=${dest.length()} ms=${micros / 1000.0}"
            }
        }
        return ok
    }

    /**
     * An archive inside a folder vault, opened for the native engine in place: the engine reads it through the vault's
     * own session, at whatever offsets it needs, instead of this class copying the whole archive out first (which
     * [stageVaultArchive] still does when this cannot be used). [fd] goes where a file descriptor goes in the
     * `NativeEngine.archive*Fd*` calls; close it when the call is over.
     */
    private class FolderVaultArchiveInput(val fd: Int) : AutoCloseable {
        override fun close() {
            runCatching { NativeEngine.archiveCloseFolderVaultInputNative(fd) }
        }
    }

    /** The in-place input for [vaultPath] in the folder vault [volId], or null when the caller must stage a copy. */
    private fun openFolderVaultInput(kind: String, volId: Int, vaultPath: String): FolderVaultArchiveInput? {
        val handle = (VaultBackendRegistry.get(volId) as? NativeVaultSession)?.nativeHandle() ?: return null
        if (handle == 0L) return null
        val t0 = PerfLog.begin()
        val fd = try {
            NativeEngine.archiveOpenFolderVaultInputNative(handle, vaultPath)
        } catch (e: UnsatisfiedLinkError) {
            VeLog.w(TAG) { "folder-vault archive input unavailable: ${e.message}" }
            -1
        }
        if (t0 != 0L) {
            val micros = (System.nanoTime() - t0) / 1_000L
            PerfLog.record("archive.vault_input_open.$kind", micros)
            VeLog.i(PERF_TAG) { "[archive-kt] vault-input kind=$kind ok=${fd <= -2} ms=${micros / 1000.0}" }
        }
        return if (fd <= -2) FolderVaultArchiveInput(fd) else null
    }

    /** Securely removes one temporary file created for archive preview.
     *
     * Dart can only request files immediately below this app's cache directory
     * with the dedicated prefix; canonical paths prevent symlinks or `..`
     * components from widening that boundary.
     */
    fun handleArchiveDiscardBrowseFile(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        if (path.isNullOrEmpty()) {
            result.invalidArgs("path required")
            return
        }

        ioExecutor.execute {
            try {
                val cacheDir = activity.cacheDir.canonicalFile
                val file = File(path).canonicalFile
                val isAllowed = file.parentFile == cacheDir &&
                    file.name.startsWith("archive_browse_")
                if (!isAllowed) {
                    result.errorOnUi(activity, "INVALID_PREVIEW_PATH", "Not an archive preview file", null)
                    return@execute
                }
                val deleted = SecureFileWipe.secureDeleteFile(file)
                result.successOnUi(activity, deleted)
            } catch (e: Exception) {
                nativeOps.failOnUi(e, result)
            }
        }
    }

    /**
     * Streams one archive entry to a private cache file for the in-app PDF or
     * media viewer. Keeping the copy native avoids allocating an entire movie
     * as a Dart byte array, while the temporary source archive and the output
     * are both securely wiped on their respective cleanup paths.
     */
    fun handleArchiveStageBrowseEntry(call: MethodCall, result: MethodChannel.Result) {
        val filePath = call.argument<String>("filePath") ?: call.argument<String>("localUri")
        val vaultPath = call.argument<String>("vaultPath")
        val targetIndex = call.argument<Number>("targetIndex")?.toInt() ?: -1
        val passphrase = call.argument<String>("passphrase")
        val entryName = call.argument<String>("entryName") ?: "archive_entry.bin"

        if (filePath.isNullOrEmpty() || targetIndex < 0) {
            result.invalidArgs("filePath/localUri and targetIndex >= 0 required")
            return
        }

        ioExecutor.execute("stage_browse") {
            var archivePfd: ParcelFileDescriptor? = null
            var previewPfd: ParcelFileDescriptor? = null
            var sourceArchive: File? = null
            var previewFile: File? = null
            var vaultInput: FolderVaultArchiveInput? = null
            try {
                val openedArchivePfd: ParcelFileDescriptor? = if (vaultPath != null) {
                    val volId = ContainerSessionRegistry.getVolumeIdByUri(filePath)
                    when {
                        volId != null -> {
                            val direct = if (VaultBackendRegistry.get(volId) != null) {
                                openFolderVaultInput("browse", volId, vaultPath)
                            } else {
                                null
                            }
                            if (direct != null) {
                                // Read in place: no copy of the archive to stage or wipe.
                                vaultInput = direct
                                null
                            } else {
                                val temp = File.createTempFile(
                                    "archive_browse_source_",
                                    ".tmp",
                                    activity.cacheDir,
                                )
                                sourceArchive = temp
                                if (!stageVaultArchive("browse", volId, vaultPath, temp)) {
                                    throw java.io.IOException("Failed to read in-vault archive")
                                }
                                ParcelFileDescriptor.open(temp, ParcelFileDescriptor.MODE_READ_ONLY)
                            }
                        }
                        filePath.startsWith("content://") -> {
                            val treeUri = Uri.parse(filePath)
                            val documentUri = activity.safStorageManager.getDocumentUri(treeUri, vaultPath)
                                ?: throw java.io.FileNotFoundException("Archive file not found in SAF storage")
                            activity.contentResolver.openFileDescriptor(documentUri, "r")
                                ?: throw java.io.IOException("Could not open archive descriptor")
                        }
                        else -> {
                            val archiveFile = if (vaultPath.isEmpty()) File(filePath) else File(filePath, vaultPath)
                            if (!archiveFile.exists()) {
                                throw java.io.FileNotFoundException("Archive file not found")
                            }
                            ParcelFileDescriptor.open(archiveFile, ParcelFileDescriptor.MODE_READ_ONLY)
                        }
                    }
                } else {
                    val localArchive = LocalFilePaths.fileOrNull(filePath)
                    if (localArchive != null) {
                        if (!localArchive.exists()) {
                            throw java.io.FileNotFoundException("Archive file not found")
                        }
                        ParcelFileDescriptor.open(localArchive, ParcelFileDescriptor.MODE_READ_ONLY)
                    } else {
                        val documentUri = activity.safStorageManager.resolveDocumentUriFromTreePath(filePath) ?: Uri.parse(filePath)
                        activity.contentResolver.openFileDescriptor(documentUri, "r")
                            ?: throw java.io.IOException("Could not open archive descriptor")
                    }
                }
                archivePfd = openedArchivePfd
                val sourceFd = vaultInput?.fd
                    ?: openedArchivePfd?.fd
                    ?: throw java.io.IOException("Could not open archive")

                val safeName = entryName.replace('\\', '/').substringAfterLast('/')
                    .replace(Regex("[^A-Za-z0-9._ -]"), "_")
                    .takeLast(80)
                    .ifEmpty { "archive_entry.bin" }
                val stagedPreviewFile = File.createTempFile(
                    "archive_browse_",
                    "_$safeName",
                    activity.cacheDir,
                )
                previewFile = stagedPreviewFile
                val openedPreviewPfd = ParcelFileDescriptor.open(
                    stagedPreviewFile,
                    ParcelFileDescriptor.MODE_CREATE or
                        ParcelFileDescriptor.MODE_TRUNCATE or
                        ParcelFileDescriptor.MODE_READ_WRITE,
                )
                previewPfd = openedPreviewPfd

                val stageT0 = PerfLog.begin()
                val staged = NativeEngine.archiveExtractFdEntryToFdNative(
                    sourceFd,
                    targetIndex,
                    passphrase,
                    openedPreviewPfd.fd,
                )
                PerfLog.end("archive.native.stage_browse", stageT0)
                val status = (staged?.get("status") as? Number)?.toInt()
                if (status != 0) {
                    val error = staged?.get("errorMessage") as? String
                    runCatching { openedPreviewPfd.close() }
                    previewPfd = null
                    SecureFileWipe.secureDeleteFile(stagedPreviewFile)
                    previewFile = null
                    activity.runOnUiThread {
                        result.success(
                            mapOf(
                                "status" to (status ?: 4),
                                "errorMessage" to (error ?: "Failed to extract archive entry"),
                            ),
                        )
                    }
                    return@execute
                }

                openedPreviewPfd.fileDescriptor.sync()
                openedPreviewPfd.close()
                previewPfd = null
                result.successOnUi(activity, mapOf("status" to 0, "path" to stagedPreviewFile.canonicalPath))
            } catch (e: Exception) {
                runCatching { previewPfd?.close() }
                previewPfd = null
                previewFile?.let { SecureFileWipe.secureDeleteFile(it) }
                nativeOps.failOnUi(e, result)
            } finally {
                runCatching { previewPfd?.close() }
                runCatching { archivePfd?.close() }
                vaultInput?.close()
                sourceArchive?.let { timed("archive.wipe_temp.browse_source") { SecureFileWipe.secureDeleteFile(it) } }
            }
        }
    }

    fun handleArchiveScanVault(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("filePath")
        val vaultPath = call.argument<String>("vaultPath")
        val passphrase = call.argument<String>("passphrase")

        if (uriString.isNullOrEmpty() || vaultPath == null) {
            result.invalidArgs("filePath and vaultPath required")
            return
        }

        val volId = ContainerSessionRegistry.getVolumeIdByUri(uriString)
        if (volId == null) {
            val unmounted = unmountedArchive(uriString, vaultPath)
            if (unmounted == null) {
                result.error("NOT_MOUNTED", "Container not mounted", null)
                return
            }
            ioExecutor.execute("scan_vault") {
                var pfd: ParcelFileDescriptor? = null
                try {
                    pfd = openUnmountedArchive(unmounted)
                    val scanT0 = PerfLog.begin()
                    val scanResult = NativeEngine.archiveScanFdNative(pfd.fd, passphrase)
                    PerfLog.end("archive.native.scan_fd", scanT0)
                    nativeOps.replyOrErrorOnUi(result, scanResult, "ARCHIVE_ERROR", "Failed to scan archive")
                } catch (e: Exception) {
                    nativeOps.failOnUi(e, result)
                } finally {
                    runCatching { pfd?.close() }
                }
            }
            return
        }

        val isFolderVault = VaultBackendRegistry.get(volId) != null

        ioExecutor.execute("scan_vault") {
            val vaultInput = if (isFolderVault) openFolderVaultInput("scan", volId, vaultPath) else null
            if (vaultInput != null) {
                try {
                    val scanT0 = PerfLog.begin()
                    val scanResult = NativeEngine.archiveScanFdNative(vaultInput.fd, passphrase)
                    PerfLog.end("archive.native.scan_vault_direct", scanT0)
                    nativeOps.replyOrErrorOnUi(result, scanResult, "ARCHIVE_ERROR", "Failed to scan in-vault archive")
                } catch (e: Exception) {
                    nativeOps.failOnUi(e, result)
                } finally {
                    vaultInput.close()
                }
            } else if (isFolderVault) {
                val tempFile = File.createTempFile("arch_scan_", ".tmp", activity.cacheDir)
                activeScanTempFiles.add(tempFile.absolutePath)
                var pfd: ParcelFileDescriptor? = null
                try {
                    val extracted = stageVaultArchive("scan", volId, vaultPath, tempFile)
                    if (!extracted) {
                        result.errorOnUi(activity, "ARCHIVE_ERROR", "Failed to read in-vault archive", null)
                        return@execute
                    }
                    pfd = ParcelFileDescriptor.open(tempFile, ParcelFileDescriptor.MODE_READ_ONLY)
                    val scanT0 = PerfLog.begin()
                    val scanResult = NativeEngine.archiveScanFdNative(pfd.fd, passphrase)
                    PerfLog.end("archive.native.scan_fd", scanT0)
                    nativeOps.replyOrErrorOnUi(result, scanResult, "ARCHIVE_ERROR", "Failed to scan in-vault archive")
                } catch (e: Exception) {
                    nativeOps.failOnUi(e, result)
                } finally {
                    runCatching { pfd?.close() }
                    timed("archive.wipe_temp.scan") { SecureFileWipe.secureDeleteFile(tempFile) }
                    activeScanTempFiles.remove(tempFile.absolutePath)
                }
            } else {
                try {
                    val scanResult = timed("archive.native.scan_vault") { NativeEngine.archiveScanVaultNative(volId, vaultPath, passphrase) }
                    nativeOps.replyOrErrorOnUi(result, scanResult, "ARCHIVE_ERROR", "Failed to scan in-vault archive")
                } catch (e: Exception) {
                    nativeOps.failOnUi(e, result)
                }
            }
        }
    }

    /** Hands an extracted archive entry to Dart (on the main thread).
     *
     *  The whole entry travels as one `byte[]`, and the platform-channel
     *  codec then copies it into a `ByteArrayOutputStream` that grows by
     *  doubling -- so a ~100 MB entry needs a ~210 MB allocation on top of the
     *  array itself, far beyond the app's 256 MB Java heap limit. That
     *  `OutOfMemoryError` is thrown from inside `result.success()` on the main
     *  thread and, being an Error, used to kill the app. Turn it into a normal
     *  channel error instead. Large entries should go through
     *  `handleArchiveStageBrowseEntry` (streams to a file) rather than here. */
    private fun deliverExtractedEntry(
        result: MethodChannel.Result,
        entry: Map<String, Any>?,
        failureMessage: String,
    ) {
        if (entry == null) {
            result.error("EXTRACT_FAILED", failureMessage, null)
            return
        }
        try {
            timed("archive.deliver_entry") { result.success(entry) }
        } catch (e: OutOfMemoryError) {
            VeLog.w(TAG) { "Archive entry too large to send over the platform channel" }
            result.error("OUT_OF_MEMORY", "Archive entry is too large to load into memory", null)
        }
    }

    /** Reports an `OutOfMemoryError` raised while extracting an entry. */
    private fun reportEntryOutOfMemory(result: MethodChannel.Result) {
        VeLog.w(TAG) { "Out of memory extracting archive entry" }
        result.errorOnUi(activity, "OUT_OF_MEMORY", "Archive entry is too large to load into memory", null)
    }

    /** An archive that is reached by path or SAF document instead of through a mounted container. */
    private sealed interface UnmountedArchive {
        class SafDocument(val treeUri: String, val vaultPath: String) : UnmountedArchive
        class LocalFile(val file: File) : UnmountedArchive
    }

    /** How to reach `uriString`/`vaultPath` when no container is mounted for it; null if it can't be reached. */
    private fun unmountedArchive(uriString: String, vaultPath: String): UnmountedArchive? {
        if (uriString.startsWith("content://")) return UnmountedArchive.SafDocument(uriString, vaultPath)
        // A plain device path (Decoy mode).
        val file = if (vaultPath.isEmpty()) File(uriString) else File(uriString, vaultPath)
        return if (file.exists()) UnmountedArchive.LocalFile(file) else null
    }

    /** Opens [archive] for reading; throws [ChannelException] when a SAF document is missing or unreadable. */
    private fun openUnmountedArchive(archive: UnmountedArchive): ParcelFileDescriptor = when (archive) {
        is UnmountedArchive.SafDocument -> {
            val docUri = activity.safStorageManager.getDocumentUri(Uri.parse(archive.treeUri), archive.vaultPath)
                ?: throw ChannelException("NOT_FOUND", "Archive file not found in SAF storage")
            activity.contentResolver.openFileDescriptor(docUri, "r")
                ?: throw ChannelException("IO_ERROR", "Could not open archive descriptor")
        }
        is UnmountedArchive.LocalFile ->
            ParcelFileDescriptor.open(archive.file, ParcelFileDescriptor.MODE_READ_ONLY)
    }

    /** Opens a local archive for the "local" handlers: a device path, a SAF tree path or a document URI. */
    private fun openLocalArchive(pathOrUri: String): ParcelFileDescriptor {
        val localArchive = LocalFilePaths.fileOrNull(pathOrUri)
        val pfd = if (localArchive != null) {
            ParcelFileDescriptor.open(localArchive, ParcelFileDescriptor.MODE_READ_ONLY)
        } else {
            val docUri = activity.safStorageManager.resolveDocumentUriFromTreePath(pathOrUri) ?: Uri.parse(pathOrUri)
            activity.contentResolver.openFileDescriptor(docUri, "r")
        }
        return pfd ?: throw ChannelException("FILE_NOT_FOUND", "Could not open archive file")
    }

    /**
     * Opens the source archive of a bulk extraction: a device path or a document URI. Unlike
     * [openLocalArchive] it does not resolve SAF tree paths; the bulk handler never has needed to.
     */
    private fun openBulkSourceArchive(filePath: String): ParcelFileDescriptor {
        val localArchive = LocalFilePaths.fileOrNull(filePath)
        val pfd = if (localArchive != null) {
            ParcelFileDescriptor.open(localArchive, ParcelFileDescriptor.MODE_READ_ONLY)
        } else {
            activity.contentResolver.openFileDescriptor(Uri.parse(filePath), "r")
        }
        return pfd ?: throw ChannelException("FILE_NOT_FOUND", "Could not open archive file")
    }

    /** The archive a bulk call reads: a real descriptor, or a folder-vault input. [fd] is what the native call takes. */
    private class BulkSource(val fd: Int, private val onClose: () -> Unit) : AutoCloseable {
        override fun close() {
            runCatching { onClose() }
        }
    }

    private fun ParcelFileDescriptor.asBulkSource() = BulkSource(fd) { close() }

    /**
     * Opens an archive that lives inside a mounted folder vault for a bulk call. The engine reads it in place through
     * the vault's session when it can ([openFolderVaultInput]); otherwise the archive is copied to a cache file first.
     * [stage] receives that cache file as soon as it exists, so the caller can wipe it even when this throws (it is
     * not called when the archive is read in place). The caller owns the returned source and closes it.
     */
    private fun openBulkSourceFromVault(
        volId: Int,
        vaultPath: String,
        opId: Int,
        stage: (File) -> Unit,
    ): BulkSource {
        val direct = openFolderVaultInput("bulk", volId, vaultPath)
        if (direct != null) return BulkSource(direct.fd) { direct.close() }
        val temp = File.createTempFile("arch_bulk_src_", ".tmp", activity.cacheDir)
        stage(temp)
        val ok = stageVaultArchive("bulk", volId, vaultPath, temp, opId)
        if (!ok || !temp.exists()) throw ChannelException("EXTRACT_FAILED", "Failed to read archive from vault")
        return ParcelFileDescriptor.open(temp, ParcelFileDescriptor.MODE_READ_ONLY).asBulkSource()
    }

    fun handleArchiveExtractVaultEntry(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("filePath")
        val vaultPath = call.argument<String>("vaultPath")
        val targetIndex = call.argument<Number>("targetIndex")?.toInt() ?: -1
        val passphrase = call.argument<String>("passphrase")

        if (uriString.isNullOrEmpty() || vaultPath == null || targetIndex < 0) {
            result.invalidArgs("filePath, vaultPath, and targetIndex >= 0 required")
            return
        }

        val volId = ContainerSessionRegistry.getVolumeIdByUri(uriString)
        if (volId == null) {
            val unmounted = unmountedArchive(uriString, vaultPath)
            if (unmounted == null) {
                result.error("NOT_MOUNTED", "Container not mounted", null)
                return
            }
            ioExecutor.execute("extract_entry") {
                var pfd: ParcelFileDescriptor? = null
                try {
                    pfd = openUnmountedArchive(unmounted)
                    val entryT0 = PerfLog.begin()
                    val bytes = NativeEngine.archiveExtractFdEntryNative(pfd.fd, targetIndex, passphrase)
                    PerfLog.end("archive.native.extract_entry_fd", entryT0)
                    activity.runOnUiThread { deliverExtractedEntry(result, bytes, "Failed to extract archive entry") }
                } catch (e: OutOfMemoryError) {
                    reportEntryOutOfMemory(result)
                } catch (e: Exception) {
                    nativeOps.failOnUi(e, result)
                } finally {
                    runCatching { pfd?.close() }
                }
            }
            return
        }

        val isFolderVault = VaultBackendRegistry.get(volId) != null

        ioExecutor.execute("extract_entry") {
            val vaultInput = if (isFolderVault) openFolderVaultInput("extract_entry", volId, vaultPath) else null
            if (vaultInput != null) {
                try {
                    val entryT0 = PerfLog.begin()
                    val bytes = NativeEngine.archiveExtractFdEntryNative(vaultInput.fd, targetIndex, passphrase)
                    PerfLog.end("archive.native.extract_entry_vault_direct", entryT0)
                    activity.runOnUiThread { deliverExtractedEntry(result, bytes, "Failed to extract archive entry") }
                } catch (e: OutOfMemoryError) {
                    reportEntryOutOfMemory(result)
                } catch (e: Exception) {
                    nativeOps.failOnUi(e, result)
                } finally {
                    vaultInput.close()
                }
            } else if (isFolderVault) {
                val tempFile = File.createTempFile("arch_ext_entry_", ".tmp", activity.cacheDir)
                var pfd: ParcelFileDescriptor? = null
                try {
                    val extracted = stageVaultArchive("extract_entry", volId, vaultPath, tempFile)
                    if (!extracted) {
                        result.errorOnUi(activity, "EXTRACT_FAILED", "Failed to read in-vault archive", null)
                        return@execute
                    }
                    pfd = ParcelFileDescriptor.open(tempFile, ParcelFileDescriptor.MODE_READ_ONLY)
                    val entryT0 = PerfLog.begin()
                    val bytes = NativeEngine.archiveExtractFdEntryNative(pfd.fd, targetIndex, passphrase)
                    PerfLog.end("archive.native.extract_entry_fd", entryT0)
                    activity.runOnUiThread { deliverExtractedEntry(result, bytes, "Failed to extract archive entry") }
                } catch (e: OutOfMemoryError) {
                    reportEntryOutOfMemory(result)
                } catch (e: Exception) {
                    nativeOps.failOnUi(e, result)
                } finally {
                    runCatching { pfd?.close() }
                    timed("archive.wipe_temp.extract_entry") { SecureFileWipe.secureDeleteFile(tempFile) }
                }
            } else {
                try {
                    val bytes = timed("archive.native.extract_entry_vault") { NativeEngine.archiveExtractVaultEntryNative(volId, vaultPath, targetIndex, passphrase) }
                    activity.runOnUiThread { deliverExtractedEntry(result, bytes, "Failed to extract archive entry") }
                } catch (e: OutOfMemoryError) {
                    reportEntryOutOfMemory(result)
                } catch (e: Exception) {
                    nativeOps.failOnUi(e, result)
                }
            }
        }
    }

    private class ArchiveSelection(val indices: IntArray, val destRelPaths: Array<String>)

    /**
     * The optional "extract only these entries" arguments of the bulk extract call: scan indices and the destination
     * of each (relative to the destination folder), in one pass over the archive. `success(null)` = not given, the
     * whole archive (or sub-path) is extracted. The two lists must come together and match, so a malformed call is
     * refused instead of extracting more than was asked for.
     */
    private fun readArchiveSelection(call: MethodCall): Result<ArchiveSelection?> {
        val indices = call.argument<List<Number>>("entryIndices")?.map { it.toInt() }
        val dests = call.argument<List<String>>("destRelPaths")
        if (indices.isNullOrEmpty() && dests.isNullOrEmpty()) return Result.success(null)
        if (indices == null || dests == null || indices.size != dests.size) {
            return Result.failure(
                IllegalArgumentException("entryIndices and destRelPaths must be given together and have the same length")
            )
        }
        return Result.success(ArchiveSelection(indices.toIntArray(), dests.toTypedArray()))
    }

    fun handleArchiveExtractVaultAll(call: MethodCall, result: MethodChannel.Result) {
        val filePath = call.argument<String>("filePath") ?: call.argument<String>("localUri")
        val vaultPath = call.argument<String>("vaultPath")
        val destUri = call.argument<String>("destUri") ?: filePath
        val destDirPath = call.argument<String>("destDirPath") ?: ""
        val subPath = call.argument<String>("subPath")
        val passphrase = call.argument<String>("passphrase")
        val opId = call.argument<Number>("opId")?.toInt() ?: 0
        val selection = readArchiveSelection(call).getOrElse {
            result.invalidArgs(it.message ?: "invalid entry selection")
            return
        }
        val selectionIndexArray = selection?.indices
        val selectionDestArray = selection?.destRelPaths

        if (filePath.isNullOrEmpty() || destUri.isNullOrEmpty()) {
            result.invalidArgs("filePath and destUri required")
            return
        }

        val destVolId = ContainerSessionRegistry.getVolumeIdByUri(destUri)
        val srcVolId = if (!vaultPath.isNullOrEmpty()) ContainerSessionRegistry.getVolumeIdByUri(filePath) else null

        // ── Destination is a local storage directory (Decoy Mode) ───────────
        if (destVolId == null) {
            val targetFolder = if (destDirPath.isEmpty()) File(destUri) else File(destUri, destDirPath)
            targetFolder.mkdirs()

            ioExecutor.execute("extract_all") {
                var tempArchiveFile: File? = null
                var pfd: BulkSource? = null
                try {
                    pfd = if (srcVolId != null && !vaultPath.isNullOrEmpty()) {
                        openBulkSourceFromVault(srcVolId, vaultPath, opId) { tempArchiveFile = it }
                    } else {
                        openBulkSourceArchive(filePath).asBulkSource()
                    }

                    val localT0 = PerfLog.begin()
                    val extractResult = NativeEngine.archiveExtractFdToLocalDirNative(
                        pfd.fd, targetFolder.absolutePath, subPath, passphrase, opId,
                        selectionIndexArray, selectionDestArray
                    )
                    PerfLog.end("archive.native.bulk_fd_to_local_dir", localT0)
                    nativeOps.replyOrErrorOnUi(result, extractResult, "EXTRACT_FAILED", "Failed to bulk extract archive to local storage")
                } catch (e: Exception) {
                    nativeOps.failOnUi(e, result)
                } finally {
                    runCatching { pfd?.close() }
                    tempArchiveFile?.let { timed("archive.wipe_temp.bulk_source") { SecureFileWipe.secureDeleteFile(it) } }
                }
            }
            return
        }

        val srcIsFolderVault = srcVolId != null && VaultBackendRegistry.get(srcVolId) != null
        val destIsFolderVault = VaultBackendRegistry.get(destVolId) != null

        if (!srcIsFolderVault && !destIsFolderVault) {
            ioExecutor.execute("extract_all") {
                var pfd: ParcelFileDescriptor? = null
                try {
                    // Covers vault->vault and device file->vault alike (the latter includes opening the file).
                    val bulkT0 = PerfLog.begin()
                    val extractResult = if (!vaultPath.isNullOrEmpty()) {
                        NativeEngine.archiveExtractVaultAllNative(
                            srcVolId!!, vaultPath, destDirPath, subPath, passphrase, opId,
                            selectionIndexArray, selectionDestArray
                        )
                    } else {
                        pfd = openBulkSourceArchive(filePath)

                        NativeEngine.archiveExtractFdToVaultNative(
                            pfd.fd, destVolId, destDirPath, subPath, passphrase, opId,
                            selectionIndexArray, selectionDestArray
                        )
                    }
                    PerfLog.end("archive.native.bulk_direct", bulkT0)

                    nativeOps.replyOrErrorOnUi(result, extractResult, "EXTRACT_FAILED", "Failed to bulk extract archive")
                } catch (e: Exception) {
                    nativeOps.failOnUi(e, result)
                } finally {
                    runCatching { pfd?.close() }
                }
            }
            return
        }

        // Handling folder vault on either source or destination
        ioExecutor.execute("extract_all") {
            var tempArchiveFile: File? = null
            var tempExtractDir: File? = null
            var pfd: BulkSource? = null
            try {
                pfd = if (!vaultPath.isNullOrEmpty()) {
                    openBulkSourceFromVault(srcVolId!!, vaultPath, opId) { tempArchiveFile = it }
                } else {
                    openBulkSourceArchive(filePath).asBulkSource()
                }

                if (!destIsFolderVault) {
                    val vaultT0 = PerfLog.begin()
                    val extractResult = NativeEngine.archiveExtractFdToVaultNative(
                        pfd.fd, destVolId, destDirPath, subPath, passphrase, opId,
                        selectionIndexArray, selectionDestArray
                    )
                    PerfLog.end("archive.native.bulk_fd_to_vault", vaultT0)
                    nativeOps.replyOrErrorOnUi(result, extractResult, "EXTRACT_FAILED", "Failed to bulk extract archive")
                } else {
                    val extDir = File(activity.cacheDir, "arch_bulk_ext_${System.nanoTime()}").apply { mkdirs() }
                    tempExtractDir = extDir
                    val tempDirT0 = PerfLog.begin()
                    val extractResult = NativeEngine.archiveExtractFdToLocalDirNative(
                        pfd.fd, extDir.absolutePath, subPath, passphrase, opId,
                        selectionIndexArray, selectionDestArray
                    )
                    PerfLog.end("archive.native.bulk_fd_to_temp_dir", tempDirT0)

                    val tempStatus = (extractResult?.get("status") as? Number)?.toInt()
                    if (tempStatus == ARCHIVE_STATUS_NO_SPACE) {
                        // The device ran out of room for the temporary copy (not the vault). Reported as its own
                        // status so the app stops instead of retrying file by file, with a message that says whose
                        // space it was.
                        val noSpace = mapOf<String, Any>(
                            "status" to ARCHIVE_STATUS_NO_SPACE,
                            "extractedCount" to 0,
                            "errorMessage" to "not enough free device storage for the temporary copy",
                        )
                        result.successOnUi(activity, noSpace)
                        return@execute
                    }
                    if (extractResult == null || tempStatus != 0) {
                        activity.runOnUiThread {
                            val msg = extractResult?.get("errorMessage") as? String ?: "Failed to extract archive"
                            result.error("EXTRACT_FAILED", msg, null)
                        }
                        return@execute
                    }

                    val importResult = importExtractedTreeIntoFolderVault(extDir, destVolId, destDirPath, opId)
                    result.successOnUi(activity, importResult)
                }
            } catch (e: Exception) {
                nativeOps.failOnUi(e, result)
            } finally {
                runCatching { pfd?.close() }
                tempArchiveFile?.let { timed("archive.wipe_temp.bulk_source") { SecureFileWipe.secureDeleteFile(it) } }
                tempExtractDir?.let { dir ->
                    timed("archive.wipe_temp.bulk_extract_dir") {
                        dir.walkBottomUp().forEach { f ->
                            if (f.isFile) SecureFileWipe.secureDeleteFile(f) else f.delete()
                        }
                    }
                }
            }
        }
    }

    /**
     * Moves what the engine extracted into [extDir] (a temporary folder on the device) into the folder vault
     * [destVolId] under [destDirPath], file by file, and answers with the result map the extract-all call returns:
     * status 0 when everything was imported, [ARCHIVE_STATUS_NO_SPACE] when the vault filled up (the import stops
     * there), [ARCHIVE_STATUS_IO_ERROR] when some file was refused for another reason.
     */
    private fun importExtractedTreeIntoFolderVault(
        extDir: File,
        destVolId: Int,
        destDirPath: String,
        opId: Int,
    ): Map<String, Any> {
        val targetBase = destDirPath.trim('/')
        var importedCount = 0
        var failedCount = 0
        var vaultFull = false
        // Folders already created in this import: each is created once, not once per file per path
        // segment (a tree of 2000 files used to cost tens of thousands of createDirectory calls).
        val ensuredDirs = HashSet<String>()
        // A folder only counts as made once the vault says it exists, and a folder that could not be made is tried
        // once more (by the next file that needs it) before the files under it are given up on: one failed
        // createDirectory must not silently fail every file in that folder, nor be retried for every one of them.
        val dirAttempts = HashMap<String, Int>()
        var dirFailures = 0
        // Debug-logging counters (no paths): what the per-file import into the folder vault costs.
        val importT0 = PerfLog.begin()
        var importDirs = 0
        var createDirCalls = 0
        val distinctDirs = if (importT0 != 0L) HashSet<String>() else null
        fun ensureDir(path: String): Boolean {
            if (path in ensuredDirs) return true
            val attempts = dirAttempts[path] ?: 0
            if (attempts >= 2) return false
            dirAttempts[path] = attempts + 1
            createDirCalls++
            distinctDirs?.add(path)
            val made = timed("archive.import.create_dir") { ContainerFileSystem.createDirectory(destVolId, path) } ||
                ContainerFileSystem.listDirectory(destVolId, path) != null
            if (made) ensuredDirs.add(path) else dirFailures++
            return made
        }
        // The extracted entries carry the times their archive records (the native extractor sets them
        // on the temp copy); a folder vault only gets them if they are applied while importing.
        // Folders are done last, deepest first, because adding files to a folder moves its own time.
        val dirTimes = mutableListOf<Pair<String, Long>>()
        ContainerFileSystem.beginBatchWrite(destVolId)
        try {
            for (file in extDir.walkTopDown()) {
                if (file == extDir) continue
                val rel = file.relativeTo(extDir).path.replace('\\', '/')
                val targetPath = if (targetBase.isEmpty()) rel else "$targetBase/$rel"
                val modifiedSecs = file.lastModified() / 1000L
                if (file.isDirectory) {
                    importDirs++
                    ensureDir(targetPath)
                    if (modifiedSecs > 0) dirTimes.add(targetPath to modifiedSecs)
                } else {
                    val parent = targetPath.substringBeforeLast('/', "")
                    var dirsReady = true
                    if (parent.isNotEmpty()) {
                        var cur = ""
                        for (segment in parent.split('/')) {
                            cur = if (cur.isEmpty()) segment else "$cur/$segment"
                            if (!ensureDir(cur)) {
                                dirsReady = false
                                break
                            }
                        }
                    }
                    if (!dirsReady) {
                        failedCount++
                        continue
                    }
                    if (timed("archive.import.write_back") { ContainerFileSystem.writeBackFile(destVolId, targetPath, file.absolutePath, opId) }) {
                        timed("archive.import.finish_write") { ContainerFileSystem.finishWrite(destVolId, targetPath) }
                        if (modifiedSecs > 0) {
                            timed("archive.import.set_mtime") { ContainerFileSystem.setLastModifiedTime(destVolId, targetPath, modifiedSecs) }
                        }
                        importedCount++
                    } else if (destinationOutOfSpace(destVolId, file.length())) {
                        // Every further file would fail the same way: stop here instead of trying
                        // (and failing) for the rest of the archive.
                        vaultFull = true
                        break
                    } else {
                        failedCount++
                    }
                }
            }
            for ((dirPath, dirSecs) in dirTimes.sortedByDescending { it.first.count { c -> c == '/' } }) {
                timed("archive.import.set_mtime") { ContainerFileSystem.setLastModifiedTime(destVolId, dirPath, dirSecs) }
            }
        } finally {
            timed("archive.import.end_batch") { ContainerFileSystem.endBatchWrite(destVolId) }
        }
        if (importT0 != 0L) {
            val importMs = (System.nanoTime() - importT0) / 1_000_000L
            VeLog.i(PERF_TAG) {
                "[archive-kt] folder-vault-import files=$importedCount failed=$failedCount dirs=$importDirs " +
                    "create_dir_calls=$createDirCalls dir_failures=$dirFailures distinct_dirs=${distinctDirs?.size} ms=$importMs"
            }
        }

        // A file the vault refused used to be skipped silently and the run still reported success.
        val resMap: Map<String, Any> = when {
            vaultFull -> mapOf<String, Any>(
                "status" to ARCHIVE_STATUS_NO_SPACE,
                "extractedCount" to importedCount,
                "errorMessage" to "not enough space at the destination",
            )
            failedCount > 0 -> mapOf<String, Any>(
                "status" to ARCHIVE_STATUS_IO_ERROR,
                "extractedCount" to importedCount,
                "errorMessage" to "$failedCount file(s) could not be written to the vault" +
                    if (dirFailures > 0) " ($dirFailures folder(s) could not be created)" else "",
            )
            else -> mapOf<String, Any>(
                "status" to 0,
                "extractedCount" to importedCount,
                "errorMessage" to "",
            )
        }
        return resMap
    }

    /**
     * True when the folder vault [volId] cannot take [fileSize] more bytes (plus [VAULT_SPACE_SLACK_BYTES]). Asked
     * only after a write has failed, to tell "the vault is full" from any other write failure. A vault that cannot
     * report its size is not blamed.
     */
    private fun destinationOutOfSpace(volId: Int, fileSize: Long): Boolean {
        val space = runCatching { ContainerFileSystem.getSpaceInfo(volId) }.getOrNull() ?: return false
        if (space.size < 2 || space[0] <= 0L) return false
        return space[1] < fileSize + VAULT_SPACE_SLACK_BYTES
    }

    fun handleArchiveScanLocal(call: MethodCall, result: MethodChannel.Result) {
        val pathOrUri = call.argument<String>("filePath") ?: call.argument<String>("localUri")
        val passphrase = call.argument<String>("passphrase")

        if (pathOrUri.isNullOrEmpty()) {
            result.invalidArgs("filePath or localUri required")
            return
        }

        ioExecutor.execute("scan_local") {
            var pfd: ParcelFileDescriptor? = null
            try {
                pfd = openLocalArchive(pathOrUri)
                val scanT0 = PerfLog.begin()
                val scanResult = NativeEngine.archiveScanFdNative(pfd.fd, passphrase)
                PerfLog.end("archive.native.scan_fd", scanT0)
                nativeOps.replyOrErrorOnUi(result, scanResult, "ARCHIVE_ERROR", "Failed to scan local archive")
            } catch (e: Exception) {
                nativeOps.failOnUi(e, result)
            } finally {
                runCatching { pfd?.close() }
            }
        }
    }

    fun handleArchiveExtractLocalEntry(call: MethodCall, result: MethodChannel.Result) {
        val pathOrUri = call.argument<String>("filePath") ?: call.argument<String>("localUri")
        val targetIndex = call.argument<Number>("targetIndex")?.toInt() ?: -1
        val passphrase = call.argument<String>("passphrase")

        if (pathOrUri.isNullOrEmpty() || targetIndex < 0) {
            result.invalidArgs("filePath/localUri and targetIndex >= 0 required")
            return
        }

        ioExecutor.execute("extract_local_entry") {
            var pfd: ParcelFileDescriptor? = null
            try {
                pfd = openLocalArchive(pathOrUri)
                val entryT0 = PerfLog.begin()
                val bytes = NativeEngine.archiveExtractFdEntryNative(pfd.fd, targetIndex, passphrase)
                PerfLog.end("archive.native.extract_entry_fd", entryT0)
                activity.runOnUiThread { deliverExtractedEntry(result, bytes, "Failed to extract local archive entry") }
            } catch (e: OutOfMemoryError) {
                reportEntryOutOfMemory(result)
            } catch (e: Exception) {
                nativeOps.failOnUi(e, result)
            } finally {
                runCatching { pfd?.close() }
            }
        }
    }

    /** Where the finished archive goes when it is not written into a vault: a device path or a document URI. */
    private fun archiveTargetPath(destFilePath: String?, destUri: String?, destVaultPath: String?): String? =
        destFilePath ?: if (!destUri.isNullOrEmpty() && !destVaultPath.isNullOrEmpty()) {
            File(destUri, destVaultPath).absolutePath
        } else {
            destUri
        }

    /** Opens [target] (a device path or a content:// URI) for writing, replacing what is there. */
    private fun openArchiveTarget(target: String): ParcelFileDescriptor? =
        if (LocalFilePaths.isContentUri(target)) {
            activity.contentResolver.openFileDescriptor(Uri.parse(target), "wt")
        } else {
            val file = LocalFilePaths.fileOrNull(target) ?: File(target)
            file.parentFile?.mkdirs()
            ParcelFileDescriptor.open(
                file,
                ParcelFileDescriptor.MODE_CREATE or ParcelFileDescriptor.MODE_WRITE_ONLY or ParcelFileDescriptor.MODE_TRUNCATE,
            )
        }

    /**
     * Opens where the direct (no folder vault involved) archive paths write the archive. A SAF
     * destination is written to a cache file first; [stage] gets that file as soon as it is chosen so
     * the caller can wipe it however this ends. Throws [ChannelException] for a missing or unopenable
     * destination; the caller owns the returned descriptor.
     */
    private fun openDirectArchiveDestination(
        destIsSaf: Boolean,
        destUri: String?,
        destVaultPath: String?,
        destFilePath: String?,
        stage: (File) -> Unit,
    ): ParcelFileDescriptor {
        val pfd = if (destIsSaf) {
            if (destUri.isNullOrEmpty() || destVaultPath.isNullOrEmpty()) {
                throw ChannelException("INVALID_ARGS", "Destination storage path required")
            }
            val temp = File(activity.cacheDir, "arch_out_${System.nanoTime()}.tmp")
            stage(temp)
            ParcelFileDescriptor.open(
                temp,
                ParcelFileDescriptor.MODE_CREATE or ParcelFileDescriptor.MODE_WRITE_ONLY or ParcelFileDescriptor.MODE_TRUNCATE,
            )
        } else {
            val target = archiveTargetPath(destFilePath, destUri, destVaultPath)
                ?: throw ChannelException("INVALID_ARGS", "Destination path or URI required")
            openArchiveTarget(target)
        }
        return pfd ?: throw ChannelException("IO_ERROR", "Could not open destination file descriptor")
    }

    /**
     * libarchive's 7-Zip writer (like its ISO writer) stages the archive in an
     * anonymous temporary file, because the 7z start header needs the final
     * header offset and CRC. It looks for the directory in $TMPDIR and otherwise
     * uses bionic's `/data/local/tmp`, which an app cannot write to, so 7z
     * creation fails there. Point it at the app's private cache directory.
     * The file is unlinked by libarchive as soon as it is created and, for a
     * password-protected archive, holds only ciphertext.
     */
    private fun pointNativeTempDirAtCache() {
        try {
            Os.setenv("TMPDIR", activity.cacheDir.absolutePath, true)
        } catch (e: ErrnoException) {
            VeLog.w(TAG, e) { "Could not set TMPDIR for native archive creation" }
        }
    }

    fun handleArchiveCreate(call: MethodCall, result: MethodChannel.Result) {
        pointNativeTempDirAtCache()
        val req = parseArchiveCreateRequest(call, result) ?: return
        when {
            req.splitSizeBytes > 0L -> createSplitArchive(result, req)
            !req.srcIsFolderVault && !req.destIsFolderVault -> createArchiveDirect(result, req)
            else -> createArchiveViaTemp(result, req)
        }
    }

    /** The validated arguments of `archiveCreate`. */
    private class ArchiveCreateRequest(
        val format: Int,
        val passphrase: String?,
        val encryptFilenames: Boolean,
        val compressionLevel: Int,
        val compressionMethod: Int,
        val opId: Int,
        val srcUri: String?,
        val srcPaths: List<String>,
        val entryNames: List<String>,
        val sourceModifiedSecs: LongArray,
        val destUri: String?,
        val destVaultPath: String?,
        val destFilePath: String?,
        val srcVolId: Int?,
        val destVolId: Int?,
        val srcIsSaf: Boolean,
        val destIsSaf: Boolean,
        val srcIsFolderVault: Boolean,
        val destIsFolderVault: Boolean,
        /** Above zero: write the archive as parts of at most this many bytes (ZIP / 7z only; the Dart side only offers it for those). */
        val splitSizeBytes: Long,
    )

    /** Reads and validates `archiveCreate`'s arguments; replies `INVALID_ARGS` and returns null when they do not add up. */
    private fun parseArchiveCreateRequest(call: MethodCall, result: MethodChannel.Result): ArchiveCreateRequest? {
        val format = call.argument<Number>("format")?.toInt() ?: 0
        val passphrase = call.argument<String>("passphrase")
        // 7z only: also encrypt the archive header, i.e. the file names.
        val encryptFilenames = call.argument<Boolean>("encryptFilenames") ?: false
        // 0 = store, 1..9 = fastest..smallest; -1 (absent) keeps the library default.
        val compressionLevel = call.argument<Number>("compressionLevel")?.toInt() ?: -1
        // 0 (absent) = the format's own codec; 1 = Deflate, 2 = LZMA, 3 = LZMA2. Which
        // ones a format accepts is decided by the native engine, which refuses the rest.
        val compressionMethod = call.argument<Number>("compressionMethod")?.toInt() ?: 0
        val opId = call.argument<Number>("opId")?.toInt() ?: 0

        val srcUri = call.argument<String>("srcUri")
        val rawSrcPaths = call.argument<List<String>>("srcPaths")
        val entryNames = call.argument<List<String>>("entryNames") ?: rawSrcPaths?.map { it.substringAfterLast("/") }
        val modifiedSecs = call.argument<List<Number>>("modifiedSecs")

        val destUri = call.argument<String>("destUri")
        val destVaultPath = call.argument<String>("destVaultPath")
        val destFilePath = call.argument<String>("destFilePath")

        if (rawSrcPaths.isNullOrEmpty() || entryNames == null || entryNames.size != rawSrcPaths.size) {
            result.invalidArgs("srcPaths and matching entryNames required")
            return null
        }
        if (modifiedSecs != null && modifiedSecs.size != rawSrcPaths.size) {
            result.invalidArgs("modifiedSecs must match srcPaths when provided")
            return null
        }
        val sourceModifiedSecs = (modifiedSecs ?: List(rawSrcPaths.size) { 0 }).map { it.toLong() }.toLongArray()

        val srcVolId = if (!srcUri.isNullOrEmpty()) ContainerSessionRegistry.getVolumeIdByUri(srcUri) else null
        val destVolId = if (!destUri.isNullOrEmpty()) ContainerSessionRegistry.getVolumeIdByUri(destUri) else null
        val srcIsSaf = srcVolId == null && srcUri?.startsWith("content://") == true
        val destIsSaf = destVolId == null && destUri?.startsWith("content://") == true
        if (destIsSaf && destVaultPath.isNullOrBlank()) {
            result.invalidArgs("Destination storage path required")
            return null
        }

        // Resolve source paths to absolute paths if source is on local disk
        val srcPaths = if (srcVolId == null && !srcUri.isNullOrEmpty() && !srcIsSaf) {
            rawSrcPaths.map { sp ->
                val f = File(sp)
                if (f.isAbsolute) sp else File(srcUri, sp).absolutePath
            }
        } else {
            rawSrcPaths
        }

        val srcIsFolderVault = srcVolId != null && VaultBackendRegistry.get(srcVolId) != null
        val destIsFolderVault = destVolId != null && VaultBackendRegistry.get(destVolId) != null
        val splitSizeBytes = call.argument<Number>("splitSizeBytes")?.toLong() ?: 0L

        return ArchiveCreateRequest(
            format, passphrase, encryptFilenames, compressionLevel, compressionMethod, opId,
            srcUri, srcPaths, entryNames, sourceModifiedSecs,
            destUri, destVaultPath, destFilePath,
            srcVolId, destVolId, srcIsSaf, destIsSaf, srcIsFolderVault, destIsFolderVault,
            splitSizeBytes,
        )
    }

    private class StagedSources(val paths: List<String>, val names: List<String>, val modifiedSecs: LongArray)

    /**
     * Extracts a folder vault's source files into a fresh cache directory for the native archiver.
     * Directory entries point at the directory itself; entries that fail to extract are skipped.
     * [onDirCreated] runs before anything is extracted, so the caller can wipe the directory even
     * when an extraction throws part-way.
     */
    private fun stageFolderVaultSources(req: ArchiveCreateRequest, onDirCreated: (File) -> Unit): StagedSources {
        val dir = File(activity.cacheDir, "arch_src_${System.nanoTime()}").apply { mkdirs() }
        onDirCreated(dir)
        val files = mutableListOf<String>()
        val names = mutableListOf<String>()
        val modified = mutableListOf<Long>()
        for (i in req.srcPaths.indices) {
            val en = req.entryNames[i]
            if (isDirectoryEntry(en)) {
                files.add(dir.absolutePath)
                names.add(en)
                modified.add(req.sourceModifiedSecs[i])
                continue
            }
            val tmp = File(dir, "f_${i}_${en.substringAfterLast('/')}")
            val ok = ContainerFileSystem.extractToFile(req.srcVolId!!, req.srcPaths[i], tmp.absolutePath, req.opId)
            if (ok && tmp.exists()) {
                files.add(tmp.absolutePath)
                names.add(en)
                modified.add(req.sourceModifiedSecs[i])
            }
        }
        return StagedSources(files, names, modified.toLongArray())
    }

    /** Neither side is a folder vault: stream native-to-native, staging in cache only for SAF sources and SAF/vault destinations. */
    private fun createArchiveDirect(result: MethodChannel.Result, req: ArchiveCreateRequest) {
        // Local copies: a smart cast on these only holds for local vals, not for properties reached through with(req).
        val passphrase = req.passphrase
        val srcUri = req.srcUri
        val destUri = req.destUri
        val destVaultPath = req.destVaultPath
        val destFilePath = req.destFilePath
        val srcVolId = req.srcVolId
        val destVolId = req.destVolId

        with(req) {
            ioExecutor.execute {
                var tempSrcDir: File? = null
                var tempArchiveFile: File? = null
                var destPfd: ParcelFileDescriptor? = null
                try {
                    val localSrcPaths = if (srcIsSaf) {
                        val dir = File(activity.cacheDir, "arch_src_${System.nanoTime()}").apply { mkdirs() }
                        tempSrcDir = dir
                        stageSafArchiveSources(srcUri!!, srcPaths, entryNames, dir)
                    } else {
                        srcPaths
                    }

                    if (srcVolId != null && destVolId != null && destVaultPath != null) {
                        val ok = NativeEngine.archiveCreateVaultToVaultNative(
                            srcVolId, srcPaths.toTypedArray(), entryNames.toTypedArray(), sourceModifiedSecs,
                            destVolId, destVaultPath, format, passphrase, encryptFilenames, compressionLevel, compressionMethod, opId
                        )
                        result.successOnUi(activity, ok)
                    } else {
                        destPfd = openDirectArchiveDestination(destIsSaf, destUri, destVaultPath, destFilePath) {
                            tempArchiveFile = it
                        }
                        val ok = if (srcVolId != null) {
                            NativeEngine.archiveCreateVaultToFdNative(
                                srcVolId, srcPaths.toTypedArray(), entryNames.toTypedArray(), sourceModifiedSecs,
                                destPfd.fd, format, passphrase, encryptFilenames, compressionLevel, compressionMethod, opId
                            )
                        } else {
                            NativeEngine.archiveCreateLocalToFdNative(
                                localSrcPaths.toTypedArray(), entryNames.toTypedArray(), sourceModifiedSecs,
                                destPfd.fd, format, passphrase, encryptFilenames, compressionLevel, compressionMethod, opId
                            )
                        }
                        destPfd.close()
                        destPfd = null
                        val finalSuccess = ok && (!destIsSaf || copyArchiveToSaf(tempArchiveFile!!, destUri!!, destVaultPath!!))
                        result.successOnUi(activity, finalSuccess)
                    }
                } catch (e: Exception) {
                    nativeOps.failOnUi(e, result)
                } finally {
                    runCatching { destPfd?.close() }
                    wipeArchiveTemps(tempArchiveFile, tempSrcDir)
                }
            }
        }
    }

    /** A folder vault is involved: bridge through local temporary storage. */
    private fun createArchiveViaTemp(result: MethodChannel.Result, req: ArchiveCreateRequest) {
        // Local copies: a smart cast on these only holds for local vals, not for properties reached through with(req).
        val passphrase = req.passphrase
        val srcUri = req.srcUri
        val destUri = req.destUri
        val destVaultPath = req.destVaultPath
        val destFilePath = req.destFilePath
        val srcVolId = req.srcVolId
        val destVolId = req.destVolId

        with(req) {
            ioExecutor.execute {
                var tempSrcDir: File? = null
                var tempArchiveFile: File? = null
                var destPfd: ParcelFileDescriptor? = null
                try {
                    // A. Prepare source files
                    val localSourcePaths: List<String>
                    val localEntryNames: List<String>
                    val localModifiedSecs: LongArray

                    if (srcIsFolderVault) {
                        val staged = stageFolderVaultSources(req) { tempSrcDir = it }
                        localSourcePaths = staged.paths
                        localEntryNames = staged.names
                        localModifiedSecs = staged.modifiedSecs
                    } else if (srcIsSaf) {
                        val dir = File(activity.cacheDir, "arch_src_${System.nanoTime()}").apply { mkdirs() }
                        tempSrcDir = dir
                        localSourcePaths = stageSafArchiveSources(srcUri!!, srcPaths, entryNames, dir)
                        localEntryNames = entryNames
                        localModifiedSecs = sourceModifiedSecs
                    } else {
                        localSourcePaths = srcPaths
                        localEntryNames = entryNames
                        localModifiedSecs = sourceModifiedSecs
                    }

                    // B. Prepare target file descriptor
                    val targetPfd: ParcelFileDescriptor
                    val isVaultDest = destVolId != null && destVaultPath != null
                    val isSafDest = destIsSaf && destVaultPath != null

                    if (isVaultDest || isSafDest) {
                        if (isSafDest && destUri.isNullOrEmpty()) {
                            throw ChannelException("INVALID_ARGS", "Destination storage URI required")
                        }
                        val arch = File(activity.cacheDir, "arch_out_${System.nanoTime()}.tmp")
                        tempArchiveFile = arch
                        targetPfd = ParcelFileDescriptor.open(
                            arch,
                            ParcelFileDescriptor.MODE_CREATE or ParcelFileDescriptor.MODE_READ_WRITE or ParcelFileDescriptor.MODE_TRUNCATE
                        )
                    } else {
                        val target = archiveTargetPath(destFilePath, destUri, destVaultPath)
                            ?: throw ChannelException("INVALID_ARGS", "Destination path or URI required")
                        destPfd = openArchiveTarget(target)
                            ?: throw ChannelException("IO_ERROR", "Could not open destination file descriptor")
                        targetPfd = destPfd
                    }

                    // C. Create archive
                    val ok = if (srcIsFolderVault || srcVolId == null) {
                        NativeEngine.archiveCreateLocalToFdNative(
                            localSourcePaths.toTypedArray(), localEntryNames.toTypedArray(), localModifiedSecs,
                            targetPfd.fd, format, passphrase, encryptFilenames, compressionLevel, compressionMethod, opId
                        )
                    } else {
                        NativeEngine.archiveCreateVaultToFdNative(
                            srcVolId, srcPaths.toTypedArray(), entryNames.toTypedArray(), sourceModifiedSecs,
                            targetPfd.fd, format, passphrase, encryptFilenames, compressionLevel, compressionMethod, opId
                        )
                    }

                    targetPfd.close()
                    if (destPfd != null) destPfd = null

                    // D. If destination is in a vault, write back from temporary file
                    var finalSuccess = ok
                    if (ok && isVaultDest && tempArchiveFile != null && tempArchiveFile.exists()) {
                        val written = ContainerFileSystem.writeBackFile(destVolId!!, destVaultPath!!, tempArchiveFile.absolutePath, opId)
                        ContainerFileSystem.finishWrite(destVolId, destVaultPath)
                        finalSuccess = written
                    } else if (ok && isSafDest && tempArchiveFile != null && tempArchiveFile.exists()) {
                        finalSuccess = copyArchiveToSaf(tempArchiveFile!!, destUri!!, destVaultPath!!)
                    }

                    result.successOnUi(activity, finalSuccess)
                } catch (e: Exception) {
                    nativeOps.failOnUi(e, result)
                } finally {
                    runCatching { destPfd?.close() }
                    wipeArchiveTemps(tempArchiveFile, tempSrcDir)
                }
            }
        }
    }

    /**
     * Creates a split archive. Unlike the single-file paths above, the native side opens and names
     * the parts itself (it has to: the last ZIP part is only named once the archive is complete), so
     * this only resolves where sources and parts live:
     *  - a folder vault as source is extracted to cache first, like the single-file path does;
     *  - a folder vault as destination gets its parts written to cache first and copied in after
     *    the archive is complete (the cache needs room for the whole archive, as it does for the
     *    single-file path); each part is wiped from cache as soon as it is in the vault.
     * Device paths and regular vaults are used directly.
     */
    private fun createSplitArchive(result: MethodChannel.Result, req: ArchiveCreateRequest) {
        // Local copies: a smart cast on these only holds for local vals, not for properties reached through with(req).
        val passphrase = req.passphrase
        val srcUri = req.srcUri
        val destUri = req.destUri
        val destVaultPath = req.destVaultPath
        val destFilePath = req.destFilePath
        val srcVolId = req.srcVolId
        val destVolId = req.destVolId

        with(req) {
            ioExecutor.execute {
                var tempSrcDir: File? = null
                var tempOutDir: File? = null
                val writtenToVault = mutableListOf<String>()
                val writtenToSaf = mutableListOf<String>()
                try {
                    // Sources
                    var nativeSrcVol = srcVolId ?: -1
                    var nativeSrcPaths: List<String> = srcPaths
                    var nativeNames: List<String> = entryNames
                    var nativeModified: LongArray = sourceModifiedSecs
                    if (srcIsFolderVault) {
                        val staged = stageFolderVaultSources(req) { tempSrcDir = it }
                        nativeSrcVol = -1
                        nativeSrcPaths = staged.paths
                        nativeNames = staged.names
                        nativeModified = staged.modifiedSecs
                    } else if (srcIsSaf) {
                        val dir = File(activity.cacheDir, "arch_src_${System.nanoTime()}").apply { mkdirs() }
                        tempSrcDir = dir
                        nativeSrcVol = -1
                        nativeSrcPaths = stageSafArchiveSources(srcUri!!, srcPaths, entryNames, dir)
                    }

                    // Where the archive (= its parts) goes
                    var nativeDestVol = -1
                    val archivePath: String
                    val intoVault = destVolId != null && destVaultPath != null
                    if (destIsSaf && destVaultPath != null) {
                        if (destUri.isNullOrEmpty()) {
                            activity.runOnUiThread { result.invalidArgs("Destination storage URI required") }
                            return@execute
                        }
                        val dir = File(activity.cacheDir, "arch_out_${System.nanoTime()}").apply { mkdirs() }
                        tempOutDir = dir
                        archivePath = File(dir, File(destVaultPath).name).absolutePath
                    } else if (intoVault && destIsFolderVault) {
                        val dir = File(activity.cacheDir, "arch_out_${System.nanoTime()}").apply { mkdirs() }
                        tempOutDir = dir
                        archivePath = File(dir, File(destVaultPath!!).name).absolutePath
                    } else if (intoVault) {
                        nativeDestVol = destVolId!!
                        archivePath = destVaultPath!!
                    } else {
                        val target = destFilePath
                            ?: if (!destUri.isNullOrEmpty() && !destVaultPath.isNullOrEmpty()) {
                                File(destUri, destVaultPath).absolutePath
                            } else {
                                destUri
                            }
                        if (target == null) {
                            activity.runOnUiThread { result.invalidArgs("Destination path or URI required") }
                            return@execute
                        }
                        if (LocalFilePaths.isContentUri(target)) {
                            result.errorOnUi(activity, "UNSUPPORTED", "Split archives can only be written to a folder, not to a content:// file", null)
                            return@execute
                        }
                        val file = LocalFilePaths.fileOrNull(target) ?: File(target)
                        file.parentFile?.mkdirs()
                        archivePath = file.absolutePath
                    }

                    var success = NativeEngine.archiveCreateSplitNative(
                        nativeSrcVol, nativeSrcPaths.toTypedArray(), nativeNames.toTypedArray(), nativeModified,
                        nativeDestVol, archivePath, splitSizeBytes, format, passphrase, encryptFilenames,
                        compressionLevel, compressionMethod, opId
                    )

                    // Copy the finished parts to the folder-vault or SAF destination.
                    if (success && tempOutDir != null) {
                        val parts = tempOutDir.listFiles()?.sortedBy { it.name } ?: emptyList()
                        for (part in parts) {
                            if (destIsSaf) {
                                val parent = destVaultPath!!.substringBeforeLast('/', "")
                                val safTarget = if (parent.isEmpty()) part.name else "$parent/${part.name}"
                                writtenToSaf.add(safTarget)
                                if (!copyArchiveToSaf(part, destUri!!, safTarget)) {
                                    success = false
                                    break
                                }
                            } else {
                                val vaultPrefix = destVaultPath!!.let { it.substring(0, it.lastIndexOf('/') + 1) }
                                val vaultTarget = vaultPrefix + part.name
                                val written = ContainerFileSystem.writeBackFile(destVolId!!, vaultTarget, part.absolutePath, opId)
                                ContainerFileSystem.finishWrite(destVolId, vaultTarget)
                                if (!written) {
                                    success = false
                                    break
                                }
                                writtenToVault.add(vaultTarget)
                            }
                            SecureFileWipe.secureDeleteFile(part)
                        }
                        if (!success) {
                            // Leave no half-written set behind.
                            if (destIsSaf) {
                                writtenToSaf.forEach {
                                    runCatching { activity.safStorageManager.deleteRecursively(Uri.parse(destUri!!), it) }
                                }
                            } else {
                                writtenToVault.forEach { runCatching { ContainerFileSystem.deleteFile(destVolId!!, it) } }
                            }
                        }
                    }

                    val finalSuccess = success
                    result.successOnUi(activity, finalSuccess)
                } catch (e: Exception) {
                    if (destVolId != null && destIsFolderVault) {
                        writtenToVault.forEach { runCatching { ContainerFileSystem.deleteFile(destVolId, it) } }
                    }
                    if (destIsSaf && !destUri.isNullOrEmpty()) {
                        writtenToSaf.forEach {
                            runCatching { activity.safStorageManager.deleteRecursively(Uri.parse(destUri), it) }
                        }
                    }
                    nativeOps.failOnUi(e, result)
                } finally {
                    tempOutDir?.let { dir ->
                        dir.listFiles()?.forEach { SecureFileWipe.secureDeleteFile(it) }
                        dir.delete()
                    }
                    tempSrcDir?.let { dir ->
                        dir.listFiles()?.forEach { SecureFileWipe.secureDeleteFile(it) }
                        dir.delete()
                    }
                }
            }
        }
    }

    /** Securely removes the cache files one archive-creation run left behind (the staged archive and the staged sources). */
    private fun wipeArchiveTemps(stagedArchive: File?, stagedSourcesDir: File?) {
        stagedArchive?.let { SecureFileWipe.secureDeleteFile(it) }
        stagedSourcesDir?.let { dir ->
            dir.listFiles()?.forEach { SecureFileWipe.secureDeleteFile(it) }
            dir.delete()
        }
    }

    /**
     * An entry name ending in '/' is a folder kept in the archive on its own (an empty folder).
     * Its source path is never read, so the steps that copy or extract sources skip it.
     */
    private fun isDirectoryEntry(entryName: String): Boolean = entryName.endsWith("/")

    private fun stageSafArchiveSources(
        treeUri: String,
        relativePaths: List<String>,
        entryNames: List<String>,
        destinationDir: File,
    ): List<String> {
        val tree = Uri.parse(treeUri)
        return relativePaths.mapIndexed { index, relativePath ->
            // A folder entry has nothing to copy; any existing path will do as its placeholder.
            if (isDirectoryEntry(entryNames[index])) return@mapIndexed destinationDir.absolutePath
            val stagedFile = File(destinationDir, "source_$index")
            val copied = activity.safStorageManager.copyFile(tree, relativePath, null, stagedFile.absolutePath)
            if (!copied || !stagedFile.isFile) {
                throw IOException("Could not read storage item for archive: $relativePath")
            }
            stagedFile.absolutePath
        }
    }

    private fun copyArchiveToSaf(sourceFile: File, treeUri: String, relativePath: String): Boolean {
        val tree = Uri.parse(treeUri)
        val copied = activity.safStorageManager.copyFile(null, sourceFile.absolutePath, tree, relativePath)
        if (!copied) runCatching { activity.safStorageManager.deleteRecursively(tree, relativePath) }
        return copied
    }
}
