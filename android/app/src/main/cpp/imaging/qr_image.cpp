#include "qr_image.h"

#include <algorithm>
#include <new>
#include <vector>

#include "qr_decode.h"

namespace veqr {
namespace {

// 8-bit luminance of an RGB / RGBA raster (BT.601 weights, integer). A pixel that is not opaque is laid over white
// first, as a viewer shows a transparent PNG on a light page: a QR code on a transparent background has black
// modules and nothing behind them, which would otherwise read as one black picture.
void toLuma(const veimg::RawImage& img, std::vector<uint8_t>& luma) {
    const size_t n = static_cast<size_t>(img.width) * static_cast<size_t>(img.height);
    luma.resize(n);
    const uint8_t* s = img.px.data();
    uint8_t* d = luma.data();
    if (img.channels == 4 && img.hasAlpha) {
        for (size_t i = 0; i < n; ++i, s += 4) {
            const unsigned a = s[3];
            const unsigned inv = 255u - a;
            const unsigned r = (s[0] * a + 255u * inv + 127u) / 255u;
            const unsigned g = (s[1] * a + 255u * inv + 127u) / 255u;
            const unsigned b = (s[2] * a + 255u * inv + 127u) / 255u;
            d[i] = static_cast<uint8_t>((77u * r + 150u * g + 29u * b + 128u) >> 8);
        }
        return;
    }
    const size_t step = img.channels == 4 ? 4 : 3;
    for (size_t i = 0; i < n; ++i, s += step) {
        d[i] = static_cast<uint8_t>((77u * s[0] + 150u * s[1] + 29u * s[2] + 128u) >> 8);
    }
}

ImageStatus fromStatus(veimg::Status st) {
    switch (st) {
        case veimg::Status::kOk: return ImageStatus::kOk;
        case veimg::Status::kUnsupported: return ImageStatus::kUnsupported;
        case veimg::Status::kTooLarge: return ImageStatus::kTooLarge;
        case veimg::Status::kNoMemory: return ImageStatus::kNoMemory;
        case veimg::Status::kIoError: return ImageStatus::kIoError;
        case veimg::Status::kFailed: break;
    }
    return ImageStatus::kFailed;
}

}  // namespace

ImageStatus decodeImage(veimg::ByteSource& src, uint64_t maxSourceBytes, std::string& text, ImageReport* report) {
    if (!available()) return ImageStatus::kUnsupported;
    ImageReport local;
    ImageReport& rep = report ? *report : local;
    rep = ImageReport{};
    try {
        std::vector<uint8_t> luma;
        const int sides[2] = {kFirstLookSide, kSecondLookSide};
        for (int pass = 0; pass < 2; ++pass) {
            veimg::Options opt;
            opt.targetSize = sides[pass];
            opt.maxSourceBytes = maxSourceBytes;
            veimg::RawImage img;
            const ImageStatus st = fromStatus(veimg::decodeRaw(src, opt, img));
            if (st != ImageStatus::kOk) return st;
            rep.passes = pass + 1;
            rep.sourceWidth = img.sourceWidth;
            rep.sourceHeight = img.sourceHeight;
            rep.lastWidth = img.width;
            rep.lastHeight = img.height;

            toLuma(img, luma);
            img = veimg::RawImage{};  // the colour raster is not needed any more: hold one picture, not two
            if (decodeGray(luma.data(), rep.lastWidth, rep.lastHeight, rep.lastWidth, 0, Effort::kStill, text)) {
                return ImageStatus::kOk;
            }
            // A second look only helps when the first one shrank the picture.
            if (std::max(rep.sourceWidth, rep.sourceHeight) <= sides[pass]) break;
        }
        return ImageStatus::kNoCode;
    } catch (const std::bad_alloc&) {
        return ImageStatus::kNoMemory;
    } catch (...) {
        return ImageStatus::kFailed;
    }
}

}  // namespace veqr
