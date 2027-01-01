package com.aeidolon.vaultexplorer.engine.dolbyvision

import android.graphics.Bitmap
import android.graphics.ImageFormat
import android.media.Image
import android.media.MediaCodecInfo.CodecCapabilities
import android.media.MediaCodecInfo.CodecProfileLevel
import android.media.MediaCodecList
import android.media.MediaFormat
import androidx.media3.common.C
import androidx.media3.common.ColorInfo
import com.aeidolon.vaultexplorer.util.GrowableSampleBuffer
import io.github.anilbeesetti.nextlib.media3ext.ffdecoder.FfmpegStillDecoder
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.TreeMap
import kotlin.math.max

/**
 * Makes bitmaps from the frames of a Dolby Vision profile 5 track decoded with
 * MediaCodec: give it every sample fed to the decoder, then every image wanted
 * out of it. Not thread safe.
 */
class DolbyVisionFrames {
    /** Metadata by presentation time, for frames still inside the decoder. */
    private val metadata = TreeMap<Long, DolbyVisionRpu>()

    fun onSample(buffer: ByteBuffer, size: Int, ptsUs: Long) {
        if (size <= 0) return
        val sample = buffer.duplicate()
        sample.position(0)
        sample.limit(size)
        val rpu = DolbyVisionRpu.fromAccessUnit(sample) ?: return
        metadata[ptsUs] = rpu
        if (metadata.size > 256) metadata.pollFirstEntry() // frames never converted
    }

    /** Call when the decoder is flushed. */
    fun reset() = metadata.clear()

    /** [image] as a bitmap, sampled down to roughly [maxEdge] on its long side. */
    fun toBitmap(image: Image, ptsUs: Long, maxEdge: Int): Bitmap {
        val color = DolbyVisionColor(metadata[ptsUs] ?: DolbyVisionRpu.DEFAULT)
        metadata.headMap(ptsUs, true).clear()

        // Decoders hand back 10-bit video either cut to 8 bits or as P010,
        // which keeps each sample in the top bits of 16.
        val wide = image.format == ImageFormat.YCBCR_P010
        val (luma, cb, cr) = image.planes.map { plane ->
            val buffer = plane.buffer.duplicate().order(ByteOrder.LITTLE_ENDIAN)
            Plane(buffer, plane.rowStride, plane.pixelStride, wide)
        }

        val crop = image.cropRect
        return renderPicture(
            crop.left, crop.top, crop.width(), crop.height(), maxEdge,
        ) { x, y ->
            color.argb(luma.at(x, y), cb.at(x / 2, y / 2), cr.at(x / 2, y / 2))
        }
    }

    private class Plane(
        private val buffer: ByteBuffer,
        private val rowStride: Int,
        private val pixelStride: Int,
        private val wide: Boolean,
    ) {
        private val start = buffer.position()

        /** The sample at ([x], [y]), 0..1. */
        fun at(x: Int, y: Int): Float {
            val index = start + y * rowStride + x * pixelStride
            return if (wide) {
                ((buffer.getShort(index).toInt() and 0xFFFF) ushr 6) / 1023f
            } else {
                (buffer.get(index).toInt() and 0xFF) / 255f
            }
        }
    }

    companion object {
        private const val DEFAULT_SAMPLE_BUFFER = 1 shl 20
        private const val MIN_SAMPLE_BUFFER = 64 * 1024
        private const val MAX_SAMPLE_BUFFER = 16 * 1024 * 1024

        /**
         * Opens a software FFmpeg HEVC decoder for a Dolby Vision profile 5 track's [format],
         * or null when nextlib's native library or HEVC decoder is not usable.
         */
        fun openStillDecoder(format: MediaFormat): FfmpegStillDecoder? {
            val width = if (format.containsKey(MediaFormat.KEY_WIDTH)) {
                format.getInteger(MediaFormat.KEY_WIDTH)
            } else 0
            val height = if (format.containsKey(MediaFormat.KEY_HEIGHT)) {
                format.getInteger(MediaFormat.KEY_HEIGHT)
            } else 0
            val csd0 = format.getByteBuffer("csd-0")
            val parameterSets = if (csd0 != null && csd0.remaining() > 0) {
                val dup = csd0.duplicate()
                ByteArray(dup.remaining()).also { dup.get(it) }
            } else {
                ByteArray(0)
            }
            val colorTransfer = if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.N &&
                format.containsKey(MediaFormat.KEY_COLOR_TRANSFER)
            ) {
                format.getInteger(MediaFormat.KEY_COLOR_TRANSFER)
            } else 0
            // Pass BT.2020/LIMITED/ST.2084 for non-Profile-5 PQ streams so NextLib always
            // applies its single sws_scale_frame tone-map to limited-range SDR BT.709.
            val colorInfo = if (!isProfile5(format) && colorTransfer == MediaFormat.COLOR_TRANSFER_ST2084) {
                ColorInfo.Builder()
                    .setColorSpace(C.COLOR_SPACE_BT2020)
                    .setColorRange(C.COLOR_RANGE_LIMITED)
                    .setColorTransfer(C.COLOR_TRANSFER_ST2084)
                    .build()
            } else {
                null
            }
            return FfmpegStillDecoder.hevc(width, height, parameterSets, colorInfo)
        }

        /** Allocates a reusable sample buffer sized from [format]'s max input size hint. */
        fun sampleBuffer(format: MediaFormat): GrowableSampleBuffer {
            val initial = if (format.containsKey(MediaFormat.KEY_MAX_INPUT_SIZE)) {
                format.getInteger(MediaFormat.KEY_MAX_INPUT_SIZE)
            } else {
                DEFAULT_SAMPLE_BUFFER
            }.coerceIn(MIN_SAMPLE_BUFFER, MAX_SAMPLE_BUFFER)
            return GrowableSampleBuffer(initial, MAX_SAMPLE_BUFFER)
        }

        /**
         * Turns an 8-bit limited-range 4:2:0 frame decoded by [FfmpegStillDecoder] from
         * [sample]`[0, size)` into a bitmap, sampled down to roughly [maxEdge] on its long side.
         */
        fun toBitmap(
            picture: FfmpegStillDecoder.Picture,
            sample: ByteBuffer,
            size: Int,
            maxEdge: Int,
        ): Bitmap {
            val rpu = if (size > 0) {
                val view = sample.duplicate()
                view.position(0)
                view.limit(size)
                DolbyVisionRpu.fromAccessUnit(view)
            } else null
            val color = DolbyVisionColor(rpu ?: DolbyVisionRpu.DEFAULT)
            val yBuf = picture.planes[0]
            val cbBuf = picture.planes[1]
            val crBuf = picture.planes[2]
            val yStart = yBuf.position()
            val cbStart = cbBuf.position()
            val crStart = crBuf.position()
            val yStride = picture.strides[0]
            val cbStride = picture.strides[1]
            val crStride = picture.strides[2]
            return renderPicture(0, 0, picture.width, picture.height, maxEdge) { x, y ->
                val cx = x / 2
                val cy = y / 2
                color.argb(
                    limitedLuma(yBuf.get(yStart + y * yStride + x).toInt() and 0xFF),
                    limitedChroma(cbBuf.get(cbStart + cy * cbStride + cx).toInt() and 0xFF),
                    limitedChroma(crBuf.get(crStart + cy * crStride + cx).toInt() and 0xFF),
                )
            }
        }

        /**
         * Turns an 8-bit 4:2:0 frame of a backwards-compatible HEVC Dolby Vision
         * or HDR10/HLG track decoded by [FfmpegStillDecoder] into an SDR BT.709
         * bitmap, sampled down to roughly [maxEdge] on its long side.
         *
         * NextLib's `ffvideo.cpp` already tone-maps ST.2084/PQ frames to
         * limited-range SDR BT.709 via `sws_scale_frame`, so PQ is converted
         * directly with [limitedBt709Argb] to avoid double tone-mapping and
         * oversaturated colors. NextLib does not tone-map HLG, so HLG still
         * runs through [DolbyVisionColor.hlgToSdrArgb].
         */
        fun yuvPictureToBitmap(
            picture: FfmpegStillDecoder.Picture,
            maxEdge: Int,
            colorTransfer: Int = 0,
            limitedRange: Boolean = true,
        ): Bitmap {
            val yBuf = picture.planes[0]
            val cbBuf = picture.planes[1]
            val crBuf = picture.planes[2]
            val yStart = yBuf.position()
            val cbStart = cbBuf.position()
            val crStart = crBuf.position()
            val yStride = picture.strides[0]
            val cbStride = picture.strides[1]
            val crStride = picture.strides[2]
            return renderPicture(0, 0, picture.width, picture.height, maxEdge) { x, y ->
                val cx = x / 2
                val cy = y / 2
                val luma = yBuf.get(yStart + y * yStride + x).toInt() and 0xFF
                val cb = cbBuf.get(cbStart + cy * cbStride + cx).toInt() and 0xFF
                val cr = crBuf.get(crStart + cy * crStride + cx).toInt() and 0xFF
                when (colorTransfer) {
                    MediaFormat.COLOR_TRANSFER_HLG ->
                        DolbyVisionColor.hlgToSdrArgb(luma, cb, cr, limitedRange)
                    else -> limitedBt709Argb(luma, cb, cr)
                }
            }
        }

        // nextlib converts decoded video to MPEG limited range (Y: 16..235, Cb/Cr: 16..240).
        // Undo that before DolbyVisionColor reshapes the IPT-PQ-c2 signal.
        internal fun limitedLuma(sample: Int): Float = (sample - 16) / 219f

        internal fun limitedChroma(sample: Int): Float = (sample - 16) / 224f

        /** Limited-range 8-bit BT.709 YCbCr to opaque ARGB. */
        internal fun limitedBt709Argb(y: Int, cb: Int, cr: Int): Int {
            val luma = max(0, y - 16)
            val u = cb - 128
            val v = cr - 128
            val r = ((298 * luma + 459 * v + 128) shr 8).coerceIn(0, 255)
            val g = ((298 * luma - 55 * u - 136 * v + 128) shr 8).coerceIn(0, 255)
            val b = ((298 * luma + 541 * u + 128) shr 8).coerceIn(0, 255)
            return (0xFF shl 24) or (r shl 16) or (g shl 8) or b
        }

        private inline fun renderPicture(
            left: Int,
            top: Int,
            sourceWidth: Int,
            sourceHeight: Int,
            maxEdge: Int,
            pixelAt: (Int, Int) -> Int,
        ): Bitmap {
            val limit = if (maxEdge > 0) maxEdge else 1920
            val step = max(1, max(sourceWidth, sourceHeight) / limit)
            val width = max(1, sourceWidth / step)
            val height = max(1, sourceHeight / step)
            val pixels = IntArray(width * height)
            var at = 0
            for (row in 0 until height) {
                val y = top + row * step
                for (column in 0 until width) {
                    val x = left + column * step
                    pixels[at++] = pixelAt(x, y)
                }
            }
            return Bitmap.createBitmap(pixels, width, height, Bitmap.Config.ARGB_8888)
        }

        /** Dolby Vision profile number (e.g. 5 or 8), or -1 when not Dolby Vision / unknown. */
        fun dvProfile(format: MediaFormat): Int {
            if (format.getString(MediaFormat.KEY_MIME) != "video/dolby-vision") return -1
            // Android passes the container's dvcC/dvvC box through as csd-2.
            val config = format.getByteBuffer("csd-2")
            if (config != null && config.remaining() > 2) {
                return (config.get(config.position() + 2).toInt() and 0xFF) ushr 1
            }
            if (!format.containsKey(MediaFormat.KEY_PROFILE)) return -1
            return when (format.getInteger(MediaFormat.KEY_PROFILE)) {
                CodecProfileLevel.DolbyVisionProfileDvheDtr -> 4
                CodecProfileLevel.DolbyVisionProfileDvheStn -> 5
                CodecProfileLevel.DolbyVisionProfileDvheDtb -> 7
                CodecProfileLevel.DolbyVisionProfileDvheSt -> 8
                else -> -1
            }
        }

        /** Whether a track, as MediaExtractor describes it, is Dolby Vision profile 5. */
        fun isProfile5(format: MediaFormat): Boolean = dvProfile(format) == 5

        /**
         * Whether a track is an HEVC-based Dolby Vision profile (4, 5, 7, or 8),
         * decodable in software via nextlib's FFmpeg HEVC decoder.
         */
        fun isHevcDolbyVision(format: MediaFormat): Boolean {
            val profile = dvProfile(format)
            return profile == 4 || profile == 5 || profile == 7 || profile == 8
        }

        /** The same track described as the HEVC stream it is. */
        fun hevcFormat(track: MediaFormat): MediaFormat {
            val hevc = MediaFormat.createVideoFormat(
                MediaFormat.MIMETYPE_VIDEO_HEVC,
                track.getInteger(MediaFormat.KEY_WIDTH),
                track.getInteger(MediaFormat.KEY_HEIGHT),
            )
            track.getByteBuffer("csd-0")?.let { hevc.setByteBuffer("csd-0", it.duplicate()) }
            if (track.containsKey(MediaFormat.KEY_MAX_INPUT_SIZE)) {
                hevc.setInteger(
                    MediaFormat.KEY_MAX_INPUT_SIZE,
                    track.getInteger(MediaFormat.KEY_MAX_INPUT_SIZE),
                )
            }
            hevc.setInteger(
                MediaFormat.KEY_COLOR_FORMAT,
                CodecCapabilities.COLOR_FormatYUV420Flexible,
            )
            return hevc
        }

        /**
         * A decoder for 10-bit HEVC, hardware first. Android's own software
         * HEVC decoder usually handles only 8 bits.
         */
        fun decoderName(): String? {
            val candidates = MediaCodecList(MediaCodecList.REGULAR_CODECS).codecInfos.filter { info ->
                if (info.isEncoder) return@filter false
                val type = info.supportedTypes.firstOrNull {
                    it.equals(MediaFormat.MIMETYPE_VIDEO_HEVC, ignoreCase = true)
                } ?: return@filter false
                info.getCapabilitiesForType(type).profileLevels.any {
                    it.profile == CodecProfileLevel.HEVCProfileMain10 ||
                        it.profile == CodecProfileLevel.HEVCProfileMain10HDR10
                }
            }.map { it.name }
            return candidates.firstOrNull {
                !it.startsWith("c2.android.", true) && !it.startsWith("OMX.google.", true)
            } ?: candidates.firstOrNull()
        }
    }
}
