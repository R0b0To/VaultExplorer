package com.aeidolon.vaultexplorer.handlers

import android.graphics.Bitmap
import android.net.Uri
import android.graphics.Matrix
import android.graphics.SurfaceTexture
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.media.MediaMetadataRetriever
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.view.PixelCopy
import android.view.Surface
import androidx.media3.common.MediaItem
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.datasource.DataSource
import androidx.media3.datasource.DataSpec
import androidx.media3.datasource.DefaultDataSource
import androidx.media3.datasource.TransferListener
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.common.C
import androidx.media3.exoplayer.source.ProgressiveMediaSource
import com.aeidolon.vaultexplorer.errorOnUi
import com.aeidolon.vaultexplorer.successOnUi
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.CountDownLatch
import java.util.concurrent.ExecutorService
import java.util.concurrent.TimeUnit
import java.util.concurrent.locks.ReentrantLock
import com.aeidolon.vaultexplorer.container.ContainerSessionRegistry
import com.aeidolon.vaultexplorer.container.ContainerMediaDataSource
import com.aeidolon.vaultexplorer.container.VideoThumbnailCoordinator
import com.aeidolon.vaultexplorer.engine.FfmpegStillFrameExtractor
import com.aeidolon.vaultexplorer.engine.VaultMedia3DataSource
import com.aeidolon.vaultexplorer.engine.dolbyvision.DolbyVisionFrames
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.MimeTypeHelper
import com.aeidolon.vaultexplorer.NativeOpSupport
import com.aeidolon.vaultexplorer.PerfLog
import com.aeidolon.vaultexplorer.VeLog
import com.aeidolon.vaultexplorer.invalidArgs

/**
 * Video thumbnails: frame extraction through ExoPlayer, MediaMetadataRetriever and the software
 * decoder, and the playback gate that keeps thumbnail extraction off the hardware video decoder while
 * a video plays. Split out of [ThumbnailHandlers], which forwards its channel methods here.
 */
class VideoThumbnailHandlers(
    private val activity: MainActivity,
    private val videoExecutor: ExecutorService,
    private val nativeOps: NativeOpSupport,
) {
    /**
     * Serialises access to the hardware video decoder between thumbnail
     * extraction ([extractVideoFrame]) and ExoPlayer playback — and, via
     * [VideoThumbnailCoordinator], with the SAF pipeline's thumbnail
     * extraction too (see that object's doc comment for why the two
     * pipelines need to share one lock).
     *
     * - Thumbnail extraction holds the lock for the duration of
     *   `MediaMetadataRetriever.getScaledFrameAtTime` / `getFrameAtTime` —
     *   which, for a file backed by a slow cloud SAF provider, includes
     *   whatever `readAt()` I/O that requires, not just actual decoder use.
     * - [handleSetPlaybackActive] probes the lock, on its own dedicated
     *   [VideoThumbnailCoordinator.playbackGateExecutor] thread, with a
     *   bounded [DECODER_GATE_TIMEOUT_MS] timeout rather than blocking
     *   indefinitely — see that method's doc comment for why an unbounded
     *   wait here used to be able to freeze opening a video for as long as
     *   an unrelated in-flight cloud thumbnail pull took.
     *
     * The lock is fair so waiters are served in FIFO order, preventing
     * starvation.
     */
    private val videoDecoderLock get() = VideoThumbnailCoordinator.videoDecoderLock

    private var isPlaybackActive: Boolean
        get() = VideoThumbnailCoordinator.isPlaybackActive
        set(value) { VideoThumbnailCoordinator.isPlaybackActive = value }

    companion object {
        private const val TAG = "ThumbnailHandlers"

        /** Fallback target dimension when the primary extraction fails due to
         *  hardware decoder resource exhaustion. 180px is small enough that
         *  most SoCs will route to a software decoder path. */
        private const val FALLBACK_TARGET_SIZE = 180

        /**
         * Max time [handleSetPlaybackActive] waits for an in-flight
         * thumbnail decode to release [VideoThumbnailCoordinator.videoDecoderLock]
         * before giving up and letting ExoPlayer proceed anyway.
         *
         * A well-behaved decode against local/already-mirrored storage
         * finishes in well under this. A decode against a slow cloud SAF
         * provider can instead be stuck for tens of seconds inside
         * `readAt()` waiting on network I/O — see the `ContainerMediaAccess`
         * doc comments and `MirrorSyncCoordinator` — and that has nothing
         * to do with actually holding the hardware decoder. This bound
         * exists so a stalled cloud pull can delay, but never freeze,
         * opening the video the user actually tapped on. If we do give up
         * early, worst case is a brief window where ExoPlayer and the
         * straggling decode both want the hardware decoder at once —
         * `isCodecResourceError`'s software-decoder fallback already
         * handles that contention; it's a far better outcome than a
         * multi-second frozen tap.
         */
        private const val DECODER_GATE_TIMEOUT_MS = 1500L

        /**
         * How long [extractVideoFrameExoPlayer] waits, after seeking away
         * from a blank frame at time 0, before capturing the surface again.
         *
         * There's no second [Player.Listener.onRenderedFirstFrame] to hook
         * this to -- that callback fires once per surface/stream, not once
         * per seek -- so this is a fixed wait rather than an event, long
         * enough for a same-stream seek to actually decode and render the
         * new position first.
         */
        private const val EXOPLAYER_BLANK_RETRY_DELAY_MS = 200L
    }

    /**
     * Called from Flutter when video playback starts or stops.
     *
     * When `active = true`:
     *  1. Sets the volatile flag so any *new* thumbnail extraction bails
     *     out immediately (or routes to the software decoder path).
     *  2. Purges queued (not-yet-started) thumbnail tasks from
     *     [videoExecutor].
     *  3. Probes [videoDecoderLock] with a bounded [DECODER_GATE_TIMEOUT_MS]
     *     timeout, on [VideoThumbnailCoordinator.playbackGateExecutor] —
     *     **not** [videoExecutor]. Using a dedicated single-thread pool
     *     here (rather than queueing behind whatever is currently running
     *     on videoExecutor) is what actually makes the timeout meaningful:
     *     if this probe were queued on videoExecutor, it couldn't even
     *     start running — let alone time out — until a slow, I/O-stuck
     *     in-flight thumbnail decode vacated that thread, which on a slow
     *     cloud provider can take tens of seconds or more.
     *  4. Whether the lock was acquired or the wait timed out, returns
     *     `success(null)` to Flutter promptly either way.
     *
     * When `active = false`:
     *  1. Clears the flag so thumbnail extraction can resume.
     */
    fun handleSetPlaybackActive(call: MethodCall, result: MethodChannel.Result) {
        val active = call.argument<Boolean>("active") ?: false
        if (active) {
            isPlaybackActive = true
            // Stop any live gallery tile preview player before probing the decoder lock,
            // since TilePreviewPlugin runs its own ExoPlayer outside videoExecutor.
            activity.stopTilePreviews()
            // Purge any queued thumbnail tasks that haven't started yet.
            runCatching {
                (videoExecutor as? java.util.concurrent.ThreadPoolExecutor)?.queue?.clear()
            }
            VideoThumbnailCoordinator.playbackGateExecutor.execute {
                val acquired = try {
                    videoDecoderLock.tryLock(DECODER_GATE_TIMEOUT_MS, TimeUnit.MILLISECONDS)
                } catch (e: InterruptedException) {
                    Thread.currentThread().interrupt()
                    false
                }
                if (acquired) {
                    try {
                        VeLog.d(TAG) { "Playback active: hardware decoder is now free for ExoPlayer" }
                    } finally {
                        videoDecoderLock.unlock()
                    }
                } else {
                    // Gave up waiting. Almost certainly an in-flight decode
                    // stuck on slow cloud I/O rather than genuinely still
                    // using the decoder -- isPlaybackActive is already
                    // true, so it will release the lock (and back off from
                    // any further hardware-decoder use) as soon as its I/O
                    // completes. We just won't make the user's tap wait on it.
                    VeLog.w(TAG) {
                        "Playback active: gave up waiting for decoder lock after " +
                            "${DECODER_GATE_TIMEOUT_MS}ms (likely a slow/cloud thumbnail decode in flight); proceeding anyway"
                    }
                }
                result.successOnUi(activity, null)
            }
        } else {
            isPlaybackActive = false
            VeLog.d(TAG) { "Playback inactive, thumbnail extraction may resume" }
            result.success(null)
        }
    }

    private fun extractVideoFrameExoPlayer(
        fileName: String,
        volId: Int,
        targetSize: Int,
        quality: Int,
        isLocalStorage: Boolean = false,
        localFile: java.io.File? = null,
        explicitTimeUs: Long? = null,
        strategy: String = "hybrid",
        framePosition: Double = 0.12,
    ): VideoFrameResult? {
        val latch = CountDownLatch(1)
        val releaseLatch = CountDownLatch(1)
        var extractedBitmap: Bitmap? = null
        var srcWidth = 0
        var srcHeight = 0
        var dstW = targetSize
        var dstH = targetSize
        // Only touched on the UI thread.
        var player: ExoPlayer? = null
        var surface: Surface? = null
        var surfaceTexture: SurfaceTexture? = null
        var released = false

        activity.runOnUiThread {
            try {
                val st = SurfaceTexture(10)
                surfaceTexture = st
                st.setDefaultBufferSize(targetSize, targetSize)
                val targetSurface = Surface(st)
                surface = targetSurface

                val exo = ExoPlayer.Builder(activity).build()
                player = exo
                // A frame grab needs the video track only. Leaving audio and
                // text enabled spun up audio codecs (and their buffers) for
                // files whose audio stream is the corrupt part, which is how a
                // failed thumbnail could take the native decoder down with it.
                exo.trackSelectionParameters = exo.trackSelectionParameters
                    .buildUpon()
                    .setTrackTypeDisabled(C.TRACK_TYPE_AUDIO, true)
                    .setTrackTypeDisabled(C.TRACK_TYPE_TEXT, true)
                    .build()
                exo.setVideoSurface(targetSurface)

                val dataSourceFactory: DataSource.Factory = if (isLocalStorage) {
                    androidx.media3.datasource.DefaultDataSource.Factory(activity)
                } else {
                    // Adapt ContainerMediaDataSource into a Media3 DataSource
                    DataSource.Factory {
                        object : DataSource {
                            private val mediaDataSource = ContainerMediaDataSource(fileName, volId)
                            private var currentPosition: Long = 0L
                            private var openUri: android.net.Uri? = null

                            override fun addTransferListener(transferListener: TransferListener) {}

                            private var remaining: Long = C.LENGTH_UNSET.toLong()

                            override fun open(dataSpec: DataSpec): Long {
                                openUri = dataSpec.uri
                                currentPosition = dataSpec.position
                                val totalSize = mediaDataSource.size
                                if (totalSize <= 0) {
                                    remaining = C.LENGTH_UNSET.toLong()
                                    return C.LENGTH_UNSET.toLong()
                                }
                                if (currentPosition > totalSize) {
                                    throw androidx.media3.datasource.DataSourceException(
                                        PlaybackException.ERROR_CODE_IO_READ_POSITION_OUT_OF_RANGE
                                    )
                                }
                                remaining = totalSize - currentPosition
                                return remaining
                            }

                            override fun read(buffer: ByteArray, offset: Int, length: Int): Int {
                                if (length == 0) return 0
                                if (remaining == 0L) return C.RESULT_END_OF_INPUT
                                val request = if (remaining > 0L) {
                                    minOf(length.toLong(), remaining).toInt()
                                } else {
                                    length
                                }
                                val bytesRead = mediaDataSource.readAt(currentPosition, buffer, offset, request)
                                if (bytesRead <= 0) {
                                    // Promised bytes that never arrive are a truncated
                                    // or undecryptable file, not a clean end of input.
                                    if (remaining > 0L) {
                                        throw java.io.IOException(
                                            "Vault stream ended early at $currentPosition: $fileName"
                                        )
                                    }
                                    return C.RESULT_END_OF_INPUT
                                }
                                currentPosition += bytesRead
                                if (remaining > 0L) remaining -= bytesRead
                                return bytesRead
                            }

                            override fun getUri(): android.net.Uri? = openUri

                            override fun close() {
                                runCatching { mediaDataSource.close() }
                            }
                        }
                    }
                }

                val mediaUri = if (isLocalStorage && localFile != null) {
                    android.net.Uri.fromFile(localFile)
                } else {
                    android.net.Uri.parse("file:///$fileName")
                }

                val mediaItem = MediaItem.Builder()
                    .setUri(mediaUri)
                    .apply {
                        val mime = MimeTypeHelper.getMimeType(fileName)
                        if (!mime.isNullOrEmpty()) {
                            setMimeType(mime)
                        }
                    }
                    .build()

                val extractorsFactory = androidx.media3.extractor.DefaultExtractorsFactory()
                    .setConstantBitrateSeekingEnabled(true)

                val mediaSource = ProgressiveMediaSource.Factory(dataSourceFactory, extractorsFactory)
                    .createMediaSource(mediaItem)

                exo.setMediaSource(mediaSource)
                exo.playWhenReady = false

                /**
                 * Captures the current surface contents and, if the result
                 * looks blank (see [VideoThumbnailCoordinator.isLikelyBlankFrame])
                 * and [allowBlankRetry] is still true, seeks forward once and
                 * tries again instead of settling for a black/white/fixed-color
                 * thumbnail. [allowBlankRetry] is only ever true on the very
                 * first call (from [Player.Listener.onRenderedFirstFrame]) so
                 * this can retry at most once.
                 */
                fun capturePixelCopy(allowBlankRetry: Boolean) {
                    // The 4s budget below releases the player and surface; a
                    // delayed capture that fires afterwards would hit a dead
                    // Surface (PixelCopy throws) on the main thread.
                    if (released || !targetSurface.isValid) {
                        latch.countDown()
                        return
                    }
                    val bitmap = Bitmap.createBitmap(dstW, dstH, Bitmap.Config.ARGB_8888)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                        PixelCopy.request(
                            targetSurface,
                            bitmap,
                            { copyResult ->
                                if (copyResult == PixelCopy.SUCCESS) {
                                    val durationMs = exo.duration
                                    val looksBlank = VideoThumbnailCoordinator.isLikelyBlankFrame(bitmap)
                                    if (allowBlankRetry && strategy == "hybrid" && explicitTimeUs == null && looksBlank && durationMs != C.TIME_UNSET && durationMs > 0) {
                                        val retryPositionMs = (durationMs * framePosition.coerceIn(0.05, 0.90))
                                            .toLong()
                                            .coerceAtLeast(1L)
                                        VeLog.d(TAG) { "ExoPlayer frame at 0 looked blank, retrying at ${retryPositionMs}ms" }
                                        bitmap.recycle()
                                        exo.seekTo(retryPositionMs)
                                        Handler(Looper.getMainLooper()).postDelayed({
                                            capturePixelCopy(allowBlankRetry = false)
                                        }, EXOPLAYER_BLANK_RETRY_DELAY_MS)
                                    } else {
                                        extractedBitmap = bitmap
                                        latch.countDown()
                                    }
                                } else {
                                    bitmap.recycle()
                                    latch.countDown()
                                }
                            },
                            Handler(Looper.getMainLooper())
                        )
                    } else {
                        latch.countDown()
                    }
                }

                exo.addListener(object : Player.Listener {
                    override fun onVideoSizeChanged(videoSize: androidx.media3.common.VideoSize) {
                        val w = videoSize.width
                        val h = videoSize.height
                        if (w > 0 && h > 0) {
                            val rot = videoSize.unappliedRotationDegrees
                            if (rot == 90 || rot == 270) {
                                srcWidth = h
                                srcHeight = w
                            } else {
                                srcWidth = w
                                srcHeight = h
                            }

                            // Calculate target surface bounds matching exact aspect ratio
                            val scale = targetSize.toFloat() / maxOf(srcWidth, srcHeight)
                            dstW = (srcWidth * scale).toInt().coerceAtLeast(1)
                            dstH = (srcHeight * scale).toInt().coerceAtLeast(1)

                            st.setDefaultBufferSize(dstW, dstH)
                        }
                    }

                    override fun onRenderedFirstFrame() {
                        val durationMs = exo.duration
                        val seekPositionMs = explicitTimeUs?.div(1000L)
                            ?: if (strategy == "frameAtPercentage" && durationMs != C.TIME_UNSET && durationMs > 0L) {
                                (durationMs * framePosition.coerceIn(0.05, 0.90)).toLong()
                            } else 0L
                        if (seekPositionMs > 0L && exo.currentPosition + 100L < seekPositionMs) {
                            exo.seekTo(seekPositionMs)
                            Handler(Looper.getMainLooper()).postDelayed({
                                capturePixelCopy(allowBlankRetry = strategy == "hybrid" && explicitTimeUs == null)
                            }, EXOPLAYER_BLANK_RETRY_DELAY_MS)
                            return
                        }
                        capturePixelCopy(allowBlankRetry = true)
                    }

                   override fun onPlayerError(error: PlaybackException) {
                        val ext = fileName.substringAfterLast('.', "").lowercase()
                        VeLog.i("VE_PERF") {
                            "[native] thumb.vid.exo_err ext=$ext code=${error.errorCodeName} msg=${error.message} cause=${error.cause?.javaClass?.simpleName}:${error.cause?.message}"
                        }
                        latch.countDown()
                    }
                })

                exo.prepare()
            } catch (e: Exception) {
                VeLog.w(TAG) { "ExoPlayer thumbnail extraction setup failed: ${e.message}" }
                latch.countDown()
            }
        }

        // Wait for the frame (4s covers preparing, rendering, and one blank-frame
        // retry), then release the player on the UI thread and wait for release to
        // finish BEFORE returning so videoDecoderLock is never unlocked while this
        // thumbnail player still holds the hardware decoder.
        latch.await(4, TimeUnit.SECONDS)
        activity.runOnUiThread {
            released = true
            try {
                runCatching { player?.release() }
                runCatching { surface?.release() }
                runCatching { surfaceTexture?.release() }
            } finally {
                releaseLatch.countDown()
            }
        }
        releaseLatch.await(2, TimeUnit.SECONDS)

        val frame = extractedBitmap ?: return null
        return compressFrame(
            frame,
            targetSize,
            quality,
            overrideSourceWidth = if (srcWidth > 0) srcWidth else null,
            overrideSourceHeight = if (srcHeight > 0) srcHeight else null,
        )
    }

    /**
     * Result holder for [extractVideoFrame] — bundles the compressed JPEG
     * bytes with the *pre-scale* frame dimensions (needed by the
     * "WithSize" variant).
     */
    private data class VideoFrameResult(
        val bytes: ByteArray,
        val sourceWidth: Int,
        val sourceHeight: Int,
        val pathTag: String = "",
    )

    /**
     * Extracts a single video frame, compresses it to JPEG, and returns
     * the result.
     *
     * When [isPlaybackActive] is true, this method routes directly to an
     * explicit **Software-Only [MediaCodec]** (`c2.android.*` / `OMX.google.*`).
     * Because software codecs run on CPU without allocating hardware decoder
     * instances, thumbnails (e.g. for the carousel) can extract safely while
     * ExoPlayer plays a 4K video on the hardware decoder.
     */
     private data class RawVideoFrame(
        val bitmap: Bitmap,
        val srcWidth: Int,
        val srcHeight: Int,
    )

    private sealed interface DoviFrameOutcome {
        data class Handled(val result: VideoFrameResult?) : DoviFrameOutcome
        data object NotDolbyVision : DoviFrameOutcome
    }

    private fun tryExtractDolbyVisionFrame(
        fileName: String,
        volId: Int,
        targetSize: Int,
        quality: Int,
        isLocalStorage: Boolean,
        localFile: java.io.File?,
        explicitTimeUs: Long?,
        strategy: String,
        framePosition: Double,
    ): DoviFrameOutcome {
        // Handle HEVC-based Dolby Vision tracks (profile 4/5/7/8, including
        // dvhe.05 and dvhe.08.05) purely in software via FFmpeg before
        // MediaMetadataRetriever or ExoPlayer can claim the hardware decoder.
        if (!VideoThumbnailCoordinator.mayContainDolbyVision(fileName)) {
            return DoviFrameOutcome.NotDolbyVision
        }
        val doviResult = VideoThumbnailCoordinator.extractDolbyVisionThumbnail(
            targetSize = targetSize,
            explicitTimeUs = explicitTimeUs,
            strategy = strategy,
            framePosition = framePosition,
        ) { extractor ->
            if (isLocalStorage && localFile != null) {
                extractor.setDataSource(localFile.absolutePath)
            } else {
                extractor.setDataSource(ContainerMediaDataSource(fileName, volId))
            }
        }
        return when (doviResult) {
            is VideoThumbnailCoordinator.DolbyVisionThumbnailResult.Decoded ->
                DoviFrameOutcome.Handled(
                    compressFrame(
                        doviResult.bitmap,
                        targetSize,
                        quality,
                        overrideSourceWidth = doviResult.sourceWidth,
                        overrideSourceHeight = doviResult.sourceHeight,
                    ).copy(pathTag = "dovi_ff"),
                )
            VideoThumbnailCoordinator.DolbyVisionThumbnailResult.Failed ->
                DoviFrameOutcome.Handled(null)
            VideoThumbnailCoordinator.DolbyVisionThumbnailResult.NotDolbyVision ->
                DoviFrameOutcome.NotDolbyVision
        }
    }

    private fun extractVideoFrame(
        fileName: String,
        volId: Int,
        targetSize: Int,
        quality: Int,
        isLocalStorage: Boolean = false,
        localFile: java.io.File? = null,
        explicitTimeUs: Long? = null,
        strategy: String = "hybrid",
        framePosition: Double = 0.12,
    ): VideoFrameResult? {
        val doviOutcome = tryExtractDolbyVisionFrame(
            fileName, volId, targetSize, quality, isLocalStorage, localFile, explicitTimeUs, strategy, framePosition,
        )
        if (doviOutcome is DoviFrameOutcome.Handled) {
            return doviOutcome.result
        }

        if (isPlaybackActive) {
            VeLog.d(TAG) { "Playback active: attempting software MediaCodec frame extraction (len=${fileName.length})" }
            val swStart = PerfLog.begin()
            val swResult = extractVideoFrameSoftware(fileName, volId, targetSize, quality, isLocalStorage, localFile, explicitTimeUs, strategy, framePosition)
            PerfLog.end("thumb.vid.sw_codec", swStart)
            if (swResult != null) return swResult.copy(pathTag = "playback_sw")
            val ffResult = extractVideoFrameFfmpeg(fileName, volId, targetSize, quality, isLocalStorage, localFile, explicitTimeUs, strategy, framePosition)
            if (ffResult != null) return ffResult.copy(pathTag = "playback_ff")
            VeLog.d(TAG) { "Software extraction unavailable or failed while playing (len=${fileName.length})" }
            return null
        }

        var triedSwFirst = false
        var swMs = 0L
        val swTrace = SwTrace()
        if (fileName.endsWith(".webm", ignoreCase = true)) {
            triedSwFirst = true
            val swT0 = System.nanoTime()
            val swStart = PerfLog.begin()
            val swResult = extractVideoFrameSoftware(fileName, volId, targetSize, quality, isLocalStorage, localFile, explicitTimeUs, strategy, framePosition, swTrace)
            PerfLog.end("thumb.vid.sw_codec", swStart)
            swMs = (System.nanoTime() - swT0) / 1_000_000L
            if (swResult != null) {
                return swResult.copy(pathTag = "webm_sw(${swTrace.summary()},total=${swMs}ms)")
            }
        }

        val retrTrace = RetrTrace()
        val firstLockStart = PerfLog.begin()
        val firstAttempt = runLockedRetrieverAttempt(
            lock = videoDecoderLock,
            // Wait up to 100ms for hardware decoder lock before falling back to
            // CPU software decoding, preventing catastrophic lock contention and 680ms SW decodes.
            blockForLock = triedSwFirst,
            onLockAcquired = { PerfLog.end("thumb.vid.lock_wait", firstLockStart) },
            isPlaybackActive = { isPlaybackActive },
            isCodecResourceError = ::isCodecResourceError,
            extractRaw = {
                extractRetrieverRawFrame(
                    fileName, volId, targetSize, isLocalStorage, localFile, explicitTimeUs, strategy, framePosition, retrTrace,
                )
            },
            extractFallback = { extractFrameFallback(fileName, volId, quality, isLocalStorage, localFile) },
            onCodecError = { e ->
                VeLog.w(TAG) { "Primary frame extraction hit codec resource limit, retrying at ${FALLBACK_TARGET_SIZE}p: ${e.message}" }
            },
            onError = { e ->
                VeLog.w(TAG) { "Native retriever failed (len=${fileName.length}): ${e.message}" }
            },
        )
        var lockWaitMs: Long
        var retrMs: Long
        var retrReason: String
        var stopAfterSw: Boolean
        when (firstAttempt) {
            is RetrieverAttemptResult.Frame -> {
                // Compress outside videoDecoderLock so the next video can acquire the HW decoder immediately.
                return compressFrame(
                    firstAttempt.frame.bitmap,
                    targetSize,
                    quality,
                    overrideSourceWidth = if (firstAttempt.frame.srcWidth > 0) firstAttempt.frame.srcWidth else null,
                    overrideSourceHeight = if (firstAttempt.frame.srcHeight > 0) firstAttempt.frame.srcHeight else null,
                ).copy(pathTag = "retr(lock=${firstAttempt.lockWaitMs}ms,retr=${firstAttempt.retrMs}ms,${retrTrace.summary()})")
            }
            is RetrieverAttemptResult.Fallback -> {
                return firstAttempt.result.copy(
                    pathTag = "fallback(lock=${firstAttempt.lockWaitMs}ms,retr=${firstAttempt.retrMs}ms,${retrTrace.summary()})",
                )
            }
            is RetrieverAttemptResult.Missed -> {
                lockWaitMs = firstAttempt.lockWaitMs
                retrMs = firstAttempt.retrMs
                retrReason = firstAttempt.reason
                stopAfterSw = firstAttempt.stopAfterSw
            }
        }

        // Software MediaCodec path (c2.android.* / OMX.google.*): handles 4K VP9/AV1
        // and busy HW lock overflow in parallel across CPU cores without blocking on videoDecoderLock.
        if (!triedSwFirst) {
            val swT0 = System.nanoTime()
            val swStart = PerfLog.begin()
            val swResult = extractVideoFrameSoftware(fileName, volId, targetSize, quality, isLocalStorage, localFile, explicitTimeUs, strategy, framePosition, swTrace)
            PerfLog.end("thumb.vid.sw_codec", swStart)
            swMs = (System.nanoTime() - swT0) / 1_000_000L
            if (swResult != null) {
                return swResult.copy(pathTag = "retr_$retrReason->sw(lock=${lockWaitMs}ms,retr=${retrMs}ms,${retrTrace.summary()},${swTrace.summary()},sw=${swMs}ms)")
            }
        }

        if (stopAfterSw || isPlaybackActive) {
            return null
        }

        if (retrReason == "lock_busy") {
            val retryLockStart = PerfLog.begin()
            val retryAttempt = runLockedRetrieverAttempt(
                lock = videoDecoderLock,
                blockForLock = true,
                onLockAcquired = { PerfLog.end("thumb.vid.lock_wait", retryLockStart) },
                isPlaybackActive = { isPlaybackActive },
                isCodecResourceError = ::isCodecResourceError,
                extractRaw = {
                    extractRetrieverRawFrame(
                        fileName, volId, targetSize, isLocalStorage, localFile, explicitTimeUs, strategy, framePosition, retrTrace,
                    )
                },
                extractFallback = { extractFrameFallback(fileName, volId, quality, isLocalStorage, localFile) },
            )
            when (retryAttempt) {
                is RetrieverAttemptResult.Frame -> {
                    val totalLockMs = lockWaitMs + retryAttempt.lockWaitMs
                    return compressFrame(
                        retryAttempt.frame.bitmap,
                        targetSize,
                        quality,
                        overrideSourceWidth = if (retryAttempt.frame.srcWidth > 0) retryAttempt.frame.srcWidth else null,
                        overrideSourceHeight = if (retryAttempt.frame.srcHeight > 0) retryAttempt.frame.srcHeight else null,
                    ).copy(pathTag = "sw_null->retr(lock=${totalLockMs}ms,retr=${retryAttempt.retrMs}ms,${retrTrace.summary()},sw=${swMs}ms)")
                }
                is RetrieverAttemptResult.Fallback -> {
                    val totalLockMs = lockWaitMs + retryAttempt.lockWaitMs
                    return retryAttempt.result.copy(
                        pathTag = "fallback(lock=${totalLockMs}ms,retr=${retryAttempt.retrMs}ms,${retrTrace.summary()})",
                    )
                }
                is RetrieverAttemptResult.Missed -> {
                    lockWaitMs += retryAttempt.lockWaitMs
                    retrMs = retryAttempt.retrMs
                    retrReason = retryAttempt.reason
                    if (retryAttempt.stopAfterSw || isPlaybackActive) {
                        return null
                    }
                }
            }
        }

        // Software FFmpeg demux + decode (no HW decoder lock): handles MPEG-PS,
        // ASF/WMV2, and zero-length AVI streams that MediaMetadataRetriever/MediaExtractor reject.
        val ffT0 = System.nanoTime()
        val ffResult = extractVideoFrameFfmpeg(fileName, volId, targetSize, quality, isLocalStorage, localFile, explicitTimeUs, strategy, framePosition)
        if (ffResult != null) {
            val ffMs = (System.nanoTime() - ffT0) / 1_000_000L
            return ffResult.copy(pathTag = "retr_$retrReason->ff(lock=${lockWaitMs}ms,retr=${retrMs}ms,sw=${swMs}ms,ff=${ffMs}ms)")
        }

        // Final fallback: ExoPlayer (for containers MediaMetadataRetriever/MediaExtractor don't demux).
        val exoLockStart = PerfLog.begin()
        videoDecoderLock.lock()
        PerfLog.end("thumb.vid.lock_wait", exoLockStart)
        return try {
            if (isPlaybackActive) {
                null
            } else {
                val exoStart = PerfLog.begin()
                val exoResult = extractVideoFrameExoPlayer(fileName, volId, targetSize, quality, isLocalStorage, localFile, explicitTimeUs, strategy, framePosition)
                PerfLog.end("thumb.vid.exoplayer", exoStart)
                exoResult?.copy(pathTag = "retr_$retrReason->exo(lock=${lockWaitMs}ms,retr=${retrMs}ms,sw=${swMs}ms)")
            }
        } finally {
            videoDecoderLock.unlock()
        }
    }

  private class RetrTrace {
        var dsMs: Long = 0L
        var c1Ms: Long = 0L
        var c2Ms: Long = 0L
        var c3Ms: Long = 0L
        var hit: String = "none"
        fun summary(): String = "ds=${dsMs}ms,c1=${c1Ms}ms,c2=${c2Ms}ms,c3=${c3Ms}ms,hit=$hit"
    }

    private class SwTrace {
        var dsMs: Long = 0L
        var cfgMs: Long = 0L
        var decMs: Long = 0L
        var blankMs: Long = 0L
        var rotMs: Long = 0L
        fun summary(): String = "ds=${dsMs}ms,cfg=${cfgMs}ms,dec=${decMs}ms,blk=${blankMs}ms,rot=${rotMs}ms"
    }

    /** Runs [MediaMetadataRetriever] while the caller holds [videoDecoderLock]. */
    private fun extractRetrieverRawFrame(
        fileName: String,
        volId: Int,
        targetSize: Int,
        isLocalStorage: Boolean = false,
        localFile: java.io.File? = null,
        explicitTimeUs: Long? = null,
        strategy: String = "hybrid",
        framePosition: Double = 0.12,
        trace: RetrTrace? = null,
    ): RawVideoFrame? {
        var retriever: MediaMetadataRetriever? = null
        try {
            retriever = MediaMetadataRetriever()
            val dsT0 = System.nanoTime()
            if (isLocalStorage && localFile != null) {
                retriever.setDataSource(localFile.absolutePath)
            } else {
                val dataSource = ContainerMediaDataSource(fileName, volId)
                retriever.setDataSource(dataSource)
            }
            trace?.dsMs = (System.nanoTime() - dsT0) / 1_000_000L

            val durationMs = retriever
                .extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)
                ?.toLongOrNull() ?: 10_000L
            val durationUs = durationMs * 1000L
            val timeUs = explicitTimeUs ?: when (strategy) {
                "firstFrame", "hybrid" -> 0L
                "frameAtPercentage" -> (durationUs * framePosition.coerceIn(0.05, 0.90)).toLong()
                else -> 0L
            }

            val metaW = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH)?.toIntOrNull()
            val metaH = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT)?.toIntOrNull()
            val rot = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_ROTATION)?.toIntOrNull() ?: 0

            val srcWidth = if (rot == 90 || rot == 270) metaH ?: 0 else metaW ?: 0
            val srcHeight = if (rot == 90 || rot == 270) metaW ?: 0 else metaH ?: 0

              val retrStart = PerfLog.begin()
            var frame = tryExtractFrame(retriever, timeUs, targetSize, trace)
            PerfLog.end("thumb.vid.retriever", retrStart)

            // Only retry alternate timestamps when the retriever decoded a real
            // (but blank) frame; if it returned null, let software/ExoPlayer handle it
            // instead of burning 9 more failing retriever calls.
            if (frame != null && explicitTimeUs == null && strategy == "hybrid" &&
                VideoThumbnailCoordinator.isLikelyBlankFrame(frame)
            ) {
                val blankStart = PerfLog.begin()
                val alternate = tryAlternateFrameIfBlank(retriever, durationMs, targetSize, framePosition)
                PerfLog.end("thumb.vid.blank_retry", blankStart)
                if (alternate != null) {
                    frame.recycle()
                    frame = alternate
                }
            }
            return frame?.let { RawVideoFrame(it, srcWidth, srcHeight) }
        } finally {
            runCatching { retriever?.release() }
        }
    }

    /**
     * Attempts frame extraction at [FALLBACK_TARGET_SIZE] with a fresh
     * [MediaMetadataRetriever]. Returns null on any failure — the caller
     * will surface the appropriate error to Flutter.
     */
    private fun extractFrameFallback(
        fileName: String,
        volId: Int,
        quality: Int,
        isLocalStorage: Boolean = false,
        localFile: java.io.File? = null,
    ): VideoFrameResult? {
        var fallbackRetriever: MediaMetadataRetriever? = null
        try {
            fallbackRetriever = MediaMetadataRetriever()
            if (isLocalStorage && localFile != null) {
                fallbackRetriever.setDataSource(localFile.absolutePath)
            } else {
                val dataSource = ContainerMediaDataSource(fileName, volId)
                fallbackRetriever.setDataSource(dataSource)
            }

            val durationMs = fallbackRetriever
                .extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)
                ?.toLongOrNull() ?: 10_000L
            val durationUs = durationMs * 1000L
            val timeUs = VideoThumbnailCoordinator.getInitialThumbnailTimeUs(durationUs)

            var frame = tryExtractFrame(fallbackRetriever, timeUs, FALLBACK_TARGET_SIZE)
            if (frame != null && VideoThumbnailCoordinator.isLikelyBlankFrame(frame)) {
                val alternate = tryAlternateFrameIfBlank(fallbackRetriever, durationMs, FALLBACK_TARGET_SIZE)
                if (alternate != null) {
                    frame.recycle()
                    frame = alternate
                }
            }
            if (frame != null) {
                return compressFrame(frame, FALLBACK_TARGET_SIZE, quality)
            }
            return null
        } catch (e2: Exception) {
            VeLog.e(TAG) { "Fallback frame extraction also failed: ${e2.message}" }
            return null
        } finally {
            runCatching { fallbackRetriever?.release() }
        }
    }

   /** Attempts [getScaledFrameAtTime] with [OPTION_PREVIOUS_SYNC] and RGB_565 for speed. */
    private fun tryExtractFrame(
        retriever: MediaMetadataRetriever,
        timeUs: Long,
        size: Int,
        trace: RetrTrace? = null,
    ): Bitmap? {
        val option = MediaMetadataRetriever.OPTION_PREVIOUS_SYNC
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val params = MediaMetadataRetriever.BitmapParams().apply {
                preferredConfig = Bitmap.Config.RGB_565
            }
           val t1 = System.nanoTime()
            var threw = false
            val f1 = try {
                retriever.getScaledFrameAtTime(timeUs, option, size, size, params)
            } catch (_: Throwable) {
                threw = true
                null
            }
            if (trace != null && trace.hit == "none") trace.c1Ms = (System.nanoTime() - t1) / 1_000_000L
            if (f1 != null) {
                if (trace != null && trace.hit == "none") trace.hit = "c1"
                return f1
            }
            if (!threw) {
                if (trace != null && trace.hit == "none") trace.hit = "null"
                return null
            }

            val t3 = System.nanoTime()
            val f3 = runCatching { retriever.getFrameAtTime(timeUs, option) }.getOrNull()
            if (trace != null && trace.hit == "none") {
                trace.c3Ms = (System.nanoTime() - t3) / 1_000_000L
                trace.hit = if (f3 != null) "c3" else "null"
            }
            f3
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            runCatching {
                retriever.getScaledFrameAtTime(
                    timeUs,
                    option,
                    size,
                    size,
                )
            }.getOrNull()
                ?: retriever.getFrameAtTime(timeUs, option)
        } else {
            retriever.getFrameAtTime(timeUs, option)
        }
    }

    /**
     * Called when the frame at the primary timestamp looked blank (see
     * [VideoThumbnailCoordinator.isLikelyBlankFrame]) -- retries at a
     * couple of later points in the video (
     * [VideoThumbnailCoordinator.BLANK_FRAME_RETRY_FRACTIONS]), stopping
     * at the first one that doesn't also look blank. Reuses [retriever]
     * rather than opening a new one, but each retry is still a real
     * seek+decode -- same cost as the primary attempt on a slow
     * cloud-backed volume -- which is why the fraction list stays short.
     *
     * Returns null (caller keeps its original blank frame -- still a
     * valid thumbnail, just not a great one) if every retry also looks
     * blank, fails to decode, or the video is too short to have a
     * meaningfully later point.
     */
    private fun tryAlternateFrameIfBlank(
        retriever: MediaMetadataRetriever,
        durationMs: Long,
        targetSize: Int,
        preferredPosition: Double = 0.12,
    ): Bitmap? {
        val durationUs = durationMs * 1000L
        if (durationUs <= 0L) return null
        val fractions = (listOf(preferredPosition.coerceIn(0.05, 0.90)) + VideoThumbnailCoordinator.BLANK_FRAME_RETRY_FRACTIONS.toList()).distinct()
        for (fraction in fractions) {
            val candidateUs = (durationUs * fraction).toLong()
            if (candidateUs <= 0L) continue
            val candidate = runCatching { tryExtractFrame(retriever, candidateUs, targetSize) }.getOrNull()
                ?: continue
            if (!VideoThumbnailCoordinator.isLikelyBlankFrame(candidate)) {
                VeLog.d(TAG) { "Blank frame at time 0 replaced with frame at ${(fraction * 100).toInt()}% of duration" }
                return candidate
            }
            candidate.recycle()
        }
        return null
    }

    /** Scales the frame, compresses to JPEG, recycles bitmaps, returns result. */
    private fun compressFrame(
        frame: Bitmap,
        targetSize: Int,
        quality: Int,
        overrideSourceWidth: Int? = null,
        overrideSourceHeight: Int? = null,
    ): VideoFrameResult {
        val sourceWidth = overrideSourceWidth ?: frame.width
        val sourceHeight = overrideSourceHeight ?: frame.height
        val scaledFrame = scaledToFit(frame, targetSize)
        val stream = ByteArrayOutputStream(32768)
        scaledFrame.compress(Bitmap.CompressFormat.JPEG, quality.coerceIn(1, 100), stream)
        val bytes = stream.toByteArray()
        if (scaledFrame != frame) scaledFrame.recycle()
        frame.recycle()
        return VideoFrameResult(bytes, sourceWidth, sourceHeight)
    }

    /** Shared body for [handleGetVideoThumbnail] and
     *  [handleGetVideoThumbnailWithSize] (TD-15) — arg parsing, volume
     *  resolution, the OS-version gate, frame extraction, and error
     *  dispatch were previously copy-pasted between the two handlers with
     *  only the success payload differing. That's now the one thing left
     *  to each of them, via [onFrame]. No behavior change versus the
     *  previous two independent copies. */
    private fun runVideoThumbnail(
        call: MethodCall,
        result: MethodChannel.Result,
        onFrame: (VideoFrameResult) -> Any,
    ) {
        val uriString = call.argument<String>("filePath")
        val fileName  = call.argument<String>("fileName")
        val targetSize = call.argument<Int>("targetSize") ?: 180
        val isLocalStorage = call.argument<Boolean>("isLocalStorage") ?: false
        val strategy = call.argument<String>("strategy") ?: "hybrid"
        val framePosition = call.argument<Number>("framePosition")?.toDouble() ?: 0.12
        val explicitTimeUs = call.argument<Number>("timeUs")?.toLong()

        if (uriString == null || fileName == null) {
            result.invalidArgs("filePath and fileName required")
            return
        }

        val enqueuedAt = PerfLog.begin()
        videoExecutor.execute {
            PerfLog.end("thumb.vid.queue_wait", enqueuedAt)
            try {
                // Guarded on isLocalStorage, not just the URI scheme: for a
                // mounted vault container, `filePath`/uriString is the
                // *container's own* URI (used below only to look up which
                // mounted volume this is, via ContainerSessionRegistry) --
                // and that's a genuine content:// URI whenever the
                // container file itself lives on SAF-accessible external
                // storage, which is the common case, not an edge case.
                // Without this guard, every video request for such a vault
                // took this branch and asked SafStorageManager to resolve
                // `fileName` as a SAF-relative child of the *container's*
                // document -- nonsensical, since the container is one
                // opaque encrypted file, not a folder containing the
                // video as a sibling -- so it always failed with
                // FRAME_FAILED. This only short-circuits here for genuine
                // raw-SAF local-storage browsing, where uriString truly is
                // the folder root fileName lives under.
                if (isLocalStorage && uriString.startsWith("content://")) {
                    val thumb = activity.safStorageManager.getThumbnail(
                        Uri.parse(uriString),
                        fileName,
                        targetSize,
                        call.argument<Int>("quality") ?: 60,
                        isVideo = true,
                        strategy = strategy,
                        framePosition = framePosition,
                        explicitTimeUs = explicitTimeUs,
                    )
                    if (thumb != null) {
                        val bytes = thumb["bytes"] as ByteArray
                        val w = thumb["width"] as Int
                        val h = thumb["height"] as Int
                        result.successOnUi(activity, onFrame(VideoFrameResult(bytes, w, h)))
                    } else {
                        result.errorOnUi(activity, "FRAME_FAILED", "Failed to extract SAF video frame", null)
                    }
                    return@execute
                }

                var volId = -1
                var localFile: java.io.File? = null
                if (isLocalStorage) {
                    val file = if (fileName.startsWith("/")) java.io.File(fileName) else java.io.File(uriString, fileName)
                    if (!file.exists()) {
                        result.errorOnUi(activity, "NOT_FOUND", "Local file not found", null)
                        return@execute
                    }
                    localFile = file
                } else {
                    volId = ContainerSessionRegistry.getVolumeIdByUri(uriString)
                        ?: run {
                            result.errorOnUi(activity, "NOT_MOUNTED", "Container not mounted", null)
                            return@execute
                        }
                }

                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) {
                    result.errorOnUi(activity, "UNSUPPORTED_OS", "Requires Android 6.0+", null)
                    return@execute
                }

                 val quality = call.argument<Int>("quality") ?: 60
                val runStart = PerfLog.begin()
                val frameResult = extractVideoFrame(fileName, volId, targetSize, quality, isLocalStorage, localFile, explicitTimeUs, strategy, framePosition)
                PerfLog.end("thumb.vid.run", runStart)
                if (runStart != 0L) {
                    val elapsedMs = (System.nanoTime() - runStart) / 1_000_000L
                    if (elapsedMs >= 500L || frameResult == null) {
                        val ext = fileName.substringAfterLast('.', "").lowercase()
                        VeLog.i("VE_PERF") {
                            "[native] SLOW thumb.vid ext=$ext ok=${frameResult != null} path=${frameResult?.pathTag ?: "fail"} size=${frameResult?.sourceWidth ?: 0}x${frameResult?.sourceHeight ?: 0} ${elapsedMs}ms"
                        }
                    }
                }

                if (frameResult != null) {
                    result.successOnUi(activity, onFrame(frameResult))
                } else {
                    result.errorOnUi(activity, "FRAME_FAILED", "Failed to extract frame", null)
                }
            } catch (e: Exception) {
                nativeOps.failOnUi(e, result)
            }
        }
    }

    fun handleGetVideoThumbnail(call: MethodCall, result: MethodChannel.Result) {
        runVideoThumbnail(call, result) { frame -> frame.bytes }
    }

    /** Same extraction as [handleGetVideoThumbnail] (see [runVideoThumbnail]);
     *  the only difference is the result shape:
     *  `{"bytes": ByteArray, "width": Int, "height": Int}` using the
     *  *extracted frame's* pre-scale dimensions (there's no separate
     *  bounds-only pass for video the way there is for images — the decoded
     *  frame's own width/height, read before scaledToFit touches it, is the
     *  true source aspect ratio).
     *
     *  A second method rather than changing [handleGetVideoThumbnail]'s
     *  return type, for the same reason as [handleGetImageThumbnailWithSize]
     *  — existing byte-only callers stay untouched. */
    fun handleGetVideoThumbnailWithSize(call: MethodCall, result: MethodChannel.Result) {
        runVideoThumbnail(call, result) { frame ->
            mapOf(
                "bytes" to frame.bytes,
                "width" to frame.sourceWidth,
                "height" to frame.sourceHeight,
            )
        }
    }

    /**
     * Runs one decode attempt with an already-configured, already-started
     * software [codec]/[extractor] pair, seeking to [seekTimeUs] first.
     *
     * Callable more than once against the same open codec+extractor --
     * each call does its own `extractor.seekTo` and `codec.flush()`
     * first, so [extractVideoFrameSoftware] can retry at a different
     * point in the video (see [VideoThumbnailCoordinator.isLikelyBlankFrame])
     * without paying to reopen either. `codec.flush()` is the documented
     * way to discard in-flight buffers and return a running codec to its
     * post-`start()` state, so this is safe to call repeatedly.
     */
    // decodeSoftwareFrameAt and yuv420ToBitmap now live on
    // [VideoThumbnailCoordinator], shared with NativePlayerManager's
    // scrub-preview session (each used to have -- or would otherwise have
    // needed -- its own copy of this drain loop). Small forwarders are
    // kept below so every existing call site in this file is unchanged.
    private fun decodeSoftwareFrameAt(
        extractor: MediaExtractor,
        codec: MediaCodec,
        seekTimeUs: Long,
        targetSize: Int = 0,
    ): Bitmap? = VideoThumbnailCoordinator.decodeSoftwareFrameAt(
        extractor, codec, seekTimeUs, targetSize,
    )

    /**
     * Attempts frame extraction using an explicit Software-Only [MediaCodec]
     * decoder (`c2.android.*` or `OMX.google.*`), or nextlib's FFmpeg HEVC
     * decoder for HEVC-based Dolby Vision tracks (never a hardware decoder).
     */
     private fun extractVideoFrameSoftware(
        fileName: String,
        volId: Int,
        targetSize: Int,
        quality: Int,
        isLocalStorage: Boolean = false,
        localFile: java.io.File? = null,
        explicitTimeUs: Long? = null,
        strategy: String = "hybrid",
        framePosition: Double = 0.12,
        trace: SwTrace? = null,
    ): VideoFrameResult? {
        var extractor: MediaExtractor? = null
        var codec: MediaCodec? = null
        try {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return null
            val swDsT0 = System.nanoTime()
            val swDsStart = PerfLog.begin()
            extractor = MediaExtractor()
            if (isLocalStorage && localFile != null) {
                extractor.setDataSource(localFile.absolutePath)
            } else {
                val dataSource = ContainerMediaDataSource(fileName, volId)
                extractor.setDataSource(dataSource)
            }
            PerfLog.end("thumb.vid.sw_ds", swDsStart)
            trace?.dsMs = (System.nanoTime() - swDsT0) / 1_000_000L

            var videoTrackIndex = -1
            var format: MediaFormat? = null
            var mimeType: String? = null

            for (i in 0 until extractor.trackCount) {
                val trackFormat = extractor.getTrackFormat(i)
                val mime = trackFormat.getString(MediaFormat.KEY_MIME) ?: continue
                if (mime.startsWith("video/")) {
                    videoTrackIndex = i
                    format = trackFormat
                    mimeType = mime
                    break
                }
            }

            if (videoTrackIndex < 0 || format == null || mimeType == null) {
                return null
            }

            // HEVC-based Dolby Vision (profile 4/5/7/8) decodes via FFmpeg so
            // folder thumbnails never take a hardware 10-bit HEVC decoder.
            if (DolbyVisionFrames.isHevcDolbyVision(format)) {
                extractor.release()
                extractor = null
                val doviResult = VideoThumbnailCoordinator.extractDolbyVisionThumbnail(
                    targetSize = targetSize,
                    explicitTimeUs = explicitTimeUs,
                    strategy = strategy,
                    framePosition = framePosition,
                ) { ext ->
                    if (isLocalStorage && localFile != null) {
                        ext.setDataSource(localFile.absolutePath)
                    } else {
                        ext.setDataSource(ContainerMediaDataSource(fileName, volId))
                    }
                }
                return (doviResult as? VideoThumbnailCoordinator.DolbyVisionThumbnailResult.Decoded)?.let {
                    compressFrame(
                        it.bitmap,
                        targetSize,
                        quality,
                        overrideSourceWidth = it.sourceWidth,
                        overrideSourceHeight = it.sourceHeight,
                    )
                }
            }

            val swCodecName = findSoftwareDecoderName(mimeType) ?: return null
            VeLog.d(TAG) { "Using software video decoder '$swCodecName' for thumbnail (len=${fileName.length})" }

            extractor.selectTrack(videoTrackIndex)

            val durationUs = if (format.containsKey(MediaFormat.KEY_DURATION)) {
                format.getLong(MediaFormat.KEY_DURATION)
            } else 10_000_000L
            val rotation = if (format.containsKey(MediaFormat.KEY_ROTATION)) {
                format.getInteger(MediaFormat.KEY_ROTATION)
            } else 0
            val fmtW = if (format.containsKey(MediaFormat.KEY_WIDTH)) format.getInteger(MediaFormat.KEY_WIDTH) else 0
            val fmtH = if (format.containsKey(MediaFormat.KEY_HEIGHT)) format.getInteger(MediaFormat.KEY_HEIGHT) else 0
            val srcWidth = if (rotation == 90 || rotation == 270) fmtH else fmtW
            val srcHeight = if (rotation == 90 || rotation == 270) fmtW else fmtH

            val swCfgT0 = System.nanoTime()
            val swCfgStart = PerfLog.begin()
            codec = MediaCodec.createByCodecName(swCodecName)
            codec.configure(format, null, null, 0)
            codec.start()
            PerfLog.end("thumb.vid.sw_cfg", swCfgStart)
            trace?.cfgMs = (System.nanoTime() - swCfgT0) / 1_000_000L

            val ext = extractor
            val dec = codec

            val seekTimeUs = explicitTimeUs ?: when (strategy) {
                "firstFrame", "hybrid" -> 0L
                "frameAtPercentage" -> (durationUs * framePosition.coerceIn(0.05, 0.90)).toLong()
                else -> 0L
            }
            val swDecT0 = System.nanoTime()
            val swDecStart = PerfLog.begin()
            var outputFrame = decodeSoftwareFrameAt(ext, dec, seekTimeUs, targetSize)
            PerfLog.end("thumb.vid.sw_dec", swDecStart)
            trace?.decMs = (System.nanoTime() - swDecT0) / 1_000_000L
            if (strategy == "hybrid" && explicitTimeUs == null &&
                (outputFrame == null || VideoThumbnailCoordinator.isLikelyBlankFrame(outputFrame))
            ) {
                val swBlankT0 = System.nanoTime()
                val swBlankStart = PerfLog.begin()
                val fractions = (listOf(framePosition.coerceIn(0.05, 0.90)) + VideoThumbnailCoordinator.BLANK_FRAME_RETRY_FRACTIONS.toList()).distinct()
                for (fraction in fractions) {
                    val candidateUs = (durationUs * fraction).toLong()
                    if (candidateUs <= seekTimeUs) continue
                    val candidate = runCatching {
                        decodeSoftwareFrameAt(ext, dec, candidateUs, targetSize)
                    }.getOrNull()
                        ?: continue
                    if (!VideoThumbnailCoordinator.isLikelyBlankFrame(candidate)) {
                        outputFrame?.recycle()
                        outputFrame = candidate
                        break
                    }
                    candidate.recycle()
                }
                PerfLog.end("thumb.vid.sw_blank_retry", swBlankStart)
                trace?.blankMs = (System.nanoTime() - swBlankT0) / 1_000_000L
            }

            if (outputFrame != null) {
                val swRotT0 = System.nanoTime()
                val res = compressFrame(
                    rotatedUpright(outputFrame, rotation),
                    targetSize,
                    quality,
                    overrideSourceWidth = if (srcWidth > 0) srcWidth else null,
                    overrideSourceHeight = if (srcHeight > 0) srcHeight else null,
                )
                trace?.rotMs = (System.nanoTime() - swRotT0) / 1_000_000L
                return res
            }   
            return null
        } catch (e: Exception) {
            VeLog.w(TAG) { "Software MediaCodec extraction failed (len=${fileName.length}): ${e.message}" }
            return null
        } finally {
            runCatching {
                codec?.stop()
                codec?.release()
            }
            runCatching { extractor?.release() }
        }
    }

    /** Pure-software FFmpeg demux + decode thumbnail fallback (no HW decoder lock). */
    private fun extractVideoFrameFfmpeg(
        fileName: String,
        volId: Int,
        targetSize: Int,
        quality: Int,
        isLocalStorage: Boolean = false,
        localFile: java.io.File? = null,
        explicitTimeUs: Long? = null,
        strategy: String = "hybrid",
        framePosition: Double = 0.12,
    ): VideoFrameResult? {
        val dataSource: DataSource
        val uri: Uri
        if (isLocalStorage && localFile != null) {
            dataSource = DefaultDataSource.Factory(activity).createDataSource()
            uri = Uri.fromFile(localFile)
        } else {
            dataSource = VaultMedia3DataSource(volId, fileName)
            uri = Uri.parse("vault://$volId/$fileName")
        }
        val frame = FfmpegStillFrameExtractor.extractThumbnail(
            dataSource = dataSource,
            uri = uri,
            targetSize = targetSize,
            strategy = strategy,
            framePosition = framePosition,
            explicitTimeUs = explicitTimeUs,
        ) ?: return null
        return compressFrame(
            frame.bitmap,
            targetSize,
            quality,
            overrideSourceWidth = frame.sourceWidth,
            overrideSourceHeight = frame.sourceHeight,
        )
    }

    /** [src] turned by [degrees] clockwise (0/90/180/270), recycling [src]
     *  when a rotated copy is made. A multiple of 360 returns [src] as is. */
    private fun rotatedUpright(src: Bitmap, degrees: Int): Bitmap {
        val d = ((degrees % 360) + 360) % 360
        if (d == 0) return src
        val matrix = Matrix().apply { postRotate(d.toFloat()) }
        val rotated = Bitmap.createBitmap(src, 0, 0, src.width, src.height, matrix, true)
        if (rotated != src) src.recycle()
        return rotated
    }

    private fun findSoftwareDecoderName(mimeType: String): String? =
        VideoThumbnailCoordinator.findSoftwareDecoderName(mimeType)

    // scaledToFit and isCodecResourceError live on [VideoThumbnailCoordinator], shared with the SAF
    // thumbnail pipeline in ContainerDocumentsProvider (each used to have its own copy). Small
    // forwarders keep the call sites in this class unchanged.
    private fun scaledToFit(src: Bitmap, maxEdge: Int): Bitmap =
        VideoThumbnailCoordinator.scaledToFit(src, maxEdge)

    private fun isCodecResourceError(e: Throwable): Boolean =
        VideoThumbnailCoordinator.isCodecResourceError(e)
}

internal sealed interface RetrieverAttemptResult<out F, out R> {
    data class Frame<F>(val frame: F, val lockWaitMs: Long, val retrMs: Long) : RetrieverAttemptResult<F, Nothing>
    data class Fallback<R>(val result: R, val lockWaitMs: Long, val retrMs: Long) : RetrieverAttemptResult<Nothing, R>
    data class Missed(
        val reason: String,
        val lockWaitMs: Long,
        val retrMs: Long,
        val stopAfterSw: Boolean,
    ) : RetrieverAttemptResult<Nothing, Nothing>
}

internal fun <F, R> runLockedRetrieverAttempt(
    lock: ReentrantLock,
    blockForLock: Boolean,
    tryLockTimeoutMs: Long = 100L,
    onLockAcquired: () -> Unit = {},
    isPlaybackActive: () -> Boolean,
    isCodecResourceError: (Throwable) -> Boolean,
    extractRaw: () -> F?,
    extractFallback: () -> R?,
    onCodecError: (Exception) -> Unit = {},
    onError: (Exception) -> Unit = {},
): RetrieverAttemptResult<F, R> {
    val lockT0 = System.nanoTime()
    val gotLock = if (blockForLock) {
        lock.lock()
        true
    } else {
        try {
            lock.tryLock(tryLockTimeoutMs, TimeUnit.MILLISECONDS)
        } catch (_: InterruptedException) {
            false
        }
    }
    onLockAcquired()
    val lockWaitMs = (System.nanoTime() - lockT0) / 1_000_000L
    if (!gotLock) {
        return RetrieverAttemptResult.Missed("lock_busy", lockWaitMs, 0L, stopAfterSw = false)
    }
    return try {
        if (isPlaybackActive()) {
            RetrieverAttemptResult.Missed("playback", lockWaitMs, 0L, stopAfterSw = true)
        } else {
            val retrT0 = System.nanoTime()
            try {
                val raw = extractRaw()
                val retrMs = (System.nanoTime() - retrT0) / 1_000_000L
                if (raw != null) {
                    RetrieverAttemptResult.Frame(raw, lockWaitMs, retrMs)
                } else {
                    RetrieverAttemptResult.Missed("null", lockWaitMs, retrMs, stopAfterSw = false)
                }
            } catch (e: Exception) {
                if (isCodecResourceError(e)) {
                    onCodecError(e)
                    val fallback = extractFallback()
                    val retrMs = (System.nanoTime() - retrT0) / 1_000_000L
                    if (fallback != null) {
                        RetrieverAttemptResult.Fallback(fallback, lockWaitMs, retrMs)
                    } else {
                        RetrieverAttemptResult.Missed("codec_err", lockWaitMs, retrMs, stopAfterSw = true)
                    }
                } else {
                    onError(e)
                    val retrMs = (System.nanoTime() - retrT0) / 1_000_000L
                    RetrieverAttemptResult.Missed("err:${e.javaClass.simpleName}", lockWaitMs, retrMs, stopAfterSw = false)
                }
            }
        }
    } finally {
        lock.unlock()
    }
}
