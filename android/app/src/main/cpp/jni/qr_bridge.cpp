#include <jni.h>

#include <string>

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
