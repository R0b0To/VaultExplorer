// Internal to crypto/xts_engine*.cpp.
#pragma once

#include "crypto/xts_engine.h"

#if defined(__x86_64__) || defined(_M_X64) || defined(__i386__) || defined(_M_IX86)
#define VE_XTS_X86 1
#endif
#if defined(__aarch64__) || defined(_M_ARM64)
#define VE_XTS_ARM64 1
#endif

namespace xtsengine {
namespace detail {

using RangeFn = void (*)(const AesXtsKey&, bool encrypt, uint64_t firstUnit, uint64_t stride, size_t nUnits,
                         size_t unitBytes, const uint8_t* in, uint8_t* out);
using TweakFn = void (*)(const AesXtsKey&, bool encrypt, const uint8_t tweak[16], size_t unitBytes, const uint8_t* in,
                         uint8_t* out);

struct Ops {
    Kernel kernel;
    RangeFn range;
    TweakFn tweak;
};

const Ops* portableOps();

// Fills k.enc / k.dec / k.tw from the two key halves using the CPU's own AES instructions (no table lookups).
// Returns false if this build / CPU has no such expansion.
bool hwExpandKeys(AesXtsKey& k, const uint8_t* dataKey, const uint8_t* tweakKey, size_t halfLen);

#if defined(VE_XTS_X86)
bool x86Supported(Kernel k);
const Ops* x86Ops(Kernel k);
bool x86ExpandKeys(AesXtsKey& k, const uint8_t* dataKey, const uint8_t* tweakKey, size_t halfLen);
// True when 512-bit VAES is expected to beat 256-bit VAES on this CPU (no AVX-512 frequency penalty to worry about).
bool x86Prefers512();
#endif
#if defined(VE_XTS_ARM64)
bool armSupported();
const Ops* armOps();
bool armExpandKeys(AesXtsKey& k, const uint8_t* dataKey, const uint8_t* tweakKey, size_t halfLen);
#endif

}  // namespace detail
}  // namespace xtsengine
