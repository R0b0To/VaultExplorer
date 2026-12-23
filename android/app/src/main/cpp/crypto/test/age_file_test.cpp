// Host-side test for crypto/age_file (needs BoringSSL, no Android toolchain): built and run by the "Native
// host-side tests" CMake target age_file_test.
//
// The fixtures were written by an independent Python implementation (hashlib.scrypt + `cryptography`) and checked
// to open with the `age` command-line tool and with rage. Work factor 10 keeps the test fast.
#include "../age_file.h"

#include <fcntl.h>
#include <unistd.h>

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

#define CHECK(cond)                                                                        \
    do {                                                                                   \
        if (!(cond)) {                                                                     \
            std::fprintf(stderr, "CHECK failed at %s:%d: %s\n", __FILE__, __LINE__, #cond); \
            std::exit(1);                                                                  \
        }                                                                                  \
    } while (0)

using veage::DecryptStatus;
using Bytes = std::vector<uint8_t>;

namespace {

constexpr const char* kBinaryHex =
    "6167652d656e6372797074696f6e2e6f72672f76310a2d3e207363727970742045424553457851564668635947526f62"
    "4842306548772031300a4e71556f59742f64732b542b674f577a5363346b662f414c474857726842756b4c6a6d414131"
    "6f77484e490a2d2d2d20507576332f6d4e57566662336732636b6f666b315551306d6d5a65744849494679726d587145"
    "706538684d0a202122232425262728292a2b2c2d2e2f04e2b6485f2e1dc5236a772921ee8dd7c47acb577a8eea6d1d3e"
    "4692a278e5ba8f5d77fb7c797078b36f";
constexpr const char* kArmored =
    "-----BEGIN AGE ENCRYPTED FILE-----\n"
    "YWdlLWVuY3J5cHRpb24ub3JnL3YxCi0+IHNjcnlwdCBFQkVTRXhRVkZoY1lHUm9i\n"
    "SEIwZUh3IDEwCk5xVW9ZdC9kcytUK2dPV3pTYzRrZi9BTEdIV3JoQnVrTGptQUEx\n"
    "b3dITkkKLS0tIFB1djMvbU5XVmZiM2cyY2tvZmsxVVEwbW1aZXRISUlGeXJtWHFF\n"
    "cGU4aE0KICEiIyQlJicoKSorLC0uLwTitkhfLh3FI2p3KSHujdfEestXeo7qbR0+\n"
    "RpKieOW6j113+3x5cHizbw==\n"
    "-----END AGE ENCRYPTED FILE-----\n";
constexpr const char* kPublicKeyFile =
    "-----BEGIN AGE ENCRYPTED FILE-----\n"
    "YWdlLWVuY3J5cHRpb24ub3JnL3YxCi0+IFgyNTUxOSA3NmxEUXJmRnJ4cEh2M2Zk\n"
    "blp1OVhzVjZrZE1lcDVPL3VUUThVTzVlV3pzClY3WnpqSzlYaU9hejQvZHp3cEgz\n"
    "SkwvMmRXMmJUb0pZQnFjRUhWa3FmN00KLT4gYi1ncmVhc2UgcmBGRVogXy0pcDQg\n"
    "ZwpVeGRRNWVWV1JNOUZjNGNyakV4WXN1Y09OMzBiMFkrZVYwWGFKS3NIeE5VQnZx\n"
    "TG5CRjBuVjFBYVk5V080R2MrCmFsRWZ2QkVDa0EKLS0tIDBKUDFMN1paaExUYVJH\n"
    "SEh1aTlrZE1lc25MSVI1enJ3REo3aFFqZ01MYWcKxi95xzVr2ZvgdVEHZpT1H0oe\n"
    "9fjRSJveWgVESC1H/Bye25LG9j2o6A==\n"
    "-----END AGE ENCRYPTED FILE-----\n";

const std::string kPassphrase = "fixture passphrase";
const std::string kPlaintext = "VaultExplorer age fixture\n";

Bytes bytes(const std::string& s) { return Bytes(s.begin(), s.end()); }

Bytes fromHex(const char* hex) {
    Bytes out;
    for (; hex[0] && hex[1]; hex += 2) {
        unsigned v = 0;
        CHECK(std::sscanf(hex, "%2x", &v) == 1);
        out.push_back(static_cast<uint8_t>(v));
    }
    return out;
}

// An unlinked temporary file holding [data].
int tempFile(const Bytes& data = {}) {
    FILE* f = std::tmpfile();
    CHECK(f != nullptr);
    const int fd = dup(fileno(f));
    std::fclose(f);
    CHECK(fd >= 0);
    CHECK(data.empty() || pwrite(fd, data.data(), data.size(), 0) == static_cast<ssize_t>(data.size()));
    return fd;
}

Bytes contents(int fd) {
    Bytes out;
    uint8_t buf[4096];
    ssize_t n;
    while ((n = pread(fd, buf, sizeof(buf), static_cast<off_t>(out.size()))) > 0) out.insert(out.end(), buf, buf + n);
    return out;
}

Bytes encrypt(const Bytes& plain, const std::string& pass, bool armor) {
    const int src = tempFile(plain), dst = tempFile();
    CHECK(veage::encrypt(src, dst, reinterpret_cast<const uint8_t*>(pass.data()), pass.size(), armor, nullptr, nullptr,
                         10));
    CHECK(veage::isAgeFile(dst));
    Bytes out = contents(dst);
    close(src);
    close(dst);
    return out;
}

DecryptStatus decrypt(const Bytes& file, const std::string& pass, Bytes* plain = nullptr) {
    const int src = tempFile(file), dst = tempFile();
    const DecryptStatus status = veage::decrypt(src, dst, reinterpret_cast<const uint8_t*>(pass.data()), pass.size(),
                                                nullptr, nullptr);
    if (plain) *plain = contents(dst);
    close(src);
    close(dst);
    return status;
}

bool opensAs(const Bytes& file, const std::string& pass, const Bytes& expected) {
    Bytes plain;
    return decrypt(file, pass, &plain) == DecryptStatus::Ok && plain == expected;
}

std::string replaced(std::string s, const std::string& from, const std::string& to) {
    const size_t i = s.find(from);
    CHECK(i != std::string::npos);
    return s.replace(i, from.size(), to);
}

}  // namespace

int main() {
    const Bytes binary = fromHex(kBinaryHex);
    const std::string armored = kArmored;

    // ── Files written elsewhere ──────────────────────────────────────────
    CHECK(opensAs(binary, kPassphrase, bytes(kPlaintext)));
    CHECK(opensAs(bytes(armored), kPassphrase, bytes(kPlaintext)));
    CHECK(opensAs(bytes("\n  " + armored + "\n\n"), kPassphrase, bytes(kPlaintext)));
    std::string crlf;
    for (char c : armored) crlf += c == '\n' ? std::string("\r\n") : std::string(1, c);
    CHECK(opensAs(bytes(crlf), kPassphrase, bytes(kPlaintext)));

    // ── Round trips around the 64 KiB chunk size ─────────────────────────
    for (size_t size : {0u, 1u, 48u, 65535u, 65536u, 65537u, 131072u, 200000u}) {
        Bytes plain(size);
        for (size_t i = 0; i < size; i++) plain[i] = static_cast<uint8_t>(i * 31 + i / 251);
        CHECK(opensAs(encrypt(plain, "pw", false), "pw", plain));
        CHECK(opensAs(encrypt(plain, "pw", true), "pw", plain));
    }

    // ── Passphrases ──────────────────────────────────────────────────────
    CHECK(decrypt(binary, "fixture passphrasE") == DecryptStatus::WrongPassphrase);
    // U+1F511 as real UTF-8 and as Java's modified UTF-8 (two surrogates) is the same passphrase.
    CHECK(opensAs(encrypt(bytes("x"), "k\xED\xA0\xBD\xED\xB4\x91", false), "k\xF0\x9F\x94\x91", bytes("x")));

    // ── Damage ───────────────────────────────────────────────────────────
    Bytes twoChunks(70000, 0x5A);
    const Bytes big = encrypt(twoChunks, "pw", false);
    const size_t finalChunk = (twoChunks.size() - 65536) + 16;
    for (size_t cut : {size_t{1}, finalChunk, finalChunk + 1}) {  // includes dropping the whole final chunk
        CHECK(decrypt(Bytes(big.begin(), big.end() - cut), "pw") == DecryptStatus::Failed);
    }
    Bytes extended = big;
    extended.push_back(0);
    CHECK(decrypt(extended, "pw") == DecryptStatus::Failed);
    Bytes flipped = big;
    flipped[flipped.size() - 100] ^= 1;
    CHECK(decrypt(flipped, "pw") == DecryptStatus::Failed);
    const std::string text(binary.begin(), binary.end());
    Bytes badMac = binary;
    badMac[text.find("\n--- ") + 6] ^= 1;
    CHECK(decrypt(badMac, kPassphrase) == DecryptStatus::Failed);
    CHECK(decrypt(bytes(armored + "trailing"), kPassphrase) == DecryptStatus::Failed);
    CHECK(decrypt(bytes(replaced(armored, "-----END AGE ENCRYPTED FILE-----\n", "")), kPassphrase) ==
          DecryptStatus::Failed);

    // ── Files this reader does not open ──────────────────────────────────
    CHECK(decrypt(bytes(kPublicKeyFile), "pw") == DecryptStatus::NotPassphrase);
    CHECK(decrypt(bytes(replaced(text, " 10\n", " 21\n")), kPassphrase) == DecryptStatus::WorkFactorTooHigh);
    CHECK(decrypt(bytes(replaced(text, " 10\n", " 010\n")), kPassphrase) == DecryptStatus::Failed);
    const int notAge = tempFile(bytes("VXENC\x01 not an age file"));
    CHECK(!veage::isAgeFile(notAge));
    close(notAge);

    std::puts("age_file_test: ok");
    return 0;
}
