#include "crypto/xts_engine_internal.h"

#if defined(VE_XTS_X86)

#include <immintrin.h>

#include <cstring>

#if defined(__GNUC__) || defined(__clang__)
#include <cpuid.h>
#define VE_ALWAYS_INLINE static inline __attribute__((always_inline))
#define VE_T_AESNI __attribute__((target("aes,sse4.1")))
#define VE_T_VAES256 __attribute__((target("aes,sse4.1,avx2,vaes,vpclmulqdq")))
#define VE_T_VAES512 __attribute__((target("aes,sse4.1,avx2,avx512f,avx512bw,avx512vl,vaes,vpclmulqdq")))
#if defined(__clang__)
#define VE_UNROLL(n) _Pragma("clang loop unroll(full)")
#else
#define VE_UNROLL(n) _Pragma("GCC unroll 16")
#endif
#else  // MSVC: every intrinsic is available without extra flags
#include <intrin.h>
#define VE_ALWAYS_INLINE static __forceinline
#define VE_T_AESNI
#define VE_T_VAES256
#define VE_T_VAES512
#define VE_UNROLL(n)
#endif

namespace xtsengine {
namespace detail {

namespace {

// ── CPU detection ───────────────────────────────────────────────────────────────────────────────

struct Cpu {
    bool aesni = false, sse41 = false, avx2 = false, avx512 = false, vaes = false, vpclmul = false, amd = false;
};

void cpuidex(int leaf, int sub, unsigned r[4]) {
#if defined(__GNUC__) || defined(__clang__)
    unsigned a = 0, b = 0, c = 0, d = 0;
    __cpuid_count(leaf, sub, a, b, c, d);
    r[0] = a; r[1] = b; r[2] = c; r[3] = d;
#else
    int v[4];
    __cpuidex(v, leaf, sub);
    for (int i = 0; i < 4; ++i) r[i] = static_cast<unsigned>(v[i]);
#endif
}

unsigned long long xgetbv0() {
#if defined(__GNUC__) || defined(__clang__)
    unsigned eax, edx;
    __asm__ volatile("xgetbv" : "=a"(eax), "=d"(edx) : "c"(0));
    return (static_cast<unsigned long long>(edx) << 32) | eax;
#else
    return _xgetbv(0);
#endif
}

Cpu detect() {
    Cpu c;
    unsigned r[4];
    cpuidex(0, 0, r);
    const unsigned maxLeaf = r[0];
    c.amd = r[1] == 0x68747541 && r[3] == 0x69746e65 && r[2] == 0x444d4163;   // "AuthenticAMD"
    if (maxLeaf < 1) return c;
    cpuidex(1, 0, r);
    c.aesni = (r[2] >> 25) & 1;
    c.sse41 = (r[2] >> 19) & 1;
    const bool osxsave = (r[2] >> 27) & 1;
    const bool avx = (r[2] >> 28) & 1;
    unsigned long long xcr0 = osxsave ? xgetbv0() : 0;
    const bool osAvx = avx && (xcr0 & 0x6) == 0x6;                 // XMM + YMM state enabled by the OS
    const bool osAvx512 = osAvx && (xcr0 & 0xE0) == 0xE0;          // opmask + ZMM_Hi256 + Hi16_ZMM
    if (maxLeaf >= 7) {
        cpuidex(7, 0, r);
        c.avx2 = osAvx && ((r[1] >> 5) & 1);
        const bool f = (r[1] >> 16) & 1, bw = (r[1] >> 30) & 1, vl = (r[1] >> 31) & 1;
        c.avx512 = osAvx512 && f && bw && vl;
        c.vaes = (r[2] >> 9) & 1;
        c.vpclmul = (r[2] >> 10) & 1;
    }
    return c;
}

const Cpu& cpu() {
    static const Cpu c = detect();
    return c;
}

// ── AES-NI helpers ──────────────────────────────────────────────────────────────────────────────

VE_ALWAYS_INLINE VE_T_AESNI __m128i ve_mulAlphaImpl(__m128i t) {
    // paddq does both 64-bit shifts; pshufd/psrad/pand turn the two carry bits into the 0x87 reduction (low qword)
    // and the cross-lane carry (high qword).
    const __m128i mask = _mm_set_epi32(0, 1, 0, 0x87);
    const __m128i c = _mm_srai_epi32(_mm_shuffle_epi32(t, 0x13), 31);
    return _mm_xor_si128(_mm_add_epi64(t, t), _mm_and_si128(c, mask));
}

template <int NR>
VE_ALWAYS_INLINE VE_T_AESNI void aesni8Impl(const __m128i* rk, __m128i* b) {
    VE_UNROLL(8)
    for (int i = 0; i < 8; ++i) b[i] = _mm_xor_si128(b[i], rk[0]);
    VE_UNROLL(16)
    for (int r = 1; r < NR; ++r) {
        VE_UNROLL(8)
        for (int i = 0; i < 8; ++i) b[i] = _mm_aesenc_si128(b[i], rk[r]);
    }
    VE_UNROLL(8)
    for (int i = 0; i < 8; ++i) b[i] = _mm_aesenclast_si128(b[i], rk[NR]);
}

}  // namespace
}  // namespace detail
}  // namespace xtsengine

// Names the kernel template uses (it is included inside the namespaces below).
#define ve_mulAlpha xtsengine::detail::ve_mulAlphaImpl
#define ve_aesni8 xtsengine::detail::aesni8Impl

namespace xtsengine {
namespace detail {
namespace {

// ── key expansion (aeskeygenassist: no S-box table lookups, so no key-dependent memory access) ────────

VE_ALWAYS_INLINE VE_T_AESNI __m128i assist128(__m128i k, __m128i gen) {
    gen = _mm_shuffle_epi32(gen, 0xff);
    k = _mm_xor_si128(k, _mm_slli_si128(k, 4));
    k = _mm_xor_si128(k, _mm_slli_si128(k, 4));
    k = _mm_xor_si128(k, _mm_slli_si128(k, 4));
    return _mm_xor_si128(k, gen);
}

VE_T_AESNI void expand128(const uint8_t* key, __m128i* rk) {
    rk[0] = _mm_loadu_si128(reinterpret_cast<const __m128i*>(key));
#define E128(i, rc) rk[i] = assist128(rk[i - 1], _mm_aeskeygenassist_si128(rk[i - 1], rc))
    E128(1, 0x01); E128(2, 0x02); E128(3, 0x04); E128(4, 0x08); E128(5, 0x10);
    E128(6, 0x20); E128(7, 0x40); E128(8, 0x80); E128(9, 0x1b); E128(10, 0x36);
#undef E128
}

VE_ALWAYS_INLINE VE_T_AESNI void assist256a(__m128i* t1, __m128i t2) {
    t2 = _mm_shuffle_epi32(t2, 0xff);
    __m128i t4 = _mm_slli_si128(*t1, 4);
    *t1 = _mm_xor_si128(*t1, t4);
    t4 = _mm_slli_si128(t4, 4);
    *t1 = _mm_xor_si128(*t1, t4);
    t4 = _mm_slli_si128(t4, 4);
    *t1 = _mm_xor_si128(*t1, t4);
    *t1 = _mm_xor_si128(*t1, t2);
}

VE_ALWAYS_INLINE VE_T_AESNI void assist256b(__m128i t1, __m128i* t3) {
    const __m128i t2 = _mm_shuffle_epi32(_mm_aeskeygenassist_si128(t1, 0), 0xaa);
    __m128i t4 = _mm_slli_si128(*t3, 4);
    *t3 = _mm_xor_si128(*t3, t4);
    t4 = _mm_slli_si128(t4, 4);
    *t3 = _mm_xor_si128(*t3, t4);
    t4 = _mm_slli_si128(t4, 4);
    *t3 = _mm_xor_si128(*t3, t4);
    *t3 = _mm_xor_si128(*t3, t2);
}

VE_T_AESNI void expand256(const uint8_t* key, __m128i* rk) {
    __m128i t1 = _mm_loadu_si128(reinterpret_cast<const __m128i*>(key));
    __m128i t3 = _mm_loadu_si128(reinterpret_cast<const __m128i*>(key + 16));
    rk[0] = t1;
    rk[1] = t3;
#define E256(i, rc)                                        \
    assist256a(&t1, _mm_aeskeygenassist_si128(t3, rc));    \
    rk[i] = t1;                                            \
    if ((i) + 1 < 15) {                                    \
        assist256b(t1, &t3);                               \
        rk[(i) + 1] = t3;                                  \
    }
    E256(2, 0x01) E256(4, 0x02) E256(6, 0x04) E256(8, 0x08) E256(10, 0x10) E256(12, 0x20) E256(14, 0x40)
#undef E256
}

VE_T_AESNI void expandKey(const uint8_t* key, size_t len, __m128i* rk) {
    if (len == 16) expand128(key, rk);
    else expand256(key, rk);
}

}  // namespace

bool x86ExpandKeys(AesXtsKey& k, const uint8_t* dataKey, const uint8_t* tweakKey, size_t halfLen) {
    const Cpu& c = cpu();
    if (!c.aesni || !c.sse41 || (halfLen != 16 && halfLen != 32)) return false;
    __m128i enc[15], dec[15], tw[15];
    const int nr = halfLen == 16 ? 10 : 14;
    // Everything below needs AES-NI; this function is only reached when the CPU has it.
    struct Expand {
        VE_T_AESNI static void run(const uint8_t* dk, const uint8_t* tk, size_t len, int nr, __m128i* enc, __m128i* dec,
                                   __m128i* tw) {
            expandKey(dk, len, enc);
            expandKey(tk, len, tw);
            dec[0] = enc[nr];
            for (int i = 1; i < nr; ++i) dec[i] = _mm_aesimc_si128(enc[nr - i]);
            dec[nr] = enc[0];
        }
    };
    Expand::run(dataKey, tweakKey, halfLen, nr, enc, dec, tw);
    std::memcpy(k.enc, enc, sizeof(enc));
    std::memcpy(k.dec, dec, sizeof(dec));
    std::memcpy(k.tw, tw, sizeof(tw));
    return true;
}

// ── the kernels ─────────────────────────────────────────────────────────────────────────────────────

// 128-bit AES-NI, 8 blocks in flight.
#define XK_SUFFIX _aesni
#define XK_TARGET VE_T_AESNI
#define XK_V __m128i
#define XK_BPV 1
#define XK_NV 8
#define XK_LOADU(p) _mm_loadu_si128(reinterpret_cast<const __m128i*>(p))
#define XK_STOREU(p, v) _mm_storeu_si128(reinterpret_cast<__m128i*>(p), v)
#define XK_XOR(a, b) _mm_xor_si128(a, b)
#define XK_AESENC(s, k) _mm_aesenc_si128(s, k)
#define XK_AESENCLAST(s, k) _mm_aesenclast_si128(s, k)
#define XK_AESDEC(s, k) _mm_aesdec_si128(s, k)
#define XK_AESDECLAST(s, k) _mm_aesdeclast_si128(s, k)
#define XK_BCAST(x) (x)
#define XK_INIT(T) (T)
#define XK_MULN(v) ve_mulAlpha(v)
#define XK_LANE0(v) (v)
#include "crypto/xts_x86_vec_kernel.inc"

// 256-bit VAES (AVX2 hardware: Intel client since Alder Lake, AMD since Zen 3, Intel server since Ice Lake).
VE_ALWAYS_INLINE VE_T_VAES256 __m256i mulAlpha2(__m256i t) {
    const __m256i s = _mm256_srli_epi64(t, 62);
    const __m256i cross = _mm256_bslli_epi128(s, 8);
    const __m256i top = _mm256_bsrli_epi128(s, 8);
    const __m256i red = _mm256_clmulepi64_epi128(top, _mm256_set1_epi64x(0x87), 0x00);
    return _mm256_xor_si256(_mm256_xor_si256(_mm256_slli_epi64(t, 2), cross), red);
}
VE_ALWAYS_INLINE VE_T_VAES256 __m256i init2(__m128i T) {
    return _mm256_inserti128_si256(_mm256_castsi128_si256(T), ve_mulAlpha(T), 1);
}
#define XK_SUFFIX _vaes256
#define XK_TARGET VE_T_VAES256
#define XK_V __m256i
#define XK_BPV 2
#define XK_NV 6
#define XK_LOADU(p) _mm256_loadu_si256(reinterpret_cast<const __m256i*>(p))
#define XK_STOREU(p, v) _mm256_storeu_si256(reinterpret_cast<__m256i*>(p), v)
#define XK_XOR(a, b) _mm256_xor_si256(a, b)
#define XK_AESENC(s, k) _mm256_aesenc_epi128(s, k)
#define XK_AESENCLAST(s, k) _mm256_aesenclast_epi128(s, k)
#define XK_AESDEC(s, k) _mm256_aesdec_epi128(s, k)
#define XK_AESDECLAST(s, k) _mm256_aesdeclast_epi128(s, k)
#define XK_BCAST(x) _mm256_broadcastsi128_si256(x)
#define XK_INIT(T) init2(T)
#define XK_MULN(v) mulAlpha2(v)
#define XK_LANE0(v) _mm256_castsi256_si128(v)
#include "crypto/xts_x86_vec_kernel.inc"

// 512-bit VAES, 16 blocks in flight.
VE_ALWAYS_INLINE VE_T_VAES512 __m512i mulAlpha4(__m512i t) {
    const __m512i s = _mm512_srli_epi64(t, 60);
    const __m512i cross = _mm512_bslli_epi128(s, 8);
    const __m512i top = _mm512_bsrli_epi128(s, 8);
    const __m512i red = _mm512_clmulepi64_epi128(top, _mm512_set1_epi64(0x87), 0x00);
    return _mm512_xor_si512(_mm512_xor_si512(_mm512_slli_epi64(t, 4), cross), red);
}
VE_ALWAYS_INLINE VE_T_VAES512 __m512i init4(__m128i T) {
    const __m128i t1 = ve_mulAlpha(T), t2 = ve_mulAlpha(t1), t3 = ve_mulAlpha(t2);
    return _mm512_inserti32x4(_mm512_inserti32x4(_mm512_inserti32x4(_mm512_castsi128_si512(T), t1, 1), t2, 2), t3, 3);
}
#define XK_SUFFIX _vaes512
#define XK_TARGET VE_T_VAES512
#define XK_V __m512i
#define XK_BPV 4
#define XK_NV 4
#define XK_LOADU(p) _mm512_loadu_si512(reinterpret_cast<const void*>(p))
#define XK_STOREU(p, v) _mm512_storeu_si512(reinterpret_cast<void*>(p), v)
#define XK_XOR(a, b) _mm512_xor_si512(a, b)
#define XK_AESENC(s, k) _mm512_aesenc_epi128(s, k)
#define XK_AESENCLAST(s, k) _mm512_aesenclast_epi128(s, k)
#define XK_AESDEC(s, k) _mm512_aesdec_epi128(s, k)
#define XK_AESDECLAST(s, k) _mm512_aesdeclast_epi128(s, k)
#define XK_BCAST(x) _mm512_broadcast_i32x4(x)
#define XK_INIT(T) init4(T)
#define XK_MULN(v) mulAlpha4(v)
#define XK_LANE0(v) _mm512_castsi512_si128(v)
#include "crypto/xts_x86_vec_kernel.inc"

const Ops kOpsAesNi = {Kernel::AesNi, range_aesni, tweakOne_aesni};
const Ops kOpsVaes256 = {Kernel::Vaes256, range_vaes256, tweakOne_vaes256};
const Ops kOpsVaes512 = {Kernel::Vaes512, range_vaes512, tweakOne_vaes512};

bool x86Supported(Kernel k) {
    const Cpu& c = cpu();
    const bool base = c.aesni && c.sse41;
    switch (k) {
        case Kernel::AesNi: return base;
        case Kernel::Vaes256: return base && c.avx2 && c.vaes && c.vpclmul;
        case Kernel::Vaes512: return base && c.avx2 && c.vaes && c.vpclmul && c.avx512;
        default: return false;
    }
}

const Ops* x86Ops(Kernel k) {
    switch (k) {
        case Kernel::AesNi: return &kOpsAesNi;
        case Kernel::Vaes256: return &kOpsVaes256;
        case Kernel::Vaes512: return &kOpsVaes512;
        default: return nullptr;
    }
}

bool x86Prefers512() { return cpu().amd; }

}  // namespace detail
}  // namespace xtsengine

#endif  // VE_XTS_X86
