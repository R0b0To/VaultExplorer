package com.aeidolon.vaultexplorer

internal object NativeEngine {
    val isLoaded: Boolean = try {
        System.loadLibrary("vaultexplorer")
        true
    } catch (e: UnsatisfiedLinkError) {
        // Ignore for desktop JVM unit tests
        false
    }

    @JvmStatic
    external fun encryptSingleFileNative(
        srcFd: Int, destFd: Int, cipherIndex: Int,
        password: String, keyfileFds: IntArray?, opId: Int
    ): Boolean

    /** [decryptSingleFileNative]: done. Any other value not listed below is an ordinary failure. */
    const val DECRYPT_OK = 0
    /** [decryptSingleFileNative]: an age file encrypted to a public key rather than a passphrase. */
    const val DECRYPT_AGE_NOT_PASSPHRASE = 2
    /** [decryptSingleFileNative]: an age file whose scrypt work factor is above the supported maximum. */
    const val DECRYPT_AGE_WORK_FACTOR = 3

    @JvmStatic
    external fun decryptSingleFileNative(
        srcFd: Int, destFd: Int,
        password: String, keyfileFds: IntArray?, opId: Int
    ): Int

    /** [decryptSingleFileToBufferNative]: the plaintext is larger than the limit given. */
    const val DECRYPT_TOO_LARGE = 4

    /** Decrypts into memory. Returns null unless [statusOut]'s element is [DECRYPT_OK]. */
    @JvmStatic
    external fun decryptSingleFileToBufferNative(
        srcFd: Int, password: String, keyfileFds: IntArray?, maxBytes: Int, statusOut: IntArray
    ): ByteArray?

    /**
     * Container splitter (cpp/xfer, shared with the desktop build): splits [input] ([totalSize] bytes) into
     * "<displayName>.001", ... of [chunkSize] bytes, created through [host], plus manifest.json. Progress and
     * cancellation go through [com.aeidolon.vaultexplorer.bridge.SplitJoinProgressBridge] and
     * [com.aeidolon.vaultexplorer.cancellation.SplitJoinCancellation] for [opId]. Returns an
     * [com.aeidolon.vaultexplorer.bridge.XferResult] code.
     */
    @JvmStatic
    external fun xferSplitNative(
        input: java.io.InputStream, totalSize: Long, chunkSize: Long, displayName: String,
        host: com.aeidolon.vaultexplorer.bridge.XferHost, opId: Int
    ): Int

    /**
     * Joins the part sequence [firstPartPath] belongs to (plain files, found and read by name) into the output
     * [outputName] that [host] creates. [outputPathHint] is that output's path when it is a plain file; it is
     * refused, before anything is created, when it is one of the parts. Returns an
     * [com.aeidolon.vaultexplorer.bridge.XferResult] code.
     */
    @JvmStatic
    external fun xferJoinNative(
        firstPartPath: String, outputName: String, outputPathHint: String?,
        host: com.aeidolon.vaultexplorer.bridge.XferHost, opId: Int
    ): Int

    /** The file names of the part sequence [firstPartPath] belongs to, in order; null if it cannot be worked out. */
    @JvmStatic
    external fun xferPartSequenceNative(firstPartPath: String): Array<String>?

    @JvmStatic
    external fun getMaxVolumesNative(): Int

    /**
     * Returns freed-but-retained native allocator pages to the OS (see
     * jni_runtime.cpp). Called from [MemoryTrimmer]; safe to call any time.
     */
    @JvmStatic
    external fun purgeAllocatorNative()

    /**
     * Asks the kernel to page out this process's idle private memory (see
     * jni_runtime.cpp). Returns bytes advised, or -1 if unavailable. Only
     * [MemoryTrimmer] calls this, and only once the UI is gone.
     */
    @JvmStatic
    external fun compactProcessNative(): Long

    @JvmStatic
    external fun emergencyPurgeNative(volId: Int)

    @JvmStatic
    external fun deriveKeyMaterialNative(
        fd: Int, password: String, pim: Int,
        cipherId: Int = 255, hashId: Int = 255, keyfileFds: IntArray? = null
    ): ByteArray?

    @JvmStatic
    external fun getLastDerivedKeyMaterialNative(volId: Int): ByteArray?

    @JvmStatic
    external fun unlockAndListNative(
        fd: Int, password: String, pim: Int, volId: Int,
        cipherId: Int = 255, hashId: Int = 255, preservedKey: ByteArray? = null,
        keyfileFds: IntArray? = null, readOnly: Boolean = false,
        hiddenPassword: String? = null, hiddenPim: Int = 0,
        hiddenCipherId: Int = 255, hiddenHashId: Int = 255, hiddenKeyfileFds: IntArray? = null,
        useBackupHeader: Boolean = false
    ): Array<String>?

    @JvmStatic external fun getAvifInfoNative(avifBytes: ByteArray): IntArray?
    @JvmStatic external fun decodeAvifFrameNative(avifBytes: ByteArray, frameIndex: Int): Map<String, Any>?
    @JvmStatic external fun decodeAvifNative(avifBytes: ByteArray): Map<String, Any>?

    // userEntropy (all create*Native functions below): bytes collected from the
    // user's touch movement by the creation wizards, or null/empty for none.
    // Native installs it for the duration of the call and XORs a SHA-512
    // keystream derived from it into every salt/master key drawn from
    // /dev/urandom (crypto/user_entropy.h) -- so it can only add entropy.
    @JvmStatic
    external fun createContainerNative(
        fd: Int, password: String, pim: Int, sizeBytes: Long, fileSystem: String,
        containerFormat: Int = 0, cipherId: Int = 255, hashId: Int = 255,
        keyfileFds: IntArray? = null, quickFormat: Boolean = false,
        userEntropy: ByteArray? = null
    ): Boolean

    @JvmStatic
    external fun createContainerWithHiddenNative(
        fd: Int, outerPassword: String, hiddenPassword: String,
        outerPim: Int, hiddenPim: Int, sizeBytes: Long,
        outerFileSystem: String, hiddenFileSystem: String,
        hiddenSizeBytes: Long,
        outerCipherId: Int = 255, outerHashId: Int = 255,
        hiddenCipherId: Int = 255, hiddenHashId: Int = 255,
        outerKeyfileFds: IntArray? = null, hiddenKeyfileFds: IntArray? = null,
        quickFormat: Boolean = false,
        userEntropy: ByteArray? = null
    ): Boolean

    @JvmStatic
    external fun changeContainerPasswordNative(
        fd: Int, oldPassword: String, newPassword: String,
        oldPim: Int, newPim: Int,
        cipherId: Int = 255, hashId: Int = 255,
        oldKeyfileFds: IntArray? = null, newKeyfileFds: IntArray? = null,
        newHashId: Int = 255
    ): Boolean

    /**
     * Grows a standard VeraCrypt file container (see ExpandOutcome in container_create.h for the result codes) and,
     * when [growFileSystem] is set, the file system inside. Returns [container outcome, file-system step, kind]:
     * step is -1 when not run, otherwise an FsGrowStatus (fs_grow.h); kind 0 unknown, 1 FAT12, 2 FAT16, 3 FAT32,
     * 4 exFAT, 5 NTFS, 6 ext2, 7 ext3, 8 ext4. Null on a native exception.
     */
    @JvmStatic
    external fun expandVeraCryptContainerNative(
        fd: Int, password: String, pim: Int, cipherId: Int, hashId: Int,
        keyfileFds: IntArray?, newSizeBytes: Long, initFreeSpace: Boolean, growFileSystem: Boolean
    ): IntArray?

    /** Expands a LUKS1/LUKS2 file container and optionally grows its NTFS/ext filesystem. */
    @JvmStatic
    external fun expandLuksContainerNative(
        fd: Int, password: String, keyfileFds: IntArray?,
        newSizeBytes: Long, initFreeSpace: Boolean, growFileSystem: Boolean
    ): IntArray?

    /**
     * Expands a raw single-volume BitLocker file container (rewrites and re-seals the FVE metadata) and optionally
     * grows its NTFS file system. [password] is a password or a 48-digit recovery key. Same result array as
     * [expandVeraCryptContainerNative]; container outcome 9 means the file is not a BitLocker volume.
     */
    @JvmStatic
    external fun expandBitLockerContainerNative(
        fd: Int, password: String, newSizeBytes: Long, initFreeSpace: Boolean, growFileSystem: Boolean
    ): IntArray?

    /** Only the NTFS step for a BitLocker volume expanded earlier. */
    @JvmStatic
    external fun growBitLockerFileSystemNative(fd: Int, password: String): IntArray?

    /** Only the file-system step for a LUKS volume expanded earlier. */
    @JvmStatic
    external fun growLuksFileSystemNative(
        fd: Int, password: String, keyfileFds: IntArray?
    ): IntArray?

    /** Only the file-system step for a volume expanded earlier; same result array as [expandVeraCryptContainerNative]. */
    @JvmStatic
    external fun growVeraCryptFileSystemNative(
        fd: Int, password: String, pim: Int, cipherId: Int, hashId: Int, keyfileFds: IntArray?
    ): IntArray?

    /** [outcome, fsKind, clusterSize, maxHiddenBytes]; outcome codes as in HiddenHostOutcome (container_create.h). */
    @JvmStatic
    external fun analyzeHiddenVolumeHostNative(
        fd: Int, password: String, pim: Int, cipherId: Int, hashId: Int, keyfileFds: IntArray?
    ): LongArray?

    /** Adds a hidden volume to an existing standard volume (desktop VeraCrypt "direct mode"); outcome codes as above. */
    @JvmStatic
    external fun createHiddenVolumeInExistingNative(
        fd: Int,
        outerPassword: String, outerPim: Int, outerCipherId: Int, outerHashId: Int, outerKeyfileFds: IntArray?,
        hiddenPassword: String, hiddenPim: Int, hiddenFileSystem: String, hiddenSizeBytes: Long,
        hiddenCipherId: Int, hiddenHashId: Int, hiddenKeyfileFds: IntArray?, quickFormat: Boolean,
        userEntropy: ByteArray?
    ): Int

    @JvmStatic
    external fun changeLuksContainerPasswordNative(
        fd: Int, oldPassword: String, newPassword: String,
        oldKeyfileFds: IntArray? = null, newKeyfileFds: IntArray? = null
    ): Int

    @JvmStatic
    external fun hashPasswordNative(
        password: String, salt: ByteArray, iterations: Int
    ): ByteArray?

    @JvmStatic
    external fun hashPasswordSha256Native(
        password: String, salt: ByteArray, iterations: Int, outputLen: Int
    ): ByteArray?

    @JvmStatic
    external fun aesGcmEncryptNative(
        key: ByteArray, iv: ByteArray, aad: ByteArray?, plaintext: ByteArray
    ): ByteArray?

    @JvmStatic
    external fun aesGcmDecryptNative(
        key: ByteArray, iv: ByteArray, aad: ByteArray?, ciphertextAndTag: ByteArray
    ): ByteArray?

    /**
     * Tears the volume down. Returns false -- and leaves it retryable, with any
     * unwritten USB data still pending -- when the device refused the final flush.
     * [force] = true gives up on that data (removed device, or "lock anyway").
     */
    @JvmStatic
    external fun lockNative(volId: Int, force: Boolean): Boolean

    @JvmStatic
    external fun requestCancelUnlockNative(volId: Int)

   // Cheap, read-only pre-check for the unlock UI -- see
    // detectsAsPlainDiskImage's doc comment in session_prepare.cpp. Takes
    // an already-open fd and does NOT take ownership of it; the caller
    // must close it either way.
    @JvmStatic external fun detectsAsPlainDiskImageNative(fd: Int): Boolean

    @JvmStatic external fun probeContainerFormatNative(fd: Int): String?

    @JvmStatic external fun getMatchedCipherId(volId: Int): Int
    @JvmStatic external fun getMatchedHashId(volId: Int): Int
    @JvmStatic external fun getContainerFormat(volId: Int): Int
    @JvmStatic external fun listDirectory(dirPath: String, volId: Int): Array<String>?
    @JvmStatic external fun listSymlinks(dirPath: String, volId: Int): Array<String>?
    @JvmStatic external fun readSymlink(path: String, volId: Int): String?
    @JvmStatic external fun createSymlink(path: String, target: String, volId: Int): Boolean
    @JvmStatic external fun getFileSize(fileName: String, volId: Int): Long
    @JvmStatic external fun getFolderSize(dirPath: String, volId: Int): Long
    @JvmStatic external fun readFileChunk(fileName: String, offset: Long, length: Int, volId: Int): ByteArray?
    @JvmStatic external fun writeFileChunk(fileName: String, offset: Long, data: ByteArray, volId: Int): Boolean
    // opId <= 0 means "no progress/cancellation reporting wanted" (same
    // convention as copyFile) -- native no-ops the callback in that case.
    @JvmStatic external fun writeBackFile(targetFileName: String, sourcePath: String, volId: Int, opId: Int): Boolean
    @JvmStatic external fun extractFile(targetFileName: String, destPath: String, volId: Int, opId: Int = 0): Boolean
    @JvmStatic external fun deleteFile(targetFileName: String, volId: Int): Boolean
    @JvmStatic external fun createDirectory(dirPath: String, volId: Int): Boolean
    @JvmStatic external fun renameFile(oldPath: String, newPath: String, volId: Int): Boolean
    // opId <= 0 means "no progress reporting wanted" (same convention as
    // reportSplitJoinProgress) -- native no-ops the callback in that case.
    @JvmStatic external fun copyFile(srcPath: String, srcVolId: Int, destPath: String, destVolId: Int, opId: Int): Boolean
    @JvmStatic external fun setLastModifiedTime(path: String, epochSeconds: Long, volId: Int): Boolean
    @JvmStatic external fun getSpaceInfo(volId: Int): LongArray?
    @JvmStatic external fun getVaultInfo(volId: Int): Map<String, Any?>?

    @JvmStatic external fun unlockUsbAndListNative(
        password: String, pim: Int, volId: Int, deviceSizeBytes: Long,
        cipherId: Int = 255, hashId: Int = 255, preservedKey: ByteArray? = null,
        partitionOffsetHint: Long = -1L, keyfileFds: IntArray? = null, readOnly: Boolean = false,
        hiddenPassword: String? = null, hiddenPim: Int = 0,
        hiddenCipherId: Int = 255, hiddenHashId: Int = 255, hiddenKeyfileFds: IntArray? = null,
        useBackupHeader: Boolean = false
    ): Array<String>?

    // Returns a structured result map instead of a bare Boolean:
    // {"success": Boolean, "phase": String, "errorCode": String?,
    //  "errorMessage": String?, "offsetBytes": Long?, "sector": Long?,
    //  "sectorCount": Int?} -- see UsbCreateResult (usb_create_diagnostics.h)
    // on the native side. This is an internal Kotlin<->JNI contract change
    // only: UsbContainerHandlers.handleCreateUsbContainer still resolves
    // the Flutter-facing CREATE_USB_CONTAINER call as a plain boolean
    // success or a structured MethodChannel error, unchanged from before.
    // deviceSectorCount lets native independently validate the MBR/create
    // bounds against the real device capacity rather than trusting the
    // Kotlin-side size check alone; operationId is included in every
    // native LOGI line for this call so Kotlin and native logs can be
    // correlated for one createUsbContainer() attempt.
    @JvmStatic
    external fun createUsbContainerNative(
        volId: Int, partitionScheme: String, password: String, pim: Int, sizeBytes: Long, fileSystem: String,
        containerFormat: Int = 0, cipherId: Int = 255, hashId: Int = 255,
        keyfileFds: IntArray? = null, quickFormat: Boolean = false,
        deviceSectorCount: Long = 0L, operationId: String = "",
        userEntropy: ByteArray? = null,
        deviceSectorSize: Int = 512,
    ): Map<String, Any?>?

    /** PBKDF2-HMAC over raw password bytes. [hashKind]: 1 = SHA-1, 2 = SHA-256. */
    @JvmStatic
    external fun pbkdf2Native(
        password: ByteArray, salt: ByteArray, iterations: Int, outputLen: Int, hashKind: Int
    ): ByteArray?

    @JvmStatic
    external fun scryptNative(
        passphrase: ByteArray, salt: ByteArray, N: Int, r: Int, p: Int, dkLen: Int
    ): ByteArray?

    /** Like [scryptNative] but keeps at most 256 MiB of scrypt memory (slower for big N*r); null if unsupported. */
    @JvmStatic
    external fun scryptLowMemNative(
        passphrase: ByteArray, salt: ByteArray, N: Int, r: Int, p: Int, dkLen: Int
    ): ByteArray?

    @JvmStatic
    external fun argon2idNative(
        password: ByteArray, salt: ByteArray, memoryKiB: Int, iterations: Int, parallelism: Int, outputLen: Int
    ): ByteArray?

    @JvmStatic
    external fun xchacha20Poly1305OpenNative(
        key: ByteArray, nonce: ByteArray, aad: ByteArray?, ciphertextAndTag: ByteArray
    ): ByteArray?

    // See createUsbContainerNative's doc comment above -- same structured
    // result map / deviceSectorCount / operationId contract.
    @JvmStatic
    external fun createUsbContainerWithHiddenNative(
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
    ): Map<String, Any?>?

    @JvmStatic external fun openStream(targetFileName: String, volId: Int): Long
    @JvmStatic external fun readStream(streamPtr: Long, offset: Long, outBuffer: ByteArray, length: Int, volId: Int): Int
    @JvmStatic external fun closeStream(streamPtr: Long, volId: Int)

    @JvmStatic
    external fun nativeDiagnoseContainerFile(fd: Int, opId: Int = -1): IntArray?

    @JvmStatic
    external fun nativeRestoreLuks2BackupHeaderFile(fd: Int, opId: Int = -1): Boolean

    @JvmStatic
    external fun nativeRestoreVeraCryptBackupHeaderFile(
        fd: Int, password: String, pim: Int, cipherId: Int, hashId: Int, opId: Int = -1
    ): Int

    @JvmStatic
    external fun nativeDiagnoseMountedVolumeFilesystem(volId: Int, opId: Int = -1): Int

    @JvmStatic
    external fun nativeRunMountedVolumeFilesystemCheck(volId: Int, opId: Int = -1): Boolean
    
    /**
     * Turns the archive engine's opt-in timing lines (logcat tag `VE_PERF`, prefix `[archive-native]`) on or off.
     * Driven by the "Debug logging" setting, together with [VeLog.enabled].
     */
    @JvmStatic external fun archiveTraceSetEnabledNative(enabled: Boolean)
    @JvmStatic external fun archiveScanVaultNative(volId: Int, vaultPath: String, passphrase: String?): Map<String, Any>?
    @JvmStatic external fun archiveExtractVaultEntryNative(volId: Int, vaultPath: String, targetIndex: Int, passphrase: String?): Map<String, Any>?
    @JvmStatic external fun archiveExtractVaultAllNative(
        volId: Int, vaultPath: String, destDirPath: String, subPath: String?, passphrase: String?, opId: Int,
        entryIndices: IntArray?, destRelPaths: Array<String>?
    ): Map<String, Any>?
    /**
     * Opens the archive at [vaultPath] inside the folder vault behind [vaultHandle] (the handle of
     * `NativeVaultSession`) for the engine to read in place. The returned number (always <= -2) is passed to the
     * `archive*Fd*` functions where a file descriptor goes, and released with [archiveCloseFolderVaultInputNative].
     * -1 when the vault is closed or the path is not a file; callers then copy the archive out instead.
     */
    @JvmStatic external fun archiveOpenFolderVaultInputNative(vaultHandle: Long, vaultPath: String): Int
    @JvmStatic external fun archiveCloseFolderVaultInputNative(fd: Int)
    @JvmStatic external fun archiveScanFdNative(fd: Int, passphrase: String?): Map<String, Any>?
    @JvmStatic external fun archiveExtractFdEntryNative(fd: Int, targetIndex: Int, passphrase: String?): Map<String, Any>?
    @JvmStatic external fun archiveExtractFdEntryToFdNative(
        sourceFd: Int, targetIndex: Int, passphrase: String?, destFd: Int
    ): Map<String, Any>?
    @JvmStatic external fun archiveExtractFdToVaultNative(
        fd: Int, destVolId: Int, destDirPath: String, subPath: String?, passphrase: String?, opId: Int,
        entryIndices: IntArray?, destRelPaths: Array<String>?
    ): Map<String, Any>?

    /**
     * Extracts an archive straight into the folder vault behind [vaultHandle]: nothing is staged in the
     * clear on the device. Null when the vault is gone or read-only.
     */
    @JvmStatic external fun archiveExtractFdToFolderVaultNative(
        fd: Int, vaultHandle: Long, destDirPath: String, subPath: String?, passphrase: String?, opId: Int,
        entryIndices: IntArray?, destRelPaths: Array<String>?
    ): Map<String, Any>?

    @JvmStatic external fun archiveCreateVaultToFdNative(
        srcVolId: Int, vaultPaths: Array<String>, entryNames: Array<String>, modifiedSecs: LongArray,
        destFd: Int, format: Int, passphrase: String?, encryptFilenames: Boolean,
        compressionLevel: Int, compressionMethod: Int, opId: Int
    ): Boolean

    @JvmStatic external fun archiveCreateVaultToVaultNative(
        srcVolId: Int, vaultPaths: Array<String>, entryNames: Array<String>, modifiedSecs: LongArray,
        destVolId: Int, destVaultPath: String, format: Int, passphrase: String?, encryptFilenames: Boolean,
        compressionLevel: Int, compressionMethod: Int, opId: Int
    ): Boolean

    @JvmStatic external fun archiveCreateLocalToFdNative(
        localPaths: Array<String>, entryNames: Array<String>, modifiedSecs: LongArray,
        destFd: Int, format: Int, passphrase: String?, encryptFilenames: Boolean,
        compressionLevel: Int, compressionMethod: Int, opId: Int
    ): Boolean

    /**
     * Split (multi-part) archive: ZIP as a spanned set (`.z01`, `.z02`, ... and a last `.zip`)
     * or 7z as plain volumes (`.7z.001`, `.002`, ...). Only 7z and ZIP can be split.
     *
     * [srcVolId] / [destVolId] are `-1` for plain device paths, otherwise the unlocked vault the
     * paths live in. [destArchivePath] is where the unsplit archive would have gone
     * (`.../name.zip`, `.../name.7z`); the part names are derived from it. Parts are never
     * overwritten: if one already exists the call fails, and on any failure or cancellation the
     * parts written so far are deleted again. [compressionLevel] (-1 = default) and
     * [compressionMethod] (0 = the format's own) mean what they do for the single-file calls.
     */
    @JvmStatic external fun archiveCreateSplitNative(
        srcVolId: Int, srcPaths: Array<String>, entryNames: Array<String>, modifiedSecs: LongArray,
        destVolId: Int, destArchivePath: String, partSize: Long, format: Int,
        passphrase: String?, encryptFilenames: Boolean,
        compressionLevel: Int, compressionMethod: Int, opId: Int
    ): Boolean
    
    @JvmStatic external fun archiveExtractFdToLocalDirNative(
        fd: Int, destDirPath: String, subPath: String?, passphrase: String?, opId: Int,
        entryIndices: IntArray?, destRelPaths: Array<String>?
    ): Map<String, Any>?

            /** See repair_bridge.cpp's doc comment for the packed return shape. */
    @JvmStatic
    external fun nativeExportContainerHeader(fd: Int, opId: Int = -1): ByteArray?

    @JvmStatic
    external fun nativeRestoreContainerHeaderRegion(
        fd: Int, formatOrdinal: Int, payload: ByteArray, password: String?, pim: Int, cipherId: Int, hashId: Int,
        opId: Int = -1, keyfileFds: IntArray? = null
    ): Int    
    
    @JvmStatic
    external fun profileCarriersNative(
        carrierPaths: Array<String>?,
        carrierFds: IntArray?,
        safetyMarginPct: Int = 90
    ): Map<String, Any?>?

    @JvmStatic
    external fun createCompositeContainerNative(
        volId: Int,
        carrierPaths: Array<String>?,
        carrierFds: IntArray?,
        payloadOffsets: LongArray,
        extentLengths: LongArray,
        safetyMarginPct: Int = 10,
        password: String,
        pim: Int,
        fileSystem: String,
        containerFormat: Int = 0,
        cipherId: Int = 255,
        hashId: Int = 255,
        keyfileFds: IntArray? = null,
        quickFormat: Boolean = false,
        operationId: String? = null,
        userEntropy: ByteArray? = null
    ): Boolean

    /**
     * Returns null only on a JNI-level exception. On a normal call, always
     * returns a Map with a "success" Boolean; on success it also carries
     * "files" (List<String>, currently always empty); on failure it also
     * carries "errorCode" (String) -- see CompositeUnlockResult in
     * container_create_composite.h and composite_bridge.cpp for the codes.
     */
    @JvmStatic
    external fun unlockCompositeContainerNative(
        volId: Int,
        carrierPaths: Array<String>?,
        carrierFds: IntArray?,
        payloadOffsets: LongArray?,
        extentLengths: LongArray?,
        password: String,
        pim: Int,
        cipherId: Int = 255,
        hashId: Int = 255,
        keyfileFds: IntArray? = null,
        readOnly: Boolean = false
    ): Map<String, Any?>?

    @JvmStatic external fun usbGetDriverNative(fd: Int, interfaceId: Int): String?
    @JvmStatic external fun usbClearHaltNative(fd: Int, endpointAddress: Int): Int
    @JvmStatic external fun usbUaspOpenNative(fd: Int): Long
    @JvmStatic external fun usbUaspSupportsLargeTransferNative(handle: Long): Boolean
    @JvmStatic external fun usbUaspAllocStreamsNative(
        handle: Long, numStreams: Int, epStatus: Int, epDataIn: Int, epDataOut: Int
    ): Int
    @JvmStatic external fun usbUaspFreeStreamsNative(handle: Long): Int
    @JvmStatic external fun usbUaspCloseNative(handle: Long)
    @JvmStatic external fun usbUaspExecuteNative(
        handle: Long,
        epCmd: Int, epStatus: Int, epDataIn: Int, epDataOut: Int,
        useStreams: Boolean, streamId: Int,
        cmdIu: ByteArray,
        data: ByteArray?, dataOffset: Int, dataLen: Int, dirIn: Boolean,
        timeoutMs: Int,
        statusOut: ByteArray,
        metaOut: IntArray
    ): Int
}
