package com.aeidolon.vaultexplorer.engine

import android.net.Uri
import androidx.media3.common.C
import androidx.media3.common.ParserException
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.common.Tracks
import androidx.media3.extractor.Extractor
import androidx.media3.extractor.ExtractorInput
import androidx.media3.extractor.ExtractorOutput
import androidx.media3.extractor.ExtractorsFactory
import androidx.media3.extractor.PositionHolder
import io.github.anilbeesetti.nextlib.media3ext.ffdecoder.FfmpegLibrary
import java.io.IOException

/**
 * Thrown by [FfmpegFallbackGuardExtractor] on ExoPlayer's loader thread when a
 * container is known to fail silently or mis-parse under Media3's bundled
 * extractors, telling [NativePlayerManager] to switch straight to NextLib's
 * `FfmpegMediaSourceFactory` without a lenient Media3 retry.
 *
 * Extending [ParserException] ensures `DefaultLoadErrorHandlingPolicy` treats
 * this as non-retryable and delivers it immediately to `onPlayerError`.
 */
@androidx.annotation.OptIn(androidx.media3.common.util.UnstableApi::class)
class RequiresFfmpegExtractorException(val reason: String) :
    ParserException(reason, null, /* contentIsMalformed= */ false, C.DATA_TYPE_MEDIA)

/**
 * Pure container-header sniffers and error classifiers deciding when playback
 * should fall back to NextLib's `FfmpegMediaSourceFactory`.
 */
@androidx.annotation.OptIn(androidx.media3.common.util.UnstableApi::class)
object FfmpegFallbackProbe {
    private const val HEADER_PEEK_BYTES = 16
    internal const val MAX_AVI_HEADER_PEEK_BYTES = 16 * 1024
    private const val MAX_AVI_LIST_DEPTH = 4
    private const val MAX_CAUSE_DEPTH = 10

    // Standard ASF Header Object GUID: 75B22630-668E-11CF-A6D9-00AA0062CE6C.
    private val ASF_HEADER_GUID = byteArrayOf(
        0x30, 0x26, 0xB2.toByte(), 0x75,
        0x8E.toByte(), 0x66, 0xCF.toByte(), 0x11,
        0xA6.toByte(), 0xD9.toByte(), 0x00, 0xAA.toByte(),
        0x00, 0x62, 0xCE.toByte(), 0x6C,
    )

    private const val FOURCC_RIFF = 0x52494646 // "RIFF"
    private const val FOURCC_AVI = 0x41564920  // "AVI "
    private const val FOURCC_LIST = 0x4C495354 // "LIST"
    private const val FOURCC_HDRL = 0x6864726C // "hdrl"
    private const val FOURCC_STRL = 0x7374726C // "strl"
    private const val FOURCC_MOVI = 0x6D6F7669 // "movi"
    private const val FOURCC_STRH = 0x73747268 // "strh"
    private const val FOURCC_VIDS = 0x76696473 // "vids"
    private const val FOURCC_AUDS = 0x61756473 // "auds"

    private const val STRH_MIN_SIZE = 36L
    private const val STRH_LENGTH_OFFSET = 32
    private const val AVI_CHUNK_READER_CLASS = "androidx.media3.extractor.avi.ChunkReader"
    // NextLib's ffextractor.cpp calls fail(env, avcodec_get_name(codec_id)) with error=0,
    // which formats as "<codec_name>: " and is wrapped by FfmpegProgressiveMediaExtractor.init()
    // in ParserException.createForMalformedContainer("FFmpeg could not probe media", ...).
    private val FFMPEG_CODEC_NAME_ERROR_REGEX = Regex("""^([a-z0-9_-]+):\s*$""")

    /**
     * Inspects the start of [input] without consuming bytes and returns a short
     * reason string if the stream should bypass Media3's bundled extractors and
     * go straight to FFmpeg, or `null` otherwise.
     */
    fun detectReason(input: ExtractorInput): String? {
        val header = ByteArray(HEADER_PEEK_BYTES)
        if (!input.peekFully(header, 0, 12, /* allowEndOfInput= */ true)) {
            input.resetPeekPosition()
            return null
        }
        if (isMpegPsHeader(header, 12)) {
            input.resetPeekPosition()
            return "MPEG-PS container"
        }
        if (matchesAsfPrefix(header)) {
            val isAsf = input.peekFully(header, 12, 4, /* allowEndOfInput= */ true) &&
                isAsfHeader(header, 16)
            input.resetPeekPosition()
            return if (isAsf) "ASF/WMV container" else null
        }
        if (isAviRiffHeader(header, 12)) {
            input.resetPeekPosition()
            val probe = peekUpTo(input, MAX_AVI_HEADER_PEEK_BYTES)
            input.resetPeekPosition()
            if (hasZeroLengthAviStream(probe)) {
                return "AVI stream with zero dwLength"
            }
            return null
        }
        input.resetPeekPosition()
        return null
    }

    /** MPEG-PS pack start code (`00 00 01 BA`). Media3's Mp3Extractor otherwise hijacks `.mpg`. */
    fun isMpegPsHeader(bytes: ByteArray, length: Int = bytes.size): Boolean =
        length >= 4 &&
            bytes[0] == 0x00.toByte() &&
            bytes[1] == 0x00.toByte() &&
            bytes[2] == 0x01.toByte() &&
            bytes[3] == 0xBA.toByte()

    /** ASF/WMV header GUID (Media3 has no ASF extractor). */
    fun isAsfHeader(bytes: ByteArray, length: Int = bytes.size): Boolean {
        if (length < ASF_HEADER_GUID.size) return false
        for (i in ASF_HEADER_GUID.indices) {
            if (bytes[i] != ASF_HEADER_GUID[i]) return false
        }
        return true
    }

    fun isAviRiffHeader(bytes: ByteArray, length: Int = bytes.size): Boolean =
        length >= 12 &&
            readFourCc(bytes, 0) == FOURCC_RIFF &&
            readFourCc(bytes, 8) == FOURCC_AVI

    /**
     * Walks the `hdrl`/`strl` lists inside an AVI header prefix and returns
     * `true` if any video or audio `strh` chunk reports `dwLength == 0`.
     * Media3's `AviExtractor` leaves duration at 0:00 and divides by zero in
     * `ChunkReader.getChunkTimestampUs` on seek for such streams.
     */
    fun hasZeroLengthAviStream(bytes: ByteArray, length: Int = bytes.size): Boolean {
        if (!isAviRiffHeader(bytes, length)) return false
        return scanAviList(bytes, start = 12, end = length, depth = 0)
    }

    fun isFfmpegExtractorRequiredError(error: Throwable): Boolean {
        var cause: Throwable? = error
        var depth = 0
        while (cause != null && depth < MAX_CAUSE_DEPTH) {
            if (cause is RequiresFfmpegExtractorException) return true
            cause = cause.cause
            depth++
        }
        return false
    }

    /**
     * Matches Media3's `AviExtractor` / `ChunkReader` divide-by-zero crash on
     * seeks when `strh.dwLength == 0` (including files whose `hdrl` exceeded
     * [MAX_AVI_HEADER_PEEK_BYTES]).
     */
    fun isAviChunkReaderDivideByZero(errorCode: Int, error: Throwable): Boolean {
        if (errorCode != PlaybackException.ERROR_CODE_UNSPECIFIED &&
            errorCode != PlaybackException.ERROR_CODE_FAILED_RUNTIME_CHECK
        ) {
            return false
        }
        var cause: Throwable? = error
        var depth = 0
        while (cause != null && depth < MAX_CAUSE_DEPTH) {
            if (cause is ArithmeticException &&
                cause.stackTrace.any { it.className.startsWith(AVI_CHUNK_READER_CLASS) }
            ) {
                return true
            }
            cause = cause.cause
            depth++
        }
        return false
    }

    /** True when Media3 finished preparing or ended with zero track groups. */
    fun isZeroTracksFallbackEligible(
        playbackState: Int,
        mediaItemCount: Int,
        trackGroupCount: Int,
    ): Boolean =
        (playbackState == Player.STATE_READY || playbackState == Player.STATE_ENDED) &&
            mediaItemCount > 0 &&
            trackGroupCount == 0

    /**
     * True when [tracks] contains at least one video group and none of them are
     * selected or decodable by any registered renderer (for example AV1 DV
     * Profile 10 without a matching decoder, or an unsupported codec paired
     * with a playable audio track).
     *
     * Tracks reported as [C.FORMAT_EXCEEDS_CAPABILITIES] (such as 4K@60fps on a
     * decoder rated for 4K@30fps, e.g. Dolby Vision Profile 5) are still
     * selected and decoded by ExoPlayer's `MediaCodecVideoRenderer`, so they
     * must not trigger a fallback to NextLib's FFmpeg demuxer (which rejects
     * HDR/Dolby Vision metadata).
     */
    fun hasNoSupportedVideoTrack(tracks: Tracks): Boolean {
        var sawVideo = false
        for (group in tracks.groups) {
            if (group.type != C.TRACK_TYPE_VIDEO) continue
            sawVideo = true
            if (group.isSelected || group.isSupported) return false
            for (i in 0 until group.length) {
                val support = group.getTrackSupport(i)
                if (support == C.FORMAT_HANDLED || support == C.FORMAT_EXCEEDS_CAPABILITIES) {
                    return false
                }
            }
        }
        return sawVideo
    }

    /**
     * Extracts the FFmpeg codec name when NextLib rejected an unsupported stream
     * (e.g. `IOException("mjpeg: ")`, `IOException("msmpeg4v3: ")`, `IOException("wmv3: ")`),
     * or `null` for any other error.
     */
    fun findUnsupportedCodecName(error: Throwable): String? {
        var cause: Throwable? = error
        var depth = 0
        while (cause != null && depth < MAX_CAUSE_DEPTH) {
            if (cause is IOException && cause !is ParserException) {
                val msg = cause.message
                if (msg != null) {
                    val match = FFMPEG_CODEC_NAME_ERROR_REGEX.matchEntire(msg)
                    if (match != null) return match.groupValues[1]
                }
            }
            cause = cause.cause
            depth++
        }
        return null
    }

    /**
     * True when [error] represents an unsupported container or codec rather than
     * genuinely corrupt/truncated bytes.
     */
    fun isUnsupportedFormatError(errorCode: Int, error: Throwable): Boolean {
        if (errorCode == PlaybackException.ERROR_CODE_PARSING_CONTAINER_UNSUPPORTED ||
            errorCode == PlaybackException.ERROR_CODE_DECODING_FORMAT_UNSUPPORTED
        ) {
            return true
        }
        if (findUnsupportedCodecName(error) != null) return true
        var cause: Throwable? = error
        var depth = 0
        while (cause != null && depth < MAX_CAUSE_DEPTH) {
            if (cause is ParserException && !cause.contentIsMalformed) return true
            if (cause is IOException && cause !is ParserException &&
                cause.message?.contains("not supported by FFmpeg extraction", ignoreCase = true) == true
            ) {
                return true
            }
            cause = cause.cause
            depth++
        }
        return false
    }

    /** User-facing message for terminal playback failures. */
    fun playbackErrorMessage(errorCode: Int, error: Throwable, isContainerParseError: Boolean): String {
        val codec = findUnsupportedCodecName(error)
        if (codec != null) {
            return "This video format isn't supported ($codec)."
        }
        if (isUnsupportedFormatError(errorCode, error)) {
            return "This video format isn't supported."
        }
        if (isContainerParseError) {
            return "This file is damaged or incomplete and can't be played."
        }
        return error.message ?: "Unknown playback error"
    }

    private fun matchesAsfPrefix(bytes: ByteArray): Boolean =
        bytes[0] == ASF_HEADER_GUID[0] &&
            bytes[1] == ASF_HEADER_GUID[1] &&
            bytes[2] == ASF_HEADER_GUID[2] &&
            bytes[3] == ASF_HEADER_GUID[3]

    private fun peekUpTo(input: ExtractorInput, maxBytes: Int): ByteArray {
        val streamLen = input.length
        val target = if (streamLen != C.LENGTH_UNSET.toLong() && streamLen >= 0L) {
            minOf(maxBytes.toLong(), streamLen).toInt()
        } else {
            maxBytes
        }
        val buffer = ByteArray(target)
        var total = 0
        while (total < target) {
            val read = input.peek(buffer, total, target - total)
            if (read == C.RESULT_END_OF_INPUT || read <= 0) break
            total += read
        }
        return if (total == buffer.size) buffer else buffer.copyOf(total)
    }

    private fun scanAviList(bytes: ByteArray, start: Int, end: Int, depth: Int): Boolean {
        if (depth >= MAX_AVI_LIST_DEPTH) return false
        var pos = start
        while (pos + 8 <= end) {
            val id = readFourCc(bytes, pos)
            val size = readUint32LE(bytes, pos + 4)
            val bodyStart = pos + 8
            val paddedSize = size + (size and 1L)
            if (id == FOURCC_LIST) {
                if (bodyStart + 4 > end || size < 4L) return false
                val listType = readFourCc(bytes, bodyStart)
                if (listType == FOURCC_MOVI) return false
                val listEnd = minOf(end.toLong(), bodyStart.toLong() + paddedSize).toInt()
                if (listType == FOURCC_HDRL || listType == FOURCC_STRL) {
                    if (scanAviList(bytes, bodyStart + 4, listEnd, depth + 1)) {
                        return true
                    }
                }
                val next = bodyStart.toLong() + paddedSize
                if (next <= pos.toLong() || next > end.toLong()) return false
                pos = next.toInt()
            } else if (id == FOURCC_STRH) {
                if (size >= STRH_MIN_SIZE && bodyStart + STRH_MIN_SIZE.toInt() <= end) {
                    val fccType = readFourCc(bytes, bodyStart)
                    if (fccType == FOURCC_VIDS || fccType == FOURCC_AUDS) {
                        val dwLength = readUint32LE(bytes, bodyStart + STRH_LENGTH_OFFSET)
                        if (dwLength == 0L) return true
                    }
                }
                val next = bodyStart.toLong() + paddedSize
                if (next <= pos.toLong() || next > end.toLong()) return false
                pos = next.toInt()
            } else {
                val next = bodyStart.toLong() + paddedSize
                if (next <= pos.toLong() || next > end.toLong()) return false
                pos = next.toInt()
            }
        }
        return false
    }

    private fun readFourCc(bytes: ByteArray, offset: Int): Int =
        ((bytes[offset].toInt() and 0xFF) shl 24) or
            ((bytes[offset + 1].toInt() and 0xFF) shl 16) or
            ((bytes[offset + 2].toInt() and 0xFF) shl 8) or
            (bytes[offset + 3].toInt() and 0xFF)

    private fun readUint32LE(bytes: ByteArray, offset: Int): Long =
        (bytes[offset].toLong() and 0xFFL) or
            ((bytes[offset + 1].toLong() and 0xFFL) shl 8) or
            ((bytes[offset + 2].toLong() and 0xFFL) shl 16) or
            ((bytes[offset + 3].toLong() and 0xFFL) shl 24)
}

/**
 * Sentinel [Extractor] placed ahead of Media3's bundled extractors. It only
 * matches containers identified by [FfmpegFallbackProbe.detectReason] (and only
 * when NextLib's native library is available) and immediately throws
 * [RequiresFfmpegExtractorException] so [NativePlayerManager] switches to
 * `FfmpegMediaSourceFactory` off the main thread without starting any codec.
 */
@androidx.annotation.OptIn(androidx.media3.common.util.UnstableApi::class)
class FfmpegFallbackGuardExtractor(
    private val isAvailable: () -> Boolean = { FfmpegLibrary.isAvailable() },
) : Extractor {
    private var detectedReason: String? = null

    override fun sniff(input: ExtractorInput): Boolean {
        if (!isAvailable()) return false
        val reason = FfmpegFallbackProbe.detectReason(input)
        detectedReason = reason
        return reason != null
    }

    override fun init(output: ExtractorOutput) {
        // Nothing to initialize: read() immediately hands off to FFmpeg extraction.
    }

    override fun read(input: ExtractorInput, seekPosition: PositionHolder): Int {
        throw RequiresFfmpegExtractorException(detectedReason ?: "Container requires FFmpeg extraction")
    }

    override fun seek(position: Long, timeUs: Long) {
        // Nothing to reset.
    }

    override fun release() {
        // Nothing to release.
    }
}

/**
 * Puts [FfmpegFallbackGuardExtractor] in front of [delegate]'s extractors so it
 * runs before loose sniffers such as `Mp3Extractor`. Configure [delegate]
 * before wrapping it: setter methods are not forwarded.
 */
@androidx.annotation.OptIn(androidx.media3.common.util.UnstableApi::class)
class FfmpegFallbackGuardExtractorsFactory(
    private val delegate: ExtractorsFactory,
    private val isAvailable: () -> Boolean = { FfmpegLibrary.isAvailable() },
) : ExtractorsFactory {

    override fun createExtractors(): Array<Extractor> =
        arrayOf<Extractor>(FfmpegFallbackGuardExtractor(isAvailable)) + delegate.createExtractors()

    override fun createExtractors(
        uri: Uri,
        responseHeaders: Map<String, List<String>>,
    ): Array<Extractor> =
        arrayOf<Extractor>(FfmpegFallbackGuardExtractor(isAvailable)) +
            delegate.createExtractors(uri, responseHeaders)
}
