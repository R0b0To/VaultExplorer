#include "avif_decode.h"

#include <algorithm>
#include <new>
#include <thread>

#ifdef VE_HAVE_AVIF
#include "avif/avif.h"
#endif

namespace veimg {

#ifdef VE_HAVE_AVIF

namespace {

uint32_t decoderThreads() {
    const uint32_t cores = std::thread::hardware_concurrency();
    if (cores == 0) return 4;
    return std::min(cores, 8u);
}

int32_t durationToMs(double seconds) {
    if (!(seconds > 0.0)) return 0;
    const double ms = seconds * 1000.0;
    return ms > 2147483000.0 ? 2147483000 : static_cast<int32_t>(ms);
}

AvifStatus statusOf(avifResult r) {
    switch (r) {
        case AVIF_RESULT_OK:
            return AvifStatus::Ok;
        case AVIF_RESULT_OUT_OF_MEMORY:
            return AvifStatus::NoMemory;
        default:
            return AvifStatus::Failed;
    }
}

// libavif answers a container whose picture is over its size limit with a plain "BMFF parsing failed", the same as for
// a damaged file. This tells the two apart: it looks for an image-spatial-extents box ("ispe": size, "ispe", version
// and flags, width, height, all big endian) that claims more than a frame may have. (A damaged file that happens to
// contain such bytes is refused too, only with a different name.)
bool claimsTooLarge(const uint8_t* d, size_t n) {
    const size_t end = std::min<size_t>(n, 1u << 20);
    auto be32 = [](const uint8_t* p) {
        return (static_cast<uint64_t>(p[0]) << 24) | (static_cast<uint64_t>(p[1]) << 16) | (static_cast<uint64_t>(p[2]) << 8) | p[3];
    };
    for (size_t i = 4; i + 16 <= end; ++i) {
        if (d[i] == 'i' && d[i + 1] == 's' && d[i + 2] == 'p' && d[i + 3] == 'e') {
            const uint64_t w = be32(d + i + 8);
            const uint64_t h = be32(d + i + 12);
            if (w * h > kAvifMaxFrameBytes / 4) return true;
        }
    }
    return false;
}

class Impl final : public AvifDecoder {
public:
    ~Impl() override {
        if (decoder_) avifDecoderDestroy(decoder_);
    }

    AvifStatus init(const uint8_t* data, size_t len) {
        try {
            bytes_.assign(data, data + len);
        } catch (const std::bad_alloc&) {
            return AvifStatus::NoMemory;
        }
        decoder_ = avifDecoderCreate();
        if (!decoder_) return AvifStatus::NoMemory;
        decoder_->maxThreads = static_cast<int>(decoderThreads());
        decoder_->codecChoice = AVIF_CODEC_CHOICE_AUTO;
        // The pixel limit is libavif's own (it refuses to be raised above its default, 2^28 pixels, which is exactly
        // kAvifMaxFrameBytes / 4): a container that claims more fails the parse, see claimsTooLarge(). The side limit
        // is off (only the area counts) and so is the frame count limit (ours is checked below, as TooLarge).
        decoder_->imageSizeLimit = static_cast<uint32_t>(kAvifMaxFrameBytes / 4);
        decoder_->imageDimensionLimit = 0;
        decoder_->imageCountLimit = 0;

        avifResult res = avifDecoderSetIOMemory(decoder_, bytes_.data(), bytes_.size());
        if (res != AVIF_RESULT_OK) return statusOf(res);
        res = avifDecoderParse(decoder_);
        if (res == AVIF_RESULT_BMFF_PARSE_FAILED && claimsTooLarge(bytes_.data(), bytes_.size())) return AvifStatus::TooLarge;
        if (res != AVIF_RESULT_OK) return statusOf(res);
        if (!decoder_->image || decoder_->image->width == 0 || decoder_->image->height == 0 || decoder_->imageCount < 1) {
            return AvifStatus::Failed;
        }

        const uint64_t w = decoder_->image->width;
        const uint64_t h = decoder_->image->height;
        const uint64_t frameBytes = w * h * 4;
        if (w > 0x7FFFFFFFull || h > 0x7FFFFFFFull || frameBytes > kAvifMaxFrameBytes) return AvifStatus::TooLarge;
        if (decoder_->imageCount > kAvifMaxFrames) return AvifStatus::TooLarge;

        info_.width = static_cast<int32_t>(w);
        info_.height = static_cast<int32_t>(h);
        info_.frameCount = static_cast<int32_t>(decoder_->imageCount);
        info_.totalDurationMs = durationToMs(decoder_->duration);
        return AvifStatus::Ok;
    }

    AvifStatus frameInto(int32_t index, uint8_t* dst, size_t dstSize, int32_t& durationMs) override {
        durationMs = 0;
        if (index < 0 || index >= info_.frameCount || !dst) return AvifStatus::Invalid;
        const size_t rowBytes = static_cast<size_t>(info_.width) * 4;
        if (dstSize < rowBytes * static_cast<size_t>(info_.height)) return AvifStatus::Invalid;

        avifResult res = avifDecoderNthImage(decoder_, static_cast<uint32_t>(index));
        if (res != AVIF_RESULT_OK) return statusOf(res);

        // libavif converts straight into the caller's memory: rgb.pixels is not allocated here, so it is not freed.
        avifRGBImage rgb;
        avifRGBImageSetDefaults(&rgb, decoder_->image);
        rgb.format = AVIF_RGB_FORMAT_RGBA;
        rgb.depth = 8;
        rgb.pixels = dst;
        rgb.rowBytes = static_cast<uint32_t>(rowBytes);
        if (rgb.width != static_cast<uint32_t>(info_.width) || rgb.height != static_cast<uint32_t>(info_.height)) {
            return AvifStatus::Failed;  // a frame whose size differs from the container's claim
        }
        res = avifImageYUVToRGB(decoder_->image, &rgb);
        if (res != AVIF_RESULT_OK) return statusOf(res);

        durationMs = durationToMs(decoder_->imageTiming.duration);
        if (durationMs <= 0) durationMs = 100;
        return AvifStatus::Ok;
    }

    const AvifInfo& info() const override { return info_; }

private:
    std::vector<uint8_t> bytes_;  // avifDecoderSetIOMemory does not copy: this stays alive as long as the decoder
    avifDecoder* decoder_ = nullptr;
    AvifInfo info_;
};

}  // namespace

bool avifAvailable() { return true; }

AvifStatus AvifDecoder::open(const uint8_t* data, size_t len, std::unique_ptr<AvifDecoder>& out, AvifInfo& info) {
    out.reset();
    info = AvifInfo();
    if (!data || len == 0) return AvifStatus::Invalid;
    std::unique_ptr<Impl> impl(new (std::nothrow) Impl());
    if (!impl) return AvifStatus::NoMemory;
    const AvifStatus status = impl->init(data, len);
    if (status != AvifStatus::Ok) return status;
    info = impl->info();
    out = std::move(impl);
    return AvifStatus::Ok;
}

#else  // no libavif in this build

bool avifAvailable() { return false; }

AvifStatus AvifDecoder::open(const uint8_t*, size_t, std::unique_ptr<AvifDecoder>& out, AvifInfo& info) {
    out.reset();
    info = AvifInfo();
    return AvifStatus::Unsupported;
}

#endif

AvifStatus AvifDecoder::frame(int32_t index, std::vector<uint8_t>& rgba, int32_t& durationMs) {
    rgba.clear();
    durationMs = 0;
    const AvifInfo& i = info();
    if (index < 0 || index >= i.frameCount || i.width <= 0 || i.height <= 0) return AvifStatus::Invalid;
    try {
        rgba.resize(static_cast<size_t>(i.width) * static_cast<size_t>(i.height) * 4);
    } catch (const std::bad_alloc&) {
        return AvifStatus::NoMemory;
    }
    const AvifStatus status = frameInto(index, rgba.data(), rgba.size(), durationMs);
    if (status != AvifStatus::Ok) {
        rgba.clear();
        durationMs = 0;
    }
    return status;
}

}  // namespace veimg
