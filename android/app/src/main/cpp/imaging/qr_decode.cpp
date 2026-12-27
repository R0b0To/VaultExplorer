#include "qr_decode.h"

#ifdef VE_HAVE_QR
#include "ImageView.h"
#include "ReadBarcode.h"
#include "ReaderOptions.h"
#include "BitMatrix.h"
#include "qrcode/QRErrorCorrectionLevel.h"
#include "qrcode/QRWriter.h"
#endif

namespace veqr {

#ifdef VE_HAVE_QR

bool available() { return true; }

bool encode(const std::string& text, std::vector<uint8_t>& modules) {
    modules.clear();
    if (text.empty()) return false;
    try {
        const auto bits = ZXing::QRCode::Writer()
                              .setMargin(0)
                              .setErrorCorrectionLevel(ZXing::QRCode::ErrorCorrectionLevel::Low)
                              .encode(text, 0, 0);  // 0 x 0: one pixel per module
        const int side = bits.width();
        if (side <= 0 || bits.height() != side) return false;
        modules.resize(static_cast<size_t>(side) * side);
        for (int y = 0; y < side; ++y)
            for (int x = 0; x < side; ++x) modules[static_cast<size_t>(y) * side + x] = bits.get(x, y) ? 1 : 0;
        return true;
    } catch (const std::exception&) {
        return false;  // too long for one code
    }
}

bool decodeGray(const uint8_t* luma, int width, int height, int rowStride, int rotationDegrees, Effort effort,
                std::string& text) {
    if (!luma || width <= 0 || height <= 0 || rowStride < width) return false;
    try {
        ZXing::ImageView image(luma, width, height, ZXing::ImageFormat::Lum, rowStride);

        auto options = ZXing::ReaderOptions().formats(ZXing::BarcodeFormat::QRCode).isPure(false);
        if (effort == Effort::kLive) {
            // Exactly what the camera path always asked for.
            options.tryRotate(true).tryHarder(false);
        } else {
            options.tryRotate(true).tryHarder(true).tryInvert(true).tryDownscale(true).maxNumberOfSymbols(1);
        }

        const auto upright = rotationDegrees % 360 == 0 ? image : image.rotated(rotationDegrees);
        const auto barcodes = ZXing::ReadBarcodes(upright, options);
        if (!barcodes.empty() && barcodes.front().isValid() && !barcodes.front().text().empty()) {
            text = barcodes.front().text();
            return true;
        }
    } catch (...) {
        // A frame that cannot be read is simply a frame with no code in it.
    }
    return false;
}

#else  // built without ZXing

bool available() { return false; }

bool decodeGray(const uint8_t*, int, int, int, int, Effort, std::string&) { return false; }

bool encode(const std::string&, std::vector<uint8_t>& modules) {
    modules.clear();
    return false;
}

#endif

}  // namespace veqr
