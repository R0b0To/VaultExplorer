// UTF-16 <-> UTF-8 for the JNI bridges, with no JNI dependency (so it can be tested on the host).
//
// Java strings are UTF-16; GetStringUTFChars / NewStringUTF speak *modified* UTF-8, which splits every
// supplementary character (emoji, rare CJK) into two 3-byte surrogate sequences. Anything that hands text to
// portable C++, to the file system or to a key derivation must go through these instead (see jni_utf8.h).
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

namespace jniutf {

// UTF-16 code units -> standard UTF-8. A lone surrogate becomes U+FFFD (what WideCharToMultiByte(CP_UTF8) yields).
inline std::string utf16ToUtf8(const uint16_t* u, size_t n) {
    std::string out;
    out.reserve(n * 3);
    for (size_t i = 0; i < n; ++i) {
        uint32_t cp = u[i];
        if (cp >= 0xD800 && cp <= 0xDBFF && i + 1 < n && u[i + 1] >= 0xDC00 && u[i + 1] <= 0xDFFF) {
            cp = 0x10000 + ((cp - 0xD800) << 10) + (static_cast<uint32_t>(u[i + 1]) - 0xDC00);
            ++i;
        } else if (cp >= 0xD800 && cp <= 0xDFFF) {
            cp = 0xFFFD;
        }
        if (cp < 0x80) {
            out.push_back(static_cast<char>(cp));
        } else if (cp < 0x800) {
            out.push_back(static_cast<char>(0xC0 | (cp >> 6)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        } else if (cp < 0x10000) {
            out.push_back(static_cast<char>(0xE0 | (cp >> 12)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        } else {
            out.push_back(static_cast<char>(0xF0 | (cp >> 18)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 12) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        }
    }
    return out;
}

// UTF-8 -> UTF-16 code units. Strict: an overlong, surrogate or out-of-range sequence becomes one U+FFFD, and a
// stray or truncated byte becomes U+FFFD by itself, so the result is always well-formed UTF-16. Names decrypted
// from a vault are attacker-influenced bytes; they must not reach Java as lone surrogates or garbage.
inline std::vector<uint16_t> utf8ToUtf16(const char* s, size_t n) {
    std::vector<uint16_t> u;
    u.reserve(n);
    const auto byteAt = [&](size_t i) { return static_cast<unsigned char>(s[i]); };
    const auto cont = [&](size_t i) { return i < n && (byteAt(i) & 0xC0) == 0x80; };
    for (size_t i = 0; i < n;) {
        const unsigned char c = byteAt(i);
        uint32_t cp = 0xFFFD;
        size_t len = 1;
        if (c < 0x80) {
            cp = c;
        } else if ((c & 0xE0) == 0xC0 && cont(i + 1)) {
            cp = ((c & 0x1Fu) << 6) | (byteAt(i + 1) & 0x3Fu);
            len = 2;
            if (cp < 0x80) cp = 0xFFFD;
        } else if ((c & 0xF0) == 0xE0 && cont(i + 1) && cont(i + 2)) {
            cp = ((c & 0x0Fu) << 12) | ((byteAt(i + 1) & 0x3Fu) << 6) | (byteAt(i + 2) & 0x3Fu);
            len = 3;
            if (cp < 0x800 || (cp >= 0xD800 && cp <= 0xDFFF)) cp = 0xFFFD;
        } else if ((c & 0xF8) == 0xF0 && cont(i + 1) && cont(i + 2) && cont(i + 3)) {
            cp = ((c & 0x07u) << 18) | ((byteAt(i + 1) & 0x3Fu) << 12) | ((byteAt(i + 2) & 0x3Fu) << 6) |
                 (byteAt(i + 3) & 0x3Fu);
            len = 4;
            if (cp < 0x10000 || cp > 0x10FFFF) cp = 0xFFFD;
        }
        i += len;
        if (cp >= 0x10000) {
            cp -= 0x10000;
            u.push_back(static_cast<uint16_t>(0xD800 + (cp >> 10)));
            u.push_back(static_cast<uint16_t>(0xDC00 + (cp & 0x3FF)));
        } else {
            u.push_back(static_cast<uint16_t>(cp));
        }
    }
    return u;
}

}  // namespace jniutf
