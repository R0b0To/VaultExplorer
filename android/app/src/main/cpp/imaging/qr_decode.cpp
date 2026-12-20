#include "qr_decode.h"

#ifdef VE_HAVE_QR
#include "ImageView.h"
#include "ReadBarcode.h"
#include "ReaderOptions.h"
#endif

namespace veqr {

#ifdef VE_HAVE_QR

bool available() { return true; }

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

#endif

}  // namespace veqr
