// Tests for crypto/ve_crypto (the BoringSSL-backed crypto facade).
//
//  1. Known-answer vectors from ve_crypto_kat.inc (hashlib / hmac / `cryptography`, see
//     gen_ve_crypto_kat.py): every hash, HMAC, PBKDF2, AES-XTS incl. ciphertext stealing, AES-CCM,
//     AES-GCM, CBC / CFB / CTR and ChaCha20-Poly1305.
//  2. Structural tests: chunked hashing, HMAC reuse, in-place operation, stream-state carry-over of
//     CBC / CFB / CTR, tamper detection (output wiped), and rejection of bad parameters.
//  3. Optional differential run against mbedTLS 3.6.x (-DVE_WITH_MBEDTLS_ORACLE): random inputs through both
//     libraries. It exists to compare the old and the new back end during the migration; the vectors in (1)
//     are the permanent check. `--bench` prints throughput of both side by side.
#include "crypto/ve_crypto.h"

#include <chrono>
#include <tuple>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <random>
#include <string>
#include <vector>

#ifdef VE_WITH_MBEDTLS_ORACLE
#include "mbedtls/aes.h"
#include "mbedtls/base64.h"
#include "mbedtls/ccm.h"
#include "mbedtls/chachapoly.h"
#include "mbedtls/gcm.h"
#include "mbedtls/md.h"
#include "mbedtls/pkcs5.h"
#endif

using namespace vecrypto;
using Bytes = std::vector<uint8_t>;

namespace {

int g_checks = 0;
int g_fail = 0;

#define CHECK(cond)                                                                   \
    do {                                                                              \
        ++g_checks;                                                                   \
        if (!(cond)) {                                                                \
            ++g_fail;                                                                 \
            std::fprintf(stderr, "FAIL %s:%d  %s\n", __FILE__, __LINE__, #cond);      \
        }                                                                             \
    } while (0)

#define CHECK_MSG(cond, ...)                                                          \
    do {                                                                              \
        ++g_checks;                                                                   \
        if (!(cond)) {                                                                \
            ++g_fail;                                                                 \
            std::fprintf(stderr, "FAIL %s:%d  %s  [", __FILE__, __LINE__, #cond);     \
            std::fprintf(stderr, __VA_ARGS__);                                        \
            std::fprintf(stderr, "]\n");                                              \
        }                                                                             \
    } while (0)

Bytes unhex(const char* s) {
    Bytes out;
    auto v = [](char c) { return c <= '9' ? c - '0' : (c | 0x20) - 'a' + 10; };
    for (size_t i = 0; s[i] && s[i + 1]; i += 2) out.push_back(static_cast<uint8_t>(v(s[i]) * 16 + v(s[i + 1])));
    return out;
}

const uint8_t* P(const Bytes& b) { return b.empty() ? nullptr : b.data(); }

bool parseHash(const std::string& n, Hash& h) {
    static const struct { const char* n; Hash h; } kT[] = {
        {"md5", Hash::Md5},         {"sha1", Hash::Sha1},         {"sha224", Hash::Sha224},
        {"sha256", Hash::Sha256},   {"sha384", Hash::Sha384},     {"sha512", Hash::Sha512},
        {"sha3_224", Hash::Sha3_224}, {"sha3_256", Hash::Sha3_256}, {"sha3_384", Hash::Sha3_384},
        {"sha3_512", Hash::Sha3_512}, {"ripemd160", Hash::Ripemd160}};
    for (const auto& e : kT)
        if (n == e.n) {
            h = e.h;
            return true;
        }
    return false;
}

const Hash kAllHashes[] = {Hash::Md5,      Hash::Sha1,     Hash::Sha224,   Hash::Sha256,   Hash::Sha384,  Hash::Sha512,
                           Hash::Sha3_224, Hash::Sha3_256, Hash::Sha3_384, Hash::Sha3_512, Hash::Ripemd160};

// ── 1. known-answer vectors ────────────────────────────────────────────────────────────────────────

int g_vecCount = 0;

void vHash(const char* name, const char* msg, const char* digest) {
    Hash h;
    CHECK(parseHash(name, h));
    const Bytes m = unhex(msg), want = unhex(digest);
    Bytes got(hashSize(h));
    vecrypto::hash(h, P(m), m.size(), got.data());
    CHECK_MSG(got == want, "hash %s len=%zu", name, m.size());
    ++g_vecCount;
}

void vHmac(const char* name, const char* key, const char* msg, const char* mac) {
    Hash h;
    CHECK(parseHash(name, h));
    const Bytes k = unhex(key), m = unhex(msg), want = unhex(mac);
    Bytes got(hashSize(h));
    vecrypto::hmac(h, P(k), k.size(), P(m), m.size(), got.data());
    CHECK_MSG(got == want, "hmac %s klen=%zu mlen=%zu", name, k.size(), m.size());
    ++g_vecCount;
}

void vPbkdf2(const char* name, const char* pw, const char* salt, uint32_t iters, size_t dklen, const char* dk) {
    Hash h;
    CHECK(parseHash(name, h));
    const Bytes p = unhex(pw), s = unhex(salt), want = unhex(dk);
    Bytes got(dklen);
    CHECK(pbkdf2(h, P(p), p.size(), P(s), s.size(), iters, got.data(), dklen));
    CHECK_MSG(got == want, "pbkdf2 %s iters=%u dklen=%zu", name, iters, dklen);
    // The portable implementation must agree with whatever pbkdf2() chose.
    Bytes got2(dklen);
    CHECK(pbkdf2Portable(h, P(p), p.size(), P(s), s.size(), iters, got2.data(), dklen));
    CHECK_MSG(got2 == want, "pbkdf2Portable %s iters=%u dklen=%zu", name, iters, dklen);
    ++g_vecCount;
}

void vXts(const char* key, const char* tweak, const char* pt, const char* ct) {
    const Bytes k = unhex(key), tw = unhex(tweak), p = unhex(pt), c = unhex(ct);
    AesXts x;
    CHECK(x.setKey(k.data(), k.size()));
    Bytes enc(p.size()), dec(c.size());
    CHECK(x.crypt(true, tw.data(), p.data(), enc.data(), p.size()));
    CHECK_MSG(enc == c, "xts encrypt keylen=%zu len=%zu", k.size(), p.size());
    CHECK(x.crypt(false, tw.data(), c.data(), dec.data(), c.size()));
    CHECK_MSG(dec == p, "xts decrypt keylen=%zu len=%zu", k.size(), p.size());
    Bytes inplace = p;
    CHECK(x.crypt(true, tw.data(), inplace.data(), inplace.data(), inplace.size()));
    CHECK_MSG(inplace == c, "xts encrypt in place len=%zu", p.size());
    CHECK(x.crypt(false, tw.data(), inplace.data(), inplace.data(), inplace.size()));
    CHECK_MSG(inplace == p, "xts decrypt in place len=%zu", p.size());
    ++g_vecCount;
}

void ccmCase(const Bytes& k, const Bytes& n, const Bytes& aad, const Bytes& pt, const Bytes& ct, const Bytes& tag) {
    Bytes gotCt(pt.size()), gotTag(tag.size());
    CHECK(aesCcmSeal(k.data(), k.size(), n.data(), n.size(), P(aad), aad.size(), P(pt), pt.size(), gotCt.data(),
                     gotTag.data(), tag.size()));
    CHECK_MSG(gotCt == ct, "ccm ct keylen=%zu nonce=%zu tag=%zu aad=%zu pt=%zu", k.size(), n.size(), tag.size(),
              aad.size(), pt.size());
    CHECK_MSG(gotTag == tag, "ccm tag keylen=%zu nonce=%zu tag=%zu aad=%zu pt=%zu", k.size(), n.size(), tag.size(),
              aad.size(), pt.size());
    Bytes back(ct.size());
    CHECK(aesCcmOpen(k.data(), k.size(), n.data(), n.size(), P(aad), aad.size(), P(ct), ct.size(), tag.data(),
                     tag.size(), back.data()));
    CHECK_MSG(back == pt, "ccm open keylen=%zu pt=%zu", k.size(), pt.size());
    // In place both ways.
    Bytes buf = pt, t2(tag.size());
    CHECK(aesCcmSeal(k.data(), k.size(), n.data(), n.size(), P(aad), aad.size(), P(buf), buf.size(), buf.data(),
                     t2.data(), t2.size()));
    CHECK(buf == ct && t2 == tag);
    CHECK(aesCcmOpen(k.data(), k.size(), n.data(), n.size(), P(aad), aad.size(), P(buf), buf.size(), t2.data(),
                     t2.size(), buf.data()));
    CHECK(buf == pt);
}

void vCcm(const char* key, const char* nonce, const char* aad, const char* pt, const char* ct, const char* tag) {
    ccmCase(unhex(key), unhex(nonce), unhex(aad), unhex(pt), unhex(ct), unhex(tag));
    ++g_vecCount;
}

void vCcmPat(const char* key, const char* nonce, size_t aadLen, const char* pt, const char* ct, const char* tag) {
    Bytes aad(aadLen);
    for (size_t i = 0; i < aadLen; ++i) aad[i] = static_cast<uint8_t>((i * 31 + 7) & 0xFF);
    ccmCase(unhex(key), unhex(nonce), aad, unhex(pt), unhex(ct), unhex(tag));
    ++g_vecCount;
}

void vGcm(const char* key, const char* iv, const char* aad, const char* pt, const char* ct, const char* tag) {
    const Bytes k = unhex(key), n = unhex(iv), a = unhex(aad), p = unhex(pt), c = unhex(ct), t = unhex(tag);
    Bytes gotCt(p.size());
    uint8_t gotTag[16];
    CHECK(aesGcmSeal(k.data(), k.size(), n.data(), n.size(), P(a), a.size(), P(p), p.size(), gotCt.data(), gotTag));
    CHECK_MSG(gotCt == c, "gcm ct keylen=%zu iv=%zu pt=%zu", k.size(), n.size(), p.size());
    CHECK_MSG(std::memcmp(gotTag, t.data(), 16) == 0, "gcm tag keylen=%zu iv=%zu pt=%zu", k.size(), n.size(), p.size());
    Bytes back(c.size());
    CHECK(aesGcmOpen(k.data(), k.size(), n.data(), n.size(), P(a), a.size(), P(c), c.size(), t.data(), back.data()));
    CHECK_MSG(back == p, "gcm open keylen=%zu iv=%zu", k.size(), n.size());
    ++g_vecCount;
}

void vChacha(const char* key, const char* nonce, const char* aad, const char* pt, const char* ct, const char* tag) {
    const Bytes k = unhex(key), n = unhex(nonce), a = unhex(aad), p = unhex(pt), c = unhex(ct), t = unhex(tag);
    Bytes gotCt(p.size());
    uint8_t gotTag[16];
    CHECK(chaCha20Poly1305Seal(k.data(), n.data(), P(a), a.size(), P(p), p.size(), gotCt.data(), gotTag));
    CHECK_MSG(gotCt == c, "chacha ct pt=%zu", p.size());
    CHECK_MSG(std::memcmp(gotTag, t.data(), 16) == 0, "chacha tag pt=%zu", p.size());
    Bytes back(c.size());
    CHECK(chaCha20Poly1305Open(k.data(), n.data(), P(a), a.size(), P(c), c.size(), t.data(), back.data()));
    CHECK_MSG(back == p, "chacha open pt=%zu", p.size());
    ++g_vecCount;
}

void vCbc(const char* key, const char* iv, const char* pt, const char* ct) {
    const Bytes k = unhex(key), p = unhex(pt), c = unhex(ct);
    Bytes ivb = unhex(iv);
    AesKey enc, dec;
    CHECK(enc.setEncrypt(k.data(), k.size()) && dec.setDecrypt(k.data(), k.size()));
    Bytes got(p.size());
    uint8_t v[16];
    std::memcpy(v, ivb.data(), 16);
    aesCbc(enc, true, v, p.data(), got.data(), p.size());
    CHECK_MSG(got == c, "cbc enc keylen=%zu len=%zu", k.size(), p.size());
    std::memcpy(v, ivb.data(), 16);
    Bytes back(c.size());
    aesCbc(dec, false, v, c.data(), back.data(), c.size());
    CHECK_MSG(back == p, "cbc dec keylen=%zu len=%zu", k.size(), p.size());
    // In place, and the chain must continue across calls (iv is advanced).
    std::memcpy(v, ivb.data(), 16);
    Bytes buf = p;
    const size_t half = (p.size() / 32) * 16;   // block-aligned split point
    aesCbc(enc, true, v, buf.data(), buf.data(), half);
    aesCbc(enc, true, v, buf.data() + half, buf.data() + half, buf.size() - half);
    CHECK_MSG(buf == c, "cbc split keylen=%zu len=%zu", k.size(), p.size());
    ++g_vecCount;
}

void streamCase(bool ctr, const char* key, const char* iv, const char* pt, const char* ct) {
    const Bytes k = unhex(key), p = unhex(pt), c = unhex(ct);
    const Bytes ivb = unhex(iv);
    AesKey enc;
    CHECK(enc.setEncrypt(k.data(), k.size()));
    for (int pass = 0; pass < 2; ++pass) {   // pass 0: one call; pass 1: awkward chunks
        uint8_t v[16], sb[16] = {0};
        std::memcpy(v, ivb.data(), 16);
        size_t off = 0;
        Bytes got(p.size());
        const size_t chunk = pass == 0 ? p.size() : 7;
        for (size_t pos = 0; pos < p.size(); pos += chunk) {
            const size_t n = std::min(chunk, p.size() - pos);
            if (ctr) aesCtr128(enc, off, v, sb, p.data() + pos, got.data() + pos, n);
            else aesCfb128(enc, true, off, v, p.data() + pos, got.data() + pos, n);
        }
        CHECK_MSG(got == c, "%s encrypt pass=%d len=%zu", ctr ? "ctr" : "cfb", pass, p.size());
    }
    if (!ctr) {
        uint8_t v[16];
        std::memcpy(v, ivb.data(), 16);
        size_t off = 0;
        Bytes back(c.size());
        aesCfb128(enc, false, off, v, c.data(), back.data(), c.size());
        CHECK_MSG(back == p, "cfb decrypt len=%zu", c.size());
    }
}

void vCfb(const char* key, const char* iv, const char* pt, const char* ct) {
    streamCase(false, key, iv, pt, ct);
    ++g_vecCount;
}
void vCtr(const char* key, const char* iv, const char* pt, const char* ct) {
    streamCase(true, key, iv, pt, ct);
    ++g_vecCount;
}

#define VEV_HASH(a, b, c) vHash(a, b, c);
#define VEV_HMAC(a, b, c, d) vHmac(a, b, c, d);
#define VEV_PBKDF2(a, b, c, d, e, f) vPbkdf2(a, b, c, d, e, f);
#define VEV_XTS(a, b, c, d) vXts(a, b, c, d);
#define VEV_CCM(a, b, c, d, e, f) vCcm(a, b, c, d, e, f);
#define VEV_CCM_PATAAD(a, b, c, d, e, f) vCcmPat(a, b, c, d, e, f);
#define VEV_GCM(a, b, c, d, e, f) vGcm(a, b, c, d, e, f);
#define VEV_CBC(a, b, c, d) vCbc(a, b, c, d);
#define VEV_CFB(a, b, c, d) vCfb(a, b, c, d);
#define VEV_CTR(a, b, c, d) vCtr(a, b, c, d);
#define VEV_CHACHA(a, b, c, d, e, f) vChacha(a, b, c, d, e, f);

void runVectors() {
#include "ve_crypto_kat.inc"
    std::printf("  known-answer vectors: %d cases\n", g_vecCount);
}

// ── 2. structural tests ────────────────────────────────────────────────────────────────────────────

std::mt19937_64 g_rng(0xC0FFEE);
Bytes rnd(size_t n) {
    Bytes b(n);
    for (auto& x : b) x = static_cast<uint8_t>(g_rng());
    return b;
}

void testChunkedHash() {
    for (Hash h : kAllHashes) {
        for (size_t len : {0u, 1u, 71u, 72u, 73u, 143u, 144u, 145u, 500u, 1031u}) {
            const Bytes m = rnd(len);
            Bytes want(hashSize(h));
            vecrypto::hash(h, P(m), m.size(), want.data());
            HashCtx c(h);
            size_t pos = 0;
            while (pos < m.size()) {
                const size_t n = std::min<size_t>(1 + g_rng() % 150, m.size() - pos);
                c.update(m.data() + pos, n);
                pos += n;
            }
            Bytes got(hashSize(h));
            c.final(got.data());
            CHECK_MSG(got == want, "chunked hash alg=%d len=%zu", static_cast<int>(h), len);
            // reset() gives a fresh context; a copy taken mid-stream continues independently.
            c.reset();
            c.update(m.data(), m.size() / 2);
            HashCtx copy = c;
            c.update(m.data() + m.size() / 2, m.size() - m.size() / 2);
            c.final(got.data());
            CHECK_MSG(got == want, "reset+update alg=%d len=%zu", static_cast<int>(h), len);
            copy.update(m.data() + m.size() / 2, m.size() - m.size() / 2);
            Bytes got2(hashSize(h));
            copy.final(got2.data());
            CHECK_MSG(got2 == want, "copied ctx alg=%d len=%zu", static_cast<int>(h), len);
        }
    }
}

void testHmacReuse() {
    for (Hash h : kAllHashes) {
        const Bytes key = rnd(33), m1 = rnd(100), m2 = rnd(7);
        Bytes w1(hashSize(h)), w2(hashSize(h));
        vecrypto::hmac(h, key.data(), key.size(), m1.data(), m1.size(), w1.data());
        vecrypto::hmac(h, key.data(), key.size(), m2.data(), m2.size(), w2.data());
        Hmac m(h, key.data(), key.size());
        Bytes g(hashSize(h));
        m.update(m1.data(), 40);
        m.update(m1.data() + 40, 60);
        m.final(g.data());
        CHECK(g == w1);
        m.reset();
        m.update(m2.data(), m2.size());
        m.final(g.data());
        CHECK(g == w2);
    }
}

// pbkdf2Block: the compression-function fast path against the generic Hmac-based implementation, over key lengths
// around the HMAC block size (key hashing), salt lengths around the old 256-byte limit, iteration counts around the
// 1024-iteration cancel poll, and the cancel contract itself.
struct PollCounter {
    int polls = 0;
    int fireAt = 0;   // 0: never
};
bool pollCb(void* c) {
    auto* pc = static_cast<PollCounter*>(c);
    ++pc->polls;
    return pc->fireAt != 0 && pc->polls >= pc->fireAt;
}

void testPbkdf2Block() {
    const Hash all[] = {Hash::Md5,    Hash::Sha1,     Hash::Sha224,   Hash::Sha256,   Hash::Sha384, Hash::Sha512,
                        Hash::Sha3_256, Hash::Sha3_512, Hash::Ripemd160};
    for (Hash h : all) {
        const size_t hl = hashSize(h);
        for (size_t pwLen : {0u, 1u, 63u, 64u, 65u, 127u, 128u, 129u, 200u}) {
            for (size_t saltLen : {0u, 7u, 300u}) {
                for (uint32_t iters : {1u, 2u, 1024u, 1025u}) {
                    const Bytes pw = rnd(pwLen), salt = rnd(saltLen);
                    Bytes ref(2 * hl), blk(hl);
                    CHECK(pbkdf2Portable(h, P(pw), pw.size(), P(salt), salt.size(), iters, ref.data(), ref.size()));
                    CHECK(pbkdf2Block(h, P(pw), pw.size(), P(salt), salt.size(), 2, iters, blk.data()));
                    CHECK_MSG(std::memcmp(blk.data(), ref.data() + hl, hl) == 0,
                              "pbkdf2Block alg=%d pw=%zu salt=%zu iters=%u", static_cast<int>(h), pwLen, saltLen, iters);
                    CHECK(pbkdf2Block(h, P(pw), pw.size(), P(salt), salt.size(), 1, iters, blk.data()));
                    CHECK(std::memcmp(blk.data(), ref.data(), hl) == 0);
                }
            }
        }
        // Parameter checks.
        uint8_t o[64];
        const uint8_t pw[1] = {1}, salt[1] = {2};
        CHECK(!pbkdf2Block(h, pw, 1, salt, 1, 0, 1, o));        // blocks are numbered from 1
        CHECK(!pbkdf2Block(h, pw, 1, salt, 1, 1, 0, o));        // zero iterations
        CHECK(!pbkdf2Block(h, pw, 1, salt, 1, 1, 1, nullptr));
        CHECK(!pbkdf2Block(h, nullptr, 3, salt, 1, 1, 1, o));
        CHECK(pbkdf2Block(h, nullptr, 0, nullptr, 0, 1, 1, o));
        // Cancel contract: polled at iterations 1024, 2048, ... only; a fired poll fails and wipes the output.
        {
            PollCounter pc;
            std::memset(o, 0xAB, sizeof(o));
            CHECK(pbkdf2Block(h, pw, 1, salt, 1, 1, 1024, o, pollCb, &pc));
            CHECK(pc.polls == 0);   // 1023 loop iterations run; the first poll is due at iteration 1024
            CHECK(pbkdf2Block(h, pw, 1, salt, 1, 1, 5000, o, pollCb, &pc));
            CHECK(pc.polls == 4);   // iterations 1024, 2048, 3072, 4096
            PollCounter fire;
            fire.fireAt = 2;
            std::memset(o, 0xAB, sizeof(o));
            CHECK(!pbkdf2Block(h, pw, 1, salt, 1, 1, 5000, o, pollCb, &fire));
            CHECK(fire.polls == 2);
            for (size_t i = 0; i < hl; ++i) CHECK(o[i] == 0);
        }
    }
}

// Base64: RFC 4648 vectors, round trips, the line-break / trailing-space tolerance LUKS JSON relies on, and the
// inputs that must be rejected.
std::string b64(const Bytes& in) {
    std::string s(base64EncodedLen(in.size()), '\0');
    base64Encode(P(in), in.size(), s.data());
    return s;
}
bool b64d(const std::string& in, Bytes& out) {
    out.assign(in.size() / 4 * 3 + 3, 0xEE);
    size_t n = 0;
    const bool ok = base64Decode(in.data(), in.size(), out.data(), &n);
    if (!ok) CHECK(n == 0);
    out.resize(n);
    return ok;
}

void testBase64() {
    const struct { const char* raw; const char* enc; } kRfc[] = {
        {"", ""}, {"f", "Zg=="}, {"fo", "Zm8="}, {"foo", "Zm9v"}, {"foob", "Zm9vYg=="}, {"fooba", "Zm9vYmE="}, {"foobar", "Zm9vYmFy"}};
    for (const auto& v : kRfc) {
        const Bytes raw(v.raw, v.raw + std::strlen(v.raw));
        CHECK(b64(raw) == v.enc);
        Bytes back;
        CHECK(b64d(v.enc, back));
        CHECK(back == raw);
    }
    for (size_t n = 0; n < 300; ++n) {
        const Bytes raw = rnd(n);
        const std::string enc = b64(raw);
        Bytes back;
        CHECK(b64d(enc, back) && back == raw);
        // MIME-style wrapping and trailing spaces decode to the same bytes.
        std::string wrapped;
        for (size_t i = 0; i < enc.size(); i += 64) wrapped += enc.substr(i, 64) + ((i / 64) % 2 ? "\r\n" : "\n");
        CHECK(b64d(wrapped + "  ", back) && back == raw);
    }
    // Every byte value survives.
    Bytes all(256);
    for (size_t i = 0; i < 256; ++i) all[i] = static_cast<uint8_t>(i);
    Bytes back;
    CHECK(b64d(b64(all), back) && back == all);
    const char* bad[] = {"Zm9v YmFy",   // space inside a line
                         "Zg=",          // not a whole quad
                         "Zm9",          // not a whole quad, unpadded
                         "Zg===",        // too much padding
                         "=Zg=",         // padding first
                         "Z===",         // padding after one character
                         "Zg==Zg==",     // data after padding
                         "Zm9v\r",       // lone CR
                         "Zm9v\rYmFy",
                         "Zm9*",         // outside the alphabet
                         "Zm9-",         // URL-safe alphabet is not accepted
                         "Zm9\xC3\xA9",
                         "Zm9v\0YmFy"};
    for (const char* b : bad) {
        const std::string in = (std::strcmp(b, "Zm9v\0YmFy") == 0) ? std::string("Zm9v\0YmFy", 9) : std::string(b);
        CHECK_MSG(!b64d(in, back), "base64 accepted \"%s\"", b);
    }
    CHECK(!base64Decode(nullptr, 4, nullptr, nullptr));
}

// BoringSSL must have been built with its assembly kernels on every x86 / ARM target: without them AES-GCM runs ~100x
// slower (see CMakeLists.txt, VE_ALLOW_SLOW_CRYPTO). A build that opted into that explicitly skips the check.
void testHasAssembly() {
#if !defined(VE_ALLOW_SLOW_CRYPTO) && (defined(__x86_64__) || defined(_M_X64) || defined(__i386__) || defined(_M_IX86) || \
                                       defined(__aarch64__) || defined(_M_ARM64) || defined(__arm__))
    CHECK_MSG(hasAssembly(), "BoringSSL was built without assembly (OPENSSL_NO_ASM): AES/GCM/SHA are several times slower");
#endif
}

void testPbkdf2Params() {
    uint8_t out[8];
    const uint8_t pw[1] = {1}, salt[1] = {2};
    CHECK(!pbkdf2(Hash::Sha256, pw, 1, salt, 1, 0, out, 8));          // zero iterations
    CHECK(!pbkdf2(Hash::Sha3_256, pw, 1, salt, 1, 0, out, 8));
    CHECK(!pbkdf2(Hash::Sha256, pw, 1, salt, 1, 1, out, 0));          // zero output
    CHECK(!pbkdf2(Hash::Sha256, nullptr, 3, salt, 1, 1, out, 8));     // null password with length
    CHECK(pbkdf2(Hash::Sha256, nullptr, 0, salt, 1, 1, out, 8));      // empty password is allowed
    CHECK(pbkdf2(Hash::Sha3_256, nullptr, 0, nullptr, 0, 1, out, 8)); // so is an empty salt
    // Native and portable paths agree for every hash that has both.
    for (Hash h : {Hash::Md5, Hash::Sha1, Hash::Sha224, Hash::Sha256, Hash::Sha384, Hash::Sha512}) {
        uint8_t a[70], b[70];
        const Bytes p = rnd(19), s = rnd(13);
        CHECK(pbkdf2(h, p.data(), p.size(), s.data(), s.size(), 37, a, sizeof(a)));
        CHECK(pbkdf2Portable(h, p.data(), p.size(), s.data(), s.size(), 37, b, sizeof(b)));
        CHECK(std::memcmp(a, b, sizeof(a)) == 0);
    }
}

void testXtsStructure() {
    AesXts x;
    uint8_t buf[64] = {0}, tw[16] = {0};
    CHECK(!x.ready());
    CHECK(!x.crypt(true, tw, buf, buf, 32));            // no key yet
    const Bytes k32 = rnd(32), k64 = rnd(64), k48 = rnd(48);
    CHECK(!x.setKey(k48.data(), k48.size()));           // 48 is not a valid XTS key size
    CHECK(!x.setKey(nullptr, 32));
    CHECK(x.setKey(k64.data(), 64));
    CHECK(!x.crypt(true, tw, buf, buf, 15));            // shorter than one block
    CHECK(x.crypt(true, tw, buf, buf, 16));
    CHECK(x.setKey(k32.data(), 32));
    // Round trip for every length 16..130 with several tweaks, in place and out of place.
    for (size_t len = 16; len <= 130; ++len) {
        const Bytes pt = rnd(len);
        uint8_t t[16];
        for (int i = 0; i < 16; ++i) t[i] = static_cast<uint8_t>(g_rng());
        Bytes ct(len), back(len);
        CHECK(x.crypt(true, t, pt.data(), ct.data(), len));
        CHECK(ct != pt);
        CHECK(x.crypt(false, t, ct.data(), back.data(), len));
        CHECK_MSG(back == pt, "xts round trip len=%zu", len);
        Bytes ip = pt;
        CHECK(x.crypt(true, t, ip.data(), ip.data(), len));
        CHECK_MSG(ip == ct, "xts in-place enc len=%zu", len);
    }
    // A wrong tweak must not decrypt.
    const Bytes pt = rnd(512);
    uint8_t t1[16] = {1}, t2[16] = {2};
    Bytes ct(512), bad(512);
    CHECK(x.crypt(true, t1, pt.data(), ct.data(), 512));
    CHECK(x.crypt(false, t2, ct.data(), bad.data(), 512));
    CHECK(bad != pt);
}

void testCcmStructureAndTamper() {
    const Bytes key = rnd(32), nonce = rnd(12), aad = rnd(9), pt = rnd(70);
    Bytes ct(pt.size());
    uint8_t tag[16];
    CHECK(aesCcmSeal(key.data(), 32, nonce.data(), 12, aad.data(), aad.size(), pt.data(), pt.size(), ct.data(), tag, 16));
    Bytes out(pt.size());
    CHECK(aesCcmOpen(key.data(), 32, nonce.data(), 12, aad.data(), aad.size(), ct.data(), ct.size(), tag, 16, out.data()));
    CHECK(out == pt);

    auto expectFail = [&](const char* what, const Bytes& k, const Bytes& n, const Bytes& a, const Bytes& c,
                          const uint8_t* t) {
        Bytes o(c.size(), 0xAA);
        const bool ok = aesCcmOpen(k.data(), k.size(), n.data(), n.size(), P(a), a.size(), P(c), c.size(), t, 16, o.data());
        CHECK_MSG(!ok, "tamper accepted: %s", what);
        bool wiped = true;
        for (uint8_t b : o) wiped &= (b == 0);
        CHECK_MSG(wiped, "plaintext left behind after failed open: %s", what);
    };
    for (size_t i = 0; i < ct.size(); i += 17) {
        Bytes c2 = ct;
        c2[i] ^= 0x01;
        expectFail("ciphertext bit", key, nonce, aad, c2, tag);
    }
    for (int i = 0; i < 16; ++i) {
        uint8_t t2[16];
        std::memcpy(t2, tag, 16);
        t2[i] ^= 0x80;
        expectFail("tag bit", key, nonce, aad, ct, t2);
    }
    Bytes a2 = aad;
    a2[0] ^= 1;
    expectFail("aad", key, nonce, a2, ct, tag);
    Bytes n2 = nonce;
    n2[11] ^= 1;
    expectFail("nonce", key, n2, aad, ct, tag);
    Bytes k2 = key;
    k2[31] ^= 1;
    expectFail("key", k2, nonce, aad, ct, tag);

    // Parameter validation.
    uint8_t t[16], c1[4];
    const uint8_t d[4] = {0};
    const Bytes nonce16 = rnd(16);   // long enough for every nonceLen below, so a rejected call never reads past it
    CHECK(!aesCcmSeal(key.data(), 32, nonce16.data(), 6, nullptr, 0, d, 4, c1, t, 8));    // nonce too short
    CHECK(!aesCcmSeal(key.data(), 32, nonce16.data(), 14, nullptr, 0, d, 4, c1, t, 8));   // nonce too long
    CHECK(!aesCcmSeal(key.data(), 32, nonce.data(), 12, nullptr, 0, d, 4, c1, t, 7));   // odd tag length
    CHECK(!aesCcmSeal(key.data(), 32, nonce.data(), 12, nullptr, 0, d, 4, c1, t, 2));   // tag too short
    CHECK(!aesCcmSeal(key.data(), 32, nonce.data(), 12, nullptr, 0, d, 4, c1, t, 18));  // tag too long
    CHECK(!aesCcmSeal(key.data(), 20, nonce.data(), 12, nullptr, 0, d, 4, c1, t, 8));   // bad key length
    // A 7-byte nonce leaves L=8, no message-length limit below 2^64; a 13-byte nonce leaves L=2 (max 65535).
    const Bytes nonce13 = rnd(13);
    Bytes big(65536);
    Bytes bigOut(65536);
    CHECK(!aesCcmSeal(key.data(), 32, nonce13.data(), 13, nullptr, 0, big.data(), big.size(), bigOut.data(), t, 16));
    big.resize(65535);
    bigOut.resize(65535);
    CHECK(aesCcmSeal(key.data(), 32, nonce13.data(), 13, nullptr, 0, big.data(), big.size(), bigOut.data(), t, 16));
}

void testGcmChachaTamper() {
    const Bytes key = rnd(32), pt = rnd(61), aad = rnd(5);
    for (size_t ivLen : {12u, 16u, 8u}) {
        const Bytes iv = rnd(ivLen);
        Bytes ct(pt.size());
        uint8_t tag[16];
        CHECK(aesGcmSeal(key.data(), 32, iv.data(), iv.size(), aad.data(), aad.size(), pt.data(), pt.size(), ct.data(), tag));
        Bytes out(pt.size(), 0xAA);
        Bytes c2 = ct;
        c2[3] ^= 1;
        CHECK(!aesGcmOpen(key.data(), 32, iv.data(), iv.size(), aad.data(), aad.size(), c2.data(), c2.size(), tag, out.data()));
        bool wiped = true;
        for (uint8_t b : out) wiped &= (b == 0);
        CHECK(wiped);
        uint8_t t2[16];
        std::memcpy(t2, tag, 16);
        t2[15] ^= 1;
        CHECK(!aesGcmOpen(key.data(), 32, iv.data(), iv.size(), aad.data(), aad.size(), ct.data(), ct.size(), t2, out.data()));
    }
    CHECK(!aesGcmSeal(key.data(), 32, nullptr, 12, nullptr, 0, pt.data(), pt.size(), nullptr, nullptr));
    uint8_t tag[16], dummy[1];
    const uint8_t iv0[1] = {0};
    CHECK(!aesGcmSeal(key.data(), 32, iv0, 0, nullptr, 0, nullptr, 0, dummy, tag));    // empty IV
    CHECK(!aesGcmSeal(key.data(), 17, iv0, 1, nullptr, 0, nullptr, 0, dummy, tag));    // bad key length

    const Bytes nonce = rnd(12);
    Bytes ct(pt.size());
    CHECK(chaCha20Poly1305Seal(key.data(), nonce.data(), aad.data(), aad.size(), pt.data(), pt.size(), ct.data(), tag));
    Bytes out(pt.size(), 0xAA);
    Bytes c2 = ct;
    c2[0] ^= 1;
    CHECK(!chaCha20Poly1305Open(key.data(), nonce.data(), aad.data(), aad.size(), c2.data(), c2.size(), tag, out.data()));
    bool wiped = true;
    for (uint8_t b : out) wiped &= (b == 0);
    CHECK(wiped);
    // In place.
    Bytes buf = pt;
    uint8_t tag2[16];
    CHECK(chaCha20Poly1305Seal(key.data(), nonce.data(), aad.data(), aad.size(), buf.data(), buf.size(), buf.data(), tag2));
    CHECK(buf == ct && std::memcmp(tag, tag2, 16) == 0);
    CHECK(chaCha20Poly1305Open(key.data(), nonce.data(), aad.data(), aad.size(), buf.data(), buf.size(), tag2, buf.data()));
    CHECK(buf == pt);

    // Reusable AesGcmCtx across key lengths, IV lengths, reuse, move, and tamper rejection.
    {
        AesGcmCtx uninit;
        CHECK(!uninit.ready());
        CHECK(!uninit.seal(nonce.data(), 12, nullptr, 0, pt.data(), pt.size(), ct.data(), tag));
        for (size_t kl : {16u, 24u, 32u}) {
            const Bytes gk = rnd(kl);
            AesGcmCtx ctx;
            CHECK(ctx.init(gk.data(), kl));
            CHECK(ctx.ready());
            AesGcmCtx moved(std::move(ctx));
            CHECK(!ctx.ready() && moved.ready());
            for (size_t ivLen : {12u, 16u}) {
                const Bytes iv = rnd(ivLen);
                Bytes cOne(pt.size()), cCtx(pt.size()), outCtx(pt.size());
                uint8_t tOne[16], tCtx[16];
                CHECK(aesGcmSeal(gk.data(), kl, iv.data(), ivLen, aad.data(), aad.size(), pt.data(), pt.size(), cOne.data(), tOne));
                CHECK(moved.seal(iv.data(), ivLen, aad.data(), aad.size(), pt.data(), pt.size(), cCtx.data(), tCtx));
                CHECK(cCtx == cOne && std::memcmp(tCtx, tOne, 16) == 0);
                CHECK(moved.open(iv.data(), ivLen, aad.data(), aad.size(), cCtx.data(), cCtx.size(), tCtx, outCtx.data()));
                CHECK(outCtx == pt);
                cCtx[0] ^= 0x80;
                std::fill(outCtx.begin(), outCtx.end(), 0x55);
                CHECK(!moved.open(iv.data(), ivLen, aad.data(), aad.size(), cCtx.data(), cCtx.size(), tCtx, outCtx.data()));
                for (uint8_t b : outCtx) CHECK(b == 0);
            }
        }
    }

    // AesGcmCtx keeps its key between calls and only re-initialises the IV: a long random mix of seal / open, IV lengths,
    // AAD and message sizes (including empty ones), rejected tags in between, must stay identical to the one-shot API.
    {
        for (size_t kl : {16u, 32u}) {
            const Bytes gk = rnd(kl);
            AesGcmCtx ctx;
            CHECK(ctx.init(gk.data(), kl));
            const size_t ivLens[] = {1, 12, 16, 12, 33, 12};
            const size_t sizes[] = {0, 1, 15, 16, 17, 100, 4096};
            for (int round = 0; round < 300; ++round) {
                const size_t ivLen = ivLens[static_cast<size_t>(rnd(1)[0]) % 6];
                const size_t n = sizes[static_cast<size_t>(rnd(1)[0]) % 7];
                const size_t aadN = static_cast<size_t>(rnd(1)[0]) % 40;
                const Bytes iv = rnd(ivLen), msg = rnd(n), ad = rnd(aadN);
                Bytes cRef(n), cCtx(n), back(n);
                uint8_t tRef[16], tCtx[16];
                CHECK(aesGcmSeal(gk.data(), kl, iv.data(), ivLen, P(ad), aadN, P(msg), n, n ? cRef.data() : nullptr, tRef));
                if (rnd(1)[0] & 1) {
                    CHECK(ctx.seal(iv.data(), ivLen, P(ad), aadN, P(msg), n, n ? cCtx.data() : nullptr, tCtx));
                    CHECK(cCtx == cRef && std::memcmp(tCtx, tRef, 16) == 0);
                    CHECK(ctx.open(iv.data(), ivLen, P(ad), aadN, P(cCtx), n, tCtx, n ? back.data() : nullptr));
                    CHECK(back == msg);
                } else {
                    // open something the one-shot API sealed, then a forged tag (must fail and not poison the next call)
                    CHECK(ctx.open(iv.data(), ivLen, P(ad), aadN, P(cRef), n, tRef, n ? back.data() : nullptr));
                    CHECK(back == msg);
                    uint8_t bad[16];
                    std::memcpy(bad, tRef, 16);
                    bad[round % 16] ^= 0x01;
                    std::fill(back.begin(), back.end(), 0x77);
                    CHECK(!ctx.open(iv.data(), ivLen, P(ad), aadN, P(cRef), n, bad, n ? back.data() : nullptr));
                    for (uint8_t b : back) CHECK(b == 0);
                }
            }
        }
    }

    // Reusable XChaCha20Poly1305Ctx across multiple nonces, AAD, move, and tamper rejection.
    {
        XChaCha20Poly1305Ctx uninit;
        CHECK(!uninit.ready());
        uint8_t n24[24] = {0};
        CHECK(!uninit.seal(n24, nullptr, 0, pt.data(), pt.size(), ct.data(), tag));
        XChaCha20Poly1305Ctx xctx;
        CHECK(xctx.init(key.data()));
        CHECK(xctx.ready());
        XChaCha20Poly1305Ctx moved;
        moved = std::move(xctx);
        CHECK(!xctx.ready() && moved.ready());
        for (int round = 0; round < 4; ++round) {
            const Bytes rnonce = rnd(24), rpt = rnd(static_cast<size_t>(round * 19)), raad = rnd(static_cast<size_t>(round * 3));
            Bytes xc(rpt.size()), xo(rpt.size());
            uint8_t xtag[16];
            CHECK(moved.seal(rnonce.data(), P(raad), raad.size(), P(rpt), rpt.size(),
                             xc.empty() ? nullptr : xc.data(), xtag));
            CHECK(moved.open(rnonce.data(), P(raad), raad.size(), P(xc), xc.size(), xtag,
                             xo.empty() ? nullptr : xo.data()));
            CHECK(xo == rpt);
            if (!xc.empty()) {
                xc[0] ^= 1;
                std::fill(xo.begin(), xo.end(), 0x33);
                CHECK(!moved.open(rnonce.data(), P(raad), raad.size(), P(xc), xc.size(), xtag, xo.data()));
                for (uint8_t b : xo) CHECK(b == 0);
            }
        }
    }
}

void testMisc() {
    uint8_t buf[32];
    std::memset(buf, 0xAB, sizeof(buf));
    zeroize(buf, sizeof(buf));
    for (uint8_t b : buf) CHECK(b == 0);
    zeroize(nullptr, 10);   // must not crash
    zeroize(buf, 0);
    CHECK(constantTimeEqual("abc", "abc", 3));
    CHECK(!constantTimeEqual("abc", "abd", 3));
    CHECK(constantTimeEqual(nullptr, nullptr, 0));
    uint8_t r1[32] = {0}, r2[32] = {0};
    CHECK(randomBytes(r1, 32) && randomBytes(r2, 32));
    CHECK(std::memcmp(r1, r2, 32) != 0);
    CHECK(randomBytes(nullptr, 0));
    CHECK(!randomBytes(nullptr, 4));
    AesKey k;
    uint8_t key[32] = {0};
    CHECK(!k.setEncrypt(key, 15) && !k.setEncrypt(key, 0) && !k.setDecrypt(nullptr, 16));
    CHECK(k.setEncrypt(key, 16) && k.setEncrypt(key, 24) && k.setEncrypt(key, 32));
}

// ── 3. mbedTLS differential oracle + benchmark (transitional) ──────────────────────────────────────

#ifdef VE_WITH_MBEDTLS_ORACLE

mbedtls_md_type_t mdOf(Hash h) {
    switch (h) {
        case Hash::Md5: return MBEDTLS_MD_MD5;
        case Hash::Sha1: return MBEDTLS_MD_SHA1;
        case Hash::Sha224: return MBEDTLS_MD_SHA224;
        case Hash::Sha256: return MBEDTLS_MD_SHA256;
        case Hash::Sha384: return MBEDTLS_MD_SHA384;
        case Hash::Sha512: return MBEDTLS_MD_SHA512;
        case Hash::Sha3_224: return MBEDTLS_MD_SHA3_224;
        case Hash::Sha3_256: return MBEDTLS_MD_SHA3_256;
        case Hash::Sha3_384: return MBEDTLS_MD_SHA3_384;
        case Hash::Sha3_512: return MBEDTLS_MD_SHA3_512;
        case Hash::Ripemd160: return MBEDTLS_MD_RIPEMD160;
    }
    return MBEDTLS_MD_NONE;
}

void oracleBase64(int rounds) {
    for (int r = 0; r < rounds; ++r) {
        const Bytes raw = rnd(static_cast<size_t>(std::rand() % 400));
        std::string mine = b64(raw);
        std::string theirs(mine.size() + 4, '\0');
        size_t olen = 0;
        CHECK(mbedtls_base64_encode(reinterpret_cast<unsigned char*>(theirs.data()), theirs.size(), &olen, P(raw), raw.size()) == 0);
        theirs.resize(olen);
        CHECK(mine == theirs);
        Bytes dec(raw.size() + 8);
        size_t dlen = 0;
        CHECK(mbedtls_base64_decode(dec.data(), dec.size(), &dlen, reinterpret_cast<const unsigned char*>(mine.data()), mine.size()) == 0);
        dec.resize(dlen);
        CHECK(dec == raw);
    }
}

void oracleHashHmacPbkdf2(int rounds) {
    for (Hash h : kAllHashes) {
        const mbedtls_md_info_t* info = mbedtls_md_info_from_type(mdOf(h));
        CHECK(info != nullptr);
        if (!info) continue;
        CHECK(mbedtls_md_get_size(info) == hashSize(h));
        for (int r = 0; r < rounds; ++r) {
            const Bytes m = rnd(g_rng() % 700), key = rnd(g_rng() % 300);
            Bytes a(hashSize(h)), b(hashSize(h));
            vecrypto::hash(h, P(m), m.size(), a.data());
            CHECK(mbedtls_md(info, P(m) ? m.data() : reinterpret_cast<const uint8_t*>(""), m.size(), b.data()) == 0);
            CHECK_MSG(a == b, "oracle hash alg=%d len=%zu", static_cast<int>(h), m.size());
            vecrypto::hmac(h, P(key), key.size(), P(m), m.size(), a.data());
            CHECK(mbedtls_md_hmac(info, P(key) ? key.data() : reinterpret_cast<const uint8_t*>(""), key.size(),
                                  P(m) ? m.data() : reinterpret_cast<const uint8_t*>(""), m.size(), b.data()) == 0);
            CHECK_MSG(a == b, "oracle hmac alg=%d klen=%zu mlen=%zu", static_cast<int>(h), key.size(), m.size());
        }
        for (int r = 0; r < 3; ++r) {
            const Bytes pw = rnd(1 + g_rng() % 100), salt = rnd(1 + g_rng() % 40);
            const uint32_t iters = 1 + static_cast<uint32_t>(g_rng() % 300);
            const size_t dk = 1 + g_rng() % 150;
            Bytes a(dk), b(dk);
            CHECK(pbkdf2(h, pw.data(), pw.size(), salt.data(), salt.size(), iters, a.data(), dk));
            CHECK(mbedtls_pkcs5_pbkdf2_hmac_ext(mdOf(h), pw.data(), pw.size(), salt.data(), salt.size(), iters,
                                                 static_cast<uint32_t>(dk), b.data()) == 0);
            CHECK_MSG(a == b, "oracle pbkdf2 alg=%d iters=%u dk=%zu", static_cast<int>(h), iters, dk);
        }
    }
}

void oracleAes(int rounds) {
    for (int r = 0; r < rounds; ++r) {
        // XTS
        for (size_t keyLen : {32u, 64u}) {
            const Bytes key = rnd(keyLen);
            uint8_t tw[16];
            for (auto& t : tw) t = static_cast<uint8_t>(g_rng());
            const size_t len = 16 + g_rng() % 1200;
            const Bytes pt = rnd(len);
            AesXts x;
            CHECK(x.setKey(key.data(), keyLen));
            mbedtls_aes_xts_context me, md;
            mbedtls_aes_xts_init(&me);
            mbedtls_aes_xts_init(&md);
            CHECK(mbedtls_aes_xts_setkey_enc(&me, key.data(), static_cast<unsigned>(keyLen * 8)) == 0);
            CHECK(mbedtls_aes_xts_setkey_dec(&md, key.data(), static_cast<unsigned>(keyLen * 8)) == 0);
            Bytes a(len), b(len), a2(len), b2(len);
            CHECK(x.crypt(true, tw, pt.data(), a.data(), len));
            CHECK(mbedtls_aes_crypt_xts(&me, MBEDTLS_AES_ENCRYPT, len, tw, pt.data(), b.data()) == 0);
            CHECK_MSG(a == b, "oracle xts enc keylen=%zu len=%zu", keyLen, len);
            CHECK(x.crypt(false, tw, a.data(), a2.data(), len));
            CHECK(mbedtls_aes_crypt_xts(&md, MBEDTLS_AES_DECRYPT, len, tw, b.data(), b2.data()) == 0);
            CHECK_MSG(a2 == b2 && a2 == pt, "oracle xts dec keylen=%zu len=%zu", keyLen, len);
            mbedtls_aes_xts_free(&me);
            mbedtls_aes_xts_free(&md);
        }
        // CCM, the BitLocker shape and random shapes.
        {
            const size_t keyLen = (r % 3 == 0) ? 16 : (r % 3 == 1 ? 24 : 32);
            const size_t nonceLen = 7 + g_rng() % 7;
            const size_t tagLen = 4 + 2 * (g_rng() % 7);
            const Bytes key = rnd(keyLen), nonce = rnd(nonceLen), aad = rnd(g_rng() % 80), pt = rnd(g_rng() % 200);
            Bytes ct(pt.size()), ct2(pt.size()), tag(tagLen), tag2(tagLen);
            CHECK(aesCcmSeal(key.data(), keyLen, nonce.data(), nonceLen, P(aad), aad.size(), P(pt), pt.size(), ct.data(),
                             tag.data(), tagLen));
            mbedtls_ccm_context cc;
            mbedtls_ccm_init(&cc);
            CHECK(mbedtls_ccm_setkey(&cc, MBEDTLS_CIPHER_ID_AES, key.data(), static_cast<unsigned>(keyLen * 8)) == 0);
            CHECK(mbedtls_ccm_encrypt_and_tag(&cc, pt.size(), nonce.data(), nonceLen, P(aad), aad.size(), P(pt),
                                              ct2.data(), tag2.data(), tagLen) == 0);
            CHECK_MSG(ct == ct2 && tag == tag2, "oracle ccm keylen=%zu nonce=%zu tag=%zu", keyLen, nonceLen, tagLen);
            mbedtls_ccm_free(&cc);
        }
        // GCM with assorted IV lengths
        {
            const size_t ivLen = 1 + g_rng() % 40;
            const Bytes key = rnd(16 + 16 * (g_rng() % 2)), iv = rnd(ivLen), aad = rnd(g_rng() % 50), pt = rnd(g_rng() % 300);
            Bytes ct(pt.size()), ct2(pt.size());
            uint8_t tag[16], tag2[16];
            CHECK(aesGcmSeal(key.data(), key.size(), iv.data(), ivLen, P(aad), aad.size(), P(pt), pt.size(), ct.data(), tag));
            mbedtls_gcm_context g;
            mbedtls_gcm_init(&g);
            CHECK(mbedtls_gcm_setkey(&g, MBEDTLS_CIPHER_ID_AES, key.data(), static_cast<unsigned>(key.size() * 8)) == 0);
            CHECK(mbedtls_gcm_crypt_and_tag(&g, MBEDTLS_GCM_ENCRYPT, pt.size(), iv.data(), ivLen, P(aad) ? aad.data() : tag,
                                            aad.size(), P(pt) ? pt.data() : tag, ct2.data(), 16, tag2) == 0);
            CHECK_MSG(ct == ct2 && std::memcmp(tag, tag2, 16) == 0, "oracle gcm iv=%zu", ivLen);
            mbedtls_gcm_free(&g);
        }
        // CFB128 / CTR / CBC state carry
        {
            const size_t keyLen = 16 + 8 * (g_rng() % 3);
            const Bytes key = rnd(keyLen), iv = rnd(16), pt = rnd(1 + g_rng() % 400);
            AesKey ek;
            CHECK(ek.setEncrypt(key.data(), keyLen));
            mbedtls_aes_context m;
            mbedtls_aes_init(&m);
            CHECK(mbedtls_aes_setkey_enc(&m, key.data(), static_cast<unsigned>(keyLen * 8)) == 0);
            // CFB
            uint8_t v1[16], v2[16];
            std::memcpy(v1, iv.data(), 16);
            std::memcpy(v2, iv.data(), 16);
            size_t o1 = 0, o2 = 0;
            Bytes a(pt.size()), b(pt.size());
            aesCfb128(ek, true, o1, v1, pt.data(), a.data(), pt.size());
            CHECK(mbedtls_aes_crypt_cfb128(&m, MBEDTLS_AES_ENCRYPT, pt.size(), &o2, v2, pt.data(), b.data()) == 0);
            CHECK_MSG(a == b && o1 == o2 && std::memcmp(v1, v2, 16) == 0, "oracle cfb len=%zu", pt.size());
            // CTR
            std::memcpy(v1, iv.data(), 16);
            std::memcpy(v2, iv.data(), 16);
            uint8_t s1[16] = {0}, s2[16] = {0};
            o1 = o2 = 0;
            aesCtr128(ek, o1, v1, s1, pt.data(), a.data(), pt.size());
            CHECK(mbedtls_aes_crypt_ctr(&m, pt.size(), &o2, v2, s2, pt.data(), b.data()) == 0);
            CHECK_MSG(a == b && o1 == o2 && std::memcmp(v1, v2, 16) == 0, "oracle ctr len=%zu", pt.size());
            mbedtls_aes_free(&m);
        }
        // ChaCha20-Poly1305
        {
            const Bytes key = rnd(32), nonce = rnd(12), aad = rnd(g_rng() % 40), pt = rnd(g_rng() % 300);
            Bytes ct(pt.size()), ct2(pt.size());
            uint8_t tag[16], tag2[16];
            CHECK(chaCha20Poly1305Seal(key.data(), nonce.data(), P(aad), aad.size(), P(pt), pt.size(), ct.data(), tag));
            mbedtls_chachapoly_context c;
            mbedtls_chachapoly_init(&c);
            CHECK(mbedtls_chachapoly_setkey(&c, key.data()) == 0);
            CHECK(mbedtls_chachapoly_encrypt_and_tag(&c, pt.size(), nonce.data(), P(aad) ? aad.data() : tag, aad.size(),
                                                     P(pt) ? pt.data() : tag, ct2.data(), tag2) == 0);
            CHECK_MSG(ct == ct2 && std::memcmp(tag, tag2, 16) == 0, "oracle chachapoly");
            mbedtls_chachapoly_free(&c);
        }
    }
}

double secondsSince(std::chrono::steady_clock::time_point t0) {
    return std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
}

void bench() {
    std::printf("\nthroughput (higher is better), BoringSSL-backed ve_crypto vs mbedTLS 3.6:\n");
    // XTS on 512-byte and 4096-byte sectors, the engine's hot path (reads are the decrypt direction).
    for (size_t sector : {512u, 4096u}) {
        for (bool enc : {true, false}) {
            const Bytes key = rnd(64);
            Bytes buf = rnd(sector);
            AesXts x;
            x.setKey(key.data(), 64);
            mbedtls_aes_xts_context me;
            mbedtls_aes_xts_init(&me);
            if (enc) mbedtls_aes_xts_setkey_enc(&me, key.data(), 512);
            else mbedtls_aes_xts_setkey_dec(&me, key.data(), 512);
            uint8_t tw[16] = {0};
            const size_t iters = (64u << 20) / sector;
            auto t0 = std::chrono::steady_clock::now();
            for (size_t i = 0; i < iters; ++i) {
                tw[0] = static_cast<uint8_t>(i);
                x.crypt(enc, tw, buf.data(), buf.data(), sector);
            }
            const double a = 64.0 / secondsSince(t0);
            t0 = std::chrono::steady_clock::now();
            for (size_t i = 0; i < iters; ++i) {
                tw[0] = static_cast<uint8_t>(i);
                mbedtls_aes_crypt_xts(&me, enc ? MBEDTLS_AES_ENCRYPT : MBEDTLS_AES_DECRYPT, sector, tw, buf.data(), buf.data());
            }
            const double b = 64.0 / secondsSince(t0);
            mbedtls_aes_xts_free(&me);
            std::printf("  AES-256-XTS %4zu B %s   ve_crypto %7.1f MB/s   mbedTLS %7.1f MB/s\n", sector,
                        enc ? "encrypt" : "decrypt", a, b);
        }
    }
    // PBKDF2-HMAC-SHA512, the VeraCrypt / LUKS cost centre.
    {
        const Bytes pw = rnd(16), salt = rnd(64);
        uint8_t o[64];
        auto t0 = std::chrono::steady_clock::now();
        pbkdf2(Hash::Sha512, pw.data(), pw.size(), salt.data(), salt.size(), 200000, o, 64);
        const double a = secondsSince(t0);
        t0 = std::chrono::steady_clock::now();
        mbedtls_pkcs5_pbkdf2_hmac_ext(MBEDTLS_MD_SHA512, pw.data(), pw.size(), salt.data(), salt.size(), 200000, 64, o);
        const double b = secondsSince(t0);
        std::printf("  PBKDF2-SHA512, 200000 iters     ve_crypto %7.2f s      mbedTLS %7.2f s\n", a, b);
        for (auto [alg, mdt, nm] : {std::tuple<Hash, mbedtls_md_type_t, const char*>{Hash::Sha256, MBEDTLS_MD_SHA256, "SHA256"},
                                    {Hash::Sha1, MBEDTLS_MD_SHA1, "SHA1  "}}) {
            t0 = std::chrono::steady_clock::now();
            pbkdf2(alg, pw.data(), pw.size(), salt.data(), salt.size(), 500000, o, 32);
            const double x = secondsSince(t0);
            t0 = std::chrono::steady_clock::now();
            mbedtls_pkcs5_pbkdf2_hmac_ext(mdt, pw.data(), pw.size(), salt.data(), salt.size(), 500000, 32, o);
            const double y = secondsSince(t0);
            std::printf("  PBKDF2-%s, 500000 iters    ve_crypto %7.2f s      mbedTLS %7.2f s\n", nm, x, y);
        }
        t0 = std::chrono::steady_clock::now();
        pbkdf2(Hash::Sha3_256, pw.data(), pw.size(), salt.data(), salt.size(), 50000, o, 32);
        const double c = secondsSince(t0);
        t0 = std::chrono::steady_clock::now();
        mbedtls_pkcs5_pbkdf2_hmac_ext(MBEDTLS_MD_SHA3_256, pw.data(), pw.size(), salt.data(), salt.size(), 50000, 32, o);
        const double d = secondsSince(t0);
        std::printf("  PBKDF2-SHA3-256, 50000 iters    ve_crypto %7.2f s      mbedTLS %7.2f s\n", c, d);
        t0 = std::chrono::steady_clock::now();
        pbkdf2(Hash::Ripemd160, pw.data(), pw.size(), salt.data(), salt.size(), 200000, o, 64);
        const double e = secondsSince(t0);
        t0 = std::chrono::steady_clock::now();
        mbedtls_pkcs5_pbkdf2_hmac_ext(MBEDTLS_MD_RIPEMD160, pw.data(), pw.size(), salt.data(), salt.size(), 200000, 64, o);
        const double f = secondsSince(t0);
        std::printf("  PBKDF2-RIPEMD160, 200000 iters  ve_crypto %7.2f s      mbedTLS %7.2f s\n", e, f);
    }
    // CCM on the BitLocker datum shape is tiny; GCM bulk is the interesting one.
    {
        const Bytes key = rnd(32), iv = rnd(12);
        Bytes pt = rnd(1 << 20), ct(1 << 20);
        uint8_t tag[16];
        auto t0 = std::chrono::steady_clock::now();
        for (int i = 0; i < 64; ++i) aesGcmSeal(key.data(), 32, iv.data(), 12, nullptr, 0, pt.data(), pt.size(), ct.data(), tag);
        const double a = 64.0 / secondsSince(t0);
        mbedtls_gcm_context g;
        mbedtls_gcm_init(&g);
        mbedtls_gcm_setkey(&g, MBEDTLS_CIPHER_ID_AES, key.data(), 256);
        t0 = std::chrono::steady_clock::now();
        for (int i = 0; i < 64; ++i)
            mbedtls_gcm_crypt_and_tag(&g, MBEDTLS_GCM_ENCRYPT, pt.size(), iv.data(), 12, tag, 0, pt.data(), ct.data(), 16, tag);
        const double b = 64.0 / secondsSince(t0);
        mbedtls_gcm_free(&g);
        std::printf("  AES-256-GCM 1 MiB buffers       ve_crypto %7.1f MB/s   mbedTLS %7.1f MB/s\n", a, b);
    }
}
#endif  // VE_WITH_MBEDTLS_ORACLE

}  // namespace

int main(int argc, char** argv) {
    bool wantBench = false;
    for (int i = 1; i < argc; ++i)
        if (std::strcmp(argv[i], "--bench") == 0) wantBench = true;
    (void)wantBench;

    std::printf("ve_crypto_test\n");
    runVectors();
    testChunkedHash();
    testHmacReuse();
    testPbkdf2Params();
    testPbkdf2Block();
    testBase64();
    testHasAssembly();
    testXtsStructure();
    testCcmStructureAndTamper();
    testGcmChachaTamper();
    testMisc();
#ifdef VE_WITH_MBEDTLS_ORACLE
    oracleHashHmacPbkdf2(25);
    oracleAes(300);
    oracleBase64(200);
    std::printf("  differential run against mbedTLS: done\n");
    if (wantBench) bench();
#else
    if (wantBench) std::printf("  --bench needs a build with -DVE_WITH_MBEDTLS_ORACLE\n");
#endif
    std::printf("%d checks, %d failed\n", g_checks, g_fail);
    return g_fail == 0 ? 0 : 1;
}
