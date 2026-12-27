#include <jni.h>

#include <algorithm>
#include <string>
#include <vector>

#include "imaging/qr_decode.h"

// Live camera frames. The ZXing options (and the desktop's picture import) live in imaging/qr_decode.cpp, so the two
// front-ends cannot drift apart; this file only moves the Y plane across the JNI boundary.
extern "C" JNIEXPORT jstring JNICALL
Java_com_aeidolon_vaultexplorer_camera_VaultCameraSession_nativeScanQrCode(
    JNIEnv* env, jobject /* this */,
    jbyteArray yPlaneBytes, jint width, jint height, jint rowStride, jint rotationDegrees) {

    jbyte* buffer = env->GetByteArrayElements(yPlaneBytes, nullptr);
    if (!buffer) return nullptr;

    std::string text;
    const bool found = veqr::decodeGray(reinterpret_cast<const uint8_t*>(buffer), width, height, rowStride,
                                        rotationDegrees, veqr::Effort::kLive, text);
    env->ReleaseByteArrayElements(yPlaneBytes, buffer, JNI_ABORT);

    return found ? env->NewStringUTF(text.c_str()) : nullptr;
}

// The modules of a QR code holding `textBytes` (veqr::encode), or null. The text is a secret (TOTP seeds), so the
// native copies are zeroed before returning.
extern "C" JNIEXPORT jbyteArray JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_encodeQrNative(JNIEnv* env, jclass, jbyteArray textBytes) {
    const jsize length = env->GetArrayLength(textBytes);
    std::string text(static_cast<size_t>(length), '\0');
    if (length > 0) env->GetByteArrayRegion(textBytes, 0, length, reinterpret_cast<jbyte*>(&text[0]));

    std::vector<uint8_t> modules;
    const bool drawn = veqr::encode(text, modules);
    std::fill(text.begin(), text.end(), '\0');
    if (!drawn) return nullptr;

    jbyteArray out = env->NewByteArray(static_cast<jsize>(modules.size()));
    if (out) {
        env->SetByteArrayRegion(out, 0, static_cast<jsize>(modules.size()),
                                reinterpret_cast<const jbyte*>(modules.data()));
    }
    std::fill(modules.begin(), modules.end(), 0);
    return out;
}
