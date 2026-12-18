#include "crypto/xts_engine_internal.h"

#if defined(VE_XTS_ARM64)

#include <arm_neon.h>

#include <cstring>

#if defined(__linux__) || defined(__ANDROID__)
#include <sys/auxv.h>
#ifndef HWCAP_AES
#define HWCAP_AES (1 << 3)
#endif
#elif defined(_WIN32)
#include <windows.h>
#endif

#if defined(__clang__)
#define VE_T_ARM_AES __attribute__((target("aes")))
#define VE_UNROLL(n) _Pragma("clang loop unroll(full)")
#elif defined(__GNUC__)
#define VE_T_ARM_AES __attribute__((target("arch=armv8-a+crypto")))
#define VE_UNROLL(n) _Pragma("GCC unroll 16")
#else  // MSVC
#define VE_T_ARM_AES
#define VE_UNROLL(n)
#endif
#define VE_ALWAYS_INLINE static inline __attribute__((always_inline))

namespace xtsengine {
namespace detail {

namespace {

bool detectAes() {
#if defined(__linux__) || defined(__ANDROID__)
    return (getauxval(AT_HWCAP) & HWCAP_AES) != 0;
#elif defined(__APPLE__)
    return true;   // every Apple silicon core implements the AES instructions
#elif defined(_WIN32)
    return IsProcessorFeaturePresent(30 /* PF_ARM_V8_CRYPTO_INSTRUCTIONS_AVAILABLE */) != 0;
#else
    return false;
#endif
}

// Multiplies the tweak by alpha in GF(2^128): add (= shift left by one) per 64-bit lane, then fold the two carry
// bits back in with a mask built from the lanes' sign bits. No secret-dependent branch.
VE_ALWAYS_INLINE VE_T_ARM_AES uint8x16_t mulAlpha(uint8x16_t t) {
    const uint64x2_t t64 = vreinterpretq_u64_u8(t);
    const uint64x2_t sign = vreinterpretq_u64_s64(vshrq_n_s64(vreinterpretq_s64_u64(t64), 63));   // all-ones if set
    const uint64x2_t swapped = vextq_u64(sign, sign, 1);                                          // [hi, lo]
    static const uint64_t kFold[2] = {0x87, 0x01};   // hi carry -> 0x87 into the low lane; lo carry -> 1 into the high lane
    const uint64x2_t fold = vandq_u64(swapped, vld1q_u64(kFold));
    return vreinterpretq_u8_u64(veorq_u64(vaddq_u64(t64, t64), fold));
}

template <int NR>
VE_ALWAYS_INLINE VE_T_ARM_AES uint8x16_t encBlock(uint8x16_t b, const uint8x16_t* rk) {
    VE_UNROLL(16)
    for (int i = 0; i < NR - 1; ++i) b = vaesmcq_u8(vaeseq_u8(b, rk[i]));
    b = vaeseq_u8(b, rk[NR - 1]);
    return veorq_u8(b, rk[NR]);
}

template <int NR>
VE_ALWAYS_INLINE VE_T_ARM_AES uint8x16_t decBlock(uint8x16_t b, const uint8x16_t* rk) {
    VE_UNROLL(16)
    for (int i = 0; i < NR - 1; ++i) b = vaesimcq_u8(vaesdq_u8(b, rk[i]));
    b = vaesdq_u8(b, rk[NR - 1]);
    return veorq_u8(b, rk[NR]);
}

constexpr int kWays = 8;

template <int NR, bool ENC>
VE_T_ARM_AES static void unitKernel(const uint8x16_t* rk, uint8x16_t T, const uint8_t* in, uint8_t* out, size_t unitBytes) {
    size_t off = 0;
    for (; off + kWays * 16 <= unitBytes; off += kWays * 16) {
        uint8x16_t w[kWays], b[kWays];
        w[0] = T;
        VE_UNROLL(8)
        for (int j = 1; j < kWays; ++j) w[j] = mulAlpha(w[j - 1]);
        T = mulAlpha(w[kWays - 1]);
        VE_UNROLL(8)
        for (int j = 0; j < kWays; ++j) b[j] = veorq_u8(vld1q_u8(in + off + 16 * j), w[j]);
        VE_UNROLL(16)
        for (int r = 0; r < NR - 1; ++r) {
            VE_UNROLL(8)
            for (int j = 0; j < kWays; ++j)
                b[j] = ENC ? vaesmcq_u8(vaeseq_u8(b[j], rk[r])) : vaesimcq_u8(vaesdq_u8(b[j], rk[r]));
        }
        VE_UNROLL(8)
        for (int j = 0; j < kWays; ++j) {
            b[j] = ENC ? vaeseq_u8(b[j], rk[NR - 1]) : vaesdq_u8(b[j], rk[NR - 1]);
            b[j] = veorq_u8(b[j], rk[NR]);
            vst1q_u8(out + off + 16 * j, veorq_u8(b[j], w[j]));
        }
    }
    for (; off < unitBytes; off += 16) {   // fewer than 8 blocks left
        uint8x16_t b = veorq_u8(vld1q_u8(in + off), T);
        b = ENC ? encBlock<NR>(b, rk) : decBlock<NR>(b, rk);
        vst1q_u8(out + off, veorq_u8(b, T));
        T = mulAlpha(T);
    }
}

template <int NR, bool ENC>
VE_T_ARM_AES static void rangeImpl(const AesXtsKey& k, uint64_t first, uint64_t stride, size_t nUnits,
                                   size_t unitBytes, const uint8_t* in, uint8_t* out) {
    uint8x16_t rk[NR + 1], tw[NR + 1];
    for (int i = 0; i <= NR; ++i) {
        rk[i] = vld1q_u8(ENC ? k.enc[i] : k.dec[i]);
        tw[i] = vld1q_u8(k.tw[i]);
    }
    for (size_t u0 = 0; u0 < nUnits; u0 += 8) {
        const size_t cnt = nUnits - u0 < 8 ? nUnits - u0 : 8;
        if (cnt == 1) {
            const uint8x16_t raw = vreinterpretq_u8_u64(vcombine_u64(vcreate_u64(first + u0 * stride), vcreate_u64(0)));
            const uint8x16_t t0 = encBlock<NR>(raw, tw);
            unitKernel<NR, ENC>(rk, t0, in + u0 * unitBytes, out + u0 * unitBytes, unitBytes);
            break;
        }
        // Encrypt tweaks in parallel (4-way for short tails/clusters <= 4, 8-way for bulk runs).
        if (cnt <= 4) {
            uint8x16_t t[4];
            for (int i = 0; i < 4; ++i)
                t[i] = vreinterpretq_u8_u64(vcombine_u64(vcreate_u64(first + (u0 + static_cast<uint64_t>(i)) * stride), vcreate_u64(0)));
            VE_UNROLL(16)
            for (int r = 0; r < NR - 1; ++r) {
                VE_UNROLL(4)
                for (int i = 0; i < 4; ++i) t[i] = vaesmcq_u8(vaeseq_u8(t[i], tw[r]));
            }
            VE_UNROLL(4)
            for (int i = 0; i < 4; ++i) t[i] = veorq_u8(vaeseq_u8(t[i], tw[NR - 1]), tw[NR]);
            for (size_t i = 0; i < cnt; ++i)
                unitKernel<NR, ENC>(rk, t[i], in + (u0 + i) * unitBytes, out + (u0 + i) * unitBytes, unitBytes);
            break;
        }
        uint8x16_t t[8];
        for (int i = 0; i < 8; ++i)
            t[i] = vreinterpretq_u8_u64(vcombine_u64(vcreate_u64(first + (u0 + static_cast<uint64_t>(i)) * stride), vcreate_u64(0)));
        VE_UNROLL(16)
        for (int r = 0; r < NR - 1; ++r) {
            VE_UNROLL(8)
            for (int i = 0; i < 8; ++i) t[i] = vaesmcq_u8(vaeseq_u8(t[i], tw[r]));
        }
        VE_UNROLL(8)
        for (int i = 0; i < 8; ++i) t[i] = veorq_u8(vaeseq_u8(t[i], tw[NR - 1]), tw[NR]);
        for (size_t i = 0; i < cnt; ++i)
            unitKernel<NR, ENC>(rk, t[i], in + (u0 + i) * unitBytes, out + (u0 + i) * unitBytes, unitBytes);
    }
}

template <int NR, bool ENC>
VE_T_ARM_AES static void tweakImpl(const AesXtsKey& k, const uint8_t tweak[16], size_t unitBytes, const uint8_t* in,
                                   uint8_t* out) {
    uint8x16_t rk[NR + 1], tw[NR + 1];
    for (int i = 0; i <= NR; ++i) {
        rk[i] = vld1q_u8(ENC ? k.enc[i] : k.dec[i]);
        tw[i] = vld1q_u8(k.tw[i]);
    }
    const uint8x16_t T = encBlock<NR>(vld1q_u8(tweak), tw);
    unitKernel<NR, ENC>(rk, T, in, out, unitBytes);
}

VE_T_ARM_AES void rangeEntry(const AesXtsKey& k, bool enc, uint64_t first, uint64_t stride, size_t nUnits,
                             size_t unitBytes, const uint8_t* in, uint8_t* out) {
    if (k.rounds == 10) {
        if (enc) rangeImpl<10, true>(k, first, stride, nUnits, unitBytes, in, out);
        else rangeImpl<10, false>(k, first, stride, nUnits, unitBytes, in, out);
    } else {
        if (enc) rangeImpl<14, true>(k, first, stride, nUnits, unitBytes, in, out);
        else rangeImpl<14, false>(k, first, stride, nUnits, unitBytes, in, out);
    }
}

VE_T_ARM_AES void tweakEntry(const AesXtsKey& k, bool enc, const uint8_t tweak[16], size_t unitBytes, const uint8_t* in,
                             uint8_t* out) {
    if (k.rounds == 10) {
        if (enc) tweakImpl<10, true>(k, tweak, unitBytes, in, out);
        else tweakImpl<10, false>(k, tweak, unitBytes, in, out);
    } else {
        if (enc) tweakImpl<14, true>(k, tweak, unitBytes, in, out);
        else tweakImpl<14, false>(k, tweak, unitBytes, in, out);
    }
}

// ── key expansion without S-box tables: SubWord is AESE with an all-zero round key ───────────────────

VE_ALWAYS_INLINE VE_T_ARM_AES uint32_t subWord(uint32_t w) {
    // Every 32-bit column of the vector holds w, so AESE's ShiftRows moves nothing that matters and the result's
    // columns are all SubBytes(w).
    const uint8x16_t s = vaeseq_u8(vreinterpretq_u8_u32(vdupq_n_u32(w)), vdupq_n_u8(0));
    return vgetq_lane_u32(vreinterpretq_u32_u8(s), 0);
}

VE_T_ARM_AES void expandKey(const uint8_t* key, size_t len, uint8_t (*rk)[16]) {
    const int nk = static_cast<int>(len / 4);          // 4 or 8
    const int nr = nk + 6;                              // 10 or 14
    uint32_t w[60];
    for (int i = 0; i < nk; ++i) std::memcpy(&w[i], key + 4 * i, 4);   // little-endian host: byte 0 is the low byte
    uint32_t rcon = 1;
    for (int i = nk; i < 4 * (nr + 1); ++i) {
        uint32_t t = w[i - 1];
        if (i % nk == 0) {
            t = subWord((t >> 8) | (t << 24)) ^ rcon;   // RotWord then SubWord, then Rcon into byte 0
            rcon = (rcon << 1) ^ ((rcon & 0x80) ? 0x11b : 0);
        } else if (nk > 6 && i % nk == 4) {
            t = subWord(t);
        }
        w[i] = w[i - nk] ^ t;
    }
    for (int r = 0; r <= nr; ++r) std::memcpy(rk[r], &w[4 * r], 16);
    std::memset(w, 0, sizeof(w));
}

VE_T_ARM_AES void expandAll(const uint8_t* dk, const uint8_t* tk, size_t len, AesXtsKey& k) {
    const int nr = len == 16 ? 10 : 14;
    expandKey(dk, len, k.enc);
    expandKey(tk, len, k.tw);
    std::memcpy(k.dec[0], k.enc[nr], 16);
    for (int i = 1; i < nr; ++i) vst1q_u8(k.dec[i], vaesimcq_u8(vld1q_u8(k.enc[nr - i])));
    std::memcpy(k.dec[nr], k.enc[0], 16);
}

const Ops kOps = {Kernel::ArmV8, rangeEntry, tweakEntry};

}  // namespace

bool armSupported() {
    static const bool has = detectAes();
    return has;
}

const Ops* armOps() { return &kOps; }

bool armExpandKeys(AesXtsKey& k, const uint8_t* dataKey, const uint8_t* tweakKey, size_t halfLen) {
    if (!armSupported() || (halfLen != 16 && halfLen != 32)) return false;
    expandAll(dataKey, tweakKey, halfLen, k);
    return true;
}

}  // namespace detail
}  // namespace xtsengine

#endif  // VE_XTS_ARM64
