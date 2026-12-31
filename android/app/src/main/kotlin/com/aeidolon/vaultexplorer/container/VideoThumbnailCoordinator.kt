package com.aeidolon.vaultexplorer.container

import android.graphics.Bitmap
import android.media.MediaCodec
import android.media.MediaCodecList
import android.media.MediaExtractor
import android.media.MediaFormat
import android.os.Build
import android.os.Process
import java.util.concurrent.Executors
import java.util.concurrent.ThreadPoolExecutor
import java.util.concurrent.locks.ReentrantLock
import com.aeidolon.vaultexplorer.VeLog
import com.aeidolon.vaultexplorer.engine.dolbyvision.DolbyVisionFrames
import com.aeidolon.vaultexplorer.releaseIdleThreads
import io.github.anilbeesetti.nextlib.media3ext.ffdecoder.FfmpegStillDecoder

/**
 * Process-wide coordinator for hardware video-decoder access and thumbnail
 * work concurrency.
 *
 * Two independent thumbnail pipelines exist in this app, and both can be
 * active at the same moment:
 *  - the in-app pipeline ([com.aeidolon.vaultexplorer.handlers.VideoThumbnailHandlers],
 *    reached over the Flutter platform channel for content the app's own
 *    file browser is showing)
 *  - the SAF pipeline ([ContainerDocumentsProvider.openDocumentThumbnail],
 *    reached by other installed apps browsing a container/vault exposed
 *    through the system's document-provider integration)
 *
 * [ContainerDocumentsProvider] has no `android:process` override in the
 * manifest, so both pipelines run in this single process and can compete
 * for the same limited hardware video-decoder instances at once — e.g. the
 * user is watching a video in-app while a different app (Files, a gallery,
 * a share-sheet preview) pulls a thumbnail, via SAF, for a different video
 * in the same exposed folder. Before this object existed, each pipeline
 * allocated `MediaMetadataRetriever`/`MediaCodec` resources with zero
 * awareness of the other, which is exactly the contention the in-app
 * pipeline's own lock/flag were built to prevent — just never extended to
 * the SAF caller.
 *
 * This object is the shared choke point both pipelines now go through:
 *  - [videoDecoderLock] serialises hardware-decoder use between the two
 *    pipelines, the same way it previously only serialised within the
 *    in-app pipeline. This is a real, single physical resource, so it
 *    stays genuinely shared.
 *  - [isPlaybackActive] is the single flag both pipelines check before
 *    deciding whether to route to a software-only decoder. Also genuinely
 *    shared, for the same reason.
 *  - [imageExecutor]/[videoExecutor] (in-app) and [safImageExecutor]/
 *    [safVideoExecutor] (SAF) are now **separate** bounded pools, each
 *    replacing what used to be an unbounded raw `Thread` per request.
 *    They used to be the same pool objects shared by both pipelines --
 *    which meant the in-app pipeline's device-capability-sized,
 *    user-facing decode work could queue behind an external app's SAF
 *    thumbnail burst with no priority distinction at all, since a plain
 *    `ThreadPoolExecutor` is FIFO and has no concept of "this caller
 *    matters more." Splitting them means SAF traffic can no longer stall
 *    the app's own visible UI; the SAF pools are deliberately small and
 *    fixed rather than device-tier-sized, since they're servicing another
 *    app's background request, not this app's foreground screen.
 *  - [isCodecResourceError]/[findSoftwareDecoderName] are shared so both
 *    pipelines recognise decoder exhaustion and pick a software decoder
 *    the same way, rather than keeping their own copies that could drift.
 *  - [isLikelyBlankFrame]/[BLANK_FRAME_RETRY_FRACTIONS] are shared so both
 *    pipelines recognise a video's blank leading frame (solid
 *    black/white/other fixed color -- common at time 0: fade-ins, black
 *    leader, a title card/slate) the same way, and retry at the same
 *    later points in the video, rather than keeping their own copies that
 *    could drift or disagree on what "bad" looks like.
 */
object VideoThumbnailCoordinator {
    /** Hard ceiling for a single decoded image thumbnail bitmap. At 4 bytes
     *  per ARGB pixel this keeps one decode near 20 MiB, even when a small
     *  compressed image expands to hundreds of megapixels. The edge-based
     *  target alone is not enough for large, nearly-square source images. */
    private const val MAX_IMAGE_THUMBNAIL_DECODE_PIXELS = 5L * 1024L * 1024L

    private const val TAG = "VideoThumbCoordinator"

    /** Serialises hardware video-decoder access across both thumbnail
     *  pipelines (and ExoPlayer's own playback). Fair, so waiters are
     *  served FIFO and neither pipeline can starve the other under
     *  sustained load. */
    val videoDecoderLock = ReentrantLock(true)

    /** True while ExoPlayer is actively decoding in-app. Set/cleared from
     *  `VideoThumbnailHandlers.handleSetPlaybackActive` — the SAF pipeline only
     *  ever reads it, the same way it only ever reads [videoDecoderLock]
     *  (it never drives playback state itself). */
    @Volatile
    var isPlaybackActive: Boolean = false

    /** Bounded pool for image thumbnail decode work from the **in-app**
     *  pipeline only. Resized per device capability by
     *  `MainActivity.resizeExecutorPools()` — only the ownership of the
     *  pool moved here, not the sizing policy. */
    val imageExecutor: ThreadPoolExecutor =
        (Executors.newFixedThreadPool(3) as ThreadPoolExecutor).releaseIdleThreads()

     /** Bounded pool for video thumbnail decode work from the **in-app**
     *  pipeline only. Resized per device capability by
     *  `MainActivity.resizeExecutorPools()`. */
    val videoExecutor: ThreadPoolExecutor =
        (Executors.newFixedThreadPool(1) as ThreadPoolExecutor).releaseIdleThreads()

    /** Low-priority single-thread pool for background image dimension header
     *  probes (`probeImageDimensions`), keeping them off [imageExecutor] so
     *  visible thumbnails never wait behind a batch probe. */
    val probeExecutor: ThreadPoolExecutor = (Executors.newFixedThreadPool(1) { runnable ->
        Thread({
            Process.setThreadPriority(Process.THREAD_PRIORITY_BACKGROUND)
            runnable.run()
        }, "ve-img-probe").apply { isDaemon = true }
    } as ThreadPoolExecutor).releaseIdleThreads()

    /** Bounded pool for image thumbnail decode work from the **SAF**
     *  pipeline only (other installed apps browsing an exposed vault
     *  folder). Deliberately fixed and small rather than device-tier-sized
     *  or shared with [imageExecutor] -- this is background work for
     *  another app, not the user's own foreground screen, and it should
     *  never be able to make the in-app grid feel slow. */
    val safImageExecutor: ThreadPoolExecutor =
        (Executors.newFixedThreadPool(1) as ThreadPoolExecutor).releaseIdleThreads()

    /** Bounded pool for video thumbnail decode work from the **SAF**
     *  pipeline only. Same rationale as [safImageExecutor]; kept
     *  single-threaded since video frame extraction is the more
     *  decoder-contending case. */
    val safVideoExecutor: ThreadPoolExecutor =
        (Executors.newFixedThreadPool(1) as ThreadPoolExecutor).releaseIdleThreads()

    /** Single-thread pool dedicated to the playback-active "gate" probe
     *  in `VideoThumbnailHandlers.handleSetPlaybackActive` — deliberately its
     *  *own* pool, never [videoExecutor] or [safVideoExecutor].
     *
     *  Those two pools run the actual thumbnail decode work, which on a
     *  slow/cloud-backed SAF root can be blocked for tens of seconds
     *  inside `readAt()` (pulling+decrypting bytes from Drive/WebDAV/etc.
     *  over Binder) while still holding [videoDecoderLock]. If the gate
     *  probe were queued onto either of those pools, it would sit behind
     *  that in-flight I/O — on their single thread — regardless of any
     *  timeout placed *inside* the probe, since it wouldn't even start
     *  running until the thread freed up. Giving the probe its own
     *  thread means a [videoDecoderLock] wait-with-timeout is actually
     *  bounded in wall-clock time, which is the whole point: the user
     *  tapping a video to play it must never be held hostage by an
     *  unrelated (or even the same) file's slow cloud thumbnail pull. */
    val playbackGateExecutor: ThreadPoolExecutor =
        (Executors.newFixedThreadPool(1) as ThreadPoolExecutor).releaseIdleThreads()

    /** Returns true if [e] looks like a hardware video-decoder resource
     *  exhaustion error (OMX_ErrorInsufficientResources / NO_MEMORY). */
    fun isCodecResourceError(e: Throwable): Boolean {
        if (e is MediaCodec.CodecException) return true
        val msg = e.message?.lowercase() ?: return false
        return msg.contains("omx_errorinsufficientresources") ||
               msg.contains("no_memory") ||
               msg.contains("codec") ||
               msg.contains("0x80001000") // OMX_ErrorInsufficientResources hex
    }

    /**
     * Finds an explicit software-only decoder name for [mimeType]
     * (`c2.android.*` / `OMX.google.*`), so a caller can extract a frame
     * without allocating or contending for hardware decoder instances.
     *
     * REGULAR_CODECS (not ALL_CODECS): ALL_CODECS can surface
     * vendor/restricted codecs that aren't safely instantiable through
     * normal MediaCodec.createByCodecName calls, which defeats the point
     * of asking for a *reliable* software path.
     */
   private val swDecoderCache = java.util.concurrent.ConcurrentHashMap<String, String>()

    fun findSoftwareDecoderName(mimeType: String): String? {
        val key = mimeType.lowercase()
        swDecoderCache[key]?.let { return it.ifEmpty { null } }
        try {
            var found: String? = null
            val codecList = MediaCodecList(MediaCodecList.REGULAR_CODECS)
            for (info in codecList.codecInfos) {
                if (info.isEncoder) continue
                val types = info.supportedTypes
                var matches = false
                for (t in types) {
                    if (t.equals(mimeType, ignoreCase = true)) {
                        matches = true
                        break
                    }
                }
                if (!matches) continue
                val name = info.name
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q && info.isSoftwareOnly) {
                    found = name
                    break
                }
                if (name.startsWith("c2.android.", ignoreCase = true) ||
                    name.startsWith("OMX.google.", ignoreCase = true)) {
                    found = name
                    break
                }
            }
            swDecoderCache[key] = found ?: ""
            return found
        } catch (e: Exception) {
            VeLog.w(TAG) { "Error listing software decoders: ${e.message}" }
        }
        return null
    }

    /** Shared bounds-preserving inSampleSize calculation, used by both
     *  pipelines' bitmap decoders (previously two near-identical private
     *  copies — one per pipeline, with different parameter shapes).
     *  Guarantees the decoded bitmap is at least [reqWidth]x[reqHeight]
     *  (standard Android BitmapFactory sample-size pattern). */
    fun calculateInSampleSize(width: Int, height: Int, reqWidth: Int, reqHeight: Int): Int {
        var inSampleSize = 1
        if (height > reqHeight || width > reqWidth) {
            val halfHeight = height / 2
            val halfWidth = width / 2
            while (halfHeight / inSampleSize >= reqHeight &&
                   halfWidth / inSampleSize >= reqWidth) {
                inSampleSize *= 2
            }
        }
        return inSampleSize
    }

    /** Max-edge convenience overload for image thumbnails. Unlike the
     *  width/height overload above, this must downsample panoramas based on
     *  their long edge too; requiring both dimensions to exceed the target
     *  can otherwise decode a huge source bitmap before scaling it down. */
    fun calculateInSampleSize(width: Int, height: Int, targetSize: Int): Int {
        if (width <= 0 || height <= 0 || targetSize <= 0) return 1

        val sourceMaxEdge = maxOf(width, height)
        var inSampleSize = 1
        while (sourceMaxEdge / inSampleSize / 2 >= targetSize) {
            inSampleSize *= 2
        }

        // A long-edge bound still allows (for example) a 4096x4096 bitmap
        // for a 2048px preview. Bound pixel area as well so wide and square
        // high-resolution images cannot exhaust the app's native bitmap heap.
        fun sampledDimension(dimension: Int): Long =
            (dimension.toLong() + inSampleSize - 1L) / inSampleSize

        while (
            sampledDimension(width) * sampledDimension(height) >
                MAX_IMAGE_THUMBNAIL_DECODE_PIXELS &&
            inSampleSize <= (1 shl 29)
        ) {
            inSampleSize *= 2
        }
        return inSampleSize
    }

    /** Scales [src] down to fit within [maxEdge] on its longer side,
     *  preserving aspect ratio. Returns [src] unchanged if it already
     *  fits. Shared with [ContainerDocumentsProvider]'s video-thumbnail
     *  path, which previously had no scaling step of its own and relied
     *  entirely on the surface/decoder target size. */
    fun scaledToFit(src: Bitmap, maxEdge: Int): Bitmap {
        val w = src.width
        val h = src.height
        if (w <= maxEdge && h <= maxEdge) return src
        val scale = maxEdge.toFloat() / maxOf(w, h)
        val dstW = (w * scale).toInt().coerceAtLeast(1)
        val dstH = (h * scale).toInt().coerceAtLeast(1)
        return Bitmap.createScaledBitmap(src, dstW, dstH, true)
    }
/**
     * Fractions of a video's duration to try if the initial frame turns out
     * to be blank, a title card, or an intro slate.
     * Retrying at 25% and 45% bypasses extended opening themes and title sequences.
     */
    val BLANK_FRAME_RETRY_FRACTIONS: DoubleArray = doubleArrayOf(0.25, 0.45)

    /**
     * Calculates the best starting timestamp (in microseconds) for a thumbnail.
     * Seeking to 0L hits camera auto-exposure hunting, black fade-ins, or
     * distributor/studio bumpers. Aiming for ~10-12% (or 1.5s for shorter clips)
     * hits real content on the first seek.
     */
    fun getInitialThumbnailTimeUs(durationUs: Long): Long {
        if (durationUs <= 0L) return 1_500_000L // 1.5s default if duration is unknown
        val target = (durationUs * 0.12).toLong()
        val maxSafe = (durationUs * 0.5).toLong()
        return when {
            durationUs < 3_000_000L -> durationUs / 3               // Very short (<3s): 1/3 point
            target < 1_500_000L -> minOf(1_500_000L, maxSafe)       // Short clip: 1.5s
            else -> minOf(target, maxSafe)                           // Standard/long video: ~12%
        }
    }

    private const val BLANK_FRAME_LUMA_RANGE_THRESHOLD = 14
    private const val BLANK_FRAME_CHANNEL_RANGE_THRESHOLD = 18

    /**
     * Detects whether [bitmap] is an uninformative or "bad" thumbnail frame:
     * - Solid or flat colors (black leader, white screen, slate)
     * - Murky / underexposed frames (average luma < 18)
     * - Blown-out white frames (average luma > 240)
     * - Title cards & logo slates (e.g. 80%+ of sampled pixels are dark background)
     * - Low-contrast frames (standard deviation < 8.0)
     */
    fun isLikelyBlankFrame(bitmap: Bitmap): Boolean {
        return try {
            val width = bitmap.width
            val height = bitmap.height
            if (width <= 0 || height <= 0) return false

            val gridSize = 8
            val totalSamples = gridSize * gridSize
            var minLuma = 255; var maxLuma = 0
            var minR = 255; var maxR = 0
            var minG = 255; var maxG = 0
            var minB = 255; var maxB = 0

            var sumLuma = 0L
            var darkPixels = 0
            var brightPixels = 0
            val lumas = IntArray(totalSamples)
            var sampleIdx = 0

            for (row in 0 until gridSize) {
                for (col in 0 until gridSize) {
                    val x = (((col + 0.5) / gridSize) * width).toInt().coerceIn(0, width - 1)
                    val y = (((row + 0.5) / gridSize) * height).toInt().coerceIn(0, height - 1)
                    val pixel = bitmap.getPixel(x, y)
                    val r = (pixel shr 16) and 0xFF
                    val g = (pixel shr 8) and 0xFF
                    val b = pixel and 0xFF
                    val luma = (r * 299 + g * 587 + b * 114) / 1000

                    lumas[sampleIdx++] = luma
                    sumLuma += luma
                    if (luma < 25) darkPixels++
                    if (luma > 230) brightPixels++

                    if (luma < minLuma) minLuma = luma
                    if (luma > maxLuma) maxLuma = luma
                    if (r < minR) minR = r
                    if (r > maxR) maxR = r
                    if (g < minG) minG = g
                    if (g > maxG) maxG = g
                    if (b < minB) minB = b
                    if (b > maxB) maxB = b
                }
            }

            val lumaRange = maxLuma - minLuma
            val channelRange = maxOf(maxR - minR, maxG - minG, maxB - minB)

            // 1. Solid / flat color frame
            if (lumaRange <= BLANK_FRAME_LUMA_RANGE_THRESHOLD && channelRange <= BLANK_FRAME_CHANNEL_RANGE_THRESHOLD) {
                return true
            }

            val avgLuma = sumLuma.toDouble() / totalSamples

            // 2. Near pitch-black or blown-out white
            if (avgLuma < 18.0 || avgLuma > 240.0) {
                return true
            }

            // 3. Logo slates / title cards (majority of frame is background)
            if (darkPixels >= (totalSamples * 0.80) && avgLuma < 35.0) {
                return true
            }
            if (brightPixels >= (totalSamples * 0.85) && avgLuma > 215.0) {
                return true
            }

            // 4. Low-contrast / low-detail frame
            var varianceSum = 0.0
            for (l in lumas) {
                val diff = l - avgLuma
                varianceSum += diff * diff
            }
            val stdDev = Math.sqrt(varianceSum / totalSamples)
            if (stdDev < 8.0) {
                return true
            }

            false
        } catch (e: Exception) {
            VeLog.w(TAG) { "isLikelyBlankFrame check failed, treating frame as not blank: ${e.message}" }
            false
        }
    }

    /**
     * Drains [extractor]/[codec] for a single decoded frame at [seekTimeUs],
     * flushing the codec and re-seeking the extractor first so the pair can
     * be reused for another timestamp on the very next call rather than
     * torn down and rebuilt.
     *
     * Moved here (from `ThumbnailHandlers`, whose video and image halves,
     * `VideoThumbnailHandlers` and `ImageThumbnailHandlers`, still forward to
     * this copy so their own call sites are unchanged) so
     * `NativePlayerManager`'s scrub-preview session -- repeated seeks
     * against one long-lived software decoder while the user drags the
     * seekbar -- can drive the same extractor/codec pair this way without
     * a second, drifting copy of the drain loop.
     */
   fun decodeSoftwareFrameAt(
        extractor: MediaExtractor,
        codec: MediaCodec,
        seekTimeUs: Long,
        targetSize: Int = 0,
        dolbyVision: DolbyVisionFrames? = null,
    ): Bitmap? {
        extractor.seekTo(seekTimeUs, MediaExtractor.SEEK_TO_PREVIOUS_SYNC)
        codec.flush()
        dolbyVision?.reset()

        val info = MediaCodec.BufferInfo()
        var inputDone = false
        var outputEos = false
        var outputFrame: Bitmap? = null
        val startNs = System.nanoTime()
        val deadlineNs = startNs + 1_200_000_000L

        while (outputFrame == null && !outputEos && System.nanoTime() < deadlineNs) {
            var fedAny = false
            if (!inputDone) {
                var feeds = 0
                while (feeds < 8) {
                    val inputIndex = codec.dequeueInputBuffer(0L)
                    if (inputIndex < 0) break
                    val inputBuffer = codec.getInputBuffer(inputIndex) ?: break
                    val sampleSize = extractor.readSampleData(inputBuffer, 0)
                    if (sampleSize < 0) {
                        codec.queueInputBuffer(inputIndex, 0, 0, 0L, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                        inputDone = true
                        fedAny = true
                        break
                    } else {
                        val presentationTimeUs = extractor.sampleTime
                        dolbyVision?.onSample(inputBuffer, sampleSize, presentationTimeUs)
                        codec.queueInputBuffer(inputIndex, 0, sampleSize, presentationTimeUs, 0)
                        extractor.advance()
                        fedAny = true
                        feeds++
                    }
                }
            }

            // Poll output without blocking while packets are still flowing into
            // the codec; only wait (5ms) once input buffers are full or EOS was sent.
            var waitUs = if (fedAny && !inputDone) 0L else 5_000L
            while (true) {
                val outputIndex = codec.dequeueOutputBuffer(info, waitUs)
                waitUs = 0L
                if (outputIndex >= 0) {
                    val isEos = (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0
                    if (info.size > 0 && Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                        val image = codec.getOutputImage(outputIndex)
                        if (image != null) {
                            outputFrame = dolbyVision?.toBitmap(image, info.presentationTimeUs, targetSize)
                                ?: yuv420ToBitmap(image, targetSize)
                            image.close()
                        }
                    }
                    codec.releaseOutputBuffer(outputIndex, false)
                    if (isEos) outputEos = true
                    if (outputFrame != null || outputEos) break
                } else if (outputIndex == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED ||
                    outputIndex == MediaCodec.INFO_OUTPUT_BUFFERS_CHANGED
                ) {
                    continue
                } else {
                    break
                }
            }
        }
        return outputFrame
    }

    // How long the decode loop may go without the codec producing anything
    // before it gives up. Matches the ~1s worst case the fixed attempt
    // budget in decodeSoftwareFrameAt works out to.
    private const val DECODE_STALL_LIMIT_NS = 1_000_000_000L

    /**
     * Like [decodeSoftwareFrameAt], but returns the frame at [targetUs]
     * (to within [toleranceUs]) instead of just the keyframe the seek
     * lands on.
     *
     * [decodeSoftwareFrameAt] hands back the first frame the decoder
     * produces after a seek, which is always a keyframe. That's plenty for
     * a browser thumbnail, and for scrubbing a long video where a slider
     * pixel spans many seconds -- but for a short clip, whose keyframes
     * may be a second apart, the preview can only ever show a handful of
     * distinct frames however finely the user drags.
     *
     * This keeps decoding forward from the keyframe and *drops* every frame
     * before the target without converting it, so the extra cost per
     * request is decoding, not the (much heavier) YUV -> Bitmap conversion.
     * Two things keep that cost bounded:
     *  - [budgetMs]: once it has been spent, the next frame out is returned
     *    even if it is still short of the target. The [cursor] remembers
     *    where the decoder got to, so the following request carries on from
     *    there and closes the gap.
     *  - [cursor]: a request at or just past the previous one keeps
     *    decoding forward instead of seeking and flushing, which makes a
     *    steady forward drag cost only the handful of frames between
     *    requests.
     *
     * [cursor] must be reset by the caller whenever the codec is torn down
     * or this throws.
     */
    fun decodeSoftwareFrameNear(
        extractor: MediaExtractor,
        codec: MediaCodec,
        targetUs: Long,
        toleranceUs: Long,
        cursor: SoftwareDecodeCursor,
        budgetMs: Long,
        dolbyVision: DolbyVisionFrames? = null,
        maxEdge: Int = 0,
    ): Bitmap? = decodeNear(
        extractor, codec, targetUs, toleranceUs, cursor, budgetMs, allowEndRetry = true,
        dolbyVision, maxEdge,
    )

    private fun decodeNear(
        extractor: MediaExtractor,
        codec: MediaCodec,
        targetUs: Long,
        toleranceUs: Long,
        cursor: SoftwareDecodeCursor,
        budgetMs: Long,
        allowEndRetry: Boolean,
        dolbyVision: DolbyVisionFrames?,
        maxEdge: Int,
    ): Bitmap? {
        if (!cursor.canContinueTo(targetUs)) {
            extractor.seekTo(targetUs, MediaExtractor.SEEK_TO_PREVIOUS_SYNC)
            codec.flush()
            cursor.reset()
            dolbyVision?.reset()
        }

        val info = MediaCodec.BufferInfo()
        val timeoutUs = 10_000L
        val startNs = System.nanoTime()
        val budgetNs = budgetMs * 1_000_000L
        var lastProgressNs = startNs
        var newestPtsUs = SoftwareDecodeCursor.NONE
        var reachedEnd = false

        while (System.nanoTime() - lastProgressNs < DECODE_STALL_LIMIT_NS) {
            if (!cursor.inputDone) {
                val inputIndex = codec.dequeueInputBuffer(timeoutUs)
                if (inputIndex >= 0) {
                    val inputBuffer = codec.getInputBuffer(inputIndex)
                    if (inputBuffer != null) {
                        val sampleSize = extractor.readSampleData(inputBuffer, 0)
                        if (sampleSize < 0) {
                            codec.queueInputBuffer(inputIndex, 0, 0, 0L, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                            cursor.inputDone = true
                        } else {
                            val presentationTimeUs = extractor.sampleTime
                            dolbyVision?.onSample(inputBuffer, sampleSize, presentationTimeUs)
                            codec.queueInputBuffer(inputIndex, 0, sampleSize, presentationTimeUs, 0)
                            extractor.advance()
                        }
                    }
                }
            }

            val outputIndex = codec.dequeueOutputBuffer(info, timeoutUs)
            if (outputIndex < 0) continue
            lastProgressNs = System.nanoTime()

            var frame: Bitmap? = null
            if (info.size > 0) {
                val ptsUs = info.presentationTimeUs
                cursor.lastOutputPtsUs = ptsUs
                if (ptsUs > newestPtsUs) newestPtsUs = ptsUs
                val outOfTime = lastProgressNs - startNs >= budgetNs
                if (hasReachedTarget(ptsUs, targetUs, toleranceUs) || outOfTime) {
                    frame = outputToBitmap(codec, outputIndex, dolbyVision, ptsUs, maxEdge)
                }
            }
            val endOfStream = (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0
            codec.releaseOutputBuffer(outputIndex, false)

            if (frame != null) return frame
            if (endOfStream) {
                reachedEnd = true
                break
            }
        }

        // The stream ended before any frame got to the target, i.e. the
        // target is past the last frame -- a container's reported duration
        // usually runs a little longer than its final video frame, so
        // dragging to the very end of the slider lands here. Show that last
        // frame rather than nothing, now that we know its time.
        if (reachedEnd && allowEndRetry && newestPtsUs != SoftwareDecodeCursor.NONE) {
            return decodeNear(
                extractor, codec, newestPtsUs, 0L, cursor, budgetMs, allowEndRetry = false,
                dolbyVision, maxEdge,
            )
        }
        return null
    }

    /** Converts the decoder output buffer at [outputIndex] to a [Bitmap], or null if it has no image. */
    private fun outputToBitmap(
        codec: MediaCodec,
        outputIndex: Int,
        dolbyVision: DolbyVisionFrames?,
        ptsUs: Long,
        maxEdge: Int,
    ): Bitmap? {
        val image = codec.getOutputImage(outputIndex) ?: return null
        return try {
            dolbyVision?.toBitmap(image, ptsUs, maxEdge) ?: yuv420ToBitmap(image)
        } finally {
            image.close()
        }
    }

    private val DOLBY_VISION_EXTENSIONS = setOf("mp4", "m4v", "mov", "mkv", "ts", "m2ts")

    /**
     * True for container extensions that can carry Dolby Vision tracks, so
     * thumbnail pipelines can probe them with [MediaExtractor] (no decoder)
     * before [android.media.MediaMetadataRetriever] touches a hardware codec.
     */
    fun mayContainDolbyVision(fileName: String): Boolean {
        val ext = fileName.substringAfterLast('.', "").lowercase()
        return ext.isNotEmpty() && ext != fileName.lowercase() && ext in DOLBY_VISION_EXTENSIONS
    }

    sealed class DolbyVisionThumbnailResult {
        data object NotDolbyVision : DolbyVisionThumbnailResult()
        data object Failed : DolbyVisionThumbnailResult()
        data class Decoded(
            val bitmap: Bitmap,
            val sourceWidth: Int,
            val sourceHeight: Int,
        ) : DolbyVisionThumbnailResult()
    }

    /**
     * Extracts an upright frame for any HEVC-based Dolby Vision track (profile
     * 4, 5, 7, or 8 — including `dvhe.05` and `dvhe.08.05`) in software via
     * nextlib's FFmpeg HEVC decoder, never touching [MediaCodec] or a hardware
     * decoder. Returns [DolbyVisionThumbnailResult.NotDolbyVision] when the
     * container has no HEVC Dolby Vision track, or [DolbyVisionThumbnailResult.Failed]
     * when it does but decoding produced no frame (so callers can avoid falling
     * back to a hardware decoder).
     */
    fun extractDolbyVisionThumbnail(
        targetSize: Int,
        explicitTimeUs: Long? = null,
        strategy: String = "hybrid",
        framePosition: Double = 0.12,
        open: (MediaExtractor) -> Unit,
    ): DolbyVisionThumbnailResult {
        val extractor = MediaExtractor()
        var decoder: FfmpegStillDecoder? = null
        var identifiedDolbyVision = false
        try {
            open(extractor)
            val track = (0 until extractor.trackCount).firstOrNull {
                DolbyVisionFrames.isHevcDolbyVision(extractor.getTrackFormat(it))
            } ?: return DolbyVisionThumbnailResult.NotDolbyVision
            identifiedDolbyVision = true
            val format = extractor.getTrackFormat(track)
            val isProfile5 = DolbyVisionFrames.isProfile5(format)
            val stillDecoder = DolbyVisionFrames.openStillDecoder(format)
                ?: return DolbyVisionThumbnailResult.Failed
            decoder = stillDecoder
            extractor.selectTrack(track)

            val durationUs = if (format.containsKey(MediaFormat.KEY_DURATION)) {
                format.getLong(MediaFormat.KEY_DURATION)
            } else 0L
            val rotation = if (format.containsKey(MediaFormat.KEY_ROTATION)) {
                ((format.getInteger(MediaFormat.KEY_ROTATION) % 360) + 360) % 360
            } else 0
            val fmtW = if (format.containsKey(MediaFormat.KEY_WIDTH)) format.getInteger(MediaFormat.KEY_WIDTH) else 0
            val fmtH = if (format.containsKey(MediaFormat.KEY_HEIGHT)) format.getInteger(MediaFormat.KEY_HEIGHT) else 0
            val srcWidth = if (rotation == 90 || rotation == 270) fmtH else fmtW
            val srcHeight = if (rotation == 90 || rotation == 270) fmtW else fmtH
            val colorTransfer = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N &&
                format.containsKey(MediaFormat.KEY_COLOR_TRANSFER)
            ) {
                format.getInteger(MediaFormat.KEY_COLOR_TRANSFER)
            } else 0
            val limitedRange = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N &&
                format.containsKey(MediaFormat.KEY_COLOR_RANGE)
            ) {
                format.getInteger(MediaFormat.KEY_COLOR_RANGE) != MediaFormat.COLOR_RANGE_FULL
            } else true
            val samples = DolbyVisionFrames.sampleBuffer(format)

            fun decodeAt(timeUs: Long): Bitmap? {
                extractor.seekTo(timeUs, MediaExtractor.SEEK_TO_PREVIOUS_SYNC)
                if (extractor.sampleTime < 0L) return null
                val size = samples.readSample { extractor.readSampleData(it, 0) }
                if (size <= 0) return null
                return stillDecoder.decodeKeyframe(samples.buffer, size) { picture ->
                    if (isProfile5) {
                        DolbyVisionFrames.toBitmap(picture, samples.buffer, size, targetSize)
                    } else {
                        DolbyVisionFrames.yuvPictureToBitmap(picture, targetSize, colorTransfer, limitedRange)
                    }
                }
            }

            val seekTimeUs = explicitTimeUs ?: when (strategy) {
                "firstFrame", "hybrid" -> 0L
                "frameAtPercentage" -> (durationUs * framePosition.coerceIn(0.05, 0.90)).toLong()
                else -> 0L
            }
            var frame = decodeAt(seekTimeUs)
            if (strategy == "hybrid" && explicitTimeUs == null && durationUs > 0L &&
                (frame == null || isLikelyBlankFrame(frame))
            ) {
                val fractions = (listOf(framePosition.coerceIn(0.05, 0.90)) + BLANK_FRAME_RETRY_FRACTIONS.toList()).distinct()
                for (fraction in fractions) {
                    val candidateUs = (durationUs * fraction).toLong()
                    if (candidateUs <= seekTimeUs) continue
                    val candidate = runCatching { decodeAt(candidateUs) }.getOrNull() ?: continue
                    if (!isLikelyBlankFrame(candidate)) {
                        frame?.recycle()
                        frame = candidate
                        break
                    }
                    candidate.recycle()
                }
            }
            val decoded = frame ?: return DolbyVisionThumbnailResult.Failed
            val upright = if (rotation == 0) {
                decoded
            } else {
                val matrix = android.graphics.Matrix().apply { postRotate(rotation.toFloat()) }
                val rotated = Bitmap.createBitmap(decoded, 0, 0, decoded.width, decoded.height, matrix, true)
                if (rotated !== decoded) decoded.recycle()
                rotated
            }
            return DolbyVisionThumbnailResult.Decoded(
                bitmap = upright,
                sourceWidth = if (srcWidth > 0) srcWidth else upright.width,
                sourceHeight = if (srcHeight > 0) srcHeight else upright.height,
            )
        } catch (e: Exception) {
            VeLog.w("DolbyVision") { "Frame extraction failed: ${e.message}" }
            return if (identifiedDolbyVision) {
                DolbyVisionThumbnailResult.Failed
            } else {
                DolbyVisionThumbnailResult.NotDolbyVision
            }
        } finally {
            runCatching { decoder?.close() }
            runCatching { extractor.release() }
        }
    }

    /**
     * The upright frame at [timeUs] of an HEVC-based Dolby Vision video, decoded
     * in software via nextlib's FFmpeg HEVC decoder so it neither requires a
     * Dolby Vision decoder nor contends with playback for a hardware decoder.
     * Null for every other file, so callers try it only once
     * MediaMetadataRetriever has given nothing. [open] sets the extractor's
     * data source.
     */
    fun dolbyVisionFrame(timeUs: Long, targetSize: Int, open: (MediaExtractor) -> Unit): Bitmap? =
        (extractDolbyVisionThumbnail(
            targetSize = targetSize,
            explicitTimeUs = timeUs,
            strategy = "explicit",
            open = open,
        ) as? DolbyVisionThumbnailResult.Decoded)?.bitmap

   /** Converts a YUV_420_888 [android.media.Image] directly to an ARGB
     *  [Bitmap], subsampling by an integer stride when [targetSize] > 0 so a
     *  4K/1080p software-decoded frame does not convert and JPEG-roundtrip
     *  millions of pixels only to throw 95% of them away in `scaledToFit`. */
    fun yuv420ToBitmap(image: android.media.Image, targetSize: Int = 0): Bitmap {
        val srcW = image.width
        val srcH = image.height
        val planes = image.planes

        val yPlane = planes[0]
        val uPlane = planes[1]
        val vPlane = planes[2]

        val yBuf = yPlane.buffer.duplicate()
        val uBuf = uPlane.buffer.duplicate()
        val vBuf = vPlane.buffer.duplicate()

        val yRowStride = yPlane.rowStride
        val yPixelStride = yPlane.pixelStride
        val uRowStride = uPlane.rowStride
        val uPixelStride = uPlane.pixelStride
        val vRowStride = vPlane.rowStride
        val vPixelStride = vPlane.pixelStride

        var step = 1
        if (targetSize > 0) {
            val maxSrc = maxOf(srcW, srcH)
            while (maxSrc / (step + 1) >= targetSize) {
                step++
            }
        }

        val outW = maxOf(1, srcW / step)
        val outH = maxOf(1, srcH / step)
        val pixels = IntArray(outW * outH)

        val yRow = ByteArray(yRowStride)
        val uRow = ByteArray(uRowStride)
        val vRow = ByteArray(vRowStride)
        val yLimit = yBuf.limit()
        val uLimit = uBuf.limit()
        val vLimit = vBuf.limit()

        var lastUvY = -1
        var uRead = 0
        var vRead = 0
        var outIdx = 0

        for (outY in 0 until outH) {
            val sy = outY * step
            val yPos = sy * yRowStride
            val yRead = if (yPos in 0 until yLimit) {
                yBuf.position(yPos)
                val n = minOf(yRowStride, yLimit - yPos)
                yBuf.get(yRow, 0, n)
                n
            } else 0

            val uvY = sy ushr 1
            if (uvY != lastUvY) {
                lastUvY = uvY
                val uPos = uvY * uRowStride
                uRead = if (uPos in 0 until uLimit) {
                    uBuf.position(uPos)
                    val n = minOf(uRowStride, uLimit - uPos)
                    uBuf.get(uRow, 0, n)
                    n
                } else 0
                val vPos = uvY * vRowStride
                vRead = if (vPos in 0 until vLimit) {
                    vBuf.position(vPos)
                    val n = minOf(vRowStride, vLimit - vPos)
                    vBuf.get(vRow, 0, n)
                    n
                } else 0
            }

            var sx = 0
            for (outX in 0 until outW) {
                val yi = sx * yPixelStride
                val yVal = if (yi < yRead) yRow[yi].toInt() and 0xFF else 0
                val uvX = sx ushr 1
                val ui = uvX * uPixelStride
                val vi = uvX * vPixelStride
                val uVal = (if (ui < uRead) uRow[ui].toInt() and 0xFF else 128) - 128
                val vVal = (if (vi < vRead) vRow[vi].toInt() and 0xFF else 128) - 128

                val r = (yVal + ((359 * vVal) shr 8)).coerceIn(0, 255)
                val g = (yVal - ((88 * uVal + 183 * vVal) shr 8)).coerceIn(0, 255)
                val b = (yVal + ((454 * uVal) shr 8)).coerceIn(0, 255)

                pixels[outIdx++] = (0xFF shl 24) or (r shl 16) or (g shl 8) or b
                sx += step
            }
        }

        return Bitmap.createBitmap(pixels, outW, outH, Bitmap.Config.ARGB_8888)
    }
}
