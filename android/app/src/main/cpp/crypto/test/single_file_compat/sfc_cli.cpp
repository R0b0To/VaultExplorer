// Command-line wrapper around encryptSingleFile / decryptSingleFile for the differential tests (t_single_file.py).
//   sfc_cli enc <cipherIndex> <src> <dst> <passwordFile>
//   sfc_cli dec <src> <dst> <passwordFile>
//   sfc_cli mem <src> <dst> <passwordFile> <capacity>   decrypt into a buffer; dst is written only on success
//   sfc_cli encmem <cipherIndex> <src> <dst> <passwordFile>   read src first, then encrypt from memory
// Exit status 0 = success, 1 = the operation failed (wrong password, tampered file, ...), 2 = usage / I/O error,
// 3 = mem: the plaintext does not fit, 4 = mem: a byte past the buffer was written.
#include <fcntl.h>
#include <unistd.h>

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

#include "crypto/single_file_crypto.h"

static bool readAll(const char* path, std::vector<unsigned char>& out) {
    FILE* f = std::fopen(path, "rb");
    if (!f) return false;
    unsigned char buf[4096];
    size_t n;
    while ((n = std::fread(buf, 1, sizeof(buf), f)) > 0) out.insert(out.end(), buf, buf + n);
    std::fclose(f);
    return true;
}

// The plaintext goes to memory; guard bytes behind the buffer show an overrun.
static int decryptToMemory(char** argv) {
    std::vector<unsigned char> pw;
    if (!readAll(argv[4], pw)) return 2;
    const size_t capacity = static_cast<size_t>(std::strtoull(argv[5], nullptr, 10));
    const int src = ::open(argv[2], O_RDONLY);
    if (src < 0) return 2;
    std::vector<unsigned char> buffer(capacity + 64, 0xA5);
    veplain::BufferSink sink(buffer.data(), capacity);
    const bool ok = decryptSingleFileTo(src, sink, pw.data(), pw.size(), nullptr, 0, 0, nullptr, nullptr);
    ::close(src);
    for (size_t i = capacity; i < buffer.size(); i++) {
        if (buffer[i] != 0xA5) return 4;
    }
    if (!ok) return sink.overflowed() ? 3 : 1;
    FILE* f = std::fopen(argv[3], "wb");
    if (!f) return 2;
    const bool wrote = std::fwrite(buffer.data(), 1, sink.size(), f) == sink.size();
    return std::fclose(f) == 0 && wrote ? 0 : 2;
}

// The plaintext is already in memory, as typed text is in the app.
static int encryptFromMemory(char** argv) {
    std::vector<unsigned char> plain, pw;
    if (!readAll(argv[3], plain) || !readAll(argv[5], pw)) return 2;
    const int dst = ::open(argv[4], O_RDWR | O_CREAT | O_TRUNC, 0600);
    if (dst < 0) return 2;
    veplain::BufferSource source(plain.data(), plain.size());
    const bool ok = encryptSingleFileFrom(source, dst, std::atoi(argv[2]), pw.data(), pw.size(), nullptr, 0, 0,
                                          nullptr, nullptr);
    ::close(dst);
    return ok ? 0 : 1;
}

int main(int argc, char** argv) {
    if (argc == 6 && std::strcmp(argv[1], "mem") == 0) return decryptToMemory(argv);
    if (argc == 6 && std::strcmp(argv[1], "encmem") == 0) return encryptFromMemory(argv);
    if (argc < 5) {
        std::fprintf(stderr, "usage: %s enc <cipher> <src> <dst> <pwfile> | dec <src> <dst> <pwfile>\n", argv[0]);
        return 2;
    }
    const bool enc = std::strcmp(argv[1], "enc") == 0;
    if (!enc && std::strcmp(argv[1], "dec") != 0) return 2;
    if (enc && argc < 6) return 2;
    const int cipher = enc ? std::atoi(argv[2]) : 0;
    const char* srcPath = enc ? argv[3] : argv[2];
    const char* dstPath = enc ? argv[4] : argv[3];
    const char* pwPath = enc ? argv[5] : argv[4];

    std::vector<unsigned char> pw;
    if (!readAll(pwPath, pw)) return 2;
    const int src = ::open(srcPath, O_RDONLY);
    const int dst = ::open(dstPath, O_RDWR | O_CREAT | O_TRUNC, 0600);
    if (src < 0 || dst < 0) return 2;
    const bool ok = enc ? encryptSingleFile(src, dst, cipher, pw.data(), pw.size(), nullptr, 0, 0, nullptr, nullptr)
                        : decryptSingleFile(src, dst, pw.data(), pw.size(), nullptr, 0, 0, nullptr, nullptr);
    ::close(src);
    ::close(dst);
    return ok ? 0 : 1;
}
