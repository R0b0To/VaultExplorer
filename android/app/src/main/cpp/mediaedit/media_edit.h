// Lossless trimming / cutting / joining of audio and video, the audio waveform, and the "compress to AAC" export:
// the desktop engine's counterpart of Android's LosslessVideoCutter / LosslessAudioCutter / AudioWaveformExtractor
// (videoedit/, audioedit/). Platform-neutral C++17 over FFmpeg's libavformat / libavcodec / libswresample (a small,
// software-only static build; see ffmpeg_deps.cmake). No JNI, no Dart, no engine headers: bytes come from a
// [ByteSource] (a vault file read in place, decrypting on demand, or a host file) and go to an [OutputSink]
// (media_sink.h); unit-tested on the host (test/media_edit_test.cpp).
//
// The rules are Android's, so the editors behave the same on every platform:
//   * a video cut is a stream copy -- nothing is decoded or re-encoded. A segment starts on the keyframe at or before
//     the requested start and ends on the first keyframe at or after the requested end (or at the end of the file), and
//     the cut reports the ranges it actually used. Every audio track is carried along; one the container cannot hold
//     is dropped and counted. Several segments are joined in the order given.
//   * the output container is WebM when every track is a codec WebM can hold, otherwise MP4, otherwise Matroska (the
//     one container that takes almost anything: Android stops at MP4, FFmpeg has a third choice).
//   * an audio cut is a stream copy into the source's own kind of file (MP3 -> .mp3, AAC / ALAC -> .m4a, FLAC -> .flac,
//     PCM -> .wav / .aiff, Opus / Vorbis -> .ogg, AC-3 -> .ac3, WMA -> .wma, AMR -> .amr) and lands on the nearest
//     audio frame (PCM is cut to the exact sample). A codec with no such file kind is decoded and re-encoded to AAC
//     (.m4a), and the probe says so up front. "Compress" does that on purpose, at a chosen bitrate.
//   * the waveform is one 0..255 level per slice of time: the loudest sample of any channel in the slice.
//
// Nothing here logs a file name or a path.
#pragma once

#include <cstdint>
#include <functional>
#include <string>
#include <vector>

#include "../imaging/thumb.h"  // veimg::ByteSource
#include "media_sink.h"

namespace vemedia {

using ByteSource = veimg::ByteSource;

enum class Status {
    kOk = 0,
    kUnsupported,       // not something this build can open or cut (no FFmpeg, unknown container, no muxer / decoder)
    kFailed,            // understood, but could not be processed (corrupt, no usable track)
    kIoError,           // reading the source or writing the output failed
    kCancelled,
    kNoMemory,
    kSegmentTooShort,   // a segment collapses to nothing once snapped to keyframes
};

// True when this build has FFmpeg with the components media editing needs; false = every call answers kUnsupported.
bool available();

struct Hooks {
    // Polled often (every packet or so). Empty = never cancelled.
    std::function<bool()> cancelled;
    // 0..1 over the whole call (one cut = all its segments; the waveform = the whole decode). May be empty.
    std::function<void(double)> progress;
};

// ───────────────────────────── probe ─────────────────────────────

struct VideoProbe {
    int64_t durationUs = 0;
    int width = 0, height = 0;   // as stored (not rotated)
    int rotationDegrees = 0;     // clockwise, 0 / 90 / 180 / 270
    bool hasVideo = false, hasAudio = false;
    std::string videoMime, audioMime;  // Android-style names ("video/avc", "audio/mp4a-latm"): what the UI maps to labels
    int64_t videoBitrate = -1, audioBitrate = -1;  // bits per second; -1 = unknown
    double frameRate = 0;        // 0 = unknown
    int audioSampleRate = 0, audioChannels = 0;
    std::vector<int64_t> keyframesUs;  // the video track's keyframes (presentation time), ascending
    bool keyframesComplete = false;    // false when the scan stopped at its time / count budget
    std::string outputExtension;       // "webm", "mp4" or "mkv": what a cut of this file is written as
    bool hasSubtitles = false;
    int subtitleTracks = 0;
    std::string creationDate;          // the container's creation_time (ISO 8601), "" when it has none
};

constexpr int kKeyframeScanBudgetMs = 8000;
constexpr int kMaxKeyframes = 60000;

// [includeKeyframes] false skips the keyframe list (keyframesComplete stays false). The scan reads the container's
// own index when it has one (MP4 / MOV: free), otherwise the packets, within [kKeyframeScanBudgetMs] and
// [kMaxKeyframes].
Status probeVideo(ByteSource& src, bool includeKeyframes, const Hooks& hooks, VideoProbe& out);

struct AudioProbe {
    int64_t durationUs = 0;
    std::string mime;                 // Android-style ("audio/mpeg"); empty when there is no audio track
    int64_t bitrate = -1;
    int sampleRate = 0, channels = 0;
    std::string outputExtension;      // what a cut is written as (no dot); "m4a" when it has to be re-encoded
    bool cutSupported = false;        // false: this file cannot be edited at all here (playing it is another matter)
    bool reencode = false;            // true: no lossless copy exists, the cut is decoded and re-encoded to AAC
    std::string unsupportedReason;    // English, for logs; the UI has its own words
    bool canCompress = false;         // the file can be decoded and re-encoded to AAC (the "reduce size" export)
};

// [sourceExtension]: the file's own extension without the dot ("" when unknown); it only picks between equivalent
// extensions (ogg / oga / opus).
Status probeAudio(ByteSource& src, const std::string& sourceExtension, const Hooks& hooks, AudioProbe& out);

// ───────────────────────────── waveform ─────────────────────────────

struct Waveform {
    std::vector<uint8_t> peaks;   // one 0..255 level per slice, oldest first
    double peaksPerSecond = 100;
    bool complete = false;        // false when the decode stopped before the end of the file (the rest is left at 0)
};

constexpr double kTargetPeaksPerSecond = 100.0;
constexpr int kMaxPeaks = 500000;

// Decodes the first audio track and measures it. [out] is filled on kOk (and, as far as it got, on kCancelled / kIoError).
Status waveform(ByteSource& src, const Hooks& hooks, Waveform& out);

// The pure parts of the waveform maths, exposed for tests (the same formulas as AudioEditMath.kt).
double peaksPerSecondFor(int64_t durationUs);
int bucketCountFor(int64_t durationUs, double peaksPerSecond);
int strideFor(int sampleRate, double peaksPerSecond);

// ───────────────────────────── cut ─────────────────────────────

struct Range {
    int64_t startUs = 0;
    int64_t endUs = 0;
};

struct CutResult {
    std::string outputExtension;
    int droppedAudioTracks = 0;
    // Each requested range after snapping (video: to keyframes; audio: to frames); end is the media duration when it
    // ran to the end of the file.
    std::vector<Range> actualRanges;
};

// Cuts [ranges] (one: a plain cut; several: joined in the order given) out of the video in [src] into ONE output
// written to [out]. The container is [outputExtension]'s choice (see the rules above); [out] must be seekable.
// [out] is left half-written on failure: the caller throws it away.
Status cutVideo(ByteSource& src, const std::vector<Range>& ranges, OutputSink& out, const Hooks& hooks, CutResult& result);

// Cuts [ranges] out of the audio in [src] into ONE output. [compressBitratePerChannel] > 0 re-encodes to AAC at that
// bitrate per channel instead of copying (the result is then always "m4a"); 0 copies, falling back to a re-encode
// only for a codec that has no lossless file kind (see probeAudio). [sourceExtension] as for probeAudio.
Status cutAudio(ByteSource& src, const std::string& sourceExtension, const std::vector<Range>& ranges,
                int compressBitratePerChannel, OutputSink& out, const Hooks& hooks, CutResult& result);

// The extension (no dot) cutAudio / cutVideo will name the output after, decided from the source alone, so the
// caller can pick file names before cutting. Same answer the probe gives.
// (There is no separate call: probeVideo().outputExtension and probeAudio().outputExtension are it.)

}  // namespace vemedia
