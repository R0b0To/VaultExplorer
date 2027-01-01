// The age v1 file format (https://c2sp.org/age), passphrase (scrypt) recipient only, binary and ASCII armored.
//
// Written by the single-file tool next to its own .vxenc format, so a backup made here opens with the `age` and
// `rage` command-line tools and the other way round. Public-key recipients are out of scope: such a file is
// recognised and reported as NotPassphrase.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>

#include "crypto/plain_sink.h"
#include "crypto/plain_source.h"

namespace veage {

// scrypt N = 2^logN, r = 8, p = 1. 18 (256 MiB) is what the `age` command-line tool writes. `rage` picks a value
// from the speed of the encrypting machine, which can be higher on a fast desktop; 20 (1 GiB of scrypt state,
// computed here in 256 MiB with the time-memory trade-off) is the most this reader accepts.
constexpr int kEncryptLogN = 18;
constexpr int kMaxLogN = 20;

enum class DecryptStatus {
    Ok,
    Failed,             // damaged, truncated, I/O error or cancelled
    WrongPassphrase,
    NotPassphrase,      // a well-formed age header, but encrypted to a key rather than a passphrase
    WorkFactorTooHigh,  // logN above kMaxLogN
};

using CancelCheck = std::function<bool()>;
using Progress = std::function<void(uint64_t bytesDone, uint64_t bytesTotal)>;

// True when the file begins like an age file, binary or armored. Reads with pread, so the offset is untouched.
bool isAgeFile(int fd);

// Both functions read [srcFd] from offset 0 and write [destFd] from offset 0; neither closes them. On any failure
// the destination holds a partial result that the caller must delete. [passphrase] is UTF-8 (Java's modified
// UTF-8 is accepted too, see the .cpp).
bool encrypt(int srcFd, int destFd, const uint8_t* passphrase, size_t passphraseLen, bool armor,
             const CancelCheck& cancel, const Progress& progress, int logN = kEncryptLogN);

// The same, with the plaintext taken from [src], which need not be a file.
bool encrypt(veplain::PlainSource& src, int destFd, const uint8_t* passphrase, size_t passphraseLen, bool armor,
             const CancelCheck& cancel, const Progress& progress, int logN = kEncryptLogN);

DecryptStatus decrypt(int srcFd, int destFd, const uint8_t* passphrase, size_t passphraseLen,
                      const CancelCheck& cancel, const Progress& progress);

// The same, appending the plaintext to [out] in place of a file.
DecryptStatus decrypt(int srcFd, veplain::PlainSink& out, const uint8_t* passphrase, size_t passphraseLen,
                      const CancelCheck& cancel, const Progress& progress);

}  // namespace veage
