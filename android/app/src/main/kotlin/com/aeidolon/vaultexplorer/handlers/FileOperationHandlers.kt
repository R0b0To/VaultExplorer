package com.aeidolon.vaultexplorer.handlers

import com.aeidolon.vaultexplorer.ChannelRouter
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import com.aeidolon.vaultexplorer.container.ContainerFileSystem
import com.aeidolon.vaultexplorer.container.ContainerSessionRegistry
import com.aeidolon.vaultexplorer.AppExecutors
import com.aeidolon.vaultexplorer.NativeOpSupport
import com.aeidolon.vaultexplorer.invalidArgs
import com.aeidolon.vaultexplorer.bridge.CopyProgressBridge
import com.aeidolon.vaultexplorer.cancellation.CopyCancellation

class FileOperationHandlers(
    private val nativeOps: NativeOpSupport,
    private val fullResExecutor: ExecutorService,
) {
    /** The channel methods this group serves; see [ChannelRouter]. */
    fun registerRoutes(router: ChannelRouter) {
        router.route("decryptFile", ::handleDecryptFile)
        router.route("getFileSize", ::handleGetFileSize)
        router.route("getFolderSize", ::handleGetFolderSize)
        router.route("readFileChunk", ::handleReadFileChunk)
        router.route("getMediaFileSize", ::handleGetMediaFileSize)
        router.route("readMediaFileChunk", ::handleReadMediaFileChunk)
        router.route("listDirectory", ::handleListDirectory)
        router.route("listVaultSymlinks", ::handleListVaultSymlinks)
        router.route("readVaultSymlink", ::handleReadVaultSymlink)
        router.route("getHiddenEntryCount", ::handleGetHiddenEntryCount)
        router.route("createDirectory", ::handleCreateDirectory)
        router.route("createVaultSymlink", ::handleCreateVaultSymlink)
        router.route("renameFile", ::handleRenameFile)
        router.route("copyFile", ::handleCopyFile)
        router.route("cancelCopy", ::handleCancelCopy)
        router.route("clearCopyState", ::handleClearCopyState)
        router.route("writeBackFile", ::handleWriteBackFile)
        router.route("setLastModifiedTime", ::handleSetLastModifiedTime)
        router.route("getSpaceInfo", ::handleGetSpaceInfo)
        router.route("getVaultInfo", ::handleGetVaultInfo)
        router.route("deleteFile", ::handleDeleteFile)
        router.route("writeFileChunk", ::handleWriteFileChunk)
        router.route("beginBatchWrite", ::handleBeginBatchWrite)
        router.route("endBatchWrite", ::handleEndBatchWrite)
        router.route("beginBatchDelete", ::handleBeginBatchDelete)
        router.route("endBatchDelete", ::handleEndBatchDelete)
    }

    companion object {
        const val MAX_CHUNK_BYTES = 64 * 1024 * 1024  // 64 MB
    }

    // Process-wide pool whose idle threads exit. This used to be a per-instance
    // fixed pool, i.e. 4 more threads stranded on every MainActivity re-creation.
    private val queryExecutor: ExecutorService = AppExecutors.query

    fun handleDecryptFile(call: MethodCall, result: MethodChannel.Result) {
        val fileName = call.argument<String>("fileName")
        val destPath = call.argument<String>("destPath")
        // opId is optional and, unlike handleCopyFile, always singlePass:
        // this handler is never called as one half of a two-step copy (see
        // ContainerFileSystem.copyFile's own extractFileLocked call, which
        // goes around this handler entirely), so the full byte count is
        // this file's whole budget, not half of it -- see
        // VaultBackend.extractFile's singlePass doc.
        val opId = call.argument<Int>("opId") ?: 0
        if (fileName == null || destPath == null) {
            result.invalidArgs("fileName and destPath required")
            return
        }
        nativeOps.runNativeOp(call.argument<String>("filePath"), result) { volId ->
            try {
                ContainerFileSystem.extractToFile(volId, fileName, destPath, opId, singlePass = true)
            } finally {
                // See handleCopyFile's identical flush -- otherwise the tail of
                // the file (up to one 50ms throttle window) never reaches Dart.
                // A no-op for formats that don't report through CopyProgressBridge
                // here (e.g. opId == 0, or a raw disk-image source with no
                // per-chunk hook of its own).
                if (opId > 0) CopyProgressBridge.flushPending(opId)
            }
        }
    }

    fun handleGetFileSize(call: MethodCall, result: MethodChannel.Result) {
        val fileName = call.argument<String>("fileName")
        if (fileName == null) {
            result.invalidArgs("fileName required")
            return
        }
        nativeOps.runNativeOp(call.argument<String>("filePath"), result, executor = queryExecutor, label = "getFileSize") { volId ->
            ContainerFileSystem.getFileSize(volId, fileName)
        }
    }

    fun handleGetFolderSize(call: MethodCall, result: MethodChannel.Result) {
        val dirPath = call.argument<String>("dirPath") ?: ""
        nativeOps.runNativeOp(call.argument<String>("filePath"), result, executor = queryExecutor) { volId ->
            ContainerFileSystem.getFolderSize(volId, dirPath)
        }
    }

    fun handleReadFileChunk(call: MethodCall, result: MethodChannel.Result) {
        val fileName = call.argument<String>("fileName")
        val offset    = call.argument<Number>("offset")?.toLong() ?: 0L
        val length    = call.argument<Number>("length")?.toInt() ?: 0
        if (fileName == null) {
            result.invalidArgs("fileName required")
            return
        }
        if (length <= 0 || length > MAX_CHUNK_BYTES) {
            result.invalidArgs("length must be between 1 and $MAX_CHUNK_BYTES bytes")
            return
        }
        nativeOps.runNativeOp(call.argument<String>("filePath"), result, label = "readFileChunk") { volId ->
            ContainerFileSystem.readFileChunk(volId, fileName, offset, length)
        }
    }

    fun handleGetMediaFileSize(call: MethodCall, result: MethodChannel.Result) {
        val fileName = call.argument<String>("fileName")
        if (fileName == null) {
            result.invalidArgs("fileName required")
            return
        }
        nativeOps.runNativeOp(call.argument<String>("filePath"), result, executor = fullResExecutor) { volId ->
            ContainerFileSystem.getFileSize(volId, fileName)
        }
    }

    fun handleReadMediaFileChunk(call: MethodCall, result: MethodChannel.Result) {
        val fileName = call.argument<String>("fileName")
        val offset    = call.argument<Number>("offset")?.toLong() ?: 0L
        val length    = call.argument<Number>("length")?.toInt() ?: 0
        if (fileName == null) {
            result.invalidArgs("fileName required")
            return
        }
        if (length <= 0 || length > MAX_CHUNK_BYTES) {
            result.invalidArgs("length must be between 1 and $MAX_CHUNK_BYTES bytes")
            return
        }
        nativeOps.runNativeOp(call.argument<String>("filePath"), result, executor = fullResExecutor) { volId ->
            ContainerFileSystem.readFileChunk(volId, fileName, offset, length)
        }
    }

    fun handleListDirectory(call: MethodCall, result: MethodChannel.Result) {
        val dirPath = call.argument<String>("dirPath") ?: ""
        val refresh = call.argument<Boolean>("refresh") ?: false
        nativeOps.runNativeOp(call.argument<String>("filePath"), result, executor = queryExecutor, label = "listDirectory") { volId ->
            if (refresh) {
                ContainerFileSystem.invalidateCache(volId, dirPath)
            }
            ContainerFileSystem.listDirectory(volId, dirPath)?.toList()
        }
    }

    // Symlinks (Cryptomator and ext/NTFS disk images) plus the hidden-entry
    // count (Cryptomator only). Read-only queries, same executor as listing.
    fun handleListVaultSymlinks(call: MethodCall, result: MethodChannel.Result) {
        val dirPath = call.argument<String>("dirPath") ?: ""
        nativeOps.runNativeOp(call.argument<String>("filePath"), result, executor = queryExecutor, label = "listSymlinks") { volId ->
            ContainerFileSystem.listSymlinks(volId, dirPath).toList()
        }
    }

    fun handleReadVaultSymlink(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        if (path == null) {
            result.invalidArgs("path required")
            return
        }
        nativeOps.runNativeOp(call.argument<String>("filePath"), result, executor = queryExecutor) { volId ->
            ContainerFileSystem.readSymlink(volId, path)   // null: not a (readable) symlink
        }
    }

    fun handleGetHiddenEntryCount(call: MethodCall, result: MethodChannel.Result) {
        val dirPath = call.argument<String>("dirPath") ?: ""
        nativeOps.runNativeOp(call.argument<String>("filePath"), result, executor = queryExecutor) { volId ->
            ContainerFileSystem.hiddenEntryCount(volId, dirPath)
        }
    }

    fun handleCreateDirectory(call: MethodCall, result: MethodChannel.Result) {
        val dirPath = call.argument<String>("dirPath")
        if (dirPath == null) {
            result.invalidArgs("dirPath required")
            return
        }
        nativeOps.runNativeOp(call.argument<String>("filePath"), result, op = "createDirectory") { volId ->
            ContainerFileSystem.createDirectory(volId, dirPath)
        }
    }

    /** Creates a symbolic link inside a Cryptomator vault. [target] is stored exactly as given. */
    fun handleCreateVaultSymlink(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        val target = call.argument<String>("target")
        if (path == null || target == null) {
            result.invalidArgs("path and target required")
            return
        }
        nativeOps.runNativeOp(call.argument<String>("filePath"), result) { volId ->
            ContainerFileSystem.createSymlink(volId, path, target)
        }
    }

    fun handleRenameFile(call: MethodCall, result: MethodChannel.Result) {
        val oldPath = call.argument<String>("oldPath")
        val newPath = call.argument<String>("newPath")
        if (oldPath == null || newPath == null) {
            result.invalidArgs("oldPath and newPath required")
            return
        }
        nativeOps.runNativeOp(call.argument<String>("filePath"), result, op = "renameFile") { volId ->
            ContainerFileSystem.renameFile(volId, oldPath, newPath)
        }
    }

    fun handleCopyFile(call: MethodCall, result: MethodChannel.Result) {
        val srcPath = call.argument<String>("srcPath")
        val destPath = call.argument<String>("destPath")
        val srcUri = call.argument<String>("srcUri")
        val destUri = call.argument<String>("destUri")
        // opId is optional -- absent/0 just means the caller doesn't want
        // progress callbacks (see CopyProgressBridge / NativeEngine.copyFile).
        val opId = call.argument<Int>("opId") ?: 0
        if (srcPath == null || destPath == null || srcUri == null || destUri == null) {
            result.invalidArgs("srcPath, destPath, srcUri, and destUri required")
            return
        }
        nativeOps.runNativeOp(srcUri, result, op = "copyFile") { srcVolId ->
            val destVolId = ContainerSessionRegistry.getVolumeIdByUri(destUri)
                ?: throw IllegalStateException("NOT_UNLOCKED: dest")
            try {
                ContainerFileSystem.copyFile(srcVolId, srcPath, destVolId, destPath, opId)
            } finally {
                // Flush whatever's still sitting in the 50ms throttle window --
                // otherwise the tail of the file (up to one throttle interval's
                // worth of chunks) never reaches Dart and transferredBytes falls
                // permanently short of totalBytes for this file.
                if (opId > 0) CopyProgressBridge.flushPending(opId)
            }
        }
    }

    fun handleCancelCopy(call: MethodCall, result: MethodChannel.Result) {
        val opId = call.argument<Number>("opId")?.toInt()
        if (opId == null) {
            result.invalidArgs("opId required")
            return
        }
        CopyCancellation.cancel(opId)
        result.success(true)
    }

    /**
     * Called once from Dart's FileOperationService._run() finally block,
     * after every item in a copy/move op.id has finished -- NOT per-file
     * (unlike CopyProgressBridge.flushPending above). Clearing
     * CopyCancellation mid-operation would incorrectly "un-cancel" other
     * items still in flight under the same shared opId.
     */
    fun handleClearCopyState(call: MethodCall, result: MethodChannel.Result) {
        val opId = call.argument<Number>("opId")?.toInt()
        if (opId == null) {
            result.invalidArgs("opId required")
            return
        }
        CopyCancellation.clear(opId)
        CopyProgressBridge.clear(opId)
        result.success(true)
    }

    fun handleWriteBackFile(call: MethodCall, result: MethodChannel.Result) {
        val fileName   = call.argument<String>("fileName")
        val sourcePath = call.argument<String>("sourcePath")
        // See handleDecryptFile's identical comment -- always singlePass here.
        val opId = call.argument<Int>("opId") ?: 0
        if (fileName == null || sourcePath == null) {
            result.invalidArgs("fileName and sourcePath required")
            return
        }
        nativeOps.runNativeOp(call.argument<String>("filePath"), result, op = "writeBackFile") { volId ->
            try {
                ContainerFileSystem.writeBackFile(volId, fileName, sourcePath, opId, singlePass = true)
            } finally {
                if (opId > 0) CopyProgressBridge.flushPending(opId)
            }
        }
    }

    fun handleSetLastModifiedTime(call: MethodCall, result: MethodChannel.Result) {
        val fileName = call.argument<String>("fileName")
        val epochSecs = call.argument<Number>("epochSeconds")?.toLong()
        if (fileName == null || epochSecs == null) {
            result.invalidArgs("fileName and epochSeconds required")
            return
        }
        nativeOps.runNativeOp(call.argument<String>("filePath"), result) { volId ->
            ContainerFileSystem.setLastModifiedTime(volId, fileName, epochSecs)
        }
    }

    fun handleGetSpaceInfo(call: MethodCall, result: MethodChannel.Result) {
        nativeOps.runNativeOp(call.argument<String>("filePath"), result, executor = queryExecutor) { volId ->
            ContainerFileSystem.getSpaceInfo(volId)?.toList()
        }
    }

    fun handleGetVaultInfo(call: MethodCall, result: MethodChannel.Result) {
        nativeOps.runNativeOp(call.argument<String>("filePath"), result, executor = queryExecutor) { volId ->
            ContainerFileSystem.getVaultInfo(volId)
        }
    }

    fun handleDeleteFile(call: MethodCall, result: MethodChannel.Result) {
        val fileName = call.argument<String>("fileName")
        if (fileName == null) {
            result.invalidArgs("fileName required")
            return
        }
        nativeOps.runNativeOp(call.argument<String>("filePath"), result, op = "deleteFile") { volId ->
            ContainerFileSystem.deleteFile(volId, fileName)
        }
    }

    fun handleWriteFileChunk(call: MethodCall, result: MethodChannel.Result) {
        val fileName = call.argument<String>("fileName")
        val offset   = call.argument<Number>("offset")?.toLong() ?: 0L
        val data     = call.argument<ByteArray>("data")
        if (fileName == null || data == null) {
            result.invalidArgs("fileName and data required")
            return
        }
        if (data.size > MAX_CHUNK_BYTES) {
            result.invalidArgs("Chunk too large (max $MAX_CHUNK_BYTES bytes)")
            return
        }
        nativeOps.runNativeOp(call.argument<String>("filePath"), result, op = "writeFileChunk") { volId ->
            ContainerFileSystem.writeFileChunk(volId, fileName, offset, data)
        }
    }

    fun handleBeginBatchWrite(call: MethodCall, result: MethodChannel.Result) {
        nativeOps.runNativeOp(call.argument<String>("filePath"), result) { volId ->
            ContainerFileSystem.beginBatchWrite(volId)
            true
        }
    }

    fun handleEndBatchWrite(call: MethodCall, result: MethodChannel.Result) {
        nativeOps.runNativeOp(call.argument<String>("filePath"), result) { volId ->
            ContainerFileSystem.endBatchWrite(volId)
            true
        }
    }

    fun handleBeginBatchDelete(call: MethodCall, result: MethodChannel.Result) {
        nativeOps.runNativeOp(call.argument<String>("filePath"), result) { volId ->
            ContainerFileSystem.beginBatchDelete(volId)
            true
        }
    }

    fun handleEndBatchDelete(call: MethodCall, result: MethodChannel.Result) {
        nativeOps.runNativeOp(call.argument<String>("filePath"), result) { volId ->
            ContainerFileSystem.endBatchDelete(volId)
            true
        }
    }
}
    

