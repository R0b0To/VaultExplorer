// Tests for crypto/xts_engine: every kernel the running CPU supports is checked against
//  1. the AES-XTS known-answer vectors in ve_crypto_kat.inc (generated with OpenSSL, independent of this code), and
//  2. vecrypto::AesXts (itself verified against those vectors) on random keys, unit sizes, unit counts and unit
//     numbers, in place and out of place, with unaligned buffers and guard bytes around every output.
// `--bench` prints throughput per kernel.
#include "crypto/xts_engine.h"

#include "crypto/ve_crypto.h"

#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <random>
#include <thread>
#include <vector>

using Bytes = std::vector<uint8_t>;
using namespace xtsengine;

namespace {

int g_checks = 0, g_fail = 0;

#define CHECK(cond)                                                                \
    do {                                                                           \
        ++g_checks;                                                                \
        if (!(cond)) {                                                             \
            ++g_fail;                                                              \
            std::fprintf(stderr, "FAIL %s:%d  %s\n", __FILE__, __LINE__, #cond);   \
        }                                                                          \
    } while (0)

#define CHECK_MSG(cond, ...)                                                       \
    do {                                                                           \
        ++g_checks;                                                                \
        if (!(cond)) {                                                             \
            ++g_fail;                                                              \
            std::fprintf(stderr, "FAIL %s:%d  %s  [", __FILE__, __LINE__, #cond);  \
            std::fprintf(stderr, __VA_ARGS__);                                     \
            std::fprintf(stderr, "]\n");                                           \
        }                                                                          \
    } while (0)

std::mt19937_64 g_rng(0xA11CE);
Bytes rnd(size_t n) {
    Bytes b(n);
    for (auto& x : b) x = static_cast<uint8_t>(g_rng());
    return b;
}

Bytes unhex(const char* s) {
    Bytes out;
    auto v = [](char c) { return c <= '9' ? c - '0' : (c | 0x20) - 'a' + 10; };
    for (size_t i = 0; s[i] && s[i + 1]; i += 2) out.push_back(static_cast<uint8_t>(v(s[i]) * 16 + v(s[i + 1])));
    return out;
}

const Kernel kAllKernels[] = {Kernel::Portable, Kernel::AesNi, Kernel::Vaes256, Kernel::Vaes512, Kernel::ArmV8};

// A buffer with guard bytes on both sides and an optional misalignment of its payload.
struct Guarded {
    static constexpr size_t kGuard = 64;
    Bytes raw;
    size_t n;
    size_t skew;
    Guarded(size_t len, size_t misalign) : raw(len + 2 * kGuard + 16, 0xA5), n(len), skew(misalign) {}
    uint8_t* data() { return raw.data() + kGuard + skew; }
    const uint8_t* data() const { return raw.data() + kGuard + skew; }
    bool intact() const {
        for (size_t i = 0; i < kGuard + skew; ++i)
            if (raw[i] != 0xA5) return false;
        for (size_t i = kGuard + skew + n; i < raw.size(); ++i)
            if (raw[i] != 0xA5) return false;
        return true;
    }
};

// Reference: vecrypto::AesXts, one unit at a time, tweak = little-endian 64-bit unit number.
void refCrypt(const Bytes& key, bool enc, uint64_t first, size_t nUnits, size_t unitBytes, const uint8_t* in,
              uint8_t* out, uint64_t stride = 1) {
    vecrypto::AesXts x;
    x.setKey(key.data(), key.size());
    for (size_t i = 0; i < nUnits; ++i) {
        uint8_t tw[16] = {0};
        const uint64_t n = first + static_cast<uint64_t>(i) * stride;
        std::memcpy(tw, &n, 8);
        x.crypt(enc, tw, in + i * unitBytes, out + i * unitBytes, unitBytes);
    }
}

// ── known-answer vectors ─────────────────────────────────────────────────────────────────────────────

int g_kat = 0;
Kernel g_kernel;

void katXts(const char* key, const char* tweak, const char* pt, const char* ct) {
    const Bytes k = unhex(key), tw = unhex(tweak), p = unhex(pt), c = unhex(ct);
    if (p.size() % 16 != 0 || p.size() < 16) return;   // ciphertext stealing is not part of this engine
    AesXtsKey xk;
    CHECK(setKey(xk, k.data(), k.size()));
    Bytes got(p.size());
    CHECK(cryptWithTweak(xk, true, tw.data(), p.size(), p.data(), got.data()));
    CHECK_MSG(got == c, "%s xts enc keylen=%zu len=%zu", kernelName(g_kernel), k.size(), p.size());
    CHECK(cryptWithTweak(xk, false, tw.data(), c.size(), c.data(), got.data()));
    CHECK_MSG(got == p, "%s xts dec keylen=%zu len=%zu", kernelName(g_kernel), k.size(), p.size());
    Bytes ip = p;
    CHECK(cryptWithTweak(xk, true, tw.data(), ip.size(), ip.data(), ip.data()));
    CHECK_MSG(ip == c, "%s xts enc in place len=%zu", kernelName(g_kernel), p.size());
    wipe(xk);
    ++g_kat;
}

#define VEV_XTS(a, b, c, d) katXts(a, b, c, d);
#define VEV_HASH(a, b, c) ;
#define VEV_HMAC(a, b, c, d) ;
#define VEV_PBKDF2(a, b, c, d, e, f) ;
#define VEV_CCM(a, b, c, d, e, f) ;
#define VEV_CCM_PATAAD(a, b, c, d, e, f) ;
#define VEV_GCM(a, b, c, d, e, f) ;
#define VEV_CBC(a, b, c, d) ;
#define VEV_CFB(a, b, c, d) ;
#define VEV_CTR(a, b, c, d) ;
#define VEV_CHACHA(a, b, c, d, e, f) ;

void runKats() {
    g_kat = 0;
#include "ve_crypto_kat.inc"
}

// ── differential tests ───────────────────────────────────────────────────────────────────────────────

void testRandom(int rounds) {
    static const size_t kUnitSizes[] = {16, 32, 48, 80, 112, 128, 144, 160, 240, 256, 272, 512, 528, 768, 1024, 4096};
    static const size_t kCounts[] = {1, 2, 3, 7, 8, 9, 15, 16, 17, 33, 64};
    for (int r = 0; r < rounds; ++r) {
        const size_t keyLen = (g_rng() & 1) ? 64 : 32;
        const size_t unitBytes = kUnitSizes[g_rng() % (sizeof(kUnitSizes) / sizeof(kUnitSizes[0]))];
        size_t nUnits = kCounts[g_rng() % (sizeof(kCounts) / sizeof(kCounts[0]))];
        if (unitBytes * nUnits > (1u << 17)) nUnits = (1u << 17) / unitBytes + 1;
        const Bytes key = rnd(keyLen);
        uint64_t first = g_rng();
        if (r % 7 == 0) first = ~0ull - (g_rng() % 4);   // unit numbers that wrap around 2^64
        if (r % 11 == 0) first = g_rng() % 5;
        // Mostly consecutive units; sometimes LUKS-style strides (a 4096-byte sector advances the tweak by 8) or a huge one
        // so that unit numbers wrap past 2^64.
        static const uint64_t kStrides[] = {1, 1, 1, 2, 8, 3, 0x100000001ull, 0xFFFFFFFFFFFFFFF0ull};
        const uint64_t stride = kStrides[g_rng() % (sizeof(kStrides) / sizeof(kStrides[0]))];
        const size_t total = unitBytes * nUnits;
        const Bytes pt = rnd(total);
        AesXtsKey xk;
        CHECK(setKey(xk, key.data(), keyLen));
        for (bool enc : {true, false}) {
            Bytes want(total);
            refCrypt(key, enc, first, nUnits, unitBytes, pt.data(), want.data(), stride);
            // out of place, unaligned in and out, guarded
            Guarded in(total, g_rng() % 16), out(total, g_rng() % 16);
            std::memcpy(in.data(), pt.data(), total);
            CHECK(cryptStrided(xk, enc, first, stride, nUnits, unitBytes, in.data(), out.data()));
            CHECK_MSG(std::memcmp(out.data(), want.data(), total) == 0, "%s out-of-place enc=%d key=%zu unit=%zu n=%zu stride=%llu",
                      kernelName(g_kernel), enc, keyLen, unitBytes, nUnits, static_cast<unsigned long long>(stride));
            CHECK_MSG(out.intact(), "%s wrote outside the output buffer (unit=%zu n=%zu)", kernelName(g_kernel), unitBytes, nUnits);
            CHECK_MSG(std::memcmp(in.data(), pt.data(), total) == 0, "%s modified its input", kernelName(g_kernel));
            CHECK(in.intact());
            // in place
            Guarded io(total, g_rng() % 16);
            std::memcpy(io.data(), pt.data(), total);
            CHECK(cryptStrided(xk, enc, first, stride, nUnits, unitBytes, io.data(), io.data()));
            CHECK_MSG(std::memcmp(io.data(), want.data(), total) == 0, "%s in-place enc=%d key=%zu unit=%zu n=%zu stride=%llu",
                      kernelName(g_kernel), enc, keyLen, unitBytes, nUnits, static_cast<unsigned long long>(stride));
            CHECK(io.intact());
        }
        // round trip, and crypt() must be exactly cryptStrided() with stride 1
        Bytes ct(total), back(total), ct1(total);
        CHECK(cryptStrided(xk, true, first, stride, nUnits, unitBytes, pt.data(), ct.data()));
        CHECK(cryptStrided(xk, false, first, stride, nUnits, unitBytes, ct.data(), back.data()));
        CHECK(back == pt);
        CHECK(crypt(xk, true, first, nUnits, unitBytes, pt.data(), ct1.data()));
        Bytes w1(total);
        refCrypt(key, true, first, nUnits, unitBytes, pt.data(), w1.data(), 1);
        CHECK(ct1 == w1);
        wipe(xk);
    }
}

void testArguments() {
    const Bytes key = rnd(64);
    AesXtsKey xk;
    CHECK(!setKey(xk, key.data(), 48));
    CHECK(!ready(xk));
    CHECK(!setKey(xk, nullptr, 64));
    CHECK(setKey(xk, key.data(), 32));
    CHECK(ready(xk));
    CHECK(setKey(xk, key.data(), 64));
    Bytes buf(4096, 7), out(4096);
    CHECK(!crypt(xk, true, 0, 1, 0, buf.data(), out.data()));          // zero unit size
    CHECK(!crypt(xk, true, 0, 1, 15, buf.data(), out.data()));         // not a multiple of 16
    CHECK(!crypt(xk, true, 0, 1, 520 + 1, buf.data(), out.data()));
    CHECK(crypt(xk, true, 0, 0, 512, nullptr, nullptr));               // nothing to do is fine
    CHECK(!crypt(xk, true, 0, 1, 512, nullptr, out.data()));
    CHECK(!crypt(xk, true, 0, 1, 512, buf.data(), nullptr));
    AesXtsKey unset;
    std::memset(&unset, 0, sizeof(unset));
    CHECK(!crypt(unset, true, 0, 1, 512, buf.data(), out.data()));
    const uint8_t tw[16] = {1};
    CHECK(!cryptWithTweak(xk, true, tw, 8, buf.data(), out.data()));
    CHECK(!cryptWithTweak(xk, true, nullptr, 16, buf.data(), out.data()));
    // the output must be untouched when the arguments were rejected
    Bytes sentinel(512, 0x5A);
    CHECK(!crypt(xk, true, 0, 1, 500, buf.data(), sentinel.data()));
    CHECK(sentinel == Bytes(512, 0x5A));
    wipe(xk);
    bool allZero = true;
    for (size_t i = 0; i < sizeof(xk); ++i) allZero &= reinterpret_cast<const uint8_t*>(&xk)[i] == 0;
    CHECK(allZero);   // wipe() really clears the schedules
}

// A key whose hardware schedule is not valid (CPU without the extension when it was set) must still work: crypt()
// routes it to the portable kernel even while a hardware kernel is the active one.
void testKeyWithoutHardwareSchedule() {
    const Bytes key = rnd(64);
    AesXtsKey xk;
    CHECK(setKey(xk, key.data(), 64));
    xk.hw = false;
    std::memset(xk.enc, 0xEE, sizeof(xk.enc));   // poison: a hardware kernel reading these would produce garbage
    std::memset(xk.dec, 0xEE, sizeof(xk.dec));
    std::memset(xk.tw, 0xEE, sizeof(xk.tw));
    const size_t unit = 512, n = 9;
    const Bytes pt = rnd(unit * n);
    Bytes want(unit * n), got(unit * n);
    refCrypt(key, true, 77, n, unit, pt.data(), want.data());
    CHECK(crypt(xk, true, 77, n, unit, pt.data(), got.data()));
    CHECK_MSG(got == want, "%s: key without hardware schedule", kernelName(g_kernel));
    const uint8_t tw[16] = {3, 1, 4};
    Bytes a(64), b(64);
    const Bytes small = rnd(64);
    CHECK(cryptWithTweak(xk, true, tw, 64, small.data(), a.data()));
    vecrypto::AesXts ref;
    ref.setKey(key.data(), 64);
    CHECK(ref.crypt(true, tw, small.data(), b.data(), 64));
    CHECK(a == b);
}

void testThreads() {
    const Bytes key = rnd(64);
    AesXtsKey xk;
    CHECK(setKey(xk, key.data(), 64));
    const size_t unit = 512, n = 256;
    const Bytes pt = rnd(unit * n);
    Bytes want(unit * n);
    refCrypt(key, true, 1000, n, unit, pt.data(), want.data());
    std::vector<std::thread> th;
    std::vector<int> bad(8, 0);
    for (int t = 0; t < 8; ++t)
        th.emplace_back([&, t] {
            for (int rep = 0; rep < 40; ++rep) {
                Bytes out(unit * n);
                // each thread encrypts the whole range as two halves, in different orders
                const size_t half = n / 2;
                if (t & 1) {
                    crypt(xk, true, 1000 + half, half, unit, pt.data() + half * unit, out.data() + half * unit);
                    crypt(xk, true, 1000, half, unit, pt.data(), out.data());
                } else {
                    crypt(xk, true, 1000, half, unit, pt.data(), out.data());
                    crypt(xk, true, 1000 + half, half, unit, pt.data() + half * unit, out.data() + half * unit);
                }
                if (out != want) bad[t] = 1;
            }
        });
    for (auto& x : th) x.join();
    for (int t = 0; t < 8; ++t) CHECK_MSG(bad[t] == 0, "%s thread %d produced wrong output", kernelName(g_kernel), t);
    wipe(xk);
}

// ── benchmark ────────────────────────────────────────────────────────────────────────────────────────

double secondsSince(std::chrono::steady_clock::time_point t0) {
    return std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
}

void bench() {
    const Bytes key = rnd(64);
    AesXtsKey xk;
    setKey(xk, key.data(), 64);
    const size_t ws = 256 << 10;   // in-cache working set, repeated
    Bytes buf = rnd(ws);
    std::printf("\nAES-256-XTS throughput, 512-byte units, 256 KiB working set (MB/s, one thread)\n");
    std::printf("  %-10s %10s %10s   [batch = units per crypt() call]\n", "kernel", "enc b=1", "enc b=64");
    for (Kernel k : kAllKernels) {
        if (!forceKernel(k)) continue;
        double r[2];
        int idx = 0;
        for (size_t batch : {1u, 64u}) {
            const size_t calls = ws / 512 / batch;
            const size_t passes = (k == Kernel::Portable ? 24 : 160);
            auto t0 = std::chrono::steady_clock::now();
            for (size_t p = 0; p < passes; ++p)
                for (size_t c = 0; c < calls; ++c) crypt(xk, true, c * batch, batch, 512, buf.data() + c * batch * 512, buf.data() + c * batch * 512);
            r[idx++] = static_cast<double>(passes) * ws / 1e6 / secondsSince(t0);
        }
        std::printf("  %-10s %10.0f %10.0f\n", kernelName(k), r[0], r[1]);
    }
    resetKernel();
    wipe(xk);
}

}  // namespace

int main(int argc, char** argv) {
    bool wantBench = false;
    int rounds = 300;
    for (int i = 1; i < argc; ++i) {
        if (std::strcmp(argv[i], "--bench") == 0) wantBench = true;
        if (std::strncmp(argv[i], "--rounds=", 9) == 0) rounds = std::atoi(argv[i] + 9);
    }

    std::printf("xts_engine_test; auto-selected kernel: %s\n", kernelName(activeKernel()));
    int tested = 0;
    for (Kernel k : kAllKernels) {
        if (!forceKernel(k)) {
            std::printf("  %-10s skipped (not supported here)\n", kernelName(k));
            continue;
        }
        g_kernel = k;
        ++tested;
        const int before = g_checks;
        runKats();
        testRandom(rounds);
        testThreads();
        testKeyWithoutHardwareSchedule();
        std::printf("  %-10s ok: %d KAT vectors, %d checks\n", kernelName(k), g_kat, g_checks - before);
    }
    resetKernel();
    CHECK(tested >= 1);
    testArguments();
    if (wantBench) bench();
    std::printf("%d checks, %d failed\n", g_checks, g_fail);
    return g_fail == 0 ? 0 : 1;
}
