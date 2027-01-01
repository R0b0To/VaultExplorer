package com.aeidolon.vaultexplorer.engine

import android.graphics.Bitmap
import android.graphics.Matrix
import android.media.MediaFormat
import android.net.Uri
import android.os.Build
import androidx.media3.common.C
import androidx.media3.common.DataReader
import androidx.media3.common.Format
import androidx.media3.common.util.ParsableByteArray
import androidx.media3.datasource.DataSource
import androidx.media3.extractor.Extractor
import androidx.media3.extractor.ExtractorOutput
import androidx.media3.extractor.PositionHolder
import androidx.media3.extractor.SeekMap
import androidx.media3.extractor.TrackOutput
import com.aeidolon.vaultexplorer.VeLog
import com.aeidolon.vaultexplorer.container.VideoThumbnailCoordinator
import com.aeidolon.vaultexplorer.engine.dolbyvision.DolbyVisionFrames
import com.aeidolon.vaultexplorer.engine.dolbyvision.DolbyVisionVideoRenderer
import io.github.anilbeesetti.nextlib.media3ext.ffdecoder.FfmpegDemuxerBridge
import io.github.anilbeesetti.nextlib.media3ext.ffdecoder.FfmpegLibrary
import io.github.anilbeesetti.nextlib.media3ext.ffdecoder.FfmpegStillDecoder
import java.io.ByteArrayOutputStream
import java.nio.ByteBuffer

/**
 * Pure-software FFmpeg frame extractor built on NextLib's
 * [FfmpegProgressiveMediaExtractor] and [FfmpegStillDecoder].
 *
 * Used where platform `MediaMetadataRetriever` / `MediaExtractor` fail (such as
 * MPEG-PS, ASF/WMV2, and zero-length AVI streams):
 *  - Never touches a hardware video decoder or `videoDecoderLock`, so it can
 *    also run while playback is active.
 *  - Reuses one open demuxer + decoder across seekbar scrub-preview drags.
 *  - Not thread-safe; callers keep each instance on one background thread.
 */
@androidx.annotation.OptIn(androidx.media3.common.util.UnstableApi::class)
class FfmpegStillFrameExtractor private constructor(
    private val demuxer: FfmpegDemuxerBridge,
    private val decoder: FfmpegStillDecoder,
    private val videoOutput: CapturingTrackOutput,
    val durationUs: Long,
    val sourceWidth: Int,
    val sourceHeight: Int,
    val rotationDegrees: Int,
    private val colorTransfer: Int,
    private val limitedRange: Boolean,
) : AutoCloseable {

    data class KeyframePacket(
        val timestampUs: Long,
        val bytes: ByteArray,
        val size: Int,
    )

    data class ThumbnailFrame(
        val bitmap: Bitmap,
        val sourceWidth: Int,
        val sourceHeight: Int,
    )

    private var sampleBuffer: ByteBuffer = ByteBuffer.allocateDirect(INITIAL_SAMPLE_BUFFER_BYTES)
    private var hasReadAny = false

    /**
     * Seeks to the keyframe at or before [targetUs] and returns its compressed
     * packet bytes, or `null` when no keyframe is found within the read budget.
     */
    fun readKeyframeAt(targetUs: Long): KeyframePacket? {
        val clampedUs = targetUs.coerceAtLeast(0L)
        if (hasReadAny || clampedUs > 0L) {
            demuxer.seek(0L, clampedUs)
        }
        hasReadAny = true
        videoOutput.reset()
        val positionHolder = PositionHolder()
        var packetsRead = 0
        while (packetsRead < MAX_PACKETS_PER_SEEK) {
            val rc = demuxer.read(positionHolder)
            packetsRead++
            if (videoOutput.hasSample) {
                val isKey = (videoOutput.sampleFlags and C.BUFFER_FLAG_KEY_FRAME) != 0
                val size = videoOutput.sampleSize
                val timeUs = videoOutput.sampleTimeUs
                if (isKey && size > 0 && !videoOutput.overflow) {
                    val bytes = videoOutput.copySampleBytes()
                    videoOutput.reset()
                    return KeyframePacket(timeUs, bytes, size)
                }
                videoOutput.reset()
            }
            if (rc == Extractor.RESULT_END_OF_INPUT) break
        }
        VeLog.d(TAG) { "No keyframe packet at ${clampedUs}us after $packetsRead reads" }
        return null
    }

    /** Decodes a packet returned by [readKeyframeAt], scaled down to ~[maxEdge]. */
    fun decodeKeyframe(packet: KeyframePacket, maxEdge: Int): Bitmap? {
        if (packet.size <= 0) return null
        if (sampleBuffer.capacity() < packet.size) {
            val nextCapacity = maxOf(packet.size, sampleBuffer.capacity() * 2)
                .coerceAtMost(MAX_SAMPLE_BYTES)
            if (nextCapacity < packet.size) return null
            sampleBuffer = ByteBuffer.allocateDirect(nextCapacity)
        }
        sampleBuffer.clear()
        sampleBuffer.put(packet.bytes, 0, packet.size)
        sampleBuffer.flip()
        return decoder.decodeKeyframe(sampleBuffer, packet.size) { picture ->
            DolbyVisionFrames.yuvPictureToBitmap(picture, maxEdge, colorTransfer, limitedRange)
        }
    }

    /** Seeks, reads, and decodes the keyframe at or before [targetUs]. */
    fun decodeFrameAt(targetUs: Long, maxEdge: Int): Bitmap? {
        val clampedUs = targetUs.coerceAtLeast(0L)
        if (hasReadAny || clampedUs > 0L) {
            demuxer.seek(0L, clampedUs)
        }
        hasReadAny = true
        videoOutput.reset()
        val positionHolder = PositionHolder()
        var packetsRead = 0
        var keyframesTried = 0
        while (packetsRead < MAX_PACKETS_PER_SEEK && keyframesTried < MAX_KEYFRAMES_PER_SEEK) {
            val rc = demuxer.read(positionHolder)
            packetsRead++
            if (videoOutput.hasSample) {
                val isKey = (videoOutput.sampleFlags and C.BUFFER_FLAG_KEY_FRAME) != 0
                val size = videoOutput.sampleSize
                val timeUs = videoOutput.sampleTimeUs
                val overflow = videoOutput.overflow
                val bytes = if (isKey && size > 0 && !overflow) videoOutput.copySampleBytes() else null
                videoOutput.reset()
                if (bytes != null) {
                    keyframesTried++
                    val bitmap = decodeKeyframe(KeyframePacket(timeUs, bytes, size), maxEdge)
                    if (bitmap != null) return bitmap
                }
            }
            if (rc == Extractor.RESULT_END_OF_INPUT) break
        }
        return null
    }

    override fun close() {
        runCatching { decoder.close() }
        runCatching { demuxer.close() }
    }

    private class CollectorOutput : ExtractorOutput {
        private var videoTrackId = -1
        val videoOutput = CapturingTrackOutput()
        var durationUs: Long = 0L

        override fun track(id: Int, type: Int): TrackOutput {
            if (type == C.TRACK_TYPE_VIDEO && videoTrackId == -1) {
                videoTrackId = id
                return videoOutput
            }
            return DiscardingTrackOutput
        }

        override fun endTracks() {
            // No-op.
        }

        override fun seekMap(seekMap: SeekMap) {
            val d = seekMap.durationUs
            durationUs = if (d != C.TIME_UNSET && d > 0L) d else 0L
        }
    }

    private object DiscardingTrackOutput : TrackOutput {
        private val discard = ByteArray(4096)

        override fun format(format: Format) {}

        override fun durationUs(durationUs: Long) {}

        override fun sampleData(
            input: DataReader,
            length: Int,
            allowEndOfInput: Boolean,
            sampleDataPart: Int,
        ): Int = input.read(discard, 0, minOf(length, discard.size))

        override fun sampleData(data: ParsableByteArray, length: Int, sampleDataPart: Int) {
            data.skipBytes(length)
        }

        override fun sampleMetadata(
            timeUs: Long,
            flags: Int,
            size: Int,
            offset: Int,
            cryptoData: TrackOutput.CryptoData?,
        ) {}
    }

    private class CapturingTrackOutput : TrackOutput {
        var format: Format? = null
        private val buffer = ByteArrayOutputStream(64 * 1024)
        private val readScratch = ByteArray(16 * 1024)
        var hasSample = false
        var sampleTimeUs = 0L
        var sampleFlags = 0
        var sampleSize = 0
        var overflow = false

        fun reset() {
            buffer.reset()
            hasSample = false
            sampleTimeUs = 0L
            sampleFlags = 0
            sampleSize = 0
            overflow = false
        }

        fun copySampleBytes(): ByteArray = buffer.toByteArray()

        override fun format(format: Format) {
            if (this.format == null) this.format = format
        }

        override fun durationUs(durationUs: Long) {}

        override fun sampleData(
            input: DataReader,
            length: Int,
            allowEndOfInput: Boolean,
            sampleDataPart: Int,
        ): Int {
            var remaining = length
            var total = 0
            while (remaining > 0) {
                val read = input.read(readScratch, 0, minOf(remaining, readScratch.size))
                if (read == C.RESULT_END_OF_INPUT) {
                    return if (total > 0) total else C.RESULT_END_OF_INPUT
                }
                if (read <= 0) break
                append(readScratch, 0, read)
                total += read
                remaining -= read
            }
            return total
        }

        override fun sampleData(data: ParsableByteArray, length: Int, sampleDataPart: Int) {
            append(data.data, data.position, length)
            data.skipBytes(length)
        }

        private fun append(src: ByteArray, offset: Int, length: Int) {
            if (overflow) return
            if (buffer.size() + length > MAX_SAMPLE_BYTES) {
                overflow = true
                buffer.reset()
                return
            }
            buffer.write(src, offset, length)
        }

        override fun sampleMetadata(
            timeUs: Long,
            flags: Int,
            size: Int,
            offset: Int,
            cryptoData: TrackOutput.CryptoData?,
        ) {
            hasSample = true
            sampleTimeUs = timeUs
            sampleFlags = flags
            sampleSize = if (overflow) 0 else minOf(size, buffer.size())
        }
    }

    companion object {
        private const val TAG = "FfmpegStillFrameExt"
        private const val INITIAL_SAMPLE_BUFFER_BYTES = 256 * 1024
        private const val MAX_SAMPLE_BYTES = 16 * 1024 * 1024
        private const val MAX_PACKETS_PER_SEEK = 512
        private const val MAX_KEYFRAMES_PER_SEEK = 4

        /**
         * Opens a reusable FFmpeg demuxer + software decoder session for [uri]
         * backed by [dataSource]. Always takes ownership of [dataSource] and
         * closes it on failure or in [close].
         */
        fun open(dataSource: DataSource, uri: Uri): FfmpegStillFrameExtractor? {
            if (!FfmpegLibrary.isAvailable()) {
                runCatching { dataSource.close() }
                return null
            }
            var demuxer: FfmpegDemuxerBridge? = null
            var decoder: FfmpegStillDecoder? = null
            var ok = false
            try {
                val collector = CollectorOutput()
                val openedDemuxer = FfmpegDemuxerBridge.open(dataSource, uri, collector)
                demuxer = openedDemuxer
                val format = collector.videoOutput.format ?: return null
                // Profile 5 requires the dedicated IPT-PQ-c2 conversion path.
                if (DolbyVisionVideoRenderer.isProfile5(format)) return null
                val stillDecoder = FfmpegStillDecoder.forFormat(format) ?: return null
                decoder = stillDecoder
                val rawRotation = ((format.rotationDegrees % 360) + 360) % 360
                val rotation = if (rawRotation % 90 == 0) rawRotation else 0
                val turned = rotation == 90 || rotation == 270
                val srcW = if (turned) format.height else format.width
                val srcH = if (turned) format.width else format.height
                val colorTransfer = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    when (format.colorInfo?.colorTransfer) {
                        C.COLOR_TRANSFER_ST2084 -> MediaFormat.COLOR_TRANSFER_ST2084
                        C.COLOR_TRANSFER_HLG -> MediaFormat.COLOR_TRANSFER_HLG
                        else -> 0
                    }
                } else 0
                val limitedRange = format.colorInfo?.colorRange != C.COLOR_RANGE_FULL
                ok = true
                return FfmpegStillFrameExtractor(
                    demuxer = openedDemuxer,
                    decoder = stillDecoder,
                    videoOutput = collector.videoOutput,
                    durationUs = collector.durationUs,
                    sourceWidth = srcW.coerceAtLeast(0),
                    sourceHeight = srcH.coerceAtLeast(0),
                    rotationDegrees = rotation,
                    colorTransfer = colorTransfer,
                    limitedRange = limitedRange,
                )
            } catch (e: Exception) {
                VeLog.d(TAG) { "FFmpeg still session unavailable: ${e.javaClass.simpleName}: ${e.message}" }
                return null
            } finally {
                if (!ok) {
                    runCatching { decoder?.close() }
                    if (demuxer != null) {
                        runCatching { demuxer.close() }
                    } else {
                        runCatching { dataSource.close() }
                    }
                }
            }
        }

        /**
         * One-shot thumbnail extraction matching the app's `firstFrame`,
         * `frameAtPercentage`, and `hybrid` (blank-frame retry) strategies.
         */
        fun extractThumbnail(
            dataSource: DataSource,
            uri: Uri,
            targetSize: Int,
            strategy: String = "hybrid",
            framePosition: Double = 0.12,
            explicitTimeUs: Long? = null,
        ): ThumbnailFrame? {
            val session = open(dataSource, uri) ?: return null
            session.use { s ->
                val durationUs = s.durationUs
                val seekTimeUs = explicitTimeUs ?: when (strategy) {
                    "firstFrame", "hybrid" -> 0L
                    "frameAtPercentage" -> if (durationUs > 0L) {
                        (durationUs * framePosition.coerceIn(0.05, 0.90)).toLong()
                    } else 0L
                    else -> 0L
                }
                var frame = s.decodeFrameAt(seekTimeUs, targetSize)
                if (strategy == "hybrid" && explicitTimeUs == null && durationUs > 0L &&
                    (frame == null || VideoThumbnailCoordinator.isLikelyBlankFrame(frame))
                ) {
                    val fractions = (listOf(framePosition.coerceIn(0.05, 0.90)) +
                        VideoThumbnailCoordinator.BLANK_FRAME_RETRY_FRACTIONS.toList()).distinct()
                    for (fraction in fractions) {
                        val candidateUs = (durationUs * fraction).toLong()
                        if (candidateUs <= seekTimeUs) continue
                        val candidate = runCatching { s.decodeFrameAt(candidateUs, targetSize) }.getOrNull()
                            ?: continue
                        if (!VideoThumbnailCoordinator.isLikelyBlankFrame(candidate)) {
                            frame?.recycle()
                            frame = candidate
                            break
                        }
                        candidate.recycle()
                    }
                }
                val decoded = frame ?: return null
                val upright = rotatedUpright(decoded, s.rotationDegrees)
                val srcW = if (s.sourceWidth > 0) s.sourceWidth else upright.width
                val srcH = if (s.sourceHeight > 0) s.sourceHeight else upright.height
                return ThumbnailFrame(upright, srcW, srcH)
            }
        }

        private fun rotatedUpright(src: Bitmap, degrees: Int): Bitmap {
            if (degrees == 0) return src
            val matrix = Matrix().apply { postRotate(degrees.toFloat()) }
            val rotated = Bitmap.createBitmap(src, 0, 0, src.width, src.height, matrix, true)
            if (rotated !== src) src.recycle()
            return rotated
        }
    }
}
