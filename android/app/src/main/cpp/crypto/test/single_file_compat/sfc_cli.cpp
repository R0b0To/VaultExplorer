// Command-line wrapper around encryptSingleFile / decryptSingleFile for the differential tests (t_single_file.py).
//   sfc_cli enc <cipherIndex> <src> <dst> <passwordFile>
//   sfc_cli dec <src> <dst> <passwordFile>
// Exit status 0 = success, 1 = the operation failed (wrong password, tampered file, ...), 2 = usage / I/O error.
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

int main(int argc, char** argv) {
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
