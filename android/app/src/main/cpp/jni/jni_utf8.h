// jstring (UTF-16) <-> UTF-8 std::string, for bridges that hand cleartext paths and names to portable C++.
//
// Deliberately NOT GetStringUTFChars / NewStringUTF: those speak "modified UTF-8" and corrupt 4-byte
// characters (emoji in file names). The conversion itself lives in utf16_utf8.h.
#pragma once

#include <jni.h>

#include <string>

#include "utf16_utf8.h"

static_assert(sizeof(jchar) == sizeof(uint16_t), "jchar must be a UTF-16 code unit");

inline std::string jniStringToUtf8(JNIEnv* env, jstring js) {
    if (!js) return std::string();
    const jsize n = env->GetStringLength(js);
    const jchar* u = env->GetStringChars(js, nullptr);
    if (!u) return std::string();
    std::string out = jniutf::utf16ToUtf8(reinterpret_cast<const uint16_t*>(u), static_cast<size_t>(n));
    env->ReleaseStringChars(js, u);
    return out;
}

// Strict decode (see utf8ToUtf16): malformed input becomes U+FFFD, never a lone surrogate.
inline jstring jniStringFromUtf8(JNIEnv* env, const std::string& s) {
    const std::vector<uint16_t> u = jniutf::utf8ToUtf16(s.data(), s.size());
    return env->NewString(reinterpret_cast<const jchar*>(u.data()), static_cast<jsize>(u.size()));
}
