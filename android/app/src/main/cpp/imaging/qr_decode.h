// QR code reading over ZXing-C++, for every front-end: Android's live camera frames (jni/qr_bridge.cpp) and the
// desktop's "import a QR code from a picture" (ffi/ve_image.cpp: ve_qr_decode_*). Platform-neutral C++17, no JNI,
// no Dart, no engine headers, so it can be unit-tested on the host (see test/qr_test.cpp).
//
// The ZXing options live here and nowhere else. A live preview and a still picture want different effort:
//   kLive   a camera frame arrives 15-30 times a second and the next one is a second chance, so the cheap search
//           (no extra passes) keeps the preview smooth;
//   kStill  one picture is all there is, so look harder (finer finder-pattern search, inverted codes as dark-mode
//           pages draw them, downscaled retries). It costs nothing extra when the code is found on the first pass.
// Only QR codes are read, which is also all that ZXing is built with (see CMakeLists.txt).
#pragma once

#include <cstdint>
#include <string>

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

}  // namespace veqr
