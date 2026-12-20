#pragma once
// Shared building blocks for WRITING VeraCrypt volume headers: container
// creation, USB creation, composite creation, password change and the
// "restore header from embedded backup" repair. Header-only so it can be
// unit-tested on the host (containers/test/vc_header_build_test.cpp).
//
// Two things every writer used to get wrong, now done in exactly one place:
//
//  1. The fixed preamble. Upstream stamps header format version 5
//     (VOLUME_HEADER_VERSION) and minimum program version 0x010b
//     (TC_VOLUME_MIN_REQUIRED_PROGRAM_VERSION) into every header it writes
//     (Common/Volumes.h, Volume/VolumeHeader.cpp). This app used to write
//     format version 2 (4 sites) and required-program-version 6 (1 site).
//
//  2. Backup headers. VeraCrypt never writes the same 512 bytes twice: each
//     header copy -- primary and backup -- gets its own random salt, its own
//     header key (the KDF is re-run for the new salt) and is encrypted
//     separately (Core/VolumeCreator.cpp "Backup header", Core/CoreBase.cpp
//     ChangePassword -> Volume::ReEncryptHeader). Writing the very same sector
//     twice is a fingerprint of the container on its own, and for hidden
//     volumes the hidden slot at 64 KiB and its backup at V-64 KiB would be
//     byte-identical exactly when a hidden volume exists -- defeating the
//     plausible deniability the feature is for.
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <functional>
#include "crypto/ve_crypto.h"
#include "crypto/cascade.h"
#include "crypto/cipher_shim.h"
#include "crypto/user_entropy.h"
#include "crypto/vc_header_layout.h"
#include "crypto/xts_tweak.h"

// Defined in session/session_prepare.cpp, where it is declared with a default
// for cancelCheck. Repeated here WITHOUT the default so this header stays light
// (a later declaration may add the default; repeating it would be an error).
bool deriveHeaderKey(HashId hash,
                     const unsigned char* password, size_t passwordLen,
                     const unsigned char* salt, int clampedPim,
                     unsigned char* out, size_t outLen,
                     std::function<bool()> cancelCheck);

// Standard CRC-32 (zlib), as used for the header and key-area checksums.
inline uint32_t vcCrc32(const unsigned char* d, size_t n) {
    uint32_t c = 0xFFFFFFFFu;
    for (size_t i = 0; i < n; i++) {
        c ^= d[i];
        for (int k = 0; k < 8; k++) c = (c >> 1) ^ (0xEDB88320u & (0u - (c & 1u)));
    }
    return ~c;
}

inline void vcPutBE32(unsigned char* p, uint32_t v) {
    p[0] = static_cast<unsigned char>(v >> 24); p[1] = static_cast<unsigned char>(v >> 16);
    p[2] = static_cast<unsigned char>(v >> 8);  p[3] = static_cast<unsigned char>(v);
}

inline void vcPutBE64(unsigned char* p, uint64_t v) {
    vcPutBE32(p, static_cast<uint32_t>(v >> 32));
    vcPutBE32(p + 4, static_cast<uint32_t>(v));
}

// "VERA" + header format version + minimum program version, at the start of
// the decrypted 448-byte header body.
inline void vcStampHeaderPreamble(unsigned char* body) {
    body[0] = 'V'; body[1] = 'E'; body[2] = 'R'; body[3] = 'A';
    body[VC_HDR_OFF_VERSION]              = static_cast<unsigned char>(VC_HEADER_FORMAT_VERSION >> 8);
    body[VC_HDR_OFF_VERSION + 1]          = static_cast<unsigned char>(VC_HEADER_FORMAT_VERSION & 0xFF);
    body[VC_HDR_OFF_REQUIRED_VERSION]     = static_cast<unsigned char>(VC_MIN_PROGRAM_VERSION >> 8);
    body[VC_HDR_OFF_REQUIRED_VERSION + 1] = static_cast<unsigned char>(VC_MIN_PROGRAM_VERSION & 0xFF);
}

// What differs between the header bodies this app writes; everything else (preamble, the two CRCs, the layout)
// is fixed. A normal or outer volume leaves hiddenVolumeSize at 0 -- it must stay zero there, or the outer
// header would give away that a hidden volume exists.
struct VcHeaderFields {
    uint64_t hiddenVolumeSize = 0;   // only a hidden volume's own header sets this
    uint64_t volumeSize = 0;         // size of the data area the header describes
    uint64_t keyScopeStart = 0;      // byte offset in the container where the encrypted area starts
    uint64_t keyScopeSize = 0;
    uint32_t sectorSize = 512;
    const unsigned char* masterKey = nullptr;
    size_t masterKeyLen = 0;
};

// Builds the plaintext VC_HEADER_BODY_SIZE-byte header body (not yet encrypted): preamble, sizes, master key
// and both checksums.
inline void vcBuildHeaderBody(unsigned char* body, const VcHeaderFields& f) {
    std::memset(body, 0, VC_HEADER_BODY_SIZE);
    vcStampHeaderPreamble(body);
    vcPutBE64(body + VC_HDR_OFF_HIDDEN_VOL_SIZE, f.hiddenVolumeSize);
    vcPutBE64(body + VC_HDR_OFF_VOLUME_SIZE, f.volumeSize);
    vcPutBE64(body + VC_HDR_OFF_KEY_SCOPE_START, f.keyScopeStart);
    vcPutBE64(body + VC_HDR_OFF_KEY_SCOPE_SIZE, f.keyScopeSize);
    vcPutBE32(body + VC_HDR_OFF_SECTOR_SIZE, f.sectorSize);
    std::memcpy(body + VC_KEY_OFFSET_MASTER, f.masterKey, f.masterKeyLen);
    vcPutBE32(body + VC_HDR_OFF_KEY_CRC, vcCrc32(body + VC_KEY_OFFSET_MASTER, VC_HDR_KEY_CRC_COVERAGE_LEN));
    vcPutBE32(body + VC_HDR_OFF_HEADER_CRC, vcCrc32(body, VC_HDR_CRC_COVERAGE_LEN));
}

// XTS-encrypts a decrypted header body (VC_HEADER_BODY_SIZE bytes) in place as
// data unit 0 with [headerKey] (primary keys, then tweak keys), applying the
// cascade layers in encryption order -- the inverse of tryDecryptHeader().
inline bool vcEncryptHeaderBody(CascadeId cipher, const unsigned char* headerKey, unsigned char* body) {
    const CascadeSpec spec = cascadeSpecFor(cipher);
    CascadeContext ctx;
    if (!cascadeSetKeys(ctx, cipher, headerKey, spec.layerCount * 64)) return false;
    for (int layer = spec.layerCount - 1; layer >= 0; layer--) {
        const XtsLayerKey& lk = ctx.layers[layer];
        unsigned char T[16] = {0};
        blockCipherEncryptBlock(lk.tweakKey, T, T);
        for (int blk = 0; blk < 28; blk++) {
            unsigned char* bp = body + blk * 16;
            unsigned char tmp[16];
            for (int j = 0; j < 16; j++) tmp[j] = bp[j] ^ T[j];
            blockCipherEncryptBlock(lk.dataKeyEnc, tmp, tmp);
            for (int j = 0; j < 16; j++) bp[j] = tmp[j] ^ T[j];
            xtsMultiplyTweak(T);
        }
    }
    return true;
}

// Builds a complete VC_FULL_HEADER_SIZE header sector for the already-final
// plaintext [plainBody] (same master keys, same fields) under a FRESH random
// salt: header key = KDF(password, pim, new salt), then encrypted. Use it for
// every second copy of a header (the backup slots, a header restored from its
// backup). [password] is the effective password (keyfiles already mixed in).
inline bool vcBuildFreshlySaltedHeaderSector(const unsigned char* plainBody,
                                             CascadeId cipher, HashId hash,
                                             const unsigned char* password, size_t passwordLen,
                                             int clampedPim, unsigned char* outSector) {
    unsigned char salt[VC_SALT_SIZE];
    unsigned char headerKey[192] = {0};
    unsigned char enc[VC_HEADER_BODY_SIZE];
    bool ok = userentropy::fillRandom(salt, VC_SALT_SIZE) &&
              deriveHeaderKey(hash, password, passwordLen, salt, clampedPim,
                              headerKey, sizeof(headerKey), nullptr);
    if (ok) {
        std::memcpy(enc, plainBody, VC_HEADER_BODY_SIZE);
        ok = vcEncryptHeaderBody(cipher, headerKey, enc);
    }
    if (ok) {
        std::memcpy(outSector, salt, VC_SALT_SIZE);
        std::memcpy(outSector + VC_SALT_SIZE, enc, VC_HEADER_BODY_SIZE);
    }
    vecrypto::zeroize(headerKey, sizeof(headerKey));
    vecrypto::zeroize(enc, sizeof(enc));
    return ok;
}
