package com.aeidolon.vaultexplorer.handlers

import com.aeidolon.vaultexplorer.ChannelRouter
import android.net.Uri
import android.os.ParcelFileDescriptor
import android.provider.DocumentsContract
import com.aeidolon.vaultexplorer.successOnUi
import java.util.Base64
import androidx.documentfile.provider.DocumentFile
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.ExecutorService
import kotlin.concurrent.withLock
import com.aeidolon.vaultexplorer.container.ContainerEngine
import com.aeidolon.vaultexplorer.container.ContainerLifecycleCore
import com.aeidolon.vaultexplorer.container.ContainerSessionRegistry
import com.aeidolon.vaultexplorer.container.SplitFuseThread
import com.aeidolon.vaultexplorer.service.VaultKeepAliveService
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.NativeOpSupport
import com.aeidolon.vaultexplorer.UriNameResolver
import com.aeidolon.vaultexplorer.VeLog
import com.aeidolon.vaultexplorer.invalidArgs
import com.aeidolon.vaultexplorer.censorUri

data class UnlockArgs(
    val password: String,
    val pim: Int,
    val displayName: String?,
    val docProvider: Boolean,
    val autoMountFolders: List<String>?,
    val cipherId: Int,
    val hashId: Int,
    val preservedKey: ByteArray?,
    val cacheDerivedKey: Boolean,
    val keyfilePaths: List<String>?,
    val readOnly: Boolean,
    val protectHiddenVolume: Boolean,
    val hiddenPassword: String?,
    val hiddenPim: Int,
    val hiddenCipherId: Int,
    val hiddenHashId: Int,
    val hiddenKeyfilePaths: List<String>?,
    val useBackupHeader: Boolean = false,
)

fun parseUnlockArgs(
    call: MethodCall,
    result: MethodChannel.Result,
    sourceIdentifier: String?,
    sourceIdentifierArgName: String,
): UnlockArgs? {
    val password    = call.argument<String>("password")
    val pim         = call.argument<Number>("pim")?.toInt() ?: 0
    val displayName = call.argument<String>("displayName")
    val docProvider = call.argument<Boolean>("documentProvider") ?: false
    val autoMountFolders = call.argument<List<String>>("autoMountFolders")
    val cipherId    = call.argument<Number>("cipherId")?.toInt() ?: 255
    val hashId      = call.argument<Number>("hashId")?.toInt() ?: 255
    val preservedKeyBase64 = call.argument<String>("preservedKey")
    val preservedKey = preservedKeyBase64?.let {
        try { Base64.getDecoder().decode(it) } catch (_: IllegalArgumentException) { null }
    }
    if (preservedKey != null) {
        VeLog.i("VaultExplorer_C++") { "Unlock request is using preserved key" }
    }
    val cacheDerivedKey = call.argument<Boolean>("cacheDerivedKey") ?: false
    val keyfilePaths = call.argument<List<String>>("keyfilePaths")
    val readOnly = call.argument<Boolean>("readOnly") ?: false
    val useBackupHeader = call.argument<Boolean>("useBackupHeader") ?: false
    val protectHiddenVolume = call.argument<Boolean>("protectHiddenVolume") ?: false
    val hiddenPassword = call.argument<String>("hiddenVolumePassword")
    val hiddenPim = call.argument<Number>("hiddenVolumePim")?.toInt() ?: 0
    val hiddenCipherId = call.argument<Number>("hiddenVolumeCipherId")?.toInt() ?: 255
    val hiddenHashId = call.argument<Number>("hiddenVolumeHashId")?.toInt() ?: 255
    val hiddenKeyfilePaths = call.argument<List<String>>("hiddenVolumeKeyfilePaths")

    if (sourceIdentifier == null || password == null) {
        result.invalidArgs("$sourceIdentifierArgName and password required")
        return null
    }
    // A container may turn out to have no encryption layer at all -- e.g. a
    // directly-formatted, unencrypted VHD/VHDX (see prepareSession's
    // plain-VHD/VHDX fallback in session_prepare.cpp) -- in which case no
    // password or keyfile is needed to mount it. Whether that's actually
    // the case isn't knowable here without reading the file (the unlock UI
    // can ask ahead of time via ContainerEngine.detectsAsPlainDiskImage,
    // but a stale/skipped check on the Dart side shouldn't be able to
    // block a legitimate empty-password unlock), so this no longer rejects
    // an empty password outright the way it used to. Native unlock is the
    // real source of truth: prepareSession() only succeeds with an empty
    // password if it independently confirms there's no encrypted layer to
    // unlock, and fails with AUTH_FAIL for a real VeraCrypt/LUKS/BitLocker
    // container exactly the way it always has for a wrong password.
    if (protectHiddenVolume && hiddenPassword.isNullOrEmpty() && hiddenKeyfilePaths.isNullOrEmpty()) {
        result.invalidArgs("hidden volume password or keyfiles required to protect it")
        return null
    }

    return UnlockArgs(
        password = password,
        pim = pim,
        displayName = displayName,
        docProvider = docProvider,
        autoMountFolders = autoMountFolders,
        cipherId = cipherId,
        hashId = hashId,
        preservedKey = preservedKey,
        cacheDerivedKey = cacheDerivedKey,
        keyfilePaths = keyfilePaths,
        readOnly = readOnly,
        protectHiddenVolume = protectHiddenVolume,
        hiddenPassword = hiddenPassword,
        hiddenPim = hiddenPim,
        hiddenCipherId = hiddenCipherId,
        hiddenHashId = hiddenHashId,
        hiddenKeyfilePaths = hiddenKeyfilePaths,
        useBackupHeader = useBackupHeader,
    )
}

class VaultUnlockHandlers(
    private val activity: MainActivity,
    private val ioExecutor: ExecutorService,
    private val nativeOps: NativeOpSupport,
    private val derivedKeyHandlers: DerivedKeyHandlers,
) {
    /** The channel methods this group serves; see [ChannelRouter]. */
    fun registerRoutes(router: ChannelRouter) {
        router.route("unlockContainer", ::handleUnlockContainer)
        router.route("unlockSplitContainer", ::handleUnlockContainer)
        router.route("detectsAsPlainDiskImage", ::handleDetectsAsPlainDiskImage)
        router.route("probeContainerFormat", ::handleProbeContainerFormat)
        router.route("unlockCryptomatorVault", ::handleUnlockCryptomatorVault)
        router.route("unlockGocryptfsVault", ::handleUnlockGocryptfsVault)
        router.route("unlockCryfsVault", ::handleUnlockCryfsVault)
        router.route("changeCryptomatorVaultPassword", ::handleChangeCryptomatorVaultPassword)
        router.route("migrateCryptomatorVault", ::handleMigrateCryptomatorVault)
        router.route("probeCryptomatorVault", ::handleProbeCryptomatorVault)
        router.route("getCryptomatorKeyFileBackup", ::handleGetCryptomatorKeyFileBackup)
        router.route("setCryptomatorKeyFileBackup", ::handleSetCryptomatorKeyFileBackup)
        router.route("clearVaultOpenPreferences", ::handleClearVaultOpenPreferences)
        router.route("changeGocryptfsVaultPassword", ::handleChangeGocryptfsVaultPassword)
        router.route("isGocryptfsVault", ::handleIsGocryptfsVault)
        router.route("changeCryfsVaultPassword", ::handleChangeCryfsVaultPassword)
        router.route("isCryfsVault", ::handleIsCryfsVault)
        router.route("finishWrite", ::handleFinishWrite)
        router.route("cancelUnlock", ::handleCancelUnlock)
        router.route("changeContainerPassword", ::handleChangeContainerPassword)
        router.route("changeLuksContainerPassword", ::handleChangeLuksContainerPassword)
        router.route("documentExists", ::handleDocumentExists)
        router.route("warmContainer", ::handleWarmContainer)
        router.route("lockContainer", ::handleLockContainer)
        router.route("updateContainerSettings", ::handleUpdateContainerSettings)
        router.route("getActiveContainerSessions", ::handleGetActiveContainerSessions)
    }

    // Process-scoped, not Activity-scoped: the proxy file descriptor behind an
    // unlocked SAF-backed container is served on this thread, and that container
    // outlives the Activity (keep-alive service, DocumentsProvider). See SplitFuseThread.
    private val fuseHandler get() = SplitFuseThread.handler

    /**
     * Cheap, read-only pre-check the unlock UI calls right after a file is
     * picked, before ever showing a password field: true only if [filePath]
     * is a VHD/VHDX whose virtual disk (or a partition within it) carries a
     * directly-recognizable, unencrypted filesystem -- see
     * detectsAsPlainDiskImage's doc comment in session_prepare.cpp for
     * exactly what is and isn't covered. Opens the file read-only just for
     * this check and closes it again immediately either way; this never
     * mounts anything and never touches ContainerSessionRegistry.
     */
   fun handleProbeContainerFormat(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("filePath")
        if (uriString == null) {
            result.invalidArgs("filePath required")
            return
        }
        ioExecutor.execute {
            var pfd: ParcelFileDescriptor? = null
            val format = try {
                val uri = Uri.parse(uriString)
                pfd = activity.contentResolver.openFileDescriptor(uri, "r")
                val fd = pfd?.fd
                if (fd != null) ContainerEngine.probeContainerFormat(fd) else "unknown"
            } catch (e: Exception) {
                VeLog.w("VaultExplorer_FormatProbe") {
                    "probeContainerFormat failed for ${censorUri(uriString)}: ${e.message}"
                }
                "unknown"
            } finally {
                runCatching { pfd?.close() }
            }
            result.successOnUi(activity, format)
        }
    }

    fun handleDetectsAsPlainDiskImage(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("filePath")
        if (uriString == null) {
            result.invalidArgs("filePath required")
            return
        }
        ioExecutor.execute {
            var pfd: ParcelFileDescriptor? = null
            val isPlain = try {
                val uri = Uri.parse(uriString)
                pfd = activity.contentResolver.openFileDescriptor(uri, "r")
                val fd = pfd?.fd
                if (fd != null) ContainerEngine.detectsAsPlainDiskImage(fd) else false
            } catch (e: Exception) {
                VeLog.w("VaultExplorer_PlainDetect") {
                    "detectsAsPlainDiskImage failed for ${censorUri(uriString)}: ${e.message}"
                }
                false
            } finally {
                runCatching { pfd?.close() }
            }
            result.successOnUi(activity, isPlain)
        }
    }

    fun handleUnlockContainer(call: MethodCall, result: MethodChannel.Result) {
        val uriStringOrNull = call.argument<String>("filePath")
        val args = parseUnlockArgs(call, result, uriStringOrNull, "filePath") ?: return
        val uriString = uriStringOrNull!!
        val targetVolId = ContainerSessionRegistry.getVolumeIdByUri(uriString)
            ?: ContainerSessionRegistry.getFreeVolumeId()
        if (targetVolId == null) {
            result.error("MAX_CONTAINERS", "Maximum ${ContainerSessionRegistry.MAX_VOLUMES} containers already mounted", null)
            return
        }
        activity.methodChannel?.invokeMethod("onUnlockStarted", mapOf("volId" to targetVolId))
        ioExecutor.execute {
            val keyfileFds = nativeOps.openKeyfileFds(args.keyfilePaths)
            val hiddenKeyfileFds =
                if (args.protectHiddenVolume) nativeOps.openKeyfileFds(args.hiddenKeyfilePaths) else null
            val outcome = ContainerLifecycleCore.unlockContainer(
                context = activity,
                uriString = uriString,
                targetVolId = targetVolId,
                password = args.password,
                pim = args.pim,
                cipherId = args.cipherId,
                hashId = args.hashId,
                readOnly = args.readOnly,
                docProvider = args.docProvider,
                autoMountFolders = args.autoMountFolders,
                displayNameOverride = args.displayName,
                preservedKey = args.preservedKey,
                keyfileFds = keyfileFds,
                protectHiddenVolume = args.protectHiddenVolume,
                hiddenPassword = args.hiddenPassword,
                hiddenPim = args.hiddenPim,
                hiddenCipherId = args.hiddenCipherId,
                hiddenHashId = args.hiddenHashId,
                hiddenKeyfileFds = hiddenKeyfileFds,
                useBackupHeader = args.useBackupHeader,
                cacheDerivedKey = args.cacheDerivedKey,
                derivedKeyHandlers = derivedKeyHandlers,
                fuseHandler = fuseHandler,
            )
            activity.runOnUiThread {
                when (outcome) {
                    is ContainerLifecycleCore.UnlockCoreOutcome.Success -> {
                        val r = outcome.result
                        val resultMap = mutableMapOf<String, Any>(
                            "volId" to r.volId,
                            "files" to r.files,
                            "matchedCipherId" to r.matchedCipherId,
                            "matchedHashId" to r.matchedHashId,
                            "containerFormat" to r.format.wireName,
                            // The mode actually mounted, which can be tighter than
                            // the requested one (provider refused write access).
                            "readOnly" to r.readOnly,
                        )
                        r.readOnlyReason?.let { resultMap["readOnlyReason"] = it }
                        if (r.partCount > 1) {
                            resultMap["partCount"] = r.partCount
                        }
                        result.success(resultMap)
                    }
                    is ContainerLifecycleCore.UnlockCoreOutcome.AuthFailure ->
                        result.error("AUTH_FAIL", outcome.code.name, outcome.code.name)
                    is ContainerLifecycleCore.UnlockCoreOutcome.Error ->
                        nativeOps.dispatchNativeError(outcome.exception, result)
                }
            }
        }
    }

    fun handleUnlockCryptomatorVault(call: MethodCall, result: MethodChannel.Result) {
        handleUnlockDirectoryVault(
            call, result, ContainerLifecycleCore.DirectoryVaultFormat.CRYPTOMATOR, "cryptomator",
        )
    }

    fun handleUnlockGocryptfsVault(call: MethodCall, result: MethodChannel.Result) {
        handleUnlockDirectoryVault(
            call, result, ContainerLifecycleCore.DirectoryVaultFormat.GOCRYPTFS, "gocryptfs",
        )
    }

    fun handleUnlockCryfsVault(call: MethodCall, result: MethodChannel.Result) {
        val preservedKeyBase64 = call.argument<String>("preservedKey")
        val preservedKey = preservedKeyBase64?.let {
            try { Base64.getDecoder().decode(it) } catch (_: IllegalArgumentException) { null }
        }
        val cacheDerivedKey = call.argument<Boolean>("cacheDerivedKey") ?: false
        // The user agreed to turn off "single-client mode" (a lock another device put on the vault).
        val disableSingleClientMode = call.argument<Boolean>("disableSingleClientMode") ?: false
        handleUnlockDirectoryVault(
            call, result, ContainerLifecycleCore.DirectoryVaultFormat.CRYFS, "cryfs",
            preservedKey = preservedKey, cacheDerivedKey = cacheDerivedKey,
            disableSingleClientMode = disableSingleClientMode,
        )
    }

    /**
     * Shared body for the three handleUnlock*Vault entry points above --
     * they differ only in which format they pass, the wire-format string
     * Dart expects back, and (CryFS only) preservedKey/cacheDerivedKey.
     * All argument parsing, MAX_CONTAINERS/slot resolution, the
     * onUnlockStarted progress event, and result-map/error-code shape are
     * unchanged from what each of the three used to do individually.
     */
    private fun handleUnlockDirectoryVault(
        call: MethodCall,
        result: MethodChannel.Result,
        format: ContainerLifecycleCore.DirectoryVaultFormat,
        wireFormatName: String,
        preservedKey: ByteArray? = null,
        cacheDerivedKey: Boolean = false,
        disableSingleClientMode: Boolean = false,
    ) {
        val uriString = call.argument<String>("filePath")
        val password = call.argument<String>("password")
        val displayName = call.argument<String>("displayName")
        val docProvider = call.argument<Boolean>("documentProvider") ?: false
        val autoMountFolders = call.argument<List<String>>("autoMountFolders")
        val readOnly = call.argument<Boolean>("readOnly") ?: false
        if (uriString == null || (password == null && preservedKey == null)) {
            result.invalidArgs("filePath and (password or preservedKey) required")
            return
        }
        val targetVolId = ContainerSessionRegistry.getVolumeIdByUri(uriString)
            ?: ContainerSessionRegistry.getFreeVolumeId()
        if (targetVolId == null) {
            result.error("MAX_CONTAINERS", "Maximum ${ContainerSessionRegistry.MAX_VOLUMES} containers already mounted", null)
            return
        }
        activity.methodChannel?.invokeMethod("onUnlockStarted", mapOf("volId" to targetVolId))
        ioExecutor.execute {
            val outcome = ContainerLifecycleCore.unlockDirectoryVault(
                context = activity,
                format = format,
                uriString = uriString,
                targetVolId = targetVolId,
                password = password,
                readOnly = readOnly,
                docProvider = docProvider,
                autoMountFolders = autoMountFolders,
                displayNameOverride = displayName,
                preservedKey = preservedKey,
                cacheDerivedKey = cacheDerivedKey,
                derivedKeyHandlers = derivedKeyHandlers,
                disableSingleClientMode = disableSingleClientMode,
            )
            activity.runOnUiThread {
                when (outcome) {
                    is ContainerLifecycleCore.DirectoryVaultOutcome.Success -> {
                        val r = outcome.result
                        result.success(
                            mapOf(
                                "volId" to r.volId,
                                "files" to r.files,
                                "matchedCipherId" to 255,
                                "matchedHashId" to 255,
                                "containerFormat" to wireFormatName,
                            )
                        )
                    }
                    is ContainerLifecycleCore.DirectoryVaultOutcome.AuthFailure ->
                        result.error("AUTH_FAIL", outcome.code.name, outcome.code.name)
                    is ContainerLifecycleCore.DirectoryVaultOutcome.InvalidVault ->
                        result.error(outcome.code ?: "INVALID_VAULT", outcome.reason, null)
                    is ContainerLifecycleCore.DirectoryVaultOutcome.Error ->
                        nativeOps.dispatchNativeError(outcome.exception, result)
                }
            }
        }
    }

    private fun handleFolderVaultPasswordChange(
        call: MethodCall,
        result: MethodChannel.Result,
        changePassword: (uri: Uri, oldPassword: CharArray, newPassword: CharArray) -> com.aeidolon.vaultexplorer.engine.VaultOpenResult<Unit>,
    ) {
        val uriString = call.argument<String>("filePath")
        val oldPassword = call.argument<String>("oldPassword")
        val newPassword = call.argument<String>("newPassword")
        if (uriString == null || oldPassword == null || newPassword == null) {
            result.invalidArgs("filePath, oldPassword and newPassword required")
            return
        }
        ioExecutor.execute {
            try {
                val uri = Uri.parse(uriString)
                val oldChars = oldPassword.toCharArray()
                val newChars = newPassword.toCharArray()
                val changeResult = try {
                    changePassword(uri, oldChars, newChars)
                } finally {
                    oldChars.fill('\u0000')
                    newChars.fill('\u0000')
                }
                activity.runOnUiThread {
                    when (changeResult) {
                        is com.aeidolon.vaultexplorer.engine.VaultOpenResult.Success -> result.success(true)
                        is com.aeidolon.vaultexplorer.engine.VaultOpenResult.WrongPassword -> {
                            result.error("AUTH_FAIL", "Incorrect password", null)
                        }
                        is com.aeidolon.vaultexplorer.engine.VaultOpenResult.InvalidVault -> {
                            result.error("INVALID_VAULT", changeResult.reason, null)
                        }
                    }
                }
            } catch (e: Exception) {
                nativeOps.failOnUi(e, result)
            }
        }
    }

    fun handleChangeCryptomatorVaultPassword(call: MethodCall, result: MethodChannel.Result) {
        handleFolderVaultPasswordChange(call, result) { uri, oldPassword, newPassword ->
            com.aeidolon.vaultexplorer.cryptomator.CryptomatorVault.changePassword(activity, uri, oldPassword, newPassword)
        }
    }

    fun handleMigrateCryptomatorVault(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("filePath")
        val password = call.argument<String>("password")
        if (uriString == null || password == null) {
            result.invalidArgs("filePath and password required")
            return
        }
        // The migration rewrites the key files under a live session's feet, so it is only legal on a locked
        // vault. Hiding the row in the UI is not enough: automation or a stale screen can still get here.
        if (ContainerSessionRegistry.getVolumeIdByUri(uriString) != null) {
            result.error("VAULT_UNLOCKED", "Lock the vault before upgrading its format", null)
            return
        }
        ioExecutor.execute {
            try {
                val chars = password.toCharArray()
                val migrateResult = try {
                    com.aeidolon.vaultexplorer.cryptomator.CryptomatorVault.migrate(activity, Uri.parse(uriString), chars)
                } finally {
                    chars.fill('\u0000')
                }
                activity.runOnUiThread {
                    when (migrateResult) {
                        is com.aeidolon.vaultexplorer.engine.VaultOpenResult.Success -> result.success(true)
                        is com.aeidolon.vaultexplorer.engine.VaultOpenResult.WrongPassword -> result.error("AUTH_FAIL", "Incorrect password", null)
                        is com.aeidolon.vaultexplorer.engine.VaultOpenResult.InvalidVault -> result.error("INVALID_VAULT", migrateResult.reason, null)
                    }
                }
            } catch (e: Exception) {
                nativeOps.failOnUi(e, result)
            }
        }
    }

    /**
     * Password-free format of a Cryptomator vault folder, usable while it is locked or unlocked:
     * 0 unknown, 7 format 7 (migratable), 8 current, -8 config missing (never migrate), 6 too old.
     */
    fun handleProbeCryptomatorVault(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("filePath")
        if (uriString == null) {
            result.invalidArgs("filePath is required")
            return
        }
        ioExecutor.execute {
            val code = try {
                com.aeidolon.vaultexplorer.cryptomator.CryptomatorVault.probeFormat(activity, Uri.parse(uriString))
            } catch (_: Exception) {
                0
            }
            result.successOnUi(activity, code)
        }
    }

    /** Whether read-write unlocks of this Cryptomator vault write `.bkup` key-file copies. Defaults to true. */
    fun handleGetCryptomatorKeyFileBackup(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("uri")
        if (uriString == null) {
            result.invalidArgs("uri is required")
            return
        }
        val enabled = try {
            com.aeidolon.vaultexplorer.foldervault.VaultOpenPreferences.getBackupKeyFiles(activity, uriString)
        } catch (_: Exception) {
            true
        }
        result.success(enabled)
    }

    /** Applies from the next unlock; a session that is already open is not affected. */
    fun handleSetCryptomatorKeyFileBackup(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("uri")
        val enabled = call.argument<Boolean>("enabled")
        if (uriString == null || enabled == null) {
            result.invalidArgs("uri and enabled required")
            return
        }
        try {
            com.aeidolon.vaultexplorer.foldervault.VaultOpenPreferences.setBackupKeyFiles(activity, uriString, enabled)
            result.success(true)
        } catch (e: Exception) {
            nativeOps.dispatchNativeError(e, result)
        }
    }

    /** Best effort: forgets per-vault open options when the vault is removed from the app. */
    fun handleClearVaultOpenPreferences(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("uri")
        if (uriString == null) {
            result.invalidArgs("uri is required")
            return
        }
        val cleared = try {
            com.aeidolon.vaultexplorer.foldervault.VaultOpenPreferences.clearVault(activity, uriString)
            true
        } catch (_: Exception) {
            false
        }
        result.success(cleared)
    }

    fun handleChangeGocryptfsVaultPassword(call: MethodCall, result: MethodChannel.Result) {
        handleFolderVaultPasswordChange(call, result) { uri, oldPassword, newPassword ->
            com.aeidolon.vaultexplorer.gocryptfs.GocryptfsVault.changePassword(activity, uri, oldPassword, newPassword)
        }
    }

    fun handleChangeCryfsVaultPassword(call: MethodCall, result: MethodChannel.Result) {
        handleFolderVaultPasswordChange(call, result) { uri, oldPassword, newPassword ->
            com.aeidolon.vaultexplorer.cryfs.CryfsVault.changePassword(activity, uri, oldPassword, newPassword)
        }
    }

    fun handleIsGocryptfsVault(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("uri")
        if (uriString == null) {
            result.invalidArgs("uri is required")
            return
        }
        ioExecutor.execute {
            val isVault = try {
                val uri = Uri.parse(uriString)
                com.aeidolon.vaultexplorer.gocryptfs.GocryptfsVault.looksLikeVault(activity, uri)
            } catch (_: Exception) {
                false
            }
            result.successOnUi(activity, isVault)
        }
    }

    fun handleIsCryfsVault(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("uri")
        if (uriString == null) {
            result.invalidArgs("uri is required")
            return
        }
        ioExecutor.execute {
            val isVault = try {
                val uri = Uri.parse(uriString)
                com.aeidolon.vaultexplorer.cryfs.CryfsVault.looksLikeVault(activity, uri)
            } catch (_: Exception) {
                false
            }
            result.successOnUi(activity, isVault)
        }
    }

    /** Commits a buffered [ContainerEngine.writeFileChunk] sequence for
     *  whichever backend is registered for [volId] (Cryptomator, gocryptfs,
     *  or CryFS) -- see [ContainerEngine.finishWrite]'s doc comment. Safe to
     *  call unconditionally; a no-op for VeraCrypt/LUKS/BitLocker. */
    fun handleFinishWrite(call: MethodCall, result: MethodChannel.Result) {
        val volId = call.argument<Number>("volId")?.toInt()
        val path = call.argument<String>("path")
        if (volId == null || path == null) {
            result.invalidArgs("volId and path required")
            return
        }
        ioExecutor.execute {
            try {
                val success = ContainerSessionRegistry.locks[volId].writeLock().withLock {
                    ContainerEngine.finishWrite(path, volId)
                }
                result.successOnUi(activity, success)
            } catch (e: Exception) {
                nativeOps.failOnUi(e, result)
            }
        }
    }

    fun handleCancelUnlock(call: MethodCall, result: MethodChannel.Result) {
        val volId = call.argument<Number>("volId")?.toInt()
        if (volId == null) {
            result.invalidArgs("volId required")
            return
        }
        ContainerEngine.requestUnlockCancellation(volId)
        result.success(true)
    }

    fun handleChangeContainerPassword(call: MethodCall, result: MethodChannel.Result) {
        val uri = call.argument<String>("uri")
        val oldPassword = call.argument<String>("oldPassword") ?: ""
        val newPassword = call.argument<String>("newPassword") ?: ""
        val oldPim = call.argument<Number>("oldPim")?.toInt() ?: 0
        val newPim = call.argument<Number>("newPim")?.toInt() ?: 0
        val cipherId = call.argument<Number>("cipherId")?.toInt() ?: 255
        val hashId = call.argument<Number>("hashId")?.toInt() ?: 255
        val newHashId = call.argument<Number>("newHashId")?.toInt() ?: 255
        val oldKeyfilePaths = call.argument<List<String>>("oldKeyfilePaths")
        val newKeyfilePaths = call.argument<List<String>>("newKeyfilePaths")

        if (uri.isNullOrEmpty() || newPassword.isEmpty()) {
            result.invalidArgs("uri and newPassword required")
            return
        }

        ioExecutor.execute {
            try {
                val docUri = Uri.parse(uri)
                val pfd = activity.contentResolver.openFileDescriptor(docUri, "rw")
                    ?: throw Exception("Could not open file descriptor")
                val oldKfFds = nativeOps.openKeyfileFds(oldKeyfilePaths)
                val newKfFds = nativeOps.openKeyfileFds(newKeyfilePaths)
                val success = ContainerEngine.changePassword(
                    pfd.detachFd(), oldPassword, newPassword,
                    oldPim, newPim, cipherId, hashId,
                    oldKfFds, newKfFds, newHashId
                )
                result.successOnUi(activity, success)
            } catch (e: Exception) {
                nativeOps.failOnUi(e, result)
            }
        }
    }

    fun handleChangeLuksContainerPassword(call: MethodCall, result: MethodChannel.Result) {
        val uri = call.argument<String>("uri")
        val oldPassword = call.argument<String>("oldPassword") ?: ""
        val newPassword = call.argument<String>("newPassword") ?: ""
        val oldKeyfilePaths = call.argument<List<String>>("oldKeyfilePaths")
        val newKeyfilePaths = call.argument<List<String>>("newKeyfilePaths")

        if (uri.isNullOrEmpty() || newPassword.isEmpty()) {
            result.invalidArgs("uri and newPassword required")
            return
        }

        ioExecutor.execute {
            try {
                val docUri = Uri.parse(uri)
                val pfd = activity.contentResolver.openFileDescriptor(docUri, "rw")
                    ?: throw Exception("Could not open file descriptor")
                val oldKfFds = nativeOps.openKeyfileFds(oldKeyfilePaths)
                val newKfFds = nativeOps.openKeyfileFds(newKeyfilePaths)
                val outcome = ContainerEngine.changeLuksPassword(
                    pfd.detachFd(), oldPassword, newPassword, oldKfFds, newKfFds
                )
                activity.runOnUiThread {
                    when (outcome) {
                        0 -> result.success(true)
                        1 -> result.error("AUTH_FAIL", "Incorrect password", null)
                        else -> result.error("INVALID_VAULT", "Could not change the LUKS container's password", null)
                    }
                }
            } catch (e: Exception) {
                nativeOps.failOnUi(e, result)
            }
        }
    }

    fun handleDocumentExists(call: MethodCall, result: MethodChannel.Result) {
        val filePath = call.argument<String>("filePath")

        if (filePath == null) {
            result.invalidArgs("filePath required")
            return
        }

        ioExecutor.execute {
            val exists = try {
                val uri = Uri.parse(filePath)
                if (filePath.startsWith("content://")) {
                    if (DocumentsContract.isTreeUri(uri)) {
                        DocumentFile.fromTreeUri(activity, uri)?.exists() == true
                    } else {
                        DocumentFile.fromSingleUri(activity, uri)?.exists() == true
                    }
                } else if (uri.scheme == "file") {
                    // A vault in app storage is a plain file:// URI; File("file:///...") would never exist.
                    uri.path?.let { File(it).exists() } == true
                } else {
                    File(filePath).exists()
                }
            } catch (e: Exception) {
                VeLog.w("VaultExplorer_SAF") { "handleDocumentExists threw exception for uri=${censorUri(filePath)}: ${e.message}" }
                false
            }
            VeLog.i("VaultExplorer_SAF") { "handleDocumentExists: uri=${censorUri(filePath)} => exists=$exists" }
            result.successOnUi(activity, exists)
        }
    }

    fun handleWarmContainer(call: MethodCall, result: MethodChannel.Result) {
        val filePath = call.argument<String>("filePath")
        if (filePath != null) {
            ioExecutor.execute {
                try {
                    val uri = Uri.parse(filePath)
                    activity.contentResolver.openFileDescriptor(uri, "r")?.use { pfd ->
                        ParcelFileDescriptor.AutoCloseInputStream(pfd).use { stream ->
                            val buf = ByteArray(65536)
                            stream.read(buf)
                        }
                    }
                } catch (_: Exception) {}
            }
        }
        result.success(null)
    }

    fun handleLockContainer(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("filePath")
        if (uriString == null) {
            result.invalidArgs("filePath is required")
            return
        }
        // Optional: the explicit "lock anyway" choice after a normal lock was refused because a
        // USB device would not accept the final flush. Absent/false = the safe default.
        val force = call.argument<Boolean>("force") ?: false
        ioExecutor.execute {
            try {
                val outcome = ContainerLifecycleCore.lockContainerOutcome(activity, uriString, force)
                activity.runOnUiThread {
                    when (outcome) {
                        ContainerLifecycleCore.LockOutcome.LOCKED -> result.success(true)
                        // Distinct from a plain `false` so the UI can offer retry / lock anyway.
                        ContainerLifecycleCore.LockOutcome.FLUSH_REFUSED -> result.error(
                            "LOCK_FLUSH_REFUSED",
                            "The device did not accept the last changes; the vault was not locked",
                            null,
                        )
                        else -> result.success(false)
                    }
                }
            } catch (e: Exception) {
                nativeOps.failOnUi(e, result)
            }
        }
    }

    /**
     * Ground-truth reconciliation: returns every container session
     * currently active, regardless of what mounted or unmounted it --
     * a normal in-app unlock/lock, VaultAutomationReceiver's UNLOCK_VAULT
     * (Tasker/MacroDroid, which can run with no Activity and so no
     * Flutter engine at all), or VaultKeepAliveService's "Lock all
     * vaults" notification action (same headless situation, opposite
     * direction). VaultAutomationUnlockedBridge/VaultForceLockedBridge
     * only cover the case a Flutter engine happens to already be
     * attached when one of those fires; VaultDashboardScreen calls this
     * on init and on every app resume to catch whatever those missed.
     *
     * Synchronous and UI-thread-safe to call directly (no ioExecutor hop)
     * -- activeSessions is a ConcurrentHashMap and this only reads it,
     * same as the quick getters elsewhere in this file
     * (handleUpdateContainerSettings et al).
     */
    fun handleGetActiveContainerSessions(call: MethodCall, result: MethodChannel.Result) {
        val sessions = ContainerSessionRegistry.activeSessions.map { (volId, session) ->
            val displayName = session.displayName
                ?: runCatching { UriNameResolver.resolve(activity.contentResolver, Uri.parse(session.uri)) }
                    .getOrDefault(session.uri)
            mapOf(
                "volId" to volId,
                "uri" to session.uri,
                "displayName" to displayName,
                "containerFormat" to (session.containerFormat?.wireName ?: "unknown"),
                "readOnly" to session.readOnly,
                "files" to session.cachedFilesList,
            )
        }
        result.success(mapOf("sessions" to sessions))
    }

    fun handleUpdateContainerSettings(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("filePath")
        val displayName = call.argument<String>("displayName")
        val docProvider = call.argument<Boolean>("documentProvider") ?: false

        if (uriString == null) {
            result.invalidArgs("filePath is required")
            return
        }
        val volId = ContainerSessionRegistry.getVolumeIdByUri(uriString)
        if (volId != null) {
            val session = ContainerSessionRegistry.activeSessions[volId]
            if (session != null) {
                session.displayName = displayName
                session.documentProvider = docProvider
                activity.contentResolver.notifyChange(
                    DocumentsContract.buildRootsUri(
                        "com.aeidolon.vaultexplorer.documents"), null)
                // Exposing a vault to other apps must also protect the process hosting
                // it; don't wait for Dart's next syncBackgroundService round-trip.
                if (docProvider) VaultKeepAliveService.ensureRunningForProviderSessions(activity)
                result.success(true)
            } else {
                result.success(false)
            }
        } else {
            result.success(false)
        }
    }
}