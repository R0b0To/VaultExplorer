// Host-side test of the split / join C ABI (ffi/ve_xfer.cpp) over the real xfer/ code and the real file
// system. The engine hooks the ABI reports through (progress, cancellation) are replaced by recording stubs.
//
// g++ -std=c++20 ve_xfer_test.cpp ../ve_xfer.cpp ../../xfer/xfer_host.cpp ../../xfer/xfer_split.cpp ../../xfer/xfer_hash.cpp ../../crypto/ve_crypto.cpp -I.. -I../.. -I$BSSL/include $BSSL_BUILD/libdecrepit.a $BSSL_BUILD/libcrypto.a -lpthread -o ve_xfer_test && ./ve_xfer_test
#include "../ve_engine.h"

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <random>
#include <set>
#include <string>
#include <vector>
#include <unistd.h>

#include "../../platform/engine_hooks.h"

namespace fs = std::filesystem;
using Bytes = std::vector<uint8_t>;

static int g_checks = 0, g_failed = 0;
#define CHECK(cond) do { g_checks++; if (!(cond)) { g_failed++; std::printf("  FAIL %s:%d  %s\n", __FILE__, __LINE__, #cond); } } while (0)

// ve_buffer_free lives in ve_engine.cpp, which this test does not link.
extern "C" void ve_buffer_free(ve_buffer* buf) {
    if (!buf) return;
    std::free(buf->data);
    buf->data = nullptr;
    buf->len = 0;
}

// ---- engine hook stubs ------------------------------------------------------------------------------------
static int g_progressOp = 0;
static uint64_t g_lastDone = 0, g_lastTotal = 0;
static int g_progressCalls = 0;
static int g_cancelOp = 0;                 // ops cancelled once this many bytes were reported
static int64_t g_cancelAtBytes = -1;

void reportSplitJoinProgress(int opId, uint64_t done, uint64_t total) {
    g_progressOp = opId; g_lastDone = done; g_lastTotal = total; ++g_progressCalls;
}
bool isSplitJoinCancelled(int opId) {
    return opId == g_cancelOp && g_cancelAtBytes >= 0 && static_cast<int64_t>(g_lastDone) >= g_cancelAtBytes;
}

// ---- helpers ----------------------------------------------------------------------------------------------
static Bytes rnd(size_t n, uint32_t seed) { std::mt19937 g(seed); Bytes b(n); for (auto& x : b) x = static_cast<uint8_t>(g()); return b; }
static void writeFile(const fs::path& p, const Bytes& d) { std::ofstream f(p, std::ios::binary); f.write(reinterpret_cast<const char*>(d.data()), static_cast<std::streamsize>(d.size())); }
static Bytes readFile(const fs::path& p) { std::ifstream f(p, std::ios::binary); return Bytes((std::istreambuf_iterator<char>(f)), std::istreambuf_iterator<char>()); }
static std::string msgOf(ve_buffer& b) { std::string s = b.data ? std::string(reinterpret_cast<char*>(b.data), b.len) : std::string(); ve_buffer_free(&b); return s; }
static std::set<std::string> listing(const fs::path& d) { std::set<std::string> s; for (auto& e : fs::directory_iterator(d)) s.insert(e.path().filename().string()); return s; }

struct Tmp {
    fs::path path;
    Tmp() { path = fs::temp_directory_path() / ("ve_xfer_test_" + std::to_string(::getpid())); fs::remove_all(path); fs::create_directories(path); }
    ~Tmp() { std::error_code ec; fs::remove_all(path, ec); }
};

int main() {
    Tmp t;
    const size_t MiB = 1024 * 1024;
    const Bytes data = rnd(3 * MiB + 777, 5);
    writeFile(t.path / "disk.hc", data);
    ve_buffer err{};

    // split: parts, manifest, progress for the op, folder created on demand
    g_progressOp = 0; g_progressCalls = 0;
    int32_t rc = ve_xfer_split((t.path / "disk.hc").string().c_str(), (t.path / "out" / "deep").string().c_str(), 2 * MiB, 7, &err);
    CHECK(rc == VE_OK && err.len == 0);
    CHECK((listing(t.path / "out" / "deep") == std::set<std::string>{"disk.hc.001", "disk.hc.002", "manifest.json"}));
    CHECK(fs::file_size(t.path / "out" / "deep" / "disk.hc.001") == 2 * MiB);
    CHECK(g_progressOp == 7 && g_lastDone == data.size() && g_lastTotal == data.size() && g_progressCalls > 0);

    // join from the second part: all bytes back; the output folder is created; no staging file left
    rc = ve_xfer_join((t.path / "out" / "deep" / "disk.hc.002").string().c_str(), (t.path / "j" / "k" / "back.hc").string().c_str(), 8, &err);
    CHECK(rc == VE_OK && err.len == 0 && g_progressOp == 8);
    CHECK(readFile(t.path / "j" / "k" / "back.hc") == data);
    CHECK((listing(t.path / "j" / "k") == std::set<std::string>{"back.hc"}));

    // op_id 0: no progress at all, still works
    g_progressCalls = 0;
    rc = ve_xfer_join((t.path / "out" / "deep" / "disk.hc.001").string().c_str(), (t.path / "back0.hc").string().c_str(), 0, &err);
    CHECK(rc == VE_OK && g_progressCalls == 0 && readFile(t.path / "back0.hc") == data);

    // cancel: VE_ERR_CANCELLED, the unfinished part is gone, finished parts stay; join leaves the old output alone
    g_lastDone = 0; g_cancelOp = 9; g_cancelAtBytes = 3 * static_cast<int64_t>(MiB);
    writeFile(t.path / "big.img", rnd(6 * MiB, 6));
    rc = ve_xfer_split((t.path / "big.img").string().c_str(), (t.path / "cx").string().c_str(), 2 * MiB, 9, &err);
    CHECK(rc == VE_ERR_CANCELLED && err.len == 0);
    CHECK((listing(t.path / "cx") == std::set<std::string>{"big.img.001"}));
    const Bytes keep = {1, 2, 3};
    writeFile(t.path / "keep.hc", keep);
    g_lastDone = 0; g_cancelOp = 10; g_cancelAtBytes = 1;
    rc = ve_xfer_join((t.path / "out" / "deep" / "disk.hc.001").string().c_str(), (t.path / "keep.hc").string().c_str(), 10, &err);
    CHECK(rc == VE_ERR_CANCELLED && readFile(t.path / "keep.hc") == keep);
    g_cancelOp = 0; g_cancelAtBytes = -1;

    // failures carry a reason
    rc = ve_xfer_split((t.path / "missing").string().c_str(), (t.path / "o").string().c_str(), 10, 0, &err);
    CHECK(rc == VE_ERR_FAILED && !msgOf(err).empty());
    rc = ve_xfer_join((t.path / "nothing.001").string().c_str(), (t.path / "x.hc").string().c_str(), 0, &err);
    CHECK(rc == VE_ERR_FAILED && !msgOf(err).empty() && !fs::exists(t.path / "x.hc"));
    rc = ve_xfer_split(nullptr, "x", 10, 0, &err);
    CHECK(rc == VE_ERR_INVALID_ARG && !msgOf(err).empty());
    rc = ve_xfer_split("a", "b", 0, 0, &err);
    CHECK(rc == VE_ERR_INVALID_ARG);
    rc = ve_xfer_join("a", nullptr, 0, nullptr);          // no error buffer is fine
    CHECK(rc == VE_ERR_INVALID_ARG);

    std::printf("\n%d checks, %d failed\n", g_checks, g_failed);
    return g_failed == 0 ? 0 : 1;
}
