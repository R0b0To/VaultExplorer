#include "crypto/ve_crypto.h"

#include <openssl/aead.h>
#include <openssl/cipher.h>
#include <openssl/digest.h>
#include <openssl/evp.h>
#include <openssl/rand.h>

#include <algorithm>
#include <climits>

namespace vecrypto {

namespace {

const uint8_t kNone = 0;
inline const uint8_t* nonNull(const uint8_t* p) { return p ? p : &kNone; }

inline uint32_t sha3Rate(Hash h) {
    switch (h) {
        case Hash::Sha3_224: return 144;
        case Hash::Sha3_256: return 136;
        case Hash::Sha3_384: return 104;
        case Hash::Sha3_512: return 72;
        default: return 0;
    }
}

inline bool isSha3(Hash h) { return sha3Rate(h) != 0; }

// ── Keccak-f[1600] ──────────────────────────────────────────────────────────────────────────────

inline uint64_t rotl64(uint64_t x, int n) { return (x << n) | (x >> (64 - n)); }

inline uint64_t load64le(const uint8_t* p) {
    uint64_t v = 0;
    for (int i = 7; i >= 0; --i) v = (v << 8) | p[i];
    return v;
}

inline void store64le(uint8_t* p, uint64_t v) {
    for (int i = 0; i < 8; ++i) {
        p[i] = static_cast<uint8_t>(v & 0xFF);
        v >>= 8;
    }
}

void keccakF(uint64_t st[25]) {
    static const uint64_t kRc[24] = {
        0x0000000000000001ULL, 0x0000000000008082ULL, 0x800000000000808aULL, 0x8000000080008000ULL,
        0x000000000000808bULL, 0x0000000080000001ULL, 0x8000000080008081ULL, 0x8000000000008009ULL,
        0x000000000000008aULL, 0x0000000000000088ULL, 0x0000000080008009ULL, 0x000000008000000aULL,
        0x000000008000808bULL, 0x800000000000008bULL, 0x8000000000008089ULL, 0x8000000000008003ULL,
        0x8000000000008002ULL, 0x8000000000000080ULL, 0x000000000000800aULL, 0x800000008000000aULL,
        0x8000000080008081ULL, 0x8000000000008080ULL, 0x0000000080000001ULL, 0x8000000080008008ULL};
    static const int kRot[24] = {1, 3, 6, 10, 15, 21, 28, 36, 45, 55, 2, 14,
                                 27, 41, 56, 8, 25, 43, 62, 18, 39, 61, 20, 44};
    static const int kPi[24] = {10, 7, 11, 17, 18, 3, 5, 16, 8, 21, 24, 4,
                                15, 23, 19, 13, 12, 2, 20, 14, 22, 9, 6, 1};
    uint64_t bc[5];
    for (int round = 0; round < 24; ++round) {
        for (int i = 0; i < 5; ++i) bc[i] = st[i] ^ st[i + 5] ^ st[i + 10] ^ st[i + 15] ^ st[i + 20];
        for (int i = 0; i < 5; ++i) {
            const uint64_t t = bc[(i + 4) % 5] ^ rotl64(bc[(i + 1) % 5], 1);
            for (int j = 0; j < 25; j += 5) st[j + i] ^= t;
        }
        uint64_t t = st[1];
        for (int i = 0; i < 24; ++i) {
            const int j = kPi[i];
            bc[0] = st[j];
            st[j] = rotl64(t, kRot[i]);
            t = bc[0];
        }
        for (int j = 0; j < 25; j += 5) {
            for (int i = 0; i < 5; ++i) bc[i] = st[j + i];
            for (int i = 0; i < 5; ++i) st[j + i] ^= (~bc[(i + 1) % 5]) & bc[(i + 2) % 5];
        }
        st[0] ^= kRc[round];
    }
    zeroize(bc, sizeof(bc));
}

inline void keccakAbsorb(uint64_t s[25], const uint8_t* block, uint32_t rate) {
    for (uint32_t i = 0; i < rate / 8; ++i) s[i] ^= load64le(block + 8 * i);
    keccakF(s);
}

// ── AES helpers ─────────────────────────────────────────────────────────────────────────────────

inline bool validAesKeyLen(size_t n) { return n == 16 || n == 24 || n == 32; }

inline void xor16(uint8_t* dst, const uint8_t* a, const uint8_t* b) {
    uint64_t x[2], y[2];
    std::memcpy(x, a, 16);
    std::memcpy(y, b, 16);
    x[0] ^= y[0];
    x[1] ^= y[1];
    std::memcpy(dst, x, 16);
}

// Multiplies the XTS tweak by alpha in GF(2^128) (little-endian convention, IEEE 1619), without a
// secret-dependent branch.
inline void xtsMulAlpha(uint8_t t[16]) {
    const uint8_t carry = static_cast<uint8_t>(t[15] >> 7);
    for (int i = 15; i > 0; --i) t[i] = static_cast<uint8_t>((t[i] << 1) | (t[i - 1] >> 7));
    t[0] = static_cast<uint8_t>((t[0] << 1) ^ (0x87 & static_cast<uint8_t>(0 - carry)));
}


// XTS decryption of up to kXtsBatch whole blocks through ONE pipelined CBC-decrypt call. XTS decrypts every block
// independently (P_i = D(C_i ^ T_i) ^ T_i), and CBC decryption of x_i = C_i ^ T_i with a zero IV yields
// D(x_i) ^ x_(i-1), so the chaining term is cancelled afterwards. This reaches BoringSSL's multi-block hardware
// path through the public API, where a per-block AES_decrypt() loop pays a dispatch per 16 bytes.
constexpr size_t kXtsBatch = 32;

void xtsDecryptBatch(const AesKey& dec, uint8_t t[16], const uint8_t* in, uint8_t* out, size_t n) {
    uint8_t x[kXtsBatch * 16], r[kXtsBatch * 16], tw[kXtsBatch * 16];
    std::memset(x, 0, sizeof(x));   // every used block is overwritten below; this only keeps -Wmaybe-uninitialized quiet
    for (size_t i = 0; i < n; ++i) {
        std::memcpy(tw + 16 * i, t, 16);
        xor16(x + 16 * i, in + 16 * i, t);
        xtsMulAlpha(t);
    }
    uint8_t iv[16] = {0};
    AES_cbc_encrypt(x, r, n * 16, dec.raw(), iv, AES_DECRYPT);
    for (size_t i = 0; i < n; ++i) {
        uint8_t d[16];
        if (i == 0) std::memcpy(d, r, 16);
        else xor16(d, r + 16 * i, x + 16 * (i - 1));
        xor16(out + 16 * i, d, tw + 16 * i);
    }
    zeroize(x, sizeof(x));
    zeroize(r, sizeof(r));
    zeroize(tw, sizeof(tw));
}

// ── CCM core ────────────────────────────────────────────────────────────────────────────────────

struct CcmParams {
    size_t nonceLen;
    size_t tagLen;
    size_t L;   // length-field size, 15 - nonceLen
};

bool ccmParams(size_t keyLen, size_t nonceLen, size_t tagLen, size_t dataLen, CcmParams& p) {
    if (!validAesKeyLen(keyLen)) return false;
    if (nonceLen < 7 || nonceLen > 13) return false;
    if (tagLen < 4 || tagLen > 16 || (tagLen & 1)) return false;
    p.nonceLen = nonceLen;
    p.tagLen = tagLen;
    p.L = 15 - nonceLen;
    if (p.L < 8 && (static_cast<uint64_t>(dataLen) >> (8 * p.L)) != 0) return false;
    return true;
}

// CBC-MAC of NIST SP 800-38C over B0 || encoded aad || msg, each zero-padded to a block boundary.
void ccmMac(const AesKey& k, const CcmParams& p, const uint8_t* nonce, const uint8_t* aad, size_t aadLen,
            const uint8_t* msg, size_t msgLen, uint8_t mac[16]) {
    uint8_t x[16];
    uint8_t b[16] = {0};
    b[0] = static_cast<uint8_t>((aadLen ? 0x40 : 0) | (((p.tagLen - 2) / 2) << 3) | (p.L - 1));
    std::memcpy(b + 1, nonce, p.nonceLen);
    uint64_t m = static_cast<uint64_t>(msgLen);
    for (size_t i = 0; i < p.L; ++i) {
        b[15 - i] = static_cast<uint8_t>(m & 0xFF);
        m >>= 8;
    }
    k.encryptBlock(b, x);

    size_t pos = 0;
    auto feed = [&](const uint8_t* d, size_t n) {
        for (size_t i = 0; i < n; ++i) {
            x[pos++] ^= d[i];
            if (pos == 16) {
                k.encryptBlock(x, x);
                pos = 0;
            }
        }
    };
    auto flush = [&]() {
        if (pos != 0) {
            k.encryptBlock(x, x);
            pos = 0;
        }
    };

    if (aadLen != 0) {
        uint8_t hdr[10];
        size_t hl = 0;
        const uint64_t a = static_cast<uint64_t>(aadLen);
        if (a < 0xFF00ULL) {
            hdr[hl++] = static_cast<uint8_t>(a >> 8);
            hdr[hl++] = static_cast<uint8_t>(a);
        } else if (a <= 0xFFFFFFFFULL) {
            hdr[hl++] = 0xFF;
            hdr[hl++] = 0xFE;
            for (int i = 3; i >= 0; --i) hdr[hl++] = static_cast<uint8_t>(a >> (8 * i));
        } else {
            hdr[hl++] = 0xFF;
            hdr[hl++] = 0xFF;
            for (int i = 7; i >= 0; --i) hdr[hl++] = static_cast<uint8_t>(a >> (8 * i));
        }
        feed(hdr, hl);
        feed(aad, aadLen);
        flush();
    }
    feed(msg, msgLen);
    flush();
    std::memcpy(mac, x, 16);
    zeroize(x, sizeof(x));
}

// CCM counter-mode keystream: block i uses A_i = (L-1) || nonce || i (big-endian, L bytes). Block 0
// encrypts the tag; data starts at block 1.
void ccmKeystreamBlock(const AesKey& k, const CcmParams& p, const uint8_t* nonce, uint64_t counter, uint8_t out[16]) {
    uint8_t a[16] = {0};
    a[0] = static_cast<uint8_t>(p.L - 1);
    std::memcpy(a + 1, nonce, p.nonceLen);
    for (size_t i = 0; i < p.L; ++i) {
        a[15 - i] = static_cast<uint8_t>(counter & 0xFF);
        counter >>= 8;
    }
    k.encryptBlock(a, out);
}

void ccmCtr(const AesKey& k, const CcmParams& p, const uint8_t* nonce, const uint8_t* in, uint8_t* out, size_t len) {
    uint8_t s[16];
    uint64_t ctr = 1;
    for (size_t off = 0; off < len; off += 16, ++ctr) {
        ccmKeystreamBlock(k, p, nonce, ctr, s);
        const size_t n = std::min<size_t>(16, len - off);
        for (size_t i = 0; i < n; ++i) out[off + i] = static_cast<uint8_t>(in[off + i] ^ s[i]);
    }
    zeroize(s, sizeof(s));
}

// ── EVP helpers ─────────────────────────────────────────────────────────────────────────────────

const EVP_MD* nativeMd(Hash h) {
    switch (h) {
        case Hash::Md5: return EVP_md5();
        case Hash::Sha1: return EVP_sha1();
        case Hash::Sha224: return EVP_sha224();
        case Hash::Sha256: return EVP_sha256();
        case Hash::Sha384: return EVP_sha384();
        case Hash::Sha512: return EVP_sha512();
        default: return nullptr;   // SHA-3 and RIPEMD-160 have no EVP_MD in BoringSSL
    }
}

const EVP_CIPHER* gcmCipher(size_t keyLen) {
    switch (keyLen) {
        case 16: return EVP_aes_128_gcm();
        case 24: return EVP_aes_192_gcm();
        case 32: return EVP_aes_256_gcm();
        default: return nullptr;
    }
}

struct CipherCtx {
    EVP_CIPHER_CTX* c = EVP_CIPHER_CTX_new();
    ~CipherCtx() {
        if (c) EVP_CIPHER_CTX_free(c);
    }
};

// EVP's length arguments are `int`; the engine never hands the AEAD calls anything near this.
constexpr size_t kMaxEvpLen = 0x3FFFFFFF;

}  // namespace

// ── Memory / RNG ──────────────────────────────────────────────────────────────────────────────────

bool randomBytes(uint8_t* out, size_t n) {
    if (n == 0) return true;
    if (!out) return false;
    return RAND_bytes(out, n) == 1;
}

// ── Hashes ────────────────────────────────────────────────────────────────────────────────────────

size_t hashSize(Hash h) {
    switch (h) {
        case Hash::Md5: return 16;
        case Hash::Sha1: return 20;
        case Hash::Sha224: return 28;
        case Hash::Sha256: return 32;
        case Hash::Sha384: return 48;
        case Hash::Sha512: return 64;
        case Hash::Sha3_224: return 28;
        case Hash::Sha3_256: return 32;
        case Hash::Sha3_384: return 48;
        case Hash::Sha3_512: return 64;
        case Hash::Ripemd160: return 20;
    }
    return 0;
}

size_t hashBlockSize(Hash h) {
    switch (h) {
        case Hash::Md5:
        case Hash::Sha1:
        case Hash::Sha224:
        case Hash::Sha256:
        case Hash::Ripemd160: return 64;
        case Hash::Sha384:
        case Hash::Sha512: return 128;
        case Hash::Sha3_224:
        case Hash::Sha3_256:
        case Hash::Sha3_384:
        case Hash::Sha3_512: return sha3Rate(h);
    }
    return 0;
}

HashCtx::HashCtx(Hash h) : alg_(h) { reset(); }

HashCtx::~HashCtx() { zeroize(&st_, sizeof(st_)); }

void HashCtx::reset() {
    switch (alg_) {
        case Hash::Md5: MD5_Init(&st_.md5); break;
        case Hash::Sha1: SHA1_Init(&st_.sha1); break;
        case Hash::Sha224: SHA224_Init(&st_.sha256); break;
        case Hash::Sha256: SHA256_Init(&st_.sha256); break;
        case Hash::Sha384: SHA384_Init(&st_.sha512); break;
        case Hash::Sha512: SHA512_Init(&st_.sha512); break;
        case Hash::Ripemd160: RIPEMD160_Init(&st_.rmd160); break;
        case Hash::Sha3_224:
        case Hash::Sha3_256:
        case Hash::Sha3_384:
        case Hash::Sha3_512:
            std::memset(&st_.keccak, 0, sizeof(st_.keccak));
            st_.keccak.rate = sha3Rate(alg_);
            break;
    }
}

void HashCtx::update(const void* data, size_t n) {
    if (n == 0) return;
    switch (alg_) {
        case Hash::Md5: MD5_Update(&st_.md5, data, n); break;
        case Hash::Sha1: SHA1_Update(&st_.sha1, data, n); break;
        case Hash::Sha224: SHA224_Update(&st_.sha256, data, n); break;
        case Hash::Sha256: SHA256_Update(&st_.sha256, data, n); break;
        case Hash::Sha384: SHA384_Update(&st_.sha512, data, n); break;
        case Hash::Sha512: SHA512_Update(&st_.sha512, data, n); break;
        case Hash::Ripemd160: RIPEMD160_Update(&st_.rmd160, data, n); break;
        case Hash::Sha3_224:
        case Hash::Sha3_256:
        case Hash::Sha3_384:
        case Hash::Sha3_512: {
            Keccak& k = st_.keccak;
            const uint8_t* p = static_cast<const uint8_t*>(data);
            while (n > 0) {
                if (k.pos == 0 && n >= k.rate) {
                    keccakAbsorb(k.s, p, k.rate);   // whole block straight from the input
                    p += k.rate;
                    n -= k.rate;
                    continue;
                }
                const size_t take = std::min<size_t>(k.rate - k.pos, n);
                std::memcpy(k.buf + k.pos, p, take);
                k.pos += static_cast<uint32_t>(take);
                p += take;
                n -= take;
                if (k.pos == k.rate) {
                    keccakAbsorb(k.s, k.buf, k.rate);
                    k.pos = 0;
                }
            }
            break;
        }
    }
}

void HashCtx::final(uint8_t* out) {
    switch (alg_) {
        case Hash::Md5: MD5_Final(out, &st_.md5); break;
        case Hash::Sha1: SHA1_Final(out, &st_.sha1); break;
        case Hash::Sha224: SHA224_Final(out, &st_.sha256); break;
        case Hash::Sha256: SHA256_Final(out, &st_.sha256); break;
        case Hash::Sha384: SHA384_Final(out, &st_.sha512); break;
        case Hash::Sha512: SHA512_Final(out, &st_.sha512); break;
        case Hash::Ripemd160: RIPEMD160_Final(out, &st_.rmd160); break;
        case Hash::Sha3_224:
        case Hash::Sha3_256:
        case Hash::Sha3_384:
        case Hash::Sha3_512: {
            Keccak& k = st_.keccak;
            std::memset(k.buf + k.pos, 0, k.rate - k.pos);
            k.buf[k.pos] ^= 0x06;          // SHA-3 domain separation bits 01 + first pad bit
            k.buf[k.rate - 1] ^= 0x80;     // last pad bit
            keccakAbsorb(k.s, k.buf, k.rate);
            uint8_t full[200];
            for (int i = 0; i < 25; ++i) store64le(full + 8 * i, k.s[i]);
            std::memcpy(out, full, hashSize(alg_));
            zeroize(full, sizeof(full));
            zeroize(&k, sizeof(k));
            break;
        }
    }
}

void hash(Hash h, const void* data, size_t n, uint8_t* out) {
    HashCtx c(h);
    c.update(data, n);
    c.final(out);
}

// ── HMAC / PBKDF2 ─────────────────────────────────────────────────────────────────────────────────

Hmac::Hmac(Hash h, const uint8_t* key, size_t keyLen) : innerStart_(h), outerStart_(h), inner_(h) {
    const size_t block = hashBlockSize(h);
    uint8_t k0[144] = {0};
    if (keyLen > block) {
        hash(h, key, keyLen, k0);
    } else if (keyLen != 0) {
        std::memcpy(k0, key, keyLen);
    }
    uint8_t pad[144];
    for (size_t i = 0; i < block; ++i) pad[i] = static_cast<uint8_t>(k0[i] ^ 0x36);
    innerStart_.update(pad, block);
    for (size_t i = 0; i < block; ++i) pad[i] = static_cast<uint8_t>(k0[i] ^ 0x5c);
    outerStart_.update(pad, block);
    zeroize(k0, sizeof(k0));
    zeroize(pad, sizeof(pad));
    inner_ = innerStart_;
}

void Hmac::update(const void* data, size_t n) { inner_.update(data, n); }

void Hmac::final(uint8_t* out) {
    uint8_t tmp[64];
    inner_.final(tmp);
    HashCtx o = outerStart_;
    o.update(tmp, inner_.size());
    o.final(out);
    zeroize(tmp, sizeof(tmp));
}

void Hmac::reset() { inner_ = innerStart_; }

void hmac(Hash h, const uint8_t* key, size_t keyLen, const void* data, size_t dataLen, uint8_t* out) {
    Hmac m(h, key, keyLen);
    m.update(data, dataLen);
    m.final(out);
}

bool pbkdf2Portable(Hash h, const uint8_t* pw, size_t pwLen, const uint8_t* salt, size_t saltLen,
                    uint32_t iterations, uint8_t* out, size_t outLen) {
    if (iterations == 0 || outLen == 0 || !out) return false;
    if ((!pw && pwLen != 0) || (!salt && saltLen != 0)) return false;
    const size_t hl = hashSize(h);
    // RFC 8018: dkLen <= (2^32 - 1) * hLen.
    if (static_cast<uint64_t>(outLen) > 0xFFFFFFFFULL * hl) return false;

    Hmac prf(h, pw, pwLen);
    uint8_t u[64], t[64];
    size_t produced = 0;
    for (uint32_t block = 1; produced < outLen; ++block) {
        const uint8_t be[4] = {static_cast<uint8_t>(block >> 24), static_cast<uint8_t>(block >> 16),
                               static_cast<uint8_t>(block >> 8), static_cast<uint8_t>(block)};
        prf.reset();
        prf.update(salt, saltLen);
        prf.update(be, 4);
        prf.final(u);
        std::memcpy(t, u, hl);
        for (uint32_t i = 1; i < iterations; ++i) {
            prf.reset();
            prf.update(u, hl);
            prf.final(u);
            for (size_t j = 0; j < hl; ++j) t[j] ^= u[j];
        }
        const size_t n = std::min(hl, outLen - produced);
        std::memcpy(out + produced, t, n);
        produced += n;
    }
    zeroize(u, sizeof(u));
    zeroize(t, sizeof(t));
    return true;
}

bool pbkdf2(Hash h, const uint8_t* pw, size_t pwLen, const uint8_t* salt, size_t saltLen, uint32_t iterations,
            uint8_t* out, size_t outLen) {
    if (iterations == 0 || outLen == 0 || !out) return false;
    if ((!pw && pwLen != 0) || (!salt && saltLen != 0)) return false;
    const EVP_MD* md = nativeMd(h);
    if (!md) return pbkdf2Portable(h, pw, pwLen, salt, saltLen, iterations, out, outLen);
    return PKCS5_PBKDF2_HMAC(reinterpret_cast<const char*>(nonNull(pw)), pwLen, nonNull(salt), saltLen, iterations,
                             md, outLen, out) == 1;
}

// ── AES ───────────────────────────────────────────────────────────────────────────────────────────

bool AesKey::setEncrypt(const uint8_t* key, size_t keyLen) {
    if (!key || !validAesKeyLen(keyLen)) return false;
    return AES_set_encrypt_key(key, static_cast<unsigned>(keyLen * 8), &k_) == 0;
}

bool AesKey::setDecrypt(const uint8_t* key, size_t keyLen) {
    if (!key || !validAesKeyLen(keyLen)) return false;
    return AES_set_decrypt_key(key, static_cast<unsigned>(keyLen * 8), &k_) == 0;
}

void aesCbc(const AesKey& key, bool encrypt, uint8_t iv[kAesBlock], const uint8_t* in, uint8_t* out, size_t len) {
    if (len == 0) return;
    AES_cbc_encrypt(in, out, len, key.raw(), iv, encrypt ? AES_ENCRYPT : AES_DECRYPT);
}

void aesCfb128(const AesKey& encKey, bool encrypt, size_t& ivOff, uint8_t iv[kAesBlock], const uint8_t* in,
               uint8_t* out, size_t len) {
    if (len == 0) return;
    int num = static_cast<int>(ivOff);
    AES_cfb128_encrypt(in, out, len, encKey.raw(), iv, &num, encrypt ? AES_ENCRYPT : AES_DECRYPT);
    ivOff = static_cast<size_t>(num);
}

void aesCtr128(const AesKey& encKey, size_t& ncOff, uint8_t counter[kAesBlock], uint8_t streamBlock[kAesBlock],
               const uint8_t* in, uint8_t* out, size_t len) {
    if (len == 0) return;
    unsigned int num = static_cast<unsigned int>(ncOff);
    AES_ctr128_encrypt(in, out, len, encKey.raw(), counter, streamBlock, &num);
    ncOff = num;
}

bool AesXts::setKey(const uint8_t* key, size_t keyLen) {
    ready_ = false;
    if (!key || (keyLen != 32 && keyLen != 64)) return false;
    const size_t half = keyLen / 2;
    if (!dataEnc_.setEncrypt(key, half) || !dataDec_.setDecrypt(key, half) || !tweakEnc_.setEncrypt(key + half, half))
        return false;
    ready_ = true;
    return true;
}

bool AesXts::crypt(bool encrypt, const uint8_t tweak[kAesBlock], const uint8_t* in, uint8_t* out, size_t len) const {
    if (!ready_ || !tweak || !in || !out || len < 16) return false;
    const AesKey& k = encrypt ? dataEnc_ : dataDec_;
    auto block = [&](uint8_t b[16]) {
        if (encrypt) k.encryptBlock(b, b);
        else k.decryptBlock(b, b);
    };

    uint8_t t[16];
    tweakEnc_.encryptBlock(tweak, t);

    const size_t rem = len % 16;
    const size_t full = len / 16;
    const size_t lead = rem ? full - 1 : full;   // blocks handled without ciphertext stealing
    uint8_t x[16];
    size_t done = 0;
    if (!encrypt) {
        while (lead - done >= 4) {   // short runs are cheaper block by block
            const size_t n = std::min(kXtsBatch, lead - done);
            xtsDecryptBatch(dataDec_, t, in + 16 * done, out + 16 * done, n);
            done += n;
        }
    }
    for (size_t i = done; i < lead; ++i) {
        xor16(x, in + 16 * i, t);
        block(x);
        xor16(out + 16 * i, x, t);
        xtsMulAlpha(t);
    }

    if (rem != 0) {
        const uint8_t* inL = in + 16 * lead;    // last whole block
        const uint8_t* inP = inL + 16;          // trailing partial block
        uint8_t* outL = out + 16 * lead;
        uint8_t* outP = outL + 16;
        uint8_t t2[16];
        std::memcpy(t2, t, 16);
        xtsMulAlpha(t2);
        uint8_t a[16], b[16], c[16];
        if (encrypt) {
            xor16(x, inL, t);                    // CC = E(P[m-1], T[m-1])
            block(x);
            xor16(c, x, t);
            std::memcpy(b, inP, rem);            // PP = P[m] || tail(CC)
            std::memcpy(b + rem, c + rem, 16 - rem);
            xor16(x, b, t2);                     // C[m-1] = E(PP, T[m])
            block(x);
            xor16(a, x, t2);
            std::memcpy(outP, c, rem);           // C[m] = head(CC)
            std::memcpy(outL, a, 16);
        } else {
            xor16(x, inL, t2);                   // PP = D(C[m-1], T[m])
            block(x);
            xor16(c, x, t2);
            std::memcpy(b, inP, rem);            // CC = C[m] || tail(PP)
            std::memcpy(b + rem, c + rem, 16 - rem);
            xor16(x, b, t);                      // P[m-1] = D(CC, T[m-1])
            block(x);
            xor16(a, x, t);
            std::memcpy(outP, c, rem);           // P[m] = head(PP)
            std::memcpy(outL, a, 16);
        }
        zeroize(t2, sizeof(t2));
        zeroize(a, sizeof(a));
        zeroize(b, sizeof(b));
        zeroize(c, sizeof(c));
    }
    zeroize(x, sizeof(x));
    zeroize(t, sizeof(t));
    return true;
}

// ── AEAD ──────────────────────────────────────────────────────────────────────────────────────────

bool aesCcmSeal(const uint8_t* key, size_t keyLen, const uint8_t* nonce, size_t nonceLen, const uint8_t* aad,
                size_t aadLen, const uint8_t* pt, size_t ptLen, uint8_t* ct, uint8_t* tag, size_t tagLen) {
    CcmParams p;
    if (!key || !nonce || !tag || !ccmParams(keyLen, nonceLen, tagLen, ptLen, p)) return false;
    if ((!aad && aadLen != 0) || (!pt && ptLen != 0) || (!ct && ptLen != 0)) return false;
    AesKey k;
    if (!k.setEncrypt(key, keyLen)) return false;

    uint8_t mac[16], s0[16];
    ccmMac(k, p, nonce, aad, aadLen, pt, ptLen, mac);   // over the plaintext, before ct may overwrite it
    ccmCtr(k, p, nonce, pt, ct, ptLen);
    ccmKeystreamBlock(k, p, nonce, 0, s0);
    for (size_t i = 0; i < tagLen; ++i) tag[i] = static_cast<uint8_t>(mac[i] ^ s0[i]);
    zeroize(mac, sizeof(mac));
    zeroize(s0, sizeof(s0));
    return true;
}

bool aesCcmOpen(const uint8_t* key, size_t keyLen, const uint8_t* nonce, size_t nonceLen, const uint8_t* aad,
                size_t aadLen, const uint8_t* ct, size_t ctLen, const uint8_t* tag, size_t tagLen, uint8_t* pt) {
    CcmParams p;
    if (!key || !nonce || !tag || !ccmParams(keyLen, nonceLen, tagLen, ctLen, p)) return false;
    if ((!aad && aadLen != 0) || (!ct && ctLen != 0) || (!pt && ctLen != 0)) return false;
    AesKey k;
    if (!k.setEncrypt(key, keyLen)) return false;

    ccmCtr(k, p, nonce, ct, pt, ctLen);
    uint8_t mac[16], s0[16], expect[16];
    ccmMac(k, p, nonce, aad, aadLen, pt, ctLen, mac);
    ccmKeystreamBlock(k, p, nonce, 0, s0);
    for (size_t i = 0; i < tagLen; ++i) expect[i] = static_cast<uint8_t>(mac[i] ^ s0[i]);
    const bool ok = constantTimeEqual(expect, tag, tagLen);
    zeroize(mac, sizeof(mac));
    zeroize(s0, sizeof(s0));
    zeroize(expect, sizeof(expect));
    if (!ok) zeroize(pt, ctLen);
    return ok;
}

bool aesGcmSeal(const uint8_t* key, size_t keyLen, const uint8_t* iv, size_t ivLen, const uint8_t* aad,
                size_t aadLen, const uint8_t* pt, size_t ptLen, uint8_t* ct, uint8_t tag[16]) {
    const EVP_CIPHER* cipher = gcmCipher(keyLen);
    if (!cipher || !key || !iv || ivLen == 0 || ivLen > kMaxEvpLen || !tag) return false;
    if (aadLen > kMaxEvpLen || ptLen > kMaxEvpLen) return false;
    if ((!aad && aadLen != 0) || (!pt && ptLen != 0) || (!ct && ptLen != 0)) return false;
    CipherCtx g;
    if (!g.c) return false;
    int n = 0;
    bool ok = EVP_EncryptInit_ex(g.c, cipher, nullptr, key, nullptr) == 1 &&
              EVP_CIPHER_CTX_ctrl(g.c, EVP_CTRL_AEAD_SET_IVLEN, static_cast<int>(ivLen), nullptr) == 1 &&
              EVP_EncryptInit_ex(g.c, nullptr, nullptr, nullptr, iv) == 1;
    if (ok && aadLen > 0) ok = EVP_EncryptUpdate(g.c, nullptr, &n, aad, static_cast<int>(aadLen)) == 1;
    size_t w = 0;
    if (ok && ptLen > 0) {
        ok = EVP_EncryptUpdate(g.c, ct, &n, pt, static_cast<int>(ptLen)) == 1;
        w = static_cast<size_t>(n);
    }
    if (ok) {
        ok = EVP_EncryptFinal_ex(g.c, ct ? ct + w : nullptr, &n) == 1;
        w += static_cast<size_t>(n);
    }
    if (ok) ok = w == ptLen && EVP_CIPHER_CTX_ctrl(g.c, EVP_CTRL_AEAD_GET_TAG, 16, tag) == 1;
    return ok;
}

bool aesGcmOpen(const uint8_t* key, size_t keyLen, const uint8_t* iv, size_t ivLen, const uint8_t* aad,
                size_t aadLen, const uint8_t* ct, size_t ctLen, const uint8_t tag[16], uint8_t* pt) {
    const EVP_CIPHER* cipher = gcmCipher(keyLen);
    if (!cipher || !key || !iv || ivLen == 0 || ivLen > kMaxEvpLen || !tag) return false;
    if (aadLen > kMaxEvpLen || ctLen > kMaxEvpLen) return false;
    if ((!aad && aadLen != 0) || (!ct && ctLen != 0) || (!pt && ctLen != 0)) return false;
    CipherCtx g;
    if (!g.c) return false;
    int n = 0;
    bool ok = EVP_DecryptInit_ex(g.c, cipher, nullptr, key, nullptr) == 1 &&
              EVP_CIPHER_CTX_ctrl(g.c, EVP_CTRL_AEAD_SET_IVLEN, static_cast<int>(ivLen), nullptr) == 1 &&
              EVP_DecryptInit_ex(g.c, nullptr, nullptr, nullptr, iv) == 1;
    if (ok && aadLen > 0) ok = EVP_DecryptUpdate(g.c, nullptr, &n, aad, static_cast<int>(aadLen)) == 1;
    size_t w = 0;
    if (ok && ctLen > 0) {
        ok = EVP_DecryptUpdate(g.c, pt, &n, ct, static_cast<int>(ctLen)) == 1;
        w = static_cast<size_t>(n);
    }
    uint8_t tagCopy[16];
    std::memcpy(tagCopy, tag, 16);
    if (ok) ok = EVP_CIPHER_CTX_ctrl(g.c, EVP_CTRL_AEAD_SET_TAG, 16, tagCopy) == 1;
    if (ok) {
        ok = EVP_DecryptFinal_ex(g.c, pt ? pt + w : nullptr, &n) == 1;
        w += static_cast<size_t>(n);
    }
    ok = ok && w == ctLen;
    if (!ok) zeroize(pt, ctLen);
    return ok;
}

namespace {
struct AeadCtx {
    EVP_AEAD_CTX c;
    AeadCtx() { EVP_AEAD_CTX_zero(&c); }
    ~AeadCtx() { EVP_AEAD_CTX_cleanup(&c); }
};
}  // namespace

bool chaCha20Poly1305Seal(const uint8_t key[32], const uint8_t nonce[12], const uint8_t* aad, size_t aadLen,
                          const uint8_t* pt, size_t ptLen, uint8_t* ct, uint8_t tag[16]) {
    if (!key || !nonce || !tag) return false;
    if ((!aad && aadLen != 0) || (!pt && ptLen != 0) || (!ct && ptLen != 0)) return false;
    AeadCtx a;
    if (EVP_AEAD_CTX_init(&a.c, EVP_aead_chacha20_poly1305(), key, 32, 16, nullptr) != 1) return false;
    size_t tagLen = 0;
    return EVP_AEAD_CTX_seal_scatter(&a.c, ct, tag, &tagLen, 16, nonce, 12, nonNull(pt), ptLen, nullptr, 0,
                                     nonNull(aad), aadLen) == 1 &&
           tagLen == 16;
}

bool chaCha20Poly1305Open(const uint8_t key[32], const uint8_t nonce[12], const uint8_t* aad, size_t aadLen,
                          const uint8_t* ct, size_t ctLen, const uint8_t tag[16], uint8_t* pt) {
    if (!key || !nonce || !tag) return false;
    if ((!aad && aadLen != 0) || (!ct && ctLen != 0) || (!pt && ctLen != 0)) return false;
    AeadCtx a;
    if (EVP_AEAD_CTX_init(&a.c, EVP_aead_chacha20_poly1305(), key, 32, 16, nullptr) != 1) return false;
    const bool ok = EVP_AEAD_CTX_open_gather(&a.c, pt, nonce, 12, nonNull(ct), ctLen, tag, 16, nonNull(aad), aadLen) == 1;
    if (!ok) zeroize(pt, ctLen);
    return ok;
}

}  // namespace vecrypto
