// Host-side test for utf16_utf8.h (the JNI-free core behind jni_utf8.h and jni_password_utf8.h):
//   g++ -std=c++17 -Ijni jni/test/utf16_utf8_test.cpp -o t && ./t
#include "utf16_utf8.h"
#include <cassert>
#include <cstdio>

using jniutf::utf16ToUtf8;
using jniutf::utf8ToUtf16;

static std::string enc(std::vector<uint16_t> u) { return utf16ToUtf8(u.data(), u.size()); }
static std::vector<uint16_t> dec(const std::string& s) { return utf8ToUtf16(s.data(), s.size()); }
using V = std::vector<uint16_t>;

int main() {
    // encode: BMP, supplementary (ONE 4-byte sequence, not two 3-byte ones), lone surrogates -> U+FFFD
    assert(enc({'a', 'b'}) == "ab");
    assert(enc({0x00E4, 0x6F22}) == "\xC3\xA4\xE6\xBC\xA2");
    assert(enc({'a', 0xD83D, 0xDE00, 'b'}) == "a\xF0\x9F\x98\x80" "b");
    assert(enc({0xDBFF, 0xDFFF}) == "\xF4\x8F\xBF\xBF");
    assert(enc({0xD83D}) == "\xEF\xBF\xBD");
    assert(enc({0xDE00, 'x'}) == "\xEF\xBF\xBD" "x");
    assert(enc({}) == "");

    // decode: valid sequences
    assert(dec("ab") == (V{'a', 'b'}));
    assert(dec("\xF0\x9F\x98\x80") == (V{0xD83D, 0xDE00}));
    assert(dec("\xE6\xBC\xA2") == (V{0x6F22}));

    // decode: malformed input never yields a lone surrogate or garbage -- U+FFFD for a bad complete sequence, or
    // for each stray / truncated byte
    assert(dec("\xFF") == (V{0xFFFD}));
    assert(dec("\xC3") == (V{0xFFFD}));                          // truncated 2-byte
    assert(dec("\xE6\xBC") == (V{0xFFFD, 0xFFFD}));              // truncated 3-byte (the continuation byte is itself invalid alone)
    assert(dec("\xC0\x80") == (V{0xFFFD}));                      // overlong NUL
    assert(dec("\xED\xA0\x80") == (V{0xFFFD}));                  // an encoded surrogate (CESU-8 half)
    assert(dec("\xF4\x90\x80\x80") == (V{0xFFFD}));              // > U+10FFFF
    assert(dec("a\x80z") == (V{'a', 0xFFFD, 'z'}));

    // round trip every scalar value
    for (uint32_t cp = 0; cp <= 0x10FFFF; cp++) {
        if (cp >= 0xD800 && cp <= 0xDFFF) continue;
        V u;
        if (cp >= 0x10000) { u.push_back(0xD800 + ((cp - 0x10000) >> 10)); u.push_back(0xDC00 + ((cp - 0x10000) & 0x3FF)); }
        else u.push_back(static_cast<uint16_t>(cp));
        const std::string s = utf16ToUtf8(u.data(), u.size());
        assert(dec(s) == u);
    }
    printf("utf16_utf8_test: all assertions passed\n");
    return 0;
}
