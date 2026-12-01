// Scratch space for CryFS incremental writes (writeFileChunk ... finishWrite).
//
// A file edited in pieces has to be assembled somewhere before it can be committed as one blob. That plaintext used
// to go into an anonymous host file (unlinked on POSIX, delete-on-close on Windows), which still put plaintext on
// the host disk, readable by anything that can open the temp directory while the write was in flight and by forensics
// afterwards. Now:
//
//   * up to kMemLimit the data lives in a heap buffer that is wiped when the scratch is released;
//   * beyond that it spills into a host file under HostEnv::tempDir, but only as AES-256-GCM records sealed under a
//     key that exists only inside this object (random, never written anywhere). The file never holds plaintext, and
//     nothing in it is readable once the object is gone -- a crash, a power cut or a stale file left by a killed
//     process leaves only ciphertext whose key is lost.
//
// Each 64 KiB record carries a nonce derived from a per-scratch random prefix and a counter that is bumped on every
// record write (never reused, even after a failed write), and is bound to its position by the AAD, so a record cannot
// be moved or replayed from an older version of the same slot.
//
// Random access: writeAt() may write anywhere (a gap reads as zeros, like a sparse file) and readAt() sees every
// byte written so far, exactly what the previous host-file scratch offered.
#pragma once

#include <algorithm>
#include <cerrno>
#include <cstring>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

#include "fv_common.h"
#include "fv_crypto.h"
#include "fv_os.h"
#include "fv_storage.h"

namespace fv {

class Scratch {
public:
    // Plaintext kept in memory per scratch before it spills to the (sealed) host file.
    static constexpr size_t kMemLimit = 8u << 20;
    // Plaintext bytes per sealed record, and the record size on disk (ciphertext + 16-byte tag).
    static constexpr size_t kChunk = 64u << 10;
    static constexpr size_t kRecord = kChunk + crypto::AeadKey::kTagLen;

    explicit Scratch(std::string tempDir) : tempDir_(std::move(tempDir)) {}
    ~Scratch() {
        if (!mem_.empty()) secureZero(mem_.data(), mem_.size());
    }
    Scratch(const Scratch&) = delete;
    Scratch& operator=(const Scratch&) = delete;

    // Writes [n] bytes at [off]. false on an I/O or allocation failure; the scratch is then unusable for commit.
    bool writeAt(const uint8_t* d, size_t n, int64_t off) {
        std::lock_guard<std::mutex> g(mu_);
        if (off < 0) return false;
        try {
            const uint64_t end = (uint64_t)off + (uint64_t)n;
            if (end < (uint64_t)off) return false;   // overflow
            if (!spilled_) {
                if (end <= kMemLimit) {
                    if (n == 0) return true;
                    growMem((size_t)end);
                    std::memcpy(mem_.data() + off, d, n);
                    size_ = std::max<int64_t>(size_, (int64_t)end);
                    return true;
                }
                if (!spill()) return false;
            }
            if (n == 0) return true;
            return sealedWrite(d, n, (uint64_t)off);
        } catch (const std::exception&) {
            return false;
        }
    }

    int64_t size() {
        std::lock_guard<std::mutex> g(mu_);
        return size_;
    }

    // Reads up to [n] bytes at [off] into [out]. Returns the byte count (short only at the end of the data, 0 at or
    // past it) or -1 if a record could not be read or failed authentication.
    int64_t readAt(uint8_t* out, size_t n, int64_t off) {
        std::lock_guard<std::mutex> g(mu_);
        if (off < 0 || off >= size_ || n == 0) return 0;
        n = (size_t)std::min<int64_t>((int64_t)n, size_ - off);
        try {
            if (!spilled_) {
                std::memcpy(out, mem_.data() + off, n);
                return (int64_t)n;
            }
            size_t done = 0;
            uint64_t pos = (uint64_t)off;
            while (done < n) {
                const uint64_t idx = pos / kChunk;
                const size_t inOff = (size_t)(pos % kChunk);
                const size_t take = std::min(n - done, kChunk - inOff);
                if (!loadChunk(idx)) return -1;
                std::memcpy(out + done, cache_.data() + inOff, take);
                done += take;
                pos += take;
            }
            return (int64_t)n;
        } catch (const std::exception&) {
            return -1;
        }
    }

    // Convenience for callers that want a buffer: empty at/after the end, throws Error(Io) on a failed read.
    Bytes readAt(int64_t off, int len) {
        Bytes b((size_t)std::max(len, 0));
        const int64_t r = readAt(b.data(), b.size(), off);
        if (r < 0) throw Error(Err::Io, "scratch read failed");
        b.resize((size_t)r);
        return b;
    }

    // True once the data has moved to the sealed host file (exposed for tests).
    bool spilled() {
        std::lock_guard<std::mutex> g(mu_);
        return spilled_;
    }

private:
    void growMem(size_t end) {
        if (end <= mem_.size()) return;
        const size_t cap = std::max(end, std::min(std::max<size_t>(mem_.size() * 2, 4096), kMemLimit));
        Bytes next(cap, 0);
        if (!mem_.empty()) {
            std::memcpy(next.data(), mem_.data(), mem_.size());
            secureZero(mem_.data(), mem_.size());   // the old buffer is freed: leave no copy behind
        }
        mem_.swap(next);
    }

    // Moves the in-memory data into a freshly created sealed host file. Only on success does the scratch switch
    // modes; on failure the memory copy is untouched.
    bool spill() {
        const int fd = osMakeScratch(tempDir_);
        if (fd < 0) return false;
        file_ = FdFile(fd);
        Secret key(32);
        crypto::randomKey(key.data(), key.size());   // throws if the OS RNG cannot be read
        aead_ = std::make_unique<crypto::AeadKey>(crypto::AeadKind::AesGcm, key.data(), key.size());
        crypto::randomFast(noncePrefix_, sizeof noncePrefix_);
        ver_.clear();
        nextVer_ = 1;
        cacheIdx_ = kNoChunk;
        cache_ = Secret(kChunk);
        spilled_ = true;                              // sealedWrite below needs the file mode
        if (size_ > 0 && !sealedWrite(mem_.data(), (size_t)size_, 0)) {
            spilled_ = false;
            aead_.reset();
            file_.close();
            ver_.clear();
            return false;
        }
        secureZero(mem_.data(), mem_.size());
        Bytes().swap(mem_);
        return true;
    }

    static void makeNonce(const uint8_t prefix[4], uint64_t ver, uint8_t nonce[12]) {
        std::memcpy(nonce, prefix, 4);
        writeU64LE(nonce + 4, ver);
    }

    // Loads chunk [idx] into cache_ (zeros if it was never written).
    bool loadChunk(uint64_t idx) {
        if (cacheIdx_ == idx) return true;
        const uint64_t ver = idx < ver_.size() ? ver_[idx] : 0;
        if (ver == 0) {
            std::memset(cache_.data(), 0, kChunk);
            cacheIdx_ = idx;
            return true;
        }
        Bytes rec(kRecord);
        size_t got = 0;
        while (got < kRecord) {
            const int64_t r = osPread(file_.fd(), rec.data() + got, kRecord - got, (int64_t)(idx * kRecord + got));
            if (r < 0) {
                if (errno == EINTR) continue;
                return false;
            }
            if (r == 0) return false;   // truncated behind our back
            got += (size_t)r;
        }
        uint8_t nonce[12];
        makeNonce(noncePrefix_, ver, nonce);
        uint8_t aad[8];
        writeU64LE(aad, idx);
        cacheIdx_ = kNoChunk;
        if (!aead_->open(nonce, sizeof nonce, aad, sizeof aad, rec.data(), rec.size(), cache_.data())) return false;
        cacheIdx_ = idx;
        return true;
    }

    // Seals cache_ (which holds chunk [idx]'s new plaintext) into the file.
    bool storeChunk(uint64_t idx) {
        const uint64_t ver = nextVer_++;   // consumed even if the write below fails: a nonce is never reused
        uint8_t nonce[12];
        makeNonce(noncePrefix_, ver, nonce);
        uint8_t aad[8];
        writeU64LE(aad, idx);
        Bytes rec(kRecord);
        if (!aead_->seal(nonce, sizeof nonce, aad, sizeof aad, cache_.data(), kChunk, rec.data())) return false;
        size_t done = 0;
        while (done < kRecord) {
            const int64_t w = osPwrite(file_.fd(), rec.data() + done, kRecord - done, (int64_t)(idx * kRecord + done));
            if (w < 0) {
                if (errno == EINTR) continue;
                cacheIdx_ = kNoChunk;
                return false;
            }
            done += (size_t)w;
        }
        if (idx >= ver_.size()) ver_.resize((size_t)idx + 1, 0);
        ver_[idx] = ver;
        cacheIdx_ = idx;
        return true;
    }

    bool sealedWrite(const uint8_t* d, size_t n, uint64_t off) {
        size_t done = 0;
        uint64_t pos = off;
        while (done < n) {
            const uint64_t idx = pos / kChunk;
            const size_t inOff = (size_t)(pos % kChunk);
            const size_t take = std::min(n - done, kChunk - inOff);
            if (take == kChunk) {
                cacheIdx_ = kNoChunk;   // whole record replaced: no need to read the old one
            } else if (!loadChunk(idx)) {
                return false;
            }
            std::memcpy(cache_.data() + inOff, d + done, take);
            if (!storeChunk(idx)) return false;
            done += take;
            pos += take;
        }
        size_ = std::max<int64_t>(size_, (int64_t)(off + n));
        return true;
    }

    static constexpr uint64_t kNoChunk = ~(uint64_t)0;

    const std::string tempDir_;
    std::mutex mu_;
    bool spilled_ = false;
    int64_t size_ = 0;                     // logical size: highest byte written + 1
    Bytes mem_;                            // memory mode; capacity bytes, zero beyond size_
    FdFile file_;                          // spill mode: sealed records, kRecord bytes per chunk
    std::unique_ptr<crypto::AeadKey> aead_;
    uint8_t noncePrefix_[4] = {0, 0, 0, 0};
    std::vector<uint64_t> ver_;            // per chunk: version of its current record, 0 = never written (zeros)
    uint64_t nextVer_ = 1;
    Secret cache_;                         // plaintext of chunk cacheIdx_ (a scratch buffer for sealedWrite too)
    uint64_t cacheIdx_ = kNoChunk;
};

}  // namespace fv
