#include "crypto/cryfs_block_cipher.h"
#include "crypto/xchacha20poly1305.h"
#include "crypto/cryfs_legacy_ciphers.h"
#include "crypto/ve_crypto.h"
#include <cstdio>
#include <cstring>
#include <mutex>

namespace {

constexpr size_t kIvSize = 16;   // == AES block size
constexpr size_t kTagSize = 16;  // GCM/Poly1305 tag size


// IV / nonce source: BoringSSL's RAND_bytes (thread-safe, per-thread CTR-DRBG seeded from the OS), so there is
// no process-wide DRBG object or mutex to serialise block writers on any more.
bool randomBytes(uint8_t* buf, size_t len) { return vecrypto::randomBytes(buf, len); }

// Index into the cryfs_legacy spec table, or -1 for the AES/XChaCha ids.
int legacyIndex(CryfsCipherId cipher) {
    const unsigned v = static_cast<unsigned>(cipher);
    const unsigned base = static_cast<unsigned>(CryfsCipherId::kLegacyBase);
    return (v >= base && v < base + cryfs_legacy::kSpecCount) ? static_cast<int>(v - base) : -1;
}

size_t keyBitsFor(CryfsCipherId cipher) {
    if (int li = legacyIndex(cipher); li >= 0) return cryfs_legacy::spec(static_cast<size_t>(li)).keyLen * 8;
    switch (cipher) {
        case CryfsCipherId::kAes256Gcm:
        case CryfsCipherId::kAes256Cfb:
        case CryfsCipherId::kXChaCha20Poly1305:
            return 256;
        case CryfsCipherId::kAes128Gcm:
        case CryfsCipherId::kAes128Cfb:
            return 128;
        default:
            return 0;
    }
}

bool isGcm(CryfsCipherId cipher) {
    return cipher == CryfsCipherId::kAes256Gcm || cipher == CryfsCipherId::kAes128Gcm;
}

bool isCfb(CryfsCipherId cipher) {
    return cipher == CryfsCipherId::kAes256Cfb || cipher == CryfsCipherId::kAes128Cfb;
}

} // namespace

CryfsCipherId cryfsCipherIdFromName(const char* name) {
    if (name == nullptr) return CryfsCipherId::kUnknown;
    if (std::strcmp(name, "aes-256-gcm") == 0) return CryfsCipherId::kAes256Gcm;
    if (std::strcmp(name, "aes-256-cfb") == 0) return CryfsCipherId::kAes256Cfb;
    if (std::strcmp(name, "aes-128-gcm") == 0) return CryfsCipherId::kAes128Gcm;
    if (std::strcmp(name, "aes-128-cfb") == 0) return CryfsCipherId::kAes128Cfb;
    if (std::strcmp(name, "xchacha20-poly1305") == 0) return CryfsCipherId::kXChaCha20Poly1305;
    int li = cryfs_legacy::findSpecIndex(name);
    if (li >= 0) return static_cast<CryfsCipherId>(static_cast<unsigned>(CryfsCipherId::kLegacyBase) + static_cast<unsigned>(li));
    return CryfsCipherId::kUnknown;
}

std::vector<uint8_t> cryfsBlockEncrypt(CryfsCipherId cipher,
                                        const uint8_t* key, size_t keyLen,
                                        const uint8_t* plaintext, size_t plaintextLen) {
    const size_t keyBits = keyBitsFor(cipher);
    if (keyBits == 0 || keyLen * 8 != keyBits) return {};

    if (cipher == CryfsCipherId::kXChaCha20Poly1305) {
        constexpr size_t kNonceLen = 24;
        constexpr size_t kTagLen = 16;
        std::vector<uint8_t> out(kNonceLen + plaintextLen + kTagLen);
        if (!randomBytes(out.data(), kNonceLen)) return {};

        bool ok = xchacha20Poly1305Seal(key, out.data(), nullptr, 0, plaintext, plaintextLen, out.data() + kNonceLen);
        if (!ok) return {};
        return out;
    }

    if (int li = legacyIndex(cipher); li >= 0) {
        const cryfs_legacy::Spec& sp = cryfs_legacy::spec(static_cast<size_t>(li));
        auto bc = cryfs_legacy::makeBlockCipher(sp.algo, key, keyLen);
        if (!bc) return {};
        std::vector<uint8_t> out(kIvSize + plaintextLen + (sp.mode == cryfs_legacy::Mode::Gcm ? kTagSize : 0));
        if (!randomBytes(out.data(), kIvSize)) return {};
        if (sp.mode == cryfs_legacy::Mode::Gcm) cryfs_legacy::gcmSeal(*bc, out.data(), plaintext, plaintextLen, out.data() + kIvSize);
        else cryfs_legacy::cfbCrypt(*bc, true, out.data(), plaintext, plaintextLen, out.data() + kIvSize);
        return out;
    }

    uint8_t iv[kIvSize];
    if (!randomBytes(iv, kIvSize)) return {};

    if (isGcm(cipher)) {
        std::vector<uint8_t> out(kIvSize + plaintextLen + kTagSize);
        std::memcpy(out.data(), iv, kIvSize);

        const bool ok = vecrypto::aesGcmSeal(key, keyLen, iv, kIvSize, nullptr, 0, plaintext, plaintextLen,
                                             out.data() + kIvSize, out.data() + kIvSize + plaintextLen);
        if (!ok) return {};
        return out;
    }

    if (isCfb(cipher)) {
        std::vector<uint8_t> out(kIvSize + plaintextLen);
        std::memcpy(out.data(), iv, kIvSize);

        vecrypto::AesKey aes;
        if (!aes.setEncrypt(key, keyLen)) return {};
        uint8_t ivCopy[kIvSize];
        std::memcpy(ivCopy, iv, kIvSize);
        size_t ivOff = 0;
        vecrypto::aesCfb128(aes, true, ivOff, ivCopy, plaintext, out.data() + kIvSize, plaintextLen);
        vecrypto::zeroize(ivCopy, sizeof(ivCopy));
        return out;
    }

    return {};
}

bool cryfsBlockDecrypt(CryfsCipherId cipher,
                        const uint8_t* key, size_t keyLen,
                        const uint8_t* ciphertext, size_t ciphertextLen,
                        std::vector<uint8_t>& out) {
    const size_t keyBits = keyBitsFor(cipher);
    if (keyBits == 0 || keyLen * 8 != keyBits) return false;

    if (cipher == CryfsCipherId::kXChaCha20Poly1305) {
        constexpr size_t kNonceLen = 24;
        constexpr size_t kTagLen = 16;
        if (ciphertextLen < kNonceLen + kTagLen) return false;

        const size_t bodyLen = ciphertextLen - kNonceLen - kTagLen;
        const uint8_t* nonce24 = ciphertext;
        const uint8_t* body = ciphertext + kNonceLen;
        const uint8_t* tag = ciphertext + kNonceLen + bodyLen;

        out.assign(bodyLen, 0);
        bool ok = xchacha20Poly1305Open(key, nonce24, nullptr, 0, body, bodyLen, tag, out.data());
        if (!ok) {
            vecrypto::zeroize(out.data(), out.size());
            out.clear();
            return false;
        }
        return true;
    }

    if (int li = legacyIndex(cipher); li >= 0) {
        const cryfs_legacy::Spec& sp = cryfs_legacy::spec(static_cast<size_t>(li));
        const bool gcm = sp.mode == cryfs_legacy::Mode::Gcm;
        const size_t overhead = kIvSize + (gcm ? kTagSize : 0);
        if (ciphertextLen < overhead) return false;
        auto bc = cryfs_legacy::makeBlockCipher(sp.algo, key, keyLen);
        if (!bc) return false;
        const size_t bodyLen = ciphertextLen - overhead;
        out.assign(bodyLen, 0);
        if (gcm) {
            if (!cryfs_legacy::gcmOpen(*bc, ciphertext, ciphertext + kIvSize, bodyLen, ciphertext + kIvSize + bodyLen, out.data())) {
                out.clear();
                return false;
            }
        } else {
            cryfs_legacy::cfbCrypt(*bc, false, ciphertext, ciphertext + kIvSize, bodyLen, out.data());
        }
        return true;
    }

    if (isGcm(cipher)) {
        if (ciphertextLen < kIvSize + kTagSize) return false;
        const size_t bodyLen = ciphertextLen - kIvSize - kTagSize;
        out.assign(bodyLen, 0);

        const bool ok = vecrypto::aesGcmOpen(key, keyLen, ciphertext, kIvSize, nullptr, 0, ciphertext + kIvSize,
                                             bodyLen, ciphertext + kIvSize + bodyLen, out.data());
        if (!ok) {
            vecrypto::zeroize(out.data(), out.size());
            out.clear();
            return false;
        }
        return true;
    }

    if (isCfb(cipher)) {
        if (ciphertextLen < kIvSize) return false;
        const size_t bodyLen = ciphertextLen - kIvSize;
        out.assign(bodyLen, 0);

        vecrypto::AesKey aes;
        if (!aes.setEncrypt(key, keyLen)) {
            out.clear();
            return false;
        }
        uint8_t ivCopy[kIvSize];
        std::memcpy(ivCopy, ciphertext, kIvSize);
        size_t ivOff = 0;
        vecrypto::aesCfb128(aes, false, ivOff, ivCopy, ciphertext + kIvSize, out.data(), bodyLen);
        vecrypto::zeroize(ivCopy, sizeof(ivCopy));
        return true;
    }

    return false;
}

int cryfsCipherKeyBytes(CryfsCipherId cipher) { return static_cast<int>(keyBitsFor(cipher) / 8); }

long cryfsCipherOverheadBytes(CryfsCipherId cipher) {
    if (int li = legacyIndex(cipher); li >= 0) return kIvSize + (cryfs_legacy::spec(static_cast<size_t>(li)).mode == cryfs_legacy::Mode::Gcm ? kTagSize : 0);
    if (isGcm(cipher)) return kIvSize + kTagSize;
    if (isCfb(cipher)) return kIvSize;
    if (cipher == CryfsCipherId::kXChaCha20Poly1305) return 24 + 16;
    return -1;
}

long cryfsBlockCleartextSize(CryfsCipherId cipher, size_t ciphertextLen) {
    if (int li = legacyIndex(cipher); li >= 0) {
        const size_t overhead = static_cast<size_t>(cryfsCipherOverheadBytes(cipher));
        return ciphertextLen < overhead ? -1 : static_cast<long>(ciphertextLen - overhead);
    }
    if (isGcm(cipher)) {
        if (ciphertextLen < kIvSize + kTagSize) return -1;
        return static_cast<long>(ciphertextLen - kIvSize - kTagSize);
    }
    if (isCfb(cipher)) {
        if (ciphertextLen < kIvSize) return -1;
        return static_cast<long>(ciphertextLen - kIvSize);
    }
    if (cipher == CryfsCipherId::kXChaCha20Poly1305) {
        if (ciphertextLen < 24 + 16) return -1;
        return static_cast<long>(ciphertextLen - 24 - 16);
    }
    return -1;
}

struct CryfsBlockCipher::Impl {
    CryfsCipherId cipher;
    std::vector<uint8_t> key;
    vecrypto::AesKey aesKey;
    vecrypto::XChaCha20Poly1305Ctx xchacha;   // immutable after init; safe for concurrent seal/open
    mutable std::mutex gcmMu;
    mutable std::vector<std::unique_ptr<vecrypto::AesGcmCtx>> gcmPool;

    Impl(CryfsCipherId c, const uint8_t* k, size_t kl) : cipher(c) {
        const size_t keyBits = keyBitsFor(cipher);
        if (keyBits == 0 || kl * 8 != keyBits || !k) {
            cipher = CryfsCipherId::kUnknown;
            return;
        }
        key.assign(k, k + kl);
        if (isCfb(cipher)) {
            if (!aesKey.setEncrypt(k, kl)) cipher = CryfsCipherId::kUnknown;
        } else if (cipher == CryfsCipherId::kXChaCha20Poly1305) {
            if (!xchacha.init(k)) cipher = CryfsCipherId::kUnknown;
        } else if (isGcm(cipher)) {
            auto ctx = std::make_unique<vecrypto::AesGcmCtx>();
            if (!ctx->init(k, kl)) cipher = CryfsCipherId::kUnknown;
            else gcmPool.push_back(std::move(ctx));
        }
    }

    ~Impl() {
        if (!key.empty()) vecrypto::zeroize(key.data(), key.size());
    }

    std::unique_ptr<vecrypto::AesGcmCtx> acquireGcm() const {
        {
            std::lock_guard<std::mutex> lock(gcmMu);
            if (!gcmPool.empty()) {
                auto c = std::move(gcmPool.back());
                gcmPool.pop_back();
                return c;
            }
        }
        auto c = std::make_unique<vecrypto::AesGcmCtx>();
        if (!c->init(key.data(), key.size())) return nullptr;
        return c;
    }

    void releaseGcm(std::unique_ptr<vecrypto::AesGcmCtx> c) const {
        if (!c) return;
        std::lock_guard<std::mutex> lock(gcmMu);
        if (gcmPool.size() < 16) gcmPool.push_back(std::move(c));
    }
};

CryfsBlockCipher::CryfsBlockCipher(CryfsCipherId cipher, const uint8_t* key, size_t keyLen)
    : impl_(std::make_unique<Impl>(cipher, key, keyLen)) {}

CryfsBlockCipher::~CryfsBlockCipher() = default;

bool CryfsBlockCipher::ready() const { return impl_->cipher != CryfsCipherId::kUnknown; }

std::vector<uint8_t> CryfsBlockCipher::encryptWithPrefix(const uint8_t* prefix, size_t prefixLen,
                                                         const uint8_t* plaintext, size_t plaintextLen) const {
    const CryfsCipherId cipher = impl_->cipher;
    if (cipher == CryfsCipherId::kUnknown) return {};

    if (cipher == CryfsCipherId::kXChaCha20Poly1305) {
        constexpr size_t kNonceLen = 24;
        std::vector<uint8_t> out(prefixLen + kNonceLen + plaintextLen + kTagSize);
        if (prefixLen > 0) std::memcpy(out.data(), prefix, prefixLen);
        uint8_t* dst = out.data() + prefixLen;
        if (!randomBytes(dst, kNonceLen)) return {};
        if (!impl_->xchacha.seal(dst, nullptr, 0, plaintext, plaintextLen,
                                 dst + kNonceLen, dst + kNonceLen + plaintextLen)) {
            return {};
        }
        return out;
    }

    if (isGcm(cipher)) {
        std::vector<uint8_t> out(prefixLen + kIvSize + plaintextLen + kTagSize);
        if (prefixLen > 0) std::memcpy(out.data(), prefix, prefixLen);
        uint8_t* dst = out.data() + prefixLen;
        if (!randomBytes(dst, kIvSize)) return {};
        auto ctx = impl_->acquireGcm();
        if (!ctx) return {};
        const bool ok = ctx->seal(dst, kIvSize, nullptr, 0, plaintext, plaintextLen,
                                  dst + kIvSize, dst + kIvSize + plaintextLen);
        impl_->releaseGcm(std::move(ctx));
        if (!ok) return {};
        return out;
    }

    if (isCfb(cipher)) {
        std::vector<uint8_t> out(prefixLen + kIvSize + plaintextLen);
        if (prefixLen > 0) std::memcpy(out.data(), prefix, prefixLen);
        uint8_t* dst = out.data() + prefixLen;
        if (!randomBytes(dst, kIvSize)) return {};
        uint8_t ivCopy[kIvSize];
        std::memcpy(ivCopy, dst, kIvSize);
        size_t ivOff = 0;
        vecrypto::aesCfb128(impl_->aesKey, true, ivOff, ivCopy, plaintext, dst + kIvSize, plaintextLen);
        vecrypto::zeroize(ivCopy, sizeof(ivCopy));
        return out;
    }

    auto enc = cryfsBlockEncrypt(cipher, impl_->key.data(), impl_->key.size(), plaintext, plaintextLen);
    if (enc.empty()) return {};
    if (prefixLen == 0) return enc;
    std::vector<uint8_t> out(prefixLen + enc.size());
    std::memcpy(out.data(), prefix, prefixLen);
    std::memcpy(out.data() + prefixLen, enc.data(), enc.size());
    return out;
}

bool CryfsBlockCipher::decrypt(const uint8_t* ciphertext, size_t ciphertextLen, std::vector<uint8_t>& out) const {
    const CryfsCipherId cipher = impl_->cipher;
    if (cipher == CryfsCipherId::kUnknown) return false;

    if (cipher == CryfsCipherId::kXChaCha20Poly1305) {
        constexpr size_t kNonceLen = 24;
        if (ciphertextLen < kNonceLen + kTagSize) return false;
        const size_t bodyLen = ciphertextLen - kNonceLen - kTagSize;
        out.resize(bodyLen);
        if (!impl_->xchacha.open(ciphertext, nullptr, 0, ciphertext + kNonceLen, bodyLen,
                                 ciphertext + kNonceLen + bodyLen, out.data())) {
            if (!out.empty()) vecrypto::zeroize(out.data(), out.size());
            out.clear();
            return false;
        }
        return true;
    }

    if (isGcm(cipher)) {
        if (ciphertextLen < kIvSize + kTagSize) return false;
        const size_t bodyLen = ciphertextLen - kIvSize - kTagSize;
        out.resize(bodyLen);
        auto ctx = impl_->acquireGcm();
        if (!ctx) {
            out.clear();
            return false;
        }
        const bool ok = ctx->open(ciphertext, kIvSize, nullptr, 0, ciphertext + kIvSize, bodyLen,
                                  ciphertext + kIvSize + bodyLen, out.data());
        impl_->releaseGcm(std::move(ctx));
        if (!ok) {
            if (!out.empty()) vecrypto::zeroize(out.data(), out.size());
            out.clear();
            return false;
        }
        return true;
    }

    if (isCfb(cipher)) {
        if (ciphertextLen < kIvSize) return false;
        const size_t bodyLen = ciphertextLen - kIvSize;
        out.resize(bodyLen);
        uint8_t ivCopy[kIvSize];
        std::memcpy(ivCopy, ciphertext, kIvSize);
        size_t ivOff = 0;
        vecrypto::aesCfb128(impl_->aesKey, false, ivOff, ivCopy, ciphertext + kIvSize, out.data(), bodyLen);
        vecrypto::zeroize(ivCopy, sizeof(ivCopy));
        return true;
    }

    return cryfsBlockDecrypt(cipher, impl_->key.data(), impl_->key.size(), ciphertext, ciphertextLen, out);
}