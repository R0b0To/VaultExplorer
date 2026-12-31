#include "crypto/single_file_crypto.h"
#include "crypto/cipher_shim.h"
#include "crypto/cascade.h"
#include "crypto/keyfile_mixing.h"
#include "crypto/os_random.h"
#include "crypto/xchacha20poly1305.h"
#include "crypto/utf16le_password.h"
#include "crypto/ve_crypto.h"
#include <unistd.h>
#include <sys/stat.h>
#include <cstring>
#include <cstdio>
#include <algorithm>
#include <memory>
#include <vector>

static constexpr size_t KDF_ITERATIONS = 100000;
static constexpr size_t CLEAR_CHUNK_SIZE = 64 * 1024;

static void hmacSha256(const unsigned char* key, size_t keyLen,
                        const unsigned char* input, size_t inputLen,
                        unsigned char outTag[32]) {
    vecrypto::hmac(vecrypto::Hash::Sha256, key, keyLen, input, inputLen, outTag);
}

// Shared with dislocker/encoding.c's toutf16() (BitLocker password prep) --
// see crypto/utf16le_password.h for the full contract, including why
// astral/emoji passwords are handled correctly despite there being no
// explicit surrogate-pair logic here. This used to be its own independent
// hand-rolled parser that, unlike toutf16(), never validated continuation
// bytes; it now shares the hardened implementation instead of silently
// decoding malformed input from garbage bits.
static std::vector<unsigned char> utf8ToUtf16Le(const unsigned char* utf8, size_t len) {
    std::vector<unsigned char> out(utf16le_password_max_output_size(len));
    const size_t written = utf16le_from_utf8(utf8, len, out.data(), out.size());
    out.resize(written);
    return out;
}

namespace {
// The plaintext destination of a decrypt-to-file: appends at increasing offsets.
class FdSink : public veplain::PlainSink {
public:
    explicit FdSink(int fd) : fd_(fd) {}
    bool write(const uint8_t* p, size_t n) override {
        while (n > 0) {
            const ssize_t w = pwrite(fd_, p, n, static_cast<off_t>(offset_));
            if (w <= 0) return false;
            p += w;
            n -= static_cast<size_t>(w);
            offset_ += static_cast<uint64_t>(w);
        }
        return true;
    }

private:
    int fd_;
    uint64_t offset_ = 0;
};
}  // namespace

static void aesCryptDeriveKey(const unsigned char* iv1, const std::vector<unsigned char>& passwordUtf16, unsigned char outKey[32]) {
    vecrypto::HashCtx ctx(vecrypto::Hash::Sha256);

    // Initial seed: iv1 (16 bytes) + 16 zero bytes (32 bytes total)
    unsigned char current[32];
    std::memcpy(current, iv1, 16);
    std::memset(current + 16, 0, 16);

    for (int i = 0; i < 8192; i++) {
        ctx.reset();
        ctx.update(current, 32);
        if (!passwordUtf16.empty()) {
            ctx.update(passwordUtf16.data(), passwordUtf16.size());
        }
        ctx.final(current);
    }
    std::memcpy(outKey, current, 32);
    vecrypto::zeroize(current, sizeof(current));
}

static bool encryptAesCryptFile(
    veplain::PlainSource& src,
    int destFd,
    const unsigned char* password,
    size_t passwordLen,
    int opId,
    std::function<bool()> cancelCheck,
    std::function<void(uint64_t bytesDone, uint64_t bytesTotal)> progressCallback
) {
    if (destFd < 0) return false;

    const uint64_t originalFileSize = src.size();

    unsigned char iv0[16];
    unsigned char intKey[32];
    unsigned char iv1[16];

    const bool ok = osRandomBytes(iv0, 16) &&
                    osRandomBytes(intKey, 32) &&
                    osRandomBytes(iv1, 16);
    if (!ok) return false;

    std::vector<unsigned char> passwordUtf16 = utf8ToUtf16Le(password, passwordLen);

    unsigned char masterKey[32];
    aesCryptDeriveKey(iv1, passwordUtf16, masterKey);
    ScopeZeroize masterKeyGuard(masterKey, sizeof(masterKey));

    unsigned char iv1Copy[16];
    std::memcpy(iv1Copy, iv1, 16);
    unsigned char plainIvKey[48];
    std::memcpy(plainIvKey, iv0, 16);
    std::memcpy(plainIvKey + 16, intKey, 32);

    unsigned char cIvKey[48];
    {
        vecrypto::AesKey aesKeyCtx;
        aesKeyCtx.setEncrypt(masterKey, 32);
        vecrypto::aesCbc(aesKeyCtx, true, iv1Copy, plainIvKey, cIvKey, 48);
    }
    vecrypto::zeroize(plainIvKey, sizeof(plainIvKey));

    unsigned char hmac1Tag[32];
    hmacSha256(masterKey, 32, cIvKey, 48, hmac1Tag);

    unsigned char header[103];
    header[0] = 'A';
    header[1] = 'E';
    header[2] = 'S';
    header[3] = 0x02; // Version 2
    header[4] = 0x00; // Reserved
    header[5] = 0x00; // Extension length high byte
    header[6] = 0x00; // Extension length low byte (0 length = end of extensions)
    std::memcpy(header + 7, iv1, 16);
    std::memcpy(header + 23, cIvKey, 48);
    std::memcpy(header + 71, hmac1Tag, 32);

    if (pwrite(destFd, header, 103, 0) != 103) {
        vecrypto::zeroize(intKey, sizeof(intKey));
        return false;
    }

    vecrypto::AesKey aesPayloadCtx;
    aesPayloadCtx.setEncrypt(intKey, 32);
    vecrypto::Hmac hmacPayloadCtx(vecrypto::Hash::Sha256, intKey, 32);

    unsigned char iv0Copy[16];
    std::memcpy(iv0Copy, iv0, 16);

    std::vector<unsigned char> clearBuf(CLEAR_CHUNK_SIZE);
    ScopeZeroize clearBufGuard(clearBuf.data(), clearBuf.size());
    std::vector<unsigned char> encBuf(CLEAR_CHUNK_SIZE);
    ScopeZeroize encBufGuard(encBuf.data(), encBuf.size());

    uint64_t bytesReadTotal = 0;
    uint64_t bytesWrittenTotal = 103;

    if (progressCallback) progressCallback(0, originalFileSize);

    while (bytesReadTotal < originalFileSize) {
        if (cancelCheck && cancelCheck()) {
            vecrypto::zeroize(intKey, sizeof(intKey));
            return false;
        }

        size_t wantRead = static_cast<size_t>(std::min<uint64_t>(CLEAR_CHUNK_SIZE, originalFileSize - bytesReadTotal));
        if (!src.readAt(bytesReadTotal, clearBuf.data(), wantRead)) {
            vecrypto::zeroize(intKey, sizeof(intKey));
            return false;
        }
        const size_t nRead = wantRead;

        bytesReadTotal += nRead;
        bool isFinal = (bytesReadTotal == originalFileSize);

        size_t cipherBlockLen = 0;
        if (!isFinal) {
            cipherBlockLen = nRead;
            vecrypto::aesCbc(aesPayloadCtx, true, iv0Copy, clearBuf.data(), encBuf.data(), cipherBlockLen);
        } else {
            // AES Crypt pads only a partial last block (this is not PKCS#7): a size that is already a
            // multiple of 16 gets no padding block, and the trailing "size mod 16" byte (0) then means
            // "the last block is entirely data". Adding a full block here made the decryptor return 16
            // extra bytes, and for a last chunk of exactly CLEAR_CHUNK_SIZE it wrote past encBuf.
            size_t padLen = (nRead % 16 == 0) ? 0 : 16 - (nRead % 16);
            cipherBlockLen = nRead + padLen;
            std::memcpy(encBuf.data(), clearBuf.data(), nRead);
            std::memset(encBuf.data() + nRead, static_cast<unsigned char>(padLen), padLen);
            vecrypto::aesCbc(aesPayloadCtx, true, iv0Copy, encBuf.data(), encBuf.data(), cipherBlockLen);
        }

        hmacPayloadCtx.update(encBuf.data(), cipherBlockLen);

        if (pwrite(destFd, encBuf.data(), cipherBlockLen, static_cast<off_t>(bytesWrittenTotal)) != static_cast<ssize_t>(cipherBlockLen)) {
            vecrypto::zeroize(intKey, sizeof(intKey));
            return false;
        }
        bytesWrittenTotal += cipherBlockLen;

        if (progressCallback) progressCallback(bytesReadTotal, originalFileSize);
    }

    // An empty file has no ciphertext blocks at all (size mod 16 = 0, HMAC of nothing), as in the format spec.

    unsigned char fs16 = static_cast<unsigned char>(originalFileSize % 16);
    if (pwrite(destFd, &fs16, 1, static_cast<off_t>(bytesWrittenTotal)) != 1) {
        vecrypto::zeroize(intKey, sizeof(intKey));
        return false;
    }
    bytesWrittenTotal += 1;

    unsigned char hmac2Tag[32];
    hmacPayloadCtx.final(hmac2Tag);
    vecrypto::zeroize(intKey, sizeof(intKey));

    if (pwrite(destFd, hmac2Tag, 32, static_cast<off_t>(bytesWrittenTotal)) != 32) {
        return false;
    }

    return true;
}

static bool decryptAesCryptFile(
    int srcFd,
    veplain::PlainSink& out,
    const unsigned char* password,
    size_t passwordLen,
    int opId,
    std::function<bool()> cancelCheck,
    std::function<void(uint64_t bytesDone, uint64_t bytesTotal)> progressCallback
) {
    if (srcFd < 0) return false;

    struct stat st{};
    if (fstat(srcFd, &st) != 0) return false;
    uint64_t totalFileSize = static_cast<uint64_t>(st.st_size);

    if (totalFileSize < 136) return false;

    unsigned char headerStart[5];
    if (pread(srcFd, headerStart, 5, 0) != 5) return false;
    if (headerStart[0] != 'A' || headerStart[1] != 'E' || headerStart[2] != 'S') {
        return false;
    }
    uint8_t version = headerStart[3];
    if (version != 0x01 && version != 0x02 && version != 0x03) {
        return false;
    }

    uint64_t currentOffset = 5;

    if (version == 0x02 || version == 0x03) {
        while (currentOffset + 2 <= totalFileSize) {
            unsigned char extLenBuf[2];
            if (pread(srcFd, extLenBuf, 2, static_cast<off_t>(currentOffset)) != 2) return false;
            currentOffset += 2;
            uint16_t extLen = (static_cast<uint16_t>(extLenBuf[0]) << 8) | extLenBuf[1];
            if (extLen == 0) break;
            currentOffset += extLen;
        }
    }

    if (currentOffset + 16 + 48 + 32 > totalFileSize) return false;

    unsigned char iv1[16];
    unsigned char cIvKey[48];
    unsigned char hmac1Tag[32];

    if (pread(srcFd, iv1, 16, static_cast<off_t>(currentOffset)) != 16) return false;
    currentOffset += 16;
    if (pread(srcFd, cIvKey, 48, static_cast<off_t>(currentOffset)) != 48) return false;
    currentOffset += 48;
    if (pread(srcFd, hmac1Tag, 32, static_cast<off_t>(currentOffset)) != 32) return false;
    currentOffset += 32;

    uint64_t payloadStartOffset = currentOffset;

    std::vector<unsigned char> passwordUtf16 = utf8ToUtf16Le(password, passwordLen);
    unsigned char masterKey[32];
    aesCryptDeriveKey(iv1, passwordUtf16, masterKey);
    ScopeZeroize masterKeyGuard(masterKey, sizeof(masterKey));

    unsigned char computedHmac1[32];
    hmacSha256(masterKey, 32, cIvKey, 48, computedHmac1);

    int hmac1Diff = 0;
    for (int i = 0; i < 32; i++) {
        hmac1Diff |= (hmac1Tag[i] ^ computedHmac1[i]);
    }
    if (hmac1Diff != 0) {
        return false;
    }

    unsigned char iv1Copy[16];
    std::memcpy(iv1Copy, iv1, 16);
    unsigned char plainIvKey[48];

    {
        vecrypto::AesKey aesKeyCtx;
        aesKeyCtx.setDecrypt(masterKey, 32);
        vecrypto::aesCbc(aesKeyCtx, false, iv1Copy, cIvKey, plainIvKey, 48);
    }

    unsigned char iv0[16];
    unsigned char intKey[32];
    std::memcpy(iv0, plainIvKey, 16);
    std::memcpy(intKey, plainIvKey + 16, 32);
    vecrypto::zeroize(plainIvKey, sizeof(plainIvKey));

    if (totalFileSize < payloadStartOffset + 33) {
        vecrypto::zeroize(intKey, sizeof(intKey));
        return false;
    }
    uint64_t totalPayloadArea = totalFileSize - payloadStartOffset;
    uint64_t ciphertextLen = totalPayloadArea - 33;
    if (ciphertextLen % 16 != 0) {
        vecrypto::zeroize(intKey, sizeof(intKey));
        return false;
    }

    unsigned char fs16 = 0;
    if (pread(srcFd, &fs16, 1, static_cast<off_t>(payloadStartOffset + ciphertextLen)) != 1) {
        vecrypto::zeroize(intKey, sizeof(intKey));
        return false;
    }

    unsigned char expectedHmac2[32];
    if (pread(srcFd, expectedHmac2, 32, static_cast<off_t>(payloadStartOffset + ciphertextLen + 1)) != 32) {
        vecrypto::zeroize(intKey, sizeof(intKey));
        return false;
    }

    vecrypto::AesKey aesPayloadCtx;
    aesPayloadCtx.setDecrypt(intKey, 32);
    vecrypto::Hmac hmacPayloadCtx(vecrypto::Hash::Sha256, intKey, 32);

    unsigned char iv0Copy[16];
    std::memcpy(iv0Copy, iv0, 16);

    std::vector<unsigned char> encBuf(CLEAR_CHUNK_SIZE);
    std::vector<unsigned char> decBuf(CLEAR_CHUNK_SIZE);

    uint64_t bytesReadTotal = 0;
    uint64_t bytesWrittenTotal = 0;

    uint64_t expectedCleartextSize = (ciphertextLen > 0)
        ? (ciphertextLen - 16 + (fs16 == 0 ? 16 : (fs16 & 0x0F)))
        : 0;

    if (progressCallback) progressCallback(0, expectedCleartextSize);

    while (bytesReadTotal < ciphertextLen) {
        if (cancelCheck && cancelCheck()) {
            vecrypto::zeroize(intKey, sizeof(intKey));
            return false;
        }

        size_t wantRead = static_cast<size_t>(std::min<uint64_t>(CLEAR_CHUNK_SIZE, ciphertextLen - bytesReadTotal));
        ssize_t nRead = pread(srcFd, encBuf.data(), wantRead, static_cast<off_t>(payloadStartOffset + bytesReadTotal));
        if (nRead != static_cast<ssize_t>(wantRead)) {
            vecrypto::zeroize(intKey, sizeof(intKey));
            return false;
        }

        hmacPayloadCtx.update(encBuf.data(), wantRead);
        vecrypto::aesCbc(aesPayloadCtx, false, iv0Copy, encBuf.data(), decBuf.data(), wantRead);

        bytesReadTotal += wantRead;
        bool isFinalChunk = (bytesReadTotal == ciphertextLen);

        size_t writeLen = wantRead;
        if (isFinalChunk) {
            size_t validInLastBlock = (fs16 == 0) ? 16 : (fs16 & 0x0F);
            writeLen = (wantRead - 16) + validInLastBlock;
        }

        if (writeLen > 0) {
            if (!out.write(decBuf.data(), writeLen)) {
                vecrypto::zeroize(intKey, sizeof(intKey));
                return false;
            }
            bytesWrittenTotal += writeLen;
        }

        if (progressCallback) progressCallback(bytesWrittenTotal, expectedCleartextSize);
    }

    unsigned char computedHmac2[32];
    hmacPayloadCtx.final(computedHmac2);

    vecrypto::zeroize(intKey, sizeof(intKey));

    int hmac2Diff = 0;
    for (int i = 0; i < 32; i++) {
        hmac2Diff |= (expectedHmac2[i] ^ computedHmac2[i]);
    }

    if (hmac2Diff != 0) {
        return false;
    }

    return true;
}

bool encryptSingleFile(
    int srcFd,
    int destFd,
    int cipherIndex,
    const unsigned char* password,
    size_t passwordLen,
    const int* keyfileFds,
    int keyfileCount,
    int opId,
    std::function<bool()> cancelCheck,
    std::function<void(uint64_t bytesDone, uint64_t bytesTotal)> progressCallback
) {
    if (srcFd < 0 || destFd < 0) return false;

    veplain::FdSource src(srcFd);
    if (!src.ok()) {
        closeUnusedKeyfileFds(keyfileFds, keyfileCount);
        return false;
    }
    return encryptSingleFileFrom(src, destFd, cipherIndex, password, passwordLen, keyfileFds, keyfileCount, opId,
                                 std::move(cancelCheck), std::move(progressCallback));
}

bool encryptSingleFileFrom(
    veplain::PlainSource& src,
    int destFd,
    int cipherIndex,
    const unsigned char* password,
    size_t passwordLen,
    const int* keyfileFds,
    int keyfileCount,
    int opId,
    std::function<bool()> cancelCheck,
    std::function<void(uint64_t bytesDone, uint64_t bytesTotal)> progressCallback
) {
    if (destFd < 0) {
        closeUnusedKeyfileFds(keyfileFds, keyfileCount);
        return false;
    }

    if (cipherIndex == kSingleFileCipherAge || cipherIndex == kSingleFileCipherAgeArmored ||
        cipherIndex == kSingleFileCipherAgeQr) {
        // Refuse keyfiles rather than quietly write a file they do not protect.
        const bool hasKeyfiles = keyfileCount > 0 && keyfileFds != nullptr;
        closeUnusedKeyfileFds(keyfileFds, keyfileCount);
        if (hasKeyfiles) return false;
        if (cipherIndex == kSingleFileCipherAgeQr && src.size() > kAgeQrMaxPlaintext) return false;
        return veage::encrypt(src, destFd, password, passwordLen, cipherIndex != kSingleFileCipherAge,
                              cancelCheck, progressCallback);
    }

    if (cipherIndex == 2) {
        unsigned char mixedPassword[128] = {0};
        ScopeZeroize mixedPasswordGuard(mixedPassword, sizeof(mixedPassword));
        size_t mixedPasswordLen = std::min(passwordLen, sizeof(mixedPassword));
        std::memcpy(mixedPassword, password, mixedPasswordLen);
        if (keyfileCount > 0 && keyfileFds != nullptr) {
            if (!applyKeyfilesToPassword(keyfileFds, keyfileCount, mixedPassword, &mixedPasswordLen)) {
                return false;
            }
        }
        return encryptAesCryptFile(src, destFd, mixedPassword, mixedPasswordLen, opId, cancelCheck, progressCallback);
    }

    unsigned char mixedPassword[128] = {0};
    ScopeZeroize mixedPasswordGuard(mixedPassword, sizeof(mixedPassword));
    size_t mixedPasswordLen = std::min(passwordLen, sizeof(mixedPassword));
    std::memcpy(mixedPassword, password, mixedPasswordLen);
    if (keyfileCount > 0 && keyfileFds != nullptr) {
        if (!applyKeyfilesToPassword(keyfileFds, keyfileCount, mixedPassword, &mixedPasswordLen)) {
            return false;
        }
    }
    unsigned char salt[32];
    unsigned char fileId[16];
    const bool ok = osRandomBytes(salt, 32) && osRandomBytes(fileId, 16);
    if (!ok) return false;

    const uint64_t originalFileSize = src.size();

    unsigned char derivedKeyBuf[256] = {0};
    ScopeZeroize derivedKeyGuard(derivedKeyBuf, sizeof(derivedKeyBuf));
    if (!pbkdf2Hmac(HashId::kSha256, mixedPassword, mixedPasswordLen, salt, 32, KDF_ITERATIONS, derivedKeyBuf, sizeof(derivedKeyBuf), cancelCheck)) {
        return false;
    }

    const unsigned char* masterKey = derivedKeyBuf;
    const unsigned char* headerMacKey = derivedKeyBuf + 192;
    const unsigned char* chunkMacKey = derivedKeyBuf + 224;

    unsigned char header[128] = {0};
    header[0] = 'V'; header[1] = 'X'; header[2] = 'E'; header[3] = 'N'; header[4] = 'C'; header[5] = 0x01;
    header[6] = static_cast<unsigned char>((cipherIndex >> 8) & 0xFF);
    header[7] = static_cast<unsigned char>(cipherIndex & 0xFF);
    header[8] = 0; header[9] = 0;
    header[10] = static_cast<unsigned char>((KDF_ITERATIONS >> 24) & 0xFF);
    header[11] = static_cast<unsigned char>((KDF_ITERATIONS >> 16) & 0xFF);
    header[12] = static_cast<unsigned char>((KDF_ITERATIONS >> 8) & 0xFF);
    header[13] = static_cast<unsigned char>(KDF_ITERATIONS & 0xFF);
    std::memcpy(header + 14, salt, 32);
    std::memcpy(header + 46, fileId, 16);
    for (int i = 0; i < 8; i++) {
        header[62 + i] = static_cast<unsigned char>((originalFileSize >> (56 - i * 8)) & 0xFF);
    }
    hmacSha256(headerMacKey, 32, header, 70, header + 70);

    if (pwrite(destFd, header, 128, 0) != 128) {
        return false;
    }

    CascadeContext cascadeCtx;
    vecrypto::XChaCha20Poly1305Ctx xchachaCtx;
    vecrypto::AesGcmCtx gcmCtx;
    std::unique_ptr<vecrypto::Hmac> chunkMac;
    if (cipherIndex == 0) {
        if (!xchachaCtx.init(masterKey)) return false;
    } else if (cipherIndex == 1) {
        if (!gcmCtx.init(masterKey, 32)) return false;
    } else if (cipherIndex >= 3) {
        CascadeId cascadeId = static_cast<CascadeId>(cipherIndex - 3);
        CascadeSpec spec = cascadeSpecFor(cascadeId);
        if (!cascadeSetKeys(cascadeCtx, cascadeId, masterKey, spec.layerCount * 64)) {
            return false;
        }
        chunkMac = std::make_unique<vecrypto::Hmac>(vecrypto::Hash::Sha256, chunkMacKey, 32);
    } else {
        chunkMac = std::make_unique<vecrypto::Hmac>(vecrypto::Hash::Sha256, chunkMacKey, 32);
    }

    std::vector<unsigned char> clearBuf(CLEAR_CHUNK_SIZE);
    ScopeZeroize clearBufGuard(clearBuf.data(), clearBuf.size());
    std::vector<unsigned char> encBuf(CLEAR_CHUNK_SIZE + 64);

    uint64_t bytesReadTotal = 0;
    uint64_t bytesWrittenTotal = 128;
    uint64_t chunkIndex = 0;

    if (progressCallback) progressCallback(0, originalFileSize);

    while (bytesReadTotal < originalFileSize) {
        if (cancelCheck && cancelCheck()) return false;
        size_t wantRead = static_cast<size_t>(std::min<uint64_t>(CLEAR_CHUNK_SIZE, originalFileSize - bytesReadTotal));
        if (!src.readAt(bytesReadTotal, clearBuf.data(), wantRead)) return false;
        const size_t nRead = wantRead;

        size_t encChunkLen = 0;
        if (cipherIndex == 0) {
            unsigned char nonce[24] = {0};
            std::memcpy(nonce, fileId, 16);
            for (int b = 0; b < 8; b++) nonce[16 + b] = static_cast<unsigned char>((chunkIndex >> (56 - b * 8)) & 0xFF);
            if (!xchachaCtx.seal(nonce, nonce, 24, clearBuf.data(), nRead, encBuf.data(), encBuf.data() + nRead)) {
                return false;
            }
            encChunkLen = nRead + 16;
        } else if (cipherIndex == 1) {
            unsigned char iv[12] = {0};
            std::memcpy(iv, fileId, 8);
            for (int b = 0; b < 4; b++) iv[8 + b] = static_cast<unsigned char>((chunkIndex >> (24 - b * 8)) & 0xFF);
            unsigned char aad[24] = {0};
            std::memcpy(aad, fileId, 16);
            for (int b = 0; b < 8; b++) aad[16 + b] = static_cast<unsigned char>((chunkIndex >> (56 - b * 8)) & 0xFF);
            if (!gcmCtx.seal(iv, 12, aad, 24, clearBuf.data(), nRead, encBuf.data(), encBuf.data() + nRead)) {
                return false;
            }
            encChunkLen = nRead + 16;
        } else {
            size_t sectorCount = (nRead + 511) / 512;
            size_t paddedLen = sectorCount * 512;
            std::memset(clearBuf.data() + nRead, 0, paddedLen - nRead);
            cascadeEncryptSectors(cascadeCtx, chunkIndex * 128, sectorCount, clearBuf.data(), encBuf.data());
            unsigned char macPrefix[24];
            std::memcpy(macPrefix, fileId, 16);
            for (int b = 0; b < 8; b++) macPrefix[16 + b] = static_cast<unsigned char>((chunkIndex >> (56 - b * 8)) & 0xFF);
            chunkMac->reset();
            chunkMac->update(macPrefix, sizeof(macPrefix));
            chunkMac->update(encBuf.data(), paddedLen);
            chunkMac->final(encBuf.data() + paddedLen);
            encChunkLen = paddedLen + 32;
        }

        if (pwrite(destFd, encBuf.data(), encChunkLen, static_cast<off_t>(bytesWrittenTotal)) != static_cast<ssize_t>(encChunkLen)) {
            return false;
        }

        bytesReadTotal += nRead;
        bytesWrittenTotal += encChunkLen;
        chunkIndex++;
        if (progressCallback) progressCallback(bytesReadTotal, originalFileSize);
    }
    return true;
}

bool decryptSingleFileTo(
    int srcFd,
    veplain::PlainSink& out,
    const unsigned char* password,
    size_t passwordLen,
    const int* keyfileFds,
    int keyfileCount,
    int opId,
    std::function<bool()> cancelCheck,
    std::function<void(uint64_t bytesDone, uint64_t bytesTotal)> progressCallback,
    veage::DecryptStatus* ageStatus
) {
    if (srcFd < 0) return false;

    if (veage::isAgeFile(srcFd)) {
        closeUnusedKeyfileFds(keyfileFds, keyfileCount);
        const veage::DecryptStatus status =
            veage::decrypt(srcFd, out, password, passwordLen, cancelCheck, progressCallback);
        if (ageStatus) *ageStatus = status;
        return status == veage::DecryptStatus::Ok;
    }

    // Auto-detect AES Crypt header magic "AES"
    unsigned char magic[3];
    if (pread(srcFd, magic, 3, 0) == 3 && magic[0] == 'A' && magic[1] == 'E' && magic[2] == 'S') {
        unsigned char mixedPassword[128] = {0};
        ScopeZeroize mixedPasswordGuard(mixedPassword, sizeof(mixedPassword));
        size_t mixedPasswordLen = std::min(passwordLen, sizeof(mixedPassword));
        std::memcpy(mixedPassword, password, mixedPasswordLen);
        if (keyfileCount > 0 && keyfileFds != nullptr) {
            if (!applyKeyfilesToPassword(keyfileFds, keyfileCount, mixedPassword, &mixedPasswordLen)) {
                return false;
            }
        }
        return decryptAesCryptFile(srcFd, out, mixedPassword, mixedPasswordLen, opId, cancelCheck, progressCallback);
    }

    unsigned char header[128];
    if (pread(srcFd, header, 128, 0) != 128) return false;
    if (header[0] != 'V' || header[1] != 'X' || header[2] != 'E' || header[3] != 'N' || header[4] != 'C' || header[5] != 0x01) {
        return false;
    }
    int cipherIndex = (static_cast<int>(header[6]) << 8) | header[7];
    uint32_t iterations = (static_cast<uint32_t>(header[10]) << 24) |
                          (static_cast<uint32_t>(header[11]) << 16) |
                          (static_cast<uint32_t>(header[12]) << 8) |
                          header[13];
    const unsigned char* salt = header + 14;
    const unsigned char* fileId = header + 46;

    uint64_t originalFileSize = 0;
    for (int i = 0; i < 8; i++) {
        originalFileSize = (originalFileSize << 8) | header[62 + i];
    }
    const unsigned char* expectedHeaderMac = header + 70;

    unsigned char mixedPassword[128] = {0};
    ScopeZeroize mixedPasswordGuard(mixedPassword, sizeof(mixedPassword));
    size_t mixedPasswordLen = std::min(passwordLen, sizeof(mixedPassword));
    std::memcpy(mixedPassword, password, mixedPasswordLen);
    if (keyfileCount > 0 && keyfileFds != nullptr) {
        if (!applyKeyfilesToPassword(keyfileFds, keyfileCount, mixedPassword, &mixedPasswordLen)) {
            return false;
        }
    }

    unsigned char derivedKeyBuf[256] = {0};
    ScopeZeroize derivedKeyGuard(derivedKeyBuf, sizeof(derivedKeyBuf));
    if (!pbkdf2Hmac(HashId::kSha256, mixedPassword, mixedPasswordLen, salt, 32, iterations, derivedKeyBuf, sizeof(derivedKeyBuf), cancelCheck)) {
        return false;
    }

    const unsigned char* masterKey = derivedKeyBuf;
    const unsigned char* headerMacKey = derivedKeyBuf + 192;
    const unsigned char* chunkMacKey = derivedKeyBuf + 224;

    unsigned char computedHeaderMac[32];
    hmacSha256(headerMacKey, 32, header, 70, computedHeaderMac);

    int macDiff = 0;
    for (int i = 0; i < 32; i++) {
        macDiff |= (expectedHeaderMac[i] ^ computedHeaderMac[i]);
    }
    if (macDiff != 0) {
        return false;
    }

    CascadeContext cascadeCtx;
    vecrypto::XChaCha20Poly1305Ctx xchachaCtx;
    vecrypto::AesGcmCtx gcmCtx;
    std::unique_ptr<vecrypto::Hmac> chunkMac;
    if (cipherIndex == 0) {
        if (!xchachaCtx.init(masterKey)) return false;
    } else if (cipherIndex == 1) {
        if (!gcmCtx.init(masterKey, 32)) return false;
    } else if (cipherIndex >= 3) {
        CascadeId cascadeId = static_cast<CascadeId>(cipherIndex - 3);
        CascadeSpec spec = cascadeSpecFor(cascadeId);
        if (!cascadeSetKeys(cascadeCtx, cascadeId, masterKey, spec.layerCount * 64)) {
            return false;
        }
        chunkMac = std::make_unique<vecrypto::Hmac>(vecrypto::Hash::Sha256, chunkMacKey, 32);
    } else if (cipherIndex == 2) {
        CascadeId cascadeId = static_cast<CascadeId>(0);
        CascadeSpec spec = cascadeSpecFor(cascadeId);
        if (!cascadeSetKeys(cascadeCtx, cascadeId, masterKey, spec.layerCount * 64)) {
            return false;
        }
        chunkMac = std::make_unique<vecrypto::Hmac>(vecrypto::Hash::Sha256, chunkMacKey, 32);
    }

    std::vector<unsigned char> encBuf(CLEAR_CHUNK_SIZE + 64);
    std::vector<unsigned char> clearBuf(CLEAR_CHUNK_SIZE);

    uint64_t bytesWrittenTotal = 0;
    uint64_t bytesReadTotal = 128;
    uint64_t chunkIndex = 0;

    if (progressCallback) progressCallback(0, originalFileSize);

    while (bytesWrittenTotal < originalFileSize) {
        if (cancelCheck && cancelCheck()) return false;
        uint64_t remainingClear = originalFileSize - bytesWrittenTotal;
        size_t wantClear = static_cast<size_t>(std::min<uint64_t>(CLEAR_CHUNK_SIZE, remainingClear));

        size_t encChunkLen = 0;
        if (cipherIndex == 0 || cipherIndex == 1) {
            encChunkLen = wantClear + 16;
        } else {
            size_t sectorCount = (wantClear + 511) / 512;
            encChunkLen = sectorCount * 512 + 32;
        }

        ssize_t nRead = pread(srcFd, encBuf.data(), encChunkLen, static_cast<off_t>(bytesReadTotal));
        if (nRead != static_cast<ssize_t>(encChunkLen)) return false;

        if (cipherIndex == 0) {
            unsigned char nonce[24] = {0};
            std::memcpy(nonce, fileId, 16);
            for (int b = 0; b < 8; b++) nonce[16 + b] = static_cast<unsigned char>((chunkIndex >> (56 - b * 8)) & 0xFF);
            if (!xchachaCtx.open(nonce, nonce, 24, encBuf.data(), wantClear, encBuf.data() + wantClear, clearBuf.data())) {
                return false;
            }
        } else if (cipherIndex == 1) {
            unsigned char iv[12] = {0};
            std::memcpy(iv, fileId, 8);
            for (int b = 0; b < 4; b++) iv[8 + b] = static_cast<unsigned char>((chunkIndex >> (24 - b * 8)) & 0xFF);
            unsigned char aad[24] = {0};
            std::memcpy(aad, fileId, 16);
            for (int b = 0; b < 8; b++) aad[16 + b] = static_cast<unsigned char>((chunkIndex >> (56 - b * 8)) & 0xFF);
            if (!gcmCtx.open(iv, 12, aad, 24, encBuf.data(), wantClear,
                             encBuf.data() + wantClear, clearBuf.data())) {
                return false;
            }
        } else {
            size_t sectorCount = (wantClear + 511) / 512;
            size_t paddedLen = sectorCount * 512;
            unsigned char macPrefix[24];
            std::memcpy(macPrefix, fileId, 16);
            for (int b = 0; b < 8; b++) macPrefix[16 + b] = static_cast<unsigned char>((chunkIndex >> (56 - b * 8)) & 0xFF);
            unsigned char computedChunkMac[32];
            chunkMac->reset();
            chunkMac->update(macPrefix, sizeof(macPrefix));
            chunkMac->update(encBuf.data(), paddedLen);
            chunkMac->final(computedChunkMac);
            const unsigned char* expectedChunkMac = encBuf.data() + paddedLen;
            int tagDiff = 0;
            for (int i = 0; i < 32; i++) tagDiff |= (expectedChunkMac[i] ^ computedChunkMac[i]);
            if (tagDiff != 0) return false;
            cascadeDecryptSectors(cascadeCtx, chunkIndex * 128, sectorCount, encBuf.data(), clearBuf.data());
        }

        if (!out.write(clearBuf.data(), wantClear)) {
            return false;
        }

        bytesReadTotal += encChunkLen;
        bytesWrittenTotal += wantClear;
        chunkIndex++;
        if (progressCallback) progressCallback(bytesWrittenTotal, originalFileSize);
    }
    return true;
}

bool decryptSingleFile(
    int srcFd,
    int destFd,
    const unsigned char* password,
    size_t passwordLen,
    const int* keyfileFds,
    int keyfileCount,
    int opId,
    std::function<bool()> cancelCheck,
    std::function<void(uint64_t bytesDone, uint64_t bytesTotal)> progressCallback,
    veage::DecryptStatus* ageStatus
) {
    if (srcFd < 0 || destFd < 0) return false;
    FdSink out(destFd);
    return decryptSingleFileTo(srcFd, out, password, passwordLen, keyfileFds, keyfileCount, opId,
                               cancelCheck, progressCallback, ageStatus);
}
