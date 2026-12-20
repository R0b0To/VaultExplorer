#pragma once
#include <jni.h>
#include <cstdint>
#include <cstring>
#include <string>
#include "crypto/ve_crypto.h"
#include "utf16_utf8.h"

// ── Password text -> bytes, exactly as VeraCrypt (and cryptsetup) hash it ────
// JNI's GetStringUTFChars() returns *modified* UTF-8: every supplementary-plane
// character (emoji, rare CJK, ...) comes out as two separate 3-byte surrogate
// sequences (CESU-8) instead of one 4-byte UTF-8 sequence. Desktop VeraCrypt
// hashes standard UTF-8, so a password containing such a character would not
// unlock a volume made on desktop (nor the other way round). Anything that
// feeds a password into a VeraCrypt/LUKS/BitLocker key derivation must come
// through here instead. BMP-only passwords are byte-identical either way.
// Lone surrogates become U+FFFD (what WideCharToMultiByte(CP_UTF8) yields).
// Returns a NUL-terminated heap copy (nullptr for a null jstring); release it
// with vcReleasePasswordUtf8(), which wipes it.
inline char* vcGetPasswordUtf8(JNIEnv* env, jstring s) {
    if (s == nullptr) return nullptr;
    const jsize n = env->GetStringLength(s);
    if (n == 0) {                       // empty password: valid, and nothing to convert
        char* empty = new char[1];
        empty[0] = '\0';
        return empty;
    }
    const jchar* u = env->GetStringChars(s, nullptr);
    if (u == nullptr) return nullptr;
    std::string out = jniutf::utf16ToUtf8(reinterpret_cast<const uint16_t*>(u), static_cast<size_t>(n));
    env->ReleaseStringChars(s, u);
    char* r = new char[out.size() + 1];
    std::memcpy(r, out.data(), out.size());
    r[out.size()] = '\0';
    if (!out.empty()) vecrypto::zeroize(&out[0], out.size());
    return r;
}

inline void vcReleasePasswordUtf8(const char* p) {
    if (p == nullptr) return;
    vecrypto::zeroize(const_cast<char*>(p), std::strlen(p));
    delete[] p;
}
