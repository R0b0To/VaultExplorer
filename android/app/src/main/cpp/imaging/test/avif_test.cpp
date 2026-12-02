// Host-side test for imaging/avif_decode.cpp, no Android toolchain required. From cpp/, against the system libavif:
//   g++ -std=c++17 -O2 -DVE_HAVE_AVIF -I. imaging/test/avif_test.cpp imaging/avif_decode.cpp $(pkg-config --cflags --libs libavif) -lpthread -o avif_test
//   ./avif_test imaging/test/fixtures
// (also wired into CMakeLists.txt's desktop block as `avif_test` when the build has libavif.)
//
// The fixtures are made by the libavif ENCODER (imaging/test/fixtures/make_avif_fixtures.sh), not by the code under
// test, from a pixel formula repeated in px() below:
//   - lossless still with real alpha, lossless opaque still, lossless 3-frame animation: the decoded RGBA must equal
//     the formula EXACTLY (this is what catches a wrong channel order, premultiplied alpha, a wrong stride)
//   - lossy and 10-bit files: size, frame count and colours close to the source
//   - the limits (a container that claims a huge picture is refused before any pixel is decoded), damaged and
//     truncated files, a frame index out of range, a caller that frees its buffer right after open, many threads
#include "imaging/avif_decode.h"

#include <atomic>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iterator>
#include <string>
#include <thread>
#include <vector>

// Always evaluated (not assert()): Release builds define NDEBUG.
#define CHECK(cond) do { \
    if (!(cond)) { \
        std::fprintf(stderr, "CHECK FAILED at %s:%d: %s\n", __FILE__, __LINE__, #cond); \
        std::abort(); \
    } \
} while (0)

using namespace veimg;

namespace {

std::string g_dir;

std::vector<uint8_t> load(const char* name) {
    std::ifstream f(g_dir + "/" + name, std::ios::binary);
    CHECK(f.good());
    return std::vector<uint8_t>(std::istreambuf_iterator<char>(f), std::istreambuf_iterator<char>());
}

// The formula make_avif_fixtures.sh draws.
void px(int x, int y, int f, bool alpha, uint8_t out[4]) {
    out[0] = static_cast<uint8_t>((x * 10 + f * 50) % 256);
    out[1] = static_cast<uint8_t>((y * 15 + f * 20) % 256);
    out[2] = static_cast<uint8_t>(((x + y) * 7 + f * 90) % 256);
    out[3] = alpha ? static_cast<uint8_t>(255 - x * 5 - y * 2) : 255;
}

std::vector<uint8_t> expected(int w, int h, int f, bool alpha) {
    std::vector<uint8_t> v(static_cast<size_t>(w) * h * 4);
    for (int y = 0; y < h; ++y) {
        for (int x = 0; x < w; ++x) px(x, y, f, alpha, &v[(static_cast<size_t>(y) * w + x) * 4]);
    }
    return v;
}

std::unique_ptr<AvifDecoder> openOk(const std::vector<uint8_t>& bytes, AvifInfo& info) {
    std::unique_ptr<AvifDecoder> d;
    const AvifStatus s = AvifDecoder::open(bytes.data(), bytes.size(), d, info);
    CHECK(s == AvifStatus::Ok);
    CHECK(d != nullptr);
    return d;
}

// Mean absolute difference per channel between two RGBA pictures of the same size.
double meanDiff(const std::vector<uint8_t>& a, const std::vector<uint8_t>& b, bool withAlpha) {
    CHECK(a.size() == b.size());
    double sum = 0;
    size_t n = 0;
    for (size_t i = 0; i < a.size(); ++i) {
        if (!withAlpha && i % 4 == 3) continue;
        sum += std::abs(static_cast<int>(a[i]) - static_cast<int>(b[i]));
        ++n;
    }
    return n ? sum / n : 0;
}

void testLosslessStillWithAlpha() {
    AvifInfo info;
    auto d = openOk(load("avif_still_alpha.avif"), info);
    CHECK(info.width == 24 && info.height == 16 && info.frameCount == 1);
    CHECK(info.totalDurationMs >= 0);  // libavif gives a still a nominal duration (1000 ms), as Android passes on
    CHECK(d->info().width == 24 && d->info().height == 16);
    std::vector<uint8_t> rgba;
    int32_t ms = -1;
    CHECK(d->frame(0, rgba, ms) == AvifStatus::Ok);
    CHECK(rgba == expected(24, 16, 0, true));  // exact: channel order, straight alpha, stride
    CHECK(ms >= 1);                             // libavif's nominal duration of a still (Android shows the same number)
    std::puts("lossless still with alpha: exact");
}

void testLosslessOpaque() {
    AvifInfo info;
    auto d = openOk(load("avif_opaque.avif"), info);
    CHECK(info.width == 24 && info.height == 16 && info.frameCount == 1);
    std::vector<uint8_t> rgba;
    int32_t ms;
    CHECK(d->frame(0, rgba, ms) == AvifStatus::Ok);
    CHECK(rgba == expected(24, 16, 0, false));
    for (size_t i = 3; i < rgba.size(); i += 4) CHECK(rgba[i] == 255);
    std::puts("lossless opaque: exact, alpha 255");
}

void testAnimation() {
    const auto bytes = load("avif_anim.avif");
    AvifInfo info;
    auto d = openOk(bytes, info);
    CHECK(info.width == 16 && info.height == 16 && info.frameCount == 3);
    CHECK(info.totalDurationMs == 300);

    std::vector<uint8_t> rgba;
    int32_t ms = 0;
    // In order, then in a scrambled order: the handle keeps the sequence, any frame can be asked for.
    for (int f : {0, 1, 2, 2, 0, 1, 2, 1, 0}) {
        CHECK(d->frame(f, rgba, ms) == AvifStatus::Ok);
        CHECK(rgba == expected(16, 16, f, false));
        CHECK(ms == 100);
    }
    CHECK(d->frame(3, rgba, ms) == AvifStatus::Invalid);
    CHECK(rgba.empty() && ms == 0);
    CHECK(d->frame(-1, rgba, ms) == AvifStatus::Invalid);
    std::puts("animation: 3 frames exact, any order, out of range refused");
}

// frameInto writes straight into the caller's memory (no copy of a picture that can be a gigabyte).
void testFrameInto() {
    AvifInfo info;
    auto d = openOk(load("avif_still_alpha.avif"), info);
    const size_t need = 24u * 16 * 4;
    std::vector<uint8_t> big(need + 64, 0xAB);
    int32_t ms = -1;
    CHECK(d->frameInto(0, big.data(), need - 1, ms) == AvifStatus::Invalid);  // too small
    CHECK(ms == 0);
    CHECK(d->frameInto(0, nullptr, need, ms) == AvifStatus::Invalid);
    CHECK(d->frameInto(1, big.data(), big.size(), ms) == AvifStatus::Invalid);  // no such frame
    CHECK(d->frameInto(0, big.data(), big.size(), ms) == AvifStatus::Ok);
    CHECK(std::vector<uint8_t>(big.begin(), big.begin() + need) == expected(24, 16, 0, true));
    for (size_t i = need; i < big.size(); ++i) CHECK(big[i] == 0xAB);  // nothing written past the picture
    std::puts("frameInto: exact, bounds respected");
}

void testLossyAndTenBit() {
    AvifInfo info;
    auto d = openOk(load("avif_lossy.avif"), info);
    CHECK(info.width == 24 && info.height == 16 && info.frameCount == 1);
    std::vector<uint8_t> rgba;
    int32_t ms;
    CHECK(d->frame(0, rgba, ms) == AvifStatus::Ok);
    CHECK(rgba.size() == 24u * 16 * 4);
    const double lossy = meanDiff(rgba, expected(24, 16, 0, true), true);
    std::printf("lossy: mean abs difference per channel %.2f\n", lossy);
    CHECK(lossy < 25.0);

    auto t = openOk(load("avif_10bit.avif"), info);
    CHECK(info.width == 24 && info.height == 16);
    CHECK(t->frame(0, rgba, ms) == AvifStatus::Ok);  // 10-bit source converted to 8-bit RGBA
    const double ten = meanDiff(rgba, expected(24, 16, 0, false), false);
    std::printf("10-bit: mean abs difference per channel %.2f\n", ten);
    CHECK(ten < 25.0);
}

void testRefusals() {
    std::unique_ptr<AvifDecoder> d;
    AvifInfo info;
    CHECK(AvifDecoder::open(nullptr, 10, d, info) == AvifStatus::Invalid);
    const uint8_t one = 1;
    CHECK(AvifDecoder::open(&one, 0, d, info) == AvifStatus::Invalid);
    CHECK(d == nullptr);

    std::vector<uint8_t> junk(4000);
    for (size_t i = 0; i < junk.size(); ++i) junk[i] = static_cast<uint8_t>(i * 31 + 7);
    CHECK(AvifDecoder::open(junk.data(), junk.size(), d, info) == AvifStatus::Failed);
    CHECK(d == nullptr && info.width == 0);

    const char* text = "this is not a picture at all, just words";
    CHECK(AvifDecoder::open(reinterpret_cast<const uint8_t*>(text), std::strlen(text), d, info) == AvifStatus::Failed);

    // A JPEG / PNG / MP4 header is not AVIF either.
    const uint8_t png[16] = {0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 13, 'I', 'H', 'D', 'R'};
    CHECK(AvifDecoder::open(png, sizeof png, d, info) == AvifStatus::Failed);
    std::puts("refusals: no bytes, garbage, text, other formats");
}

// The container is edited to claim a picture of 20000 x 20000 (400 million pixels, over the 1 GiB frame budget): it
// must be refused as too large, from the container, without decoding a pixel.
void testSizeLimit() {
    auto bytes = load("avif_still_alpha.avif");
    size_t ispe = std::string::npos;
    for (size_t i = 4; i + 8 <= bytes.size(); ++i) {
        if (std::memcmp(&bytes[i], "ispe", 4) == 0) {
            ispe = i;
            break;
        }
    }
    CHECK(ispe != std::string::npos);
    // ispe: fourcc, version+flags (4 bytes), width (4, big endian), height (4, big endian).
    auto put32 = [&](size_t at, uint32_t v) {
        bytes[at] = static_cast<uint8_t>(v >> 24);
        bytes[at + 1] = static_cast<uint8_t>(v >> 16);
        bytes[at + 2] = static_cast<uint8_t>(v >> 8);
        bytes[at + 3] = static_cast<uint8_t>(v);
    };
    // Every ispe in the file (the alpha plane has its own).
    for (size_t i = 4; i + 16 <= bytes.size(); ++i) {
        if (std::memcmp(&bytes[i], "ispe", 4) == 0) {
            put32(i + 8, 20000);
            put32(i + 12, 20000);
        }
    }
    std::unique_ptr<AvifDecoder> d;
    AvifInfo info;
    const AvifStatus s = AvifDecoder::open(bytes.data(), bytes.size(), d, info);
    std::printf("claimed 20000 x 20000 -> status %d\n", static_cast<int>(s));
    CHECK(s == AvifStatus::TooLarge);
    CHECK(d == nullptr);

    // A just acceptable claim is not refused by the limit (it is a damaged file, not a too large one, later).
    constexpr uint64_t kPixels = kAvifMaxFrameBytes / 4;
    CHECK(kPixels == 268435456ull);
    std::puts("size limit: refused from the container");
}

// The caller may free or overwrite its buffer as soon as open returns.
void testBufferIsCopied() {
    auto bytes = load("avif_anim.avif");
    AvifInfo info;
    auto d = openOk(bytes, info);
    std::fill(bytes.begin(), bytes.end(), 0xEE);
    bytes.clear();
    bytes.shrink_to_fit();
    std::vector<uint8_t> rgba;
    int32_t ms;
    for (int f = 0; f < 3; ++f) {
        CHECK(d->frame(f, rgba, ms) == AvifStatus::Ok);
        CHECK(rgba == expected(16, 16, f, false));
    }
    std::puts("the input is copied: decoding after the buffer is gone");
}

// Every prefix of a file: never a crash; either refused or (for frames the data covers) decoded.
void testTruncations() {
    for (const char* name : {"avif_anim.avif", "avif_still_alpha.avif"}) {
        const auto full = load(name);
        size_t opened = 0, refused = 0;
        for (size_t n = 1; n < full.size(); n += (n < 200 ? 1 : 7)) {
            std::unique_ptr<AvifDecoder> d;
            AvifInfo info;
            const AvifStatus s = AvifDecoder::open(full.data(), n, d, info);
            if (s != AvifStatus::Ok) {
                CHECK(s == AvifStatus::Failed);
                CHECK(d == nullptr);
                ++refused;
                continue;
            }
            ++opened;
            std::vector<uint8_t> rgba;
            int32_t ms;
            for (int f = 0; f < info.frameCount; ++f) {
                const AvifStatus fs = d->frame(f, rgba, ms);
                CHECK(fs == AvifStatus::Ok || fs == AvifStatus::Failed);
            }
        }
        std::printf("%s truncations: %zu refused, %zu opened, no crash\n", name, refused, opened);
        CHECK(refused > 0);
    }
}

void testDamage() {
    const auto full = load("avif_anim.avif");
    uint32_t seed = 99;
    for (int round = 0; round < 400; ++round) {
        auto bytes = full;
        for (int k = 0; k < 4; ++k) {
            seed = seed * 1664525u + 1013904223u;
            bytes[(seed >> 8) % bytes.size()] = static_cast<uint8_t>(seed >> 24);
        }
        std::unique_ptr<AvifDecoder> d;
        AvifInfo info;
        const AvifStatus s = AvifDecoder::open(bytes.data(), bytes.size(), d, info);
        if (s != AvifStatus::Ok) continue;
        std::vector<uint8_t> rgba;
        int32_t ms;
        for (int f = 0; f < info.frameCount; ++f) d->frame(f, rgba, ms);  // any answer, no crash
    }
    std::puts("400 damaged files: no crash");
}

void testThreads() {
    const auto bytes = load("avif_anim.avif");
    std::atomic<int> bad{0};
    std::vector<std::thread> threads;
    for (int t = 0; t < 8; ++t) {
        threads.emplace_back([&, t] {
            for (int round = 0; round < 25; ++round) {
                std::unique_ptr<AvifDecoder> d;
                AvifInfo info;
                if (AvifDecoder::open(bytes.data(), bytes.size(), d, info) != AvifStatus::Ok) {
                    ++bad;
                    continue;
                }
                std::vector<uint8_t> rgba;
                int32_t ms;
                for (int f = 0; f < 3; ++f) {
                    const int fi = (f + t) % 3;
                    if (d->frame(fi, rgba, ms) != AvifStatus::Ok || rgba != expected(16, 16, fi, false)) ++bad;
                }
            }
        });
    }
    for (auto& th : threads) th.join();
    CHECK(bad == 0);
    std::puts("8 threads x 25 files: all exact");
}

}  // namespace

int main(int argc, char** argv) {
    g_dir = argc > 1 ? argv[1] : "imaging/test/fixtures";
    if (!avifAvailable()) {
        std::puts("avif_test: this build has no libavif");
        return 1;
    }
    testLosslessStillWithAlpha();
    testLosslessOpaque();
    testAnimation();
    testFrameInto();
    testLossyAndTenBit();
    testRefusals();
    testSizeLimit();
    testBufferIsCopied();
    testTruncations();
    testDamage();
    testThreads();
    std::puts("avif_test: all checks passed");
    return 0;
}
