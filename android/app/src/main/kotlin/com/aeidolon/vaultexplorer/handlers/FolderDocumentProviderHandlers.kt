package com.aeidolon.vaultexplorer.handlers

import android.os.CancellationSignal
import android.provider.DocumentsContract
import com.aeidolon.vaultexplorer.ChannelRouter
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.bridge.DartEvents
import com.aeidolon.vaultexplorer.bridge.EngineChannels
import com.aeidolon.vaultexplorer.container.ContainerSession
import com.aeidolon.vaultexplorer.container.ContainerSessionRegistry
import com.aeidolon.vaultexplorer.container.ExternalReadCopy
import com.aeidolon.vaultexplorer.container.ExternalReadCopySettings
import com.aeidolon.vaultexplorer.container.SubFolderMount
import com.aeidolon.vaultexplorer.invalidArgs
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.ExecutorService

/**
 * Mounts/unmounts a single folder inside an already-unlocked container as
 * its own DocumentsProvider root — independent of the whole-container
 * [ContainerSession.documentProvider] toggle handled in [VaultUnlockHandlers].
 * Also serves the persisted opt-in [ExternalReadCopySettings] compatibility
 * toggle and pre-decrypt preparation shared by [ContainerDocumentsProvider]
 * and [ContainerShareProvider].
 */
class FolderDocumentProviderHandlers(
    private val activity: MainActivity,
    private val ioExecutor: ExecutorService,
) {
    /** The channel methods this group serves; see [ChannelRouter]. */
    fun registerRoutes(router: ChannelRouter) {
        router.route("mountContainerFolder", ::handleMountContainerFolder)
        router.route("unmountContainerFolder", ::handleUnmountContainerFolder)
        router.route("getMountedContainerFolders", ::handleGetMountedContainerFolders)
        router.route("isExternalReadCompatEnabled", ::handleIsExternalReadCompatEnabled)
        router.route("setExternalReadCompatEnabled", ::handleSetExternalReadCompatEnabled)
        router.route("prepareExternalReadCopy", ::handlePrepareExternalReadCopy)
        router.route("cancelExternalReadCopy", ::handleCancelExternalReadCopy)
        router.route("getExternalReadCopyCacheInfo", ::handleGetExternalReadCopyCacheInfo)
        router.route("clearExternalReadCopyCache", ::handleClearExternalReadCopyCache)
    }

    companion object {
        private const val AUTHORITY = "com.aeidolon.vaultexplorer.documents"
    }

    private val prepareSignals = ConcurrentHashMap<Int, CancellationSignal>()

    private fun notifyRootsChanged() {
        activity.contentResolver.notifyChange(DocumentsContract.buildRootsUri(AUTHORITY), null)
    }

    fun handleMountContainerFolder(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("filePath")
        val fatPath = call.argument<String>("path")
        val displayName = call.argument<String>("displayName")
        if (uriString == null || fatPath.isNullOrEmpty()) {
            result.invalidArgs("filePath and path are required")
            return
        }
        val volId = ContainerSessionRegistry.getVolumeIdByUri(uriString)
        val session = volId?.let { ContainerSessionRegistry.activeSessions[it] }
        if (session == null) {
            result.success(false)
            return
        }
        session.subFolderMounts[fatPath] = SubFolderMount(
            fatPath = fatPath,
            displayName = displayName ?: fatPath.substringAfterLast("/"),
            autoMount = session.subFolderMounts[fatPath]?.autoMount ?: false,
        )
        notifyRootsChanged()
        result.success(true)
    }

    fun handleUnmountContainerFolder(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("filePath")
        val fatPath = call.argument<String>("path")
        if (uriString == null || fatPath.isNullOrEmpty()) {
            result.invalidArgs("filePath and path are required")
            return
        }
        val volId = ContainerSessionRegistry.getVolumeIdByUri(uriString)
        val session = volId?.let { ContainerSessionRegistry.activeSessions[it] }
        val removed = session?.subFolderMounts?.remove(fatPath) != null
        if (removed) notifyRootsChanged()
        result.success(removed)
    }

    fun handleGetMountedContainerFolders(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("filePath")
        if (uriString == null) {
            result.invalidArgs("filePath is required")
            return
        }
        val volId = ContainerSessionRegistry.getVolumeIdByUri(uriString)
        val session = volId?.let { ContainerSessionRegistry.activeSessions[it] }
        result.success(session?.subFolderMounts?.keys?.toList() ?: emptyList<String>())
    }

    fun handleIsExternalReadCompatEnabled(call: MethodCall, result: MethodChannel.Result) {
        result.success(ExternalReadCopySettings.isEnabled(activity))
    }

    fun handleSetExternalReadCompatEnabled(call: MethodCall, result: MethodChannel.Result) {
        val enabled = call.argument<Boolean>("enabled")
        if (enabled == null) {
            result.invalidArgs("enabled is required")
            return
        }
        ExternalReadCopySettings.setEnabled(activity, enabled)
        if (!enabled) {
            ioExecutor.execute {
                ExternalReadCopy.wipeAll()
                activity.runOnUiThread { result.success(null) }
            }
            return
        }
        result.success(null)
    }

    /**
     * Decrypts [fileName] into [ExternalReadCopy] before the app picker opens,
     * emitting throttled `onExternalReadCopyProgress` events for [opId].
     * Replies with [ExternalReadCopy.PrepareResult.wire].
     */
    fun handlePrepareExternalReadCopy(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("filePath")
        val fileName = call.argument<String>("fileName")
        val opId = (call.argument<Number>("opId"))?.toInt() ?: 0
        if (uriString == null || fileName.isNullOrEmpty()) {
            result.invalidArgs("filePath and fileName are required")
            return
        }
        if (!ExternalReadCopySettings.isEnabled(activity)) {
            result.success(ExternalReadCopy.PrepareResult.SKIPPED.wire)
            return
        }
        val volId = ContainerSessionRegistry.getVolumeIdByUri(uriString)
        if (volId == null) {
            result.success(ExternalReadCopy.PrepareResult.NOT_MOUNTED.wire)
            return
        }
        // Register before hopping threads so an early cancel hits the signal.
        val signal = if (opId > 0) CancellationSignal().also { prepareSignals[opId] = it } else null
        val onProgress: ((Long, Long) -> Unit)? = if (opId > 0) {
            { bytesDone, bytesTotal ->
                DartEvents.post(EngineChannels.forOperation(opId), "onExternalReadCopyProgress") {
                    mapOf(
                        "opId" to opId,
                        "bytesDone" to bytesDone,
                        "bytesTotal" to bytesTotal,
                    )
                }
            }
        } else {
            null
        }
        ioExecutor.execute {
            val outcome = try {
                ExternalReadCopy.prepare(activity, volId, fileName, signal, onProgress)
            } finally {
                if (opId > 0 && signal != null) prepareSignals.remove(opId, signal)
            }
            activity.runOnUiThread { result.success(outcome.wire) }
        }
    }

    fun handleCancelExternalReadCopy(call: MethodCall, result: MethodChannel.Result) {
        val opId = (call.argument<Number>("opId"))?.toInt() ?: 0
        if (opId > 0) prepareSignals[opId]?.cancel()
        result.success(null)
    }

    /** `{usedBytes, budgetBytes, count}`; returns zeros while the mode is off without initializing [ExternalReadCopy]. */
    fun handleGetExternalReadCopyCacheInfo(call: MethodCall, result: MethodChannel.Result) {
        val usage = if (ExternalReadCopySettings.isEnabled(activity)) {
            ExternalReadCopy.cacheUsage()
        } else {
            ExternalReadCopy.CacheUsage(usedBytes = 0L, count = 0)
        }
        result.success(
            mapOf(
                "usedBytes" to usage.usedBytes,
                "budgetBytes" to ExternalReadCopy.MAX_KEPT_BYTES,
                "count" to usage.count,
            ),
        )
    }

    /** Truncates and closes every kept copy immediately; replies with the bytes released. */
    fun handleClearExternalReadCopyCache(call: MethodCall, result: MethodChannel.Result) {
        ioExecutor.execute {
            val freed = ExternalReadCopy.wipeAll(reason = "cleared by user")
            activity.runOnUiThread { result.success(freed) }
        }
    }
}
