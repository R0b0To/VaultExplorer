// Differential test for crypto/cascade: the range API (cascadeEncryptSectors / cascadeDecryptSectors, bulk AES engine,
// tiled cascades) must produce exactly what the original per-sector, per-block algorithm produced, for all fifteen
// cascade ids, because that algorithm defines the on-disk format.
//
// The reference below is a verbatim copy of the original generic code path (one 16-byte block at a time through
// blockCipherEncryptBlock / blockCipherDecryptBlock and the byte-wise xtsMultiplyTweak); it shares no code with the
// engine. `--bench` compares throughput of the two.
#include "crypto/cascade.h"
#include "crypto/luks_cipher.h"

#include "crypto/xts_engine.h"
#include "crypto/xts_tweak.h"

#include <algorithm>
#include <chrono>
#include <cstdio>
#include <cstring>
#include <random>
#include <vector>

using Bytes = std::vector<unsigned char>;

namespace {

int g_checks = 0, g_fail = 0;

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

#define CHECK(cond) CHECK_MSG(cond, "%s", #cond)

std::mt19937_64 g_rng(0xCA5CADE);
Bytes rnd(size_t n) {
    Bytes b(n);
    for (auto& x : b) x = static_cast<unsigned char>(g_rng());
    return b;
}

// ---- reference: the original per-sector algorithm, verbatim -----------------------------------------

void refSetTweak(unsigned char* tweak, uint64_t sectorNum) {
    std::memcpy(tweak, &sectorNum, 8);
    std::memset(tweak + 8, 0, 8);
}

void refDecryptSector(const CascadeContext& ctx, uint64_t sectorNumber, const unsigned char in[512], unsigned char out[512]) {
    unsigned char temp[512];
    std::memcpy(temp, in, 512);
    for (int i = 0; i < ctx.layerCount; i++) {
        const XtsLayerKey& layer = ctx.layers[i];
        unsigned char tweakBuf[16];
        refSetTweak(tweakBuf, sectorNumber);
        unsigned char T[16];
        blockCipherEncryptBlock(layer.tweakKey, tweakBuf, T);
        for (int block = 0; block < 32; block++) {
            unsigned char* blockOut = out + block * 16;
            const unsigned char* blockIn = temp + block * 16;
            unsigned char tmp[16];
            for (int j = 0; j < 16; j++) tmp[j] = blockIn[j] ^ T[j];
            blockCipherDecryptBlock(layer.dataKeyDec, tmp, tmp);
            for (int j = 0; j < 16; j++) blockOut[j] = tmp[j] ^ T[j];
            xtsMultiplyTweak(T);
        }
        if (i < ctx.layerCount - 1) std::memcpy(temp, out, 512);
    }
}

void refEncryptSector(const CascadeContext& ctx, uint64_t sectorNumber, const unsigned char in[512], unsigned char out[512]) {
    unsigned char temp[512];
    std::memcpy(temp, in, 512);
    for (int i = ctx.layerCount - 1; i >= 0; i--) {
        const XtsLayerKey& layer = ctx.layers[i];
        unsigned char tweakBuf[16];
        refSetTweak(tweakBuf, sectorNumber);
        unsigned char T[16];
        blockCipherEncryptBlock(layer.tweakKey, tweakBuf, T);
        for (int block = 0; block < 32; block++) {
            unsigned char* blockOut = out + block * 16;
            const unsigned char* blockIn = temp + block * 16;
            unsigned char tmp[16];
            for (int j = 0; j < 16; j++) tmp[j] = blockIn[j] ^ T[j];
            blockCipherEncryptBlock(layer.dataKeyEnc, tmp, tmp);
            for (int j = 0; j < 16; j++) blockOut[j] = tmp[j] ^ T[j];
            xtsMultiplyTweak(T);
        }
        if (i > 0) std::memcpy(temp, out, 512);
    }
}

void refLuksUnit(const CascadeContext& ctx, bool encrypt, uint64_t sectorNumber, size_t dataLen, const unsigned char* in,
                 unsigned char* out) {
    unsigned char tweakSeed[16] = {0};
    for (int i = 0; i < 8; ++i) tweakSeed[i] = static_cast<unsigned char>((sectorNumber >> (i * 8)) & 0xFF);
    unsigned char tweak[16];
    blockCipherEncryptBlock(ctx.layers[0].tweakKey, tweakSeed, tweak);
    for (size_t block = 0; block < dataLen / 16; ++block) {
        unsigned char tmp[16];
        for (int i = 0; i < 16; ++i) tmp[i] = in[block * 16 + i] ^ tweak[i];
        if (encrypt) blockCipherEncryptBlock(ctx.layers[0].dataKeyEnc, tmp, tmp);
        else blockCipherDecryptBlock(ctx.layers[0].dataKeyDec, tmp, tmp);
        for (int i = 0; i < 16; ++i) out[block * 16 + i] = tmp[i] ^ tweak[i];
        xtsMultiplyTweak(tweak);
    }
}

void refRange(const CascadeContext& ctx, bool enc, uint64_t first, size_t n, const unsigned char* in, unsigned char* out) {
    for (size_t i = 0; i < n; ++i) {
        if (enc) refEncryptSector(ctx, first + i, in + i * 512, out + i * 512);
        else refDecryptSector(ctx, first + i, in + i * 512, out + i * 512);
    }
}

const CascadeId kAllIds[] = {
    CascadeId::kAes,       CascadeId::kSerpent,  CascadeId::kTwofish,      CascadeId::kAesTwofish,
    CascadeId::kSerpentAes, CascadeId::kTwofishSerpent, CascadeId::kAesTwofishSerpent, CascadeId::kSerpentTwofishAes,
    CascadeId::kCamellia,  CascadeId::kKuznyechik, CascadeId::kCamelliaKuznyechik, CascadeId::kCamelliaSerpent,
    CascadeId::kKuznyechikAes, CascadeId::kKuznyechikSerpentCamellia, CascadeId::kKuznyechikTwofish};

const char* idName(CascadeId id) {
    static const char* n[] = {"AES", "Serpent", "Twofish", "AES-Twofish", "Serpent-AES", "Twofish-Serpent",
                              "AES-Twofish-Serpent", "Serpent-Twofish-AES", "Camellia", "Kuznyechik",
                              "Camellia-Kuznyechik", "Camellia-Serpent", "Kuznyechik-AES",
                              "Kuznyechik-Serpent-Camellia", "Kuznyechik-Twofish"};
    return n[static_cast<int>(id)];
}

const xtsengine::Kernel kKernels[] = {xtsengine::Kernel::Portable, xtsengine::Kernel::AesNi, xtsengine::Kernel::Vaes256,
                                      xtsengine::Kernel::Vaes512, xtsengine::Kernel::ArmV8};

void testCascade(CascadeId id) {
    const CascadeSpec spec = cascadeSpecFor(id);
    const Bytes keys = rnd(spec.layerCount * 64);
    CascadeContext ctx;
    CHECK_MSG(cascadeSetKeys(ctx, id, keys.data(), keys.size()), "setKeys %s", idName(id));
    for (int i = 0; i < ctx.layerCount; ++i)
        CHECK_MSG(ctx.layers[i].aesReady == (spec.layers[i] == CipherId::kAes), "%s layer %d engine key flag", idName(id), i);

    // Which engine kernels does this cascade exercise? Only AES layers care.
    bool anyAes = false;
    for (int i = 0; i < spec.layerCount; ++i) anyAes |= spec.layers[i] == CipherId::kAes;

    for (xtsengine::Kernel k : kKernels) {
        if (!xtsengine::forceKernel(k)) continue;
        if (!anyAes && k != xtsengine::Kernel::Portable) continue;   // identical code path for cascades without AES
        for (size_t count : {1u, 2u, 5u, 31u, 32u, 33u, 64u, 70u}) {
            uint64_t first = g_rng();
            if (count == 33) first = ~0ull - 5;   // sector numbers wrapping past 2^64
            if (count == 2) first = 0;
            const Bytes pt = rnd(count * 512);
            for (bool enc : {true, false}) {
                Bytes want(count * 512), got(count * 512);
                refRange(ctx, enc, first, count, pt.data(), want.data());
                if (enc) cascadeEncryptSectors(ctx, first, count, pt.data(), got.data());
                else cascadeDecryptSectors(ctx, first, count, pt.data(), got.data());
                CHECK_MSG(got == want, "%s %s %s count=%zu out-of-place", idName(id), enc ? "enc" : "dec", xtsengine::kernelName(k), count);
                Bytes ip = pt;
                if (enc) cascadeEncryptSectors(ctx, first, count, ip.data(), ip.data());
                else cascadeDecryptSectors(ctx, first, count, ip.data(), ip.data());
                CHECK_MSG(ip == want, "%s %s %s count=%zu in-place", idName(id), enc ? "enc" : "dec", xtsengine::kernelName(k), count);
            }
            // round trip through the new API alone
            Bytes ct(count * 512), back(count * 512);
            cascadeEncryptSectors(ctx, first, count, pt.data(), ct.data());
            cascadeDecryptSectors(ctx, first, count, ct.data(), back.data());
            CHECK_MSG(back == pt, "%s %s round trip count=%zu", idName(id), xtsengine::kernelName(k), count);
        }
        // the per-sector entry points are wrappers and must agree as well
        for (int rep = 0; rep < 4; ++rep) {
            const uint64_t sec = g_rng() >> (rep * 9);
            const Bytes pt = rnd(512);
            unsigned char a[512], b[512], c[512];
            cascadeEncryptSector(ctx, sec, pt.data(), a);
            refEncryptSector(ctx, sec, pt.data(), b);
            CHECK_MSG(std::memcmp(a, b, 512) == 0, "%s %s per-sector enc", idName(id), xtsengine::kernelName(k));
            cascadeDecryptSector(ctx, sec, a, c);
            CHECK_MSG(std::memcmp(c, pt.data(), 512) == 0, "%s %s per-sector dec", idName(id), xtsengine::kernelName(k));
        }
    }
    xtsengine::resetKernel();

    // A context copy is just data and must behave identically.
    {
        CascadeContext copy = ctx;
        const Bytes pt = rnd(512 * 3);
        Bytes a(pt.size()), b(pt.size());
        cascadeEncryptSectors(ctx, 9, 3, pt.data(), a.data());
        cascadeEncryptSectors(copy, 9, 3, pt.data(), b.data());
        CHECK_MSG(a == b, "%s copied context", idName(id));
    }
    // Layers without an engine key (anything that set only the BlockCipherContexts) use the generic path.
    if (anyAes) {
        CascadeContext generic = ctx;
        for (int i = 0; i < generic.layerCount; ++i) generic.layers[i].aesReady = false;
        const Bytes pt = rnd(512 * 5);
        Bytes want(pt.size()), got(pt.size());
        refRange(ctx, true, 123, 5, pt.data(), want.data());
        cascadeEncryptSectors(generic, 123, 5, pt.data(), got.data());
        CHECK_MSG(got == want, "%s generic fallback (aesReady=false)", idName(id));
    }

    // LUKS-style units (single layer only): 512 .. 4096 bytes and an odd multiple of 16.
    if (spec.layerCount == 1) {
        for (size_t len : {512u, 1024u, 4096u, 48u, 16u}) {
            for (bool enc : {true, false}) {
                const Bytes pt = rnd(len);
                Bytes want(len), got(len);
                const uint64_t sec = g_rng() >> 3;
                refLuksUnit(ctx, enc, sec, len, pt.data(), want.data());
                CHECK_MSG(cascadeCryptLuksXtsUnit(ctx, enc, sec, len, pt.data(), got.data()), "%s luks unit call", idName(id));
                CHECK_MSG(got == want, "%s luks unit %s len=%zu", idName(id), enc ? "enc" : "dec", len);
            }
        }
        unsigned char o[16], i16[16] = {0};
        CHECK_MSG(!cascadeCryptLuksXtsUnit(ctx, true, 0, 15, i16, o), "%s luks rejects length 15", idName(id));
    }
}

// ---- LUKS XTS: reference = the original xtsUnit, applied sector by sector --------------------------------------

void refLuksXts(const LuksCipherContext& ctx, bool encrypt, uint64_t iv512Start, uint32_t sectorSize, const uint8_t* in,
                uint8_t* out, size_t len) {
    const uint64_t step = sectorSize / 512;
    for (size_t s = 0; s < len / sectorSize; s++) {
        const uint64_t iv512 = iv512Start + s * step;
        const bool low32 = ctx.spec.iv == LuksIvMode::kPlain;
        uint8_t seed[16] = {0}, T[16];
        const uint64_t v = low32 ? (iv512 & 0xFFFFFFFFull) : iv512;
        for (int i = 0; i < (low32 ? 4 : 8); i++) seed[i] = static_cast<uint8_t>(v >> (8 * i));
        blockCipherEncryptBlock(ctx.xts.tweakKey, seed, T);
        const uint8_t* src = in + s * sectorSize;
        uint8_t* dst = out + s * sectorSize;
        for (size_t b = 0; b < sectorSize / 16; b++) {
            uint8_t tmp[16];
            for (int j = 0; j < 16; j++) tmp[j] = src[b * 16 + j] ^ T[j];
            if (encrypt) blockCipherEncryptBlock(ctx.xts.dataKeyEnc, tmp, tmp);
            else blockCipherDecryptBlock(ctx.xts.dataKeyDec, tmp, tmp);
            for (int j = 0; j < 16; j++) dst[b * 16 + j] = tmp[j] ^ T[j];
            xtsMultiplyTweak(T);
        }
    }
}

void testLuksXts() {
    struct Case { CipherId cipher; uint32_t keyBytes; const char* name; };
    const Case cases[] = {{CipherId::kAes, 32, "aes-128-xts"},     {CipherId::kAes, 64, "aes-256-xts"},
                          {CipherId::kSerpent, 64, "serpent-xts"}, {CipherId::kTwofish, 64, "twofish-xts"},
                          {CipherId::kCamellia, 64, "camellia-xts"}, {CipherId::kKuznyechik, 64, "kuznyechik-xts"}};
    for (const Case& c : cases) {
        for (LuksIvMode iv : {LuksIvMode::kPlain64, LuksIvMode::kPlain}) {
            LuksCipherSpec spec;
            spec.cipher = c.cipher;
            spec.chain = LuksChain::kXts;
            spec.iv = iv;
            spec.keyBytes = c.keyBytes;
            const Bytes key = rnd(c.keyBytes);
            LuksCipherContext ctx;
            CHECK_MSG(luksCipherInit(ctx, spec, key.data(), key.size()), "luks init %s", c.name);
            CHECK_MSG(luksCipherBulk(ctx) == (c.cipher == CipherId::kAes), "%s bulk flag", c.name);
            for (xtsengine::Kernel k : kKernels) {
                if (!xtsengine::forceKernel(k)) continue;
                if (c.cipher != CipherId::kAes && k != xtsengine::Kernel::Portable) continue;
                for (uint32_t sectorSize : {512u, 1024u, 2048u, 4096u}) {
                    for (size_t nSectors : {1u, 2u, 7u, 9u, 20u}) {
                        const size_t len = nSectors * sectorSize;
                        // Starting counters: small, large (plain64 only matters), and straddling 2^32 (plain truncates).
                        const uint64_t starts[] = {0, g_rng() >> 4, 0xFFFFFFFFull - 3 * (sectorSize / 512),
                                                   0xFFFFFFF0ull, (1ull << 32) + 5};
                        for (uint64_t start : starts) {
                            const Bytes pt = rnd(len);
                            for (bool enc : {true, false}) {
                                Bytes want(len), got(len);
                                refLuksXts(ctx, enc, start, sectorSize, pt.data(), want.data(), len);
                                CHECK_MSG(luksCipherCrypt(ctx, enc, start, sectorSize, pt.data(), got.data(), len),
                                          "%s call", c.name);
                                CHECK_MSG(got == want, "%s %s iv=%d %s sector=%u n=%zu start=%llu", c.name,
                                          xtsengine::kernelName(k), static_cast<int>(iv), enc ? "enc" : "dec", sectorSize,
                                          nSectors, static_cast<unsigned long long>(start));
                                Bytes ip = pt;
                                CHECK(luksCipherCrypt(ctx, enc, start, sectorSize, ip.data(), ip.data(), len));
                                CHECK_MSG(ip == want, "%s %s iv=%d in-place sector=%u n=%zu start=%llu", c.name,
                                          xtsengine::kernelName(k), static_cast<int>(iv), sectorSize, nSectors,
                                          static_cast<unsigned long long>(start));
                            }
                        }
                    }
                }
            }
            xtsengine::resetKernel();
        }
    }
    // A context re-initialised for CBC must not keep an engine key from an earlier XTS use.
    {
        LuksCipherSpec xts;
        xts.cipher = CipherId::kAes; xts.chain = LuksChain::kXts; xts.iv = LuksIvMode::kPlain64; xts.keyBytes = 64;
        LuksCipherSpec cbc = xts;
        cbc.chain = LuksChain::kCbc; cbc.iv = LuksIvMode::kPlain64; cbc.keyBytes = 32;
        const Bytes k64 = rnd(64), k32 = rnd(32);
        LuksCipherContext ctx;
        CHECK_MSG(luksCipherInit(ctx, xts, k64.data(), 64) && luksCipherBulk(ctx), "xts init");
        CHECK_MSG(luksCipherInit(ctx, cbc, k32.data(), 32) && !luksCipherBulk(ctx) && !ctx.xts.aesReady, "re-init as cbc clears engine key");
    }
}

// One context re-keyed over and over (unlock tries cascade candidates on the same object): a layer that is not AES now
// must not keep the engine key an earlier AES use left behind, and an AES layer must get the new key.
void testContextReuse() {
    CascadeContext ctx;
    std::vector<CascadeId> order(std::begin(kAllIds), std::end(kAllIds));
    for (int pass = 0; pass < 3; ++pass) {
        std::shuffle(order.begin(), order.end(), g_rng);
        for (CascadeId id : order) {
            const CascadeSpec spec = cascadeSpecFor(id);
            const Bytes keys = rnd(spec.layerCount * 64);
            CHECK_MSG(cascadeSetKeys(ctx, id, keys.data(), keys.size()), "reuse setKeys %s", idName(id));
            for (int i = 0; i < ctx.layerCount; ++i)
                CHECK_MSG(ctx.layers[i].aesReady == (spec.layers[i] == CipherId::kAes), "reuse %s layer %d flag", idName(id), i);
            const Bytes pt = rnd(512 * 4);
            Bytes want(pt.size()), got(pt.size());
            refRange(ctx, true, 42, 4, pt.data(), want.data());
            cascadeEncryptSectors(ctx, 42, 4, pt.data(), got.data());
            CHECK_MSG(got == want, "reuse %s: output differs from the reference after re-keying", idName(id));
        }
    }
}

double secondsSince(std::chrono::steady_clock::time_point t0) {
    return std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
}

void bench() {
    std::printf("\nthroughput, 512-byte sectors, MB/s (one thread, 256 KiB working set): original per-sector path vs new range API\n");
    std::printf("  %-30s %12s %12s %8s\n", "cascade", "original", "range API", "speedup");
    for (CascadeId id : kAllIds) {
        const CascadeSpec spec = cascadeSpecFor(id);
        const Bytes keys = rnd(spec.layerCount * 64);
        CascadeContext ctx;
        cascadeSetKeys(ctx, id, keys.data(), keys.size());
        const size_t ws = 256 << 10, sectors = ws / 512;
        Bytes buf = rnd(ws);
        const bool slow = spec.layerCount > 1 || spec.layers[0] != CipherId::kAes;
        const size_t passes = slow ? 4 : 40;
        auto t0 = std::chrono::steady_clock::now();
        for (size_t p = 0; p < passes; ++p)
            for (size_t s = 0; s < sectors; ++s) refDecryptSector(ctx, s, buf.data() + s * 512, buf.data() + s * 512);
        const double a = static_cast<double>(passes) * ws / 1e6 / secondsSince(t0);
        const size_t passes2 = slow ? 4 : 400;
        t0 = std::chrono::steady_clock::now();
        for (size_t p = 0; p < passes2; ++p) cascadeDecryptSectors(ctx, 0, sectors, buf.data(), buf.data());
        const double b = static_cast<double>(passes2) * ws / 1e6 / secondsSince(t0);
        std::printf("  %-30s %12.0f %12.0f %7.1fx\n", idName(id), a, b, b / a);
    }
}

}  // namespace

int main(int argc, char** argv) {
    bool wantBench = false;
    for (int i = 1; i < argc; ++i)
        if (std::strcmp(argv[i], "--bench") == 0) wantBench = true;
    std::printf("cascade_range_test; engine kernel: %s\n", xtsengine::kernelName(xtsengine::activeKernel()));
    for (CascadeId id : kAllIds) {
        const int before = g_checks;
        const int failBefore = g_fail;
        testCascade(id);
        std::printf("  %-30s %s (%d checks)\n", idName(id), g_fail == failBefore ? "ok" : "FAILED", g_checks - before);
    }
    {
        const int before = g_checks, failBefore = g_fail;
        testContextReuse();
        std::printf("  %-30s %s (%d checks)\n", "context re-keyed repeatedly", g_fail == failBefore ? "ok" : "FAILED", g_checks - before);
    }
    {
        const int before = g_checks, failBefore = g_fail;
        testLuksXts();
        std::printf("  %-30s %s (%d checks)\n", "LUKS XTS (luksCipherCrypt)", g_fail == failBefore ? "ok" : "FAILED", g_checks - before);
    }
    if (wantBench) bench();
    std::printf("%d checks, %d failed\n", g_checks, g_fail);
    return g_fail == 0 ? 0 : 1;
}
