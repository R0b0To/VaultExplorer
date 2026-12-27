// ve_crypto: the engine's one cryptographic back end, built on BoringSSL.
//
// This replaces the mbedTLS calls that were spread over crypto/, containers/, session/, jni/, ffi/
// and foldervault/. Everything the engine needs from a crypto library goes through this header, so
// the rest of the code never includes <openssl/...> directly and the back end can change again
// without touching the callers.
//
// What BoringSSL provides directly (thin wrappers here): MD5, SHA-1, SHA-2, RIPEMD-160 (from
// BoringSSL's decrepit library), PBKDF2-HMAC for the SHA family, AES key schedules and single-block
// ECB, CBC, CFB128, CTR, AES-GCM with any IV length, ChaCha20-Poly1305, the RNG and OPENSSL_cleanse.
//
// What BoringSSL does not provide and is implemented here (each one is covered by known-answer
// vectors produced by independent implementations, see crypto/test/ve_crypto_test.cpp):
//   * AES-XTS for 128- and 256-bit AES with ciphertext stealing (BoringSSL only has a single-shot
//     AES-256 object inside decrepit),
//   * AES-CCM with any nonce length 7..13 and tag length 4..16 (BoringSSL only has fixed-parameter
//     Bluetooth / Matter variants; BitLocker needs a 12-byte nonce),
//   * SHA-3 (Keccak-f[1600]),
//   * HMAC / PBKDF2 over every hash above (SHA-3 and RIPEMD-160 have no EVP_MD).
//
// All functions are thread-safe on distinct objects. Secret-holding objects wipe themselves in their
// destructors; functions that return a failure leave no plaintext in their output buffers.
#pragma once

#include <cstddef>
#include <cstdint>
#include <cstring>

#include <openssl/aes.h>
#include <openssl/md5.h>
#include <openssl/mem.h>
#include <openssl/ripemd.h>
#include <openssl/sha.h>

namespace vecrypto {

// ── Memory ────────────────────────────────────────────────────────────────────────────────────────

// Wipes `n` bytes at `p`; never optimised away (OPENSSL_cleanse). Null / zero length are fine.
inline void zeroize(void* p, size_t n) {
    if (p != nullptr && n != 0) OPENSSL_cleanse(p, n);
}

// Constant-time equality of `n` bytes.
inline bool constantTimeEqual(const void* a, const void* b, size_t n) {
    return n == 0 || CRYPTO_memcmp(a, b, n) == 0;
}

// Fills `out` from the system CSPRNG. Returns false only for a null buffer with n > 0.
bool randomBytes(uint8_t* out, size_t n);

// True when BoringSSL was built with its assembly kernels (AES-NI / PCLMUL / SHA extensions, NEON / ARMv8 crypto).
// Without them AES is portable C, ~30x slower, and AES-GCM ~100x slower; CMakeLists.txt refuses such a build unless
// -DVE_ALLOW_SLOW_CRYPTO=ON, and ve_crypto_test fails when this is false on an x86 / ARM target.
bool hasAssembly();

// ── Base64 ────────────────────────────────────────────────────────────────────────────────────────

// Standard alphabet (RFC 4648 section 4) with '=' padding, the form LUKS2 JSON and password-manager exports use.
constexpr size_t base64EncodedLen(size_t n) { return (n + 2) / 3 * 4; }
// Writes base64EncodedLen(n) characters (no terminator) to `out`.
void base64Encode(const uint8_t* in, size_t n, char* out);
// Decodes padded base64. Line breaks ("\n", "\r\n") are skipped and trailing spaces ignored, as mbedTLS did; any
// other character, a space inside a line, misplaced or excess '=' and an input that is not a whole number of
// quads all fail. `out` needs room for n / 4 * 3 bytes; the decoded size goes to *outLen (0 on failure).
bool base64Decode(const char* in, size_t n, uint8_t* out, size_t* outLen);

// ── Hashes ────────────────────────────────────────────────────────────────────────────────────────

enum class Hash : uint8_t {
    Md5,
    Sha1,
    Sha224,
    Sha256,
    Sha384,
    Sha512,
    Sha3_224,
    Sha3_256,
    Sha3_384,
    Sha3_512,
    Ripemd160,
};

// Digest length in bytes (16, 20, 28, 32, 48, 64, 28, 32, 48, 64, 20).
size_t hashSize(Hash h);
// Block size used by HMAC: 64 for MD5/SHA-1/SHA-224/SHA-256/RIPEMD-160, 128 for SHA-384/SHA-512,
// and the sponge rate (144, 136, 104, 72) for SHA-3.
size_t hashBlockSize(Hash h);

// Incremental hash. Copyable (the state is plain data), which is how HMAC and PBKDF2 keep their
// keyed starting states. The state is wiped on destruction.
class HashCtx {
public:
    explicit HashCtx(Hash h);
    HashCtx(const HashCtx&) = default;
    HashCtx& operator=(const HashCtx&) = default;
    ~HashCtx();

    Hash alg() const { return alg_; }
    size_t size() const { return hashSize(alg_); }

    void update(const void* data, size_t n);
    // Writes size() bytes. The context must be reset() before further use.
    void final(uint8_t* out);
    void reset();

private:
    struct Keccak {
        uint64_t s[25];
        uint8_t buf[144];
        uint32_t pos;
        uint32_t rate;
    };
    union State {
        MD5_CTX md5;
        SHA_CTX sha1;
        SHA256_CTX sha256;   // SHA-224 and SHA-256
        SHA512_CTX sha512;   // SHA-384 and SHA-512
        RIPEMD160_CTX rmd160;
        Keccak keccak;
        State() { std::memset(this, 0, sizeof(*this)); }
    };

    Hash alg_;
    State st_;
};

// One-shot digest into `out` (hashSize(h) bytes). Null `data` is fine when n == 0.
void hash(Hash h, const void* data, size_t n, uint8_t* out);

// ── HMAC / PBKDF2 ─────────────────────────────────────────────────────────────────────────────────

// Incremental HMAC. The key may be empty or longer than the block size. After final(), call reset()
// to MAC another message under the same key.
class Hmac {
public:
    Hmac(Hash h, const uint8_t* key, size_t keyLen);
    Hmac(const Hmac&) = default;
    Hmac& operator=(const Hmac&) = default;
    ~Hmac() = default;   // the contained HashCtx objects wipe themselves

    size_t size() const { return inner_.size(); }
    void update(const void* data, size_t n);
    void final(uint8_t* out);
    void reset();

private:
    HashCtx innerStart_;   // keyed starting states, never modified after construction
    HashCtx outerStart_;
    HashCtx inner_;
};

// One-shot HMAC into `out` (hashSize(h) bytes).
void hmac(Hash h, const uint8_t* key, size_t keyLen, const void* data, size_t dataLen, uint8_t* out);

// scrypt (RFC 7914) through BoringSSL, about twice as fast as crypto/scrypt.cpp. It allocates about 128 * r * N
// bytes and returns false when that exceeds `maxMem`, the allocation fails or a parameter is invalid; scrypt.cpp has
// the time-memory trade-off for parameters that need more memory than the caller wants to spend.
bool scrypt(const uint8_t* pw, size_t pwLen, const uint8_t* salt, size_t saltLen, uint64_t N, uint64_t r, uint64_t p,
            size_t maxMem, uint8_t* out, size_t outLen);

// PBKDF2-HMAC (RFC 8018). Uses the compression-function fast path (pbkdf2Block) for the SHA-1/2 family and the
// portable one below for MD5, SHA-3 and RIPEMD-160. Returns false for iterations == 0 or outLen == 0.
bool pbkdf2(Hash h, const uint8_t* pw, size_t pwLen, const uint8_t* salt, size_t saltLen, uint32_t iterations,
            uint8_t* out, size_t outLen);
// The portable implementation on its own (used for the hashes without a compression-function fast path, and by
// the tests to cross-check the fast one).
bool pbkdf2Portable(Hash h, const uint8_t* pw, size_t pwLen, const uint8_t* salt, size_t saltLen,
                    uint32_t iterations, uint8_t* out, size_t outLen);

// Polled by pbkdf2Block every 1024 iterations; returning true aborts the derivation.
using CancelPoll = bool (*)(void* ctx);

// One PBKDF2-HMAC output block T_blockIndex (RFC 8018), hashSize(h) bytes, so a caller can derive the blocks of a
// long key on several threads and stop a multi-minute high-iteration derivation (VeraCrypt PIM) when the user
// cancels. Returns false for bad arguments (blockIndex or iterations == 0) or when `cancel` fired; `out` is then
// wiped. SHA-1/224/256/384/512 run on the hash's raw compression function with the padding of both HMAC
// passes prepared once (two compressions per iteration, no context copies); other hashes use the generic Hmac.
bool pbkdf2Block(Hash h, const uint8_t* pw, size_t pwLen, const uint8_t* salt, size_t saltLen, uint32_t blockIndex,
                 uint32_t iterations, uint8_t* out, CancelPoll cancel = nullptr, void* cancelCtx = nullptr);

// ── AES ───────────────────────────────────────────────────────────────────────────────────────────

constexpr size_t kAesBlock = 16;

// An AES key schedule (128, 192 or 256 bit), encrypt or decrypt direction. Wiped on destruction.
class AesKey {
public:
    AesKey() { std::memset(&k_, 0, sizeof(k_)); }
    AesKey(const AesKey&) = default;
    AesKey& operator=(const AesKey&) = default;
    ~AesKey() { zeroize(&k_, sizeof(k_)); }

    bool setEncrypt(const uint8_t* key, size_t keyLen);   // keyLen 16, 24 or 32
    bool setDecrypt(const uint8_t* key, size_t keyLen);

    void encryptBlock(const uint8_t in[kAesBlock], uint8_t out[kAesBlock]) const { AES_encrypt(in, out, &k_); }
    void decryptBlock(const uint8_t in[kAesBlock], uint8_t out[kAesBlock]) const { AES_decrypt(in, out, &k_); }
    const AES_KEY* raw() const { return &k_; }

private:
    AES_KEY k_;
};

// CBC without padding. `len` must be a multiple of 16. `key` must have been set for `encrypt`'s
// direction. `iv` (16 bytes) is advanced, so consecutive calls continue the chain. `in` may equal `out`.
void aesCbc(const AesKey& key, bool encrypt, uint8_t iv[kAesBlock], const uint8_t* in, uint8_t* out, size_t len);

// CFB128. Both directions use an *encrypt* key. `ivOff` (0..15) and `iv` carry the stream position across
// calls, as mbedtls_aes_crypt_cfb128 did.
void aesCfb128(const AesKey& encKey, bool encrypt, size_t& ivOff, uint8_t iv[kAesBlock], const uint8_t* in,
               uint8_t* out, size_t len);

// CTR with a 128-bit big-endian counter that carries through all 16 bytes. Same state arguments as
// mbedtls_aes_crypt_ctr: `ncOff` (0..15), `counter` (advanced) and `streamBlock` (scratch, kept between calls).
void aesCtr128(const AesKey& encKey, size_t& ncOff, uint8_t counter[kAesBlock], uint8_t streamBlock[kAesBlock],
               const uint8_t* in, uint8_t* out, size_t len);

// AES-XTS (IEEE 1619). The key is the data key followed by the tweak key, so keyLen is 32 (AES-128) or
// 64 (AES-256). `tweak` is the 16-byte data-unit number as written to the wire (little-endian sector
// number for VeraCrypt / LUKS / BitLocker). Lengths of 16 bytes or more are accepted and a length that is
// not a multiple of 16 uses ciphertext stealing. `in` may equal `out`.
class AesXts {
public:
    AesXts() = default;
    AesXts(const AesXts&) = default;
    AesXts& operator=(const AesXts&) = default;
    ~AesXts() = default;   // the AesKey members wipe themselves

    bool setKey(const uint8_t* key, size_t keyLen);
    bool ready() const { return ready_; }
    // Returns false (and writes nothing) if not ready or len < 16.
    bool crypt(bool encrypt, const uint8_t tweak[kAesBlock], const uint8_t* in, uint8_t* out, size_t len) const;

private:
    AesKey dataEnc_;
    AesKey dataDec_;
    AesKey tweakEnc_;
    bool ready_ = false;
};

// ── AEAD ──────────────────────────────────────────────────────────────────────────────────────────

// AES-CCM (RFC 3610 / SP 800-38C), detached tag. key 16/24/32 bytes, nonce 7..13 bytes, tagLen an even
// number from 4 to 16. `ct` may equal `pt`. Returns false on any bad parameter.
bool aesCcmSeal(const uint8_t* key, size_t keyLen, const uint8_t* nonce, size_t nonceLen, const uint8_t* aad,
                size_t aadLen, const uint8_t* pt, size_t ptLen, uint8_t* ct, uint8_t* tag, size_t tagLen);
// Verifies the tag in constant time. On failure `pt` is zeroed and false is returned.
bool aesCcmOpen(const uint8_t* key, size_t keyLen, const uint8_t* nonce, size_t nonceLen, const uint8_t* aad,
                size_t aadLen, const uint8_t* ct, size_t ctLen, const uint8_t* tag, size_t tagLen, uint8_t* pt);

// AES-GCM with a 16-byte detached tag; any non-empty IV length; key 16/24/32 bytes.
bool aesGcmSeal(const uint8_t* key, size_t keyLen, const uint8_t* iv, size_t ivLen, const uint8_t* aad,
                size_t aadLen, const uint8_t* pt, size_t ptLen, uint8_t* ct, uint8_t tag[16]);
// On failure `pt` is zeroed and false is returned.
bool aesGcmOpen(const uint8_t* key, size_t keyLen, const uint8_t* iv, size_t ivLen, const uint8_t* aad,
                size_t aadLen, const uint8_t* ct, size_t ctLen, const uint8_t tag[16], uint8_t* pt);

// Reusable AES-GCM context. Each direction (seal / open) is keyed once, on first use: the AES key schedule and the GHASH
// table then stay in the EVP context and every later call only re-initialises the IV, with no allocation and no key
// expansion (worth +25% at 4 KiB chunks and +60% at 1 KiB over the one-shot aesGcmSeal/Open; the gap closes by 32 KiB).
// After any failed call (including a rejected tag) that direction is simply re-keyed on its next use.
// Single-threaded per instance; seal/open are not safe to call concurrently on the same object.
class AesGcmCtx {
public:
    AesGcmCtx() = default;
    ~AesGcmCtx();
    AesGcmCtx(const AesGcmCtx&) = delete;
    AesGcmCtx& operator=(const AesGcmCtx&) = delete;
    AesGcmCtx(AesGcmCtx&& other) noexcept;
    AesGcmCtx& operator=(AesGcmCtx&& other) noexcept;

    bool init(const uint8_t* key, size_t keyLen);
    bool ready() const { return cipher_ != nullptr; }
    bool seal(const uint8_t* iv, size_t ivLen, const uint8_t* aad, size_t aadLen,
              const uint8_t* pt, size_t ptLen, uint8_t* ct, uint8_t tag[16]);
    bool open(const uint8_t* iv, size_t ivLen, const uint8_t* aad, size_t aadLen,
              const uint8_t* ct, size_t ctLen, const uint8_t tag[16], uint8_t* pt);

private:
    struct Dir {
        void* ctx = nullptr;   // EVP_CIPHER_CTX*
        size_t ivLen = 0;      // IV length currently configured on ctx
        bool keyed = false;    // key schedule loaded and ctx usable with an IV-only re-init
    };
    bool prepare(Dir& d, bool encrypt, const uint8_t* iv, size_t ivLen);
    void release();

    Dir enc_, dec_;
    const void* cipher_ = nullptr;   // const EVP_CIPHER*
    uint8_t key_[32] = {};
    size_t keyLen_ = 0;
};

// ChaCha20-Poly1305 (RFC 8439): 32-byte key, 12-byte nonce, 16-byte detached tag. `ct` may equal `pt`.
bool chaCha20Poly1305Seal(const uint8_t key[32], const uint8_t nonce[12], const uint8_t* aad, size_t aadLen,
                          const uint8_t* pt, size_t ptLen, uint8_t* ct, uint8_t tag[16]);
// On failure `pt` is zeroed and false is returned.
bool chaCha20Poly1305Open(const uint8_t key[32], const uint8_t nonce[12], const uint8_t* aad, size_t aadLen,
                          const uint8_t* ct, size_t ctLen, const uint8_t tag[16], uint8_t* pt);

// Reusable XChaCha20-Poly1305 context backed directly by BoringSSL's EVP_aead_xchacha20_poly1305 (32-byte key,
// 24-byte nonce, 16-byte detached tag). Avoids per-call EVP_AEAD_CTX setup and manual HChaCha20.
// Single-threaded per instance (EVP_AEAD_CTX_seal_scatter / open_gather are const in BoringSSL, so read-only calls
// are actually thread-safe once initialized).
class XChaCha20Poly1305Ctx {
public:
    XChaCha20Poly1305Ctx() = default;
    ~XChaCha20Poly1305Ctx();
    XChaCha20Poly1305Ctx(const XChaCha20Poly1305Ctx&) = delete;
    XChaCha20Poly1305Ctx& operator=(const XChaCha20Poly1305Ctx&) = delete;
    XChaCha20Poly1305Ctx(XChaCha20Poly1305Ctx&& other) noexcept;
    XChaCha20Poly1305Ctx& operator=(XChaCha20Poly1305Ctx&& other) noexcept;

    bool init(const uint8_t key[32]);
    bool ready() const { return ctx_ != nullptr; }
    bool seal(const uint8_t nonce[24], const uint8_t* aad, size_t aadLen,
              const uint8_t* pt, size_t ptLen, uint8_t* ct, uint8_t tag[16]) const;
    bool open(const uint8_t nonce[24], const uint8_t* aad, size_t aadLen,
              const uint8_t* ct, size_t ctLen, const uint8_t tag[16], uint8_t* pt) const;

private:
    void* ctx_ = nullptr;   // EVP_AEAD_CTX*
};

}  // namespace vecrypto
