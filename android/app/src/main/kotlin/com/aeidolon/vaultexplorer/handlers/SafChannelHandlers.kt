package com.aeidolon.vaultexplorer.handlers

import android.net.Uri
import com.aeidolon.vaultexplorer.ChannelRouter
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.VeLog
import com.aeidolon.vaultexplorer.bridge.CopyProgressBridge
import com.aeidolon.vaultexplorer.container.ContainerFileSystem
import com.aeidolon.vaultexplorer.invalidArgs
import com.aeidolon.vaultexplorer.saf.UriToPath
import com.aeidolon.vaultexplorer.successOnUi
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService

/**
 * Storage Access Framework tree operations (`saf*`), storage-volume listing and raw-path
 * resolution on the engine channel. Every call parses its arguments on the platform thread and
 * does the I/O on [ioExecutor]; results go back on the UI thread.
 */
class SafChannelHandlers(
    private val activity: MainActivity,
    private val ioExecutor: ExecutorService,
) {
    private val safStorageManager get() = activity.safStorageManager

    /** The channel methods this group serves; see [ChannelRouter]. */
    fun registerRoutes(router: ChannelRouter) {
        router.route("resolveRawStoragePath", ::handleResolveRawStoragePath)
        router.route("safListDirectory", ::handleSafListDirectory)
        router.route("safCheckTreeAccess", ::handleSafCheckTreeAccess)
        router.route("safCanListDirectory", ::handleSafCanListDirectory)
        router.route("safGetFileSize", ::handleSafGetFileSize)
        router.route("safReadFileChunk", ::handleSafReadFileChunk)
        router.route("safWriteFileChunk", ::handleSafWriteFileChunk)
        router.route("safCreateFile", ::handleSafCreateFile)
        router.route("safCreateDirectory", ::handleSafCreateDirectory)
        router.route("safRenameFile", ::handleSafRenameFile)
        router.route("safMoveFile", ::handleSafMoveFile)
        router.route("safDeleteFile", ::handleSafDeleteFile)
        router.route("safGetSpaceInfo", ::handleSafGetSpaceInfo)
        router.route("safOpenWithApp", ::handleSafOpenWithApp)
        router.route("safShareFiles", ::handleSafShareFiles)
        router.route("safGetDocumentUri", ::handleSafGetDocumentUri)
        router.route("safCopyFile", ::handleSafCopyFile)
        router.route("safCopyVaultFile", ::handleSafCopyVaultFile)
        router.route("safGetRealPath", ::handleSafGetRealPath)
        router.route("getStorageVolumes") { _, result -> handleGetStorageVolumes(result) }
    }

    private fun handleResolveRawStoragePath(call: MethodCall, result: MethodChannel.Result) {
        val rawUri = call.argument<String>("uri")
        if (rawUri.isNullOrBlank()) {
            result.invalidArgs("uri is required")
        } else {
            val resolved = UriToPath.getRawPath(Uri.parse(rawUri))
            result.success(resolved)
        }

    }

    private fun handleSafListDirectory(call: MethodCall, result: MethodChannel.Result) {
        val treeUri = Uri.parse(call.argument<String>("treeUri") ?: "")
        val dirPath = call.argument<String>("dirPath") ?: ""
        val refresh = call.argument<Boolean>("refresh") ?: false
        ioExecutor.execute {
            val entries = safStorageManager.listDirectory(treeUri, dirPath, refresh)
            val list = entries.map { it.toWire() }
            result.successOnUi(activity, list)
        }

    }

    private fun handleSafCheckTreeAccess(call: MethodCall, result: MethodChannel.Result) {
        val treeUri = Uri.parse(call.argument<String>("treeUri") ?: "")
        VeLog.w("MainActivity") {
            "safCheckTreeAccess dispatched: authority=${treeUri.authority}"
        }
        ioExecutor.execute {
            val accessible = safStorageManager.isTreeAccessible(treeUri)
            result.successOnUi(activity, accessible)
        }

    }

    private fun handleSafCanListDirectory(call: MethodCall, result: MethodChannel.Result) {
        val treeUri = Uri.parse(call.argument<String>("treeUri") ?: "")
        val dirPath = call.argument<String>("dirPath") ?: ""
        ioExecutor.execute {
            val readable = safStorageManager.canListDirectory(treeUri, dirPath)
            result.successOnUi(activity, readable)
        }

    }

    private fun handleSafGetFileSize(call: MethodCall, result: MethodChannel.Result) {
        val treeUri = Uri.parse(call.argument<String>("treeUri") ?: "")
        val filePath = call.argument<String>("filePath") ?: ""
        ioExecutor.execute {
            val size = safStorageManager.getFileSize(treeUri, filePath)
            result.successOnUi(activity, size)
        }

    }

    private fun handleSafReadFileChunk(call: MethodCall, result: MethodChannel.Result) {
        val treeUri = Uri.parse(call.argument<String>("treeUri") ?: "")
        val filePath = call.argument<String>("filePath") ?: ""
        val offset = (call.argument<Number>("offset") ?: 0).toLong()
        val length = call.argument<Int>("length") ?: 0
        ioExecutor.execute {
            try {
                val bytes = safStorageManager.readFileChunk(treeUri, filePath, offset, length)
                result.successOnUi(activity, bytes)
            } catch (t: Throwable) {
                VeLog.e(TAG, t) { "SAF_READ_FILE_CHUNK failed: ${t.message}" }
                if (t is OutOfMemoryError) System.gc()
                result.successOnUi(activity, null)
            }
        }

    }

    private fun handleSafWriteFileChunk(call: MethodCall, result: MethodChannel.Result) {
        val treeUri = Uri.parse(call.argument<String>("treeUri") ?: "")
        val filePath = call.argument<String>("filePath") ?: ""
        val offset = (call.argument<Number>("offset") ?: 0).toLong()
        val data = call.argument<ByteArray>("data") ?: byteArrayOf()
        ioExecutor.execute {
            val ok = safStorageManager.writeFileChunk(treeUri, filePath, offset, data)
            result.successOnUi(activity, ok)
        }

    }

    private fun handleSafCreateFile(call: MethodCall, result: MethodChannel.Result) {
        val treeUri = Uri.parse(call.argument<String>("treeUri") ?: "")
        val filePath = call.argument<String>("filePath") ?: ""
        val mimeType = call.argument<String>("mimeType")
        ioExecutor.execute {
            val ok = safStorageManager.createFile(treeUri, filePath, mimeType)
            result.successOnUi(activity, ok)
        }

    }

    private fun handleSafCreateDirectory(call: MethodCall, result: MethodChannel.Result) {
        val treeUri = Uri.parse(call.argument<String>("treeUri") ?: "")
        val parentPath = call.argument<String>("parentPath") ?: ""
        val dirName = call.argument<String>("dirName") ?: ""
        ioExecutor.execute {
            val ok = safStorageManager.createDirectory(treeUri, parentPath, dirName)
            result.successOnUi(activity, ok)
        }

    }

    private fun handleSafRenameFile(call: MethodCall, result: MethodChannel.Result) {
        val treeUri = Uri.parse(call.argument<String>("treeUri") ?: "")
        val filePath = call.argument<String>("filePath") ?: ""
        val newName = call.argument<String>("newName") ?: ""
        ioExecutor.execute {
            val ok = safStorageManager.renameFile(treeUri, filePath, newName)
            result.successOnUi(activity, ok)
        }

    }

    private fun handleSafMoveFile(call: MethodCall, result: MethodChannel.Result) {
        val treeUri = Uri.parse(call.argument<String>("treeUri") ?: "")
        val sourcePath = call.argument<String>("sourcePath") ?: ""
        val destPath = call.argument<String>("destPath") ?: ""
        ioExecutor.execute {
            val ok = safStorageManager.moveFile(treeUri, sourcePath, destPath)
            result.successOnUi(activity, ok)
        }

    }

    private fun handleSafDeleteFile(call: MethodCall, result: MethodChannel.Result) {
        val treeUri = Uri.parse(call.argument<String>("treeUri") ?: "")
        val filePath = call.argument<String>("filePath") ?: ""
        ioExecutor.execute {
            val ok = safStorageManager.deleteRecursively(treeUri, filePath)
            result.successOnUi(activity, ok)
        }

    }

    private fun handleSafGetSpaceInfo(call: MethodCall, result: MethodChannel.Result) {
        val treeUri = Uri.parse(call.argument<String>("treeUri") ?: "")
        ioExecutor.execute {
            val space = safStorageManager.getSpaceInfo(treeUri)
            result.successOnUi(activity, space)
        }

    }

    private fun handleSafOpenWithApp(call: MethodCall, result: MethodChannel.Result) {
        val treeUri = Uri.parse(call.argument<String>("treeUri") ?: "")
        val filePath = call.argument<String>("filePath") ?: ""
        val mimeType = call.argument<String>("mimeType")
        val packageName = call.argument<String>("packageName")
        val requestId = call.argument<String>("requestId")
        val ok = safStorageManager.openWithApp(treeUri, filePath, mimeType, packageName, requestId)
        result.success(ok)

    }

    private fun handleSafShareFiles(call: MethodCall, result: MethodChannel.Result) {
        val treeUri = Uri.parse(call.argument<String>("treeUri") ?: "")
        val filePaths = call.argument<List<String>>("filePaths") ?: emptyList()
        val directoryPaths = call.argument<List<String>>("directoryPaths")?.toSet() ?: emptySet()
        val ok = safStorageManager.shareFiles(treeUri, filePaths, directoryPaths)
        result.success(ok)

    }

    private fun handleSafGetDocumentUri(call: MethodCall, result: MethodChannel.Result) {
        val treeUri = Uri.parse(call.argument<String>("treeUri") ?: "")
        val filePath = call.argument<String>("filePath") ?: ""
        val docUri = safStorageManager.getDocumentUri(treeUri, filePath)
        result.success(docUri?.toString())

    }

    private fun handleSafCopyFile(call: MethodCall, result: MethodChannel.Result) {
        val srcTreeUri = call.argument<String>("srcTreeUri")?.let { Uri.parse(it) }
        val srcPath = call.argument<String>("srcPath") ?: ""
        val destTreeUri = call.argument<String>("destTreeUri")?.let { Uri.parse(it) }
        val destPath = call.argument<String>("destPath") ?: ""
        ioExecutor.execute {
            // Anything thrown on this thread is uncaught and takes the
            // whole app down; a failed copy is just a `false`.
            val ok = try {
                safStorageManager.copyFile(srcTreeUri, srcPath, destTreeUri, destPath)
            } catch (t: Throwable) {
                VeLog.e(TAG, t) { "SAF_COPY_FILE failed: ${t.message}" }
                false
            }
            result.successOnUi(activity, ok)
        }

    }

    private fun handleSafCopyVaultFile(call: MethodCall, result: MethodChannel.Result) {
        val srcVolId = call.argument<Int>("srcVolId") ?: -1
        val srcPath = call.argument<String>("srcPath") ?: ""
        val destTreeUri = Uri.parse(call.argument<String>("destTreeUri") ?: "")
        val destPath = call.argument<String>("destPath") ?: ""
        val opId = call.argument<Int>("opId") ?: 0
        ioExecutor.execute {
            val ok = try {
                if (srcVolId < 0 || destPath.isEmpty()) false
                else ContainerFileSystem
                    .copyFileToSafStorage(
                        srcVolId,
                        srcPath,
                        destTreeUri,
                        destPath,
                        safStorageManager,
                        opId,
                    )
            } catch (t: Throwable) {
                VeLog.e(TAG, t) { "SAF_COPY_VAULT_FILE failed: ${t.message}" }
                false
            } finally {
                if (opId > 0) CopyProgressBridge.flushPending(opId)
            }
            result.successOnUi(activity, ok)
        }

    }

    private fun handleSafGetRealPath(call: MethodCall, result: MethodChannel.Result) {
        val treeUri = call.argument<String>("treeUri")?.let { Uri.parse(it) }
        val path = call.argument<String>("path") ?: ""
        ioExecutor.execute {
            val real = try {
                safStorageManager.getRealPath(treeUri, path)
            } catch (_: Throwable) {
                null
            }
            result.successOnUi(activity, real)
        }

    }

    private fun handleGetStorageVolumes(result: MethodChannel.Result) {
        ioExecutor.execute {
            val volumes = try {
                safStorageManager.getStorageVolumes()
            } catch (_: Throwable) {
                emptyList<Map<String, Any?>>()
            }
            result.successOnUi(activity, volumes)
        }

    }

    private companion object {
        const val TAG = "SafChannel"
    }
}
