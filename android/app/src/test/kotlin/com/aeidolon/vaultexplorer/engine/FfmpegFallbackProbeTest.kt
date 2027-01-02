package com.aeidolon.vaultexplorer.engine

import androidx.media3.common.C
import androidx.media3.common.Format
import androidx.media3.common.MimeTypes
import androidx.media3.common.ParserException
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.common.TrackGroup
import androidx.media3.common.Tracks
import androidx.media3.extractor.ExtractorInput
import androidx.media3.extractor.PositionHolder
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import java.io.ByteArrayOutputStream
import java.io.EOFException
import java.io.IOException
import java.nio.ByteBuffer
import java.nio.ByteOrder

@RunWith(RobolectricTestRunner::class)
@androidx.annotation.OptIn(androidx.media3.common.util.UnstableApi::class)
class FfmpegFallbackProbeTest {

    @Test
    fun detectsMpegPsPackHeader() {
        val mpeg = byteArrayOf(0x00, 0x00, 0x01, 0xBA.toByte(), 0x21, 0x00, 0x01, 0x00, 0x01, 0x80.toByte(), 0x1B, 0x91.toByte())
        assertTrue(FfmpegFallbackProbe.isMpegPsHeader(mpeg))
        assertEquals("MPEG-PS container", FfmpegFallbackProbe.detectReason(FakeExtractorInput(mpeg)))
    }

    @Test
    fun detectsAsfHeaderAndRejectsNearMiss() {
        val asf = byteArrayOf(
            0x30, 0x26, 0xB2.toByte(), 0x75,
            0x8E.toByte(), 0x66, 0xCF.toByte(), 0x11,
            0xA6.toByte(), 0xD9.toByte(), 0x00, 0xAA.toByte(),
            0x00, 0x62, 0xCE.toByte(), 0x6C,
        )
        assertTrue(FfmpegFallbackProbe.isAsfHeader(asf))
        assertEquals("ASF/WMV container", FfmpegFallbackProbe.detectReason(FakeExtractorInput(asf)))

        val nearMiss = asf.copyOf().also { it[15] = 0x6D }
        assertFalse(FfmpegFallbackProbe.isAsfHeader(nearMiss))
        assertNull(FfmpegFallbackProbe.detectReason(FakeExtractorInput(nearMiss)))
    }

    @Test
    fun detectsZeroLengthAudioOrVideoAviStream() {
        val zeroAudio = buildAvi(
            chunk("JUNK", ByteArray(5)), // odd size verifies RIFF padding
            list("hdrl",
                list("strl", strh("vids", "XVID", length = 450)),
                list("strl", strh("auds", "\u0000\u0000\u0000\u0000", length = 0)),
            ),
            list("movi", chunk("00dc", ByteArray(16))),
        )
        assertTrue(FfmpegFallbackProbe.hasZeroLengthAviStream(zeroAudio))
        assertEquals("AVI stream with zero dwLength", FfmpegFallbackProbe.detectReason(FakeExtractorInput(zeroAudio)))

        val zeroVideo = buildAvi(
            list("hdrl",
                list("strl", strh("vids", "XVID", length = 0)),
            ),
        )
        assertTrue(FfmpegFallbackProbe.hasZeroLengthAviStream(zeroVideo))
    }

    @Test
    fun ignoresValidAviAndZeroLengthAfterMovi() {
        val valid = buildAvi(
            list("hdrl",
                list("strl", strh("vids", "XVID", length = 450)),
                list("strl", strh("auds", "\u0000\u0000\u0000\u0000", length = 480374)),
            ),
            list("movi", strh("auds", "\u0000\u0000\u0000\u0000", length = 0)),
        )
        assertFalse(FfmpegFallbackProbe.hasZeroLengthAviStream(valid))
        assertNull(FfmpegFallbackProbe.detectReason(FakeExtractorInput(valid)))
    }

    @Test
    fun handlesShortOrTruncatedInputWithoutThrowing() {
        assertNull(FfmpegFallbackProbe.detectReason(FakeExtractorInput(byteArrayOf(0x00, 0x00))))
        val truncatedAvi = buildAvi(list("hdrl", list("strl", strh("vids", "XVID", length = 10)))).copyOf(24)
        assertFalse(FfmpegFallbackProbe.hasZeroLengthAviStream(truncatedAvi))
        assertNull(FfmpegFallbackProbe.detectReason(FakeExtractorInput(truncatedAvi)))
    }

    @Test
    fun guardExtractorRespectsAvailabilityAndThrowsParserException() {
        val mpeg = byteArrayOf(0x00, 0x00, 0x01, 0xBA.toByte(), 0, 0, 0, 0, 0, 0, 0, 0)
        val disabled = FfmpegFallbackGuardExtractor(isAvailable = { false })
        assertFalse(disabled.sniff(FakeExtractorInput(mpeg)))

        val enabled = FfmpegFallbackGuardExtractor(isAvailable = { true })
        assertTrue(enabled.sniff(FakeExtractorInput(mpeg)))
        val thrown = runCatching { enabled.read(FakeExtractorInput(mpeg), PositionHolder()) }.exceptionOrNull()
        assertTrue(thrown is RequiresFfmpegExtractorException)
        assertTrue(FfmpegFallbackProbe.isFfmpegExtractorRequiredError(RuntimeException(thrown)))
    }

    @Test
    fun detectsAviChunkReaderDivideByZeroOnly() {
        val divZero = ArithmeticException("/ by zero").apply {
            stackTrace = arrayOf(
                StackTraceElement("androidx.media3.extractor.avi.ChunkReader", "getChunkTimestampUs", "ChunkReader.java", 204),
            )
        }
        assertTrue(
            FfmpegFallbackProbe.isAviChunkReaderDivideByZero(
                PlaybackException.ERROR_CODE_UNSPECIFIED,
                RuntimeException(divZero),
            )
        )
        assertTrue(
            FfmpegFallbackProbe.isAviChunkReaderDivideByZero(
                PlaybackException.ERROR_CODE_FAILED_RUNTIME_CHECK,
                RuntimeException(divZero),
            )
        )
        assertFalse(
            FfmpegFallbackProbe.isAviChunkReaderDivideByZero(
                PlaybackException.ERROR_CODE_IO_UNSPECIFIED,
                divZero,
            )
        )
        val unrelated = ArithmeticException("/ by zero").apply {
            stackTrace = arrayOf(
                StackTraceElement("com.example.Other", "foo", "Other.java", 1),
            )
        }
        assertFalse(
            FfmpegFallbackProbe.isAviChunkReaderDivideByZero(
                PlaybackException.ERROR_CODE_UNSPECIFIED,
                unrelated,
            )
        )
    }

    @Test
    fun checksZeroTracksEligibility() {
        assertTrue(FfmpegFallbackProbe.isZeroTracksFallbackEligible(Player.STATE_READY, 1, 0))
        assertTrue(FfmpegFallbackProbe.isZeroTracksFallbackEligible(Player.STATE_ENDED, 1, 0))
        assertFalse(FfmpegFallbackProbe.isZeroTracksFallbackEligible(Player.STATE_READY, 1, 1))
        assertFalse(FfmpegFallbackProbe.isZeroTracksFallbackEligible(Player.STATE_READY, 0, 0))
        assertFalse(FfmpegFallbackProbe.isZeroTracksFallbackEligible(Player.STATE_BUFFERING, 1, 0))
        assertFalse(FfmpegFallbackProbe.isZeroTracksFallbackEligible(Player.STATE_IDLE, 1, 0))
    }

    @Test
    fun distinguishesUnsupportedFormatsFromDamagedFiles() {
        val mjpegWrapped = ParserException.createForMalformedContainer(
            "FFmpeg could not probe media",
            IOException("mjpeg: "),
        )
        assertEquals("mjpeg", FfmpegFallbackProbe.findUnsupportedCodecName(mjpegWrapped))
        assertEquals(
            "This video format isn't supported (mjpeg).",
            FfmpegFallbackProbe.playbackErrorMessage(
                PlaybackException.ERROR_CODE_PARSING_CONTAINER_MALFORMED,
                mjpegWrapped,
                isContainerParseError = true,
            ),
        )

        val div3Wrapped = ParserException.createForMalformedContainer(
            "FFmpeg could not probe media",
            IOException("msmpeg4v3: "),
        )
        assertEquals(
            "This video format isn't supported (msmpeg4v3).",
            FfmpegFallbackProbe.playbackErrorMessage(
                PlaybackException.ERROR_CODE_PARSING_CONTAINER_MALFORMED,
                div3Wrapped,
                isContainerParseError = true,
            ),
        )

        val unsupportedContainer = ParserException.createForUnsupportedContainerFeature("No supported FFmpeg tracks")
        assertEquals(
            "This video format isn't supported.",
            FfmpegFallbackProbe.playbackErrorMessage(
                PlaybackException.ERROR_CODE_PARSING_CONTAINER_UNSUPPORTED,
                unsupportedContainer,
                isContainerParseError = true,
            ),
        )

        val hdrRejected = ParserException.createForMalformedContainer(
            "FFmpeg could not probe media",
            IOException("HDR metadata is not supported by FFmpeg extraction; use HW: "),
        )
        assertEquals(
            "This video format isn't supported.",
            FfmpegFallbackProbe.playbackErrorMessage(
                PlaybackException.ERROR_CODE_PARSING_CONTAINER_MALFORMED,
                hdrRejected,
                isContainerParseError = true,
            ),
        )

        val trulyDamaged = ParserException.createForMalformedContainer(
            "FFmpeg could not probe media",
            IOException("Cannot probe FFmpeg container: Invalid data found when processing input"),
        )
        assertNull(FfmpegFallbackProbe.findUnsupportedCodecName(trulyDamaged))
        assertEquals(
            "This file is damaged or incomplete and can't be played.",
            FfmpegFallbackProbe.playbackErrorMessage(
                PlaybackException.ERROR_CODE_PARSING_CONTAINER_MALFORMED,
                trulyDamaged,
                isContainerParseError = true,
            ),
        )
    }

    @Test
    fun detectsAudioOnlyTracksWithUnsupportedVideoGroup() {
        val unsupportedVideo = Tracks.Group(
            TrackGroup(
                Format.Builder()
                    .setSampleMimeType(MimeTypes.VIDEO_DOLBY_VISION)
                    .setCodecs("dav1.10.08")
                    .build(),
            ),
            /* adaptiveSupported= */ false,
            intArrayOf(C.FORMAT_UNSUPPORTED_SUBTYPE),
            booleanArrayOf(false),
        )
        val supportedVideo = Tracks.Group(
            TrackGroup(
                Format.Builder()
                    .setSampleMimeType(MimeTypes.VIDEO_AV1)
                    .build(),
            ),
            /* adaptiveSupported= */ false,
            intArrayOf(C.FORMAT_HANDLED),
            booleanArrayOf(true),
        )
        val supportedAudio = Tracks.Group(
            TrackGroup(
                Format.Builder()
                    .setSampleMimeType(MimeTypes.AUDIO_E_AC3)
                    .build(),
            ),
            /* adaptiveSupported= */ false,
            intArrayOf(C.FORMAT_HANDLED),
            booleanArrayOf(true),
        )

        assertTrue(FfmpegFallbackProbe.hasNoSupportedVideoTrack(Tracks(listOf(unsupportedVideo, supportedAudio))))
        assertFalse(FfmpegFallbackProbe.hasNoSupportedVideoTrack(Tracks(listOf(supportedVideo, supportedAudio))))
        assertFalse(FfmpegFallbackProbe.hasNoSupportedVideoTrack(Tracks(listOf(supportedAudio))))
        assertFalse(FfmpegFallbackProbe.hasNoSupportedVideoTrack(Tracks.EMPTY))
    }

    @Test
    fun keepsExceedsCapabilitiesOrSelectedVideoTrackOnMedia3() {
        val dv5ExceedsCapabilities = Tracks.Group(
            TrackGroup(
                Format.Builder()
                    .setSampleMimeType(MimeTypes.VIDEO_DOLBY_VISION)
                    .setCodecs("dvhe.05.09")
                    .setWidth(3840)
                    .setHeight(2160)
                    .setFrameRate(59.94f)
                    .build(),
            ),
            /* adaptiveSupported= */ false,
            intArrayOf(C.FORMAT_EXCEEDS_CAPABILITIES),
            booleanArrayOf(true),
        )
        val dv5ExceedsUnselected = Tracks.Group(
            TrackGroup(
                Format.Builder()
                    .setSampleMimeType(MimeTypes.VIDEO_DOLBY_VISION)
                    .setCodecs("dvhe.05.09")
                    .build(),
            ),
            /* adaptiveSupported= */ false,
            intArrayOf(C.FORMAT_EXCEEDS_CAPABILITIES),
            booleanArrayOf(false),
        )
        val selectedFallbackTrack = Tracks.Group(
            TrackGroup(
                Format.Builder()
                    .setSampleMimeType(MimeTypes.VIDEO_H265)
                    .build(),
            ),
            /* adaptiveSupported= */ false,
            intArrayOf(C.FORMAT_UNSUPPORTED_SUBTYPE),
            booleanArrayOf(true),
        )
        val supportedAudio = Tracks.Group(
            TrackGroup(
                Format.Builder()
                    .setSampleMimeType(MimeTypes.AUDIO_E_AC3)
                    .build(),
            ),
            /* adaptiveSupported= */ false,
            intArrayOf(C.FORMAT_HANDLED),
            booleanArrayOf(true),
        )

        assertFalse(FfmpegFallbackProbe.hasNoSupportedVideoTrack(Tracks(listOf(dv5ExceedsCapabilities, supportedAudio))))
        assertFalse(FfmpegFallbackProbe.hasNoSupportedVideoTrack(Tracks(listOf(dv5ExceedsUnselected, supportedAudio))))
        assertFalse(FfmpegFallbackProbe.hasNoSupportedVideoTrack(Tracks(listOf(selectedFallbackTrack, supportedAudio))))
    }

    private fun buildAvi(vararg chunks: ByteArray): ByteArray {
        val body = concat(*chunks)
        val out = ByteArrayOutputStream()
        out.write("RIFF".toByteArray(Charsets.US_ASCII))
        out.write(leInt(body.size + 4))
        out.write("AVI ".toByteArray(Charsets.US_ASCII))
        out.write(body)
        return out.toByteArray()
    }

    private fun list(type: String, vararg children: ByteArray): ByteArray {
        val body = concat(*children)
        val out = ByteArrayOutputStream()
        out.write("LIST".toByteArray(Charsets.US_ASCII))
        out.write(leInt(body.size + 4))
        out.write(type.toByteArray(Charsets.US_ASCII))
        out.write(body)
        if (body.size % 2 != 0) out.write(0)
        return out.toByteArray()
    }

    private fun chunk(id: String, body: ByteArray): ByteArray {
        val out = ByteArrayOutputStream()
        out.write(id.toByteArray(Charsets.US_ASCII))
        out.write(leInt(body.size))
        out.write(body)
        if (body.size % 2 != 0) out.write(0)
        return out.toByteArray()
    }

    private fun strh(type: String, handler: String, length: Int): ByteArray {
        val buf = ByteBuffer.allocate(56).order(ByteOrder.LITTLE_ENDIAN)
        buf.put(type.toByteArray(Charsets.US_ASCII))
        buf.put(handler.toByteArray(Charsets.ISO_8859_1))
        buf.putInt(0) // flags
        buf.putShort(0) // priority
        buf.putShort(0) // language
        buf.putInt(0) // initialFrames
        buf.putInt(1) // scale
        buf.putInt(15) // rate
        buf.putInt(0) // start
        buf.putInt(length)
        return chunk("strh", buf.array())
    }

    private fun leInt(value: Int): ByteArray =
        ByteBuffer.allocate(4).order(ByteOrder.LITTLE_ENDIAN).putInt(value).array()

    private fun concat(vararg arrays: ByteArray): ByteArray {
        val out = ByteArrayOutputStream()
        for (a in arrays) out.write(a)
        return out.toByteArray()
    }

    private class FakeExtractorInput(private val data: ByteArray) : ExtractorInput {
        private var peekPos = 0

        override fun read(buffer: ByteArray, offset: Int, length: Int): Int =
            throw UnsupportedOperationException()

        override fun readFully(target: ByteArray, offset: Int, length: Int, allowEndOfInput: Boolean): Boolean =
            throw UnsupportedOperationException()

        override fun readFully(target: ByteArray, offset: Int, length: Int) =
            throw UnsupportedOperationException()

        override fun skip(length: Int): Int = throw UnsupportedOperationException()

        override fun skipFully(length: Int, allowEndOfInput: Boolean): Boolean =
            throw UnsupportedOperationException()

        override fun skipFully(length: Int) = throw UnsupportedOperationException()

        override fun peek(target: ByteArray, offset: Int, length: Int): Int {
            if (peekPos >= data.size) return C.RESULT_END_OF_INPUT
            val count = minOf(length, data.size - peekPos)
            System.arraycopy(data, peekPos, target, offset, count)
            peekPos += count
            return count
        }

        override fun peekFully(target: ByteArray, offset: Int, length: Int, allowEndOfInput: Boolean): Boolean {
            if (peekPos + length > data.size) {
                if (allowEndOfInput && peekPos >= data.size) return false
                if (allowEndOfInput) return false
                throw EOFException()
            }
            System.arraycopy(data, peekPos, target, offset, length)
            peekPos += length
            return true
        }

        override fun peekFully(target: ByteArray, offset: Int, length: Int) {
            if (!peekFully(target, offset, length, false)) throw EOFException()
        }

        override fun advancePeekPosition(length: Int, allowEndOfInput: Boolean): Boolean {
            if (peekPos + length > data.size) return false
            peekPos += length
            return true
        }

        override fun advancePeekPosition(length: Int) {
            peekPos += length
        }

        override fun resetPeekPosition() {
            peekPos = 0
        }

        override fun getPeekPosition(): Long = peekPos.toLong()

        override fun getPosition(): Long = 0L

        override fun getLength(): Long = data.size.toLong()

        override fun <E : Throwable> setRetryPosition(position: Long, e: E) {
            throw e
        }
    }
}
