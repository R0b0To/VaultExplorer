#include "cascade.h"
#include "cipher_shim.h"
#include "ve_crypto.h"
#include "xts_engine.h"
#include <cstring>
#include <algorithm>

CascadeSpec cascadeSpecFor(CascadeId id) {
    CascadeSpec spec;
    spec.layerCount = 0;
    spec.layers.fill(CipherId::kAes);
    
    if (id == CascadeId::kAes) {
        spec.layerCount = 1;
        spec.layers[0] = CipherId::kAes;
    } else if (id == CascadeId::kSerpent) {
        spec.layerCount = 1;
        spec.layers[0] = CipherId::kSerpent;
    } else if (id == CascadeId::kTwofish) {
        spec.layerCount = 1;
        spec.layers[0] = CipherId::kTwofish;
    } else if (id == CascadeId::kAesTwofish) {
        spec.layerCount = 2;
        spec.layers[0] = CipherId::kAes;
        spec.layers[1] = CipherId::kTwofish;
    } else if (id == CascadeId::kSerpentAes) {
        spec.layerCount = 2;
        spec.layers[0] = CipherId::kSerpent;
        spec.layers[1] = CipherId::kAes;
    } else if (id == CascadeId::kTwofishSerpent) {
        spec.layerCount = 2;
        spec.layers[0] = CipherId::kTwofish;
        spec.layers[1] = CipherId::kSerpent;
    } else if (id == CascadeId::kAesTwofishSerpent) {
        spec.layerCount = 3;
        spec.layers[0] = CipherId::kAes;
        spec.layers[1] = CipherId::kTwofish;
        spec.layers[2] = CipherId::kSerpent;
    } else if (id == CascadeId::kSerpentTwofishAes) {
        spec.layerCount = 3;
        spec.layers[0] = CipherId::kSerpent;
        spec.layers[1] = CipherId::kTwofish;
        spec.layers[2] = CipherId::kAes;
    } else if (id == CascadeId::kCamellia) {
        spec.layerCount = 1;
        spec.layers[0] = CipherId::kCamellia;
    } else if (id == CascadeId::kKuznyechik) {
        spec.layerCount = 1;
        spec.layers[0] = CipherId::kKuznyechik;
    } else if (id == CascadeId::kCamelliaKuznyechik) {
        spec.layerCount = 2;
        spec.layers[0] = CipherId::kCamellia;
        spec.layers[1] = CipherId::kKuznyechik;
    } else if (id == CascadeId::kCamelliaSerpent) {
        spec.layerCount = 2;
        spec.layers[0] = CipherId::kCamellia;
        spec.layers[1] = CipherId::kSerpent;
    } else if (id == CascadeId::kKuznyechikAes) {
        spec.layerCount = 2;
        spec.layers[0] = CipherId::kKuznyechik;
        spec.layers[1] = CipherId::kAes;
    } else if (id == CascadeId::kKuznyechikSerpentCamellia) {
        spec.layerCount = 3;
        spec.layers[0] = CipherId::kKuznyechik;
        spec.layers[1] = CipherId::kSerpent;
        spec.layers[2] = CipherId::kCamellia;
    } else if (id == CascadeId::kKuznyechikTwofish) {
        spec.layerCount = 2;
        spec.layers[0] = CipherId::kKuznyechik;
        spec.layers[1] = CipherId::kTwofish;
    }
    return spec;
}

bool cascadeSetKeys(CascadeContext& ctx, CascadeId id,
                     const unsigned char* keyMaterial, size_t keyMaterialLen) {
    ctx.id = id;
    CascadeSpec spec = cascadeSpecFor(id);
    ctx.layerCount = spec.layerCount;

    if (ctx.layerCount <= 0) {
        ctx.initialized = false;
        return false;
    }

    const size_t bytesPerLayer = 64;
    const size_t cipherKeyBytes = bytesPerLayer / 2;

    if (keyMaterialLen < static_cast<size_t>(ctx.layerCount) * bytesPerLayer) {
        return false;
    }

    const unsigned char* dataKeysBase  = keyMaterial;
    const unsigned char* tweakKeysBase = keyMaterial + static_cast<size_t>(ctx.layerCount) * cipherKeyBytes;

    for (int i = 0; i < ctx.layerCount; i++) {
        CipherId cipher = spec.layers[i];
        int vcIndex = ctx.layerCount - 1 - i;
        
        const unsigned char* dataKey  = dataKeysBase  + vcIndex * cipherKeyBytes;
        const unsigned char* tweakKey = tweakKeysBase + vcIndex * cipherKeyBytes;

        if (!blockCipherSetKey(ctx.layers[i].dataKeyEnc, cipher, dataKey, cipherKeyBytes)) return false;
        if (!blockCipherSetKey(ctx.layers[i].dataKeyDec, cipher, dataKey, cipherKeyBytes)) return false;
        if (!blockCipherSetKey(ctx.layers[i].tweakKey, cipher, tweakKey, cipherKeyBytes)) return false;

        // AES layers also get a key for the bulk engine (data key || tweak key, as XTS defines it).
        ctx.layers[i].aesReady = false;
        if (cipher == CipherId::kAes) {
            unsigned char xtsKey[2 * 32];
            std::memcpy(xtsKey, dataKey, cipherKeyBytes);
            std::memcpy(xtsKey + cipherKeyBytes, tweakKey, cipherKeyBytes);
            ctx.layers[i].aesReady = xtsengine::setKey(ctx.layers[i].aes, xtsKey, sizeof(xtsKey));
            vecrypto::zeroize(xtsKey, sizeof(xtsKey));
        }
    }

    ctx.initialized = true;
    return true;
}

namespace {

constexpr size_t kSector = 512;

// Sectors per tile. A cascade runs every layer over one tile before moving to the next, so the tile stays in L1/L2
// between layers instead of being streamed through memory once per layer.
constexpr size_t kTileSectors = 32;   // 16 KiB

// Scalar tweak update (multiplication by alpha in GF(2^128), little-endian), without a secret-dependent branch.
inline void mulAlpha(unsigned char T[16]) {
    uint64_t lo, hi;
    std::memcpy(&lo, T, 8);
    std::memcpy(&hi, T + 8, 8);
    const uint64_t carryLo = lo >> 63;
    const uint64_t carryHi = hi >> 63;
    lo = (lo << 1) ^ (0x87 & (0 - carryHi));
    hi = (hi << 1) | carryLo;
    std::memcpy(T, &lo, 8);
    std::memcpy(T + 8, &hi, 8);
}

// One XTS data unit of any block cipher, one 16-byte block at a time. Each block is read before it is written, so
// `in` may equal `out`. [tweakValue] is the unit number that becomes the (little-endian) tweak.
void genericUnit(const XtsLayerKey& layer, bool encrypt, uint64_t tweakValue, size_t unitBytes,
                 const unsigned char* in, unsigned char* out) {
    unsigned char tweakBuf[16] = {0};
    std::memcpy(tweakBuf, &tweakValue, 8);
    unsigned char T[16], tmp[16];
    blockCipherEncryptBlock(layer.tweakKey, tweakBuf, T);
    for (size_t off = 0; off < unitBytes; off += 16) {
        for (int j = 0; j < 16; j++) tmp[j] = in[off + j] ^ T[j];
        if (encrypt) blockCipherEncryptBlock(layer.dataKeyEnc, tmp, tmp);
        else blockCipherDecryptBlock(layer.dataKeyDec, tmp, tmp);
        for (int j = 0; j < 16; j++) out[off + j] = tmp[j] ^ T[j];
        mulAlpha(T);
    }
    vecrypto::zeroize(tmp, sizeof(tmp));
    vecrypto::zeroize(T, sizeof(T));
}

// One layer over `count` consecutive units of `unitBytes` each.
void layerPass(const XtsLayerKey& layer, bool encrypt, uint64_t firstUnit, size_t count, size_t unitBytes,
               const unsigned char* in, unsigned char* out) {
    if (layer.aesReady && xtsengine::crypt(layer.aes, encrypt, firstUnit, count, unitBytes, in, out)) return;
    for (size_t i = 0; i < count; i++)
        genericUnit(layer, encrypt, firstUnit + i, unitBytes, in + i * unitBytes, out + i * unitBytes);
}

void cryptSectors(const CascadeContext& ctx, bool encrypt, uint64_t firstSector, size_t count,
                  const unsigned char* in, unsigned char* out) {
    if (!ctx.initialized || ctx.layerCount <= 0 || count == 0 || !in || !out) return;
    if (ctx.layerCount == 1) {
        // Single layer has no inter-layer cache reuse: hand the whole run to layerPass in one call.
        layerPass(ctx.layers[0], encrypt, firstSector, count, kSector, in, out);
        return;
    }
    for (size_t s = 0; s < count; s += kTileSectors) {
        const size_t n = std::min(kTileSectors, count - s);
        const unsigned char* src = in + s * kSector;
        unsigned char* dst = out + s * kSector;
        // VeraCrypt cascades: decrypt applies the layers first to last, encrypt last to first; each layer is a
        // complete XTS pass over the unit with its own keys.
        if (encrypt) {
            for (int i = ctx.layerCount - 1; i >= 0; i--) {
                layerPass(ctx.layers[i], true, firstSector + s, n, kSector, src, dst);
                src = dst;
            }
        } else {
            for (int i = 0; i < ctx.layerCount; i++) {
                layerPass(ctx.layers[i], false, firstSector + s, n, kSector, src, dst);
                src = dst;
            }
        }
    }
}

}  // namespace

void cascadeEncryptSectors(const CascadeContext& ctx, uint64_t firstSector, size_t count,
                            const unsigned char* in, unsigned char* out) {
    cryptSectors(ctx, true, firstSector, count, in, out);
}

void cascadeDecryptSectors(const CascadeContext& ctx, uint64_t firstSector, size_t count,
                            const unsigned char* in, unsigned char* out) {
    cryptSectors(ctx, false, firstSector, count, in, out);
}

void cascadeEncryptSector(const CascadeContext& ctx, uint64_t sectorNumber,
                           const unsigned char in[512], unsigned char out[512]) {
    cryptSectors(ctx, true, sectorNumber, 1, in, out);
}

void cascadeDecryptSector(const CascadeContext& ctx, uint64_t sectorNumber,
                           const unsigned char in[512], unsigned char out[512]) {
    cryptSectors(ctx, false, sectorNumber, 1, in, out);
}

bool cascadeAllLayersBulk(const CascadeContext& ctx) {
    if (!ctx.initialized || ctx.layerCount <= 0) return false;
    for (int i = 0; i < ctx.layerCount; i++)
        if (!ctx.layers[i].aesReady) return false;
    return true;
}

bool cascadeCryptLuksXtsUnit(const CascadeContext& ctx, bool encrypt, uint64_t sectorNumber,
                             size_t dataLen, const unsigned char* in, unsigned char* out) {
    if (!ctx.initialized || ctx.layerCount != 1 || !in || !out ||
        dataLen < 16 || dataLen % 16 != 0) return false;
    layerPass(ctx.layers[0], encrypt, sectorNumber, 1, dataLen, in, out);
    return true;
}
