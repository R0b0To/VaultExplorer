// "Read the QR code in this picture": the thumbnailer's decoders (imaging/thumb.h) feeding ZXing (imaging/qr_decode.h).
// Desktop engine only (Android reads live camera frames through qr_decode.h directly and has no thumb.cpp).
// Platform-neutral C++17; the bytes come from a [veimg::ByteSource]; nothing touches the file system.
//
// Two looks at most. The first is at the picture shrunk to 2048 px on its longest side: a QR code that covers even a
// few percent of a screenshot or a photo is still tens of modules wide there, and decoding at that size costs a
// fraction of the full picture (a JPEG is shrunk inside its DCT, a PNG box-filtered row by row, a WebP scaled inside
// libwebp). Only when that finds nothing AND the picture is bigger than 2048 px, a second look at up to 4096 px: a
// small code inside a large screenshot may have been shrunk below what ZXing can read. A clean hit on the first look,
// the common case, never pays for the second.
#pragma once

#include <cstdint>
#include <string>

#include "thumb.h"

namespace veqr {

enum class ImageStatus {
    kOk = 0,
    kNoCode,       // the picture was read, and there is no QR code in it
    kUnsupported,  // not a JPEG / PNG / WebP (or an animated WebP, a CMYK JPEG), or this build has no ZXing
    kFailed,       // corrupt, truncated beyond repair
    kTooLarge,     // refused by a size guard
    kIoError,      // the source could not be read
    kNoMemory,
};

// What happened, for traces and tests.
struct ImageReport {
    int passes = 0;        // decodes made: 1 or 2
    int sourceWidth = 0;   // the picture as stored
    int sourceHeight = 0;
    int lastWidth = 0;     // the size the last look was made at
    int lastHeight = 0;
};

constexpr int kFirstLookSide = 2048;
constexpr int kSecondLookSide = 4096;

// Reads the first QR code of the picture in [src]. On kOk, [text] holds its text. [maxSourceBytes] refuses a larger
// encoded picture (kTooLarge). Thread-safe, like the decoders it uses.
ImageStatus decodeImage(veimg::ByteSource& src, uint64_t maxSourceBytes, std::string& text,
                        ImageReport* report = nullptr);

}  // namespace veqr
