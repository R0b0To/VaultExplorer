// AVIF decoding (libavif) for the desktop engine: a still picture or an animated sequence to 8-bit RGBA, frame by
// frame. Platform-neutral C++17 (no JNI, no Dart, no engine headers), so it can be unit-tested on the host (see
// test/avif_test.cpp). Android decodes AVIF with its own bridge (jni/avif_bridge.cpp, libgav1 + libavif); this is the
// desktop counterpart, with the same answers and with the size limits that bridge does not have.
//
// An [AvifDecoder] is the opaque handle: it keeps the parsed container and the decoder position, so an animation is
// walked once, frame after frame, instead of being re-parsed and re-decoded from its start for every frame.
//
// Without libavif in the build (avif_deps.cmake could not provide it, or -DVE_WITH_AVIF=OFF) every function answers
// [AvifStatus::Unsupported] and [avifAvailable] is false: the engine then has no AVIF decoding, as before.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <vector>

namespace veimg {

enum class AvifStatus {
    Ok,
    Unsupported,  // this build has no AVIF decoder
    Invalid,      // a bad argument: no bytes, a frame index out of range
    Failed,       // not an AVIF, damaged, or truncated
    TooLarge,     // refused by a size limit
    NoMemory,     // the allocation failed
};

struct AvifInfo {
    int32_t width = 0;
    int32_t height = 0;
    int32_t frameCount = 0;       // 1 for a still picture
    int32_t totalDurationMs = 0;  // as libavif reports it (a still picture has a nominal 1000 ms, as on Android)
};

// The limits a file must respect (Android's bridge has none; a hostile file could ask for gigabytes).
//   kMaxFrameBytes   one decoded frame (width x height x 4): 1 GiB, the same budget the thumbnailer uses
//   kMaxTotalBytes   all frames of an animation at once (decode everything): 1 GiB
//   kMaxFrames       frames in one file
constexpr uint64_t kAvifMaxFrameBytes = 1ull << 30;
constexpr uint64_t kAvifMaxTotalBytes = 1ull << 30;
constexpr int32_t kAvifMaxFrames = 3600;

// True when this build can decode AVIF.
bool avifAvailable();

class AvifDecoder {
public:
    virtual ~AvifDecoder() = default;

    // Parses [data] (copied: the caller's buffer may go as soon as this returns). On Ok, [out] is the decoder and
    // [info] describes the picture. [TooLarge] is answered from the container, before any pixel is decoded.
    static AvifStatus open(const uint8_t* data, size_t len, std::unique_ptr<AvifDecoder>& out, AvifInfo& info);

    // Decodes frame [index] (0 .. frameCount - 1) to 8-bit RGBA, straight (not premultiplied) alpha, rows of
    // width * 4 bytes, straight into [dst] ([dstSize] must be at least width * height * 4, else Invalid): no second
    // copy of a picture that can be a gigabyte. [durationMs] is the frame's display time as libavif reports it (a
    // still picture has a nominal 1000 ms), and 100 when that is not positive: the same as Android. Frames in
    // order are cheap; going back decodes again from the previous key frame.
    virtual AvifStatus frameInto(int32_t index, uint8_t* dst, size_t dstSize, int32_t& durationMs) = 0;

    // The same into a vector (resized to the frame; empty on every failure).
    AvifStatus frame(int32_t index, std::vector<uint8_t>& rgba, int32_t& durationMs);

    virtual const AvifInfo& info() const = 0;
};

}  // namespace veimg
