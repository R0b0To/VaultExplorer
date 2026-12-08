package com.aeidolon.vaultexplorer.saf

import android.content.Context
import android.net.Uri
import android.system.ErrnoException
import android.system.Os
import android.system.OsConstants
import androidx.documentfile.provider.DocumentFile
import com.aeidolon.vaultexplorer.VeLog
import java.util.concurrent.ConcurrentHashMap

/**
 * Finds out what kind of descriptors a SAF provider hands out, once per
 * authority per process, so [MirrorSyncCoordinator] knows whether a read can go
 * straight to the real document ([ProviderKind.LOCAL_SEEKABLE]) or needs the
 * mirror. The decision itself is [ProviderClassifier]; this class only does the
 * Android part: asking the platform's own providers by name, and otherwise
 * opening a descriptor on the document being read anyway and looking at it.
 *
 * The probe costs one `openFileDescriptor` + `close` on a file the caller is
 * about to read, once per authority. If it fails (provider error, document
 * gone) the answer is [ProviderKind.UNKNOWN], which is the old cache-everything
 * behaviour, and is NOT remembered, so a later read probes again -- but not
 * more often than [RETRY_AFTER_FAILURE_MS], so a provider that always errors
 * does not get a failing IPC on every read.
 */
object SafProviderProbe {
    private const val TAG = "SafProviderProbe"
    private const val RETRY_AFTER_FAILURE_MS = 30_000L

    private val kinds = ConcurrentHashMap<String, ProviderKind>()
    private val lastFailureMs = ConcurrentHashMap<String, Long>()

    fun kindOf(context: Context, doc: DocumentFile): ProviderKind {
        val uri = doc.uri
        // `file:` documents only exist in tests and in app-private scratch; they
        // keep the original (cached) behaviour.
        if (uri.scheme != "content") return ProviderKind.UNKNOWN
        val authority = uri.authority ?: return ProviderKind.UNKNOWN
        kinds[authority]?.let { return it }
        ProviderClassifier.classifyAuthority(authority)?.let {
            kinds[authority] = it
            return it
        }
        val failedAt = lastFailureMs[authority]
        if (failedAt != null && System.currentTimeMillis() - failedAt < RETRY_AFTER_FAILURE_MS) return ProviderKind.UNKNOWN

        val probed = probe(context, uri)
        if (probed == null) {
            lastFailureMs[authority] = System.currentTimeMillis()
            return ProviderKind.UNKNOWN
        }
        lastFailureMs.remove(authority)
        val winner = kinds.putIfAbsent(authority, probed) ?: probed
        VeLog.i(TAG) { "provider $authority classified as $winner" }
        return winner
    }

    /** Test hook / settings hook: forget everything learned so far. */
    fun reset() {
        kinds.clear()
        lastFailureMs.clear()
    }

    private fun probe(context: Context, uri: Uri): ProviderKind? {
        val pfd = try {
            context.contentResolver.openFileDescriptor(uri, "r")
        } catch (e: Exception) {
            VeLog.d(TAG) { "probe open failed for ${uri.authority}: ${e.message}" }
            null
        } ?: return null
        return pfd.use { p ->
            val seekable = try {
                Os.lseek(p.fileDescriptor, 0L, OsConstants.SEEK_CUR)
                true
            } catch (e: ErrnoException) {
                // ESPIPE is the one answer that means "this is a pipe". Any other
                // error says nothing about seekability, so give up for now.
                if (e.errno == OsConstants.ESPIPE) false else return@use null
            }
            val target = try {
                Os.readlink("/proc/self/fd/${p.fd}")
            } catch (_: Exception) {
                null
            }
            ProviderClassifier.classifyProbe(seekable, target)
        }
    }
}
