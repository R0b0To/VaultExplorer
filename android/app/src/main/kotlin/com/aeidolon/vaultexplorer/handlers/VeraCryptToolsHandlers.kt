package com.aeidolon.vaultexplorer.handlers

import com.aeidolon.vaultexplorer.ChannelRouter
import android.net.Uri
import android.system.Os
import com.aeidolon.vaultexplorer.errorOnUi
import com.aeidolon.vaultexplorer.successOnUi
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.NativeEngine
import com.aeidolon.vaultexplorer.NativeOpSupport
import com.aeidolon.vaultexplorer.invalidArgs

/**
 * Desktop-VeraCrypt volume operations on an existing container: volume expansion
 * (and, below, creating a hidden volume inside an existing volume).
 *
 * The native outcome code is passed to Dart untouched, as `outcome` in the success map. The error code and message
 * that go with each outcome are decided in one place for both platforms (lib/core/api/veracrypt_tool_outcomes.dart);
 * only a call that never reached the engine fails here (INVALID_ARGS, IO_ERROR).
 */
class VeraCryptToolsHandlers(
    private val activity: MainActivity,
    private val ioExecutor: ExecutorService,
    private val nativeOps: NativeOpSupport,
) {
    /** The channel methods this group serves; see [ChannelRouter]. */
    fun registerRoutes(router: ChannelRouter) {
        router.route("getContainerSizeInfo", ::handleGetContainerSizeInfo)
        router.route("expandVeraCryptContainer", ::handleExpandContainer)
        router.route("expandLuksContainer", ::handleExpandLuksContainer)
        router.route("growVeraCryptFileSystem", ::handleGrowFileSystem)
        router.route("growLuksFileSystem", ::handleGrowLuksFileSystem)
        router.route("expandBitLockerContainer", ::handleExpandBitLockerContainer)
        router.route("growBitLockerFileSystem", ::handleGrowBitLockerFileSystem)
        router.route("analyzeHiddenVolumeHost", ::handleAnalyzeHiddenHost)
        router.route("createHiddenVolumeInExisting", ::handleCreateHiddenInExisting)
    }

    /**
     * Current size of the picked container file and the free space on the storage holding it, so the expand screen
     * can show what the new size is relative to. freeBytes is null when the file system can't report it.
     */
    fun handleGetContainerSizeInfo(call: MethodCall, result: MethodChannel.Result) {
        val uri = call.argument<String>("uri")
        if (uri.isNullOrEmpty()) {
            result.invalidArgs("uri is required")
            return
        }
        ioExecutor.execute {
            try {
                val pfd = activity.contentResolver.openFileDescriptor(Uri.parse(uri), "r")
                    ?: throw Exception("Could not open file descriptor")
                val info = pfd.use {
                    val free = runCatching {
                        val st = Os.fstatvfs(it.fileDescriptor)
                        st.f_bavail * st.f_frsize
                    }.getOrNull()
                    mapOf("sizeBytes" to it.statSize, "freeBytes" to free)
                }
                result.successOnUi(activity, info)
            } catch (e: Exception) {
                result.errorOnUi(activity, "IO_ERROR", e.message, null)
            }
        }
    }

    fun handleExpandContainer(call: MethodCall, result: MethodChannel.Result) {
        val uri = call.argument<String>("uri")
        val password = call.argument<String>("password") ?: ""
        val pim = call.argument<Number>("pim")?.toInt() ?: 0
        val cipherId = call.argument<Number>("cipherId")?.toInt() ?: 255
        val hashId = call.argument<Number>("hashId")?.toInt() ?: 255
        val keyfilePaths = call.argument<List<String>>("keyfilePaths")
        val newSizeBytes = call.argument<Number>("newSizeBytes")?.toLong() ?: 0L
        val initFreeSpace = call.argument<Boolean>("initFreeSpace") ?: true
        val growFileSystem = call.argument<Boolean>("growFileSystem") ?: true
        if (uri.isNullOrEmpty() || newSizeBytes <= 0L || (password.isEmpty() && keyfilePaths.isNullOrEmpty())) {
            result.invalidArgs("uri, newSizeBytes and a password or keyfile are required")
            return
        }
        runFileSystemTool(result, uri, keyfilePaths) { pfd, keyfileFds ->
            NativeEngine.expandVeraCryptContainerNative(
                pfd, password, pim, cipherId, hashId, keyfileFds, newSizeBytes, initFreeSpace, growFileSystem,
            )
        }
    }

    /** Expands a LUKS1/LUKS2 file container. A keyfile replaces the typed password, like cryptsetup. */
    fun handleExpandLuksContainer(call: MethodCall, result: MethodChannel.Result) {
        val uri = call.argument<String>("uri")
        val password = call.argument<String>("password") ?: ""
        val keyfilePaths = call.argument<List<String>>("keyfilePaths")
        val newSizeBytes = call.argument<Number>("newSizeBytes")?.toLong() ?: 0L
        val initFreeSpace = call.argument<Boolean>("initFreeSpace") ?: true
        val growFileSystem = call.argument<Boolean>("growFileSystem") ?: true
        if (uri.isNullOrEmpty() || newSizeBytes <= 0L || (password.isEmpty() && keyfilePaths.isNullOrEmpty())) {
            result.invalidArgs("uri, newSizeBytes and a password or keyfile are required")
            return
        }
        runFileSystemTool(result, uri, keyfilePaths) { pfd, keyfileFds ->
            NativeEngine.expandLuksContainerNative(
                pfd, password, keyfileFds, newSizeBytes, initFreeSpace, growFileSystem,
            )
        }
    }

    /**
     * Expands a raw single-volume BitLocker file container. BitLocker has no keyfiles here: the credential is a
     * password or a 48-digit recovery key, both typed into [password].
     */
    fun handleExpandBitLockerContainer(call: MethodCall, result: MethodChannel.Result) {
        val uri = call.argument<String>("uri")
        val password = call.argument<String>("password") ?: ""
        val newSizeBytes = call.argument<Number>("newSizeBytes")?.toLong() ?: 0L
        val initFreeSpace = call.argument<Boolean>("initFreeSpace") ?: false
        val growFileSystem = call.argument<Boolean>("growFileSystem") ?: true
        if (uri.isNullOrEmpty() || newSizeBytes <= 0L || password.isEmpty()) {
            result.invalidArgs("uri, newSizeBytes and a password or recovery key are required")
            return
        }
        runFileSystemTool(result, uri, null) { pfd, _ ->
            NativeEngine.expandBitLockerContainerNative(pfd, password, newSizeBytes, initFreeSpace, growFileSystem)
        }
    }

    /** Retries only the NTFS grow step of a BitLocker volume whose metadata already records the larger size. */
    fun handleGrowBitLockerFileSystem(call: MethodCall, result: MethodChannel.Result) {
        val uri = call.argument<String>("uri")
        val password = call.argument<String>("password") ?: ""
        if (uri.isNullOrEmpty() || password.isEmpty()) {
            result.invalidArgs("uri and a password or recovery key are required")
            return
        }
        runFileSystemTool(result, uri, null) { pfd, _ ->
            NativeEngine.growBitLockerFileSystemNative(pfd, password)
        }
    }

    /** Grows only the file system of a volume that was expanded earlier, into the space it does not use yet. */
    fun handleGrowFileSystem(call: MethodCall, result: MethodChannel.Result) {
        val uri = call.argument<String>("uri")
        val password = call.argument<String>("password") ?: ""
        val pim = call.argument<Number>("pim")?.toInt() ?: 0
        val cipherId = call.argument<Number>("cipherId")?.toInt() ?: 255
        val hashId = call.argument<Number>("hashId")?.toInt() ?: 255
        val keyfilePaths = call.argument<List<String>>("keyfilePaths")
        if (uri.isNullOrEmpty() || (password.isEmpty() && keyfilePaths.isNullOrEmpty())) {
            result.invalidArgs("uri and a password or keyfile are required")
            return
        }
        runFileSystemTool(result, uri, keyfilePaths) { pfd, keyfileFds ->
            NativeEngine.growVeraCryptFileSystemNative(pfd, password, pim, cipherId, hashId, keyfileFds)
        }
    }

    /** Retries only the LUKS filesystem grow step without changing the container geometry. */
    fun handleGrowLuksFileSystem(call: MethodCall, result: MethodChannel.Result) {
        val uri = call.argument<String>("uri")
        val password = call.argument<String>("password") ?: ""
        val keyfilePaths = call.argument<List<String>>("keyfilePaths")
        if (uri.isNullOrEmpty() || (password.isEmpty() && keyfilePaths.isNullOrEmpty())) {
            result.invalidArgs("uri and a password or keyfile are required")
            return
        }
        runFileSystemTool(result, uri, keyfilePaths) { pfd, keyfileFds ->
            NativeEngine.growLuksFileSystemNative(pfd, password, keyfileFds)
        }
    }

    /**
     * Shared plumbing of the expand / grow-file-system calls: keyfile fds first (as in the other handlers, so a keyfile
     * that fails to open can't strand the detached container fd), then the native call. Success is a map
     * {outcome, fsStatus, fsKind}: the engine's own numbers (outcome 0 = done, see ve_engine.h "container tools";
     * fsStatus is FsGrowStatus from fs_grow.h, -1 when the file system step was not run; fsKind is fsKindCode).
     */
    private fun runFileSystemTool(
        result: MethodChannel.Result, uri: String, keyfilePaths: List<String>?,
        nativeCall: (pfd: Int, keyfileFds: IntArray?) -> IntArray?,
    ) {
        ioExecutor.execute {
            try {
                val keyfileFds = nativeOps.openKeyfileFds(keyfilePaths)
                val pfd = activity.contentResolver.openFileDescriptor(Uri.parse(uri), "rw")
                    ?: throw Exception("Could not open file descriptor")
                val out = nativeCall(pfd.detachFd(), keyfileFds)
                activity.runOnUiThread {
                    result.success(
                        mapOf(
                            "outcome" to (out?.getOrNull(0) ?: 4),
                            "fsStatus" to (out?.getOrNull(1) ?: -1),
                            "fsKind" to (out?.getOrNull(2) ?: 0),
                        )
                    )
                }
            } catch (e: Exception) {
                result.errorOnUi(activity, "IO_ERROR", e.message, null)
            }
        }
    }

    /** Reads the outer volume's cluster map and reports the largest hidden volume that fits at its end. */
    fun handleAnalyzeHiddenHost(call: MethodCall, result: MethodChannel.Result) {
        val uri = call.argument<String>("uri")
        val password = call.argument<String>("password") ?: ""
        val pim = call.argument<Number>("pim")?.toInt() ?: 0
        val cipherId = call.argument<Number>("cipherId")?.toInt() ?: 255
        val hashId = call.argument<Number>("hashId")?.toInt() ?: 255
        val keyfilePaths = call.argument<List<String>>("keyfilePaths")
        if (uri.isNullOrEmpty() || (password.isEmpty() && keyfilePaths.isNullOrEmpty())) {
            result.invalidArgs("uri and a password or keyfile are required")
            return
        }
        ioExecutor.execute {
            try {
                val keyfileFds = nativeOps.openKeyfileFds(keyfilePaths)
                val pfd = activity.contentResolver.openFileDescriptor(Uri.parse(uri), "r")
                    ?: throw Exception("Could not open file descriptor")
                val out = NativeEngine.analyzeHiddenVolumeHostNative(pfd.detachFd(), password, pim, cipherId, hashId, keyfileFds)
                activity.runOnUiThread {
                    if (out == null || out.size < 4) {
                        result.error("IO_ERROR", "Analysis failed", null)
                    } else {
                        result.success(
                            mapOf("outcome" to out[0].toInt(), "fsKind" to out[1], "clusterSize" to out[2], "maxHiddenBytes" to out[3])
                        )
                    }
                }
            } catch (e: Exception) {
                result.errorOnUi(activity, "IO_ERROR", e.message, null)
            }
        }
    }

    /** Adds a hidden volume to an existing standard volume (desktop VeraCrypt "direct mode"). */
    fun handleCreateHiddenInExisting(call: MethodCall, result: MethodChannel.Result) {
        val uri = call.argument<String>("uri")
        val outerPassword = call.argument<String>("outerPassword") ?: ""
        val outerPim = call.argument<Number>("outerPim")?.toInt() ?: 0
        val outerCipherId = call.argument<Number>("outerCipherId")?.toInt() ?: 255
        val outerHashId = call.argument<Number>("outerHashId")?.toInt() ?: 255
        val outerKeyfilePaths = call.argument<List<String>>("outerKeyfilePaths")
        val hiddenPassword = call.argument<String>("hiddenPassword") ?: ""
        val hiddenPim = call.argument<Number>("hiddenPim")?.toInt() ?: 0
        val hiddenFileSystem = call.argument<String>("hiddenFileSystem") ?: "exFAT"
        val hiddenSizeBytes = call.argument<Number>("hiddenSizeBytes")?.toLong() ?: 0L
        val hiddenCipherId = call.argument<Number>("hiddenCipherId")?.toInt() ?: 255
        val hiddenHashId = call.argument<Number>("hiddenHashId")?.toInt() ?: 255
        val hiddenKeyfilePaths = call.argument<List<String>>("hiddenKeyfilePaths")
        val quickFormat = call.argument<Boolean>("quickFormat") ?: false
        val userEntropy = call.argument<ByteArray>("userEntropy")
        if (uri.isNullOrEmpty() || hiddenSizeBytes <= 0L ||
            (outerPassword.isEmpty() && outerKeyfilePaths.isNullOrEmpty()) ||
            (hiddenPassword.isEmpty() && hiddenKeyfilePaths.isNullOrEmpty())) {
            result.invalidArgs("uri, hiddenSizeBytes and passwords/keyfiles are required")
            return
        }
        ioExecutor.execute {
            try {
                val outerKeyfileFds = nativeOps.openKeyfileFds(outerKeyfilePaths)
                val hiddenKeyfileFds = nativeOps.openKeyfileFds(hiddenKeyfilePaths)
                val pfd = activity.contentResolver.openFileDescriptor(Uri.parse(uri), "rw")
                    ?: throw Exception("Could not open file descriptor")
                val outcome = NativeEngine.createHiddenVolumeInExistingNative(
                    pfd.detachFd(), outerPassword, outerPim, outerCipherId, outerHashId, outerKeyfileFds,
                    hiddenPassword, hiddenPim, hiddenFileSystem, hiddenSizeBytes,
                    hiddenCipherId, hiddenHashId, hiddenKeyfileFds, quickFormat, userEntropy,
                )
                result.successOnUi(activity, mapOf("outcome" to outcome))
            } catch (e: Exception) {
                result.errorOnUi(activity, "IO_ERROR", e.message, null)
            }
        }
    }
}
