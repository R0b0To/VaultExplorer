package com.aeidolon.vaultexplorer.volman

import com.aeidolon.vaultexplorer.NativeEngine

/**
 * JNI surface of the platform-neutral volume manager (cpp/volman, bridged by
 * cpp/jni/volman_bridge.cpp).
 *
 * The manager holds unlocked volumes of *both* families behind one interface and does the
 * dispatch, locking and cross-volume work in C++, so that a desktop front-end gets exactly the
 * same behaviour without re-implementing [com.aeidolon.vaultexplorer.container.ContainerEngine].
 * Android moves over one operation at a time; today that is listing a folder, the size lookups,
 * create / rename / delete / set-modified-time, and copying a file between volumes.
 *
 * Slots are attached lazily, right before use ([nativeAttachBlock] / [nativeAttachFolderVault]),
 * and cleaned up by the native side itself: a slot whose container was locked, or whose vault was
 * closed, is dropped on the next attach. Nothing has to be told when a volume is locked.
 */
internal object NativeVolumeManager {
    /** [nativeCopyFile] results. */
    const val COPY_OK = 0
    const val COPY_FAILED = 1
    /** A slot is empty or its volume was locked: nothing was copied, use the Kotlin path. */
    const val COPY_NOT_ATTACHED = 2
    const val COPY_CANCELLED = 3

    val isAvailable: Boolean = NativeEngine.isLoaded && try {
        nativeInit()
        true
    } catch (_: UnsatisfiedLinkError) {
        false
    }

    @JvmStatic external fun nativeInit()

    /** Engine block-device volume [volId] into manager slot [volId]. False if it is not unlocked or a live folder vault holds the slot. */
    @JvmStatic external fun nativeAttachBlock(volId: Int): Boolean

    /** The folder vault behind a [com.aeidolon.vaultexplorer.foldervault.NativeFolderVault] handle into manager slot [volId]; the session is shared, not copied. */
    @JvmStatic external fun nativeAttachFolderVault(volId: Int, handle: Long, tag: String): Boolean

    /**
     * One folder of an attached volume as wire entries. Null if it could not be read, never because it
     * is empty.
     */
    @JvmStatic external fun nativeListDirectory(volId: Int, path: String): Array<String>?

    /** -1 if the file cannot be read. */
    @JvmStatic external fun nativeGetFileSize(volId: Int, path: String): Long

    /** Total size of the files under a folder. */
    @JvmStatic external fun nativeGetFolderSize(volId: Int, path: String): Long

    // The four below throw IllegalStateException READ_ONLY on a read-only disk image.
    @JvmStatic external fun nativeCreateDirectory(volId: Int, path: String): Boolean
    @JvmStatic external fun nativeRenameFile(volId: Int, from: String, to: String): Boolean
    @JvmStatic external fun nativeDeleteFile(volId: Int, path: String): Boolean
    @JvmStatic external fun nativeSetLastModifiedTime(volId: Int, path: String, epochSeconds: Long): Boolean

    @JvmStatic external fun nativeListSymlinks(volId: Int, path: String): Array<String>?
    @JvmStatic external fun nativeReadSymlink(volId: Int, path: String): String?
    @JvmStatic external fun nativeCreateSymlink(volId: Int, path: String, target: String): Boolean
    /** Entries that exist on disk but are not listed (folder vaults). -1 = unknown. */
    @JvmStatic external fun nativeHiddenEntryCount(volId: Int, path: String): Int

    /** A read handle for one file; 0 if it cannot be opened. It dies with its volume. */
    @JvmStatic external fun nativeOpenStream(volId: Int, path: String): Long

    /** Bytes read into the start of [out], 0 at end of file, -1 on failure. */
    @JvmStatic external fun nativeReadStream(volId: Int, handle: Long, offset: Long, out: ByteArray, length: Int): Int
    @JvmStatic external fun nativeCloseStream(volId: Int, handle: Long)

    /** A disk image answers null at end of file; a folder vault may answer an empty array. */
    @JvmStatic external fun nativeReadFileChunk(volId: Int, path: String, offset: Long, length: Int): ByteArray?

    /** Throws IllegalStateException READ_ONLY on a read-only disk image. */
    @JvmStatic external fun nativeWriteFileChunk(volId: Int, path: String, offset: Long, data: ByteArray): Boolean
    @JvmStatic external fun nativeFinishWrite(volId: Int, path: String): Boolean

    /** In-place write, disk images only; false for a folder vault. Never truncates. */
    @JvmStatic external fun nativeWriteFileAt(volId: Int, path: String, offset: Long, data: ByteArray): Boolean
    /** Disk images only. Growing zero-fills. */
    @JvmStatic external fun nativeTruncateFile(volId: Int, path: String, size: Long): Boolean

    /**
     * One file between two attached volumes, through memory only. Replaces the destination; a failed
     * or cancelled copy removes what it created. Progress and cancellation follow [opId] (0 = untracked),
     * on the same channels as every other copy ([com.aeidolon.vaultexplorer.bridge.CopyProgressBridge],
     * [com.aeidolon.vaultexplorer.cancellation.CopyCancellation]). Returns one of the COPY_ constants.
     */
    @JvmStatic external fun nativeCopyFile(srcVol: Int, srcPath: String, dstVol: Int, dstPath: String, opId: Int): Int
}
