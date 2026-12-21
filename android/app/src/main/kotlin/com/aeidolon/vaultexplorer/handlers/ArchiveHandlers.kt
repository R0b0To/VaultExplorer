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
import com.aeidolon.vaultexplorer.SecureFileWipe
import com.aeidolon.vaultexplorer.VeLog
import com.aeidolon.vaultexplorer.errorOnUi
import com.aeidolon.vaultexplorer.invalidArgs
import com.aeidolon.vaultexplorer.container.ContainerFileSystem
import com.aeidolon.vaultexplorer.container.ContainerSessionRegistry
import com.aeidolon.vaultexplorer.container.VaultBackendRegistry
import com.aeidolon.vaultexplorer.successOnUi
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

        /**
         * Absolute paths of `arch_scan_*.tmp` files a live in-vault archive scan is still
         * using. The startup sweep deletes leftovers of a killed process (they hold decrypted
         * archive bytes) but must skip these.
         */
        private val activeScanTempFiles: MutableSet<String> = ConcurrentHashMap.newKeySet()

        fun isActiveScanTempFile(file: File): Boolean =
            activeScanTempFiles.contains(file.absolutePath)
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

        ioExecutor.execute {
            var archivePfd: ParcelFileDescriptor? = null
            var previewPfd: ParcelFileDescriptor? = null
            var sourceArchive: File? = null
            var previewFile: File? = null
            try {
                val openedArchivePfd = if (vaultPath != null) {
                    val volId = ContainerSessionRegistry.getVolumeIdByUri(filePath)
                    when {
                        volId != null -> {
                            val temp = File.createTempFile(
                                "archive_browse_source_",
                                ".tmp",
                                activity.cacheDir,
                            )
                            sourceArchive = temp
                            if (!ContainerFileSystem.extractToFile(volId, vaultPath, temp.absolutePath)) {
                                throw java.io.IOException("Failed to read in-vault archive")
                            }
                            ParcelFileDescriptor.open(temp, ParcelFileDescriptor.MODE_READ_ONLY)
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

                val staged = NativeEngine.archiveExtractFdEntryToFdNative(
                    openedArchivePfd.fd,
                    targetIndex,
                    passphrase,
                    openedPreviewPfd.fd,
                )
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
                sourceArchive?.let { SecureFileWipe.secureDeleteFile(it) }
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
            ioExecutor.execute {
                var pfd: ParcelFileDescriptor? = null
                try {
                    pfd = openUnmountedArchive(unmounted)
                    val scanResult = NativeEngine.archiveScanFdNative(pfd.fd, passphrase)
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

        ioExecutor.execute {
            if (isFolderVault) {
                val tempFile = File.createTempFile("arch_scan_", ".tmp", activity.cacheDir)
                activeScanTempFiles.add(tempFile.absolutePath)
                var pfd: ParcelFileDescriptor? = null
                try {
                    val extracted = ContainerFileSystem.extractToFile(volId, vaultPath, tempFile.absolutePath)
                    if (!extracted) {
                        result.errorOnUi(activity, "ARCHIVE_ERROR", "Failed to read in-vault archive", null)
                        return@execute
                    }
                    pfd = ParcelFileDescriptor.open(tempFile, ParcelFileDescriptor.MODE_READ_ONLY)
                    val scanResult = NativeEngine.archiveScanFdNative(pfd.fd, passphrase)
                    nativeOps.replyOrErrorOnUi(result, scanResult, "ARCHIVE_ERROR", "Failed to scan in-vault archive")
                } catch (e: Exception) {
                    nativeOps.failOnUi(e, result)
                } finally {
                    runCatching { pfd?.close() }
                    SecureFileWipe.secureDeleteFile(tempFile)
                    activeScanTempFiles.remove(tempFile.absolutePath)
                }
            } else {
                try {
                    val scanResult = NativeEngine.archiveScanVaultNative(volId, vaultPath, passphrase)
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
            result.success(entry)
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

    /**
     * Copies an archive that lives inside a mounted folder vault to a cache file and opens it.
     * [stage] receives the cache file as soon as it exists, so the caller can wipe it even when this
     * throws; the caller owns the returned descriptor.
     */
    private fun openBulkSourceFromVault(
        volId: Int,
        vaultPath: String,
        opId: Int,
        stage: (File) -> Unit,
    ): ParcelFileDescriptor {
        val temp = File.createTempFile("arch_bulk_src_", ".tmp", activity.cacheDir)
        stage(temp)
        val ok = ContainerFileSystem.extractToFile(volId, vaultPath, temp.absolutePath, opId)
        if (!ok || !temp.exists()) throw ChannelException("EXTRACT_FAILED", "Failed to read archive from vault")
        return ParcelFileDescriptor.open(temp, ParcelFileDescriptor.MODE_READ_ONLY)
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
            ioExecutor.execute {
                var pfd: ParcelFileDescriptor? = null
                try {
                    pfd = openUnmountedArchive(unmounted)
                    val bytes = NativeEngine.archiveExtractFdEntryNative(pfd.fd, targetIndex, passphrase)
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

        ioExecutor.execute {
            if (isFolderVault) {
                val tempFile = File.createTempFile("arch_ext_entry_", ".tmp", activity.cacheDir)
                var pfd: ParcelFileDescriptor? = null
                try {
                    val extracted = ContainerFileSystem.extractToFile(volId, vaultPath, tempFile.absolutePath)
                    if (!extracted) {
                        result.errorOnUi(activity, "EXTRACT_FAILED", "Failed to read in-vault archive", null)
                        return@execute
                    }
                    pfd = ParcelFileDescriptor.open(tempFile, ParcelFileDescriptor.MODE_READ_ONLY)
                    val bytes = NativeEngine.archiveExtractFdEntryNative(pfd.fd, targetIndex, passphrase)
                    activity.runOnUiThread { deliverExtractedEntry(result, bytes, "Failed to extract archive entry") }
                } catch (e: OutOfMemoryError) {
                    reportEntryOutOfMemory(result)
                } catch (e: Exception) {
                    nativeOps.failOnUi(e, result)
                } finally {
                    runCatching { pfd?.close() }
                    SecureFileWipe.secureDeleteFile(tempFile)
                }
            } else {
                try {
                    val bytes = NativeEngine.archiveExtractVaultEntryNative(volId, vaultPath, targetIndex, passphrase)
                    activity.runOnUiThread { deliverExtractedEntry(result, bytes, "Failed to extract archive entry") }
                } catch (e: OutOfMemoryError) {
                    reportEntryOutOfMemory(result)
                } catch (e: Exception) {
                    nativeOps.failOnUi(e, result)
                }
            }
        }
    }

    fun handleArchiveExtractVaultAll(call: MethodCall, result: MethodChannel.Result) {
        val filePath = call.argument<String>("filePath") ?: call.argument<String>("localUri")
        val vaultPath = call.argument<String>("vaultPath")
        val destUri = call.argument<String>("destUri") ?: filePath
        val destDirPath = call.argument<String>("destDirPath") ?: ""
        val subPath = call.argument<String>("subPath")
        val passphrase = call.argument<String>("passphrase")
        val opId = call.argument<Number>("opId")?.toInt() ?: 0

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

            ioExecutor.execute {
                var tempArchiveFile: File? = null
                var pfd: ParcelFileDescriptor? = null
                try {
                    pfd = if (srcVolId != null && !vaultPath.isNullOrEmpty()) {
                        openBulkSourceFromVault(srcVolId, vaultPath, opId) { tempArchiveFile = it }
                    } else {
                        openBulkSourceArchive(filePath)
                    }

                    val extractResult = NativeEngine.archiveExtractFdToLocalDirNative(
                        pfd.fd, targetFolder.absolutePath, subPath, passphrase, opId
                    )
                    nativeOps.replyOrErrorOnUi(result, extractResult, "EXTRACT_FAILED", "Failed to bulk extract archive to local storage")
                } catch (e: Exception) {
                    nativeOps.failOnUi(e, result)
                } finally {
                    runCatching { pfd?.close() }
                    tempArchiveFile?.let { SecureFileWipe.secureDeleteFile(it) }
                }
            }
            return
        }

        val srcIsFolderVault = srcVolId != null && VaultBackendRegistry.get(srcVolId) != null
        val destIsFolderVault = VaultBackendRegistry.get(destVolId) != null

        if (!srcIsFolderVault && !destIsFolderVault) {
            ioExecutor.execute {
                var pfd: ParcelFileDescriptor? = null
                try {
                    val extractResult = if (!vaultPath.isNullOrEmpty()) {
                        NativeEngine.archiveExtractVaultAllNative(srcVolId!!, vaultPath, destDirPath, subPath, passphrase, opId)
                    } else {
                        pfd = openBulkSourceArchive(filePath)

                        NativeEngine.archiveExtractFdToVaultNative(pfd.fd, destVolId, destDirPath, subPath, passphrase, opId)
                    }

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
        ioExecutor.execute {
            var tempArchiveFile: File? = null
            var tempExtractDir: File? = null
            var pfd: ParcelFileDescriptor? = null
            try {
                pfd = if (!vaultPath.isNullOrEmpty()) {
                    openBulkSourceFromVault(srcVolId!!, vaultPath, opId) { tempArchiveFile = it }
                } else {
                    openBulkSourceArchive(filePath)
                }

                if (!destIsFolderVault) {
                    val extractResult = NativeEngine.archiveExtractFdToVaultNative(
                        pfd.fd, destVolId, destDirPath, subPath, passphrase, opId
                    )
                    nativeOps.replyOrErrorOnUi(result, extractResult, "EXTRACT_FAILED", "Failed to bulk extract archive")
                } else {
                    val extDir = File(activity.cacheDir, "arch_bulk_ext_${System.nanoTime()}").apply { mkdirs() }
                    tempExtractDir = extDir
                    val extractResult = NativeEngine.archiveExtractFdToLocalDirNative(
                        pfd.fd, extDir.absolutePath, subPath, passphrase, opId
                    )

                    if (extractResult == null || (extractResult["status"] as? Number)?.toInt() != 0) {
                        activity.runOnUiThread {
                            val msg = extractResult?.get("errorMessage") as? String ?: "Failed to extract archive"
                            result.error("EXTRACT_FAILED", msg, null)
                        }
                        return@execute
                    }

                    val targetBase = destDirPath.trim('/')
                    var importedCount = 0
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
                                ContainerFileSystem.createDirectory(destVolId, targetPath)
                                if (modifiedSecs > 0) dirTimes.add(targetPath to modifiedSecs)
                            } else {
                                val parent = targetPath.substringBeforeLast('/', "")
                                if (parent.isNotEmpty()) {
                                    val segs = parent.split('/')
                                    var cur = ""
                                    for (s in segs) {
                                        cur = if (cur.isEmpty()) s else "$cur/$s"
                                        ContainerFileSystem.createDirectory(destVolId, cur)
                                    }
                                }
                                if (ContainerFileSystem.writeBackFile(destVolId, targetPath, file.absolutePath, opId)) {
                                    ContainerFileSystem.finishWrite(destVolId, targetPath)
                                    if (modifiedSecs > 0) {
                                        ContainerFileSystem.setLastModifiedTime(destVolId, targetPath, modifiedSecs)
                                    }
                                    importedCount++
                                }
                            }
                        }
                        for ((dirPath, dirSecs) in dirTimes.sortedByDescending { it.first.count { c -> c == '/' } }) {
                            ContainerFileSystem.setLastModifiedTime(destVolId, dirPath, dirSecs)
                        }
                    } finally {
                        ContainerFileSystem.endBatchWrite(destVolId)
                    }

                    val resMap = mutableMapOf<String, Any>(
                        "status" to 0,
                        "extractedCount" to importedCount,
                        "errorMessage" to "",
                    )
                    result.successOnUi(activity, resMap)
                }
            } catch (e: Exception) {
                nativeOps.failOnUi(e, result)
            } finally {
                runCatching { pfd?.close() }
                tempArchiveFile?.let { SecureFileWipe.secureDeleteFile(it) }
                tempExtractDir?.let { dir ->
                    dir.walkBottomUp().forEach { f ->
                        if (f.isFile) SecureFileWipe.secureDeleteFile(f) else f.delete()
                    }
                }
            }
        }
    }

    fun handleArchiveScanLocal(call: MethodCall, result: MethodChannel.Result) {
        val pathOrUri = call.argument<String>("filePath") ?: call.argument<String>("localUri")
        val passphrase = call.argument<String>("passphrase")

        if (pathOrUri.isNullOrEmpty()) {
            result.invalidArgs("filePath or localUri required")
            return
        }

        ioExecutor.execute {
            var pfd: ParcelFileDescriptor? = null
            try {
                pfd = openLocalArchive(pathOrUri)
                val scanResult = NativeEngine.archiveScanFdNative(pfd.fd, passphrase)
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

        ioExecutor.execute {
            var pfd: ParcelFileDescriptor? = null
            try {
                pfd = openLocalArchive(pathOrUri)
                val bytes = NativeEngine.archiveExtractFdEntryNative(pfd.fd, targetIndex, passphrase)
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
