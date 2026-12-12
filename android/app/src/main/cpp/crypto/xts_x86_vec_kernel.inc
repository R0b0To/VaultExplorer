// Included (several times) by xts_engine_x86.cpp. Not a standalone header.
//
// One AES-XTS kernel, instantiated for different vector widths. The including file defines:
//   XK_SUFFIX   identifier suffix that keeps the instantiations apart
//   XK_TARGET   function attribute enabling the instruction set (empty on MSVC)
//   XK_V        vector type (__m128i / __m256i / __m512i)
//   XK_BPV      16-byte blocks per vector (1 / 2 / 4)
//   XK_NV       vectors per loop iteration (blocks in flight = XK_NV * XK_BPV)
//   XK_LOADU(p) XK_STOREU(p, v) XK_XOR(a, b)
//   XK_AESENC(s, k) XK_AESENCLAST(s, k) XK_AESDEC(s, k) XK_AESDECLAST(s, k)
//   XK_BCAST(x)      broadcast a 128-bit round key to every lane
//   XK_INIT(T)       vector of the first XK_BPV tweaks T, T*a, T*a^2, ...
//   XK_MULN(v)       multiply every lane's tweak by alpha^XK_BPV
//   XK_LANE0(v)      the first lane as a __m128i
// and undefines them all afterwards.

#define XK_CAT2(a, b) a##b
#define XK_CAT(a, b) XK_CAT2(a, b)
#define XK_FN(name) XK_CAT(name, XK_SUFFIX)

// One data unit. `rk` are the broadcast round keys, `rk128` the same keys as plain 128-bit values (for the tail),
// `T` the unit's starting tweak (already encrypted with the tweak key).
template <int NR, bool ENC>
XK_TARGET static void XK_FN(unit)(const XK_V* rk, const __m128i* rk128, __m128i T, const uint8_t* in, uint8_t* out,
                                  size_t unitBytes) {
    constexpr size_t kGroup = static_cast<size_t>(XK_NV) * XK_BPV * 16;
    size_t off = 0;
    if (unitBytes >= kGroup) {
        XK_V W = XK_INIT(T);
        for (; off + kGroup <= unitBytes; off += kGroup) {
            XK_V w[XK_NV], b[XK_NV];
            w[0] = W;
            VE_UNROLL(16)
            for (int j = 1; j < XK_NV; ++j) w[j] = XK_MULN(w[j - 1]);
            W = XK_MULN(w[XK_NV - 1]);
            VE_UNROLL(16)
            for (int j = 0; j < XK_NV; ++j)
                b[j] = XK_XOR(XK_LOADU(in + off + 16 * XK_BPV * j), XK_XOR(w[j], rk[0]));
            VE_UNROLL(16)
            for (int r = 1; r < NR; ++r) {
                VE_UNROLL(16)
                for (int j = 0; j < XK_NV; ++j) b[j] = ENC ? XK_AESENC(b[j], rk[r]) : XK_AESDEC(b[j], rk[r]);
            }
            VE_UNROLL(16)
            for (int j = 0; j < XK_NV; ++j) b[j] = ENC ? XK_AESENCLAST(b[j], rk[NR]) : XK_AESDECLAST(b[j], rk[NR]);
            VE_UNROLL(16)
            for (int j = 0; j < XK_NV; ++j) XK_STOREU(out + off + 16 * XK_BPV * j, XK_XOR(b[j], w[j]));
        }
        T = XK_LANE0(W);   // W already holds the tweaks of the next group; its first lane is the next block's
    }
    for (; off < unitBytes; off += 16) {   // unit size not a multiple of the group size: one block at a time
        __m128i b = _mm_xor_si128(_mm_loadu_si128(reinterpret_cast<const __m128i*>(in + off)), T);
        b = _mm_xor_si128(b, rk128[0]);
        for (int r = 1; r < NR; ++r) b = ENC ? _mm_aesenc_si128(b, rk128[r]) : _mm_aesdec_si128(b, rk128[r]);
        b = ENC ? _mm_aesenclast_si128(b, rk128[NR]) : _mm_aesdeclast_si128(b, rk128[NR]);
        _mm_storeu_si128(reinterpret_cast<__m128i*>(out + off), _mm_xor_si128(b, T));
        T = ve_mulAlpha(T);
    }
}

template <int NR, bool ENC>
XK_TARGET static void XK_FN(rangeImpl)(const AesXtsKey& k, uint64_t first, uint64_t stride, size_t nUnits,
                                       size_t unitBytes, const uint8_t* in, uint8_t* out) {
    const __m128i* rk128 = reinterpret_cast<const __m128i*>(ENC ? k.enc : k.dec);
    const __m128i* tw128 = reinterpret_cast<const __m128i*>(k.tw);
    XK_V rk[NR + 1];
    VE_UNROLL(16)
    for (int i = 0; i <= NR; ++i) rk[i] = XK_BCAST(rk128[i]);

    for (size_t u0 = 0; u0 < nUnits; u0 += 8) {
        // The tweaks of eight units are independent: encrypt them together so their latency overlaps.
        __m128i t[8];
        VE_UNROLL(8)
        for (int i = 0; i < 8; ++i) t[i] = _mm_set_epi64x(0, static_cast<long long>(first + (u0 + static_cast<uint64_t>(i)) * stride));
        ve_aesni8<NR>(tw128, t);
        const size_t cnt = nUnits - u0 < 8 ? nUnits - u0 : 8;
        for (size_t i = 0; i < cnt; ++i)
            XK_FN(unit)<NR, ENC>(rk, rk128, t[i], in + (u0 + i) * unitBytes, out + (u0 + i) * unitBytes, unitBytes);
    }
}

template <int NR, bool ENC>
XK_TARGET static void XK_FN(tweakImpl)(const AesXtsKey& k, const uint8_t tweak[16], size_t unitBytes, const uint8_t* in,
                                       uint8_t* out) {
    const __m128i* rk128 = reinterpret_cast<const __m128i*>(ENC ? k.enc : k.dec);
    const __m128i* tw128 = reinterpret_cast<const __m128i*>(k.tw);
    XK_V rk[NR + 1];
    VE_UNROLL(16)
    for (int i = 0; i <= NR; ++i) rk[i] = XK_BCAST(rk128[i]);
    __m128i t[8];
    t[0] = _mm_loadu_si128(reinterpret_cast<const __m128i*>(tweak));
    for (int i = 1; i < 8; ++i) t[i] = t[0];
    ve_aesni8<NR>(tw128, t);
    XK_FN(unit)<NR, ENC>(rk, rk128, t[0], in, out, unitBytes);
}

XK_TARGET static void XK_FN(range)(const AesXtsKey& k, bool enc, uint64_t first, uint64_t stride, size_t nUnits,
                                   size_t unitBytes, const uint8_t* in, uint8_t* out) {
    if (k.rounds == 10) {
        if (enc) XK_FN(rangeImpl)<10, true>(k, first, stride, nUnits, unitBytes, in, out);
        else XK_FN(rangeImpl)<10, false>(k, first, stride, nUnits, unitBytes, in, out);
    } else {
        if (enc) XK_FN(rangeImpl)<14, true>(k, first, stride, nUnits, unitBytes, in, out);
        else XK_FN(rangeImpl)<14, false>(k, first, stride, nUnits, unitBytes, in, out);
    }
}

XK_TARGET static void XK_FN(tweakOne)(const AesXtsKey& k, bool enc, const uint8_t tweak[16], size_t unitBytes,
                                      const uint8_t* in, uint8_t* out) {
    if (k.rounds == 10) {
        if (enc) XK_FN(tweakImpl)<10, true>(k, tweak, unitBytes, in, out);
        else XK_FN(tweakImpl)<10, false>(k, tweak, unitBytes, in, out);
    } else {
        if (enc) XK_FN(tweakImpl)<14, true>(k, tweak, unitBytes, in, out);
        else XK_FN(tweakImpl)<14, false>(k, tweak, unitBytes, in, out);
    }
}

#undef XK_SUFFIX
#undef XK_TARGET
#undef XK_V
#undef XK_BPV
#undef XK_NV
#undef XK_LOADU
#undef XK_STOREU
#undef XK_XOR
#undef XK_AESENC
#undef XK_AESENCLAST
#undef XK_AESDEC
#undef XK_AESDECLAST
#undef XK_BCAST
#undef XK_INIT
#undef XK_MULN
#undef XK_LANE0
#undef XK_CAT2
#undef XK_CAT
#undef XK_FN
