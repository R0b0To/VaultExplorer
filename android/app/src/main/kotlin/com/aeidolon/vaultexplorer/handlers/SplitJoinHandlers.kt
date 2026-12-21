package com.aeidolon.vaultexplorer.handlers

import com.aeidolon.vaultexplorer.ChannelRouter
import android.net.Uri
import androidx.documentfile.provider.DocumentFile
import com.aeidolon.vaultexplorer.saf.ScopedStorageUtils
import com.aeidolon.vaultexplorer.saf.UriToPath
import com.aeidolon.vaultexplorer.successOnUi
import com.aeidolon.vaultexplorer.util.quietly
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
import java.util.concurrent.ExecutorService
import com.aeidolon.vaultexplorer.bridge.XferHost
import com.aeidolon.vaultexplorer.bridge.XferResult
import com.aeidolon.vaultexplorer.cancellation.SplitJoinCancellation
import com.aeidolon.vaultexplorer.cancellation.SplitJoinCancelledException
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.NativeEngine
import com.aeidolon.vaultexplorer.RawFileResolver
import com.aeidolon.vaultexplorer.UriNameResolver
import com.aeidolon.vaultexplorer.invalidArgs

/**
 * Container Splitter/Joiner (Tools tab → Split & Join, [ContainerSplitterSheet]
 * on the Dart side). Splits an unmounted VeraCrypt/LUKS/BitLocker container
 * file into fixed-size `<n>.NNN` chunks — for storage providers with
 * per-file size limits, or so a change deep inside a large container only
 * has to re-upload the handful of chunks it actually touched — and rejoins
 * a chunk sequence back into one file.
 *
 * Only the Android-specific part lives here: opening the source (a raw file or
 * a SAF document) as a stream and creating / removing outputs in the
 * destination folder (a raw file or a SAF document tree), which [DestinationHost]
 * hands to the native splitter. The splitter itself -- part naming, finding the
 * rest of a sequence, the manifest, the copy loops, removing the unfinished
 * output after a failure or a cancel -- is `cpp/xfer`, the same code the desktop
 * build runs, so a split made on one platform joins on the other and the two can
 * not drift apart. Progress and cancellation reach it through the engine hooks
 * ([com.aeidolon.vaultexplorer.bridge.SplitJoinProgressBridge] /
 * [SplitJoinCancellation], by [opId]).
 *
 * Deliberately outside the `ContainerEngine`/`volId` world
 * (docs/architecture.md §1, §3.2): the source/target file here is never
 * mounted, and splitting/joining never decrypts anything — it only moves
 * ciphertext bytes around exactly as they sit on disk — so there is no
 * `VolumeState`, no per-volId lock, and no session registry entry
 * involved anywhere in this class. Both directions run entirely on
 * [ioExecutor]; the opId/cancellation contract keeps its own id space.
 *
 * Join needs to enumerate a chunk's sibling files by name, which requires
 * a real on-disk path — a single-document SAF pick (`pickContainer`, used
 * for the "first part" picker) doesn't carry tree access to its parent
 * folder. [UriToPath.getRawFile] is the same "All Files Access" raw-path
 * fast path [ImportExportHandlers] already uses elsewhere in this codebase;
 * here it's not just an optimization but the only way join can find the
 * rest of the sequence. When it's unavailable, [handleJoinContainer] fails
 * with a message telling the user to grant that permission (already
 * surfaced in-app via `hasAllFilesAccess`/`requestAllFilesAccess`) rather
 * than silently joining just the one picked file.
 */
class SplitJoinHandlers(
    private val activity: MainActivity,
    private val ioExecutor: ExecutorService,
) {
    /** The channel methods this group serves; see [ChannelRouter]. */
    fun registerRoutes(router: ChannelRouter) {
        router.route("splitContainer", ::handleSplitContainer)
        router.route("joinContainer", ::handleJoinContainer)
        router.route("cancelSplitJoin", ::handleCancelSplitJoin)
    }

    /**
     * Opens [uri] for reading, returning the stream alongside its byte
     * length (-1 if undeterminable). Prefers a raw [FileInputStream] when a
     * local path is resolvable (faster, no Binder round trip per read
     * step); falls back to [android.content.ContentResolver] otherwise --
     * the same raw-file-fast-path/SAF-fallback shape used throughout
     * [ImportExportHandlers].
     */
    private fun openSourceForRead(uri: Uri): Pair<InputStream, Long> {
        val rawFile = UriToPath.getRawFile(activity, uri)
        if (rawFile != null && rawFile.canRead()) {
            val stream: InputStream = FileInputStream(rawFile)
            return stream to rawFile.length()
        }
        val size = try {
            activity.contentResolver.openAssetFileDescriptor(uri, "r")?.use { it.length } ?: -1L
        } catch (e: Exception) {
            -1L
        }
        val stream = activity.contentResolver.openInputStream(uri)
            ?: throw Exception("Could not open source document: $uri")
        return stream to size
    }

    /**
     * Opens [name] for writing inside the destination folder -- either
     * [destDir] directly (raw fast path, when [canWriteRaw]) or, when raw
     * writes aren't viable under scoped storage, a freshly created
     * [DocumentFile] child of [destTreeDoc]. Deletes any existing entry of
     * the same name first so re-running split/join into the same folder
     * overwrites cleanly either way.
     */
    private fun openDestOutput(
        name: String,
        canWriteRaw: Boolean,
        destDir: File,
        destTreeDoc: DocumentFile?,
    ): OutputStream {
        if (canWriteRaw) {
            return FileOutputStream(File(destDir, name))
        }
        val tree = destTreeDoc
            ?: throw Exception("Couldn't write to the destination folder. Grant \"All files access\" in system settings, or pick the destination folder again.")
        tree.findFile(name)?.delete()
        val doc = tree.createFile("application/octet-stream", name)
            ?: throw Exception("Could not create \"$name\" in the destination folder")
        return activity.contentResolver.openOutputStream(doc.uri)
            ?: throw Exception("Could not open \"$name\" for writing")
    }

    /** Removes the destination entry [name] again (an unfinished part, a cancelled join's output). */
    private fun deleteDestOutput(
        name: String,
        canWriteRaw: Boolean,
        destDir: File,
        destTreeDoc: DocumentFile?,
    ) {
        if (canWriteRaw) File(destDir, name).delete() else destTreeDoc?.findFile(name)?.delete()
    }

    /**
     * Resolves the destination folder for a write: [destinationPath] as a
     * raw [File] when [ScopedStorageUtils.canWriteRawDestination] allows it AND the directory can be
     * created, else a [DocumentFile] tree rooted at [destinationTreeUri] (the
     * SAF fallback used for cloud storage, external storage without "All Files
     * Access", and any other location where raw writes aren't viable).
     *
     * Two extra cases handled here:
     *  1. [destinationPath] is itself a SAF tree URI (content://...) — happens
     *     when the Dart side passes the tree URI as the path fallback for cloud
     *     storage providers whose URI has no resolvable local path; routed
     *     directly to the SAF branch.
     *  2. [ScopedStorageUtils.canWriteRawDestination] returns true but [File.mkdirs] fails (e.g.
     *     external storage on API < 30 without WRITE_EXTERNAL_STORAGE) — falls
     *     through to [documentTreeUri] if available, so the operation can still
     *     succeed via DocumentFile rather than failing outright.
     */
    private fun resolveDestFolder(
        destinationPath: String,
        destinationTreeUri: String?,
    ): Triple<File, Boolean, DocumentFile?> {
        // If the path is itself a SAF URI (Dart passed the tree URI as a path
        // fallback for cloud storage where no local path is resolvable), skip
        // the raw-file branch entirely and go straight to SAF.
        val isSafUri = destinationPath.startsWith("content://")
        val destDir = File(destinationPath)
        val canWriteRaw = !isSafUri &&
            ScopedStorageUtils.canWriteRawDestination(activity, destinationPath, destinationTreeUri)
        if (canWriteRaw) {
            if (destDir.exists() || destDir.mkdirs()) {
                return Triple(destDir, true, null)
            }
            // mkdirs() failed (e.g. external storage on API < 30 without
            // WRITE_EXTERNAL_STORAGE) — fall through to SAF if a tree URI is
            // available rather than giving up immediately.
        }
        // Prefer destinationTreeUri; if absent, try parsing the path itself as
        // a SAF URI (the cloud-storage fallback case).
        val rawTreeUri = destinationTreeUri
            ?: (if (isSafUri) destinationPath else null)
        val treeDoc = rawTreeUri?.let { DocumentFile.fromTreeUri(activity, Uri.parse(it)) }
        if (treeDoc == null || !treeDoc.isDirectory || !treeDoc.canWrite()) {
            throw Exception("Could not create destination folder (SAF): $destinationPath. Grant \"All files access\" in system settings, or pick the destination folder again.")
        }
        return Triple(destDir, false, treeDoc)
    }

    /**
     * The destination folder as the native splitter sees it. Never throws into native code (it would lose the
     * message): a failure is remembered in [error] -- the first reason wins, so the platform's own ("No space left
     * on device", "Could not create ...") is not replaced by the native side's generic one -- and answered with null.
     */
    private inner class DestinationHost(
        private val canWriteRaw: Boolean,
        private val destDir: File,
        private val destTreeDoc: DocumentFile?,
    ) : XferHost {
        @Volatile
        var error: String? = null
            private set

        fun note(e: Exception) = reportError(e.message ?: e.toString())

        override fun createOutput(name: String): OutputStream? = try {
            RecordingOutputStream(openDestOutput(name, canWriteRaw, destDir, destTreeDoc), ::note)
        } catch (e: Exception) {
            note(e)
            null
        }

        override fun deleteOutput(name: String) {
            try {
                deleteDestOutput(name, canWriteRaw, destDir, destTreeDoc)
            } catch (_: Exception) {
                // Best effort: the operation is already failing or cancelled.
            }
        }

        override fun reportError(message: String) {
            if (error == null) error = message
        }
    }

    /** Remembers the first I/O failure of a stream, then lets it propagate to the native caller as usual. */
    private class RecordingOutputStream(
        private val inner: OutputStream,
        private val note: (IOException) -> Unit,
    ) : OutputStream() {
        override fun write(b: Int) {
            try { inner.write(b) } catch (e: IOException) { note(e); throw e }
        }

        override fun write(b: ByteArray, off: Int, len: Int) {
            try { inner.write(b, off, len) } catch (e: IOException) { note(e); throw e }
        }

        override fun flush() {
            try { inner.flush() } catch (e: IOException) { note(e); throw e }
        }

        override fun close() {
            try { inner.close() } catch (e: IOException) { note(e); throw e }
        }
    }

    private class RecordingInputStream(
        private val inner: InputStream,
        private val note: (IOException) -> Unit,
    ) : InputStream() {
        override fun read(): Int =
            try { inner.read() } catch (e: IOException) { note(e); throw e }

        override fun read(b: ByteArray, off: Int, len: Int): Int =
            try { inner.read(b, off, len) } catch (e: IOException) { note(e); throw e }

        override fun close() {
            try { inner.close() } catch (_: IOException) {}
        }
    }

    /** Maps the native result onto the channel's errors: [XferResult.CANCELLED] -> "CANCELLED", any failure -> "IO_ERROR". */
    private fun throwUnlessOk(code: Int, host: DestinationHost, what: String) {
        when (code) {
            XferResult.OK -> return
            XferResult.CANCELLED -> throw SplitJoinCancelledException("$what cancelled")
            else -> throw Exception(host.error ?: "$what failed")
        }
    }

    private fun dispatchSplitJoinError(e: Exception, result: MethodChannel.Result) {
        if (e is SplitJoinCancelledException) {
            result.error("CANCELLED", e.message, null)
        } else {
            result.error("IO_ERROR", e.message ?: e.toString(), null)
        }
    }

    fun handleSplitContainer(call: MethodCall, result: MethodChannel.Result) {
        val sourceUriStr = call.argument<String>("sourceUri")
        val destinationPath = call.argument<String>("destinationPath")
        val destinationTreeUri = call.argument<String>("destinationTreeUri")
        val chunkSizeBytes = call.argument<Number>("chunkSizeBytes")?.toLong()
        val opId = call.argument<Number>("opId")?.toInt() ?: 0

        if (sourceUriStr == null || destinationPath == null || chunkSizeBytes == null || chunkSizeBytes <= 0L) {
            result.invalidArgs("sourceUri, destinationPath, and a positive chunkSizeBytes are required")
            return
        }

        ioExecutor.execute {
            var inputToClose: InputStream? = null
            try {
                val uri = Uri.parse(sourceUriStr)
                val displayName = UriNameResolver.resolve(activity.contentResolver, uri)
                val (src, totalSize) = openSourceForRead(uri)
                inputToClose = src
                if (totalSize <= 0L) throw Exception("Could not determine source file size")

                val (destDir, canWriteRaw, destTreeDoc) = resolveDestFolder(destinationPath, destinationTreeUri)
                val host = DestinationHost(canWriteRaw, destDir, destTreeDoc)
                val code = NativeEngine.xferSplitNative(
                    RecordingInputStream(src, host::note), totalSize, chunkSizeBytes, displayName, host, opId,
                )
                // Every earlier part is already complete and is left in place (same as a cancelled import leaves
                // already-imported files); the native splitter has removed the unfinished one.
                throwUnlessOk(code, host, "Split")

                result.successOnUi(activity, null)
            } catch (e: Exception) {
                activity.runOnUiThread { dispatchSplitJoinError(e, result) }
            } finally {
                quietly { inputToClose?.close() }
                SplitJoinCancellation.clear(opId)
            }
        }
    }

    fun handleJoinContainer(call: MethodCall, result: MethodChannel.Result) {
        val firstPartUriStr = call.argument<String>("firstPartUri")
        val destinationPath = call.argument<String>("destinationPath")
        val destinationTreeUri = call.argument<String>("destinationTreeUri")
        val opId = call.argument<Number>("opId")?.toInt() ?: 0

        if (firstPartUriStr == null || destinationPath == null) {
            result.invalidArgs("firstPartUri and destinationPath are required")
            return
        }

        ioExecutor.execute {
            try {
                val uri = Uri.parse(firstPartUriStr)
                val firstFile = UriToPath.getRawFile(activity, uri)
                    ?: throw Exception(
                        if (RawFileResolver.isOtherUserUri(uri)) {
                            // No permission can fix this one: the file belongs to another Android user.
                            "Joining needs the parts on this profile's storage. Copy them out of the Private " +
                                "Space (or work profile) first, then pick the first part again."
                        } else {
                            "Couldn't access the picked file directly on disk. " +
                                "Grant \"All files access\" for this app in system settings and try again."
                        }
                    )

                // When destinationPath is a SAF URI (cloud or external storage
                // fallback — the Dart side builds "treeUri/outputName" when no
                // raw path is resolvable), the filename is the last URI path
                // segment and the parent folder is resolved via destinationTreeUri.
                val isSafPath = destinationPath.startsWith("content://")
                val outputFileName: String
                val destParentPath: String
                if (isSafPath) {
                    // Extract the output filename appended by the Dart side.
                    // "content://authority/tree/.../outputName" → split on "/"
                    // The last non-empty segment is the filename; the effective
                    // parent folder is represented by destinationTreeUri.
                    outputFileName = destinationPath.trimEnd('/').substringAfterLast('/')
                    destParentPath = destinationTreeUri ?: destinationPath
                } else {
                    val destFile = File(destinationPath)
                    outputFileName = destFile.name
                    destParentPath = destFile.parent ?: destinationPath
                }

                val (destDir, canWriteRaw, destTreeDoc) = resolveDestFolder(destParentPath, destinationTreeUri)
                val host = DestinationHost(canWriteRaw, destDir, destTreeDoc)
                // A joined file that stops short is not the original, so the native joiner removes its output on a
                // failure or a cancel; and it refuses an output that is one of the parts before creating anything.
                val outputPath = if (canWriteRaw) File(destDir, outputFileName).path else null
                val code = NativeEngine.xferJoinNative(firstFile.path, outputFileName, outputPath, host, opId)
                throwUnlessOk(code, host, "Join")

                result.successOnUi(activity, null)
            } catch (e: Exception) {
                activity.runOnUiThread { dispatchSplitJoinError(e, result) }
            } finally {
                SplitJoinCancellation.clear(opId)
            }
        }
    }

    fun handleCancelSplitJoin(call: MethodCall, result: MethodChannel.Result) {
        val opId = call.argument<Number>("opId")?.toInt()
        if (opId == null) {
            result.invalidArgs("opId required")
            return
        }
        SplitJoinCancellation.cancel(opId)
        result.success(true)
    }
}