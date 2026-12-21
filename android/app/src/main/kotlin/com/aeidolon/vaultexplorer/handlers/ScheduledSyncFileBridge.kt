package com.aeidolon.vaultexplorer.handlers

import android.content.Context
import android.net.Uri
import android.os.Handler
import android.os.Looper
import com.aeidolon.vaultexplorer.cancellation.CopyCancellation
import com.aeidolon.vaultexplorer.container.ContainerFileSystem
import com.aeidolon.vaultexplorer.container.ContainerSessionRegistry
import com.aeidolon.vaultexplorer.saf.SafStorageManager
import com.aeidolon.vaultexplorer.saf.UriToPath
import com.aeidolon.vaultexplorer.automation.VaultAutomationProgress
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.Executors
import com.aeidolon.vaultexplorer.invalidArgs

/** The narrow native file API required by the headless Dart sync runner. */
internal class ScheduledSyncFileBridge(context: Context) : MethodChannel.MethodCallHandler {
    private val appContext = context.applicationContext
    private val saf = SafStorageManager(appContext)
    private val executor = Executors.newFixedThreadPool(2)
    private val main = Handler(Looper.getMainLooper())
    private val hashSessions = ConcurrentHashMap<Int, MessageDigest>()

    fun dispose() {
        executor.shutdownNow()
        hashSessions.clear()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getFileSize" -> vaultCall(call, result) { volId ->
                ContainerFileSystem.getFileSize(volId, requiredString(call, "fileName"))
            }
            "readFileChunk" -> handleReadFileChunk(call, result)
            "writeFileChunk" -> handleWriteFileChunk(call, result)
            "finishWrite" -> handleFinishWrite(call, result)
            "listDirectory" -> handleListDirectory(call, result)
            "createDirectory" -> vaultCall(call, result) { volId ->
                ContainerFileSystem.createDirectory(volId, requiredString(call, "dirPath"))
            }
            "renameFile" -> handleRenameFile(call, result)
            "deleteFile" -> vaultCall(call, result) { volId ->
                ContainerFileSystem.deleteFile(volId, requiredString(call, "fileName"))
            }
            "setLastModifiedTime" -> handleSetLastModifiedTime(call, result)
            "writeBackFile" -> handleWriteBackFile(call, result)
            "decryptFile" -> handleDecryptFile(call, result)
            "copyFile" -> handleCopyFile(call, result)
            "cancelCopy" -> handleCancelCopy(call, result)
            "clearCopyState" -> handleClearCopyState(call, result)
            "safCanListDirectory" -> safCall(call, result) { tree, path ->
                saf.canListDirectory(tree, path)
            }
            "safListDirectory" -> safCall(call, result) { tree, path ->
                saf.listDirectory(tree, path, call.argument<Boolean>("refresh") == true).map { it.toWire() }
            }
            "safGetFileSize" -> safCall(call, result) { tree, path -> saf.getFileSize(tree, path) }
            "safReadFileChunk" -> handleSafReadFileChunk(call, result)
            "safWriteFileChunk" -> handleSafWriteFileChunk(call, result)
            "safCreateDirectory" -> handleSafCreateDirectory(call, result)
            "safRenameFile" -> handleSafRenameFile(call, result)
            "safDeleteFile" -> handleSafDeleteFile(call, result)
            "beginHashSession" -> handleBeginHashSession(call, result)
            "updateHashSession" -> handleUpdateHashSession(call, result)
            "finishHashSession" -> handleFinishHashSession(call, result)
            "discardHashSession" -> handleDiscardHashSession(call, result)
            "getSyncTargetBinding" -> handleGetSyncTargetBinding(call, result)
            "getMountedVolumeId" -> run(result) {
                ContainerSessionRegistry.getVolumeIdByUri(requiredString(call, "vaultUri"))
            }
            "getRawPath" -> run(result) {
                UriToPath.getRawPath(Uri.parse(requiredString(call, "uri")))
            }
            "updateAutomationSyncProgress" -> handleUpdateAutomationSyncProgress(call, result)
            else -> result.notImplemented()
        }
    }

    private fun handleReadFileChunk(call: MethodCall, result: MethodChannel.Result) {
        vaultCall(call, result) { volId ->
            ContainerFileSystem.readFileChunk(
                volId,
                requiredString(call, "fileName"),
                number(call, "offset").toLong(),
                number(call, "length").toInt(),
            )
        }
    }

    private fun handleWriteFileChunk(call: MethodCall, result: MethodChannel.Result) {
        vaultCall(call, result) { volId ->
            ContainerFileSystem.writeFileChunk(
                volId,
                requiredString(call, "fileName"),
                number(call, "offset").toLong(),
                call.argument<ByteArray>("data") ?: error("data is required"),
            )
        }
    }

    private fun handleFinishWrite(call: MethodCall, result: MethodChannel.Result) {
        run(result) {
            ContainerFileSystem.finishWrite(
                number(call, "volId").toInt(),
                requiredString(call, "path"),
            )
        }
    }

    private fun handleListDirectory(call: MethodCall, result: MethodChannel.Result) {
        vaultCall(call, result) { volId ->
            val path = call.argument<String>("dirPath") ?: ""
            if (call.argument<Boolean>("refresh") == true) {
                ContainerFileSystem.invalidateCache(volId, path)
            }
            ContainerFileSystem.listDirectory(volId, path)?.toList()
        }
    }

    private fun handleRenameFile(call: MethodCall, result: MethodChannel.Result) {
        vaultCall(call, result) { volId ->
            ContainerFileSystem.renameFile(
                volId,
                requiredString(call, "oldPath"),
                requiredString(call, "newPath"),
            )
        }
    }

    private fun handleSetLastModifiedTime(call: MethodCall, result: MethodChannel.Result) {
        vaultCall(call, result) { volId ->
            ContainerFileSystem.setLastModifiedTime(
                volId,
                requiredString(call, "fileName"),
                number(call, "epochSeconds").toLong(),
            )
        }
    }

    private fun handleWriteBackFile(call: MethodCall, result: MethodChannel.Result) {
        vaultCall(call, result) { volId ->
            ContainerFileSystem.writeBackFile(
                volId,
                requiredString(call, "fileName"),
                requiredString(call, "sourcePath"),
                number(call, "opId", 0).toInt(),
            )
        }
    }

    private fun handleDecryptFile(call: MethodCall, result: MethodChannel.Result) {
        vaultCall(call, result) { volId ->
            ContainerFileSystem.extractToFile(
                volId,
                requiredString(call, "fileName"),
                requiredString(call, "destPath"),
                number(call, "opId", 0).toInt(),
                singlePass = true,
            )
        }
    }

    private fun handleCopyFile(call: MethodCall, result: MethodChannel.Result) {
        run(result) {
            val srcVol = ContainerSessionRegistry.getVolumeIdByUri(requiredString(call, "srcUri"))
                ?: error("Source vault is not mounted")
            val destVol = ContainerSessionRegistry.getVolumeIdByUri(requiredString(call, "destUri"))
                ?: error("Destination vault is not mounted")
            ContainerFileSystem.copyFile(
                srcVol,
                requiredString(call, "srcPath"),
                destVol,
                requiredString(call, "destPath"),
                number(call, "opId", 0).toInt(),
            )
        }
    }

    private fun handleCancelCopy(call: MethodCall, result: MethodChannel.Result) {
        run(result) {
            CopyCancellation.cancel(number(call, "opId").toInt())
            true
        }
    }

    private fun handleClearCopyState(call: MethodCall, result: MethodChannel.Result) {
        run(result) {
            CopyCancellation.clear(number(call, "opId").toInt())
            true
        }
    }

    private fun handleSafReadFileChunk(call: MethodCall, result: MethodChannel.Result) {
        safCall(call, result) { tree, path ->
            saf.readFileChunk(
                tree,
                path,
                number(call, "offset").toLong(),
                number(call, "length").toInt(),
            )
        }
    }

    private fun handleSafWriteFileChunk(call: MethodCall, result: MethodChannel.Result) {
        safCall(call, result) { tree, path ->
            saf.writeFileChunk(
                tree,
                path,
                number(call, "offset").toLong(),
                call.argument<ByteArray>("data") ?: error("data is required"),
            )
        }
    }

    private fun handleSafCreateDirectory(call: MethodCall, result: MethodChannel.Result) {
        run(result) {
            saf.createDirectory(
                Uri.parse(requiredString(call, "treeUri")),
                call.argument<String>("parentPath") ?: "",
                requiredString(call, "dirName"),
            )
        }
    }

    private fun handleSafRenameFile(call: MethodCall, result: MethodChannel.Result) {
        run(result) {
            saf.renameFile(
                Uri.parse(requiredString(call, "treeUri")),
                requiredString(call, "filePath"),
                requiredString(call, "newName"),
            )
        }
    }

    private fun handleSafDeleteFile(call: MethodCall, result: MethodChannel.Result) {
        run(result) {
            saf.deleteRecursively(
                Uri.parse(requiredString(call, "treeUri")),
                requiredString(call, "filePath"),
            )
        }
    }

    private fun handleBeginHashSession(call: MethodCall, result: MethodChannel.Result) {
        run(result) {
            val opId = number(call, "opId").toInt()
            val algorithms = call.argument<List<String>>("algorithms") ?: error("algorithms are required")
            require(algorithms == listOf("SHA-256")) { "Scheduled sync only supports SHA-256" }
            hashSessions[opId] = MessageDigest.getInstance("SHA-256")
            null
        }
    }

    private fun handleUpdateHashSession(call: MethodCall, result: MethodChannel.Result) {
        run(result) {
            val digest = hashSessions[number(call, "opId").toInt()] ?: error("Hash session is missing")
            digest.update(call.argument<ByteArray>("bytes") ?: error("bytes are required"))
            null
        }
    }

    private fun handleFinishHashSession(call: MethodCall, result: MethodChannel.Result) {
        run(result) {
            val opId = number(call, "opId").toInt()
            val digest = hashSessions.remove(opId) ?: error("Hash session is missing")
            mapOf("SHA-256" to digest.digest().joinToString("") { "%02x".format(it) })
        }
    }

    private fun handleDiscardHashSession(call: MethodCall, result: MethodChannel.Result) {
        run(result) {
            hashSessions.remove(number(call, "opId").toInt())
            null
        }
    }

    private fun handleGetSyncTargetBinding(call: MethodCall, result: MethodChannel.Result) {
        run(result) {
            ScheduledSyncHandlers.getSyncTargetBinding(
                appContext,
                requiredString(call, "vaultUri"),
                requiredString(call, "ruleId"),
            )
        }
    }

    private fun handleUpdateAutomationSyncProgress(call: MethodCall, result: MethodChannel.Result) {
        run(result) {
            val progress = call.argument<Number>("progress")?.toInt()
            VaultAutomationProgress.updateProgress(
                opId = number(call, "opId").toInt(),
                text = requiredString(call, "text"),
                progress = progress,
                max = number(call, "max", 1000).toInt(),
                indeterminate = call.argument<Boolean>("indeterminate") ?: (progress == null),
            )
            null
        }
    }


    private fun vaultCall(
        call: MethodCall,
        result: MethodChannel.Result,
        operation: (Int) -> Any?,
    ) {
        val vaultUri = call.argument<String>("filePath")
        if (vaultUri.isNullOrBlank()) {
            result.invalidArgs("filePath is required")
            return
        }
        val volId = ContainerSessionRegistry.getVolumeIdByUri(vaultUri)
        if (volId == null) {
            result.error("NOT_MOUNTED", "Vault is not mounted", null)
            return
        }
        run(result) { operation(volId) }
    }

    private fun safCall(
        call: MethodCall,
        result: MethodChannel.Result,
        operation: (Uri, String) -> Any?,
    ) {
        val tree = call.argument<String>("treeUri")
        if (tree.isNullOrBlank()) {
            result.invalidArgs("treeUri is required")
            return
        }
        val path = call.argument<String>("filePath") ?: call.argument<String>("dirPath") ?: ""
        run(result) { operation(Uri.parse(tree), path) }
    }

    private fun run(result: MethodChannel.Result, operation: () -> Any?) {
        executor.execute {
            try {
                val value = operation()
                main.post { result.success(value) }
            } catch (e: Exception) {
                main.post { result.error("SCHEDULED_SYNC_IO", e.message ?: "I/O failed", null) }
            }
        }
    }

    private fun requiredString(call: MethodCall, key: String): String =
        call.argument<String>(key)?.takeIf { it.isNotEmpty() } ?: error("$key is required")

    private fun number(call: MethodCall, key: String, default: Number? = null): Number =
        call.argument<Number>(key) ?: default ?: error("$key is required")
}
