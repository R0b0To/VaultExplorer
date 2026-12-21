package com.aeidolon.vaultexplorer.handlers

import com.aeidolon.vaultexplorer.ChannelRouter
import android.net.Uri
import androidx.documentfile.provider.DocumentFile
import com.aeidolon.vaultexplorer.errorOnUi
import com.aeidolon.vaultexplorer.internalvault.InternalVaultStorage
import com.aeidolon.vaultexplorer.successOnUi
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.NativeEngine
import com.aeidolon.vaultexplorer.NativeOpSupport
import com.aeidolon.vaultexplorer.invalidArgs
import com.aeidolon.vaultexplorer.container.ContainerFormat
import com.aeidolon.vaultexplorer.foldervault.NativeFolderVault
import com.aeidolon.vaultexplorer.saf.SafDocumentOps

/**
 * Container Utilities → Header Backup ([HeaderBackupSheet] on the Dart
 * side): export a container's (or folder vault's) header/key material to
 * an external file, and restore it later. Two very different families of
 * "header" are handled:
 *
 *  * A single-file container (VeraCrypt/LUKS1/LUKS2) whose header is a
 *    byte range at the start of the file -- see container_repair.cpp's
 *    "Header Backup / Restore" section for exactly what that range is per
 *    format and how it's verified before ever being restored. The actual
 *    file bytes cross the platform channel as a `ByteArray`; wrapping them
 *    with a magic/checksum envelope for the on-device backup file is a
 *    Dart-side concern (see header_backup_service.dart) since it's just
 *    framing, not anything that needs native code.
 *
 *  * A gocryptfs/CryFS/Cryptomator folder vault, whose entire key material
 *    lives in one small file at the vault root (gocryptfs.conf /
 *    cryfs.config / masterkey.cryptomator) -- lose that file and every
 *    encrypted file in the vault is unrecoverable even though the data
 *    itself is untouched. [handleResolveFolderVaultConfigFile] locates it
 *    for export (the actual byte read then reuses
 *    [HashVerifierHandlers.handleReadExternalFileBytes], since it's just
 *    "read a small file" once the URI is known).
 *    [handleRestoreFolderVaultConfig] handles the restore direction itself
 *    (rather than deferring to [HashVerifierHandlers.handleWriteExternalFileBytes])
 *    because restoring is the higher-stakes direction -- overwriting a
 *    live vault's only key material -- so it's worth validating the
 *    payload actually parses as a genuine config for the claimed format
 *    before ever touching the vault. That validation is structural only
 *    (does it parse, do the expected fields exist) -- it does NOT prove
 *    the payload's password matches the vault's, since that would require
 *    a full unlock attempt; the Dart UI is upfront about that.
 */
class HeaderBackupHandlers(
    private val activity: MainActivity,
    private val ioExecutor: ExecutorService,
    private val nativeOps: NativeOpSupport,
) {
    /** The channel methods this group serves; see [ChannelRouter]. */
    fun registerRoutes(router: ChannelRouter) {
        router.route("exportContainerHeader", ::handleExportContainerHeader)
        router.route("restoreContainerHeaderRegion", ::handleRestoreContainerHeaderRegion)
        router.route("resolveFolderVaultConfigFile", ::handleResolveFolderVaultConfigFile)
        router.route("restoreFolderVaultConfig", ::handleRestoreFolderVaultConfig)
    }

    /** The folder-vault format a wire name denotes ([NativeFolderVault.GOCRYPTFS] ...), or null. */
    private fun folderVaultFormat(wire: String): Int? = NativeFolderVault.formatFromWire(wire).takeIf { it >= 0 }

    /** The config file a folder vault of [format] keeps in its root -- known to the native core only. */
    private fun folderVaultConfigFileName(format: Int): String? = NativeFolderVault.configFileName(format).ifEmpty { null }

    private fun containerFormatOrdinalForWire(wire: String): Int? = when (wire) {
        "veracrypt" -> 0
        "luks1" -> 1
        "luks2" -> 2
        else -> null
    }

    // ── Single-file containers (VeraCrypt/LUKS) ─────────────────────────

    /**
     * Reads [uri]'s header region (see container_repair.cpp) and returns
     * `{"format": wireName, "bytes": ByteArray}` on success. Errors:
     * `UNRECOGNIZED_FILE` (not a supported container at all),
     * `UNSUPPORTED_FORMAT` (BitLocker/Plain -- no header backup support),
     * `HEADER_UNREADABLE` (recognized format, but its sizing fields don't
     * parse -- suggest Check & Repair first), `IO_ERROR`.
     */
    fun handleExportContainerHeader(call: MethodCall, result: MethodChannel.Result) {
        val uri = call.argument<String>("uri")
        val opId = call.argument<Number>("opId")?.toInt() ?: -1
        if (uri.isNullOrEmpty()) {
            result.invalidArgs("uri required")
            return
        }

        ioExecutor.execute {
            try {
                val pfd = activity.contentResolver.openFileDescriptor(Uri.parse(uri), "r")
                    ?: throw Exception("Could not open file descriptor")
                val packed = NativeEngine.nativeExportContainerHeader(pfd.detachFd(), opId)
                activity.runOnUiThread {
                    if (packed == null || packed.size < 10) {
                        result.error("IO_ERROR", "Could not read the container file", null)
                        return@runOnUiThread
                    }
                    when (val resultCode = packed[0].toInt() and 0xFF) {
                        0 -> {
                            val formatOrdinal = packed[1].toInt() and 0xFF
                            val format = ContainerFormat.fromNative(formatOrdinal).wireName
                            val payload = packed.copyOfRange(10, packed.size)
                            result.success(mapOf("format" to format, "bytes" to payload))
                        }
                        1 -> result.error(
                            "UNRECOGNIZED_FILE",
                            "This doesn't look like a container this app recognizes.",
                            null,
                        )
                        2 -> result.error(
                            "UNSUPPORTED_FORMAT",
                            "This container format doesn't support header backup.",
                            null,
                        )
                        3 -> result.error(
                            "HEADER_UNREADABLE",
                            "Could not read this container's header fields -- try Check & Repair first.",
                            null,
                        )
                        else -> result.error("IO_ERROR", "Could not read the container file (code $resultCode)", null)
                    }
                }
            } catch (e: Exception) {
                result.errorOnUi(activity, "IO_ERROR", e.message, null)
            }
        }
    }

    /**
     * Verifies [bytes] is a genuine header for [format] (decrypt-and-CRC
     * for VeraCrypt, needs [password] and/or keyfiles; checksum for LUKS2;
     * field-sanity for LUKS1 -- see container_repair.cpp), then overwrites
     * [uri]'s leading header bytes with it. [pim]/[cipherId]/[hashId] of
     * 255 auto-detect, same defaults [VaultRepairApi.restoreBackupHeaderUnmounted]
     * uses. `keyfilePaths` (VeraCrypt only, same as everywhere else keyfiles
     * appear) is mixed into [password] the standard way -- see
     * keyfile_mixing.h -- so a hidden volume's password-plus-keyfiles
     * combination (very commonly *different* from the outer volume's) can
     * still verify here rather than being rejected outright; see
     * container_repair.cpp's restoreContainerHeaderRegion doc comment for
     * how a hidden volume's header slot is tried at all. A password or at
     * least one keyfile is required for VeraCrypt, but not both -- a
     * keyfile-only volume with an empty password is a legitimate VeraCrypt
     * configuration (mirrors [VaultUnlockHandlers]'s own
     * protectHiddenVolume gate). Errors:
     * `PASSWORD_REQUIRED`/`PASSWORD_INCORRECT` (VeraCrypt only),
     * `BACKUP_INVALID`, `SIZE_MISMATCH` (the target is smaller than
     * the backup -- almost certainly the wrong file), `UNSUPPORTED_FORMAT`,
     * `IO_ERROR`.
     */
    fun handleRestoreContainerHeaderRegion(call: MethodCall, result: MethodChannel.Result) {
        val uri = call.argument<String>("uri")
        val format = call.argument<String>("format")
        val bytes = call.argument<ByteArray>("bytes")
        val password = call.argument<String>("password")
        val pim = call.argument<Number>("pim")?.toInt() ?: 0
        val cipherId = call.argument<Number>("cipherId")?.toInt() ?: 255
        val hashId = call.argument<Number>("hashId")?.toInt() ?: 255
        val keyfilePaths = call.argument<List<String>>("keyfilePaths")
        val opId = call.argument<Number>("opId")?.toInt() ?: -1
        if (uri.isNullOrEmpty() || format.isNullOrEmpty() || bytes == null || bytes.isEmpty()) {
            result.invalidArgs("uri, format, and bytes are required")
            return
        }
        val formatOrdinal = containerFormatOrdinalForWire(format)
        if (formatOrdinal == null) {
            result.error("UNSUPPORTED_FORMAT", "This container format doesn't support header restore.", null)
            return
        }
        if (formatOrdinal == 0 && password.isNullOrEmpty() && keyfilePaths.isNullOrEmpty()) {
            result.error("PASSWORD_REQUIRED", "A password or keyfile is needed to verify the backup header", null)
            return
        }

        ioExecutor.execute {
            try {
                // Keyfile fds opened before the target's, mirroring
                // handleUnlockContainer's ordering -- so a keyfile that
                // fails to open can't leave the (already-detached, so no
                // longer auto-closing) target container fd stranded.
                val keyfileFds = nativeOps.openKeyfileFds(keyfilePaths)
                val pfd = activity.contentResolver.openFileDescriptor(Uri.parse(uri), "rw")
                    ?: throw Exception("Could not open file descriptor")
                val outcome = NativeEngine.nativeRestoreContainerHeaderRegion(
                    pfd.detachFd(), formatOrdinal, bytes, password, pim, cipherId, hashId, opId, keyfileFds,
                )
                activity.runOnUiThread {
                    when (outcome) {
                        0 -> result.success(true)
                        1 -> result.error("PASSWORD_INCORRECT", "Incorrect password", null)
                        2 -> result.error(
                            "BACKUP_INVALID",
                            "This backup doesn't look genuine for this container.",
                            null,
                        )
                        3 -> result.error(
                            "SIZE_MISMATCH",
                            "The selected container is smaller than the backup header -- wrong file?",
                            null,
                        )
                        else -> result.error("IO_ERROR", "Could not restore the header (code $outcome)", null)
                    }
                }
            } catch (e: Exception) {
                result.errorOnUi(activity, "IO_ERROR", e.message, null)
            }
        }
    }

    // ── Folder vaults (gocryptfs/CryFS/Cryptomator) ─────────────────────

    /**
     * Locates [format]'s config/masterkey file inside the vault at [uri]
     * (a SAF tree Uri) and returns `{"fileName": ..., "uri": contentUri?,
     * "exists": Boolean}`. `uri` is null when the file isn't there right
     * now (e.g. it was already lost) -- `fileName` is still returned so
     * the Dart caller knows what a restore would need to recreate.
     */
    fun handleResolveFolderVaultConfigFile(call: MethodCall, result: MethodChannel.Result) {
        val uriStr = call.argument<String>("uri")
        val format = call.argument<String>("format")
        if (uriStr.isNullOrEmpty() || format.isNullOrEmpty()) {
            result.invalidArgs("uri and format are required")
            return
        }
        val folderFormat = folderVaultFormat(format)
        val fileName = folderFormat?.let { folderVaultConfigFileName(it) }
        if (folderFormat == null || fileName == null) {
            result.error("UNSUPPORTED_FORMAT", "Unknown folder vault format: $format", null)
            return
        }

        ioExecutor.execute {
            try {
                val localRoot = InternalVaultStorage.localFile(activity, uriStr)
                if (localRoot != null) {
                    // Vault in app storage: a plain directory, no SAF.
                    val cfg = java.io.File(localRoot, fileName)
                    activity.runOnUiThread {
                        result.success(
                            mapOf(
                                "fileName" to fileName,
                                "uri" to (if (cfg.isFile) InternalVaultStorage.uriString(cfg) else null),
                                "exists" to cfg.isFile,
                            ),
                        )
                    }
                    return@execute
                }
                val root = DocumentFile.fromTreeUri(activity, Uri.parse(uriStr))
                    ?: throw Exception("Cannot access the selected folder.")
                val saf = SafDocumentOps(activity)
                val configDoc = saf.childOf(root, fileName)
                activity.runOnUiThread {
                    result.success(
                        mapOf(
                            "fileName" to fileName,
                            "uri" to configDoc?.uri?.toString(),
                            "exists" to (configDoc != null),
                        ),
                    )
                }
            } catch (e: Exception) {
                result.errorOnUi(activity, "IO_ERROR", e.message ?: e.toString(), null)
            }
        }
    }

    /**
     * Validates [bytes] structurally parses as a genuine [format]
     * config/masterkey file (see this class's doc comment for exactly
     * what that does and doesn't prove), then replaces the vault's
     * existing config file at [uri] with it -- creating it if it's
     * currently missing. `BACKUP_INVALID` if validation fails (nothing is
     * written); `UNSUPPORTED_FORMAT` for an unrecognized format.
     */
    fun handleRestoreFolderVaultConfig(call: MethodCall, result: MethodChannel.Result) {
        val uriStr = call.argument<String>("uri")
        val format = call.argument<String>("format")
        val bytes = call.argument<ByteArray>("bytes")
        if (uriStr.isNullOrEmpty() || format.isNullOrEmpty() || bytes == null || bytes.isEmpty()) {
            result.invalidArgs("uri, format, and bytes are required")
            return
        }
        val folderFormat = folderVaultFormat(format)
        val fileName = folderFormat?.let { folderVaultConfigFileName(it) }
        if (folderFormat == null || fileName == null) {
            result.error("UNSUPPORTED_FORMAT", "Unknown folder vault format: $format", null)
            return
        }

        ioExecutor.execute {
            try {
                // Password-free structural check by the native core (cpp/foldervault/fv_formats.h).
                val invalidReason: String? = NativeFolderVault.validateConfig(folderFormat, bytes)
                if (invalidReason != null) {
                    result.errorOnUi(activity, "BACKUP_INVALID", invalidReason, null)
                    return@execute
                }

                val localRoot = InternalVaultStorage.localFile(activity, uriStr)
                if (localRoot != null) {
                    // Vault in app storage: stage next to the target and rename over it, so a failure
                    // part-way can never leave the vault without its config file.
                    val target = java.io.File(localRoot, fileName)
                    val tmp = java.io.File(localRoot, ".$fileName.restore-tmp")
                    try {
                        java.io.FileOutputStream(tmp).use { out ->
                            out.write(bytes)
                            out.fd.sync()
                        }
                        java.nio.file.Files.move(
                            tmp.toPath(), target.toPath(),
                            java.nio.file.StandardCopyOption.REPLACE_EXISTING,
                            java.nio.file.StandardCopyOption.ATOMIC_MOVE,
                        )
                    } finally {
                        tmp.delete()
                    }
                    result.successOnUi(activity, null)
                    return@execute
                }
                val root = DocumentFile.fromTreeUri(activity, Uri.parse(uriStr))
                    ?: throw Exception("Cannot access the selected folder.")
                val saf = SafDocumentOps(activity)
                saf.childOf(root, fileName)?.delete()
                val doc = saf.createFileSafe(root, "application/octet-stream", fileName)
                    ?: throw Exception("Could not create \"$fileName\" in the vault folder")
                saf.writeWhole(doc, bytes)

                result.successOnUi(activity, null)
            } catch (e: Exception) {
                result.errorOnUi(activity, "IO_ERROR", e.message ?: e.toString(), null)
            }
        }
    }
}