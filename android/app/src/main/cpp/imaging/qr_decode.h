// QR code reading and writing over ZXing-C++, for every front-end: Android's live camera frames and export codes
// (jni/qr_bridge.cpp) and the desktop's ve_qr_* (ffi/ve_image.cpp). Platform-neutral C++17, no JNI,
// no Dart, no engine headers, so it can be unit-tested on the host (see test/qr_test.cpp).
//
// The ZXing options live here and nowhere else. A live preview and a still picture want different effort:
//   kLive   a camera frame arrives 15-30 times a second and the next one is a second chance, so the cheap search
//           (no extra passes) keeps the preview smooth;
//   kStill  one picture is all there is, so look harder (finer finder-pattern search, inverted codes as dark-mode
//           pages draw them, downscaled retries). It costs nothing extra when the code is found on the first pass.
// Only QR codes are read and written, which is also all that ZXing is built with (see CMakeLists.txt).
#pragma once

#include <cstdint>
#include <string>
#include <vector>

namespace veqr {

enum class Effort { kLive, kStill };

// Whether this build can read QR codes at all (false in a build made without ZXing; decodeGray() then answers false).
bool available();

// Reads the first QR code of an 8-bit luminance image: `luma` is `height` rows of `rowStride` bytes, of which the
// first `width` are pixels. `rotationDegrees` (0 / 90 / 180 / 270, clockwise) turns a raw sensor frame upright first;
// a still picture passes 0. On success `text` holds the decoded text (UTF-8, as ZXing reports it) and the answer is
// true; false when no valid QR code with some text was found.
bool decodeGray(const uint8_t* luma, int width, int height, int rowStride, int rotationDegrees, Effort effort,
                std::string& text);

// Draws `text` (ASCII) as a QR code: `modules` gets side * side bytes, row by row, 1 for a dark module, without the
// quiet zone. Level L, since a code shown on a screen needs capacity more than damage tolerance. False (and `modules`
// empty) if the text doesn't fit one code, or this build has no ZXing.
bool encode(const std::string& text, std::vector<uint8_t>& modules);

}  // namespace veqr
