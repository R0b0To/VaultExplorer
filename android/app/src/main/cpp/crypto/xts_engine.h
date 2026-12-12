// xts_engine: bulk AES-XTS for volume encryption (VeraCrypt, LUKS, BitLocker).
//
// Why this exists: volume I/O is dominated by AES-XTS over runs of consecutive data units. Doing that one 16-byte
// block at a time through a generic block-cipher interface leaves the CPU's AES pipeline mostly idle (each block's
// 10-14 rounds are a dependent chain); keeping 8-16 independent blocks in flight is 5-15x faster. This engine takes
// a *range* of data units per call and runs a hardware kernel chosen at run time:
//
//   Kernel     requires                         blocks in flight
//   AesNi      x86 AES-NI + SSE4.1              8
//   Vaes256    x86 VAES + VPCLMULQDQ + AVX2     8  (4 x 256-bit)
//   Vaes512    x86 VAES + AVX-512F/BW/VL        16 (4 x 512-bit)
//   ArmV8      AArch64 AES instructions         8
//   Portable   anything (BoringSSL AES, one block at a time, constant-time where BoringSSL's AES is)
//
// The SIMD kernels are written with intrinsics and per-function target attributes, so they need no special compiler
// flags and no assembler (NASM/GAS), and the binary still runs on CPUs without the extension.
//
// Data format (identical to what the per-block code produced): the tweak of data unit n is
// AES_enc(tweakKey, n as a 64-bit little-endian integer || 8 zero bytes); block j of the unit uses that tweak
// multiplied by alpha^j in GF(2^128) (IEEE 1619). Unit sizes are multiples of 16 bytes; there is no ciphertext
// stealing here (disk data units are always whole blocks).
#pragma once

#include <cstddef>
#include <cstdint>

#include <openssl/aes.h>

namespace xtsengine {

enum class Kernel : uint8_t { Portable = 0, AesNi, Vaes256, Vaes512, ArmV8 };

const char* kernelName(Kernel k);
// True if this build contains the kernel and the running CPU (and OS) can execute it.
bool kernelSupported(Kernel k);
// The kernel crypt() uses right now (auto-selected on first use: the fastest supported one).
Kernel activeKernel();
// For tests and benchmarks: use `k` from now on. Returns false (and changes nothing) if it is not supported.
bool forceKernel(Kernel k);
// Back to automatic selection.
void resetKernel();

// A key for one XTS layer: the data key followed by the tweak key (32 bytes = AES-128 halves, 64 bytes = AES-256
// halves). Plain data (trivially copyable); call wipe() when done with it.
struct AesXtsKey {
    // Round keys in FIPS-197 byte order, used by the SIMD kernels. `dec` is the equivalent-inverse-cipher schedule
    // (InvMixColumns applied to the middle round keys), `tw` is the tweak key's encryption schedule.
    alignas(16) uint8_t enc[15][16];
    alignas(16) uint8_t dec[15][16];
    alignas(16) uint8_t tw[15][16];
    // Schedules for the portable kernel (and the fallback on CPUs without the extension).
    AES_KEY pData;
    AES_KEY pDec;
    AES_KEY pTweak;
    int rounds;   // 10 or 14; 0 = not set
    bool hw;      // enc/dec/tw are valid
};

// Returns false for a bad key length (anything but 32 or 64).
bool setKey(AesXtsKey& k, const uint8_t* keyMaterial, size_t keyLen);
void wipe(AesXtsKey& k);
inline bool ready(const AesXtsKey& k) { return k.rounds != 0; }

// Encrypts or decrypts `nUnits` consecutive data units of `unitBytes` bytes each; unit i has number firstUnit + i.
// unitBytes must be a non-zero multiple of 16. `in` may equal `out` exactly; partial overlap is not allowed.
// Safe to call concurrently on the same key. Returns false (writing nothing) on bad arguments.
bool crypt(const AesXtsKey& k, bool encrypt, uint64_t firstUnit, size_t nUnits, size_t unitBytes, const uint8_t* in,
           uint8_t* out);

// Same, but unit i has number firstUnit + i * unitStride (LUKS numbers its sectors in 512-byte units, so a 4096-byte
// sector advances the tweak by 8). unitStride == 1 is crypt().
bool cryptStrided(const AesXtsKey& k, bool encrypt, uint64_t firstUnit, uint64_t unitStride, size_t nUnits,
                  size_t unitBytes, const uint8_t* in, uint8_t* out);

// One data unit with an explicit 16-byte tweak value (before it is encrypted with the tweak key), for formats whose
// tweak is not a plain 64-bit unit number.
bool cryptWithTweak(const AesXtsKey& k, bool encrypt, const uint8_t tweak[16], size_t unitBytes, const uint8_t* in,
                    uint8_t* out);

}  // namespace xtsengine
