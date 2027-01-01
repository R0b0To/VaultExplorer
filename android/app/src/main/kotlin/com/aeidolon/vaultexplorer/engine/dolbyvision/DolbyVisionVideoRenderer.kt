package com.aeidolon.vaultexplorer.engine.dolbyvision

import android.content.Context
import android.media.MediaFormat
import android.os.Handler
import android.view.Surface
import androidx.media3.common.C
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
 * A [MediaCodecVideoRenderer] that also converts Dolby Vision profile 5,
 * HDR10/PQ (including Dolby Vision profile 8.1), and HLG (including profile 8.4)
 * into SDR BT.709 for Flutter's `SurfaceTexture` output.
 *
 * Media3 falls back to a plain HEVC decoder only for the Dolby Vision profiles
 * whose base layer is ordinary video. Profile 5's is not, and Flutter's
 * `SurfaceTexture` treats PQ/HLG buffers as unconverted SDR (washed out / grey).
 * Here all three are routed through [DolbyVisionSurfaceBridge] when
 * `GL_EXT_YUV_target` is available. Everything here runs on the playback thread.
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
    private var activeMode: Int = -1
    private var width = 0
    private var height = 0

    /** Metadata of queued frames by buffer timestamp, until they are released. */
    private val metadata = TreeMap<Long, DolbyVisionRpu>()

    private fun conversionMode(format: Format): Int? {
        if (!DolbyVisionSurfaceBridge.isSupported) return null
        if (isProfile5(format)) return DolbyVisionSurfaceBridge.MODE_DV_P5
        return when (format.colorInfo?.colorTransfer) {
            C.COLOR_TRANSFER_ST2084 -> DolbyVisionSurfaceBridge.MODE_PQ
            C.COLOR_TRANSFER_HLG -> DolbyVisionSurfaceBridge.MODE_HLG
            else -> null
        }
    }

    /**
     * What the decoder is told about [format]:
     *  - HEVC-based Dolby Vision streams being converted by the bridge are opened
     *    as HEVC Main 10 so a vendor DV decoder cannot alter the signal before the
     *    shader tone-maps it.
     *  - AV1-based Dolby Vision profile 10 streams (`dav1.10`) with an HDR10/HLG
     *    base layer are opened as plain AV1 so devices without a dedicated DV
     *    profile 10 decoder can use their hardware or dav1d AV1 decoder while the
     *    bridge tone-maps the frame.
     */
    private fun decodable(format: Format): Format {
        if (conversionMode(format) == null) return format
        return when {
            isHevcDolbyVision(format) -> format.buildUpon()
                .setSampleMimeType(MimeTypes.VIDEO_H265)
                // Only the profile matters; size and rate are checked separately.
                .setCodecs("hvc1.2.4.L93.B0")
                .setColorInfo(null)
                .build()
            isAv1DolbyVisionProfile10(format) -> format.buildUpon()
                .setSampleMimeType(MimeTypes.VIDEO_AV1)
                // Clear codecs so MediaCodecSelector matches AV1 decoders that
                // advertise Main10HDR10 rather than plain Main10 when colorInfo is unset.
                .setCodecs(null)
                .setColorInfo(null)
                .build()
            else -> format
        }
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
            val mode = conversionMode(format)
            if (mode != null) startConversion(format, mode) else stopConversion()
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

    private fun startConversion(format: Format, mode: Int) {
        // Frames are converted per output pixel, so 4K input is drawn at most
        // MAX_LONG_SIDE wide to keep up with 60 fps on a phone GPU.
        val turned = format.rotationDegrees == 90 || format.rotationDegrees == 270
        val w = format.width.takeIf { it > 0 } ?: MAX_LONG_SIDE
        val h = format.height.takeIf { it > 0 } ?: (MAX_LONG_SIDE * 9 / 16)
        val scale = (MAX_LONG_SIDE.toFloat() / max(w, h)).coerceAtMost(1f)
        width = ((if (turned) h else w) * scale).roundToInt()
        height = ((if (turned) w else h) * scale).roundToInt()
        val limitedRange = format.colorInfo?.colorRange != C.COLOR_RANGE_FULL
        val peakPq = when (mode) {
            DolbyVisionSurfaceBridge.MODE_PQ ->
                DolbyVisionColor.peakPqFromHdrStaticInfo(format.colorInfo?.hdrStaticInfo)
            DolbyVisionSurfaceBridge.MODE_HLG -> DolbyVisionColor.PQ_1000_NITS
            else -> DolbyVisionRpu.DEFAULT.peakPq
        }
        activeMode = mode
        if (mode != DolbyVisionSurfaceBridge.MODE_DV_P5) metadata.clear()
        val activeBridge = bridge ?: DolbyVisionSurfaceBridge().also { bridge = it }
        activeBridge.configure(mode, limitedRange, peakPq)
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
        activeMode = -1
        metadata.clear()
        try {
            old.setOutput(null)
            super.handleMessage(Renderer.MSG_SET_VIDEO_OUTPUT, output)
        } finally {
            old.release()
        }
    }

    override fun onQueueInputBuffer(buffer: DecoderInputBuffer) {
        if (bridge != null && activeMode == DolbyVisionSurfaceBridge.MODE_DV_P5) {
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
        if (activeMode == DolbyVisionSurfaceBridge.MODE_DV_P5) {
            bridge?.let { bridge ->
                val queuedTimeUs = presentationTimeUs + getOutputStreamOffsetUs()
                metadata.floorEntry(queuedTimeUs)?.let { bridge.expectFrame(releaseTimeNs, it.value) }
                metadata.headMap(queuedTimeUs).clear()
            }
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

        private fun isHevcDolbyVision(format: Format): Boolean {
            if (format.sampleMimeType != MimeTypes.VIDEO_DOLBY_VISION) return false
            val codecs = format.codecs ?: return false
            return codecs.startsWith("dvhe.04") || codecs.startsWith("dvh1.04") ||
                codecs.startsWith("dvhe.05") || codecs.startsWith("dvh1.05") ||
                codecs.startsWith("dvhe.07") || codecs.startsWith("dvh1.07") ||
                codecs.startsWith("dvhe.08") || codecs.startsWith("dvh1.08")
        }

        private fun isAv1DolbyVisionProfile10(format: Format): Boolean {
            if (format.sampleMimeType != MimeTypes.VIDEO_DOLBY_VISION) return false
            val codecs = format.codecs ?: return false
            return codecs.startsWith("dav1.10")
        }
    }
}
