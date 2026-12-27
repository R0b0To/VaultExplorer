// Host test: archiveExtractAll -> ArchiveVaultSink -> real gocryptfs / Cryptomator / CryFS vaults on disk.
#include "../archive_engine.h"
#include "../archive_vault_sink.h"
#include "../../foldervault/fv_storage.h"

#include <archive.h>
#include <archive_entry.h>

#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include <sys/stat.h>
#include <unistd.h>

namespace {

int checks = 0, failures = 0;
#define CHECK(x) do { ++checks; if (!(x)) { ++failures; std::printf("FAIL %s:%d  %s\n", __FILE__, __LINE__, #x); } } while (0)

using Data = std::vector<uint8_t>;

Data pattern(size_t n, uint32_t seed) {
    Data d(n);
    uint32_t x = seed * 2654435761u + 1;
    for (auto& b : d) { x ^= x << 13; x ^= x >> 17; x ^= x << 5; b = static_cast<uint8_t>(x); }
    return d;
}

struct Item {
    std::string path;
    Data data;
    bool dir = false;
    time_t mtime = 1600000000;
};

Data makeZip(const std::vector<Item>& items, const char* passphrase = nullptr, bool store = false) {
    Data out(64 << 20);
    size_t used = 0;
    archive* a = archive_write_new();
    archive_write_set_format_zip(a);
    archive_write_set_bytes_per_block(a, 0);
    if (store) archive_write_set_options(a, "zip:compression=store");
    if (passphrase) {
        archive_write_set_options(a, "zip:encryption=aes256");
        archive_write_set_passphrase(a, passphrase);
    }
    archive_write_open_memory(a, out.data(), out.size(), &used);
    for (const Item& it : items) {
        archive_entry* e = archive_entry_new();
        archive_entry_set_pathname(e, it.path.c_str());
        archive_entry_set_filetype(e, it.dir ? AE_IFDIR : AE_IFREG);
        archive_entry_set_perm(e, 0644);
        archive_entry_set_size(e, static_cast<la_int64_t>(it.data.size()));
        archive_entry_set_mtime(e, it.mtime, 0);
        archive_write_header(a, e);
        if (!it.data.empty()) archive_write_data(a, it.data.data(), it.data.size());
        archive_entry_free(e);
    }
    archive_write_close(a);
    archive_write_free(a);
    out.resize(used);
    return out;
}

ArchiveStreamSource sourceOver(const Data& bytes) {
    ArchiveStreamSource s;
    s.read = [&bytes](uint64_t offset, uint8_t* dest, size_t length) -> int64_t {
        if (offset >= bytes.size()) return 0;
        const size_t n = std::min<size_t>(length, bytes.size() - offset);
        std::memcpy(dest, bytes.data() + offset, n);
        return static_cast<int64_t>(n);
    };
    s.size = [&bytes] { return static_cast<uint64_t>(bytes.size()); };
    return s;
}

struct Outcome {
    ArchiveBulkExtractResult result;
    int skipped = 0;
};

// The same wiring as archiveExtractFdToFolderVaultNative.
Outcome extract(fv::Vault& vault, const Data& zip, const std::string& dest, const std::string& pass = "",
                std::vector<int32_t> indices = {}, std::vector<std::string> names = {},
                uint64_t slack = 1 << 20) {
    Outcome out;
    ArchiveExtractOptions options;
    options.selectedIndices = std::move(indices);
    options.selectedDestPaths = std::move(names);
    ArchiveVaultSink sink(vault, dest, slack);
    options.finishFile = [&](const std::string& rel, uint64_t n) { return sink.finish(rel, n); };
    options.writeFailedForSpace = [&](size_t) { return sink.outOfSpace(); };
    out.result = archiveExtractAll(
        sourceOver(zip), pass, "",
        [&](const std::string& rel) { return sink.makeDir(rel); },
        [&](const std::string& rel, uint64_t off, const uint8_t* d, size_t n) { return sink.write(rel, off, d, n); },
        nullptr, [&](const std::string& rel, int64_t t) { sink.setModified(rel, t); }, &options);
    sink.commit();
    out.skipped = sink.skipped();
    return out;
}

std::optional<Data> get(fv::Vault& v, const std::string& path) {
    const int64_t size = v.getFileSize(path);
    if (size < 0) return std::nullopt;
    Data out;
    while (static_cast<int64_t>(out.size()) < size) {
        auto c = v.readFileChunk(path, static_cast<int64_t>(out.size()), 1 << 20);
        if (!c || c->empty()) return std::nullopt;
        out.insert(out.end(), c->begin(), c->end());
    }
    return out;
}

bool put(fv::Vault& v, const std::string& path, const Data& d) {
    return v.writeFileChunk(path, 0, d.data(), d.size()) && v.finishWrite(path);
}

std::vector<std::string> names(fv::Vault& v, const std::string& dir) {
    std::vector<fv::DirEntry> entries;
    std::vector<std::string> out;
    if (v.listDirectory(dir, entries))
        for (const auto& e : entries) out.push_back(e.name);
    std::sort(out.begin(), out.end());
    return out;
}

bool hasLeftovers(fv::Vault& v, const std::string& dir) {
    for (const auto& n : names(v, dir))
        if (n.find(".ve-extract-") != std::string::npos) return true;
    return false;
}

void scenario(const char* label, fv::Vault& v) {
    std::printf("%s\n", label);
    const Data big = pattern(5 * 1024 * 1024 + 123, 1), small = pattern(700, 2), empty;
    const std::string emoji = "p\xF0\x9F\x93\xB7/\xC3\xA9.bin";
    const std::vector<Item> tree = {
        {"a/", {}, true, 1500000000}, {"a/big.bin", big}, {"a/b/c/small.bin", small},
        {"empty.txt", empty}, {emoji, small}, {"onlydir/", {}, true},
    };
    const Data zip = makeZip(tree);

    // Fresh destination.
    Outcome o = extract(v, zip, "out");
    CHECK(o.result.status == ArchiveOpenStatus::Ok);
    CHECK(o.result.extractedCount == 4);
    CHECK(o.skipped == 0);
    CHECK(get(v, "out/a/big.bin") == std::optional<Data>(big));
    CHECK(get(v, "out/a/b/c/small.bin") == std::optional<Data>(small));
    CHECK(get(v, "out/empty.txt") == std::optional<Data>(empty));
    CHECK(get(v, "out/" + emoji) == std::optional<Data>(small));
    std::vector<fv::DirEntry> es;
    CHECK(v.listDirectory("out/onlydir", es));
    CHECK(!hasLeftovers(v, "out"));
    es.clear();
    v.listDirectory("out/a", es);
    for (const auto& e : es)
        if (e.name == "big.bin") CHECK(e.mtimeMs / 1000 == 1600000000);

    // Overwrite, with longer files already there: the content is replaced, no old tail stays behind.
    const Data shorter = pattern(100, 3);
    o = extract(v, makeZip({{"a/big.bin", shorter}, {"empty.txt", {}}, {"a/b/c/small.bin", big}}), "out");
    CHECK(o.result.status == ArchiveOpenStatus::Ok);
    CHECK(get(v, "out/a/big.bin") == std::optional<Data>(shorter));
    CHECK(get(v, "out/a/b/c/small.bin") == std::optional<Data>(big));
    CHECK(!hasLeftovers(v, "out/a"));
    CHECK(!hasLeftovers(v, "out/a/b/c"));
    CHECK(names(v, "out/a") == (std::vector<std::string>{"b", "big.bin"}));

    // The same path twice in one archive: the later entry wins.
    o = extract(v, makeZip({{"dup.bin", small}, {"dup.bin", shorter}}), "out");
    CHECK(o.result.status == ArchiveOpenStatus::Ok);
    CHECK(get(v, "out/dup.bin") == std::optional<Data>(shorter));
    CHECK(!hasLeftovers(v, "out"));

    // Wrong or missing passphrase: the existing file is untouched and nothing new appears.
    const Data locked = makeZip({{"dup.bin", big}, {"new.bin", small}}, "right");
    for (const char* pass : {"wrong", ""}) {
        o = extract(v, locked, "out", pass);
        CHECK(o.result.status != ArchiveOpenStatus::Ok);
        CHECK(get(v, "out/dup.bin") == std::optional<Data>(shorter));
        CHECK(!get(v, "out/new.bin"));
        CHECK(!hasLeftovers(v, "out"));
    }
    o = extract(v, locked, "out", "right");
    CHECK(o.result.status == ArchiveOpenStatus::Ok);
    CHECK(get(v, "out/dup.bin") == std::optional<Data>(big));

    // Damage in the middle of an entry, after bytes have reached the vault: neither an existing file nor a new
    // one is left truncated.
    CHECK(v.createDirectory("bad") && put(v, "bad/keep.bin", small));
    for (const char* name : {"keep.bin", "fresh.bin"}) {
        Data broken = makeZip({{name, big}}, nullptr, true);
        broken[3 * 1024 * 1024] ^= 0x55;  // stored data: the CRC check fails at the end of the entry
        o = extract(v, broken, "bad");
        CHECK(o.result.status != ArchiveOpenStatus::Ok);
        CHECK(get(v, "bad/keep.bin") == std::optional<Data>(small));
        CHECK(!get(v, "bad/fresh.bin"));
        CHECK(!hasLeftovers(v, "bad"));
    }

    // A file where the vault holds a folder: the folder survives, the rest still extracts, and it is reported.
    CHECK(v.createDirectory("col") && v.createDirectory("col/x") && put(v, "col/x/inner.bin", small));
    o = extract(v, makeZip({{"x", big}, {"after.bin", shorter}}), "col");
    CHECK(o.skipped == 1);
    CHECK(get(v, "col/x/inner.bin") == std::optional<Data>(small));
    CHECK(get(v, "col/after.bin") == std::optional<Data>(shorter));
    CHECK(!hasLeftovers(v, "col"));

    // The same refusal with no room left ends the run as NoSpace (the huge slack stands in for a full vault).
    o = extract(v, makeZip({{"x", big}, {"never.bin", small}}), "col", "", {}, {}, uint64_t{1} << 60);
    CHECK(o.result.status == ArchiveOpenStatus::NoSpace);
    CHECK(!get(v, "col/never.bin"));
    CHECK(get(v, "col/x/inner.bin") == std::optional<Data>(small));

    // Selection with renamed destinations.
    o = extract(v, zip, "sel", "", {2, 3}, {"renamed/s.bin", "e"});
    CHECK(o.result.status == ArchiveOpenStatus::Ok);
    CHECK(o.result.extractedCount == 2);
    CHECK(get(v, "sel/renamed/s.bin") == std::optional<Data>(small));
    CHECK(get(v, "sel/e") == std::optional<Data>(empty));
    CHECK(!get(v, "sel/a/big.bin"));

    // Extracting at the vault root.
    o = extract(v, makeZip({{"rootfile", small}}), "");
    CHECK(get(v, "rootfile") == std::optional<Data>(small));
}

std::string tmpRoot() {
    char tpl[] = "/tmp/ve_sink_XXXXXX";
    const char* p = mkdtemp(tpl);
    if (!p) std::exit(2);
    return p;
}

}  // namespace

int main() {
    const uint8_t pw[] = "secret";
    const std::string root = tmpRoot();
    for (const char* sub : {"/g", "/c", "/f", "/state"}) CHECK(mkdir((root + sub).c_str(), 0700) == 0);
    fv::HostEnv env;
    env.cryfsLocalStateDir = root + "/state";
    env.tempDir = root;
    {
        auto st = std::make_shared<fv::PosixStorage>(root + "/g");
        fv::GocryptfsCreateOptions o;
        CHECK(fv::createGocryptfs(*st, pw, 6, o).status == fv::OpenStatus::Ok);
        auto r = fv::openGocryptfs(st, pw, 6, false, env);
        CHECK(r.vault != nullptr);
        if (r.vault) scenario("gocryptfs", *r.vault);
    }
    {
        auto st = std::make_shared<fv::PosixStorage>(root + "/c");
        CHECK(fv::createCryptomator(*st, pw, 6).status == fv::OpenStatus::Ok);
        auto r = fv::openCryptomator(st, pw, 6, false, env);
        CHECK(r.vault != nullptr);
        if (r.vault) scenario("cryptomator", *r.vault);
    }
    {
        auto st = std::make_shared<fv::PosixStorage>(root + "/f");
        fv::CryfsCreateOptions o;
        o.blocksizeBytes = 32768;
        o.scryptLogN = 10;
        o.scryptR = 8;
        o.scryptP = 1;
        CHECK(fv::createCryfs(*st, pw, 6, o, env).status == fv::OpenStatus::Ok);
        auto r = fv::openCryfs(st, pw, 6, false, env);
        CHECK(r.vault != nullptr);
        if (r.vault) scenario("cryfs", *r.vault);
    }
    const std::string rm = "rm -rf '" + root + "'";
    if (std::system(rm.c_str()) != 0) std::printf("note: could not remove %s\n", root.c_str());
    std::printf("\n%d checks, %d failed\n", checks, failures);
    return failures ? 1 : 0;
}
