#pragma once
#include "cipher_shim.h"
#include "xts_engine.h"
#include <cstddef>
#include <cstdint>
#include <array>


static constexpr int kMaxCascadeLayers = 3;

struct CascadeSpec {
    int layerCount;
    std::array<CipherId, kMaxCascadeLayers> layers;
};

enum class CascadeId : uint8_t {
    kAes,
    kSerpent,
    kTwofish,
    kAesTwofish,
    kSerpentAes,
    kTwofishSerpent,
    kAesTwofishSerpent,
    kSerpentTwofishAes,
    kCamellia,
    kKuznyechik,
    kCamelliaKuznyechik,
    kCamelliaSerpent,
    kKuznyechikAes,
    kKuznyechikSerpentCamellia,
    kKuznyechikTwofish,
};

CascadeSpec cascadeSpecFor(CascadeId id);
struct XtsLayerKey {
    BlockCipherContext dataKeyEnc;
    BlockCipherContext dataKeyDec;
    BlockCipherContext tweakKey;
    // AES layers also carry a key for the bulk engine (crypto/xts_engine.h). Whoever sets the three contexts above
    // for an AES layer may set this too; while aesReady is false the generic one-block-at-a-time path is used.
    xtsengine::AesXtsKey aes;
    bool aesReady = false;
};


struct CascadeContext {
    CascadeId id;
    int layerCount;
    std::array<XtsLayerKey, kMaxCascadeLayers> layers;

    bool initialized = false;
};


bool cascadeSetKeys(CascadeContext& ctx, CascadeId id,
                     const unsigned char* keyMaterial, size_t keyMaterialLen);

void cascadeEncryptSector(const CascadeContext& ctx, uint64_t sectorNumber,
                           const unsigned char in[512], unsigned char out[512]);
void cascadeDecryptSector(const CascadeContext& ctx, uint64_t sectorNumber,
                           const unsigned char in[512], unsigned char out[512]);

// The same for `count` consecutive 512-byte sectors (sector numbers firstSector, firstSector+1, ...). This is the
// fast entry point: AES layers run through the bulk engine and cascades run layer by layer over cache-sized tiles
// instead of one 16-byte block at a time. `in` may equal `out` exactly (partial overlap is not allowed). Safe to call
// concurrently on the same context. Results are bit-for-bit what the per-sector functions produce.
void cascadeEncryptSectors(const CascadeContext& ctx, uint64_t firstSector, size_t count,
                            const unsigned char* in, unsigned char* out);
void cascadeDecryptSectors(const CascadeContext& ctx, uint64_t firstSector, size_t count,
                            const unsigned char* in, unsigned char* out);

// True when every layer of the cascade runs on the bulk AES engine (a single AES layer or an AES-only context). Callers
// use it to size parallel chunks: engine-backed crypto is so fast that small reads are cheaper on one thread.
bool cascadeAllLayersBulk(const CascadeContext& ctx);

// LUKS XTS data unit helper. Unlike VeraCrypt's fixed 512-byte units, LUKS2
// may use 512..4096-byte sector sizes. [sectorNumber] is the 512-byte-based
// plain64 tweak value used by the mounted-volume path; [dataLen] is one LUKS
// data unit and must be a multiple of 16. Only single-cipher LUKS contexts
// are accepted. Returns false for invalid geometry/context.
bool cascadeCryptLuksXtsUnit(const CascadeContext& ctx, bool encrypt, uint64_t sectorNumber,
                             size_t dataLen, const unsigned char* in, unsigned char* out);
