// Reads QR codes out of pictures: imaging/qr_image.cpp (the thumbnailer's decoders feeding ZXing) and
// imaging/qr_decode.cpp (the ZXing options shared with Android's camera path).
//
// Data driven: fixtures_qr/expected.tsv (made by make_qr_fixtures.py) says, per picture, what must come back. On top
// of that: the live effort, bad arguments, the size guard, an empty source, and many threads reading at once.
// Prints how long each picture took, so a change that makes the common case slower is visible.
#include <atomic>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <sstream>
#include <string>
#include <thread>
#include <vector>

#include "../qr_decode.h"
#include "../qr_image.h"
#include "../thumb.h"

#ifndef VE_QR_FIXTURE_DIR
#error "VE_QR_FIXTURE_DIR must point at imaging/test/fixtures_qr"
#endif

namespace {

int g_failures = 0;
#define CHECK(cond, ...)                                              \
    do {                                                              \
        if (!(cond)) {                                                \
            ++g_failures;                                             \
            std::printf("  FAIL %s:%d  %s  ", __FILE__, __LINE__, #cond); \
            std::printf(__VA_ARGS__);                                 \
            std::printf("\n");                                        \
        }                                                             \
    } while (0)

std::vector<uint8_t> readFile(const std::string& name) {
    std::ifstream f(std::string(VE_QR_FIXTURE_DIR) + "/" + name, std::ios::binary);
    return std::vector<uint8_t>((std::istreambuf_iterator<char>(f)), std::istreambuf_iterator<char>());
}

struct Row {
    std::string file, expected, text, looks;
};

std::vector<Row> readRows() {
    std::vector<Row> rows;
    std::ifstream f(std::string(VE_QR_FIXTURE_DIR) + "/expected.tsv");
    std::string line;
    while (std::getline(f, line)) {
        if (line.empty() || line[0] == '#') continue;
        std::vector<std::string> c;
        std::stringstream ss(line);
        std::string cell;
        while (std::getline(ss, cell, '\t')) c.push_back(cell);
        while (c.size() < 4) c.emplace_back();
        rows.push_back({c[0], c[1], c[2], c[3]});
    }
    return rows;
}

const char* name(veqr::ImageStatus s) {
    switch (s) {
        case veqr::ImageStatus::kOk: return "ok";
        case veqr::ImageStatus::kNoCode: return "nocode";
        case veqr::ImageStatus::kUnsupported: return "unsupported";
        case veqr::ImageStatus::kFailed: return "failed";
        case veqr::ImageStatus::kTooLarge: return "toolarge";
        case veqr::ImageStatus::kIoError: return "ioerror";
        case veqr::ImageStatus::kNoMemory: return "nomemory";
    }
    return "?";
}

double msSince(std::chrono::steady_clock::time_point t) {
    return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t).count();
}

constexpr uint64_t kMax = 256ull << 20;

void fixtures() {
    std::printf("fixtures\n");
    const auto rows = readRows();
    CHECK(rows.size() >= 10, "only %zu rows in expected.tsv", rows.size());
    for (const Row& r : rows) {
        const auto bytes = readFile(r.file);
        CHECK(!bytes.empty(), "%s is missing", r.file.c_str());
        veimg::MemorySource src(bytes.data(), bytes.size());
        std::string text;
        veqr::ImageReport rep;
        const auto t0 = std::chrono::steady_clock::now();
        const veqr::ImageStatus st = veqr::decodeImage(src, kMax, text, &rep);
        const double ms = msSince(t0);
        std::printf("  %-30s %-11s %7.1f ms  looks=%d  %dx%d -> %dx%d\n", r.file.c_str(), name(st), ms, rep.passes,
                    rep.sourceWidth, rep.sourceHeight, rep.lastWidth, rep.lastHeight);
        if (r.expected == "ok") {
            CHECK(st == veqr::ImageStatus::kOk, "%s: %s", r.file.c_str(), name(st));
            CHECK(text == r.text, "%s: wrong text '%s'", r.file.c_str(), text.c_str());
        } else if (r.expected == "nocode") {
            CHECK(st == veqr::ImageStatus::kNoCode, "%s: %s", r.file.c_str(), name(st));
            CHECK(text.empty(), "%s: text on a picture with no code", r.file.c_str());
        } else if (r.expected == "unsupported") {
            CHECK(st == veqr::ImageStatus::kUnsupported, "%s: %s", r.file.c_str(), name(st));
        } else {  // any: no crash, and never a wrong text
            if (st == veqr::ImageStatus::kOk) CHECK(text == r.text, "%s: wrong text", r.file.c_str());
        }
        if (r.looks != "-" && !r.looks.empty() && (st == veqr::ImageStatus::kOk || r.expected == "nocode")) {
            CHECK(rep.passes == std::atoi(r.looks.c_str()), "%s: %d looks, expected %s", r.file.c_str(), rep.passes,
                  r.looks.c_str());
        }
    }
}

// An 8-bit luminance plane of a PNG fixture, through the same decoder the engine uses.
bool lumaOf(const std::string& file, std::vector<uint8_t>& luma, int& w, int& h) {
    const auto bytes = readFile(file);
    veimg::MemorySource src(bytes.data(), bytes.size());
    veimg::Options opt;
    opt.targetSize = 4096;
    veimg::RawImage img;
    if (veimg::decodeRaw(src, opt, img) != veimg::Status::kOk) return false;
    w = img.width;
    h = img.height;
    luma.resize(static_cast<size_t>(w) * h);
    for (size_t i = 0; i < luma.size(); ++i) {
        const uint8_t* p = &img.px[i * img.channels];
        luma[i] = static_cast<uint8_t>((77u * p[0] + 150u * p[1] + 29u * p[2] + 128u) >> 8);
    }
    return true;
}

void liveAndArguments() {
    std::printf("live effort and arguments\n");
    std::vector<uint8_t> luma;
    int w = 0, h = 0;
    CHECK(lumaOf("otpauth.png", luma, w, h), "decode");
    const std::string expected = readRows().front().text;
    for (veqr::Effort e : {veqr::Effort::kLive, veqr::Effort::kStill}) {
        std::string text;
        CHECK(veqr::decodeGray(luma.data(), w, h, w, 0, e, text), "effort %d", static_cast<int>(e));
        CHECK(text == expected, "effort %d text '%s'", static_cast<int>(e), text.c_str());
    }
    // A plane with a row stride wider than the picture (what a camera's Y plane has).
    const int stride = w + 37;
    std::vector<uint8_t> padded(static_cast<size_t>(stride) * h, 0x55);
    for (int y = 0; y < h; ++y) std::copy(luma.begin() + static_cast<size_t>(y) * w, luma.begin() + static_cast<size_t>(y + 1) * w,
                                         padded.begin() + static_cast<size_t>(y) * stride);
    std::string text;
    CHECK(veqr::decodeGray(padded.data(), w, h, stride, 0, veqr::Effort::kLive, text) && text == expected, "stride");

    // A raw sensor frame turned a quarter: the 'rotation' argument turns it upright first.
    std::vector<uint8_t> turned(luma.size());
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) turned[static_cast<size_t>(x) * h + (h - 1 - y)] = luma[static_cast<size_t>(y) * w + x];
    text.clear();
    CHECK(veqr::decodeGray(turned.data(), h, w, h, 270, veqr::Effort::kLive, text) && text == expected, "rotation");

    text.clear();
    CHECK(!veqr::decodeGray(nullptr, w, h, w, 0, veqr::Effort::kLive, text), "null plane");
    CHECK(!veqr::decodeGray(luma.data(), 0, h, w, 0, veqr::Effort::kLive, text), "zero width");
    CHECK(!veqr::decodeGray(luma.data(), w, h, w - 1, 0, veqr::Effort::kLive, text), "stride < width");
    CHECK(text.empty(), "text after failures");
}

void guards() {
    std::printf("guards\n");
    const auto bytes = readFile("otpauth.png");
    {
        veimg::MemorySource src(bytes.data(), bytes.size());
        std::string text;
        CHECK(veqr::decodeImage(src, 100, text) == veqr::ImageStatus::kTooLarge, "size guard");
    }
    {
        veimg::MemorySource src(bytes.data(), 0);
        std::string text;
        CHECK(veqr::decodeImage(src, kMax, text) == veqr::ImageStatus::kFailed, "empty source");
    }
}

void threads() {
    std::printf("threads\n");
    const auto rows = readRows();
    const auto bytes = readFile("otpauth.jpg");
    const auto big = readFile("screenshot_4k_small_code.png");
    const std::string expected = rows.front().text;
    std::atomic<int> bad{0};
    std::vector<std::thread> pool;
    for (int t = 0; t < 8; ++t) {
        pool.emplace_back([&, t] {
            for (int i = 0; i < 12; ++i) {
                const auto& b = (i + t) % 4 == 0 ? big : bytes;
                veimg::MemorySource src(b.data(), b.size());
                std::string text;
                if (veqr::decodeImage(src, kMax, text) != veqr::ImageStatus::kOk || text != expected) ++bad;
            }
        });
    }
    for (auto& th : pool) th.join();
    CHECK(bad == 0, "%d wrong answers under concurrency", bad.load());
}

}  // namespace

int main() {
    CHECK(veqr::available(), "built without ZXing");
    fixtures();
    liveAndArguments();
    guards();
    threads();
    if (g_failures) {
        std::printf("%d FAILED\n", g_failures);
        return 1;
    }
    std::printf("all passed\n");
    return 0;
}
