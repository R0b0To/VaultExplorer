#include "cipher_shim.h"
#include <openssl/aes.h>
#include "crypto/ve_crypto.h"
#include "Serpent.h"
#include "Twofish.h"
#include "Camellia.h"
#include "kuznyechik.h"
#include "Whirlpool.h"
#include "Streebog.h"
#include "blake2s.h"
#include "argon2.h"
#include <cstring>
#include <algorithm>
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <future>
#include <mutex>
#include <thread>
#include <vector>

bool blockCipherSetKey(BlockCipherContext& ctx, CipherId id,
                        const unsigned char* key, size_t keyLen) {
    ctx.id = id;
    if (id == CipherId::kAes) {
        static_assert(sizeof(AesCtxPair) <= sizeof(ctx.scheduleStorage), "scheduleStorage too small for AesCtxPair");
        AesCtxPair* pair = reinterpret_cast<AesCtxPair*>(ctx.scheduleStorage);
        const int keyBits = (keyLen == 16) ? 128 : 256;
        pair->rounds = (keyBits == 128) ? 10 : 14;

#if defined(HAVE_ARM64_AES_INTRINSICS)
        AES_KEY enc_tmp;
        if (AES_set_encrypt_key(key, keyBits, &enc_tmp) != 0) return false;
        const int nr = pair->rounds;
        for (int i = 0; i <= nr; i++) {
            uint8x16_t k = vld1q_u8(reinterpret_cast<const uint8_t*>(&enc_tmp.rd_key[i * 4]));
            pair->arm_enc_rk[i] = k;
            if (i > 0 && i < nr) {
                pair->arm_dec_rk[nr - i] = vaesimcq_u8(k);
            } else {
                pair->arm_dec_rk[nr - i] = k;
            }
        }
        return true;
#else
        if (AES_set_encrypt_key(key, keyBits, &pair->enc) != 0) return false;
        if (AES_set_decrypt_key(key, keyBits, &pair->dec) != 0) return false;
        return true;
#endif
    } else if (id == CipherId::kSerpent) {
        serpent_set_key(key, ctx.scheduleStorage);
        return true;
    } else if (id == CipherId::kTwofish) {
        TwofishInstance* inst = reinterpret_cast<TwofishInstance*>(ctx.scheduleStorage);
        twofish_set_key(inst, reinterpret_cast<const u4byte*>(key));
        return true;
    } else if (id == CipherId::kCamellia) {
        camellia_set_key(key, ctx.scheduleStorage);
        return true;
    } else if (id == CipherId::kKuznyechik) {
        kuznyechik_set_key(key, reinterpret_cast<kuznyechik_kds*>(ctx.scheduleStorage));
        return true;
    }
    return false;
}

void blockCipherEncryptBlock(const BlockCipherContext& ctx,
                              const unsigned char in[kBlockSizeBytes],
                              unsigned char out[kBlockSizeBytes]) {
    if (ctx.id == CipherId::kAes) {
        const AesCtxPair* pair = reinterpret_cast<const AesCtxPair*>(ctx.scheduleStorage);
#if defined(HAVE_ARM64_AES_INTRINSICS)
        uint8x16_t b = vld1q_u8(in);
        const int nr = pair->rounds;
        for (int i = 0; i < nr - 1; i++) {
            b = vaesmcq_u8(vaeseq_u8(b, pair->arm_enc_rk[i]));
        }
        b = vaeseq_u8(b, pair->arm_enc_rk[nr - 1]);
        b = veorq_u8(b, pair->arm_enc_rk[nr]);
        vst1q_u8(out, b);
#else
        AES_encrypt(in, out, &pair->enc);
#endif
    } else if (ctx.id == CipherId::kSerpent) {
        unsigned char* ks = const_cast<unsigned char*>(ctx.scheduleStorage);
        serpent_encrypt(in, out, ks);
    } else if (ctx.id == CipherId::kTwofish) {
        TwofishInstance* inst = const_cast<TwofishInstance*>(reinterpret_cast<const TwofishInstance*>(ctx.scheduleStorage));
        u4byte blockIn[4];
        u4byte blockOut[4];
        std::memcpy(blockIn, in, 16);
        twofish_encrypt(inst, blockIn, blockOut);
        std::memcpy(out, blockOut, 16);
    } else if (ctx.id == CipherId::kCamellia) {
        unsigned char* ks = const_cast<unsigned char*>(ctx.scheduleStorage);
        camellia_encrypt(in, out, ks);
    } else if (ctx.id == CipherId::kKuznyechik) {
        auto* kds = const_cast<kuznyechik_kds*>(reinterpret_cast<const kuznyechik_kds*>(ctx.scheduleStorage));
        kuznyechik_encrypt_block(out, in, kds);
    }
}

void blockCipherDecryptBlock(const BlockCipherContext& ctx,
                              const unsigned char in[kBlockSizeBytes],
                              unsigned char out[kBlockSizeBytes]) {
    if (ctx.id == CipherId::kAes) {
        const AesCtxPair* pair = reinterpret_cast<const AesCtxPair*>(ctx.scheduleStorage);
#if defined(HAVE_ARM64_AES_INTRINSICS)
        uint8x16_t b = vld1q_u8(in);
        const int nr = pair->rounds;
        for (int i = 0; i < nr - 1; i++) {
            b = vaesimcq_u8(vaesdq_u8(b, pair->arm_dec_rk[i]));
        }
        b = vaesdq_u8(b, pair->arm_dec_rk[nr - 1]);
        b = veorq_u8(b, pair->arm_dec_rk[nr]);
        vst1q_u8(out, b);
#else
        AES_decrypt(in, out, &pair->dec);
#endif
    } else if (ctx.id == CipherId::kSerpent) {
        unsigned char* ks = const_cast<unsigned char*>(ctx.scheduleStorage);
        serpent_decrypt(in, out, ks);
    } else if (ctx.id == CipherId::kTwofish) {
        TwofishInstance* inst = const_cast<TwofishInstance*>(reinterpret_cast<const TwofishInstance*>(ctx.scheduleStorage));
        u4byte blockIn[4];
        u4byte blockOut[4];
        std::memcpy(blockIn, in, 16);
        twofish_decrypt(inst, blockIn, blockOut);
        std::memcpy(out, blockOut, 16);
    } else if (ctx.id == CipherId::kCamellia) {
        unsigned char* ks = const_cast<unsigned char*>(ctx.scheduleStorage);
        camellia_decrypt(in, out, ks);
    } else if (ctx.id == CipherId::kKuznyechik) {
        auto* kds = const_cast<kuznyechik_kds*>(reinterpret_cast<const kuznyechik_kds*>(ctx.scheduleStorage));
        kuznyechik_decrypt_block(out, in, kds);
    }
}

// ── Custom HMAC & PBKDF2 Implementation for Whirlpool, Streebog, Blake2s ──

union HashCtx {
    WHIRLPOOL_CTX whirlpool;
    STREEBOG_CTX streebog;
    blake2s_state blake2s;
};

static void hashInit(HashId hash, HashCtx* ctx) {
    if (hash == HashId::kWhirlpool) {
        WHIRLPOOL_init(&ctx->whirlpool);
    } else if (hash == HashId::kStreebog) {
        STREEBOG_init(&ctx->streebog);
    } else if (hash == HashId::kBlake2s256) {
        blake2s_init(&ctx->blake2s);
    }
}

static void hashUpdate(HashId hash, HashCtx* ctx, const unsigned char* data, size_t len) {
    if (hash == HashId::kWhirlpool) {
        WHIRLPOOL_add(data, len, &ctx->whirlpool);
    } else if (hash == HashId::kStreebog) {
        STREEBOG_add(&ctx->streebog, data, len);
    } else if (hash == HashId::kBlake2s256) {
        blake2s_update(&ctx->blake2s, data, len);
    }
}

static void hashFinal(HashId hash, HashCtx* ctx, unsigned char* out) {
    if (hash == HashId::kWhirlpool) {
        WHIRLPOOL_finalize(&ctx->whirlpool, out);
    } else if (hash == HashId::kStreebog) {
        STREEBOG_finalize(&ctx->streebog, out);
    } else if (hash == HashId::kBlake2s256) {
        blake2s_final(&ctx->blake2s, out);
    }
}

static size_t hashDigestSize(HashId hash) {
    if (hash == HashId::kWhirlpool) return 64;
    if (hash == HashId::kStreebog) return 64;
    if (hash == HashId::kBlake2s256) return 32;
    return 0;
}

struct HmacPrecomputed {
    HashCtx innerCtx;
    HashCtx outerCtx; 
};

static void hmacPrecompute(HashId hash, const unsigned char* key, size_t keyLen,
                            HmacPrecomputed& pre) {
    size_t blockSize = 64;

    unsigned char k_ipad[64];
    unsigned char k_opad[64];
    std::memset(k_ipad, 0x36, 64);
    std::memset(k_opad, 0x5C, 64);

    unsigned char preparedKey[64] = {0};
    if (keyLen > blockSize) {
        HashCtx ctx;
        hashInit(hash, &ctx);
        hashUpdate(hash, &ctx, key, keyLen);
        hashFinal(hash, &ctx, preparedKey);
    } else {
        std::memcpy(preparedKey, key, keyLen);
    }

    for (size_t i = 0; i < blockSize; i++) {
        k_ipad[i] ^= preparedKey[i];
        k_opad[i] ^= preparedKey[i];
    }

    hashInit(hash, &pre.innerCtx);
    hashUpdate(hash, &pre.innerCtx, k_ipad, blockSize);

    hashInit(hash, &pre.outerCtx);
    hashUpdate(hash, &pre.outerCtx, k_opad, blockSize);
}

static void hashHmacFast(HashId hash, const HmacPrecomputed& pre,
                          const unsigned char* data, size_t dataLen, unsigned char* out) {
    size_t digestSize = hashDigestSize(hash);

    HashCtx innerCtx = pre.innerCtx; 
    hashUpdate(hash, &innerCtx, data, dataLen);
    unsigned char innerDigest[64];
    hashFinal(hash, &innerCtx, innerDigest);

    HashCtx outerCtx = pre.outerCtx; 
    hashUpdate(hash, &outerCtx, innerDigest, digestSize);
    hashFinal(hash, &outerCtx, out);
}

static bool pbkdf2SingleBlockCustom(HashId hash, const HmacPrecomputed& pre,
                                     const unsigned char* salt, size_t saltLen,
                                     unsigned int block, unsigned int iterations,
                                     size_t digestSize,
                                     unsigned char* outBlock, size_t copyLen,
                                     const std::function<bool()>& cancelCheck,
                                     std::atomic<bool>* localFailed) {
    unsigned char saltWithIndex[256];
    std::memcpy(saltWithIndex, salt, saltLen);
    saltWithIndex[saltLen]     = (block >> 24) & 0xFF;
    saltWithIndex[saltLen + 1] = (block >> 16) & 0xFF;
    saltWithIndex[saltLen + 2] = (block >> 8)  & 0xFF;
    saltWithIndex[saltLen + 3] = block         & 0xFF;

    unsigned char U[64];
    unsigned char T[64];
    hashHmacFast(hash, pre, saltWithIndex, saltLen + 4, U);
    std::memcpy(T, U, digestSize);

    for (unsigned int iter = 1; iter < iterations; iter++) {
        if ((iter & 0x3FF) == 0) {
            if ((cancelCheck && cancelCheck()) ||
                localFailed->load(std::memory_order_relaxed)) {
                return false; 
            }
        }
        hashHmacFast(hash, pre, U, digestSize, U);
        for (size_t i = 0; i < digestSize; i++) T[i] ^= U[i];
    }
    std::memcpy(outBlock, T, copyLen);
    return true;
}

static bool pbkdf2HmacCustom(HashId hash,
                            const unsigned char* password, size_t passwordLen,
                            const unsigned char* salt, size_t saltLen,
                            unsigned int iterations,
                            unsigned char* out, size_t outLen,
                            std::function<bool()> cancelCheck = nullptr) {
    size_t digestSize = hashDigestSize(hash);
    if (digestSize == 0) return false;
    if (saltLen + 4 > 256) return false;

    HmacPrecomputed pre;
    hmacPrecompute(hash, password, passwordLen, pre);

    unsigned int blockCount = (outLen + digestSize - 1) / digestSize;
    std::atomic<bool> localFailed{false};

    auto runBlock = [&](unsigned int block) -> bool {
        size_t outOffset = static_cast<size_t>(block - 1) * digestSize;
        size_t copyLen = std::min(digestSize, outLen - outOffset);
        return pbkdf2SingleBlockCustom(hash, pre, salt, saltLen, block, iterations,
                                       digestSize, out + outOffset, copyLen,
                                       cancelCheck, &localFailed);
    };

    if (blockCount == 1) {
        if (!runBlock(1)) return false;
    } else {
        std::vector<std::future<bool>> futures;
        futures.reserve(blockCount - 1);
        for (unsigned int block = 2; block <= blockCount; block++) {
            futures.push_back(std::async(std::launch::async, [&, block]() -> bool {
                bool ok = runBlock(block);
                if (!ok) localFailed.store(true, std::memory_order_relaxed);
                return ok;
            }));
        }

        bool ok = runBlock(1);
        if (!ok) localFailed.store(true, std::memory_order_relaxed);

        for (auto& f : futures) {
            ok = f.get() && ok;
        }
        if (!ok) return false;
        return true;
    }

    return true;
}

// ── Cancellable PBKDF2-HMAC-SHA256/512 (mirrors pbkdf2SingleBlockCustom's
//    block/iteration structure above, but driven by vecrypto::pbkdf2Block instead of
//    the custom Whirlpool/Streebog/Blake2s hashes) ──
//
// A single opaque library call per derivation (which is how the library PBKDF2 was
// used here originally) cannot observe cancelCheck: on a high-PIM VeraCrypt volume a
// cancelled unlock kept grinding through it for minutes while holding a ThreadPool
// worker, so a retry's own tier1 workers could stall behind it. vecrypto::pbkdf2Block
// polls the cancel callback every 1024 iterations, like pbkdf2SingleBlockCustom does,
// and runs the iterations on the hash's raw compression function (see ve_crypto.h), which
// is several times faster than the mbedTLS HMAC loop this replaced.
struct Pbkdf2CancelCtx {
    const std::function<bool()>* cancelCheck;
    std::atomic<bool>* localFailed;
};

static bool pbkdf2CancelPoll(void* p) {
    auto* c = static_cast<Pbkdf2CancelCtx*>(p);
    return (c->cancelCheck && *c->cancelCheck && (*c->cancelCheck)()) ||
           c->localFailed->load(std::memory_order_relaxed);
}

static bool pbkdf2SingleBlockSha(vecrypto::Hash hash,
                                  const unsigned char* password, size_t passwordLen,
                                  const unsigned char* salt, size_t saltLen,
                                  unsigned int block, unsigned int iterations,
                                  unsigned char* outBlock, size_t copyLen,
                                  const std::function<bool()>& cancelCheck,
                                  std::atomic<bool>* localFailed) {
    Pbkdf2CancelCtx cc{&cancelCheck, localFailed};
    uint8_t T[64];
    if (!vecrypto::pbkdf2Block(hash, password, passwordLen, salt, saltLen, block, iterations, T,
                               pbkdf2CancelPoll, &cc)) {
        return false;
    }
    std::memcpy(outBlock, T, copyLen);
    vecrypto::zeroize(T, sizeof(T));
    return true;
}

bool pbkdf2HmacVe(vecrypto::Hash hash,
                   const unsigned char* password, size_t passwordLen,
                   const unsigned char* salt, size_t saltLen,
                   unsigned int iterations,
                   unsigned char* out, size_t outLen,
                   const std::function<bool()>& cancelCheck) {
    const size_t digestSize = vecrypto::hashSize(hash);
    if (digestSize == 0 || outLen == 0 || iterations == 0 || !out) return false;
    if ((!password && passwordLen != 0) || (!salt && saltLen != 0)) return false;
    // RFC 8018: dkLen <= (2^32 - 1) * hLen (also keeps blockCount inside unsigned int).
    if (static_cast<uint64_t>(outLen) > 0xFFFFFFFFULL * digestSize) return false;

    const unsigned int blockCount = static_cast<unsigned int>((outLen + digestSize - 1) / digestSize);
    std::atomic<bool> localFailed{false};

    auto runBlock = [&](unsigned int block) -> bool {
        size_t outOffset = static_cast<size_t>(block - 1) * digestSize;
        size_t copyLen = std::min(digestSize, outLen - outOffset);
        return pbkdf2SingleBlockSha(hash, password, passwordLen, salt, saltLen,
                                     block, iterations,
                                     out + outOffset, copyLen, cancelCheck, &localFailed);
    };

    if (blockCount == 1) {
        return runBlock(1);
    }

    // Blocks are independent, so they are handed out to at most one worker per hardware thread (the caller is
    // one of them): a 192-byte VeraCrypt key is 3 SHA-512 blocks, a LUKS key of 1 KiB with SHA-1 is 52.
    unsigned int workers = std::thread::hardware_concurrency();
    if (workers == 0) workers = 4;
    workers = std::min(workers, blockCount);
    std::atomic<unsigned int> nextBlock{1};
    auto drain = [&]() -> bool {
        bool ok = true;
        for (;;) {
            const unsigned int block = nextBlock.fetch_add(1, std::memory_order_relaxed);
            if (block > blockCount) break;
            if (!runBlock(block)) {
                localFailed.store(true, std::memory_order_relaxed);
                ok = false;
                break;
            }
        }
        return ok;
    };

    std::vector<std::future<bool>> futures;
    futures.reserve(workers - 1);
    for (unsigned int w = 1; w < workers; w++) {
        futures.push_back(std::async(std::launch::async, drain));
    }
    bool ok = drain();
    for (auto& f : futures) {
        ok = f.get() && ok;
    }
    if (!ok) vecrypto::zeroize(out, outLen);
    return ok;
}

bool pbkdf2Hmac(HashId hash,
                 const unsigned char* password, size_t passwordLen,
                 const unsigned char* salt, size_t saltLen,
                 unsigned int iterations,
                 unsigned char* out, size_t outLen,
                 std::function<bool()> cancelCheck) {
    if (hash == HashId::kSha512 || hash == HashId::kSha256) {
        return pbkdf2HmacVe(hash == HashId::kSha512 ? vecrypto::Hash::Sha512 : vecrypto::Hash::Sha256,
                             password, passwordLen, salt, saltLen, iterations, out, outLen, cancelCheck);
    }

    return pbkdf2HmacCustom(hash, password, passwordLen, salt, saltLen, iterations, out, outLen, cancelCheck);
}

size_t genericHashOneShot(HashId hash,
                           const unsigned char* data1, size_t len1,
                           const unsigned char* data2, size_t len2,
                           unsigned char* out) {
    if (hash != HashId::kWhirlpool && hash != HashId::kStreebog && hash != HashId::kBlake2s256) {
        return 0;
    }
    HashCtx ctx;
    hashInit(hash, &ctx);
    if (data1 && len1) hashUpdate(hash, &ctx, data1, len1);
    if (data2 && len2) hashUpdate(hash, &ctx, data2, len2);
    hashFinal(hash, &ctx, out);
    return hashDigestSize(hash);
}

// ── Cancellable Argon2 ─────────────────────────────────────────────────────
//
// VeraCrypt's bundled Argon2 (the copy argon2id_hash_raw/argon2i_hash_raw
// come from) already knows how to abort: every fill_segment_*() variant
// looks at *context->pAbortKeyDerivation every 64 blocks and, if it is
// non-zero, bails out with ARGON2_OPERATION_CANCELLED (which argon2_ctx()
// turns into "free/wipe the block memory, return the error"). These
// wrappers used to pass nullptr for that pointer, so nothing could ever
// trip it: on a high-PIM VeraCrypt volume the Argon2id step (tier 3 in
// deriveAndValidateHeader -- 1 GiB and, at PIM 2000, 1982 passes) ran to
// completion after "cancel" was tapped, holding derivationMutexes[volId]
// the whole time, so the retry just sat behind it on "Decrypting...".
//
// The flag is a plain `long volatile*`, not a callback, while every
// caller's cancel condition is a callback (found / isUnlockCancelled(volId)
// / externalAbort, ...). A small watcher thread bridges the two: it wakes
// every kArgon2CancelPollInterval, and the moment cancelCheck() is true it
// raises the flag. It sleeps on a condition variable, so it costs nothing
// while Argon2 runs and exits immediately when Argon2 finishes on its own.
//
// Worst-case latency from cancelCheck() turning true to Argon2 stopping is
// therefore one poll interval plus at most 64 blocks of work, plus the time
// argon2_ctx() spends wiping/freeing its block memory on the way out.
static constexpr std::chrono::milliseconds kArgon2CancelPollInterval{20};

enum class Argon2Variant { kI, kId };

static int runArgon2(Argon2Variant variant,
                     const unsigned char* password, size_t passwordLen,
                     const unsigned char* salt, size_t saltLen,
                     uint32_t memoryKiB, uint32_t timeCost, uint32_t parallelism,
                     unsigned char* out, size_t outLen,
                     long volatile* abortFlag) {
    return variant == Argon2Variant::kId
        ? argon2id_hash_raw(timeCost, memoryKiB, parallelism,
                            password, passwordLen, salt, saltLen,
                            out, outLen, abortFlag)
        : argon2i_hash_raw(timeCost, memoryKiB, parallelism,
                           password, passwordLen, salt, saltLen,
                           out, outLen, abortFlag);
}

static bool argon2DeriveKeyCancellable(Argon2Variant variant,
                                       const unsigned char* password, size_t passwordLen,
                                       const unsigned char* salt, size_t saltLen,
                                       uint32_t memoryKiB, uint32_t timeCost, uint32_t parallelism,
                                       unsigned char* out, size_t outLen,
                                       const std::function<bool()>& cancelCheck) {
    if (!password || !salt || !out || parallelism == 0) return false;

    if (!cancelCheck) {
        return runArgon2(variant, password, passwordLen, salt, saltLen,
                         memoryKiB, timeCost, parallelism, out, outLen,
                         nullptr) == ARGON2_OK;
    }

    // Already cancelled: skip the (up to 1 GiB) allocation entirely.
    if (cancelCheck()) return false;

    long volatile abortFlag = 0;
    std::mutex m;
    std::condition_variable cv;
    bool argon2Done = false;

    std::thread watcher;
    try {
        watcher = std::thread([&]() {
            for (;;) {
                {
                    std::unique_lock<std::mutex> lock(m);
                    if (cv.wait_for(lock, kArgon2CancelPollInterval,
                                    [&]() { return argon2Done; })) {
                        return; // Argon2 finished by itself
                    }
                }
                if (cancelCheck()) {
                    __atomic_store_n(&abortFlag, 1L, __ATOMIC_RELEASE);
                    return;
                }
            }
        });
    } catch (...) {
        // No thread available (resource exhaustion). Failing the unlock over
        // that would look like a wrong password; fall back to the old
        // uninterruptible behavior instead.
        return runArgon2(variant, password, passwordLen, salt, saltLen,
                         memoryKiB, timeCost, parallelism, out, outLen,
                         nullptr) == ARGON2_OK;
    }

    const int rc = runArgon2(variant, password, passwordLen, salt, saltLen,
                             memoryKiB, timeCost, parallelism, out, outLen,
                             &abortFlag);

    {
        std::lock_guard<std::mutex> lock(m);
        argon2Done = true;
    }
    cv.notify_all();
    watcher.join();

    // With parallelism > 1, upstream's fill_memory_blocks_mt() discards each
    // lane thread's fill_segment() result, so an aborted run can still come
    // back as ARGON2_OK with a digest computed over half-filled memory.
    // Treat "abort was raised" as failure regardless of rc, and never hand
    // that digest to the caller.
    if (__atomic_load_n(&abortFlag, __ATOMIC_ACQUIRE) != 0) {
        vecrypto::zeroize(out, outLen);
        return false;
    }
    return rc == ARGON2_OK;
}

bool argon2idDeriveKey(const unsigned char* password, size_t passwordLen,
                       const unsigned char* salt, size_t saltLen,
                       uint32_t memoryKiB, uint32_t timeCost, uint32_t parallelism,
                       unsigned char* out, size_t outLen,
                       std::function<bool()> cancelCheck) {
    return argon2DeriveKeyCancellable(Argon2Variant::kId, password, passwordLen,
                                      salt, saltLen, memoryKiB, timeCost, parallelism,
                                      out, outLen, cancelCheck);
}

bool argon2iDeriveKey(const unsigned char* password, size_t passwordLen,
                      const unsigned char* salt, size_t saltLen,
                      uint32_t memoryKiB, uint32_t timeCost, uint32_t parallelism,
                      unsigned char* out, size_t outLen,
                      std::function<bool()> cancelCheck) {
    return argon2DeriveKeyCancellable(Argon2Variant::kI, password, passwordLen,
                                      salt, saltLen, memoryKiB, timeCost, parallelism,
                                      out, outLen, cancelCheck);
}
