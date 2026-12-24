// Internal to mediaedit/: the FFmpeg plumbing the probe, the cutters and the waveform share. Not for other modules.
#pragma once

extern "C" {
#include <libavcodec/avcodec.h>
#include <libavformat/avformat.h>
#include <libavutil/avutil.h>
#include <libavutil/channel_layout.h>
#include <libavutil/display.h>
#include <libavutil/mathematics.h>
}

#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "media_edit.h"

namespace vemedia {
namespace detail {

constexpr int64_t kEofUs = INT64_MAX;
constexpr int64_t kEndEpsilonUs = 1000;  // an end within this of the duration means "to the end"

inline int64_t toUs(int64_t ts, AVRational tb) { return av_rescale_q(ts, tb, AVRational{1, 1000000}); }
inline int64_t fromUs(int64_t us, AVRational tb) { return av_rescale_q(us, AVRational{1, 1000000}, tb); }

// ───── a source opened for reading: AVIO over a ByteSource, a demuxer, the cancel hook as FFmpeg's interrupt ─────
class Input {
public:
    Input(ByteSource& src, const Hooks& hooks);
    ~Input();
    Input(const Input&) = delete;
    Input& operator=(const Input&) = delete;

    // Opens the container and reads enough of it to know its streams. kUnsupported: not a format this build knows;
    // kFailed: a known format that is broken; kIoError: the source failed; kCancelled.
    Status open();

    AVFormatContext* fmt() const { return fmt_; }
    bool ioError() const { return io_.ioError; }
    bool cancelled() const;
    // The file's own time origin: every presentation time below is rebased to it, so the editors' 0-based timeline
    // (the player shows the same) maps onto the file whatever its first timestamp is (MPEG-TS starts at ~1.4 s).
    int64_t startUs() const { return startUs_; }
    // Container duration in microseconds (the longest stream when the container does not say), 0 when unknown.
    int64_t durationUs() const { return durationUs_; }

    // Maps an FFmpeg error from a read to a Status.
    Status statusFor(int averror) const;

private:
    struct Io {
        ByteSource* src = nullptr;
        const Hooks* hooks = nullptr;
        int64_t pos = 0;
        int64_t size = -1;
        bool ioError = false;
    };
    static int readPacket(void* opaque, uint8_t* buf, int size);
    static int64_t seekPacket(void* opaque, int64_t offset, int whence);
    static int interrupt(void* opaque);

    Io io_;
    AVIOContext* pb_ = nullptr;
    AVFormatContext* fmt_ = nullptr;
    int64_t startUs_ = 0;
    int64_t durationUs_ = 0;
};

// ───── an output being written: AVIO over an OutputSink and a muxer ─────
class Output {
public:
    explicit Output(OutputSink& sink);
    ~Output();
    Output(const Output&) = delete;
    Output& operator=(const Output&) = delete;

    // [muxer]: an FFmpeg muxer name ("mp4", "ipod", "matroska", "webm", "mp3", "ogg", "flac", "wav", "aiff", "ac3",
    // "eac3", "amr", "asf"). False when this build does not have it.
    bool create(const char* muxer);
    AVFormatContext* fmt() const { return fmt_; }
    bool writeHeader();
    // Finishes the container (sizes, indexes, headers written back at the start). False on failure.
    bool writeTrailer();
    bool sinkFailed() const { return sink_.failed(); }

private:
    static int writePacket(void* opaque, const uint8_t* buf, int size);
    static int64_t seekPacket(void* opaque, int64_t offset, int whence);

    OutputSink& sink_;
    AVIOContext* pb_ = nullptr;
    AVFormatContext* fmt_ = nullptr;
    bool headerWritten_ = false;
};

// ───── names ─────
// Android-style mime names, which is what the editors' UI maps to labels ("video/avc" -> "H.264").
std::string videoMimeOf(AVCodecID id);
std::string audioMimeOf(AVCodecID id);

// ───── video: what to write a cut as ─────
struct VideoPlan {
    const char* muxer = nullptr;        // "webm" / "mp4" / "matroska"
    const char* extension = nullptr;    // "webm" / "mp4" / "mkv"
    int videoIndex = -1;                // input stream index of the first video stream
    std::vector<int> audioKept;         // input stream indexes of the audio tracks the muxer can hold
    int audioDropped = 0;
};
// kUnsupported when there is no video stream, or no container here holds it.
Status planVideo(AVFormatContext* in, VideoPlan& plan);

// MPEG transport / program streams bisect when asked to seek by time and can overshoot the very start of the file, so
// the start is reached by byte position there -- and only there: byte 0 of a container with a header (ASF) is the header.
bool startsByByteSeek(const AVFormatContext* f);

bool isAttachedPicture(const AVStream* st);
// Rotation recorded for the stream, clockwise degrees 0/90/180/270.
int rotationOf(const AVStream* st);

}  // namespace detail
}  // namespace vemedia
