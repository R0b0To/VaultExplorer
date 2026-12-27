// Regression checks found by archive/bench/archive_bench.cpp:
//
//  1. archiveExtractAll skipped every entry whose name merely CONTAINED ".." ("notes..v2.txt", "..hidden"),
//     silently, with status Ok. Only a ".." path component is traversal.
//  2. Scanning a passphrase-protected solid 7z with its passphrase decoded the whole archive (the passphrase probe
//     starts the folder decoder, after which every skipped entry is decoded). The listing must stay a header walk.
//
// g++ -std=c++17 archive_scan_regression_test.cpp ../archive_engine.cpp -larchive -o archive_scan_regression_test
#include "../archive_engine.h"

#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <utility>
#include <vector>

namespace {

int g_failures = 0;
#define CHECK(cond, what)                                                          \
    do {                                                                           \
        if (!(cond)) {                                                             \
            std::fprintf(stderr, "FAILED: %s  [%s:%d]\n", what, __FILE__, __LINE__); \
            ++g_failures;                                                          \
        }                                                                          \
    } while (0)

using Bytes = std::vector<uint8_t>;
using Files = std::vector<std::pair<std::string, std::string>>;

ArchiveStreamSource memorySource(const Bytes& data, size_t* bytesRead = nullptr) {
    ArchiveStreamSource s;
    s.size = [&data]() { return static_cast<uint64_t>(data.size()); };
    s.read = [&data, bytesRead](uint64_t off, uint8_t* d, size_t n) -> int64_t {
        if (off >= data.size()) return 0;
        const size_t got = static_cast<size_t>(std::min<uint64_t>(n, data.size() - off));
        std::memcpy(d, data.data() + off, got);
        if (bytesRead) *bytesRead += got;
        return static_cast<int64_t>(got);
    };
    return s;
}

struct Built {
    Bytes data;
    size_t sinkCalls = 0;
    ArchiveCreateResult res;
};

Built build(ArchiveFormat fmt, const Files& files, const std::string& pass = "", int level = kArchiveDefaultCompressionLevel,
            ArchiveCompressionMethod method = ArchiveCompressionMethod::Default) {
    Built b;
    std::vector<ArchiveSourceEntry> entries;
    for (const auto& f : files) {
        ArchiveSourceEntry e;
        e.pathInArchive = f.first;
        e.uncompressedSize = f.second.size();
        e.modTimeEpochSeconds = 1700000000;
        auto off = std::make_shared<size_t>(0);
        const std::string* content = &f.second;
        e.readData = [content, off](uint8_t* dest, size_t len) -> int64_t {
            const size_t n = std::min(len, content->size() - *off);
            std::memcpy(dest, content->data() + *off, n);
            *off += n;
            return static_cast<int64_t>(n);
        };
        entries.push_back(std::move(e));
    }
    ArchiveSink sink;
    sink.write = [&b](const uint8_t* d, size_t n) -> int64_t {
        b.data.insert(b.data.end(), d, d + n);
        ++b.sinkCalls;
        return static_cast<int64_t>(n);
    };
    b.res = archiveCreate(sink, fmt, entries, pass, false, nullptr, level, method);
    return b;
}

std::string randomBytes(size_t n, uint64_t seed) {
    std::string s(n, '\0');
    uint64_t x = seed * 0x9E3779B97F4A7C15ull + 1;
    for (size_t i = 0; i < n; ++i) {
        x ^= x << 13;
        x ^= x >> 7;
        x ^= x << 17;
        s[i] = static_cast<char>(x >> 24);
    }
    return s;
}

std::set<std::string> extractAllNames(const Bytes& archive) {
    std::set<std::string> names;
    ArchiveStreamSource src = memorySource(archive);
    archiveExtractAll(
        src, "", "", [](const std::string&) { return true; },
        [&names](const std::string& path, uint64_t, const uint8_t*, size_t) {
            names.insert(path);
            return true;
        });
    return names;
}

void testNamesWithDoubleDots() {
    const Files files = {
        {"notes..v2.txt", "a"},      {"wait... what.txt", "b"}, {"..hidden", "c"},      {"dir..x/inner.txt", "d"},
        {"ok.txt", "e"},             {"../evil.txt", "x"},      {"a/../../evil2.txt", "x"}, {"a/b/../c.txt", "x"},
    };
    for (ArchiveFormat fmt : {ArchiveFormat::Zip, ArchiveFormat::SevenZip, ArchiveFormat::TarGz}) {
        const Built b = build(fmt, files);
        CHECK(b.res.status == ArchiveOpenStatus::Ok, "build names archive");
        const std::set<std::string> got = extractAllNames(b.data);
        const std::set<std::string> want = {"notes..v2.txt", "wait... what.txt", "..hidden", "dir..x/inner.txt", "ok.txt"};
        CHECK(got == want, "names containing '..' are extracted, ../ traversal is still refused");
    }
}

void testEncrypted7zListingIsAHeaderWalk() {
    Files files;
    for (int i = 0; i < 40; ++i) files.push_back({"data/f" + std::to_string(i) + ".bin", randomBytes(100 * 1024, i + 1)});
    const std::string pass = "correct horse";
    const Built b = build(ArchiveFormat::SevenZip, files, pass, 1, ArchiveCompressionMethod::Lzma2);
    CHECK(b.res.status == ArchiveOpenStatus::Ok, "build encrypted 7z");
    CHECK(b.data.size() > 3 * 1024 * 1024, "random payload stays incompressible (test premise)");

    size_t read = 0;
    const ArchiveIndexResult ok = archiveScanEntries(memorySource(b.data, &read), pass);
    CHECK(ok.status == ArchiveOpenStatus::Ok, "scan with the right passphrase");
    CHECK(ok.entries.size() >= 40, "scan lists every entry");
    CHECK(read * 2 < b.data.size(), "scanning an encrypted solid 7z must not decode (read) the whole archive");

    const ArchiveIndexResult wrong = archiveScanEntries(memorySource(b.data), "wrong passphrase");
    CHECK(wrong.status == ArchiveOpenStatus::WrongPassphrase, "wrong passphrase is still reported at scan time");
    CHECK(wrong.entries.empty(), "no listing is returned for a wrong passphrase");

    const ArchiveIndexResult none = archiveScanEntries(memorySource(b.data), "");
    CHECK(none.status == ArchiveOpenStatus::Ok && none.entries.size() >= 40, "no passphrase: listing still works");

    int32_t last = -1;
    for (const auto& e : ok.entries) {
        if (!e.isDirectory) last = e.index;
    }
    const ArchiveExtractResult x = archiveExtractEntry(memorySource(b.data), last, pass);
    CHECK(x.status == ArchiveOpenStatus::Ok && std::string(x.data.begin(), x.data.end()) == files.back().second,
          "extract after the deferred probe returns the right bytes");
}

}  // namespace

int main() {
    testNamesWithDoubleDots();
    testEncrypted7zListingIsAHeaderWalk();
    if (g_failures) {
        std::fprintf(stderr, "archive_scan_regression_test: %d check(s) failed\n", g_failures);
        return 1;
    }
    std::printf("archive_scan_regression_test: all checks passed\n");
    return 0;
}
