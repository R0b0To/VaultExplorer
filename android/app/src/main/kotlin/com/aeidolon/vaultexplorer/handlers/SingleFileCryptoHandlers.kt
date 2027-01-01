package com.aeidolon.vaultexplorer.handlers

import com.aeidolon.vaultexplorer.ChannelRouter
import android.net.Uri
import android.os.ParcelFileDescriptor
import androidx.documentfile.provider.DocumentFile
import com.aeidolon.vaultexplorer.errorOnUi
import com.aeidolon.vaultexplorer.saf.ScopedStorageUtils
import com.aeidolon.vaultexplorer.saf.UriToPath
import com.aeidolon.vaultexplorer.successOnUi
import com.aeidolon.vaultexplorer.util.quietly
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.ExecutorService
import com.aeidolon.vaultexplorer.cancellation.SplitJoinCancellation
import com.aeidolon.vaultexplorer.cancellation.SplitJoinCancelledException
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.NativeEngine
import com.aeidolon.vaultexplorer.NativeOpSupport
import com.aeidolon.vaultexplorer.SecureFileWipe
import com.aeidolon.vaultexplorer.UriNameResolver
import com.aeidolon.vaultexplorer.invalidArgs

class SingleFileCryptoHandlers(
    private val activity: MainActivity,
    private val ioExecutor: ExecutorService,
    private val nativeOps: NativeOpSupport,
) {
    private companion object {
        /** cipherIndex values from here up select the age format (kSingleFileCipherAge in C++). */
        const val FIRST_AGE_CIPHER = 100
        /** Armored age for a QR code, and the largest source it takes (kSingleFileCipherAgeQr in C++). */
        const val QR_AGE_CIPHER = 102
        const val QR_MAX_BYTES = 1948L
    }

    /** The channel methods this group serves; see [ChannelRouter]. */
    fun registerRoutes(router: ChannelRouter) {
        router.route("encryptSingleFile", ::handleEncryptSingleFile)
        router.route("encryptSingleFileFromMemory", ::handleEncryptSingleFileFromMemory)
        router.route("decryptSingleFile", ::handleDecryptSingleFile)
        router.route("decryptSingleFileToMemory", ::handleDecryptSingleFileToMemory)
    }

    private fun dispatchError(e: Exception, result: MethodChannel.Result) {
        if (e is SplitJoinCancelledException) {
            result.error("CANCELLED", e.message, null)
        } else {
            result.error("CRYPTO_ERROR", e.message ?: e.toString(), null)
        }
    }

    private data class DestinationTarget(
        val pfd: ParcelFileDescriptor,
        val createdFile: File?,
        val createdDoc: DocumentFile?,
    )

    /**
     * [outName], then "name (1)", "name (2)" and so on: the output never replaces a file. [appended] is the
     * extension encrypting added, which stays last ("a (1).txt.age"). Mirrors numbered_names.dart.
     */
    private fun numberedNames(outName: String, appended: String): Sequence<String> = sequence {
        yield(outName)
        val base = outName.dropLast(appended.length)
        val dot = base.lastIndexOf('.')
        val stem = if (dot > 0) base.substring(0, dot) else base
        val ext = if (dot > 0) base.substring(dot) else ""
        for (i in 1 until 10000) yield("$stem ($i)$ext$appended")
    }

    /** Creates and opens the first of [names] that nothing in [dir] has. Throws when [dir] is not writable. */
    private fun createRawDestination(dir: File, names: Sequence<String>): DestinationTarget {
        // createNewFile answers false for a taken name, so an existing file is never opened.
        val file = names.map { File(dir, it) }.first { it.createNewFile() }
        try {
            val pfd = ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_WRITE)
            return DestinationTarget(pfd, file, null)
        } catch (e: Exception) {
            file.delete()
            throw e
        }
    }

    private fun openDestination(
        outName: String,
        appendedExtension: String,
        destinationPath: String?,
        destinationTreeUri: String?,
        srcRawFile: File?,
    ): DestinationTarget {
        val names = numberedNames(outName, appendedExtension)

        // 1. If an explicit destination path was provided (and isn't a content:// URI),
        // try raw File I/O if allowed by scoped storage.
        if (!destinationPath.isNullOrEmpty() && !ScopedStorageUtils.isSafUri(destinationPath)) {
            val canWrite = ScopedStorageUtils.canWriteRawDestination(activity, destinationPath, destinationTreeUri)
            if (canWrite) {
                val destDir = File(destinationPath)
                if (destDir.exists() || destDir.mkdirs()) {
                    try {
                        return createRawDestination(destDir, names)
                    } catch (_: Exception) {
                        // Raw open failed (e.g. permission or I/O error) -> fall through to SAF.
                    }
                }
            }
        }

        // 2. Try SAF DocumentFile destination (cloud storage, SD card / external storage without raw access, etc.)
        val treeDoc = ScopedStorageUtils.resolveTreeDoc(activity, destinationTreeUri, destinationPath)
        if (treeDoc != null && treeDoc.isDirectory && treeDoc.canWrite()) {
            val taken = treeDoc.listFiles().mapNotNull { it.name?.lowercase() }.toHashSet()
            val freeName = names.first { it.lowercase() !in taken }
            val doc = treeDoc.createFile("application/octet-stream", freeName)
            if (doc != null) {
                val pfd = activity.contentResolver.openFileDescriptor(doc.uri, "rw")
                if (pfd != null) {
                    return DestinationTarget(pfd, null, doc)
                }
            }
        }

        // 3. If no destination was specified at all, default to the source file's directory if raw-writable.
        if (destinationPath.isNullOrEmpty() && destinationTreeUri.isNullOrEmpty()) {
            val parent = srcRawFile?.parentFile
            if (parent != null && parent.canWrite()) {
                try {
                    return createRawDestination(parent, names)
                } catch (_: Exception) {}
            }
        }

        throw Exception("Destination directory not writable. Please select a destination folder.")
    }

    /**
     * Overwrites and removes the source of an encrypt-and-delete-original run, the way importing does it (zeros
     * first, so the content is not left readable on flash or removable media). Returns false when the content
     * could not be fully overwritten. The encrypted copy exists either way.
     */
    private fun wipeOriginal(srcRawFile: File?, srcUri: Uri): Boolean {
        if (srcRawFile != null && srcRawFile.exists()) {
            return SecureFileWipe.secureDeleteFile(srcRawFile)
        }
        return try {
            val doc = DocumentFile.fromSingleUri(activity, srcUri) ?: return false
            SecureFileWipe.secureDeleteSafDocument(activity, doc)
        } catch (_: Exception) {
            false
        }
    }

    /** The name encrypting [srcName] gives. The age and AES extensions are what other tools look for. */
    private fun encryptedName(srcName: String, cipherIndex: Int): String = when {
        // Always appended: reusing the name of a "x.age" source would truncate it when the destination is its
        // own folder.
        cipherIndex >= FIRST_AGE_CIPHER -> "$srcName.age"
        cipherIndex == 2 -> if (srcName.endsWith(".aes", ignoreCase = true)) srcName else "$srcName.aes"
        srcName.endsWith(".vxenc", ignoreCase = true) -> srcName
        else -> "$srcName.vxenc"
    }

    /** Encrypts typed text. There is no source file, so there is nothing to delete and a destination is needed. */
    fun handleEncryptSingleFileFromMemory(call: MethodCall, result: MethodChannel.Result) {
        val data = call.argument<ByteArray>("data")
        // A bare file name: the text's name is typed by the user and must not leave the destination folder.
        val fileName = call.argument<String>("fileName")?.substringAfterLast('/')?.substringAfterLast('\\')
        val cipherIndex = call.argument<Number>("cipherIndex")?.toInt() ?: 0
        val passphrase = call.argument<String>("passphrase") ?: ""
        val keyfilePaths = call.argument<List<String>>("keyfilePaths")
        val destinationPath = call.argument<String>("destinationPath")?.takeIf { it.isNotEmpty() }
        val destinationTreeUri = call.argument<String>("destinationTreeUri")
        val opId = call.argument<Number>("opId")?.toInt() ?: 0

        if (data == null || fileName.isNullOrEmpty() || fileName == "." || fileName == "..") {
            data?.fill(0)
            result.invalidArgs("data and fileName are required")
            return
        }

        ioExecutor.execute {
            var destPfd: ParcelFileDescriptor? = null
            var createdDestFile: File? = null
            var createdDestDoc: DocumentFile? = null
            var finished = false
            try {
                if (cipherIndex == QR_AGE_CIPHER && data.size > QR_MAX_BYTES) {
                    result.errorOnUi(activity, "QR_TOO_LARGE", "Too large for a QR code", null)
                    return@execute
                }
                val outName = encryptedName(fileName, cipherIndex)
                val (targetPfd, targetFile, targetDoc) = openDestination(
                    outName, outName.substring(outName.lastIndexOf('.')), destinationPath, destinationTreeUri, null
                )
                destPfd = targetPfd
                createdDestFile = targetFile
                createdDestDoc = targetDoc

                val keyfileFds = nativeOps.openKeyfileFds(keyfilePaths)
                finished = NativeEngine.encryptSingleFileFromBufferNative(
                    data, targetPfd.fd, cipherIndex, passphrase, keyfileFds, opId
                )
                if (finished) {
                    result.successOnUi(activity, true)
                } else {
                    if (SplitJoinCancellation.isCancelled(opId)) {
                        throw SplitJoinCancelledException("Encryption cancelled")
                    }
                    result.errorOnUi(activity, "CRYPTO_ERROR", "Encryption failed", null)
                }
            } catch (e: Exception) {
                activity.runOnUiThread { dispatchError(e, result) }
            } finally {
                data.fill(0)
                quietly { destPfd?.close() }
                if (!finished) {
                    createdDestFile?.delete()
                    createdDestDoc?.delete()
                }
                SplitJoinCancellation.clear(opId)
            }
        }
    }

    fun handleEncryptSingleFile(call: MethodCall, result: MethodChannel.Result) {
        val sourceUriStr = call.argument<String>("sourceUri")
        val cipherIndex = call.argument<Number>("cipherIndex")?.toInt() ?: 0
        val passphrase = call.argument<String>("passphrase") ?: ""
        val keyfilePaths = call.argument<List<String>>("keyfilePaths")
        val deleteOriginalAfter = call.argument<Boolean>("deleteOriginalAfter") ?: false
        val destinationPath = call.argument<String>("destinationPath")
        val destinationTreeUri = call.argument<String>("destinationTreeUri")
        val opId = call.argument<Number>("opId")?.toInt() ?: 0

        if (sourceUriStr == null) {
            result.invalidArgs("sourceUri is required")
            return
        }

        ioExecutor.execute {
            var srcPfd: ParcelFileDescriptor? = null
            var destPfd: ParcelFileDescriptor? = null
            var createdDestFile: File? = null
            var createdDestDoc: DocumentFile? = null
            try {
                val srcUri = Uri.parse(sourceUriStr)
                val srcRawFile = UriToPath.getRawFile(activity, srcUri)
                val srcName = UriNameResolver.resolve(activity.contentResolver, srcUri)
                srcPfd = activity.contentResolver.openFileDescriptor(srcUri, "r")
                    ?: throw Exception("Could not open source file")

                if (cipherIndex == QR_AGE_CIPHER && (srcPfd?.statSize ?: 0L) > QR_MAX_BYTES) {
                    result.errorOnUi(activity, "QR_TOO_LARGE", "Too large for a QR code", null)
                    return@execute
                }

                val outName = encryptedName(srcName, cipherIndex)

                val (targetPfd, targetFile, targetDoc) = openDestination(
                    outName, outName.substring(outName.lastIndexOf('.')), destinationPath, destinationTreeUri,
                    srcRawFile
                )
                destPfd = targetPfd
                createdDestFile = targetFile
                createdDestDoc = targetDoc

                val keyfileFds = nativeOps.openKeyfileFds(keyfilePaths)
                val srcFd = (srcPfd ?: throw Exception("Source file descriptor is null")).fd
                val destFd = (destPfd ?: throw Exception("Destination file descriptor is null")).fd

                val ok = NativeEngine.encryptSingleFileNative(
                    srcFd, destFd, cipherIndex, passphrase, keyfileFds, opId
                )

                if (ok) {
                    // false tells Dart the encrypted copy exists but the original was not fully overwritten.
                    val originalGone = !deleteOriginalAfter || wipeOriginal(srcRawFile, srcUri)
                    result.successOnUi(activity, originalGone)
                } else {
                    if (SplitJoinCancellation.isCancelled(opId)) {
                        createdDestFile?.delete()
                        createdDestDoc?.delete()
                        throw SplitJoinCancelledException("Encryption cancelled")
                    }
                    createdDestFile?.delete()
                    createdDestDoc?.delete()
                    result.errorOnUi(activity, "CRYPTO_ERROR", "Encryption failed", null)
                }
            } catch (e: Exception) {
                if (SplitJoinCancellation.isCancelled(opId)) {
                    createdDestFile?.delete()
                    createdDestDoc?.delete()
                }
                activity.runOnUiThread { dispatchError(e, result) }
            } finally {
                quietly { srcPfd?.close() }
                quietly { destPfd?.close() }
                SplitJoinCancellation.clear(opId)
            }
        }
    }

    private fun replyDecryptFailure(status: Int, result: MethodChannel.Result) {
        when (status) {
            NativeEngine.DECRYPT_AGE_NOT_PASSPHRASE -> result.errorOnUi(
                activity, "AGE_NOT_PASSPHRASE", "Encrypted to a public key, not a passphrase", null
            )
            NativeEngine.DECRYPT_AGE_WORK_FACTOR -> result.errorOnUi(
                activity, "AGE_WORK_FACTOR", "Unsupported scrypt work factor", null
            )
            else -> result.errorOnUi(
                activity, "AUTH_FAIL", "Incorrect password or keyfiles, or corrupted file", null
            )
        }
    }

    fun handleDecryptSingleFileToMemory(call: MethodCall, result: MethodChannel.Result) {
        val sourceUriStr = call.argument<String>("sourceUri")
        val passphrase = call.argument<String>("passphrase") ?: ""
        val keyfilePaths = call.argument<List<String>>("keyfilePaths")
        val maxBytes = call.argument<Number>("maxBytes")?.toLong() ?: 0L
        if (sourceUriStr == null || maxBytes <= 0L || maxBytes > Int.MAX_VALUE) {
            result.invalidArgs("sourceUri and maxBytes are required")
            return
        }
        ioExecutor.execute {
            var srcPfd: ParcelFileDescriptor? = null
            try {
                val source = activity.contentResolver.openFileDescriptor(Uri.parse(sourceUriStr), "r")
                    ?: throw Exception("Could not open encrypted source file")
                srcPfd = source
                // Armored age is about a third larger than its plaintext.
                if (source.statSize > maxBytes * 2) {
                    result.errorOnUi(activity, "TOO_LARGE", "Too large to view", null)
                    return@execute
                }
                val keyfileFds = nativeOps.openKeyfileFds(keyfilePaths)
                val status = intArrayOf(NativeEngine.DECRYPT_OK)
                val bytes = NativeEngine.decryptSingleFileToBufferNative(
                    source.fd, passphrase, keyfileFds, maxBytes.toInt(), status
                )
                when {
                    bytes != null -> activity.runOnUiThread {
                        // The codec copies the array during success(), so it can be cleared right after.
                        result.success(bytes)
                        bytes.fill(0)
                    }
                    status[0] == NativeEngine.DECRYPT_TOO_LARGE ->
                        result.errorOnUi(activity, "TOO_LARGE", "Too large to view", null)
                    else -> replyDecryptFailure(status[0], result)
                }
            } catch (e: Exception) {
                activity.runOnUiThread { dispatchError(e, result) }
            } finally {
                quietly { srcPfd?.close() }
            }
        }
    }

    fun handleDecryptSingleFile(call: MethodCall, result: MethodChannel.Result) {
        val sourceUriStr = call.argument<String>("sourceUri")
        val passphrase = call.argument<String>("passphrase") ?: ""
        val keyfilePaths = call.argument<List<String>>("keyfilePaths")
        val destinationPath = call.argument<String>("destinationPath")
        val destinationTreeUri = call.argument<String>("destinationTreeUri")
        val opId = call.argument<Number>("opId")?.toInt() ?: 0

        if (sourceUriStr == null) {
            result.invalidArgs("sourceUri is required")
            return
        }

        ioExecutor.execute {
            var srcPfd: ParcelFileDescriptor? = null
            var destPfd: ParcelFileDescriptor? = null
            var createdDestFile: File? = null
            var createdDestDoc: DocumentFile? = null
            try {
                val srcUri = Uri.parse(sourceUriStr)
                val srcRawFile = UriToPath.getRawFile(activity, srcUri)
                val srcName = UriNameResolver.resolve(activity.contentResolver, srcUri)
                srcPfd = activity.contentResolver.openFileDescriptor(srcUri, "r")
                    ?: throw Exception("Could not open encrypted source file")

                var outName = if (srcName.endsWith(".vxenc", ignoreCase = true)) {
                    srcName.substring(0, srcName.length - 6)
                } else if (srcName.endsWith(".aes", ignoreCase = true)) {
                    srcName.substring(0, srcName.length - 4)
                } else if (srcName.endsWith(".enc", ignoreCase = true)) {
                    srcName.substring(0, srcName.length - 4)
                } else if (srcName.endsWith(".age", ignoreCase = true)) {
                    srcName.substring(0, srcName.length - 4)
                } else {
                    "$srcName.decrypted"
                }

                if (outName.isEmpty()) outName = "decrypted_file"

                val (targetPfd, targetFile, targetDoc) = openDestination(
                    outName, "", destinationPath, destinationTreeUri, srcRawFile
                )
                destPfd = targetPfd
                createdDestFile = targetFile
                createdDestDoc = targetDoc

                val keyfileFds = nativeOps.openKeyfileFds(keyfilePaths)
                val srcFd = (srcPfd ?: throw Exception("Source file descriptor is null")).fd
                val destFd = (destPfd ?: throw Exception("Destination file descriptor is null")).fd

                val status = NativeEngine.decryptSingleFileNative(
                    srcFd, destFd, passphrase, keyfileFds, opId
                )

                if (status == NativeEngine.DECRYPT_OK) {
                    result.successOnUi(activity, true)
                } else {
                    createdDestFile?.delete()
                    createdDestDoc?.delete()
                    if (SplitJoinCancellation.isCancelled(opId)) {
                        throw SplitJoinCancelledException("Decryption cancelled")
                    }
                    replyDecryptFailure(status, result)
                }
            } catch (e: Exception) {
                createdDestFile?.delete()
                createdDestDoc?.delete()
                activity.runOnUiThread { dispatchError(e, result) }
            } finally {
                quietly { srcPfd?.close() }
                quietly { destPfd?.close() }
                SplitJoinCancellation.clear(opId)
            }
        }
    }
}