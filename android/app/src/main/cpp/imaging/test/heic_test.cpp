// Host-side test for imaging/heic_decode.cpp, no Android toolchain required. From cpp/, against an FFmpeg built like
// ffmpeg_deps.cmake builds it (HEVC decoder + swscale), e.g. with prefix $FF:
//   g++ -std=c++17 -O1 -g -fsanitize=address,undefined -DVE_HAVE_FFMPEG -I. -I$FF/include
//       imaging/test/heic_test.cpp imaging/heic_decode.cpp imaging/avif_decode.cpp
//       $FF/lib/libswscale.a $FF/lib/libavcodec.a $FF/lib/libavutil.a -lpthread -lm -o heic_test
// (one command line; wrapped here)
//   ./heic_test imaging/test/fixtures
// (also wired into CMakeLists.txt's desktop block as `heic_test` when the build has FFmpeg.)
//
// The fixtures are made by libheif's ENCODER and checked against libheif's DECODER (imaging/test/fixtures/
// make_heic_fixtures.py), not by the code under test:
//   - every heic_<name>.heic is decoded here and compared, sample by sample, with the heic_<name>.rgb libheif made
//     of it. The comparison has a tolerance (heic_manifest.txt) because the YUV -> RGB conversion and the chroma
//     upsampling are not bit-identical between swscale and libheif; HEVC decoding itself is exact, so the structure
//     of the picture (which tile goes where, which way a rotation turns, where a crop starts, what alpha is) has to
//     agree everywhere, and an error of one pixel in those would show as a large difference at the edges.
//   - the limits (a container that claims a huge picture is refused before any pixel is decoded, a lying size),
//     damaged and truncated files, a caller that frees its buffer right after open, many threads
#include "imaging/heic_decode.h"

#include <atomic>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iterator>
#include <sstream>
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

std::vector<uint8_t> load(const std::string& name) {
    std::ifstream f(g_dir + "/" + name, std::ios::binary);
    CHECK(f.good());
    return std::vector<uint8_t>(std::istreambuf_iterator<char>(f), std::istreambuf_iterator<char>());
}

struct Case {
    std::string name;
    int w = 0, h = 0, channels = 3;
    double meanTol = 0;
    int maxTol = 0;
};

std::vector<Case> manifest() {
    const std::vector<uint8_t> raw = load("heic_manifest.txt");
    std::istringstream in(std::string(raw.begin(), raw.end()));
    std::vector<Case> out;
    Case c;
    while (in >> c.name >> c.w >> c.h >> c.channels >> c.meanTol >> c.maxTol) out.push_back(c);
    CHECK(!out.empty());
    return out;
}

// Offset of the first occurrence of the four-character code [type] in [file] (its box starts 4 bytes earlier).
size_t findBox(const std::vector<uint8_t>& file, const char* type) {
    for (size_t i = 4; i + 4 <= file.size(); ++i) {
        if (std::memcmp(&file[i], type, 4) == 0) return i;
    }
    CHECK(false);
    return 0;
}

void putBe32(std::vector<uint8_t>& v, size_t at, uint32_t x) {
    v[at] = static_cast<uint8_t>(x >> 24);
    v[at + 1] = static_cast<uint8_t>(x >> 16);
    v[at + 2] = static_cast<uint8_t>(x >> 8);
    v[at + 3] = static_cast<uint8_t>(x);
}

// ── every fixture against libheif's pixels ────────────────────────────────────────────────────────────────────────

void testFixturesAgainstLibheif() {
    for (const Case& c : manifest()) {
        const std::vector<uint8_t> file = load("heic_" + c.name + ".heic");
        const std::vector<uint8_t> want = load("heic_" + c.name + ".rgb");
        CHECK(want.size() == static_cast<size_t>(c.w) * c.h * c.channels);

        std::unique_ptr<AvifDecoder> dec;
        AvifInfo info;
        CHECK(openHeic(file.data(), file.size(), dec, info) == AvifStatus::Ok);
        CHECK(info.width == c.w && info.height == c.h);
        CHECK(info.frameCount == 1);

        std::vector<uint8_t> rgba;
        int32_t duration = 0;
        CHECK(dec->frame(0, rgba, duration) == AvifStatus::Ok);
        CHECK(rgba.size() == static_cast<size_t>(c.w) * c.h * 4);
        CHECK(duration > 0);

        double sum = 0;
        int worst = 0;
        size_t samples = 0;
        for (size_t px = 0; px < static_cast<size_t>(c.w) * c.h; ++px) {
            for (int ch = 0; ch < c.channels; ++ch) {
                const int d = std::abs(static_cast<int>(rgba[px * 4 + ch]) - static_cast<int>(want[px * c.channels + ch]));
                sum += d;
                worst = std::max(worst, d);
                ++samples;
            }
            if (c.channels == 3) CHECK(rgba[px * 4 + 3] == 255);  // an opaque picture decodes opaque
        }
        const double mean = sum / static_cast<double>(samples);
        std::printf("  %-16s %3dx%-3d  mean |diff| %.3f (<= %.1f)  max %3d (<= %d)\n", c.name.c_str(), c.w, c.h, mean, c.meanTol, worst, c.maxTol);
        CHECK(mean <= c.meanTol);
        CHECK(worst <= c.maxTol);
    }
}

// ── what it is handed ─────────────────────────────────────────────────────────────────────────────────────────────

void testBrands() {
    for (const char* name : {"heic_plain.heic", "heic_grid.heic", "heic_alpha.heic"}) {
        const std::vector<uint8_t> f = load(name);
        CHECK(looksLikeHeic(f.data(), f.size()));
        CHECK(!looksLikeAvifBrand(f.data(), f.size()));
    }
    // AVIF is not HEIC, and says so in its brands.
    for (const char* name : {"avif_opaque.avif", "avif_lossy.avif", "avif_anim.avif"}) {
        const std::vector<uint8_t> f = load(name);
        CHECK(!looksLikeHeic(f.data(), f.size()));
        CHECK(looksLikeAvifBrand(f.data(), f.size()));
        std::unique_ptr<AvifDecoder> dec;
        AvifInfo info;
        CHECK(openHeic(f.data(), f.size(), dec, info) != AvifStatus::Ok);  // no hvc1 picture in it
        CHECK(!dec);
    }
    // Neither is anything else.
    const std::vector<uint8_t> mp4 = load("h264.mp4");
    CHECK(!looksLikeHeic(mp4.data(), mp4.size()));
    CHECK(!looksLikeHeic(nullptr, 0));
    const uint8_t junk[40] = {1, 2, 3, 4, 5, 6, 7, 8, 9};
    CHECK(!looksLikeHeic(junk, sizeof junk));
    CHECK(!looksLikeAvifBrand(junk, sizeof junk));
    // A bare mif1 (the generic still-picture brand) counts, an ftyp too short to hold a brand does not.
    uint8_t mif1[24] = {0, 0, 0, 24, 'f', 't', 'y', 'p', 'm', 'i', 'f', '1', 0, 0, 0, 0, 'm', 'i', 'f', '1', 0, 0, 0, 0};
    CHECK(looksLikeHeic(mif1, sizeof mif1));
    CHECK(!looksLikeHeic(mif1, 11));
}

void testInterface() {
    const std::vector<uint8_t> file = load("heic_plain.heic");
    std::unique_ptr<AvifDecoder> dec;
    AvifInfo info;
    CHECK(openHeic(file.data(), file.size(), dec, info) == AvifStatus::Ok);
    std::vector<uint8_t> out(static_cast<size_t>(info.width) * info.height * 4);
    int32_t duration = 0;
    CHECK(dec->frameInto(0, out.data(), out.size(), duration) == AvifStatus::Ok);
    // One frame only; a buffer that is too small is refused rather than overrun.
    CHECK(dec->frameInto(1, out.data(), out.size(), duration) == AvifStatus::Invalid);
    CHECK(dec->frameInto(-1, out.data(), out.size(), duration) == AvifStatus::Invalid);
    CHECK(dec->frameInto(0, out.data(), out.size() - 1, duration) == AvifStatus::Invalid);
    CHECK(dec->frameInto(0, nullptr, out.size(), duration) == AvifStatus::Invalid);
    std::vector<uint8_t> rgba;
    CHECK(dec->frame(1, rgba, duration) == AvifStatus::Invalid);
    CHECK(rgba.empty());
    // Decoding again gives the same picture (nothing is consumed by a decode).
    std::vector<uint8_t> again(out.size());
    CHECK(dec->frameInto(0, again.data(), again.size(), duration) == AvifStatus::Ok);
    CHECK(again == out);
    // A buffer with garbage in it is fully overwritten, including the alpha channel.
    std::vector<uint8_t> dirty(out.size(), 0xAB);
    CHECK(dec->frameInto(0, dirty.data(), dirty.size(), duration) == AvifStatus::Ok);
    CHECK(dirty == out);
}

void testCallerMayFreeItsBuffer() {
    std::vector<uint8_t> file = load("heic_grid.heic");
    const std::vector<uint8_t> original = file;
    std::unique_ptr<AvifDecoder> dec;
    AvifInfo info;
    CHECK(openHeic(file.data(), file.size(), dec, info) == AvifStatus::Ok);
    std::vector<uint8_t> before;
    int32_t d = 0;
    // Overwrite the caller's buffer the way a reused or freed allocation would be, then decode.
    std::fill(file.begin(), file.end(), 0xEE);
    file.clear();
    file.shrink_to_fit();
    CHECK(dec->frame(0, before, d) == AvifStatus::Ok);
    std::unique_ptr<AvifDecoder> ref;
    AvifInfo ri;
    CHECK(openHeic(original.data(), original.size(), ref, ri) == AvifStatus::Ok);
    std::vector<uint8_t> after;
    CHECK(ref->frame(0, after, d) == AvifStatus::Ok);
    CHECK(before == after);
}

// ── refusals and limits ───────────────────────────────────────────────────────────────────────────────────────────

void testRefusals() {
    std::unique_ptr<AvifDecoder> dec;
    AvifInfo info;
    CHECK(openHeic(nullptr, 0, dec, info) == AvifStatus::Invalid);
    const uint8_t one = 0;
    CHECK(openHeic(&one, 0, dec, info) == AvifStatus::Invalid);
    CHECK(!dec);
    std::vector<uint8_t> junk(4096);
    for (size_t i = 0; i < junk.size(); ++i) junk[i] = static_cast<uint8_t>(i * 31 + 7);
    CHECK(openHeic(junk.data(), junk.size(), dec, info) == AvifStatus::Failed);
    CHECK(!dec);
    CHECK(info.width == 0);

    // A file cut off anywhere is never "ok" once the coded data (or the box that locates it) is missing.
    for (const char* name : {"heic_plain.heic", "heic_grid.heic", "heic_grid_idat.heic"}) {
        const std::vector<uint8_t> f = load(name);
        for (const size_t cut : {size_t(1), size_t(7), size_t(8), size_t(20), size_t(60), size_t(200), f.size() / 2, f.size() - 1}) {
            std::unique_ptr<AvifDecoder> d;
            AvifInfo i;
            std::vector<uint8_t> cutFile(f.begin(), f.begin() + static_cast<std::ptrdiff_t>(cut));
            const AvifStatus s = openHeic(cutFile.data(), cutFile.size(), d, i);
            if (s == AvifStatus::Ok) {
                std::vector<uint8_t> rgba;
                int32_t dur;
                CHECK(d->frame(0, rgba, dur) != AvifStatus::Ok);  // opens (the meta box is whole) but cannot decode
                CHECK(rgba.empty());
            } else {
                CHECK(!d);
            }
        }
    }
}

// A picture whose alpha plane is damaged is still a picture: it is shown, opaque, rather than not at all. (The coded
// data of the colour image comes first in the file; cutting the end off takes only the alpha plane's.)
void testDamagedAlphaStillShowsThePicture() {
    const std::vector<uint8_t> f = load("heic_alpha.heic");
    std::unique_ptr<AvifDecoder> whole;
    AvifInfo wi;
    CHECK(openHeic(f.data(), f.size(), whole, wi) == AvifStatus::Ok);
    std::vector<uint8_t> full;
    int32_t d;
    CHECK(whole->frame(0, full, d) == AvifStatus::Ok);
    bool hasTransparency = false;
    for (size_t i = 3; i < full.size(); i += 4) hasTransparency |= full[i] != 255;
    CHECK(hasTransparency);  // the undamaged file really has an alpha plane, so the next check means something

    std::vector<uint8_t> cut(f.begin(), f.end() - 1);
    std::unique_ptr<AvifDecoder> dec;
    AvifInfo info;
    CHECK(openHeic(cut.data(), cut.size(), dec, info) == AvifStatus::Ok);
    std::vector<uint8_t> rgba;
    CHECK(dec->frame(0, rgba, d) == AvifStatus::Ok);
    CHECK(info.width == wi.width && info.height == wi.height);
    CHECK(rgba.size() == full.size());
    for (size_t i = 3; i < rgba.size(); i += 4) CHECK(rgba[i] == 255);   // no alpha: opaque
    for (size_t i = 0; i < rgba.size(); i += 4) {                         // and the colours are the picture's
        CHECK(rgba[i] == full[i] || std::abs(static_cast<int>(rgba[i]) - static_cast<int>(full[i])) <= 5 || full[i + 3] != 255);
    }
}

void testSizeLimits() {
    // A container that claims a gigantic picture is refused from its boxes alone, before a pixel is decoded.
    for (const uint32_t side : {20000u, 30000u, 60000u}) {
        std::vector<uint8_t> f = load("heic_plain.heic");
        const size_t at = findBox(f, "ispe") + 8;  // after the 4 type bytes and version/flags
        putBe32(f, at, side);
        putBe32(f, at + 4, side);
        std::unique_ptr<AvifDecoder> dec;
        AvifInfo info;
        CHECK(openHeic(f.data(), f.size(), dec, info) == AvifStatus::TooLarge);
        CHECK(!dec);
    }
    // A grid claiming more tiles than the limit.
    {
        std::vector<uint8_t> f = load("heic_grid_idat.heic");
        const size_t idat = findBox(f, "idat") + 4;
        CHECK(f[idat] == 0 && f[idat + 2] == 1 && f[idat + 3] == 1);  // version 0, 2 x 2 tiles: the descriptor
        f[idat + 2] = 255;
        f[idat + 3] = 255;  // 256 x 256 tiles
        std::unique_ptr<AvifDecoder> dec;
        AvifInfo info;
        CHECK(openHeic(f.data(), f.size(), dec, info) == AvifStatus::TooLarge);
    }
    // A size that is only a little smaller than the coded picture is fine (the top-left part is shown): the container
    // may crop. One that is larger than the coded picture cannot be satisfied.
    {
        std::vector<uint8_t> f = load("heic_plain.heic");
        const size_t at = findBox(f, "ispe") + 8;
        putBe32(f, at, 40);
        putBe32(f, at + 4, 32);
        std::unique_ptr<AvifDecoder> dec;
        AvifInfo info;
        CHECK(openHeic(f.data(), f.size(), dec, info) == AvifStatus::Ok);
        CHECK(info.width == 40 && info.height == 32);
        std::vector<uint8_t> rgba;
        int32_t d;
        CHECK(dec->frame(0, rgba, d) == AvifStatus::Ok);
        CHECK(rgba.size() == 40u * 32 * 4);
    }
    {
        std::vector<uint8_t> f = load("heic_plain.heic");
        const size_t at = findBox(f, "ispe") + 8;
        putBe32(f, at, 160);
        putBe32(f, at + 4, 128);
        std::unique_ptr<AvifDecoder> dec;
        AvifInfo info;
        CHECK(openHeic(f.data(), f.size(), dec, info) == AvifStatus::Ok);  // the container is consistent...
        std::vector<uint8_t> rgba;
        int32_t d;
        CHECK(dec->frame(0, rgba, d) == AvifStatus::Failed);  // ...the stream is not what it says
        CHECK(rgba.empty());
    }
}

// Damaged files must never crash or hang, whatever they decode to. Run under ASan / UBSan this is the part that finds
// out of range reads: a deterministic sweep of byte changes across the container and the coded data.
void testDamage() {
    uint32_t seed = 12345;
    const auto next = [&seed]() {
        seed = seed * 1664525u + 1013904223u;
        return seed >> 8;
    };
    int opened = 0, decoded = 0, total = 0;
    for (const char* name : {"heic_plain.heic", "heic_grid.heic", "heic_alpha_prem.heic", "heic_rot1_mir0.heic", "heic_padded.heic"}) {
        const std::vector<uint8_t> original = load(name);
        for (int round = 0; round < 400; ++round) {
            std::vector<uint8_t> f = original;
            const int flips = 1 + static_cast<int>(next() % 4);
            for (int k = 0; k < flips; ++k) {
                // Half of the damage lands in the first 400 bytes, where the boxes are.
                const size_t at = (next() % 2) ? next() % std::min<size_t>(400, f.size()) : next() % f.size();
                f[at] = static_cast<uint8_t>(next());
            }
            std::unique_ptr<AvifDecoder> dec;
            AvifInfo info;
            ++total;
            if (openHeic(f.data(), f.size(), dec, info) != AvifStatus::Ok) continue;
            ++opened;
            std::vector<uint8_t> rgba;
            int32_t d;
            if (dec->frame(0, rgba, d) == AvifStatus::Ok) ++decoded;
        }
    }
    std::printf("  damaged files: %d tried, %d opened, %d decoded; none crashed\n", total, opened, decoded);
}

// ── many threads at once ──────────────────────────────────────────────────────────────────────────────────────────

void testThreads() {
    const std::vector<uint8_t> file = load("heic_grid_rot1.heic");
    std::unique_ptr<AvifDecoder> ref;
    AvifInfo info;
    CHECK(openHeic(file.data(), file.size(), ref, info) == AvifStatus::Ok);
    std::vector<uint8_t> want;
    int32_t d;
    CHECK(ref->frame(0, want, d) == AvifStatus::Ok);

    std::atomic<int> bad{0};
    std::vector<std::thread> pool;
    for (int t = 0; t < 8; ++t) {
        pool.emplace_back([&]() {
            for (int i = 0; i < 20; ++i) {
                std::unique_ptr<AvifDecoder> dec;
                AvifInfo ti;
                std::vector<uint8_t> got;
                int32_t dur;
                if (openHeic(file.data(), file.size(), dec, ti) != AvifStatus::Ok || dec->frame(0, got, dur) != AvifStatus::Ok || got != want) ++bad;
            }
        });
    }
    for (std::thread& t : pool) t.join();
    CHECK(bad == 0);
}

}  // namespace

int main(int argc, char** argv) {
    g_dir = argc > 1 ? argv[1] : "imaging/test/fixtures";
    std::setvbuf(stdout, nullptr, _IOLBF, 0);  // a failed CHECK aborts; what was printed before it must not be lost
    if (!heicAvailable()) {
        std::puts("heic_test: this build has no HEVC decoder");
        return 1;
    }
    std::puts("fixtures against libheif:");
    testFixturesAgainstLibheif();
    testBrands();
    testInterface();
    testCallerMayFreeItsBuffer();
    testRefusals();
    testDamagedAlphaStillShowsThePicture();
    testSizeLimits();
    testDamage();
    testThreads();
    std::puts("heic_test: all passed");
    return 0;
}
