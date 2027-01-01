package io.github.anilbeesetti.nextlib.media3ext.ffdecoder

import androidx.media3.common.C
import androidx.media3.common.ColorInfo
import androidx.media3.common.Format
import androidx.media3.common.MimeTypes
import java.nio.ByteBuffer

/**
 * Decode-one-picture access to nextlib's FFmpeg video decoder, for still frames that must not
 * take a hardware decoder away from the player. Some phones have only one, and opening a second
 * ends playback.
 *
 * In nextlib's package for the same reason as [FfmpegPcmDecoder]: [FfmpegVideoDecoder] is
 * package-private.
 */
@androidx.annotation.OptIn(androidx.media3.common.util.UnstableApi::class)
class FfmpegStillDecoder private constructor(
    private val decoder: FfmpegVideoDecoder,
) : AutoCloseable {

    /**
     * 8-bit 4:2:0 planes (Y, Cb, Cr). nextlib writes them in limited range whatever the
     * source's range was. Only valid inside the [decodeKeyframe] callback.
     */
    class Picture(
        val width: Int,
        val height: Int,
        val planes: Array<ByteBuffer>,
        val strides: IntArray,
    )

    /**
     * Decodes the keyframe in `data[0, size)` and hands it to [use]. Blocks while decoding.
     * Null when no picture comes out.
     */
    fun <T> decodeKeyframe(data: ByteBuffer, size: Int, use: (Picture) -> T): T? {
        if (size <= 0) return null
        val deadline = System.nanoTime() + TIMEOUT_NS
        decoder.flush()
        val input = awaitInputBuffer(deadline) ?: return null
        input.clear()
        input.ensureSpaceForWrite(size)
        val source = data.duplicate()
        source.position(0)
        source.limit(size)
        checkNotNull(input.data).put(source)
        input.flip()
        decoder.queueInputBuffer(input)
        // Ending the stream makes the decoder give up the picture it would otherwise hold back.
        val end = awaitInputBuffer(deadline) ?: return null
        end.clear()
        end.addFlag(C.BUFFER_FLAG_END_OF_STREAM)
        decoder.queueInputBuffer(end)

        var result: T? = null
        while (System.nanoTime() < deadline) {
            val output = decoder.dequeueOutputBuffer()
            if (output == null) {
                Thread.sleep(2)
                continue
            }
            try {
                if (output.isEndOfStream) return result
                val planes = output.yuvPlanes
                val strides = output.yuvStrides
                if (result == null && planes != null && strides != null &&
                    planes.size >= 3 && strides.size >= 3 &&
                    output.width > 0 && output.height > 0
                ) {
                    result = use(
                        Picture(
                            output.width,
                            output.height,
                            arrayOf(planes[0], planes[1], planes[2]),
                            strides,
                        ),
                    )
                }
            } finally {
                output.release()
            }
        }
        return result
    }

    private fun awaitInputBuffer(deadlineNs: Long): androidx.media3.decoder.DecoderInputBuffer? {
        while (System.nanoTime() < deadlineNs) {
            decoder.dequeueInputBuffer()?.let { return it }
            Thread.sleep(2)
        }
        return null
    }

    override fun close() = decoder.release()

    companion object {
        private const val TIMEOUT_NS = 5_000_000_000L

        /**
         * A decoder for an HEVC stream whose parameter sets (Annex B) are [parameterSets],
         * or null when nextlib's native library or HEVC decoder is not usable.
         *
         * Pass [colorInfo] for PQ/HDR10 streams so NextLib's `ffvideo.cpp` knows to
         * tone-map them to limited-range SDR BT.709 even if the SPS VUI omits transfer metadata.
         */
        fun hevc(
            width: Int,
            height: Int,
            parameterSets: ByteArray,
            colorInfo: ColorInfo? = null,
        ): FfmpegStillDecoder? {
            if (!FfmpegLibrary.supportsFormat(MimeTypes.VIDEO_H265)) return null
            val format = Format.Builder()
                .setSampleMimeType(MimeTypes.VIDEO_H265)
                .setWidth(width)
                .setHeight(height)
                .apply {
                    if (colorInfo != null) {
                        setColorInfo(colorInfo)
                    }
                    if (parameterSets.isNotEmpty()) {
                        setInitializationData(listOf(parameterSets))
                    }
                }
                .build()
            val decoder = try {
                FfmpegVideoDecoder(2, 2, 1 shl 20, 2, format)
            } catch (_: FfmpegDecoderException) {
                return null
            }
            decoder.setOutputMode(C.VIDEO_OUTPUT_MODE_YUV)
            return FfmpegStillDecoder(decoder)
        }

        /**
         * A software FFmpeg video decoder for [format], or null when nextlib's
         * native library or decoder for its MIME type is not usable. Rotation
         * is stripped so callers can rotate after scaling down.
         */
        fun forFormat(format: Format): FfmpegStillDecoder? {
            val mime = format.sampleMimeType ?: return null
            if (!FfmpegLibrary.supportsFormat(mime)) return null
            val unrotated = if (format.rotationDegrees != 0) {
                format.buildUpon().setRotationDegrees(0).build()
            } else {
                format
            }
            val decoder = try {
                FfmpegVideoDecoder(2, 2, 1 shl 20, 2, unrotated)
            } catch (_: FfmpegDecoderException) {
                return null
            }
            decoder.setOutputMode(C.VIDEO_OUTPUT_MODE_YUV)
            return FfmpegStillDecoder(decoder)
        }
    }
}
