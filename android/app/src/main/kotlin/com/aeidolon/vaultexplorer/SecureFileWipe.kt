package com.aeidolon.vaultexplorer

import android.content.ContentResolver
import android.content.Context
import android.provider.DocumentsContract
import androidx.documentfile.provider.DocumentFile
import com.aeidolon.vaultexplorer.util.quietly
import java.io.File
import java.io.FileOutputStream
import java.io.RandomAccessFile
import java.nio.file.Files
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Shared helper for removing plaintext content -- decrypted vault content
 * staged in cacheDir for thumbnailing, export, video recording, etc., and
 * (via [secureDeleteSafDocument]/[secureDeleteSafTree]) the on-device
 * originals a user chooses to delete after importing them into a vault --
 * so a deleted file isn't just unlinked (which on most Android filesystems
 * and removable media leaves the content readable until the underlying
 * blocks are reused) but is actually overwritten first.
 *
 * Originally lived only inside VaultVideoRecorder; pulled out so every
 * other call site that stages plaintext in cacheDir (thumbnails, exports)
 * gets the same treatment instead of a plain File.delete().
 */
object SecureFileWipe {
    private const val TAG = "SecureFileWipe"
    private const val CHUNK_SIZE = 64 * 1024

    /** Overwrites [file] with zeros before deleting it. Returns false if the
     *  file couldn't be fully wiped -- the caller falls back to at least
     *  having tried delete(). */
    fun secureDeleteFile(file: File): Boolean {
        return try {
            if (file.exists()) {
                val len = file.length()
                if (len > 0) {
                    // Plain "rw" here, NOT "rws" -- "rws" forces every single
                    // write() to synchronously flush content+metadata to the
                    // storage device, which for a large file turns this into
                    // thousands of individual disk-sync round trips (e.g. ~5400
                    // fsyncs for a 337MB file at 64KB/write -- multiple seconds
                    // of pure sync latency, dwarfing the actual write time).
                    // "rw" buffers normally through the page cache; the single
                    // explicit fd.sync() below still guarantees every zero byte
                    // is physically committed before delete() unlinks the file,
                    // which is the actual security property we need -- it just
                    // costs one flush instead of one per chunk.
                    RandomAccessFile(file, "rw").use { raf ->
                        writeZeros(len) { buf, writeLen -> raf.write(buf, 0, writeLen) }
                        raf.fd.sync()
                    }
                }
                file.delete()
            } else {
                true
            }
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "secureDeleteFile failed" }
            quietly { file.delete() }
            false
        }
    }

    /**
     * Overwrites the on-device document [doc] with zeros before deleting it.
     * Used for "delete original after import" -- unlike [secureDeleteFile],
     * [doc] may live on removable/external media (SD card, USB OTG flash
     * drive) reached only through SAF, not always as a raw path the app can
     * open a [RandomAccessFile] on.
     *
     * Tries a raw `java.io.File` first (fast path with a single fsync, same
     * as [secureDeleteFile]) via [RawFileResolver] -- this covers internal
     * storage and, with All-Files-Access granted, the primary SD card. Falls
     * back to a SAF `ParcelFileDescriptor` write for anything that isn't
     * reachable as a raw path, which is the common case for USB OTG flash
     * drives and other removable media: exactly the scenario a "delete
     * original" after importing from external storage needs to cover.
     *
     * Content is only ever overwritten in place ("rw"). A truncating open
     * ("rwt", or "wt" on an output stream) releases the file's blocks before
     * anything is written, so the zeros can land elsewhere and the old
     * content stays recoverable.
     *
     * Returns true only when the content was overwritten and the document
     * removed. A document that cannot be overwritten in place is still
     * deleted, and this returns false so the caller can say so.
     */
    fun secureDeleteSafDocument(context: Context, doc: DocumentFile): Boolean {
        // exists() is also false when the provider cannot be asked (drive
        // pulled, grant gone), so "not there" is not a successful wipe.
        if (!doc.exists()) return false
        if (doc.isDirectory) return secureDeleteSafTree(context, doc)

        val uri = doc.uri

        // Fast path: Only use raw java.io.File if the kernel grants POSIX write permission.
        // On USB OTG storage, canWrite() is false; routing through File fails with EACCES.
        val rawFile = try {
            RawFileResolver.getRawFileFromUri(context, uri)
        } catch (_: Exception) {
            null
        }
        if (rawFile != null && rawFile.exists() && rawFile.canWrite()) {
            if (secureDeleteFile(rawFile)) {
                quietly { doc.delete() }
                return true
            }
            // Unlinked without being overwritten: nothing is left to open, and
            // "rw" below could recreate it empty and report that as a success.
            if (!rawFile.exists()) return false
        }

        // SAF Path (Required for USB OTG drives and removable media)
        var overwritten = false
        try {
            context.contentResolver.openFileDescriptor(uri, "rw")?.use { fd ->
                // -1 is a pipe or socket, which cannot be overwritten in place.
                val statSize = fd.statSize
                if (statSize >= 0) {
                    val targetLen = if (statSize > 0) statSize else doc.length()
                    if (targetLen > 0) {
                        FileOutputStream(fd.fileDescriptor).channel.use { channel ->
                            channel.position(0)
                            writeZeros(targetLen) { zeros, writeLen ->
                                val buf = java.nio.ByteBuffer.wrap(zeros, 0, writeLen)
                                while (buf.hasRemaining()) {
                                    channel.write(buf)
                                }
                            }
                            channel.force(true)
                        }
                    }
                    overwritten = true
                }
            }
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "secureDeleteSafDocument: could not overwrite $uri" }
        }

        if (!overwritten) {
            VeLog.w(TAG) { "secureDeleteSafDocument: deleting $uri without overwriting it" }
        }
        val deleted = try {
            doc.delete()
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "secureDeleteSafDocument: could not delete $uri" }
            false
        }
        return overwritten && deleted
    }

    /**
     * Recursively overwrites every file under [doc] with zeros before
     * deleting it, then removes the now-empty directories bottom-up. A
     * directory that cannot be listed, or still holds something afterwards, is
     * left in place and the call returns false.
     */
    fun secureDeleteSafTree(context: Context, doc: DocumentFile): Boolean {
        if (!doc.exists()) return false
        if (!doc.isDirectory) return secureDeleteSafDocument(context, doc)

        // Only use raw directory walk if the directory has direct POSIX write permission.
        val rawDir = try {
            RawFileResolver.getRawFileFromUri(context, doc.uri)
        } catch (_: Exception) {
            null
        }
        // Set when the raw walk unlinked a file it had not overwritten: the SAF
        // walk below cannot reach it any more, so the tree was not wiped.
        var lost = false
        if (rawDir != null && rawDir.exists() && rawDir.isDirectory && rawDir.canWrite()) {
            val ok = secureDeleteRawTree(rawDir) { lost = true }
            if (ok) {
                quietly { doc.delete() }
                return true
            }
        }

        // SAF tree walk fallback (for USB OTG drives)
        return try {
            var allOk = true
            for (child in listChildren(context, doc) ?: return false) {
                if (!secureDeleteSafTree(context, child)) allOk = false
            }
            // Deleting a directory takes whatever is still in it, overwritten
            // or not, so it goes only once a fresh listing shows it empty.
            if (listChildren(context, doc)?.isEmpty() != true) return false
            doc.delete() && allOk && !lost
        } catch (e: Exception) {
            VeLog.w(TAG, e) { "secureDeleteSafTree failed on ${doc.uri}" }
            false
        }
    }

    /**
     * The children of the directory [dir], or null when they cannot all be
     * listed. [DocumentFile.listFiles] turns a failed query into a short or
     * empty list, so the provider's own count is checked against it.
     */
    private fun listChildren(context: Context, dir: DocumentFile): Array<DocumentFile>? = try {
        val uri = dir.uri
        val expected = if (uri.scheme == ContentResolver.SCHEME_CONTENT) {
            val childrenUri = DocumentsContract.buildChildDocumentsUriUsingTree(uri, DocumentsContract.getDocumentId(uri))
            val idColumn = arrayOf(DocumentsContract.Document.COLUMN_DOCUMENT_ID)
            context.contentResolver.query(childrenUri, idColumn, null, null, null)?.use { it.count }
        } else {
            0
        }
        if (expected == null) null else dir.listFiles().takeIf { it.size >= expected }
    } catch (e: Exception) {
        VeLog.w(TAG, e) { "could not list ${dir.uri}" }
        null
    }

    /** [onLost] is called for each file that ended up unlinked without being overwritten. */
    private fun secureDeleteRawTree(dir: File, onLost: () -> Unit = {}): Boolean {
        var allOk = true
        val children = dir.listFiles() ?: emptyArray()
        for (child in children) {
            val ok = if (child.isDirectory) {
                secureDeleteRawTree(child, onLost)
            } else {
                secureDeleteFile(child).also { if (!it && !child.exists()) onLost() }
            }
            if (!ok) allOk = false
        }
        return dir.delete() && allOk
    }

    /** Streams [len] zero bytes out through [write] in [CHUNK_SIZE] pieces. */
    private inline fun writeZeros(len: Long, write: (ByteArray, Int) -> Unit) {
        val zeros = ByteArray(CHUNK_SIZE)
        var remaining = len
        while (remaining > 0) {
            val writeLen = minOf(remaining, zeros.size.toLong()).toInt()
            write(zeros, writeLen)
            remaining -= writeLen
        }
    }

    /**
     * Sweeps [cacheDir] for stray files whose name starts with any of
     * [prefixes], secure-deleting each. Intended to run once at app
     * startup, off the main thread, to recover plaintext temp files left
     * behind by a process death (crash, force-stop, OOM kill) that skipped
     * the normal cleanup path. Returns how many files were wiped.
     *
     * [isInUse] lets a caller exempt files that a live operation in this same
     * process still owns. The sweep runs from every Activity's onCreate, not
     * just at process start, so without it a Quick Capture or share launch
     * during a long copy would wipe that copy's temp file out from under it.
     */
    fun sweepOrphanedFiles(
        cacheDir: File?,
        prefixes: List<String>,
        isInUse: (File) -> Boolean = { false },
    ): Int {
        val dir = cacheDir ?: return 0
        val orphans = dir.listFiles { f ->
            f.isFile && prefixes.any { prefix -> f.name.startsWith(prefix) } && !isInUse(f)
        } ?: return 0
        var wiped = 0
        for (file in orphans) {
            if (secureDeleteFile(file)) wiped++
        }
        if (wiped > 0) {
            VeLog.i(TAG) { "sweepOrphanedFiles: wiped $wiped orphaned plaintext temp file(s)" }
        }
        return wiped
    }

    private val earlierProcessSweepDone = AtomicBoolean(false)

    /**
     * Wipes plaintext staging that an *earlier* process left in [cacheDir] when it was killed
     * mid-operation: every top-level entry whose name starts with one of [prefixes], files and
     * directories alike (directories are wiped file by file, recursively). [sweepOrphanedFiles]
     * only matches plain files, so it can never clean up the directory-shaped staging the archive
     * operations use.
     *
     * There is no per-entry [isInUse]-style test here. Instead it runs at most once per process,
     * from the first Activity's onCreate, when nothing in this process can have created such
     * staging yet (the operations that do are started from the UI, through handlers that only
     * exist once an Activity does); later calls return 0. So the prefixes passed in must be ones
     * used only for staging that a single operation owns for its duration.
     *
     * Returns how many entries were wiped.
     */
    fun sweepStagingFromEarlierProcess(cacheDir: File?, prefixes: List<String>): Int {
        if (!earlierProcessSweepDone.compareAndSet(false, true)) return 0
        return sweepStagingTree(cacheDir, prefixes)
    }

    /** The sweep itself, without the once-per-process gate of [sweepStagingFromEarlierProcess]. */
    internal fun sweepStagingTree(cacheDir: File?, prefixes: List<String>): Int {
        val dir = cacheDir ?: return 0
        val orphans = dir.listFiles { f -> prefixes.any { prefix -> f.name.startsWith(prefix) } } ?: return 0
        var wiped = 0
        for (entry in orphans) {
            // A link is removed, never followed: its target is not ours to wipe.
            val ok = when {
                Files.isSymbolicLink(entry.toPath()) -> entry.delete()
                entry.isDirectory -> secureDeleteRawTree(entry)
                else -> secureDeleteFile(entry)
            }
            if (ok) wiped++
        }
        if (wiped > 0) {
            VeLog.i(TAG) { "sweepStagingTree: wiped $wiped orphaned plaintext staging entr${if (wiped == 1) "y" else "ies"}" }
        }
        return wiped
    }

    /** Re-arms the once-per-process gate so a unit test can call [sweepStagingFromEarlierProcess] again. */
    internal fun resetEarlierProcessSweepForTest() {
        earlierProcessSweepDone.set(false)
    }
}