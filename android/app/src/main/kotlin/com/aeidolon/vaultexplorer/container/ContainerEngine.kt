package com.aeidolon.vaultexplorer.container
import com.aeidolon.vaultexplorer.volman.NativeVolumeManager
import com.aeidolon.vaultexplorer.foldervault.NativeVaultSession
import com.aeidolon.vaultexplorer.NativeEngine
import com.aeidolon.vaultexplorer.SecureFileWipe
import com.aeidolon.vaultexplorer.VeLog

/**
 * The device refused to accept buffered writes while locking a volume. Nothing was discarded:
 * the volume stays open with its pending data, so the caller may retry or explicitly force
 * the lock (which discards what could not be written).
 */
class LockFlushRefusedException(message: String) : java.io.IOException(message)

object ContainerEngine {
    fun maxVolumes(): Int = try {
        val count = NativeEngine.getMaxVolumesNative()
        if (count > 0) count else 8
    } catch (_: UnsatisfiedLinkError) {
        8
    }

    fun deriveKeyMaterial(
        fd: Int, password: String, pim: Int, cipherId: Int = 255,
        hashId: Int = 255, keyfileFds: IntArray? = null,
    ): ByteArray? = NativeEngine.deriveKeyMaterialNative(fd, password, pim, cipherId, hashId, keyfileFds)

    fun lastDerivedKeyMaterial(volId: Int): ByteArray? =
        NativeEngine.getLastDerivedKeyMaterialNative(volId)

   // Cheap, read-only pre-check the unlock UI can call right after a file
    // is picked, before ever prompting for a password: true only for a
    // VHD/VHDX whose virtual disk (or a partition within it) carries a
    // directly-recognizable, unencrypted filesystem. Does not take
    // ownership of [fd].
    fun detectsAsPlainDiskImage(fd: Int): Boolean = NativeEngine.detectsAsPlainDiskImageNative(fd)

    fun probeContainerFormat(fd: Int): String =
        NativeEngine.probeContainerFormatNative(fd) ?: "unknown"

    fun unlockFile(
        fd: Int, password: String, pim: Int, volId: Int, cipherId: Int = 255,
        hashId: Int = 255, preservedKey: ByteArray? = null, keyfileFds: IntArray? = null,
        readOnly: Boolean = false,
        hiddenPassword: String? = null, hiddenPim: Int = 0, hiddenCipherId: Int = 255,
        hiddenHashId: Int = 255, hiddenKeyfileFds: IntArray? = null,
        useBackupHeader: Boolean = false,
    ): Array<String>? = NativeEngine.unlockAndListNative(
        fd, password, pim, volId, cipherId, hashId, preservedKey, keyfileFds, readOnly,
        hiddenPassword, hiddenPim, hiddenCipherId, hiddenHashId, hiddenKeyfileFds,
        useBackupHeader,
    )

    fun unlockUsb(
        password: String, pim: Int, volId: Int, deviceSizeBytes: Long, cipherId: Int = 255,
        hashId: Int = 255, preservedKey: ByteArray? = null, partitionOffsetHint: Long = -1L,
        keyfileFds: IntArray? = null, readOnly: Boolean = false,
        hiddenPassword: String? = null, hiddenPim: Int = 0, hiddenCipherId: Int = 255,
        hiddenHashId: Int = 255, hiddenKeyfileFds: IntArray? = null,
        useBackupHeader: Boolean = false,
    ): Array<String>? = NativeEngine.unlockUsbAndListNative(
        password, pim, volId, deviceSizeBytes, cipherId, hashId, preservedKey,
        partitionOffsetHint, keyfileFds, readOnly,
        hiddenPassword, hiddenPim, hiddenCipherId, hiddenHashId, hiddenKeyfileFds,
        useBackupHeader,
    )

    fun create(
        fd: Int, password: String, pim: Int, sizeBytes: Long, fileSystem: String,
        containerFormat: Int = 0, cipherId: Int = 255, hashId: Int = 255,
        keyfileFds: IntArray? = null, quickFormat: Boolean = false,
        userEntropy: ByteArray? = null,
    ): Boolean = NativeEngine.createContainerNative(
        fd, password, pim, sizeBytes, fileSystem, containerFormat, cipherId, hashId, keyfileFds, quickFormat,
        userEntropy
    )

    // Returns the structured {"success", "phase", "errorCode",
    // "errorMessage", "offsetBytes", "sector", "sectorCount"} map produced
    // by the native create -- see createUsbContainerNative's doc comment
    // in NativeEngine.kt.
    fun createUsb(
        volId: Int, partitionScheme: String, password: String, pim: Int, sizeBytes: Long, fileSystem: String,
        containerFormat: Int = 0, cipherId: Int = 255, hashId: Int = 255,
        keyfileFds: IntArray? = null, quickFormat: Boolean = false,
        deviceSectorCount: Long = 0L, operationId: String = "",
        userEntropy: ByteArray? = null,
        deviceSectorSize: Int = 512,
    ): Map<String, Any?>? = NativeEngine.createUsbContainerNative(
        volId, partitionScheme, password, pim, sizeBytes, fileSystem, containerFormat, cipherId, hashId,
        keyfileFds, quickFormat, deviceSectorCount, operationId, userEntropy, deviceSectorSize,
    )

    fun createWithHidden(
        fd: Int, outerPassword: String, hiddenPassword: String,
        outerPim: Int, hiddenPim: Int, sizeBytes: Long,
        outerFileSystem: String, hiddenFileSystem: String,
        hiddenSizeBytes: Long,
        outerCipherId: Int = 255, outerHashId: Int = 255,
        hiddenCipherId: Int = 255, hiddenHashId: Int = 255,
        outerKeyfileFds: IntArray? = null, hiddenKeyfileFds: IntArray? = null,
        quickFormat: Boolean = false,
        userEntropy: ByteArray? = null,
    ): Boolean = NativeEngine.createContainerWithHiddenNative(
        fd, outerPassword, hiddenPassword, outerPim, hiddenPim, sizeBytes,
        outerFileSystem, hiddenFileSystem, hiddenSizeBytes,
        outerCipherId, outerHashId, hiddenCipherId, hiddenHashId,
        outerKeyfileFds, hiddenKeyfileFds, quickFormat, userEntropy
    )
    
    // See createUsb's doc comment above -- same structured result map.
    fun createUsbWithHidden(
        volId: Int, partitionScheme: String,
        outerPassword: String, hiddenPassword: String,
        outerPim: Int, hiddenPim: Int, sizeBytes: Long,
        outerFileSystem: String, hiddenFileSystem: String,
        hiddenSizeBytes: Long,
        outerCipherId: Int = 255, outerHashId: Int = 255,
        hiddenCipherId: Int = 255, hiddenHashId: Int = 255,
        outerKeyfileFds: IntArray? = null, hiddenKeyfileFds: IntArray? = null,
        quickFormat: Boolean = false,
        deviceSectorCount: Long = 0L, operationId: String = "",
        userEntropy: ByteArray? = null,
        deviceSectorSize: Int = 512,
    ): Map<String, Any?>? = NativeEngine.createUsbContainerWithHiddenNative(
        volId, partitionScheme, outerPassword, hiddenPassword, outerPim, hiddenPim, sizeBytes,
        outerFileSystem, hiddenFileSystem, hiddenSizeBytes, outerCipherId, outerHashId,
        hiddenCipherId, hiddenHashId, outerKeyfileFds, hiddenKeyfileFds, quickFormat,
        deviceSectorCount, operationId, userEntropy, deviceSectorSize,
    )

    fun changePassword(
        fd: Int, oldPassword: String, newPassword: String,
        oldPim: Int, newPim: Int,
        cipherId: Int = 255, hashId: Int = 255,
        oldKeyfileFds: IntArray? = null, newKeyfileFds: IntArray? = null,
        newHashId: Int = 255,
    ): Boolean = NativeEngine.changeContainerPasswordNative(
        fd, oldPassword, newPassword, oldPim, newPim, cipherId, hashId,
        oldKeyfileFds, newKeyfileFds, newHashId
    )

    fun changeLuksPassword(
        fd: Int, oldPassword: String, newPassword: String,
        oldKeyfileFds: IntArray? = null, newKeyfileFds: IntArray? = null,
    ): Int = NativeEngine.changeLuksContainerPasswordNative(
        fd, oldPassword, newPassword, oldKeyfileFds, newKeyfileFds
    )

    /**
     * Locks [volId]. A native volume whose USB device refuses the final flush throws
     * (the session stays registered and native state is kept, so locking can be retried)
     * instead of silently dropping acknowledged writes; [force] locks regardless.
     */
    fun lock(volId: Int, force: Boolean = false) {
        val session = VaultBackendRegistry.get(volId)
        if (session != null) {
            VaultBackendRegistry.remove(volId)
        } else if (!NativeEngine.lockNative(volId, force)) {
            throw LockFlushRefusedException(
                "Buffered writes could not be flushed to the device; the volume was not locked")
        }
    }
    
    fun requestUnlockCancellation(volId: Int) = NativeEngine.requestCancelUnlockNative(volId)
    
    fun hashPassword(password: String, salt: ByteArray, iterations: Int): ByteArray? =
        NativeEngine.hashPasswordNative(password, salt, iterations)

    fun matchedCipherId(volId: Int): Int = NativeEngine.getMatchedCipherId(volId)
    fun matchedHashId(volId: Int): Int = NativeEngine.getMatchedHashId(volId)

    fun format(volId: Int): ContainerFormat =
        VaultBackendRegistry.get(volId)?.format ?: ContainerFormat.fromNative(NativeEngine.getContainerFormat(volId))

    /**
     * Makes sure native manager slot [volId] holds what is unlocked there now: the shared
     * folder-vault session, or the engine's disk-image volume. Attaching is lazy and the native
     * side drops slots left over from earlier unlocks, so there is no lifecycle to keep in sync.
     */
    fun attachToNativeManager(volId: Int): Boolean {
        val backend = VaultBackendRegistry.get(volId) ?: return NativeVolumeManager.nativeAttachBlock(volId)
        val handle = (backend as? NativeVaultSession)?.nativeHandle() ?: return false
        return handle != 0L && NativeVolumeManager.nativeAttachFolderVault(volId, handle, "fv:$handle")
    }

    /**
     * Runs [call] against native manager slot [volId], attaching it first. A folder vault closed
     * under the caller answers [ifClosed]; a disk image that is not unlocked is an error.
     */
    private inline fun <T> onNativeVolume(volId: Int, operation: String, ifClosed: T, call: () -> T): T {
        if (attachToNativeManager(volId)) return call()
        if (VaultBackendRegistry.get(volId) != null) return ifClosed
        throw IllegalStateException("NOT_UNLOCKED: volume $volId has no active session ($operation)")
    }

    /** One folder as wire entries; null if it could not be read. */
    fun listDirectory(path: String, volId: Int): Array<String>? =
        onNativeVolume(volId, "listDirectory", null) { NativeVolumeManager.nativeListDirectory(volId, path) }

    fun invalidateCache(path: String, volId: Int) {
        VaultBackendRegistry.get(volId)?.invalidateCache(path)
    }

    // Folder-vault backends handle their own encrypted link representation.
    // Native links are intentionally exposed only for LUKS/VeraCrypt volumes;
    // fs_ops then enables them only on ext and NTFS (not FAT/exFAT).
    private fun exposesSymlinks(volId: Int): Boolean =
        VaultBackendRegistry.get(volId) != null || format(volId).let { it.isLuks || it.isVeraCrypt }

    fun listSymlinks(path: String, volId: Int): Array<String> {
        if (!exposesSymlinks(volId)) return emptyArray()
        return onNativeVolume(volId, "listSymlinks", null) {
            NativeVolumeManager.nativeListSymlinks(volId, path)
        } ?: emptyArray()
    }

    fun createSymlink(path: String, target: String, volId: Int): Boolean =
        exposesSymlinks(volId) && onNativeVolume(volId, "createSymlink", false) {
            NativeVolumeManager.nativeCreateSymlink(volId, path, target)
        }

    fun readSymlink(path: String, volId: Int): String? =
        if (!exposesSymlinks(volId)) null
        else onNativeVolume(volId, "readSymlink", null) { NativeVolumeManager.nativeReadSymlink(volId, path) }

    fun hiddenEntryCount(path: String, volId: Int): Int =
        if (VaultBackendRegistry.get(volId) == null) -1
        else onNativeVolume(volId, "hiddenEntryCount", -1) { NativeVolumeManager.nativeHiddenEntryCount(volId, path) }

    fun createDirectory(path: String, volId: Int): Boolean =
        onNativeVolume(volId, "createDirectory", false) { NativeVolumeManager.nativeCreateDirectory(volId, path) }

    fun renameFile(oldPath: String, newPath: String, volId: Int): Boolean =
        onNativeVolume(volId, "renameFile", false) { NativeVolumeManager.nativeRenameFile(volId, oldPath, newPath) }

    fun setLastModifiedTime(path: String, epochSeconds: Long, volId: Int): Boolean =
        onNativeVolume(volId, "setLastModifiedTime", false) {
            NativeVolumeManager.nativeSetLastModifiedTime(volId, path, epochSeconds)
        }

    fun deleteFile(path: String, volId: Int): Boolean =
        onNativeVolume(volId, "deleteFile", false) { NativeVolumeManager.nativeDeleteFile(volId, path) }

    fun getFileSize(path: String, volId: Int): Long =
        onNativeVolume(volId, "getFileSize", -1L) { NativeVolumeManager.nativeGetFileSize(volId, path) }

    fun getFolderSize(path: String, volId: Int): Long =
        onNativeVolume(volId, "getFolderSize", 0L) { NativeVolumeManager.nativeGetFolderSize(volId, path) }

    fun readFileChunk(path: String, offset: Long, length: Int, volId: Int): ByteArray? =
        onNativeVolume(volId, "readFileChunk", null) {
            NativeVolumeManager.nativeReadFileChunk(volId, path, offset, length)
        }

    fun writeFileChunk(path: String, offset: Long, data: ByteArray, volId: Int): Boolean =
        onNativeVolume(volId, "writeFileChunk", false) {
            NativeVolumeManager.nativeWriteFileChunk(volId, path, offset, data)
        }

    /** In-place write on a disk image; never truncates. */
    fun writeFileAt(path: String, offset: Long, data: ByteArray, volId: Int): Boolean =
        onNativeVolume(volId, "writeFileAt", false) {
            NativeVolumeManager.nativeWriteFileAt(volId, path, offset, data)
        }

    fun truncateFile(path: String, size: Long, volId: Int): Boolean =
        onNativeVolume(volId, "truncateFile", false) { NativeVolumeManager.nativeTruncateFile(volId, path, size) }

    /** Commits a folder vault's staged writes. A disk image has nothing to commit, unlocked or not. */
    fun finishWrite(path: String, volId: Int): Boolean =
        if (VaultBackendRegistry.get(volId) == null) true
        else onNativeVolume(volId, "finishWrite", false) { NativeVolumeManager.nativeFinishWrite(volId, path) }

    // [singlePass] only means anything for a backend-managed (folder vault)
    // volume -- see VaultBackend.writeBackFile's doc. The raw/disk-image
    // fallback below (NativeEngine) has its own, separate single-pass-only
    // progress hookup (writeBackFile -> ImportProgressBridge; extractFile
    // has none at all today) that doesn't take this flag.
    fun writeBackFile(path: String, sourcePath: String, volId: Int, opId: Int = 0, singlePass: Boolean = false): Boolean {
        return VaultBackendRegistry.get(volId)?.let { it.writeBackFile(path, sourcePath, opId, singlePass) }
            ?: NativeEngine.writeBackFile(path, sourcePath, volId, opId)
    }

    fun extractFile(path: String, destinationPath: String, volId: Int, opId: Int = 0, singlePass: Boolean = false): Boolean {
    VaultBackendRegistry.get(volId)?.let { return it.extractFile(path, destinationPath, opId, singlePass) }
    return NativeEngine.extractFile(path, destinationPath, volId, opId)
    }

    // Block-image containers (VeraCrypt/LUKS/BitLocker; VaultBackendRegistry
    // has no entry for these -- that's the directory-vault formats) report
    // free space directly from the inner filesystem (f_getfree / ntfs_statfs /
    // ext2fs_statfs) reflecting the actual volume's capacity and free space.
    fun getSpaceInfo(volId: Int): LongArray? {
        VaultBackendRegistry.get(volId)?.let { return it.getSpaceInfo() }
        return NativeEngine.getSpaceInfo(volId)
    }

    fun getVaultInfo(volId: Int): Map<String, Any?>? {
        VaultBackendRegistry.get(volId)?.let { return it.getVaultInfo() }
        return NativeEngine.getVaultInfo(volId)
    }

    fun openStream(path: String, volId: Int): Long =
        onNativeVolume(volId, "openStream", 0L) { NativeVolumeManager.nativeOpenStream(volId, path) }

   fun copyFile(srcVolId: Int, srcPath: String, destVolId: Int, destPath: String, opId: Int = 0): Boolean {
        val srcIsBackend = VaultBackendRegistry.get(srcVolId) != null
        val destIsBackend = VaultBackendRegistry.get(destVolId) != null
        if (!srcIsBackend && !destIsBackend) {
            return NativeEngine.copyFile(srcPath, srcVolId, destPath, destVolId, opId)
        }
        // At least one side is a folder-vault session (gocryptfs/cryptomator/cryfs).
        // Callers should go through ContainerFileSystem.copyFile instead of this
        // function directly for that case -- it applies the correct per-backend
        // locking around each half (skipsPerVolumeLock-aware extract,
        // managesOwnWriteLocking-aware write-back) via copyFileViaBackend below,
        // rather than this function's own unwrapped extractFile/writeBackFile
        // calls. See copyFileViaBackend's doc comment for why that split exists.
        return copyFileViaBackend(srcPath, destPath,
            extract = { path, dest -> extractFile(path, dest, srcVolId, opId) },
            writeBack = { path, source -> writeBackFile(path, source, destVolId, opId) })
    }

    /**
     * Plaintext intermediates of copies that are running right now. Lets the
     * startup orphan sweep (see MainActivity.onCreate) delete `ve_copy_*`
     * files left by a crashed or killed process without touching one a live
     * copy is still using.
     */
    private val activeCopyTempFiles: MutableSet<String> =
        java.util.concurrent.ConcurrentHashMap.newKeySet()

    fun isActiveCopyTempFile(file: java.io.File): Boolean =
        activeCopyTempFiles.contains(file.absolutePath)

    /**
     * The folder-vault half of [copyFile]: extract [srcPath] to a plaintext
     * temp file via [extract], then hand that temp file to [writeBack] for
     * [destPath]. Exists as its own function -- rather than inlined in
     * [copyFile] -- so [ContainerFileSystem.copyFile] can drive it with
     * [extract]/[writeBack] implementations that apply the correct
     * per-backend Kotlin lock around each call (see that function's doc
     * comment for why holding one lock across both steps, the way the
     * disk-image branch above safely does, isn't safe here: there's no
     * per-chunk yield point in a two-call extract-then-writeback sequence
     * the way there is in NativeEngine.copyFile's chunked loop).
     * [copyFile] above still calls this directly for callers that bypass
     * ContainerFileSystem, with [extract]/[writeBack] plugged in unwrapped --
     * exactly the previous behavior, preserved for anything that doesn't
     * need the lock-safety fix (there are none in this codebase today, but
     * this keeps the two call shapes symmetric rather than only reachable
     * one way).
     *
     * NOTE: [ContainerFileSystem.copyFile] no longer routes non-empty files
     * through here -- it streams them through memory instead
     * ([VaultCopyInputStream]), so no plaintext reaches disk. This remains for
     * empty/unsized files and for callers that bypass ContainerFileSystem.
     *
     * No native cross-container stream-copy primitive exists for folder
     * vaults, so unlike the disk-image formats we can't hand this straight
     * to NativeEngine. Bridge through a single plaintext temp file instead
     * of falling back to Dart's chunked readFileChunk/writeFileChunk loop:
     * that loop pays a full platform-channel round trip per 2MB chunk in
     * both directions, which is the actual source of the slowdown, not
     * crypto or disk throughput. extractFile and writeBackFile already
     * stream the whole file in one native/backend call each (same
     * primitives export/import use), so this keeps intra-vault copy off
     * the channel entirely except for these two calls.
     *
     * opId flows into both calls so a folder-vault session can report
     * progress through CopyProgressBridge the same way NativeEngine
     * .copyFile's JNI path already does for the disk-image branch above.
     * Coverage is asymmetric right now: writeBackFile's NativeEngine
     * fallback takes opId too, so a disk-image destination reports
     * progress same as a folder-vault one -- but extractFile's NativeEngine
     * fallback still doesn't, so a disk-image *source* stays silent for
     * the extract half of the copy until that entry point gets the same
     * treatment.
     */
    fun copyFileViaBackend(
        srcPath: String, destPath: String,
        extract: (path: String, destinationPath: String) -> Boolean,
        writeBack: (path: String, sourcePath: String) -> Boolean,
    ): Boolean {
        val tempFile = java.io.File.createTempFile("ve_copy_", ".tmp")
        activeCopyTempFiles.add(tempFile.absolutePath)
        return try {
            val t0 = System.currentTimeMillis()
            val extracted = extract(srcPath, tempFile.absolutePath)
            val extractMs = System.currentTimeMillis() - t0
            if (!extracted || !tempFile.exists()) return false
            val bytes = tempFile.length()

            val t1 = System.currentTimeMillis()
            val written = writeBack(destPath, tempFile.absolutePath)
            val writeBackMs = System.currentTimeMillis() - t1

            val t2 = System.currentTimeMillis()
            SecureFileWipe.secureDeleteFile(tempFile)
            val wipeMs = System.currentTimeMillis() - t2

            val totalMs = extractMs + writeBackMs + wipeMs
            val mb = bytes / (1024.0 * 1024.0)
            val mbps = if (totalMs > 0) mb / (totalMs / 1000.0) else 0.0
            VeLog.i("VaultProfiling") {
                String.format(
                    """
                    ========== INTRA_VAULT COPY_FILE PROFILING ==========
                    File Size                    : %.2f MB (%d bytes)
                    Total Time                   : %d ms (Overall Throughput: %.2f MB/s)
                    -------------------------------------------------
                    1. Extract (decrypt) Time    : %d ms
                    2. Write-back (encrypt) Time : %d ms
                    3. Secure Wipe of Temp Time  : %d ms
                    ===================================================
                    """.trimIndent(),
                    mb, bytes, totalMs, mbps, extractMs, writeBackMs, wipeMs
                )
            }
            written
        } finally {
            if (tempFile.exists()) SecureFileWipe.secureDeleteFile(tempFile)
            activeCopyTempFiles.remove(tempFile.absolutePath)
        }
    }

    /**
     * Runs [write] on a plaintext temp copy of [input], wiped afterwards: a
     * disk image's native writer needs a file.
     */
    fun <T> withStagedCopy(input: java.io.InputStream, write: (java.io.File) -> T): T {
        val tempFile = java.io.File.createTempFile("vc_import_", ".tmp")
        activeCopyTempFiles.add(tempFile.absolutePath)
        return try {
            tempFile.outputStream().use { out -> input.copyTo(out) }
            write(tempFile)
        } finally {
            // A plain delete() leaves the bytes on flash. Registered with
            // activeCopyTempFiles so the startup orphan sweep can clean up
            // after a crash without touching an import that is still running.
            if (tempFile.exists()) SecureFileWipe.secureDeleteFile(tempFile)
            activeCopyTempFiles.remove(tempFile.absolutePath)
        }
    }

    // No attach here or in closeStream: a handle belongs to the volume it was opened on.
    fun readStream(stream: Long, offset: Long, out: ByteArray, length: Int, volId: Int): Int =
        NativeVolumeManager.nativeReadStream(volId, stream, offset, out, length)

    fun beginBatchWrite(volId: Int) {
        VaultBackendRegistry.get(volId)?.beginBatchWrite()
    }

    fun endBatchWrite(volId: Int) {
        VaultBackendRegistry.get(volId)?.endBatchWrite()
    }

    fun closeStream(stream: Long, volId: Int) = NativeVolumeManager.nativeCloseStream(volId, stream)
}

enum class ContainerFormat {
    VERACRYPT, LUKS1, LUKS2, CRYPTOMATOR, GOCRYPTFS, CRYFS, BITLOCKER, PLAIN, UNKNOWN;
    val isLuks: Boolean get() = this == LUKS1 || this == LUKS2
    val isVeraCrypt: Boolean get() = this == VERACRYPT
    val wireName: String get() = when (this) {
        VERACRYPT -> "veracrypt"; LUKS1 -> "luks1"; LUKS2 -> "luks2"
        CRYPTOMATOR -> "cryptomator"; GOCRYPTFS -> "gocryptfs"; CRYFS -> "cryfs"
        BITLOCKER -> "bitlocker"; PLAIN -> "plain"; UNKNOWN -> "unknown"
    }

    companion object {
        fun fromNative(value: Int): ContainerFormat = when (value) {
            0 -> VERACRYPT
            1 -> LUKS1
            2 -> LUKS2
            3 -> BITLOCKER
            4 -> PLAIN
            else -> UNKNOWN
        }
    }
}
