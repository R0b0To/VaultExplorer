package com.aeidolon.vaultexplorer.engine.dolbyvision

import android.content.Context
import android.media.MediaFormat
import android.os.Handler
import android.view.Surface
import androidx.media3.common.Format
import androidx.media3.common.MimeTypes
import androidx.media3.decoder.DecoderInputBuffer
import androidx.media3.exoplayer.DecoderReuseEvaluation
import androidx.media3.exoplayer.FormatHolder
import androidx.media3.exoplayer.Renderer
import androidx.media3.exoplayer.mediacodec.MediaCodecAdapter
import androidx.media3.exoplayer.mediacodec.MediaCodecInfo
import androidx.media3.exoplayer.mediacodec.MediaCodecSelector
import androidx.media3.exoplayer.video.MediaCodecVideoRenderer
import androidx.media3.exoplayer.video.VideoRendererEventListener
import java.util.TreeMap
import kotlin.math.max
import kotlin.math.roundToInt

/**
 * A [MediaCodecVideoRenderer] that also plays Dolby Vision profile 5.
 *
 * Media3 falls back to a plain HEVC decoder only for the Dolby Vision profiles
 * whose base layer is ordinary video. Profile 5's is not, so on a device with
 * no Dolby Vision decoder the track is dropped and only the audio plays. Here
 * it is decoded as HEVC and colour-converted by [DolbyVisionSurfaceBridge]
 * using the metadata carried with every frame. All other formats pass straight
 * through. Everything here runs on the playback thread.
 *
 * @param sizeOutput asked to size an output surface's buffers before frames are
 *   drawn into it, for surfaces that have no size of their own.
 */
@androidx.annotation.OptIn(androidx.media3.common.util.UnstableApi::class)
internal open class DolbyVisionVideoRenderer(
    context: Context,
    mediaCodecSelector: MediaCodecSelector,
    allowedJoiningTimeMs: Long,
    enableDecoderFallback: Boolean,
    eventHandler: Handler?,
    eventListener: VideoRendererEventListener?,
    maxDroppedFramesBeforeNotify: Int,
    private val sizeOutput: (Surface, Int, Int) -> Unit,
) : MediaCodecVideoRenderer(
    context,
    mediaCodecSelector,
    allowedJoiningTimeMs,
    enableDecoderFallback,
    eventHandler,
    eventListener,
    maxDroppedFramesBeforeNotify,
) {
    /** The surface the player asked for; the decoder sees the bridge's instead. */
    private var output: Surface? = null
    private var bridge: DolbyVisionSurfaceBridge? = null
    private var width = 0
    private var height = 0

    /** Metadata of queued frames by buffer timestamp, until they are released. */
    private val metadata = TreeMap<Long, DolbyVisionRpu>()

    private fun needsConversion(format: Format): Boolean =
        isProfile5(format) && DolbyVisionSurfaceBridge.isSupported

    /** What the decoder is told about [format]: an HEVC Main 10 stream of unstated colour. */
    private fun decodable(format: Format): Format =
        if (!needsConversion(format)) {
            format
        } else {
            format.buildUpon()
                .setSampleMimeType(MimeTypes.VIDEO_H265)
                // Only the profile matters; size and rate are checked separately.
                .setCodecs("hvc1.2.4.L93.B0")
                .setColorInfo(null)
                .build()
        }

    override fun supportsFormat(mediaCodecSelector: MediaCodecSelector, format: Format): Int =
        super.supportsFormat(mediaCodecSelector, decodable(format))

    override fun getDecoderInfos(
        mediaCodecSelector: MediaCodecSelector,
        format: Format,
        requiresSecureDecoder: Boolean,
    ): List<MediaCodecInfo> =
        super.getDecoderInfos(mediaCodecSelector, decodable(format), requiresSecureDecoder)

    override fun getMediaFormat(
        format: Format,
        codecMimeType: String,
        codecMaxValues: MediaCodecVideoRenderer.CodecMaxValues,
        codecOperatingRate: Float,
        deviceNeedsNoPostProcessWorkaround: Boolean,
        tunnelingAudioSessionId: Int,
    ): MediaFormat = super.getMediaFormat(
        decodable(format),
        codecMimeType,
        codecMaxValues,
        codecOperatingRate,
        deviceNeedsNoPostProcessWorkaround,
        tunnelingAudioSessionId,
    )

    override fun onInputFormatChanged(formatHolder: FormatHolder): DecoderReuseEvaluation? {
        // Before super, which may create the decoder with whatever surface is set.
        formatHolder.format?.let { format ->
            if (needsConversion(format)) startConversion(format) else stopConversion()
        }
        return super.onInputFormatChanged(formatHolder)
    }

    override fun handleMessage(messageType: Int, message: Any?) {
        if (messageType != Renderer.MSG_SET_VIDEO_OUTPUT) {
            super.handleMessage(messageType, message)
            return
        }
        output = message as? Surface
        if (bridge == null) super.handleMessage(messageType, message) else connectOutput()
    }

    private fun startConversion(format: Format) {
        // Frames are converted per output pixel, so 4K input is drawn at most
        // MAX_LONG_SIDE wide to keep up with 60 fps on a phone GPU.
        val turned = format.rotationDegrees == 90 || format.rotationDegrees == 270
        val w = format.width.takeIf { it > 0 } ?: MAX_LONG_SIDE
        val h = format.height.takeIf { it > 0 } ?: (MAX_LONG_SIDE * 9 / 16)
        val scale = (MAX_LONG_SIDE.toFloat() / max(w, h)).coerceAtMost(1f)
        width = ((if (turned) h else w) * scale).roundToInt()
        height = ((if (turned) w else h) * scale).roundToInt()
        if (bridge == null) bridge = DolbyVisionSurfaceBridge()
        connectOutput()
    }

    private fun connectOutput() {
        val bridge = bridge ?: return
        val surface = output
        // Let go of the old surface first: it can only have one producer.
        bridge.setOutput(null)
        // Also when unchanged: it makes the base class report size and first frame again.
        super.handleMessage(Renderer.MSG_SET_VIDEO_OUTPUT, surface?.let { bridge.inputSurface })
        if (surface != null) {
            sizeOutput(surface, width, height)
            bridge.setOutput(surface)
        }
    }

    private fun stopConversion() {
        val old = bridge ?: return
        bridge = null
        metadata.clear()
        try {
            old.setOutput(null)
            super.handleMessage(Renderer.MSG_SET_VIDEO_OUTPUT, output)
        } finally {
            old.release()
        }
    }

    override fun onQueueInputBuffer(buffer: DecoderInputBuffer) {
        if (bridge != null) {
            val data = buffer.data
            if (data != null) {
                DolbyVisionRpu.fromAccessUnit(data)?.let {
                    if (metadata.size > 256) metadata.clear() // left over from seeks
                    metadata[buffer.timeUs] = it
                }
            }
        }
        super.onQueueInputBuffer(buffer)
    }

    override fun renderOutputBufferV21(
        codec: MediaCodecAdapter,
        index: Int,
        presentationTimeUs: Long,
        releaseTimeNs: Long,
    ) {
        bridge?.let { bridge ->
            val queuedTimeUs = presentationTimeUs + getOutputStreamOffsetUs()
            metadata.floorEntry(queuedTimeUs)?.let { bridge.expectFrame(releaseTimeNs, it.value) }
            metadata.headMap(queuedTimeUs).clear()
        }
        super.renderOutputBufferV21(codec, index, presentationTimeUs, releaseTimeNs)
    }

    override fun onReset() {
        super.onReset()
        stopConversion()
    }

    override fun onRelease() {
        super.onRelease()
        stopConversion()
    }

    companion object {
        private const val MAX_LONG_SIDE = 1920

        fun isProfile5(format: Format): Boolean {
            if (format.sampleMimeType != MimeTypes.VIDEO_DOLBY_VISION) return false
            val codecs = format.codecs ?: return false
            return codecs.startsWith("dvhe.05") || codecs.startsWith("dvh1.05")
        }
    }
}
