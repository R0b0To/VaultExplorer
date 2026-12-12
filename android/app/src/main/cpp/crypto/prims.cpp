#include "prims.h"

#include "crypto/ve_crypto.h"

#include <cstring>

namespace prims {

namespace {

bool hashOf(Hash h, vecrypto::Hash& out) {
    switch (h) {
        case Hash::Sha1: out = vecrypto::Hash::Sha1; return true;
        case Hash::Sha256: out = vecrypto::Hash::Sha256; return true;
        case Hash::Sha512: out = vecrypto::Hash::Sha512; return true;
    }
    return false;
}

void wipe(Bytes& b) {
    if (!b.empty()) vecrypto::zeroize(b.data(), b.size());
}

struct Failed {
    Bytes& out;
    bool done = false;
    explicit Failed(Bytes& o) : out(o) { out.clear(); }
    // Leaves `out` empty (and wiped) unless success() was called.
    ~Failed() {
        if (!done) {
            wipe(out);
            out.clear();
        }
    }
    bool success() {
        done = true;
        return true;
    }
};

constexpr size_t kTag = 16;
constexpr size_t kBlock = 16;

bool validAesKey(size_t len, bool allow192) { return len == 16 || len == 32 || (allow192 && len == 24); }

}  // namespace

bool parseHash(std::string_view s, Hash& out) {
    if (s == "sha1") out = Hash::Sha1;
    else if (s == "sha256") out = Hash::Sha256;
    else if (s == "sha512") out = Hash::Sha512;
    else return false;
    return true;
}

bool hmac(Hash h, const uint8_t* key, size_t keyLen, const uint8_t* data, size_t dataLen, Bytes& out) {
    Failed f(out);
    if (!key || keyLen == 0) return false;
    if (!data && dataLen != 0) return false;
    vecrypto::Hash vh;
    if (!hashOf(h, vh)) return false;
    Bytes mac(vecrypto::hashSize(vh));
    vecrypto::hmac(vh, key, keyLen, data, dataLen, mac.data());
    out = std::move(mac);
    return f.success();
}

bool pbkdf2(Hash h, const uint8_t* pw, size_t pwLen, const uint8_t* salt, size_t saltLen, uint32_t iterations,
            size_t outLen, Bytes& out) {
    Failed f(out);
    if (!salt || saltLen == 0 || iterations == 0 || outLen == 0 || outLen > 0xFFFFFFFFu) return false;
    if (!pw && pwLen != 0) return false;
    vecrypto::Hash vh;
    if (!hashOf(h, vh)) return false;
    Bytes dk(outLen);
    if (!vecrypto::pbkdf2(vh, pw, pwLen, salt, saltLen, iterations, dk.data(), outLen)) {
        wipe(dk);
        return false;
    }
    out = std::move(dk);
    return f.success();
}

bool aesGcmSeal(const uint8_t* key, size_t keyLen, const uint8_t* iv, size_t ivLen, const uint8_t* aad, size_t aadLen,
                const uint8_t* pt, size_t ptLen, Bytes& out) {
    Failed f(out);
    if (!key || !validAesKey(keyLen, false) || !iv || ivLen == 0) return false;
    if ((!aad && aadLen != 0) || (!pt && ptLen != 0)) return false;
    Bytes buf(ptLen + kTag);
    if (!vecrypto::aesGcmSeal(key, keyLen, iv, ivLen, aad, aadLen, pt, ptLen, buf.data(), buf.data() + ptLen)) {
        wipe(buf);
        return false;
    }
    out = std::move(buf);
    return f.success();
}

bool aesGcmOpen(const uint8_t* key, size_t keyLen, const uint8_t* iv, size_t ivLen, const uint8_t* aad, size_t aadLen,
                const uint8_t* ctAndTag, size_t ctLen, Bytes& out) {
    Failed f(out);
    if (!key || !validAesKey(keyLen, false) || !iv || ivLen == 0 || !ctAndTag || ctLen < kTag) return false;
    if (!aad && aadLen != 0) return false;
    const size_t ptLen = ctLen - kTag;
    Bytes pt(ptLen);
    // aesGcmOpen compares the tag in constant time and wipes the output itself when it does not match.
    if (!vecrypto::aesGcmOpen(key, keyLen, iv, ivLen, aad, aadLen, ctAndTag, ptLen, ctAndTag + ptLen, pt.data())) {
        wipe(pt);
        return false;
    }
    out = std::move(pt);
    return f.success();
}

namespace {

bool cbc(bool encrypt, const uint8_t* key, size_t keyLen, const uint8_t* iv, size_t ivLen, const uint8_t* in,
         size_t inLen, Bytes& out) {
    Failed f(out);
    if (!key || !validAesKey(keyLen, true) || !iv || ivLen != kBlock) return false;
    if (!in && inLen != 0) return false;
    if (!encrypt && (inLen == 0 || inLen % kBlock != 0)) return false;

    vecrypto::AesKey k;
    if (!(encrypt ? k.setEncrypt(key, keyLen) : k.setDecrypt(key, keyLen))) return false;
    uint8_t chain[kBlock];
    std::memcpy(chain, iv, kBlock);

    Bytes buf;
    if (encrypt) {
        // PKCS#7: always 1..16 bytes of padding, each holding the pad length.
        const size_t padLen = kBlock - (inLen % kBlock);
        buf.assign(inLen + padLen, static_cast<uint8_t>(padLen));
        if (inLen != 0) std::memcpy(buf.data(), in, inLen);
        vecrypto::aesCbc(k, true, chain, buf.data(), buf.data(), buf.size());
    } else {
        buf.resize(inLen);
        vecrypto::aesCbc(k, false, chain, in, buf.data(), inLen);
        // Validate and strip the padding without branching on its value: a decryption oracle must not learn
        // which byte of the padding was wrong.
        const uint8_t padLen = buf[inLen - 1];
        size_t bad = (padLen == 0) | (padLen > kBlock);
        for (size_t i = 0; i < kBlock; ++i) {
            const size_t inPad = i < padLen;   // byte at inLen-1-i is inside the claimed padding
            const uint8_t b = inLen > i ? buf[inLen - 1 - i] : 0;
            bad |= inPad & (b != padLen);
        }
        if (bad != 0) {
            wipe(buf);   // the plaintext was written before the padding check failed
            vecrypto::zeroize(chain, sizeof(chain));
            return false;
        }
        buf.resize(inLen - padLen);
    }
    vecrypto::zeroize(chain, sizeof(chain));
    out = std::move(buf);
    return f.success();
}

}  // namespace

bool aesCbcEncrypt(const uint8_t* key, size_t keyLen, const uint8_t* iv, size_t ivLen, const uint8_t* pt, size_t ptLen,
                   Bytes& out) {
    return cbc(true, key, keyLen, iv, ivLen, pt, ptLen, out);
}

bool aesCbcDecrypt(const uint8_t* key, size_t keyLen, const uint8_t* iv, size_t ivLen, const uint8_t* ct, size_t ctLen,
                   Bytes& out) {
    return cbc(false, key, keyLen, iv, ivLen, ct, ctLen, out);
}

}  // namespace prims
