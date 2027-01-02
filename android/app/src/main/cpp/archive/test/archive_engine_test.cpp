// Exercises archive_engine.cpp against a real libarchive (not a fake/stub),
// over in-memory archives this test builds itself with libarchive's own
// write API -- so there's no fixture file to keep in the repo and no
// dependency on a real mounted container. Covers: metadata-only indexing
// (no payload decompression happens during a scan), single-entry
// extraction skipping unrelated entries, AES-256 ZIP passphrase handling
// (right password, wrong password, and no password at all), and a
// non-ZIP format+filter combination (tar+gzip) to confirm the engine
// isn't ZIP-specific.
//
// g++ -std=c++17 archive_engine_test.cpp ../archive_engine.cpp -larchive -o archive_engine_test && ./archive_engine_test
#include "../archive_engine.h"

#include <archive.h>
#include <archive_entry.h>

#include <algorithm>
#include <cassert>
#include <cstdio>
#include <cstring>
#include <string>
#include <utility>
#include <vector>

namespace {

void writeEntry(struct archive* a, const std::string& path, const std::string& content) {
    struct archive_entry* entry = archive_entry_new();
    archive_entry_set_pathname(entry, path.c_str());
    archive_entry_set_filetype(entry, AE_IFREG);
    archive_entry_set_perm(entry, 0644);
    archive_entry_set_size(entry, static_cast<int64_t>(content.size()));
    archive_write_header(a, entry);
    archive_write_data(a, content.data(), content.size());
    archive_entry_free(entry);
}

// Builds a ZIP (optionally AES-256 encrypted, if `passphrase` is non-empty)
// containing one directory entry plus the given name->content files.
std::vector<uint8_t> buildZip(const std::vector<std::pair<std::string, std::string>>& files,
                              const std::string& passphrase = "",
                              bool includeDir = true) {
    struct archive* a = archive_write_new();
    archive_write_set_format_zip(a);
    if (!passphrase.empty()) {
        archive_write_set_passphrase(a, passphrase.c_str());
        archive_write_set_options(a, "zip:encryption=aes256");
    }
    std::vector<uint8_t> buffer(1 << 20);
    size_t used = 0;
    archive_write_open_memory(a, buffer.data(), buffer.size(), &used);

    if (includeDir) {
        struct archive_entry* dirEntry = archive_entry_new();
        archive_entry_set_pathname(dirEntry, "docs/");
        archive_entry_set_filetype(dirEntry, AE_IFDIR);
        archive_entry_set_perm(dirEntry, 0755);
        archive_write_header(a, dirEntry);
        archive_entry_free(dirEntry);
    }

    for (const auto& file : files) {
        writeEntry(a, file.first, file.second);
    }

    archive_write_close(a);
    archive_write_free(a);
    buffer.resize(used);
    return buffer;
}

std::vector<uint8_t> buildTarGz(const std::vector<std::pair<std::string, std::string>>& files) {
    struct archive* a = archive_write_new();
    archive_write_set_format_pax_restricted(a);
    archive_write_add_filter_gzip(a);
    std::vector<uint8_t> buffer(1 << 20);
    size_t used = 0;
    archive_write_open_memory(a, buffer.data(), buffer.size(), &used);
    for (const auto& file : files) {
        writeEntry(a, file.first, file.second);
    }
    archive_write_close(a);
    archive_write_free(a);
    buffer.resize(used);
    return buffer;
}

// Bytes must outlive the returned source -- same contract real callers
// have with whatever backs their ArchiveStreamSource.
ArchiveStreamSource sourceOver(const std::vector<uint8_t>& bytes) {
    ArchiveStreamSource source;
    source.size = [&bytes]() { return static_cast<uint64_t>(bytes.size()); };
    source.read = [&bytes](uint64_t offset, uint8_t* dest, size_t length) -> int64_t {
        if (offset >= bytes.size()) return 0;
        const size_t available = std::min(length, bytes.size() - static_cast<size_t>(offset));
        std::memcpy(dest, bytes.data() + offset, available);
        return static_cast<int64_t>(available);
    };
    return source;
}

// Builds a 7-Zip archive through the engine's own archiveCreate() -- the code
// path the app uses -- from name->content files, optionally password protected.
std::vector<uint8_t> buildSevenZipViaEngine(const std::vector<std::pair<std::string, std::string>>& files,
                                            const std::string& passphrase = "",
                                            bool encryptFilenames = false) {
    std::vector<uint8_t> out;
    ArchiveSink sink;
    sink.write = [&out](const uint8_t* data, size_t length) -> int64_t {
        out.insert(out.end(), data, data + length);
        return static_cast<int64_t>(length);
    };
    std::vector<size_t> offsets(files.size(), 0);
    std::vector<ArchiveSourceEntry> entries(files.size());
    for (size_t i = 0; i < files.size(); ++i) {
        const std::string& content = files[i].second;
        entries[i].pathInArchive = files[i].first;
        entries[i].uncompressedSize = content.size();
        entries[i].readData = [&content, &offsets, i](uint8_t* dest, size_t length) -> int64_t {
            const size_t n = std::min(length, content.size() - offsets[i]);
            std::memcpy(dest, content.data() + offsets[i], n);
            offsets[i] += n;
            return static_cast<int64_t>(n);
        };
    }
    const auto result = archiveCreate(sink, ArchiveFormat::SevenZip, entries, passphrase, encryptFilenames);
    assert(result.status == ArchiveOpenStatus::Ok);
    assert(result.entriesArchived == files.size());
    return out;
}

// Builds an archive in any ArchiveFormat through the engine's own
// archiveCreate(), from name->content files (no passphrase).
std::vector<uint8_t> buildViaEngine(ArchiveFormat format,
                                    const std::vector<std::pair<std::string, std::string>>& files) {
    std::vector<uint8_t> out;
    ArchiveSink sink;
    sink.write = [&out](const uint8_t* data, size_t length) -> int64_t {
        out.insert(out.end(), data, data + length);
        return static_cast<int64_t>(length);
    };
    std::vector<size_t> offsets(files.size(), 0);
    std::vector<ArchiveSourceEntry> entries(files.size());
    for (size_t i = 0; i < files.size(); ++i) {
        const std::string& content = files[i].second;
        entries[i].pathInArchive = files[i].first;
        entries[i].uncompressedSize = content.size();
        entries[i].readData = [&content, &offsets, i](uint8_t* dest, size_t length) -> int64_t {
            const size_t n = std::min(length, content.size() - offsets[i]);
            std::memcpy(dest, content.data() + offsets[i], n);
            offsets[i] += n;
            return static_cast<int64_t>(n);
        };
    }
    const auto result = archiveCreate(sink, format, entries);
    assert(result.status == ArchiveOpenStatus::Ok);
    assert(result.entriesArchived == files.size());
    return out;
}

// Tiny 7-Zip archives produced by the real 7-Zip (password: hunter2).
// Files: a.txt = "hello from a" + newline, 20 times; b.txt = "bravo" + newline, 30 times;
// c.txt = "charlie" + newline, 25 times.
// kSevenZipHeaderEncrypted: 7z a -mhe=on a.txt b.txt   (file names are encrypted too)
// kSevenZipAesBcj:          7z a -mf=BCJ -m0=lzma a.txt (3-coder chain: AES + LZMA + BCJ)
// kSevenZipNonSolid:        7z a -ms=off a.txt b.txt c.txt (one AES folder per file)
// kSevenZipSingleHeaderEncrypted:      7z a -mhe=on a.txt   (ONE entry: 7-Zip then stores the
//                                      encrypted header as a lone AES coder, no LZMA)
// kSevenZipSingleEmptyHeaderEncrypted: 7z a -mhe=on empty.txt   (same header layout, and no data
//                                      stream at all: empty.txt is a 0-byte file)
const unsigned char kSevenZipHeaderEncrypted[] = {
    0x37, 0x7a, 0xbc, 0xaf, 0x27, 0x1c, 0x00, 0x04, 0x5f, 0x53, 0x23, 0xea, 0xb0, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x3d, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x02, 0x6f, 0x9d, 0x67,
    0xf6, 0xf8, 0xac, 0xfa, 0xd9, 0x17, 0x1e, 0x7f, 0x29, 0xac, 0xbd, 0x85, 0x1c, 0xf7, 0xce, 0x71,
    0x41, 0x91, 0xf4, 0xad, 0xb2, 0x6d, 0xf0, 0x71, 0x93, 0xe2, 0xc9, 0xa4, 0x5c, 0x7b, 0xc2, 0x4f,
    0x6d, 0xf7, 0xad, 0x65, 0x88, 0x98, 0x8e, 0x9d, 0x73, 0x76, 0x83, 0x86, 0x1e, 0x83, 0xa3, 0x9f,
    0x94, 0x4f, 0x05, 0x95, 0x12, 0x4b, 0xe0, 0x18, 0x7c, 0x4c, 0xd5, 0x5d, 0xd2, 0xc5, 0x40, 0xd8,
    0x3a, 0x10, 0x07, 0x61, 0xa3, 0xe3, 0xd4, 0xd8, 0x26, 0xdd, 0xc2, 0xd5, 0x7c, 0x2a, 0xdb, 0x31,
    0xf0, 0x64, 0xf4, 0xdf, 0x6c, 0x69, 0x47, 0xb0, 0xa3, 0x02, 0x38, 0xaa, 0x2c, 0xd1, 0x4f, 0x68,
    0x66, 0x64, 0x48, 0x0f, 0xb4, 0x9a, 0xf2, 0xf2, 0xdc, 0x24, 0xa3, 0x08, 0xa0, 0xe6, 0x98, 0x5d,
    0xab, 0xc9, 0x94, 0xd4, 0x70, 0xdc, 0x46, 0x56, 0x98, 0x22, 0xc2, 0xa8, 0xae, 0x0e, 0x88, 0x8b,
    0x9f, 0x38, 0x4a, 0x05, 0xde, 0x55, 0xde, 0x68, 0xb7, 0x3e, 0xb5, 0x10, 0x56, 0x47, 0xa9, 0x5b,
    0x81, 0x30, 0x7b, 0x33, 0x24, 0x14, 0xbc, 0x67, 0x76, 0xaf, 0xbf, 0xeb, 0xf7, 0x73, 0xd7, 0x04,
    0x73, 0xfc, 0x8a, 0x0e, 0x95, 0x68, 0x8a, 0x4a, 0xf4, 0xad, 0x50, 0x56, 0x7e, 0x4b, 0x41, 0x0b,
    0x17, 0x06, 0x30, 0x01, 0x09, 0x80, 0x80, 0x00, 0x07, 0x0b, 0x01, 0x00, 0x02, 0x24, 0x06, 0xf1,
    0x07, 0x01, 0x12, 0x53, 0x0f, 0xcd, 0xab, 0x63, 0xaa, 0x61, 0x93, 0x83, 0x58, 0xc2, 0xf3, 0x51,
    0x20, 0xc8, 0xc8, 0xd9, 0xb2, 0x23, 0x03, 0x01, 0x01, 0x05, 0x5d, 0x00, 0x10, 0x00, 0x00, 0x01,
    0x00, 0x0c, 0x7b, 0x80, 0x8e, 0x0a, 0x01, 0xd5, 0xff, 0xd1, 0x95, 0x00, 0x00,
};

const unsigned char kSevenZipAesBcj[] = {
    0x37, 0x7a, 0xbc, 0xaf, 0x27, 0x1c, 0x00, 0x04, 0xf5, 0x06, 0x45, 0xa1, 0x20, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x72, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x41, 0xbd, 0x4b, 0xd4,
    0x1a, 0x69, 0x58, 0x14, 0xc2, 0x09, 0x5c, 0x87, 0xe5, 0x06, 0x29, 0x94, 0xb3, 0xda, 0x57, 0x8a,
    0x8d, 0x5c, 0x4b, 0x2a, 0x11, 0xbe, 0x4b, 0x1e, 0xee, 0x98, 0x69, 0x2b, 0xed, 0x1c, 0x4e, 0xbf,
    0x01, 0x04, 0x06, 0x00, 0x01, 0x09, 0x20, 0x00, 0x07, 0x0b, 0x01, 0x00, 0x03, 0x24, 0x06, 0xf1,
    0x07, 0x01, 0x12, 0x53, 0x0f, 0x71, 0x25, 0xee, 0x8d, 0x46, 0xe9, 0x67, 0x80, 0xa7, 0x7d, 0xae,
    0xff, 0xe6, 0xe3, 0xbc, 0x26, 0x23, 0x03, 0x01, 0x01, 0x05, 0x5d, 0x00, 0x10, 0x00, 0x00, 0x04,
    0x03, 0x03, 0x01, 0x03, 0x01, 0x00, 0x02, 0x01, 0x0c, 0x15, 0x81, 0x04, 0x81, 0x04, 0x00, 0x08,
    0x0a, 0x01, 0x00, 0xc6, 0xa9, 0x6d, 0x00, 0x00, 0x05, 0x01, 0x19, 0x01, 0x00, 0x11, 0x0d, 0x00,
    0x61, 0x00, 0x2e, 0x00, 0x74, 0x00, 0x78, 0x00, 0x74, 0x00, 0x00, 0x00, 0x14, 0x0a, 0x01, 0x00,
    0xa6, 0xb6, 0xec, 0xd3, 0xe0, 0x58, 0xdd, 0x01, 0x15, 0x06, 0x01, 0x00, 0x20, 0x80, 0xa4, 0x81,
    0x00, 0x00,
};

const unsigned char kSevenZipNonSolid[] = {
    0x37, 0x7a, 0xbc, 0xaf, 0x27, 0x1c, 0x00, 0x04, 0x51, 0x72, 0x71, 0xc1, 0x0c, 0x01, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x22, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xb3, 0xad, 0x32, 0x8a,
    0x47, 0x93, 0x4d, 0xd3, 0xe6, 0x08, 0x5d, 0x9e, 0x61, 0x8c, 0x88, 0x88, 0x0e, 0xb1, 0xd2, 0x73,
    0x78, 0x37, 0x37, 0x9b, 0x38, 0x41, 0x9e, 0xa6, 0xfc, 0x33, 0xd3, 0x64, 0x16, 0x4d, 0xad, 0xd8,
    0x1a, 0x0b, 0xcb, 0x53, 0x56, 0xbd, 0x64, 0x0f, 0xa2, 0x12, 0xf0, 0xc3, 0xfd, 0xb0, 0x49, 0x9d,
    0xca, 0x55, 0xcd, 0x43, 0xd4, 0x73, 0x38, 0x33, 0x11, 0x94, 0xb9, 0x2b, 0xdc, 0x6d, 0x6d, 0x98,
    0xe5, 0x3e, 0xb9, 0x34, 0xc6, 0x6c, 0x1c, 0x72, 0xd1, 0x19, 0xfe, 0xd3, 0x2a, 0xd8, 0x9a, 0x5e,
    0xc6, 0x72, 0x50, 0xb1, 0x0b, 0x87, 0xf8, 0x4b, 0xe6, 0xff, 0x81, 0xb3, 0x6b, 0xbe, 0x39, 0xca,
    0x00, 0x00, 0x81, 0x33, 0x07, 0xae, 0x4f, 0xa0, 0x80, 0x6e, 0x73, 0x31, 0x06, 0xc1, 0x86, 0x5a,
    0x41, 0x07, 0x23, 0x9d, 0xcd, 0x21, 0x79, 0xf1, 0xc5, 0x33, 0x18, 0xc4, 0xda, 0x0a, 0x17, 0xdf,
    0x5e, 0x50, 0x6a, 0xd1, 0x7f, 0x51, 0xd7, 0x53, 0xad, 0x62, 0xc8, 0x9a, 0xf1, 0xf7, 0xc6, 0xa9,
    0xbc, 0x83, 0x28, 0x59, 0x73, 0xd9, 0x6a, 0xc7, 0x39, 0x5e, 0xbf, 0xbe, 0x8d, 0x51, 0xc8, 0x0a,
    0x8d, 0xf6, 0xfb, 0x0d, 0x02, 0xc7, 0xed, 0xa3, 0xf4, 0x4a, 0xae, 0x92, 0xf2, 0xfa, 0xa2, 0x39,
    0x26, 0x53, 0xd5, 0xb6, 0x58, 0xd3, 0x00, 0x9c, 0x0d, 0xd7, 0x3c, 0x72, 0x90, 0x38, 0x85, 0xdb,
    0x1c, 0x27, 0x7a, 0xd5, 0xe3, 0x0f, 0xbe, 0x37, 0x75, 0x29, 0x90, 0x3e, 0xab, 0xca, 0x81, 0xbb,
    0x9d, 0xd8, 0xbf, 0xd0, 0xbc, 0xe5, 0xbc, 0x14, 0x66, 0x0e, 0x39, 0x5e, 0xfd, 0xce, 0x2b, 0xef,
    0x41, 0x15, 0xf7, 0x8b, 0xf7, 0xe5, 0xc2, 0x67, 0x04, 0x3f, 0x9c, 0x05, 0x6b, 0xa5, 0x2f, 0x57,
    0x1c, 0x10, 0x86, 0x2d, 0x7e, 0x7b, 0x2b, 0x27, 0x1c, 0xe7, 0x64, 0x43, 0x20, 0xd3, 0x0a, 0xc8,
    0xf0, 0x8b, 0x4b, 0x04, 0x41, 0x3a, 0xec, 0x14, 0xe3, 0x00, 0x00, 0x00, 0x17, 0x06, 0x60, 0x01,
    0x09, 0x80, 0xac, 0x00, 0x07, 0x0b, 0x01, 0x00, 0x01, 0x23, 0x03, 0x01, 0x01, 0x05, 0x5d, 0x00,
    0x10, 0x00, 0x00, 0x0c, 0x80, 0xe2, 0x0a, 0x01, 0x71, 0x04, 0x6f, 0x08, 0x00, 0x00,
};

const unsigned char kSevenZipSingleHeaderEncrypted[] = {
    0x37, 0x7a, 0xbc, 0xaf, 0x27, 0x1c, 0x00, 0x04, 0x7c, 0x6f, 0x6f, 0xc7, 0x90, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x26, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x77, 0x6b, 0xfa, 0x47,
    0x9b, 0x42, 0x4c, 0xa4, 0xb3, 0x1b, 0xe7, 0x46, 0x44, 0x8b, 0x62, 0x69, 0xee, 0xbf, 0xd0, 0x84,
    0x7a, 0xc5, 0x84, 0x5e, 0x17, 0xed, 0xf7, 0x6d, 0xe9, 0x1e, 0x54, 0x66, 0x65, 0xd8, 0x6c, 0x83,
    0xef, 0x33, 0x72, 0xa1, 0x38, 0xdc, 0xb2, 0xe0, 0x93, 0xc3, 0x84, 0x10, 0x2f, 0x60, 0x41, 0x51,
    0x5e, 0x2c, 0xa6, 0x6a, 0x38, 0xd5, 0x17, 0xa9, 0x85, 0xe9, 0x13, 0xf6, 0x30, 0x0b, 0x8c, 0x8b,
    0xb4, 0xe2, 0x34, 0xb6, 0x54, 0x76, 0x81, 0xba, 0x7a, 0x1d, 0xd0, 0xe5, 0x8c, 0x86, 0x8d, 0xba,
    0xd2, 0x81, 0x16, 0x82, 0x9c, 0xeb, 0x9f, 0x88, 0xf5, 0x6a, 0x76, 0x7c, 0x7f, 0xeb, 0x39, 0xac,
    0xaf, 0xd3, 0x74, 0x8e, 0xc8, 0xaf, 0xcc, 0xaa, 0x4f, 0x6c, 0x41, 0xdc, 0xad, 0xb7, 0xbd, 0x1b,
    0x17, 0x8c, 0x34, 0x34, 0x53, 0xad, 0xbd, 0x8f, 0x97, 0x0b, 0xf9, 0x2a, 0xb6, 0x19, 0xb4, 0xda,
    0x98, 0xce, 0xee, 0xa2, 0x89, 0xaa, 0x21, 0xd6, 0x71, 0xcc, 0xad, 0x42, 0xf5, 0x3b, 0x91, 0xef,
    0x17, 0x06, 0x20, 0x01, 0x09, 0x70, 0x00, 0x07, 0x0b, 0x01, 0x00, 0x01, 0x24, 0x06, 0xf1, 0x07,
    0x01, 0x0a, 0x53, 0x07, 0xb8, 0x49, 0xa4, 0x1c, 0xe6, 0x75, 0xb3, 0x3d, 0x0c, 0x62, 0x0a, 0x01,
    0xe9, 0x5a, 0xd4, 0xea, 0x00, 0x00,
};

const unsigned char kSevenZipSingleEmptyHeaderEncrypted[] = {
    0x37, 0x7a, 0xbc, 0xaf, 0x27, 0x1c, 0x00, 0x04, 0xbb, 0x03, 0x74, 0x0b, 0x40, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x26, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x97, 0x59, 0xf1, 0xd8,
    0x5b, 0xd9, 0x78, 0x78, 0xc8, 0x62, 0x46, 0x83, 0x77, 0xb5, 0x00, 0x3e, 0x9f, 0x2d, 0xfb, 0xf4,
    0x03, 0x79, 0xfa, 0xc6, 0xa6, 0xf4, 0x0b, 0x7e, 0x9a, 0xfa, 0xa1, 0x4b, 0xac, 0x92, 0x13, 0x66,
    0xec, 0x7d, 0x10, 0xee, 0x0a, 0xdf, 0x7e, 0x72, 0x28, 0x11, 0x4e, 0x1f, 0xe7, 0xe2, 0xe9, 0x63,
    0xa9, 0x94, 0x7f, 0x6c, 0xc5, 0x73, 0xe1, 0x0b, 0xf8, 0x78, 0x61, 0xe0, 0x0f, 0x58, 0xa9, 0x4a,
    0x17, 0x06, 0x00, 0x01, 0x09, 0x40, 0x00, 0x07, 0x0b, 0x01, 0x00, 0x01, 0x24, 0x06, 0xf1, 0x07,
    0x01, 0x0a, 0x53, 0x07, 0xc8, 0x14, 0xac, 0x6e, 0x4c, 0xea, 0xe7, 0x92, 0x0c, 0x3a, 0x0a, 0x01,
    0x8a, 0x2e, 0x1c, 0xab, 0x00, 0x00,
};

std::vector<uint8_t> toVector(const unsigned char* data, size_t length) {
    return std::vector<uint8_t>(data, data + length);
}

std::string extractText(const std::vector<uint8_t>& archive, const std::string& name,
                        const std::string& passphrase, ArchiveOpenStatus* status) {
    const auto scan = archiveScanEntries(sourceOver(archive), passphrase);
    for (const auto& e : scan.entries) {
        if (e.path == name) {
            const auto r = archiveExtractEntry(sourceOver(archive), e.index, passphrase);
            *status = r.status;
            return std::string(r.data.begin(), r.data.end());
        }
    }
    *status = scan.status;
    return {};
}

}  // namespace

int main() {
    // --- Plain ZIP: metadata-only listing, then targeted extraction of
    // one entry out of several. ---
    {
        const auto zipBytes = buildZip({
            {"hello.txt", "hello world"},
            {"nested/data.bin", std::string(5000, 'x')},
        });
        const auto source = sourceOver(zipBytes);

        const auto indexResult = archiveScanEntries(source);
        assert(indexResult.status == ArchiveOpenStatus::Ok);
        assert(indexResult.entries.size() == 3);  // docs/ + hello.txt + nested/data.bin

        bool sawDir = false, sawHello = false, sawNested = false;
        int32_t helloIndex = -1, nestedIndex = -1;
        for (const auto& e : indexResult.entries) {
            if (e.path == "docs/") {
                sawDir = true;
                assert(e.isDirectory);
            } else if (e.path == "hello.txt") {
                sawHello = true;
                helloIndex = e.index;
                assert(e.uncompressedSize == 11);
                assert(!e.isDirectory);
                assert(!e.isEncrypted);
            } else if (e.path == "nested/data.bin") {
                sawNested = true;
                nestedIndex = e.index;
                assert(e.uncompressedSize == 5000);
            }
        }
        assert(sawDir && sawHello && sawNested);

        const auto extractedNested = archiveExtractEntry(source, nestedIndex);
        assert(extractedNested.status == ArchiveOpenStatus::Ok);
        assert(extractedNested.data.size() == 5000);
        assert(extractedNested.data.front() == 'x' && extractedNested.data.back() == 'x');

        const auto extractedHello = archiveExtractEntry(source, helloIndex);
        assert(extractedHello.status == ArchiveOpenStatus::Ok);
        assert(std::string(extractedHello.data.begin(), extractedHello.data.end()) == "hello world");

        std::vector<uint8_t> streamedNested;
        const auto streamedResult = archiveExtractEntryToSink(
            source,
            nestedIndex,
            "",
            [&streamedNested](const uint8_t* data, size_t length) {
                streamedNested.insert(streamedNested.end(), data, data + length);
                return true;
            });
        assert(streamedResult.status == ArchiveOpenStatus::Ok);
        assert(streamedResult.data.empty());
        assert(streamedNested == extractedNested.data);

        printf("zip index+extract: ok\n");
    }

    // --- AES-256 encrypted ZIP: file names and central directory headers
    // remain readable without a passphrase, matching 7-Zip (with plaintext
    // headers) and standard ZIP utility behavior. The passphrase is required
    // and verified when entries are extracted or when scan explicitly tests
    // a passphrase. ---
    {
        const auto zipBytes = buildZip({{"secret.txt", "top secret payload"}},
                                       "correct horse battery staple",
                                       /*includeDir=*/false);
        const auto source = sourceOver(zipBytes);

        // Without a password, scan succeeds and lists entries marked as encrypted.
        const auto noPassScan = archiveScanEntries(source);
        assert(noPassScan.status == ArchiveOpenStatus::Ok);
        assert(noPassScan.entries.size() == 1);
        assert(noPassScan.entries[0].path == "secret.txt");
        assert(noPassScan.entries[0].isEncrypted);

        // With wrong passphrase, scan probe reports wrong passphrase.
        const auto wrongPassScan = archiveScanEntries(source, "wrong password");
        assert(wrongPassScan.status == ArchiveOpenStatus::WrongPassphrase);

        // With correct passphrase, scan succeeds.
        const auto indexResult = archiveScanEntries(source, "correct horse battery staple");
        assert(indexResult.status == ArchiveOpenStatus::Ok);
        int32_t secretIndex = -1;
        for (const auto& e : indexResult.entries) {
            if (e.path == "secret.txt") {
                secretIndex = e.index;
                assert(e.isEncrypted);
            }
        }
        assert(secretIndex >= 0);

        // Extracting without passphrase returns PassphraseRequired.
        const auto noPass = archiveExtractEntry(source, secretIndex);
        assert(noPass.status == ArchiveOpenStatus::PassphraseRequired);

        // Extracting with wrong passphrase returns WrongPassphrase.
        const auto wrongPass = archiveExtractEntry(source, secretIndex, "wrong password");
        assert(wrongPass.status == ArchiveOpenStatus::WrongPassphrase);

        // Extracting with correct passphrase succeeds and recovers data.
        const auto rightPass = archiveExtractEntry(source, secretIndex, "correct horse battery staple");
        assert(rightPass.status == ArchiveOpenStatus::Ok);
        assert(std::string(rightPass.data.begin(), rightPass.data.end()) == "top secret payload");

        printf("zip aes256 passphrase handling: ok\n");
    }

    // --- TAR+gzip: different format/filter combination, and confirms
    // that skipping earlier entries doesn't disturb extraction of a
    // later one. ---
    {
        const auto tarGzBytes = buildTarGz({
            {"a.txt", "first"},
            {"b.txt", "second file, a bit longer"},
            {"c.txt", "third"},
        });
        const auto source = sourceOver(tarGzBytes);

        const auto indexResult = archiveScanEntries(source);
        assert(indexResult.status == ArchiveOpenStatus::Ok);
        assert(indexResult.entries.size() == 3);
        assert(!indexResult.isSolid);  // tar+gzip isn't a solid-capable format family

        const auto middle = archiveExtractEntry(source, indexResult.entries[1].index);
        assert(middle.status == ArchiveOpenStatus::Ok);
        assert(std::string(middle.data.begin(), middle.data.end()) == "second file, a bit longer");

        const auto last = archiveExtractEntry(source, indexResult.entries[2].index);
        assert(last.status == ArchiveOpenStatus::Ok);
        assert(std::string(last.data.begin(), last.data.end()) == "third");

        printf("tar.gz index+extract: ok\n");
    }

    // --- 7-Zip creation through the engine: a plain archive must stay
    // plain, and one created with a passphrase must really be encrypted.
    // (Stock libarchive accepts a passphrase for 7-Zip and then silently
    // writes an unprotected archive; libarchive-7zip-encryption.patch fixes
    // that, and this fails if the patch is ever missing.) ---
    {
        const std::vector<std::pair<std::string, std::string>> files = {
            {"docs/a.txt", std::string(70000, 'A')},
            {"b.txt", "short secret"},
        };

        const auto plain = buildSevenZipViaEngine(files);
        const auto plainScan = archiveScanEntries(sourceOver(plain));
        assert(plainScan.status == ArchiveOpenStatus::Ok);
        assert(plainScan.entries.size() == 2);
        for (const auto& e : plainScan.entries) assert(!e.isEncrypted);

        const auto locked = buildSevenZipViaEngine(files, "hunter2");
        // Without a password the 7-Zip entry list is still readable (names are
        // not encrypted) but every entry must be flagged as protected, and
        // reading the data must ask for the password.
        const auto lockedScan = archiveScanEntries(sourceOver(locked));
        assert(lockedScan.status == ArchiveOpenStatus::Ok);
        assert(lockedScan.entries.size() == files.size());
        for (const auto& e : lockedScan.entries) assert(e.isEncrypted);
        const auto noPass = archiveExtractEntry(sourceOver(locked), lockedScan.entries[0].index, "");
        assert(noPass.status == ArchiveOpenStatus::PassphraseRequired);

        const auto wrongPassScan = archiveScanEntries(sourceOver(locked), "wrong password");
        assert(wrongPassScan.status == ArchiveOpenStatus::WrongPassphrase);

        const auto unlockedScan = archiveScanEntries(sourceOver(locked), "hunter2");
        assert(unlockedScan.status == ArchiveOpenStatus::Ok);
        assert(unlockedScan.entries.size() == files.size());
        int32_t firstFileIndex = -1;
        for (const auto& entry : unlockedScan.entries) {
            assert(entry.isEncrypted);
            if (entry.path == "docs/a.txt") firstFileIndex = entry.index;
        }
        assert(firstFileIndex >= 0);

        const auto extracted = archiveExtractEntry(sourceOver(locked), firstFileIndex, "hunter2");
        assert(extracted.status == ArchiveOpenStatus::Ok);
        assert(std::string(extracted.data.begin(), extracted.data.end()) == files[0].second);

        // The archive ends exactly where its start header says: no zero
        // padding after the header (7-Zip warns about trailing data).
        for (const auto* archiveBytes : {&plain, &locked}) {
            const auto& b = *archiveBytes;
            assert(b.size() > 32 && std::memcmp(b.data(), "7z\xBC\xAF\x27\x1C", 6) == 0);
            uint64_t headerOffset = 0, headerSize = 0;
            for (int i = 7; i >= 0; --i) {
                headerOffset = (headerOffset << 8) | b[12 + i];
                headerSize = (headerSize << 8) | b[20 + i];
            }
            assert(32 + headerOffset + headerSize == b.size());
        }
        printf("7z create (plain + password): ok\n");
    }

    // --- 7-Zip with encrypted file names ("-mhe=on"). The header is then an
    // encrypted folder of its own: not even the names may be listed without the
    // password, and a wrong password must read as such, not as a damaged file. ---
    {
        const std::vector<std::pair<std::string, std::string>> files = {
            {"zqx-secret-dir/zqx-plan.txt", std::string(70000, 'P')},
            {"zqx-notes.txt", "short secret"},
        };
        auto endsAtStartHeader = [](const std::vector<uint8_t>& b) {
            assert(b.size() > 32 && std::memcmp(b.data(), "7z\xBC\xAF\x27\x1C", 6) == 0);
            uint64_t headerOffset = 0, headerSize = 0;
            for (int i = 7; i >= 0; --i) {
                headerOffset = (headerOffset << 8) | b[12 + i];
                headerSize = (headerSize << 8) | b[20 + i];
            }
            return 32 + headerOffset + headerSize == b.size();
        };

        const auto he = buildSevenZipViaEngine(files, "hunter2", /*encryptFilenames=*/true);
        assert(endsAtStartHeader(he));

        // Nothing is listed without a password...
        const auto noPass = archiveScanEntries(sourceOver(he));
        assert(noPass.status == ArchiveOpenStatus::PassphraseRequired);
        assert(noPass.entries.empty());
        // ...a wrong one is reported as wrong...
        const auto wrong = archiveScanEntries(sourceOver(he), "wrong password");
        assert(wrong.status == ArchiveOpenStatus::WrongPassphrase);
        assert(wrong.entries.empty());
        // ...and the right one lists the names and gives back the data.
        const auto unlocked = archiveScanEntries(sourceOver(he), "hunter2");
        assert(unlocked.status == ArchiveOpenStatus::Ok);
        int32_t planIndex = -1, notesIndex = -1;
        for (const auto& e : unlocked.entries) {
            if (e.path == "zqx-secret-dir/zqx-plan.txt") planIndex = e.index;
            if (e.path == "zqx-notes.txt") notesIndex = e.index;
        }
        assert(planIndex >= 0 && notesIndex >= 0);
        ArchiveOpenStatus st = ArchiveOpenStatus::IoError;
        assert(extractText(he, "zqx-secret-dir/zqx-plan.txt", "hunter2", &st) == files[0].second &&
               st == ArchiveOpenStatus::Ok);
        assert(extractText(he, "zqx-notes.txt", "hunter2", &st) == files[1].second &&
               st == ArchiveOpenStatus::Ok);
        // A wrong password never yields data either.
        assert(archiveExtractEntry(sourceOver(he), planIndex, "wrong password").status !=
               ArchiveOpenStatus::Ok);

        // Without the option the same call keeps the names readable (unchanged).
        const auto namesVisible = buildSevenZipViaEngine(files, "hunter2", /*encryptFilenames=*/false);
        assert(archiveScanEntries(sourceOver(namesVisible)).status == ArchiveOpenStatus::Ok);

        // One entry is the case where 7-Zip normally skips encoding the header
        // altogether; an encrypted header must be encoded regardless.
        const auto single = buildSevenZipViaEngine({{"zqx-only.txt", "just one"}}, "hunter2", true);
        assert(endsAtStartHeader(single));
        assert(archiveScanEntries(sourceOver(single)).status == ArchiveOpenStatus::PassphraseRequired);
        assert(archiveScanEntries(sourceOver(single), "nope").status == ArchiveOpenStatus::WrongPassphrase);
        assert(extractText(single, "zqx-only.txt", "hunter2", &st) == "just one" &&
               st == ArchiveOpenStatus::Ok);

        // Only directories: there is no data stream, but the header still is
        // encrypted.
        {
            std::vector<uint8_t> out;
            ArchiveSink sink;
            sink.write = [&out](const uint8_t* data, size_t length) -> int64_t {
                out.insert(out.end(), data, data + length);
                return static_cast<int64_t>(length);
            };
            std::vector<ArchiveSourceEntry> dirs(2);
            dirs[0].pathInArchive = "zqx-dir/";
            dirs[0].isDirectory = true;
            dirs[1].pathInArchive = "zqx-dir/zqx-sub/";
            dirs[1].isDirectory = true;
            const auto r = archiveCreate(sink, ArchiveFormat::SevenZip, dirs, "hunter2", true);
            assert(r.status == ArchiveOpenStatus::Ok);
            assert(endsAtStartHeader(out));
            assert(archiveScanEntries(sourceOver(out)).status == ArchiveOpenStatus::PassphraseRequired);
            const auto ok = archiveScanEntries(sourceOver(out), "hunter2");
            assert(ok.status == ArchiveOpenStatus::Ok && ok.entries.size() == 2);
        }

        // A request that can't be honoured fails; it is never downgraded to an
        // archive whose names are readable.
        {
            std::vector<uint8_t> out;
            ArchiveSink sink;
            sink.write = [&out](const uint8_t* data, size_t length) -> int64_t {
                out.insert(out.end(), data, data + length);
                return static_cast<int64_t>(length);
            };
            std::vector<ArchiveSourceEntry> one(1);
            one[0].pathInArchive = "x.txt";
            const std::string body = "x";
            size_t off = 0;
            one[0].uncompressedSize = body.size();
            one[0].readData = [&](uint8_t* dest, size_t length) -> int64_t {
                const size_t n = std::min(length, body.size() - off);
                std::memcpy(dest, body.data() + off, n);
                off += n;
                return static_cast<int64_t>(n);
            };
            const auto noPassphrase = archiveCreate(sink, ArchiveFormat::SevenZip, one, "", true);
            assert(noPassphrase.status != ArchiveOpenStatus::Ok);
            assert(out.empty());
            const auto notSevenZip = archiveCreate(sink, ArchiveFormat::Zip, one, "hunter2", true);
            assert(notSevenZip.status != ArchiveOpenStatus::Ok);
            assert(out.empty());
        }
        printf("7z create (encrypted file names): ok\n");
    }

    // --- Reading password-protected 7-Zip archives made by the real 7-Zip. ---
    {
        const std::string a = "hello from a\n", b = "bravo\n", c = "charlie\n";
        auto repeat = [](const std::string& s, int n) { std::string r; for (int i = 0; i < n; ++i) r += s; return r; };
        ArchiveOpenStatus st = ArchiveOpenStatus::IoError;

        // Encrypted header: nothing is listed without the password, a wrong one
        // is reported as such (not as a damaged archive), the right one works.
        const auto hdr = toVector(kSevenZipHeaderEncrypted, sizeof(kSevenZipHeaderEncrypted));
        assert(archiveScanEntries(sourceOver(hdr)).status == ArchiveOpenStatus::PassphraseRequired);
        assert(archiveScanEntries(sourceOver(hdr), "wrong").status == ArchiveOpenStatus::WrongPassphrase);
        assert(extractText(hdr, "b.txt", "hunter2", &st) == repeat(b, 30) && st == ArchiveOpenStatus::Ok);

        // AES + LZMA + BCJ is a three-coder chain.
        const auto bcj = toVector(kSevenZipAesBcj, sizeof(kSevenZipAesBcj));
        assert(extractText(bcj, "a.txt", "hunter2", &st) == repeat(a, 20) && st == ArchiveOpenStatus::Ok);
        extractText(bcj, "a.txt", "wrong", &st);
        assert(st == ArchiveOpenStatus::WrongPassphrase);

        // One AES folder per file: every folder must get the passphrase, and
        // the (expensive) key derivation is shared between them.
        const auto ns = toVector(kSevenZipNonSolid, sizeof(kSevenZipNonSolid));
        assert(archiveScanEntries(sourceOver(ns), "hunter2").entries.size() == 3);
        assert(extractText(ns, "a.txt", "hunter2", &st) == repeat(a, 20) && st == ArchiveOpenStatus::Ok);
        assert(extractText(ns, "b.txt", "hunter2", &st) == repeat(b, 30) && st == ArchiveOpenStatus::Ok);
        assert(extractText(ns, "c.txt", "hunter2", &st) == repeat(c, 25) && st == ArchiveOpenStatus::Ok);
        extractText(ns, "c.txt", "wrong", &st);
        assert(st == ArchiveOpenStatus::WrongPassphrase);
        printf("7z read (encrypted header, AES+BCJ, non-solid): ok\n");
    }

    // --- A single-entry 7-Zip archive with encrypted file names ("-mhe=on") made
    // by the real 7-Zip. Such a small header is not worth compressing, so 7-Zip
    // stores it as a lone AES coder; as soon as there are two entries it is
    // AES + LZMA (covered above). The reader must hand the decrypted bytes on
    // as the header itself instead of rejecting the one-coder folder as an
    // "unsupported AES folder layout". ---
    {
        const std::string a = "hello from a\n";
        auto repeat = [](const std::string& s, int n) { std::string r; for (int i = 0; i < n; ++i) r += s; return r; };
        ArchiveOpenStatus st = ArchiveOpenStatus::IoError;

        // Header = AES only, content = AES + LZMA2.
        const auto one = toVector(kSevenZipSingleHeaderEncrypted, sizeof(kSevenZipSingleHeaderEncrypted));
        assert(archiveScanEntries(sourceOver(one)).status == ArchiveOpenStatus::PassphraseRequired);
        const auto wrong = archiveScanEntries(sourceOver(one), "wrong");
        assert(wrong.status == ArchiveOpenStatus::WrongPassphrase);
        assert(wrong.entries.empty());
        const auto listed = archiveScanEntries(sourceOver(one), "hunter2");
        assert(listed.status == ArchiveOpenStatus::Ok);
        assert(listed.entries.size() == 1 && listed.entries[0].path == "a.txt");
        assert(listed.entries[0].uncompressedSize == repeat(a, 20).size());
        assert(extractText(one, "a.txt", "hunter2", &st) == repeat(a, 20) && st == ArchiveOpenStatus::Ok);
        extractText(one, "a.txt", "wrong", &st);
        assert(st == ArchiveOpenStatus::WrongPassphrase);

        // Header = AES only and nothing else: the entry is an empty file.
        const auto empty = toVector(kSevenZipSingleEmptyHeaderEncrypted,
                                    sizeof(kSevenZipSingleEmptyHeaderEncrypted));
        assert(archiveScanEntries(sourceOver(empty)).status == ArchiveOpenStatus::PassphraseRequired);
        assert(archiveScanEntries(sourceOver(empty), "wrong").status == ArchiveOpenStatus::WrongPassphrase);
        const auto emptyListed = archiveScanEntries(sourceOver(empty), "hunter2");
        assert(emptyListed.status == ArchiveOpenStatus::Ok);
        assert(emptyListed.entries.size() == 1 && emptyListed.entries[0].path == "empty.txt");
        assert(emptyListed.entries[0].uncompressedSize == 0);
        assert(extractText(empty, "empty.txt", "hunter2", &st).empty() && st == ArchiveOpenStatus::Ok);

        // A truncated copy must fail cleanly, not be read as a valid archive.
        for (size_t cut : {size_t(31), size_t(100), one.size() - 1}) {
            std::vector<uint8_t> broken(one.begin(), one.begin() + cut);
            assert(archiveScanEntries(sourceOver(broken), "hunter2").status != ArchiveOpenStatus::Ok);
        }
        printf("7z read (single entry, AES-only encrypted header): ok\n");
    }

    // --- Every format the app can create must also be openable: create with
    // archiveCreate(), then list and extract with the same engine. Covers the
    // formats the browser must open from a tap (.tar.zst, .tar.lzma, .iso,
    // .cpio) next to the ones that already worked. ---
    {
        std::string payload;
        for (int i = 0; i < 2000; ++i) payload += "round trip line " + std::to_string(i) + "\n";
        const struct {
            ArchiveFormat format;
            const char* name;
        } formats[] = {
            {ArchiveFormat::TarGz, "tar.gz"},   {ArchiveFormat::TarXz, "tar.xz"},
            {ArchiveFormat::TarZstd, "tar.zst"}, {ArchiveFormat::TarLzma, "tar.lzma"},
            {ArchiveFormat::Iso, "iso"},        {ArchiveFormat::Cpio, "cpio"},
        };
        for (const auto& f : formats) {
            const auto bytes = buildViaEngine(f.format, {{"docs/a.txt", payload}});
            const auto source = sourceOver(bytes);
            const auto scan = archiveScanEntries(source);
            if (scan.status != ArchiveOpenStatus::Ok) {
                printf("round trip %s failed to scan: %s\n", f.name, scan.errorMessage.c_str());
            }
            assert(scan.status == ArchiveOpenStatus::Ok);
            int32_t fileIndex = -1;
            for (const auto& e : scan.entries) {
                if (e.path == "docs/a.txt") fileIndex = e.index;
            }
            assert(fileIndex >= 0);
            const auto extracted = archiveExtractEntry(source, fileIndex);
            assert(extracted.status == ArchiveOpenStatus::Ok);
            assert(std::string(extracted.data.begin(), extracted.data.end()) == payload);
        }
        printf("create -> open round trip (tar.gz/xz/zst/lzma, iso, cpio): ok\n");

        // Extract-all over an ISO: its root record "." must not reach makeDir
        // (a vault filesystem would be asked to create a folder named "."),
        // and the real content must still come out.
        const auto isoBytes = buildViaEngine(ArchiveFormat::Iso, {{"docs/a.txt", payload}});
        std::vector<std::string> madeDirs;
        std::string extractedAll;
        const auto all = archiveExtractAll(
            sourceOver(isoBytes), "", "",
            [&madeDirs](const std::string& dir) {
                madeDirs.push_back(dir);
                return true;
            },
            [&extractedAll](const std::string& path, uint64_t, const uint8_t* data, size_t length) {
                if (path == "docs/a.txt" && data) extractedAll.append(reinterpret_cast<const char*>(data), length);
                return true;
            });
        assert(all.status == ArchiveOpenStatus::Ok);
        assert(std::find(madeDirs.begin(), madeDirs.end(), ".") == madeDirs.end());
        assert(extractedAll == payload);
        printf("iso extract-all skips the root record: ok\n");
    }

    // --- Extract-all reports each entry's recorded modification time, so a destination can keep it instead of
    // stamping "now": files once complete (after the progress callback accepted them), folders last and deepest
    // first. Nothing is reported for a cancelled run. ---
    {
        const std::string aText = "alpha";
        const std::string bText = "bravo";
        std::vector<ArchiveSourceEntry> srcEntries(4);
        const struct {
            const char* path;
            bool dir;
            int64_t mtime;
        } layout[] = {
            {"docs", true, 1000000000},
            {"docs/sub", true, 1100000000},
            {"docs/a.txt", false, 1200000000},
            {"docs/sub/b.txt", false, 1300000000},
        };
        std::vector<size_t> offs(4, 0);
        for (size_t i = 0; i < 4; ++i) {
            srcEntries[i].pathInArchive = layout[i].path;
            srcEntries[i].isDirectory = layout[i].dir;
            srcEntries[i].modTimeEpochSeconds = layout[i].mtime;
            if (layout[i].dir) continue;
            const std::string& text = i == 2 ? aText : bText;
            srcEntries[i].uncompressedSize = text.size();
            srcEntries[i].readData = [&text, &offs, i](uint8_t* dest, size_t length) -> int64_t {
                const size_t n = std::min(length, text.size() - offs[i]);
                std::memcpy(dest, text.data() + offs[i], n);
                offs[i] += n;
                return static_cast<int64_t>(n);
            };
        }
        std::vector<uint8_t> tarBytes;
        ArchiveSink tarSink;
        tarSink.write = [&tarBytes](const uint8_t* data, size_t length) -> int64_t {
            tarBytes.insert(tarBytes.end(), data, data + length);
            return static_cast<int64_t>(length);
        };
        assert(archiveCreate(tarSink, ArchiveFormat::Tar, srcEntries).status == ArchiveOpenStatus::Ok);

        std::vector<std::string> events;
        std::vector<std::pair<std::string, int64_t>> timed;
        const auto run = [&](bool cancelAtFirstFile) {
            events.clear();
            timed.clear();
            return archiveExtractAll(
                sourceOver(tarBytes), "", "",
                [&events](const std::string& dir) {
                    events.push_back("dir " + dir);
                    return true;
                },
                [&events](const std::string& path, uint64_t offset, const uint8_t*, size_t length) {
                    if (offset == 0 && length == 0) events.push_back("open " + path);
                    return true;
                },
                [&events, cancelAtFirstFile](int32_t, const std::string& path) {
                    events.push_back("done " + path);
                    return !cancelAtFirstFile;
                },
                [&events, &timed](const std::string& path, int64_t mtime) {
                    events.push_back("time " + path);
                    timed.emplace_back(path, mtime);
                });
        };
        const auto indexOf = [&events](const std::string& e) {
            return std::find(events.begin(), events.end(), e) - events.begin();
        };

        assert(run(false).status == ArchiveOpenStatus::Ok);
        assert(timed.size() == 4);
        const auto timeOf = [&timed](const std::string& path) {
            for (const auto& t : timed) {
                if (t.first == path) return t.second;
            }
            return int64_t(-1);
        };
        assert(timeOf("docs") == 1000000000);
        assert(timeOf("docs/sub") == 1100000000);
        assert(timeOf("docs/a.txt") == 1200000000);
        assert(timeOf("docs/sub/b.txt") == 1300000000);
        // A file is timed only once it is complete.
        assert(indexOf("time docs/a.txt") > indexOf("done docs/a.txt"));
        assert(indexOf("time docs/sub/b.txt") > indexOf("done docs/sub/b.txt"));
        // Folders come after every file, the deeper one first.
        assert(indexOf("time docs/sub") > indexOf("time docs/sub/b.txt"));
        assert(indexOf("time docs/sub") < indexOf("time docs"));

        // Cancelled at the first finished file: no time is reported, for files or folders.
        run(true);
        assert(timed.empty());

        // The hook is optional: extraction without it behaves as before.
        const auto plain = archiveExtractAll(
            sourceOver(tarBytes), "", "", [](const std::string&) { return true; },
            [](const std::string&, uint64_t, const uint8_t*, size_t) { return true; });
        assert(plain.status == ArchiveOpenStatus::Ok);
        printf("extract-all reports entry modification times (files after completion, folders last): ok\n");
    }

    // --- zstd: libarchive pads the last 10 KiB block with zeros, even after a
    // compression filter. Its zstd reader can't skip that padding, so
    //  (a) archiveCreate() must not write it for compressed tars, and
    //  (b) archives that already carry it (made by older app versions) must
    //      still open, while genuinely corrupt trailing bytes still fail. ---
    {
        const std::vector<uint8_t> fresh = buildViaEngine(ArchiveFormat::TarZstd, {{"a.txt", "hello zstd"}});
        // Tiny input: the old writer always produced exactly one 10240-byte block.
        assert(fresh.size() < 10240);

        std::vector<uint8_t> padded = fresh;
        padded.resize(10240, 0);
        const auto paddedScan = archiveScanEntries(sourceOver(padded));
        assert(paddedScan.status == ArchiveOpenStatus::Ok);
        assert(paddedScan.entries.size() == 1);
        const auto paddedFile = archiveExtractEntry(sourceOver(padded), paddedScan.entries[0].index);
        assert(paddedFile.status == ArchiveOpenStatus::Ok);
        assert(std::string(paddedFile.data.begin(), paddedFile.data.end()) == "hello zstd");

        // Several blocks (incompressible data) plus padding: the frame walk must
        // find the true end across block headers, not just in the one-block case.
        std::string noise(1500000, '\0');
        uint32_t x = 12345;
        for (auto& ch : noise) {
            x = x * 1664525u + 1013904223u;
            ch = static_cast<char>(x >> 24);
        }
        std::vector<uint8_t> big = buildViaEngine(ArchiveFormat::TarZstd, {{"big.bin", noise}});
        big.resize((big.size() / 10240 + 1) * 10240, 0);
        const auto bigSource = sourceOver(big);
        const auto bigScan = archiveScanEntries(bigSource);
        assert(bigScan.status == ArchiveOpenStatus::Ok);
        const auto bigFile = archiveExtractEntry(bigSource, bigScan.entries[0].index);
        assert(bigFile.status == ArchiveOpenStatus::Ok);
        assert(std::string(bigFile.data.begin(), bigFile.data.end()) == noise);

        // A non-zero byte in the "padding" is damage, not padding.
        std::vector<uint8_t> damaged = padded;
        damaged[damaged.size() - 100] = 1;
        assert(archiveScanEntries(sourceOver(damaged)).status != ArchiveOpenStatus::Ok);

        printf("tar.zst: unpadded writer, padded files still open, damage still rejected: ok\n");
    }

    // --- Out-of-range index: should fail cleanly, not crash or return
    // another entry's data. ---
    {
        const auto zipBytes = buildZip({{"only.txt", "x"}});
        const auto source = sourceOver(zipBytes);
        const auto result = archiveExtractEntry(source, 999);
        assert(result.status != ArchiveOpenStatus::Ok);
        assert(result.data.empty());
        printf("out-of-range index: ok\n");
    }

    // --- Bulk extraction pieces: decoded data is gathered into large writes instead of one write per decoder
    // return, and the destination sees the bytes in order with contiguous offsets. ---
    {
        std::string big;
        big.reserve(3 * 1024 * 1024 + 5);
        uint32_t seed = 12345;
        for (size_t i = 0; i < 3 * 1024 * 1024 + 5; ++i) {
            seed = seed * 1664525u + 1013904223u;
            big.push_back(static_cast<char>(seed >> 24));
        }
        // buildZip()'s in-memory buffer is 1 MiB, too small for this payload: go through the engine's own writer.
        const auto zipBytes = buildViaEngine(ArchiveFormat::Zip, {{"big.bin", big}, {"empty.txt", ""}});

        const auto run = [&](size_t bufferBytes, std::vector<size_t>& sizes, std::string& out, bool& sawEmptyCreate) {
            ArchiveExtractOptions options;
            options.writeBufferBytes = bufferBytes;
            uint64_t expectedOffset = 0;
            const auto r = archiveExtractAll(
                sourceOver(zipBytes), "", "", [](const std::string&) { return true; },
                [&](const std::string& path, uint64_t offset, const uint8_t* data, size_t length) {
                    if (path == "empty.txt") sawEmptyCreate = true;
                    if (path != "big.bin" || !data) return true;
                    assert(offset == expectedOffset);
                    expectedOffset += length;
                    sizes.push_back(length);
                    out.append(reinterpret_cast<const char*>(data), length);
                    return true;
                },
                nullptr, nullptr, &options);
            assert(r.status == ArchiveOpenStatus::Ok);
            assert(r.extractedCount == 2);
        };

        std::vector<size_t> sizes;
        std::string out;
        bool sawEmptyCreate = false;
        run(0, sizes, out, sawEmptyCreate);
        assert(out == big);
        assert(sawEmptyCreate);
        // 3 MiB + 5 bytes at the 1 MiB default: three full pieces, then the remainder.
        assert(sizes.size() == 4);
        assert(sizes[0] == 1024 * 1024 && sizes[1] == 1024 * 1024 && sizes[2] == 1024 * 1024 && sizes[3] == 5);

        sizes.clear();
        out.clear();
        run(64 * 1024, sizes, out, sawEmptyCreate);
        assert(out == big);
        for (size_t i = 0; i + 1 < sizes.size(); ++i) assert(sizes[i] == 64 * 1024);
        assert(sizes.back() <= 64 * 1024);
        printf("extract-all: writes are coalesced to the buffer size, in order: ok\n");
    }

    // --- Extract a selection by entry index: only those entries, each under the destination the caller chose, in
    // one pass; the run stops after the last one instead of decoding the rest. ---
    {
        const auto zipBytes = buildZip({{"a.txt", "alpha"}, {"b.txt", "bravo"}, {"c.txt", "charlie"}, {"d.txt", "delta"}},
                                       "", /*includeDir=*/true);
        const auto scan = archiveScanEntries(sourceOver(zipBytes));
        assert(scan.status == ArchiveOpenStatus::Ok);
        const auto indexOf = [&](const std::string& path) {
            for (const auto& e : scan.entries) {
                // A folder is listed as "docs/".
                const std::string listed = e.isDirectory && !e.path.empty() && e.path.back() == '/'
                                               ? e.path.substr(0, e.path.size() - 1)
                                               : e.path;
                if (listed == path) return e.index;
            }
            assert(false && "entry not found");
            return int32_t{-1};
        };

        std::vector<std::pair<std::string, std::string>> written;
        std::vector<std::string> dirs;
        std::vector<std::string> mtimes;
        int progressCalls = 0;
        const auto extract = [&](const std::vector<int32_t>& indices, const std::vector<std::string>& dests,
                                 const std::function<bool(size_t)>& spaceProbe = nullptr) {
            written.clear();
            dirs.clear();
            ArchiveExtractOptions options;
            options.selectedIndices = indices;
            options.selectedDestPaths = dests;
            options.writeFailedForSpace = spaceProbe;
            return archiveExtractAll(
                sourceOver(zipBytes), "", "ignored-when-selecting",
                [&dirs](const std::string& d) {
                    dirs.push_back(d);
                    return true;
                },
                [&written](const std::string& path, uint64_t, const uint8_t* data, size_t length) {
                    if (data) {
                        if (written.empty() || written.back().first != path) written.emplace_back(path, "");
                        written.back().second.append(reinterpret_cast<const char*>(data), length);
                    }
                    return true;
                },
                [&progressCalls](int32_t, const std::string&) {
                    ++progressCalls;
                    return true;
                },
                nullptr, &options);
        };

        // Two files out of order in the archive's own order, remapped into folders the archive does not have.
        auto r = extract({indexOf("d.txt"), indexOf("b.txt")}, {"out/sub/D.txt", "out/B.txt"});
        assert(r.status == ArchiveOpenStatus::Ok);
        assert(r.extractedCount == 2);
        assert(written.size() == 2);
        // Written in archive order (b before d), each to its own destination.
        assert(written[0].first == "out/B.txt" && written[0].second == "bravo");
        assert(written[1].first == "out/sub/D.txt" && written[1].second == "delta");
        printf("extract-all: selection by index, remapped destinations: ok\n");

        // A folder in the selection is created (not its contents), and counted as a created folder, not a file.
        r = extract({indexOf("docs"), indexOf("a.txt")}, {"renamed-docs", "renamed-docs/a.txt"});
        assert(r.status == ArchiveOpenStatus::Ok);
        assert(r.extractedCount == 1);
        assert(std::find(dirs.begin(), dirs.end(), "renamed-docs") != dirs.end());
        assert(written.size() == 1 && written[0].first == "renamed-docs/a.txt" && written[0].second == "alpha");
        printf("extract-all: selected folder is created, contents are not implied: ok\n");

        // A repeated index is one entry (its first destination), and still ends the run after it.
        progressCalls = 0;
        r = extract({indexOf("c.txt"), indexOf("c.txt")}, {"first.txt", "second.txt"});
        assert(r.status == ArchiveOpenStatus::Ok);
        assert(r.extractedCount == 1 && progressCalls == 1);
        assert(written.size() == 1 && written[0].first == "first.txt" && written[0].second == "charlie");
        printf("extract-all: repeated index extracts once: ok\n");

        // A destination that climbs out of the target (or names a drive/stream) is dropped, the others still go.
        // A dropped ':' name is also reported, so the run does not look clean.
        r = extract({indexOf("a.txt"), indexOf("b.txt"), indexOf("c.txt"), indexOf("d.txt")},
                    {"../evil.txt", "ok/b.txt", "C:/x.txt", "a/../../d.txt"});
        assert(r.status == ArchiveOpenStatus::IoError);
        assert(r.errorMessage.find("1 item(s) with ':'") != std::string::npos);
        assert(r.extractedCount == 1);
        assert(written.size() == 1 && written[0].first == "ok/b.txt");
        printf("extract-all: traversal in a caller destination is rejected: ok\n");

        // Index and destination lists of different length are an error, never "extract everything".
        {
            ArchiveExtractOptions options;
            options.selectedIndices = {indexOf("a.txt")};
            int writes = 0;
            const auto bad = archiveExtractAll(
                sourceOver(zipBytes), "", "", [](const std::string&) { return true; },
                [&writes](const std::string&, uint64_t, const uint8_t*, size_t) {
                    ++writes;
                    return true;
                },
                nullptr, nullptr, &options);
            assert(bad.status == ArchiveOpenStatus::IoError);
            assert(bad.extractedCount == 0 && writes == 0);
        }
        printf("extract-all: unpaired selection is refused: ok\n");
    }

    // --- The selection run stops reading once the last selected entry is written. A tar is read front to back,
    // so the number of bytes the source was asked for is how far the run went (opening it also peeks at the end
    // of the file, which is why this counts bytes rather than the farthest offset). ---
    {
        std::string noise;
        uint32_t seed = 987;
        for (size_t i = 0; i < 2 * 1024 * 1024; ++i) {
            seed = seed * 1664525u + 1013904223u;
            noise.push_back(static_cast<char>(seed >> 24));
        }
        const auto tarBytes = buildViaEngine(ArchiveFormat::Tar, {{"first.txt", "one"}, {"second.txt", "two"}, {"big.bin", noise}});
        const auto scan = archiveScanEntries(sourceOver(tarBytes));
        assert(scan.status == ArchiveOpenStatus::Ok);
        int32_t firstIndex = -1;
        for (const auto& e : scan.entries) {
            if (e.path == "first.txt") firstIndex = e.index;
        }
        assert(firstIndex >= 0);

        uint64_t totalRead = 0;
        ArchiveStreamSource tracking = sourceOver(tarBytes);
        const auto innerRead = tracking.read;
        tracking.read = [&](uint64_t offset, uint8_t* dest, size_t length) -> int64_t {
            const int64_t n = innerRead(offset, dest, length);
            if (n > 0) totalRead += static_cast<uint64_t>(n);
            return n;
        };

        ArchiveExtractOptions options;
        options.selectedIndices = {firstIndex};
        options.selectedDestPaths = {"x/one.txt"};
        std::string got;
        const auto r = archiveExtractAll(
            tracking, "", "", [](const std::string&) { return true; },
            [&got](const std::string&, uint64_t, const uint8_t* data, size_t length) {
                if (data) got.append(reinterpret_cast<const char*>(data), length);
                return true;
            },
            nullptr, nullptr, &options);
        assert(r.status == ArchiveOpenStatus::Ok);
        assert(got == "one");
        assert(totalRead < tarBytes.size() / 2);
        printf("extract-all: selection stops before the rest of the archive is read: ok\n");
    }

    // --- A write that fails because the destination is full ends the run with NoSpace (the caller decides that
    // from its own free-space query); any other failed write stays an IoError. Either way nothing after the failed
    // file is attempted. ---
    {
        const auto zipBytes = buildZip({{"a.txt", "alpha"}, {"b.txt", "bravo"}, {"c.txt", "charlie"}}, "", false);
        const auto run = [&](bool full, bool withProbe, int& writes, size_t* probedLength) {
            ArchiveExtractOptions options;
            if (withProbe) {
                options.writeFailedForSpace = [&](size_t length) {
                    if (probedLength) *probedLength = length;
                    return full;
                };
            }
            writes = 0;
            return archiveExtractAll(
                sourceOver(zipBytes), "", "", [](const std::string&) { return true; },
                [&writes](const std::string& path, uint64_t, const uint8_t* data, size_t) {
                    if (!data) return true;
                    ++writes;
                    return path != "b.txt";  // the second file does not fit
                },
                nullptr, nullptr, &options);
        };
        int writes = 0;
        size_t probed = 0;
        auto r = run(true, true, writes, &probed);
        assert(r.status == ArchiveOpenStatus::NoSpace);
        assert(static_cast<int>(r.status) == 5);
        assert(r.extractedCount == 1);   // a.txt only
        assert(writes == 2);             // a.txt, then the failing b.txt; c.txt was never tried
        assert(probed == 5);             // the probe is told the size of the piece that did not fit
        assert(!r.errorMessage.empty());

        r = run(false, true, writes, nullptr);  // probe says "not a space problem"
        assert(r.status == ArchiveOpenStatus::IoError);
        assert(writes == 2);

        r = run(true, false, writes, nullptr);  // no probe at all
        assert(r.status == ArchiveOpenStatus::IoError);
        assert(writes == 2);
        printf("extract-all: out-of-space write ends the run as NoSpace, other failures stay IoError: ok\n");
    }

    printf("archive_engine_test: all assertions passed\n");
    return 0;
}
