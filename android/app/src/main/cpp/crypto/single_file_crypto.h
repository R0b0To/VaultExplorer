#pragma once
#include <cstdint>
#include <cstddef>
#include <functional>

#include "crypto/age_file.h"
#include "crypto/plain_source.h"

// cipherIndex values that select the age format (crypto/age_file.h). The others pick a cipher for this tool's own
// .vxenc format (2 is AES Crypt) and are stored in those files' headers, so these are kept well apart from them.
constexpr int kSingleFileCipherAge = 100;
constexpr int kSingleFileCipherAgeArmored = 101;
// Armored age meant for a QR code: encrypting fails for a source above kAgeQrMaxPlaintext. That many bytes give
// 2,953 characters of armor at the default work factor, exactly what the largest code (version 40, low) holds.
constexpr int kSingleFileCipherAgeQr = 102;
constexpr uint64_t kAgeQrMaxPlaintext = 1948;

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
);

// encryptSingleFile with the plaintext taken from [src]: typed text is encrypted from memory, so that it is never
// written anywhere in the clear. The output is the same as for a file holding those bytes. Keyfile descriptors are
// consumed; [destFd] is not closed.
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
);

// The format is detected from the file. For an age file, [ageStatus] (optional) says why decryption failed; it is
// left untouched for the other formats. age has no keyfiles, so any supplied are closed and ignored.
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
    veage::DecryptStatus* ageStatus = nullptr
);

// decryptSingleFile with the plaintext appended to [out], so that it can stay in memory. AES Crypt authenticates
// only at the end: whatever [out] holds after a failure must be discarded.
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
    veage::DecryptStatus* ageStatus = nullptr
);
