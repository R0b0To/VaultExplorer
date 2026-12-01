package com.aeidolon.vaultexplorer.camera

import android.content.Context
import android.os.Handler
import android.os.Looper
import com.aeidolon.vaultexplorer.VeLog
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.Executors

private const val METHOD_CHANNEL = "com.aeidolon.vaultexplorer/quickcapture"
private const val TAG = "QuickCaptureScratchpadPlugin"

/**
 * Owns the lifecycle of Quick Capture scratchpad sessions: an ephemeral
 * AES-256 key (see [ScratchpadKeyStore]) plus the ciphertext file it's
 * paired with, from the moment capture starts -- before the person has
 * chosen a vault -- until the capture has been saved into one or discarded.
 *
 * The actual photo/video bytes are written by
 * [VaultCameraSession.takePhotoToScratchpad]/[VaultCameraSession.startRecordingToScratchpad],
 * which look the key up in [ScratchpadKeyStore] directly (same process,
 * no channel round trip) by the token this plugin hands back from
 * [onMethodCall]'s "openSession" case -- the raw key never crosses this
 * or any other method channel.
 *
 * Saving is a two-stage commit (see [ScratchpadTransfer]):
 *  - "finalizeSession" only *writes* the decrypted content into the vault. It
 *    never deletes the scratchpad or forgets the key, so a failed save can be
 *    retried without recording again.
 *  - "discardSession" is the second stage once the vault-specific
 *    `finishWrite` has succeeded, and also the way to abandon a capture: it
 *    wipes the scratchpad and forgets the key.
 */
class QuickCaptureScratchpadPlugin(
    private val context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {
    private val methodChannel = MethodChannel(messenger, METHOD_CHANNEL)
    private val ioExecutor = Executors.newFixedThreadPool(2)
    private val mainHandler = Handler(Looper.getMainLooper())

    /**
     * Sessions opened through this plugin instance. Keys live in a
     * process-wide store, and a second activity of the app (the share sheet)
     * has a plugin of its own, so [dispose] may only clean up what this
     * instance's Dart side can still reach.
     */
    private val ownedTokens: MutableSet<String> = ConcurrentHashMap.newKeySet()

    init {
        methodChannel.setMethodCallHandler(this)
    }

    /** The validated "sessionToken" argument, or null after replying with an error. */
    private fun requireToken(call: MethodCall, result: MethodChannel.Result): String? {
        val token = call.argument<String>("sessionToken")
        if (token == null || !isValidScratchpadToken(token)) {
            result.error("bad_args", "a valid sessionToken is required", null)
            return null
        }
        return token
    }

    /** Runs [block] on the IO pool and replies on the main thread with its value (or [failure] if it throws). */
    private fun runAndReply(
        result: MethodChannel.Result,
        what: String,
        failure: (Exception) -> Any?,
        block: () -> Any?,
    ) {
        ioExecutor.execute {
            val reply = try {
                block()
            } catch (e: Exception) {
                VeLog.e(TAG, e) { "$what background task failed" }
                failure(e)
            }
            mainHandler.post { result.success(reply) }
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "openSession" -> {
                    val token = ScratchpadKeyStore.createSession()
                    ownedTokens.add(token)
                    val file = ScratchpadTransfer.scratchpadFile(context.cacheDir, token)
                    result.success(
                        mapOf(
                            "sessionToken" to token,
                            "scratchpadPath" to file.absolutePath,
                        )
                    )
                }
                "finalizeSession" -> {
                    val token = requireToken(call, result) ?: return
                    val volId = call.argument<Number>("volId")?.toInt()
                    val virtualPath = call.argument<String>("virtualPath")
                    if (volId == null || virtualPath == null) {
                        result.error("bad_args", "volId and virtualPath are required", null)
                        return
                    }
                    runAndReply(
                        result, "finalizeSession",
                        failure = { e -> mapOf("success" to false, "error" to (e.message ?: "vault write failed")) },
                    ) {
                        val key = ScratchpadKeyStore.get(token)
                        if (key == null) {
                            VeLog.w(TAG) { "finalizeSession: no key for token (expired or already discarded)" }
                            mapOf("success" to false, "error" to "session expired")
                        } else {
                            val file = ScratchpadTransfer.scratchpadFile(context.cacheDir, token)
                            // Writes only. The scratchpad and its key stay until Dart
                            // calls "discardSession" after finishWrite has succeeded.
                            val ok = ScratchpadTransfer.finalizeIntoVault(file, key, volId, virtualPath)
                            mapOf("success" to ok, "error" to if (ok) null else "vault write failed")
                        }
                    }
                }
                "discardSession" -> {
                    val token = requireToken(call, result) ?: return
                    // Forgetting the key is what makes the capture unrecoverable,
                    // and it is instant, so reply right after it: the zero-fill of
                    // a large file (hygiene on top of that) must not hold up the
                    // save screen.
                    ScratchpadKeyStore.forget(token)
                    ownedTokens.remove(token)
                    result.success(null)
                    ioExecutor.execute {
                        try {
                            ScratchpadTransfer.wipeFiles(context.cacheDir, token)
                        } catch (e: Exception) {
                            VeLog.w(TAG, e) { "discardSession: wiping the scratchpad failed" }
                        }
                    }
                }
                "trimSession" -> {
                    val token = requireToken(call, result) ?: return
                    val startMs = call.argument<Number>("startMs")?.toLong() ?: 0L
                    val endMs = call.argument<Number>("endMs")?.toLong() ?: 0L
                    runAndReply(
                        result, "trimSession",
                        failure = { e -> mapOf("success" to false, "error" to (e.message ?: "trim failed")) },
                    ) {
                        val key = ScratchpadKeyStore.get(token)
                        if (key == null) {
                            mapOf("success" to false, "error" to "session expired")
                        } else {
                            val durationMs = ScratchpadVideoOps.trim(context.cacheDir, token, key, startMs, endMs)
                            if (durationMs != null) {
                                mapOf("success" to true, "durationMs" to durationMs)
                            } else {
                                mapOf("success" to false, "error" to "trim failed")
                            }
                        }
                    }
                }
                "scratchpadSize" -> {
                    val token = requireToken(call, result) ?: return
                    result.success(ScratchpadVideoOps.plaintextSize(context.cacheDir, token))
                }
                "scratchpadFrame" -> {
                    val token = requireToken(call, result) ?: return
                    val timeUs = call.argument<Number>("timeUs")?.toLong() ?: 0L
                    val targetSize = call.argument<Number>("targetSize")?.toInt() ?: 100
                    val quality = call.argument<Number>("quality")?.toInt() ?: 50
                    runAndReply(result, "scratchpadFrame", failure = { null }) {
                        val key = ScratchpadKeyStore.get(token)
                        if (key == null) null
                        else ScratchpadVideoOps.frameJpeg(context.cacheDir, token, key, timeUs, targetSize, quality)
                    }
                }
                "saveToInbox" -> {
                    // Seals a capture into the app-storage inbox: no vault, no
                    // unlock. A scratchpad video is adopted (moved, key sealed),
                    // a photo arrives as bytes, a plain-file video (a recording
                    // that could not be encrypted) is sealed and wiped.
                    val kind = call.argument<String>("kind")
                    val token = call.argument<String>("sessionToken")
                    val photoBytes = call.argument<ByteArray>("photoBytes")
                    val videoPath = call.argument<String>("videoPath")
                    val thumbnail = call.argument<ByteArray>("thumbnail")
                    val durationMs = call.argument<Number>("durationMs")?.toLong() ?: 0L
                    runAndReply(
                        result, "saveToInbox",
                        failure = { e -> mapOf("success" to false, "error" to (e.message ?: "inbox save failed")) },
                    ) {
                        val now = System.currentTimeMillis()
                        val id = when {
                            kind == "photo" && photoBytes != null ->
                                CaptureInbox.savePhoto(context.filesDir, photoBytes, thumbnail, now)
                            kind == "video" && token != null && isValidScratchpadToken(token) ->
                                CaptureInbox.adoptScratchpad(
                                    context.filesDir, context.cacheDir, token, thumbnail, durationMs, now,
                                )?.also { ownedTokens.remove(token) }
                            kind == "video" && videoPath != null ->
                                CaptureInbox.saveVideoFile(
                                    context.filesDir, context.cacheDir, File(videoPath), thumbnail, durationMs, now,
                                )
                            else -> null
                        }
                        if (id != null) mapOf("success" to true, "id" to id)
                        else mapOf("success" to false, "error" to "inbox save failed")
                    }
                }
                "inboxList" -> {
                    runAndReply(result, "inboxList", failure = { emptyList<Map<String, Any?>>() }) {
                        CaptureInbox.list(context.filesDir).map { e ->
                            mapOf(
                                "id" to e.id,
                                "kind" to e.kind,
                                "createdAtMs" to e.createdAtMs,
                                "durationMs" to e.durationMs,
                                "sizeBytes" to e.sizeBytes,
                                "hasThumbnail" to e.hasThumbnail,
                                "readable" to e.readable,
                            )
                        }
                    }
                }
                "inboxCount" -> {
                    runAndReply(result, "inboxCount", failure = { 0 }) { CaptureInbox.count(context.filesDir) }
                }
                "inboxPayload" -> {
                    val id = call.argument<String>("id")
                    val thumbnail = call.argument<Boolean>("thumbnail") ?: true
                    if (id == null || !isValidInboxId(id)) {
                        result.error("bad_args", "a valid id is required", null)
                        return
                    }
                    // Thumbnails are tiny; a full photo is capped so no request can pull a huge file into the heap.
                    val cap = if (thumbnail) 2L * 1024 * 1024 else 64L * 1024 * 1024
                    runAndReply(result, "inboxPayload", failure = { null }) {
                        CaptureInbox.readPayload(context.filesDir, id, thumbnail, cap)
                    }
                }
                "inboxFinalize" -> {
                    val id = call.argument<String>("id")
                    val volId = call.argument<Number>("volId")?.toInt()
                    val virtualPath = call.argument<String>("virtualPath")
                    if (id == null || !isValidInboxId(id) || volId == null || virtualPath == null) {
                        result.error("bad_args", "id, volId and virtualPath are required", null)
                        return
                    }
                    runAndReply(
                        result, "inboxFinalize",
                        failure = { e -> mapOf("success" to false, "error" to (e.message ?: "vault write failed")) },
                    ) {
                        // Writes only; the entry stays until Dart has run the
                        // vault's finishWrite and calls "inboxDelete".
                        val ok = CaptureInbox.finalizeIntoVault(context.filesDir, id, volId, virtualPath)
                        mapOf("success" to ok, "error" to if (ok) null else "vault write failed")
                    }
                }
                "inboxDelete" -> {
                    val id = call.argument<String>("id")
                    if (id == null || !isValidInboxId(id)) {
                        result.error("bad_args", "a valid id is required", null)
                        return
                    }
                    runAndReply(result, "inboxDelete", failure = { false }) { CaptureInbox.delete(context.filesDir, id) }
                }
                "saveToDeviceFolder" -> {
                    // The one plaintext save of Quick Capture (see DeviceFolderSaver).
                    // Writes only: a scratchpad and its key stay until Dart has seen
                    // success and discards the session.
                    val treeUri = call.argument<String>("treeUri")
                    val displayName = call.argument<String>("displayName")
                    val mimeType = call.argument<String>("mimeType")
                    val token = call.argument<String>("sessionToken")
                    val photoBytes = call.argument<ByteArray>("photoBytes")
                    val videoPath = call.argument<String>("videoPath")
                    if (treeUri.isNullOrBlank() || displayName.isNullOrBlank() || mimeType.isNullOrBlank() ||
                        displayName.any { it == '/' || it == '\\' || it == '\u0000' }
                    ) {
                        result.error("bad_args", "treeUri, a plain displayName and mimeType are required", null)
                        return
                    }
                    runAndReply(
                        result, "saveToDeviceFolder",
                        failure = { e -> mapOf("success" to false, "error" to (e.message ?: "device save failed")) },
                    ) {
                        val ok = when {
                            photoBytes != null ->
                                DeviceFolderSaver.writeBytes(context, treeUri, displayName, mimeType, photoBytes)
                            token != null && isValidScratchpadToken(token) -> {
                                val key = ScratchpadKeyStore.get(token)
                                if (key == null) {
                                    false
                                } else {
                                    DeviceFolderSaver.writeScratchpad(
                                        context, treeUri, displayName, mimeType,
                                        ScratchpadTransfer.scratchpadFile(context.cacheDir, token), key,
                                    )
                                }
                            }
                            videoPath != null -> {
                                val file = File(videoPath)
                                val inCache = try {
                                    file.canonicalPath.startsWith(context.cacheDir.canonicalPath + File.separator)
                                } catch (e: Exception) {
                                    false
                                }
                                inCache && file.isFile &&
                                    DeviceFolderSaver.writePlainFile(context, treeUri, displayName, mimeType, file)
                            }
                            else -> false
                        }
                        mapOf("success" to ok, "error" to if (ok) null else "device save failed")
                    }
                }
                "showToast" -> {
                    val message = call.argument<String>("message") ?: ""
                    if (message.isNotEmpty()) {
                        mainHandler.post {
                            android.widget.Toast.makeText(
                                context.applicationContext,
                                message,
                                android.widget.Toast.LENGTH_SHORT
                            ).show()
                        }
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            VeLog.e(TAG, e) { "onMethodCall(${call.method}) failed" }
            result.error("quick_capture_error", e.message, null)
        }
    }

    /**
     * The Flutter engine is going away, and with it every handle Dart held:
     * nothing can save or discard the captures this instance opened any more,
     * so wipe them now instead of leaving them for the next launch's sweep.
     * (A process death skips this; the sweep covers that.)
     */
    fun dispose() {
        methodChannel.setMethodCallHandler(null)
        val cacheDir = context.cacheDir
        val owned = ownedTokens.toList()
        ownedTokens.clear()
        ioExecutor.execute {
            for (token in owned) {
                try {
                    ScratchpadTransfer.destroy(cacheDir, token)
                } catch (e: Exception) {
                    VeLog.w(TAG, e) { "dispose: could not destroy a scratchpad" }
                }
            }
        }
        ioExecutor.shutdown()
    }

    companion object {
        /** Call once at process startup, off the main thread, before any
         *  capture could plausibly create a new scratchpad file -- see
         *  [ScratchpadTransfer.sweepOrphaned]. Files whose key is still held
         *  by this process are left alone. */
        fun sweepOrphanedScratchpads(context: Context): Int =
            ScratchpadTransfer.sweepOrphaned(context.cacheDir)
    }
}
