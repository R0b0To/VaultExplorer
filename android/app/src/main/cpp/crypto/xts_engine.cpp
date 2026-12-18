#include "crypto/xts_engine.h"

#include "crypto/xts_engine_internal.h"
#include "crypto/ve_crypto.h"

#include <atomic>
#include <cstring>
#include <new>

namespace xtsengine {
namespace detail {

namespace {

// Scalar multiplication of the tweak by alpha in GF(2^128) (little-endian convention).
inline void mulAlpha(uint8_t t[16]) {
    uint64_t lo, hi;
    std::memcpy(&lo, t, 8);
    std::memcpy(&hi, t + 8, 8);
    const uint64_t carryLo = lo >> 63;
    const uint64_t carryHi = hi >> 63;
    lo = (lo << 1) ^ (0x87 & (0 - carryHi));   // branch-free: the tweak depends on the key
    hi = (hi << 1) | carryLo;
    std::memcpy(t, &lo, 8);
    std::memcpy(t + 8, &hi, 8);
}

inline void xorBlock(uint8_t* dst, const uint8_t* a, const uint8_t* b) {
    for (int i = 0; i < 16; ++i) dst[i] = static_cast<uint8_t>(a[i] ^ b[i]);
}

// One data unit with an already-encrypted starting tweak.
void portableUnit(const AesXtsKey& k, bool enc, const uint8_t T0[16], const uint8_t* in, uint8_t* out, size_t unitBytes) {
    uint8_t T[16], x[16];
    std::memcpy(T, T0, 16);
    const AES_KEY* ks = enc ? &k.pData : &k.pDec;
    for (size_t off = 0; off < unitBytes; off += 16) {
        xorBlock(x, in + off, T);
        if (enc) AES_encrypt(x, x, ks);
        else AES_decrypt(x, x, ks);
        xorBlock(out + off, x, T);
        mulAlpha(T);
    }
    vecrypto::zeroize(x, sizeof(x));
    vecrypto::zeroize(T, sizeof(T));
}

void portableRange(const AesXtsKey& k, bool enc, uint64_t first, uint64_t stride, size_t nUnits, size_t unitBytes,
                   const uint8_t* in, uint8_t* out) {
    for (size_t u = 0; u < nUnits; ++u) {
        uint8_t tw[16] = {0}, T[16];
        const uint64_t n = first + static_cast<uint64_t>(u) * stride;
        std::memcpy(tw, &n, 8);   // little-endian host (every supported target)
        AES_encrypt(tw, T, &k.pTweak);
        portableUnit(k, enc, T, in + u * unitBytes, out + u * unitBytes, unitBytes);
        vecrypto::zeroize(T, sizeof(T));
    }
}

void portableTweak(const AesXtsKey& k, bool enc, const uint8_t tweak[16], size_t unitBytes, const uint8_t* in,
                   uint8_t* out) {
    uint8_t T[16];
    AES_encrypt(tweak, T, &k.pTweak);
    portableUnit(k, enc, T, in, out, unitBytes);
    vecrypto::zeroize(T, sizeof(T));
}

const Ops kPortable = {Kernel::Portable, portableRange, portableTweak};

}  // namespace

const Ops* portableOps() { return &kPortable; }

bool hwExpandKeys(AesXtsKey& k, const uint8_t* dataKey, const uint8_t* tweakKey, size_t halfLen) {
#if defined(VE_XTS_X86)
    return x86ExpandKeys(k, dataKey, tweakKey, halfLen);
#elif defined(VE_XTS_ARM64)
    return armExpandKeys(k, dataKey, tweakKey, halfLen);
#else
    (void)k; (void)dataKey; (void)tweakKey; (void)halfLen;
    return false;
#endif
}

}  // namespace detail

namespace {

using detail::Ops;

const Ops* opsFor(Kernel k) {
    switch (k) {
        case Kernel::Portable: return detail::portableOps();
#if defined(VE_XTS_X86)
        case Kernel::AesNi:
        case Kernel::Vaes256:
        case Kernel::Vaes512: return detail::x86Supported(k) ? detail::x86Ops(k) : nullptr;
#endif
#if defined(VE_XTS_ARM64)
        case Kernel::ArmV8: return detail::armSupported() ? detail::armOps() : nullptr;
#endif
        default: return nullptr;
    }
}

const Ops* autoSelect() {
#if defined(VE_XTS_X86)
    if (detail::x86Supported(Kernel::Vaes512) && detail::x86Prefers512()) return detail::x86Ops(Kernel::Vaes512);
    if (detail::x86Supported(Kernel::Vaes256)) return detail::x86Ops(Kernel::Vaes256);
    if (detail::x86Supported(Kernel::AesNi)) return detail::x86Ops(Kernel::AesNi);
#endif
#if defined(VE_XTS_ARM64)
    if (detail::armSupported()) return detail::armOps();
#endif
    return detail::portableOps();
}

std::atomic<const Ops*> g_forced{nullptr};

const Ops* active() {
    if (const Ops* f = g_forced.load(std::memory_order_acquire)) return f;
    static const Ops* const autoOps = autoSelect();   // thread-safe one-time initialisation
    return autoOps;
}

}  // namespace

const char* kernelName(Kernel k) {
    switch (k) {
        case Kernel::Portable: return "portable";
        case Kernel::AesNi: return "aes-ni";
        case Kernel::Vaes256: return "vaes-256";
        case Kernel::Vaes512: return "vaes-512";
        case Kernel::ArmV8: return "armv8-aes";
    }
    return "?";
}

bool kernelSupported(Kernel k) { return opsFor(k) != nullptr; }

Kernel activeKernel() { return active()->kernel; }

bool forceKernel(Kernel k) {
    const Ops* o = opsFor(k);
    if (!o) return false;
    g_forced.store(o, std::memory_order_release);
    return true;
}

void resetKernel() { g_forced.store(nullptr, std::memory_order_release); }

bool setKey(AesXtsKey& k, const uint8_t* keyMaterial, size_t keyLen) {
    std::memset(&k, 0, sizeof(k));
    if (!keyMaterial || (keyLen != 32 && keyLen != 64)) return false;
    const size_t half = keyLen / 2;
    const uint8_t* dataKey = keyMaterial;
    const uint8_t* tweakKey = keyMaterial + half;
    const int bits = static_cast<int>(half * 8);
    if (AES_set_encrypt_key(dataKey, bits, &k.pData) != 0 || AES_set_decrypt_key(dataKey, bits, &k.pDec) != 0 ||
        AES_set_encrypt_key(tweakKey, bits, &k.pTweak) != 0) {
        wipe(k);
        return false;
    }
    k.rounds = half == 16 ? 10 : 14;
    k.hw = detail::hwExpandKeys(k, dataKey, tweakKey, half);
    return true;
}

void wipe(AesXtsKey& k) { vecrypto::zeroize(&k, sizeof(k)); }

bool cryptStrided(const AesXtsKey& k, bool encrypt, uint64_t firstUnit, uint64_t unitStride, size_t nUnits,
                  size_t unitBytes, const uint8_t* in, uint8_t* out) {
    if (!ready(k) || unitBytes == 0 || unitBytes % 16 != 0) return false;
    if (nUnits == 0) return true;
    if (!in || !out) return false;
    const Ops* o = active();
    if (!k.hw && o->kernel != Kernel::Portable) o = detail::portableOps();
    o->range(k, encrypt, firstUnit, unitStride, nUnits, unitBytes, in, out);
    return true;
}

bool crypt(const AesXtsKey& k, bool encrypt, uint64_t firstUnit, size_t nUnits, size_t unitBytes, const uint8_t* in,
           uint8_t* out) {
    return cryptStrided(k, encrypt, firstUnit, 1, nUnits, unitBytes, in, out);
}

bool cryptWithTweak(const AesXtsKey& k, bool encrypt, const uint8_t tweak[16], size_t unitBytes, const uint8_t* in,
                    uint8_t* out) {
    if (!ready(k) || !tweak || !in || !out || unitBytes == 0 || unitBytes % 16 != 0) return false;
    const Ops* o = active();
    if (!k.hw && o->kernel != Kernel::Portable) o = detail::portableOps();
    o->tweak(k, encrypt, tweak, unitBytes, in, out);
    return true;
}

}  // namespace xtsengine

extern "C" {

void* ve_dis_xts_create(const uint8_t* key_material, size_t key_len) {
    if (!key_material || (key_len != 32 && key_len != 64)) return nullptr;
    auto* k = new (std::nothrow) xtsengine::AesXtsKey{};
    if (!k) return nullptr;
    if (!xtsengine::setKey(*k, key_material, key_len)) {
        xtsengine::wipe(*k);
        delete k;
        return nullptr;
    }
    return k;
}

void ve_dis_xts_free(void* handle) {
    if (!handle) return;
    auto* k = static_cast<xtsengine::AesXtsKey*>(handle);
    xtsengine::wipe(*k);
    delete k;
}

int ve_dis_xts_crypt_range(const void* handle, int encrypt, uint64_t first_unit,
                           size_t n_units, size_t unit_bytes,
                           const uint8_t* in, uint8_t* out) {
    if (!handle) return 0;
    const auto* k = static_cast<const xtsengine::AesXtsKey*>(handle);
    return xtsengine::crypt(*k, encrypt != 0, first_unit, n_units, unit_bytes, in, out) ? 1 : 0;
}

int ve_dis_xts_crypt_with_tweak(const void* handle, int encrypt,
                                const uint8_t tweak[16], size_t unit_bytes,
                                const uint8_t* in, uint8_t* out) {
    if (!handle) return 0;
    const auto* k = static_cast<const xtsengine::AesXtsKey*>(handle);
    return xtsengine::cryptWithTweak(*k, encrypt != 0, tweak, unit_bytes, in, out) ? 1 : 0;
}

}  // extern "C"
