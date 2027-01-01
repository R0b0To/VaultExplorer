// Host-side tests for filesystems/ext_backend.cpp -- the real backend code, run
// against real ext2/3/4 images, with e2fsck as the oracle.
//
// What is real here: ext_backend.cpp itself, its encrypted-sector I/O manager
// (extIoOpen/extTransfer/...), and libext2fs. What is faked: the bottom of the
// stack. disk_read()/disk_write() (FatFs's diskio layer, which in the app
// decrypts sectors from a container) are implemented over plain host files, so
// "volume N" is just an image file. Everything above that seam is production
// code, which is the point: these tests exercise the same path the app uses for
// mount, format, directory/file operations and chunked/streamed I/O.
//
// After mutating operations the tests close the filesystem and run
// `e2fsck -fn` on the image. That check is what caught the bugs these tests
// now pin (directory delete leaking its inode, directory moves into their own
// subtree, writes into directories, over-long names). If e2fsck isn't on PATH
// the tests still run but print a loud SKIP for each fsck check.
//
// Build + run (Debian/Ubuntu: apt-get install g++ libext2fs-dev e2fsprogs
// libssl-dev):
//   filesystems/test/run_ext_backend_test.sh
// The CMake build also registers it (see CMakeLists.txt, host tests block).
//
// NOT covered here: the NTFS backend (needs the ntfs-3g tree and an NTFS image
// maker) and FAT. See docs/architecture.md section 5.3 for the shared contract.
#include <algorithm>
#include <csignal>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

#include <fcntl.h>
#include <sys/resource.h>
#include <unistd.h>

#include "backing_flush.h"
#include "diskio.h"
#include "filesystems/ext_backend.h"
#include "session/volume_state.h"

// ---- The pieces of the app this test stands in for ----------------------------------
VolumeState volumes[FF_VOLUMES];
std::mutex slotAllocMutex;
bool CompositeBlockDevice::sync() { return true; }

static FILE* g_images[FF_VOLUMES] = {};

DRESULT disk_read(BYTE pdrv, BYTE* buff, LBA_t sector, UINT count) {
    FILE* f = g_images[pdrv];
    if (!f || fseeko(f, static_cast<off_t>(sector) * 512, SEEK_SET) != 0) return RES_ERROR;
    return fread(buff, 512, count, f) == count ? RES_OK : RES_ERROR;
}
DRESULT disk_write(BYTE pdrv, const BYTE* buff, LBA_t sector, UINT count) {
    FILE* f = g_images[pdrv];
    if (!f || fseeko(f, static_cast<off_t>(sector) * 512, SEEK_SET) != 0) return RES_ERROR;
    const size_t written = fwrite(buff, 512, count, f);
    fflush(f);
    return written == count ? RES_OK : RES_ERROR;
}

#include "fs_test_support.h"
#include "usb_test_support.h"

static const bool g_haveFsck = commandExists("e2fsck");
static const bool g_haveMkfs = commandExists("mkfs.ext4");

// One image file bound to a volume slot.
struct Vol {
    int id = 0;
    std::string path;

    void attach() {
        if (g_images[id]) fclose(g_images[id]);
        g_images[id] = fopen(path.c_str(), "r+b");
        fseeko(g_images[id], 0, SEEK_END);
        VolumeState& v = volumes[id];
        v.dataAreaLengthBytes = static_cast<uint64_t>(ftello(g_images[id]));
        v.readOnly = false;
        v.fd = -1;
        v.luksSectorSize = 512;
    }
    void closeFs() {
        VolumeState& v = volumes[id];
        if (v.extFs) { ext2fs_close(v.extFs); v.extFs = nullptr; }
        v.extBitmapsLoaded = false;
        v.fsMounted = false;
        v.fsType = VolumeState::FS_UNKNOWN;
    }
    bool mount() { return mountExtVolume(id); }

    // New zero-filled image formatted by the product's own formatExtVolume().
    bool format(const char* variant, uint64_t mib) {
        closeFs();
        path = g_tmp + "/vol" + std::to_string(id) + ".img";
        const std::string cmd = "rm -f '" + path + "'; truncate -s " + std::to_string(mib) + "M '" + path + "'";
        if (std::system(cmd.c_str()) != 0) return false;
        attach();
        return formatExtVolume(id, variant) && mount();
    }
    // New image full of noise, formatted by the product's formatExtVolume(). This is what a
    // container that was not quick-formatted looks like from the filesystem's side: unused
    // space decrypts to garbage, so nothing may be assumed zero. (format() above starts from
    // zeros, which hides every "forgot to initialize it" bug.)
    bool formatOverNoise(const char* variant, uint64_t mib, uint32_t seed) {
        closeFs();
        path = g_tmp + "/vol" + std::to_string(id) + ".img";
        FILE* f = fopen(path.c_str(), "wb");
        if (!f) return false;
        const size_t chunk = 1u << 20;
        for (uint64_t i = 0; i < mib; ++i) {
            const Bytes noise = pseudoRandom(chunk, seed + static_cast<uint32_t>(i));
            if (fwrite(noise.data(), 1, noise.size(), f) != noise.size()) { fclose(f); return false; }
        }
        fclose(f);
        attach();
        return formatExtVolume(id, variant) && mount();
    }
    // Format the image that is already attached, in place: a volume that holds an old
    // filesystem (reformat), as opposed to a fresh one.
    bool reformat(const char* variant) {
        closeFs();
        attach();
        return formatExtVolume(id, variant) && mount();
    }
    // New image made by the system mkfs (a different producer than formatExtVolume).
    bool mkfs(const char* tool, const char* opts, uint64_t mib) {
        closeFs();
        path = g_tmp + "/vol" + std::to_string(id) + ".img";
        const std::string cmd = "rm -f '" + path + "'; truncate -s " + std::to_string(mib) + "M '" + path + "'; " +
                                tool + " -F -q " + opts + " '" + path + "' >/dev/null 2>&1";
        if (std::system(cmd.c_str()) != 0) return false;
        attach();
        return mount();
    }
    // Close the filesystem and let e2fsck judge the image; then mount it again.
    bool fsckClean(const char* what) {
        closeFs();
        fflush(g_images[id]);
        bool clean = true;
        if (g_haveFsck) {
            const std::string log = g_tmp + "/fsck.log";
            const std::string cmd = "e2fsck -fn '" + path + "' >'" + log + "' 2>&1";
            const int rc = std::system(cmd.c_str());
            clean = rc == 0;
            if (!clean) {
                std::printf("    e2fsck found problems after '%s' (exit %d):\n", what, rc);
                const std::string show = "grep -v '^e2fsck [0-9]\\|^Pass [0-9]' '" + log + "' | head -12 | sed 's/^/        /'";
                std::fflush(stdout);
                std::system(show.c_str());
            }
        } else {
            ++g_skips;
            std::printf("    SKIP fsck check '%s' (e2fsck not on PATH)\n", what);
        }
        attach();
        mount();
        ++g_checks;
        if (!clean) { ++g_failures; std::printf("    FAIL fsck clean: %s\n", what); }
        return clean;
    }
};

// ---- Helpers over the production API ------------------------------------------------
struct Entry { bool isDir; uint64_t size; uint64_t mtime; std::string name; };

static std::vector<Entry> list(int vol, const std::string& dir) {
    std::vector<std::string> raw;
    extListDirectory(vol, dir, raw);
    std::vector<Entry> out;
    for (const auto& line : raw) {
        const size_t p1 = line.find('|');
        const size_t p2 = line.find('|', p1 + 1);
        const size_t p3 = line.find('|', p2 + 1);
        if (p1 == std::string::npos || p2 == std::string::npos || p3 == std::string::npos) continue;
        out.push_back({line[0] == 'D', std::stoull(line.substr(p1 + 1, p2 - p1 - 1)),
                       std::stoull(line.substr(p2 + 1, p3 - p2 - 1)), line.substr(p3 + 1)});
    }
    return out;
}
static std::vector<std::string> names(int vol, const std::string& dir) {
    std::vector<std::string> out;
    for (const auto& e : list(vol, dir)) out.push_back(e.name);
    std::sort(out.begin(), out.end());
    return out;
}
static bool has(int vol, const std::string& dir, const std::string& name) {
    for (const auto& e : list(vol, dir)) if (e.name == name) return true;
    return false;
}
static const Entry* find(const std::vector<Entry>& es, const std::string& name) {
    for (const auto& e : es) if (e.name == name) return &e;
    return nullptr;
}
static bool putFile(int vol, const std::string& path, const Bytes& data) {
    return extWriteFileChunk(vol, path, 0, data.data(), data.size());
}
static Bytes getFile(int vol, const std::string& path) {
    Bytes out, chunk;
    uint64_t offset = 0;
    while (extReadFileChunk(vol, path, offset, 100000, chunk)) { out.insert(out.end(), chunk.begin(), chunk.end()); offset += chunk.size(); }
    return out;
}
static uint64_t freeBytes(int vol) {
    uint64_t total = 0, free = 0;
    extGetSpaceInfo(vol, total, free);
    return free;
}
static uint32_t linksOf(int vol, const std::string& path) {
    ext2_ino_t ino = 0;
    struct ext2_inode inode{};
    if (!extResolvePath(volumes[vol].extFs, path, &ino) || ext2fs_read_inode(volumes[vol].extFs, ino, &inode) != 0) return 0xFFFFFFFFu;
    return inode.i_links_count;
}
static ext2_ino_t dotdotOf(int vol, const std::string& dirPath) {
    ext2_ino_t ino = 0, parent = 0;
    if (!extResolvePath(volumes[vol].extFs, dirPath, &ino)) return 0;
    if (ext2fs_lookup(volumes[vol].extFs, ino, "..", 2, nullptr, &parent) != 0) return 0;
    return parent;
}
static ext2_ino_t inoOf(int vol, const std::string& path) {
    ext2_ino_t ino = 0;
    return extResolvePath(volumes[vol].extFs, path, &ino) ? ino : 0;
}

// ---- Tests --------------------------------------------------------------------------
static void test_format_variants_pass_fsck() {
    struct Case { const char* variant; uint64_t mib; const char* expectLabel; };
    // ext3 at 8 MiB has no room for a journal by design (see formatExtVolume), so it reads as ext2.
    const Case cases[] = {{"ext2", 8, "ext2"},  {"ext2", 64, "ext2"}, {"ext3", 8, "ext2"},
                          {"ext3", 64, "ext3"}, {"ext4", 8, "ext4"},  {"ext4", 64, "ext4"}};
    for (const auto& c : cases) {
        Vol v;
        CHECK(v.format(c.variant, c.mib));
        CHECK_EQ(extGetFilesystemLabel(0), std::string(c.expectLabel));
        CHECK(list(0, "").size() == 1 && has(0, "", "lost+found"));
        const std::string what = std::string("format ") + c.variant + " " + std::to_string(c.mib) + "MiB";
        v.fsckClean(what.c_str());
    }
}

static void test_format_over_stale_payload_passes_fsck() {
    // Regression: on a container whose free space decrypts to noise, inode 8 had a stale
    // nonzero i_blocks, ext2fs_add_journal_inode3() failed with EEXIST (unchecked), and the
    // volume was left advertising a journal that did not exist -> "Superblock has an
    // invalid journal (inode 0)", unmountable on desktop Linux. ext2 only looked fine: its
    // inode tables were just as dirty ("bad block inode looks invalid").
    struct Case { const char* variant; uint64_t mib; const char* expectLabel; };
    const Case cases[] = {{"ext2", 8, "ext2"},   {"ext2", 64, "ext2"}, {"ext3", 8, "ext2"},
                          {"ext3", 64, "ext3"},  {"ext4", 8, "ext4"},  {"ext4", 64, "ext4"},
                          {"ext4", 200, "ext4"}};  // 200 MiB = two block groups
    uint32_t seed = 1000;
    for (const auto& c : cases) {
        Vol v;
        CHECK(v.formatOverNoise(c.variant, c.mib, seed += 977));
        CHECK_EQ(extGetFilesystemLabel(0), std::string(c.expectLabel));
        CHECK(list(0, "").size() == 1 && has(0, "", "lost+found"));
        CHECK(extCreateDirectory(0, "/after"));
        CHECK(putFile(0, "/after/f.bin", pseudoRandom(100000, 9)));
        CHECK(getFile(0, "/after/f.bin") == pseudoRandom(100000, 9));
        const std::string what = std::string("format over noise ") + c.variant + " " + std::to_string(c.mib) + "MiB";
        v.fsckClean(what.c_str());
    }
}

static void test_reformat_over_existing_filesystem_passes_fsck() {
    // Re-formatting leaves the previous journal inode (nonzero i_blocks) in place, the same
    // failure as above reached by a different road (e.g. formatting a used USB partition).
    const char* variants[] = {"ext4", "ext3", "ext2", "ext4"};
    Vol v;
    CHECK(v.format("ext4", 64));
    CHECK(extCreateDirectory(0, "/old"));
    CHECK(putFile(0, "/old/data.bin", pseudoRandom(400000, 3)));
    for (const char* variant : variants) {
        CHECK(v.reformat(variant));
        CHECK(list(0, "").size() == 1 && has(0, "", "lost+found"));   // old contents are gone
        CHECK(!has(0, "", "old"));
        const std::string what = std::string("reformat as ") + variant;
        v.fsckClean(what.c_str());
        CHECK(extCreateDirectory(0, "/old"));
        CHECK(putFile(0, "/old/data.bin", pseudoRandom(400000, 3)));
    }
}

static void test_mounts_images_made_by_system_mkfs() {
    if (!g_haveMkfs) { ++g_skips; std::printf("    SKIP (mkfs.ext4 not on PATH)\n"); return; }
    struct Case { const char* tool; const char* opts; const char* label; };
    const Case cases[] = {{"mkfs.ext4", "-b 4096", "ext4"}, {"mkfs.ext4", "-b 1024", "ext4"},
                          {"mkfs.ext3", "-b 4096", "ext3"}, {"mkfs.ext2", "-b 2048", "ext2"}};
    for (const auto& c : cases) {
        Vol v;
        CHECK(v.mkfs(c.tool, c.opts, 24));
        CHECK_EQ(extGetFilesystemLabel(0), std::string(c.label));
        CHECK(extCreateDirectory(0, "/docs"));
        CHECK(putFile(0, "/docs/a.bin", pseudoRandom(300000, 5)));
        CHECK(extRenameFile(0, "/docs/a.bin", "/b.bin"));
        CHECK(getFile(0, "/b.bin") == pseudoRandom(300000, 5));
        const std::string what = std::string(c.tool) + " " + c.opts;
        v.fsckClean(what.c_str());
    }
}

static void test_mkdir_rules() {
    Vol v;
    CHECK(v.format("ext4", 16));
    CHECK(extCreateDirectory(0, "/a"));
    CHECK(extCreateDirectory(0, "/a/b"));
    CHECK(!extCreateDirectory(0, "/a"));        // name taken by a directory
    CHECK(!extCreateDirectory(0, "/a/b"));
    CHECK(putFile(0, "/f", pseudoRandom(10, 1)));
    CHECK(!extCreateDirectory(0, "/f"));        // name taken by a file
    CHECK(!extCreateDirectory(0, "/f/sub"));    // parent is a file
    CHECK(!extCreateDirectory(0, "/nope/x"));   // parent missing
    CHECK(!extCreateDirectory(0, ""));
    CHECK(!extCreateDirectory(0, "/"));
    const auto root = list(0, "");
    CHECK(find(root, "a") && find(root, "a")->isDir);
    CHECK(find(root, "f") && !find(root, "f")->isDir && find(root, "f")->size == 10);
    // Each *refused* mkdir above used to leak an unconnected directory inode.
    v.fsckClean("mkdir rules");
}

static void test_names_wire_format_and_limits() {
    Vol v;
    CHECK(v.format("ext4", 16));
    const std::string odd[] = {"pipe|in|name", "sp ace.txt", "\xC3\x9C" "n\xC3\xAF" "code \xE2\x9C\x93.txt", "-dash", ".hidden"};
    for (const auto& n : odd) {
        CHECK(putFile(0, "/" + n, pseudoRandom(100 + n.size(), 2)));
        const auto entries = list(0, "");
        const Entry* e = find(entries, n);
        CHECK(e != nullptr && !e->isDir && e->size == 100 + n.size());  // name preserved byte-for-byte
    }
    const std::string max255(255, 'm');
    CHECK(putFile(0, "/" + max255, pseudoRandom(5, 3)));
    CHECK(has(0, "", max255));
    // Past 255 bytes ext2fs_link() doesn't fail -- the length byte wraps and a
    // different, shorter name is stored -- so the backend must refuse.
    CHECK(!putFile(0, "/" + std::string(256, 'x'), pseudoRandom(5, 4)));
    CHECK(!extCreateDirectory(0, "/" + std::string(300, 'y')));
    CHECK(putFile(0, "/short", pseudoRandom(5, 6)));
    CHECK(!extRenameFile(0, "/short", "/" + std::string(256, 'z')));
    CHECK(has(0, "", "short"));
    for (const auto& e : list(0, "")) CHECK(e.name.size() <= 255);
    v.fsckClean("names");
}

static void test_chunked_io_roundtrip() {
    Vol v;
    CHECK(v.format("ext4", 32));
    const Bytes data = pseudoRandom(3 * 1024 * 1024 + 777, 11);
    const size_t chunk = 65536;
    for (size_t off = 0; off < data.size(); off += chunk) {
        const size_t n = std::min(chunk, data.size() - off);
        CHECK(extWriteFileChunk(0, "/big.bin", off, data.data() + off, n));
    }
    CHECK_EQ(extGetFileSize(0, "/big.bin"), static_cast<uint64_t>(data.size()));
    CHECK(getFile(0, "/big.bin") == data);
    Bytes tail;
    CHECK(extReadFileChunk(0, "/big.bin", data.size() - 10, 100, tail));
    CHECK_EQ(tail.size(), static_cast<size_t>(10));
    CHECK(std::equal(tail.begin(), tail.end(), data.end() - 10));
    CHECK(!extReadFileChunk(0, "/missing.bin", 0, 10, tail));
    v.fsckClean("chunked io");
}

static void test_write_offset_rules() {
    Vol v;
    CHECK(v.format("ext4", 16));
    Bytes a(20000, 'A'), b(100, 'B'), c(50, 'C');
    CHECK(putFile(0, "/f", a));
    // Offset 0 starts a new file: it truncates (this is how the import path restarts a file).
    CHECK(extWriteFileChunk(0, "/f", 0, b.data(), b.size()));
    CHECK_EQ(extGetFileSize(0, "/f"), static_cast<uint64_t>(100));
    // A write beyond the end extends the file, leaving a hole of zeros.
    CHECK(extWriteFileChunk(0, "/f", 1000, c.data(), c.size()));
    CHECK_EQ(extGetFileSize(0, "/f"), static_cast<uint64_t>(1050));
    Bytes got = getFile(0, "/f");
    CHECK_EQ(got.size(), static_cast<size_t>(1050));
    CHECK(std::all_of(got.begin(), got.begin() + 100, [](uint8_t x) { return x == 'B'; }));
    CHECK(std::all_of(got.begin() + 100, got.begin() + 1000, [](uint8_t x) { return x == 0; }));
    CHECK(std::all_of(got.begin() + 1000, got.end(), [](uint8_t x) { return x == 'C'; }));
    // An overwrite inside the file keeps its size.
    CHECK(extWriteFileChunk(0, "/f", 10, c.data(), c.size()));
    CHECK_EQ(extGetFileSize(0, "/f"), static_cast<uint64_t>(1050));
    v.fsckClean("write offsets");
}

static void test_failed_transfers_leave_no_damage() {
    Vol v;
    CHECK(v.format("ext4", 32));
    const Bytes keep = pseudoRandom(4096, 31);
    const std::string src = g_tmp + "/ok.src";
    CHECK(writeHostFile(src, pseudoRandom(100, 32)));
    CHECK(putFile(0, "keep.bin", keep));

    // A source that cannot be opened leaves the destination as it was.
    CHECK(!extWriteBackFile(0, "keep.bin", g_tmp + "/does-not-exist"));
    CHECK(getFile(0, "keep.bin") == keep);

    // A failed or cancelled import leaves no partial file. (A directory opens, but every read() of it fails.)
    CHECK(!extWriteBackFile(0, "partial.bin", g_tmp));
    CHECK(extGetFileSize(0, "partial.bin") < 0);
    CHECK(!extWriteBackFile(0, "cancelled.bin", src, [](uint64_t) { return false; }));
    CHECK(extGetFileSize(0, "cancelled.bin") < 0);

    // Exporting through a descriptor over a longer file leaves no tail.
    const std::string out = g_tmp + "/longer.out";
    CHECK(writeHostFile(out, pseudoRandom(20000, 33)));
    const int fd = open(out.c_str(), O_RDWR);
    CHECK(fd >= 0);
    CHECK(extExtractFile(0, "keep.bin", "/proc/self/fd/" + std::to_string(fd)));
    close(fd);
    CHECK(readHostFile(out) == keep);

    // A cancelled export leaves no partial host file.
    const std::string half = g_tmp + "/half.out";
    CHECK(!extExtractFile(0, "keep.bin", half, [](uint64_t) { return false; }));
    CHECK(access(half.c_str(), F_OK) != 0);
    v.fsckClean("failed transfers");
}

// Overwrites the first block of a directory with zeros, so iterating it fails.
static bool zeroFirstDirectoryBlock(int vol, const std::string& path) {
    ext2_filsys fs = volumes[vol].extFs;
    ext2_ino_t ino = 0;
    blk64_t block = 0;
    if (ext2fs_namei(fs, EXT2_ROOT_INO, EXT2_ROOT_INO, path.c_str(), &ino) != 0 ||
        ext2fs_bmap2(fs, ino, nullptr, nullptr, 0, 0, nullptr, &block) != 0) {
        return false;
    }
    const Bytes zeros(fs->blocksize, 0);
    return io_channel_write_blk64(fs->io, block, 1, zeros.data()) == 0 && io_channel_flush(fs->io) == 0;
}

static void test_unreadable_folder_is_not_an_empty_one() {
    Vol v;
    CHECK(v.format("ext4", 32));
    CHECK(extCreateDirectory(0, "d"));
    CHECK(putFile(0, "d/inside", pseudoRandom(10, 41)));
    std::vector<std::string> raw;
    // Not there, or not a folder: empty, as before.
    CHECK(extListDirectory(0, "missing", raw) && raw.empty());
    CHECK(extListDirectory(0, "d/inside", raw) && raw.empty());
    CHECK(zeroFirstDirectoryBlock(0, "d"));
    CHECK(!extListDirectory(0, "d", raw));
}

// A same-size edit in place has to show in the time: that is all Vault Sync and the read cache have to go on.
static void test_in_place_write_changes_the_time() {
    Vol v;
    CHECK(v.format("ext4", 32));
    CHECK(putFile(0, "f", pseudoRandom(100, 51)));
    const uint64_t old = 1000000000;
    CHECK(extSetLastModifiedTime(0, "f", old));
    const Bytes patch = pseudoRandom(10, 52);
    CHECK(extWriteFileAt(0, "f", 5, patch.data(), patch.size()));
    const auto root = list(0, "");
    CHECK(find(root, "f") && find(root, "f")->size == 100 && find(root, "f")->mtime > old);
    v.fsckClean("in place write");
}

static void test_host_file_roundtrip_overwrite_and_cancel() {
    Vol v;
    CHECK(v.format("ext4", 32));
    const Bytes big = pseudoRandom(5 * 1024 * 1024 + 13, 21);
    CHECK(writeHostFile(g_tmp + "/big.src", big));
    uint64_t reported = 0;
    CHECK(extWriteBackFile(0, "/dir-less.bin", g_tmp + "/big.src", [&](uint64_t n) { reported += n; return true; }));
    CHECK_EQ(reported, static_cast<uint64_t>(big.size()));
    CHECK(extExtractFile(0, "/dir-less.bin", g_tmp + "/big.out"));
    CHECK(readHostFile(g_tmp + "/big.out") == big);

    // Replacing a file with a shorter one must not leave the old tail behind.
    CHECK(writeHostFile(g_tmp + "/small.src", pseudoRandom(1024, 22)));
    CHECK(extWriteBackFile(0, "/dir-less.bin", g_tmp + "/small.src"));
    CHECK_EQ(extGetFileSize(0, "/dir-less.bin"), static_cast<uint64_t>(1024));
    CHECK(getFile(0, "/dir-less.bin") == pseudoRandom(1024, 22));

    // Cancelling (callback returns false) aborts and reports failure.
    CHECK(!extWriteBackFile(0, "/cancelled.bin", g_tmp + "/big.src", [](uint64_t) { return false; }));
    CHECK(!extWriteBackFile(0, "/nosource.bin", g_tmp + "/does-not-exist"));
    v.fsckClean("host file io");
}

static void test_rename_rules() {
    Vol v;
    CHECK(v.format("ext4", 16));
    CHECK(extCreateDirectory(0, "/d"));
    CHECK(putFile(0, "/f", pseudoRandom(5000, 31)));
    CHECK(putFile(0, "/d/g", pseudoRandom(6000, 32)));
    CHECK(extRenameFile(0, "/f", "/f2"));                   // same directory
    CHECK(!has(0, "", "f") && has(0, "", "f2"));
    CHECK(extRenameFile(0, "/f2", "/d/f3"));                // across directories
    CHECK(getFile(0, "/d/f3") == pseudoRandom(5000, 31));
    CHECK(!extRenameFile(0, "/d/f3", "/d/g"));              // never overwrite an existing name
    CHECK(getFile(0, "/d/g") == pseudoRandom(6000, 32));
    CHECK(getFile(0, "/d/f3") == pseudoRandom(5000, 31));
    CHECK(!extRenameFile(0, "/missing", "/x"));
    CHECK(!extRenameFile(0, "/d/f3", "/nope/x"));
    CHECK(!extRenameFile(0, "/d/f3", ""));
    CHECK(!extRenameFile(0, "/d/f3", "/"));
    CHECK(extCreateDirectory(0, "/e"));
    CHECK(!extRenameFile(0, "/d/f3", "/e/.."));  // ".." already exists in /e; it must not be clobbered
    CHECK(!extRenameFile(0, "/d/g", "/d"));      // file onto an existing directory
    CHECK(!extRenameFile(0, "/e", "/d/g"));      // directory onto an existing file
    CHECK(!extRenameFile(0, "/e", "/d"));        // directory onto an existing directory
    CHECK(extRenameFile(0, "/d", "/d"));         // renaming to itself is a harmless no-op
    CHECK(names(0, "/d") == (std::vector<std::string>{"f3", "g"}));
    v.fsckClean("rename rules");
}

static void test_directory_move_repoints_dotdot() {
    Vol v;
    CHECK(v.format("ext4", 16));
    CHECK(extCreateDirectory(0, "/p1"));
    CHECK(extCreateDirectory(0, "/p2"));
    CHECK(extCreateDirectory(0, "/p1/c"));
    CHECK(putFile(0, "/p1/c/inside.txt", pseudoRandom(777, 41)));
    const uint32_t p1Before = linksOf(0, "/p1"), p2Before = linksOf(0, "/p2");
    CHECK(extRenameFile(0, "/p1/c", "/p2/c"));
    CHECK_EQ(dotdotOf(0, "/p2/c"), inoOf(0, "/p2"));       // ".." follows the move
    CHECK_EQ(linksOf(0, "/p1"), p1Before - 1);             // old parent lost c's ".." link
    CHECK_EQ(linksOf(0, "/p2"), p2Before + 1);             // new parent gained it
    CHECK(getFile(0, "/p2/c/inside.txt") == pseudoRandom(777, 41));
    const uint32_t rootBefore = linksOf(0, "/");
    CHECK(extRenameFile(0, "/p2/c", "/c"));                // up to the root
    CHECK_EQ(dotdotOf(0, "/c"), inoOf(0, "/"));
    CHECK_EQ(linksOf(0, "/"), rootBefore + 1);
    v.fsckClean("directory moves");
}

static void test_directory_cannot_move_into_itself() {
    Vol v;
    CHECK(v.format("ext4", 16));
    CHECK(extCreateDirectory(0, "/a"));
    CHECK(extCreateDirectory(0, "/a/b"));
    CHECK(extCreateDirectory(0, "/ab"));   // shares a name *prefix* with /a, but isn't inside it
    CHECK(putFile(0, "/a/b/keep.txt", pseudoRandom(100, 51)));
    CHECK(!extRenameFile(0, "/a", "/a/b/a"));
    CHECK(!extRenameFile(0, "/a", "/a/a"));
    CHECK(!extRenameFile(0, "/a/b", "/a/b/b"));
    CHECK(has(0, "", "a"));                                   // still attached to the root
    CHECK(getFile(0, "/a/b/keep.txt") == pseudoRandom(100, 51));
    CHECK(extRenameFile(0, "/a", "/ab/a"));                   // a sibling that merely shares a prefix is fine
    CHECK(getFile(0, "/ab/a/b/keep.txt") == pseudoRandom(100, 51));
    // Deep chain: the top can't move under its own bottom.
    std::string deep;
    for (int i = 0; i < 20; ++i) { deep += "/L" + std::to_string(i); CHECK(extCreateDirectory(0, deep)); }
    CHECK(!extRenameFile(0, "/L0", deep + "/L0"));
    CHECK(has(0, "", "L0"));
    v.fsckClean("directory into itself");
}

static void test_delete_rules() {
    Vol v;
    CHECK(v.format("ext4", 16));
    const uint64_t freeAtStart = freeBytes(0);
    const uint32_t rootLinksAtStart = linksOf(0, "/");

    // A file's blocks come back.
    CHECK(putFile(0, "/f", pseudoRandom(1024 * 1024, 61)));
    CHECK(freeBytes(0) < freeAtStart);
    CHECK(extDeleteFile(0, "/f"));
    CHECK_EQ(freeBytes(0), freeAtStart);
    CHECK(!has(0, "", "f"));

    // An empty directory's inode, block and parent link come back. (It used to
    // be unlinked but kept allocated: e2fsck "Unconnected directory inode".)
    CHECK(extCreateDirectory(0, "/d"));
    CHECK_EQ(linksOf(0, "/"), rootLinksAtStart + 1);
    CHECK(extDeleteFile(0, "/d"));
    CHECK_EQ(freeBytes(0), freeAtStart);
    CHECK_EQ(linksOf(0, "/"), rootLinksAtStart);
    v.fsckClean("rmdir of an empty directory");

    // Bottom-up removal, which is what the Dart layer does for a folder.
    CHECK(extCreateDirectory(0, "/x"));
    CHECK(extCreateDirectory(0, "/x/y"));
    CHECK(extCreateDirectory(0, "/x/y/z"));
    CHECK(putFile(0, "/x/y/z/file", pseudoRandom(50000, 62)));
    CHECK(!extDeleteFile(0, "/x"));          // not empty: refused, nothing stranded
    CHECK(!extDeleteFile(0, "/x/y/z"));
    CHECK(getFile(0, "/x/y/z/file") == pseudoRandom(50000, 62));
    CHECK(extDeleteFile(0, "/x/y/z/file"));
    CHECK(extDeleteFile(0, "/x/y/z"));
    CHECK(extDeleteFile(0, "/x/y"));
    CHECK(extDeleteFile(0, "/x"));
    CHECK_EQ(freeBytes(0), freeAtStart);
    CHECK_EQ(linksOf(0, "/"), rootLinksAtStart);

    CHECK(!extDeleteFile(0, "/missing"));
    CHECK(!extDeleteFile(0, "/"));
    CHECK(!extDeleteFile(0, ""));
    CHECK(extCreateDirectory(0, "/d"));       // the name is reusable
    v.fsckClean("bottom-up delete");
}

static void test_writes_refuse_non_regular_targets() {
    Vol v;
    CHECK(v.format("ext4", 16));
    CHECK(extCreateDirectory(0, "/d"));
    CHECK(putFile(0, "/d/inner", pseudoRandom(100, 71)));
    const uint64_t dirSize = extGetFileSize(0, "/d");
    // ext2fs_file_open() would happily open a directory inode for writing.
    CHECK(!putFile(0, "/d", pseudoRandom(9000, 72)));
    CHECK(writeHostFile(g_tmp + "/x.src", pseudoRandom(100, 73)));
    CHECK(!extWriteBackFile(0, "/d", g_tmp + "/x.src"));
    CHECK(!extWriteFileChunk(0, "/", 0, pseudoRandom(10, 74).data(), 10));
    CHECK_EQ(extGetFileSize(0, "/d"), dirSize);
    CHECK(getFile(0, "/d/inner") == pseudoRandom(100, 71));
    CHECK(putFile(0, "/f", pseudoRandom(10, 75)));
    CHECK(!putFile(0, "/f/under-a-file", pseudoRandom(10, 76)));
    v.fsckClean("writes onto directories");
}

static void test_large_directory_grows() {
    Vol v;
    CHECK(v.format("ext4", 64));
    CHECK(extCreateDirectory(0, "/big"));
    const int kFiles = 600;
    auto nameOf = [](int i) { return "entry_" + std::to_string(i) + "_" + std::string(40, 'p'); };
    for (int i = 0; i < kFiles; ++i) CHECK(putFile(0, "/big/" + nameOf(i), Bytes(i % 7 + 1, static_cast<uint8_t>(i))));
    CHECK_EQ(list(0, "/big").size(), static_cast<size_t>(kFiles));
    for (int i = 0; i < kFiles; i += 97) CHECK_EQ(extGetFileSize(0, "/big/" + nameOf(i)), static_cast<uint64_t>(i % 7 + 1));
    v.fsckClean("directory growth");
    for (int i = 0; i < kFiles; i += 2) CHECK(extDeleteFile(0, "/big/" + nameOf(i)));
    CHECK_EQ(list(0, "/big").size(), static_cast<size_t>(kFiles / 2));
    for (int i = 1; i < kFiles; i += 2) CHECK(extDeleteFile(0, "/big/" + nameOf(i)));
    CHECK(extDeleteFile(0, "/big"));
    v.fsckClean("directory shrink");
}

static void test_set_last_modified_time() {
    Vol v;
    CHECK(v.format("ext4", 16));
    CHECK(extCreateDirectory(0, "/d"));
    CHECK(putFile(0, "/f", pseudoRandom(10, 81)));
    const uint64_t stamp = 1600000000;
    CHECK(extSetLastModifiedTime(0, "/f", stamp));
    CHECK(extSetLastModifiedTime(0, "/d", stamp + 5));
    CHECK(!extSetLastModifiedTime(0, "/missing", stamp));
    const auto root = list(0, "");
    CHECK(find(root, "f") && find(root, "f")->mtime == stamp);
    CHECK(find(root, "d") && find(root, "d")->mtime == stamp + 5);
    v.fsckClean("mtime");
}

static void test_space_info_tracks_usage() {
    Vol v;
    CHECK(v.format("ext4", 32));
    uint64_t total = 0, free0 = 0;
    extGetSpaceInfo(0, total, free0);
    CHECK_EQ(total, static_cast<uint64_t>(32) * 1024 * 1024);
    CHECK(free0 < total && free0 > total / 2);
    CHECK(putFile(0, "/one-mib", pseudoRandom(1024 * 1024, 91)));
    const uint64_t used = free0 - freeBytes(0);
    CHECK(used >= 1024 * 1024 && used <= 1024 * 1024 + 64 * 1024);   // data plus a little mapping overhead
    CHECK(extDeleteFile(0, "/one-mib"));
    CHECK_EQ(freeBytes(0), free0);
    v.fsckClean("space accounting");
}

static void test_copy_between_and_within_volumes() {
    Vol a, b;
    a.id = 0; b.id = 1;
    CHECK(a.format("ext4", 32));
    CHECK(b.format("ext2", 32));
    const Bytes data = pseudoRandom(2 * 1024 * 1024 + 5, 101);
    CHECK(putFile(0, "/src.bin", data));
    uint64_t reported = 0;
    CHECK(extCopyFile(0, "/src.bin", 1, "/dst.bin", [&](uint64_t n) { reported += n; return true; }));
    CHECK_EQ(reported, static_cast<uint64_t>(data.size()));
    CHECK(getFile(1, "/dst.bin") == data);
    CHECK(extCopyFile(0, "/src.bin", 0, "/copy.bin"));
    CHECK(getFile(0, "/copy.bin") == data);
    CHECK(extCreateDirectory(0, "/dir"));
    CHECK(!extCopyFile(0, "/src.bin", 0, "/dir"));           // can't copy a file over a directory
    CHECK(!extCopyFile(0, "/missing", 1, "/x"));
    CHECK(!extCopyFile(0, "/src.bin", 1, "/cancelled.bin", [](uint64_t) { return false; }));
    // Copying a file onto itself must be refused rather than lose the data (the destination is truncated first).
    CHECK(!extCopyFile(0, "/src.bin", 0, "/src.bin"));
    CHECK(getFile(0, "/src.bin") == data);
    a.fsckClean("copy source volume");
    b.fsckClean("copy destination volume");
}

static void test_streams_read_ranges() {
    Vol v;
    CHECK(v.format("ext4", 16));
    const Bytes data = pseudoRandom(1024 * 1024 + 321, 111);
    CHECK(putFile(0, "/s.bin", data));
    void* h = extOpenStream(0, "/s.bin");
    CHECK(h != nullptr);
    const std::pair<uint64_t, size_t> ranges[] = {{0, 4096}, {12345, 70000}, {data.size() - 100, 100}, {500000, 1}};
    for (const auto& r : ranges) {
        Bytes got(r.second);
        const int32_t n = extReadStream(0, h, r.first, got.data(), got.size());
        CHECK_EQ(n, static_cast<int32_t>(r.second));
        CHECK(std::equal(got.begin(), got.end(), data.begin() + r.first));
    }
    Bytes over(100);
    CHECK_EQ(extReadStream(0, h, data.size() + 10, over.data(), over.size()), 0);   // past EOF: nothing, not an error
    CHECK_EQ(extReadStream(0, reinterpret_cast<void*>(0x1234), 0, over.data(), over.size()), -1);  // unknown handle
    extCloseStream(0, h);
    extCloseStream(0, h);                                                            // double close is harmless
    CHECK(extOpenStream(0, "/missing") == nullptr);
    v.fsckClean("streams");
}

static void test_native_symlinks_follow_and_manage_link_identity() {
    Vol v;
    CHECK(v.format("ext4", 16));
    const Bytes payload = pseudoRandom(4096, 177);
    CHECK(putFile(0, "/target.bin", payload));
    CHECK(extCreateSymlink(0, "/file-link", "target.bin"));
    std::string target;
    CHECK(extReadSymlink(0, "/file-link", target));
    CHECK_EQ(target, "target.bin");
    std::vector<std::string> links;
    extListSymlinks(0, "/", links);
    CHECK_EQ(links.size(), 1u);
    CHECK(links[0].rfind("L|", 0) == 0);
    CHECK(links[0].find("|file-link") != std::string::npos);
    CHECK(!has(0, "", "file-link")); // symlinks stay out of normal file scans
    CHECK(getFile(0, "/file-link") == payload); // ordinary reads follow the target
    CHECK_EQ(extGetFileSize(0, "/file-link"), static_cast<int64_t>(payload.size()));

    // Rename and delete operate on the link inode, never the target.
    CHECK(extRenameFile(0, "/file-link", "/renamed-link"));
    CHECK(extReadSymlink(0, "/renamed-link", target));
    CHECK_EQ(target, "target.bin");
    CHECK(extDeleteFile(0, "/renamed-link"));
    CHECK(getFile(0, "/target.bin") == payload);

    CHECK(extCreateDirectory(0, "/subdir"));
    CHECK(putFile(0, "/subdir/inside.txt", Bytes{'o','k'}));
    CHECK(extCreateSymlink(0, "/dir-link", "subdir"));
    links.clear();
    extListSymlinks(0, "/", links);
    CHECK(std::any_of(links.begin(), links.end(), [](const std::string& s) {
        return s.rfind("LD|", 0) == 0 && s.find("|dir-link") != std::string::npos;
    }));
    std::vector<std::string> throughLink;
    extListDirectory(0, "/dir-link", throughLink);
    CHECK_EQ(throughLink.size(), 1u);
    CHECK(throughLink[0].find("inside.txt") != std::string::npos);
    CHECK(extDeleteFile(0, "/dir-link"));
    CHECK(getFile(0, "/subdir/inside.txt") == Bytes({'o','k'}));

    // Broken links remain visible and are not mistaken for regular files.
    const std::string longTarget = std::string(90, 'x') + "/missing-long-target";
    CHECK(extCreateSymlink(0, "/long-link", longTarget));
    CHECK(extReadSymlink(0, "/long-link", target));
    CHECK_EQ(target, longTarget); // exercises the non-inline symlink data blocks

    CHECK(extCreateSymlink(0, "/broken", "missing-target"));
    links.clear();
    extListSymlinks(0, "/", links);
    CHECK(std::any_of(links.begin(), links.end(), [](const std::string& s) {
        return s.find("|broken") != std::string::npos;
    }));
    CHECK_EQ(extGetFileSize(0, "/broken"), -1);

    // Relative targets are confined to the volume root.
    CHECK(!extCreateSymlink(0, "/escape", "../../outside"));
    CHECK(extCreateDirectory(0, "/subdir/nested"));
    CHECK(extCreateSymlink(0, "/subdir/nested/up", "../../target.bin"));
    CHECK(getFile(0, "/subdir/nested/up") == payload);

    // "Inside the volume" is judged from where the link PHYSICALLY lives, not from the path it was reached by.
    // A folder link makes a path shallower or deeper than it reads; both directions must be handled.
    CHECK(extCreateSymlink(0, "/up", "."));                                          // a folder link back to the root
    CHECK(!extCreateSymlink(0, "/up/up/up/esc", "../../../x"));                      // reads 3 deep, is 0 deep: would leave the volume
    CHECK(!extCreateSymlink(0, "/up/esc", "../x"));
    CHECK(extCreateSymlink(0, "/up/up/stay", "x"));                                  // staying inside is still fine
    CHECK(extCreateSymlink(0, "/deep-link", "subdir/nested"));                       // reads 1 deep, is 2 deep
    CHECK(extCreateSymlink(0, "/deep-link/up2", "../../target.bin"));                // legitimate: lands on /target.bin
    CHECK(getFile(0, "/deep-link/up2") == payload);
    CHECK(!extCreateSymlink(0, "/deep-link/up3", "../../../target.bin"));            // one too many from the real depth
    CHECK(extDeleteFile(0, "/up"));
    CHECK(extDeleteFile(0, "/deep-link"));

    // A cycle is refused by the filesystem path resolver instead of hanging.
    CHECK(extCreateSymlink(0, "/loop-a", "loop-b"));
    CHECK(extCreateSymlink(0, "/loop-b", "loop-a"));
    CHECK_EQ(extGetFileSize(0, "/loop-a"), -1);
    v.fsckClean("native symlinks");
}

static void test_read_only_mount_changes_nothing() {
    Vol v;
    CHECK(v.format("ext4", 16));
    CHECK(extCreateDirectory(0, "/d"));
    CHECK(putFile(0, "/d/f", pseudoRandom(20000, 121)));
    v.closeFs();
    fflush(g_images[0]);
    const uint64_t before = hashHostFile(v.path);

    volumes[0].readOnly = true;
    CHECK(v.mount());
    CHECK(getFile(0, "/d/f") == pseudoRandom(20000, 121));   // reading works
    CHECK(!extCreateDirectory(0, "/new"));
    CHECK(!putFile(0, "/d/f", pseudoRandom(10, 122)));
    CHECK(!putFile(0, "/d/g", pseudoRandom(10, 123)));
    CHECK(!extRenameFile(0, "/d/f", "/d/h"));
    CHECK(!extDeleteFile(0, "/d/f"));
    CHECK(!extSetLastModifiedTime(0, "/d/f", 1600000000));
    v.closeFs();
    fflush(g_images[0]);
    CHECK_EQ(hashHostFile(v.path), before);                  // not a single byte of the image changed
    volumes[0].readOnly = false;
    CHECK(v.mount());
    CHECK(getFile(0, "/d/f") == pseudoRandom(20000, 121));
    v.fsckClean("read-only session");
}

// ---- USB write-back -----------------------------------------------------------------
// With a USB source, the filesystem's writes sit in volumes[].usbCache until they are
// flushed. extIoFlush used to return success without flushing, so libext2fs believed its
// metadata was durable while it was still pending. These pin that libext2fs's own flush
// request (io_channel_flush -> extIoFlush) reaches the device, and that a device failure
// comes back as an error with the bytes still pending for a retry.
static void test_usb_io_flush_reaches_the_device() {
    Vol v;
    CHECK(v.format("ext4", 8));
    VolumeState& vs = volumes[0];
    g_usbDevice[0].reset(8u << 20);
    vs.isUsbSource = true;

    const uint64_t kFirst = 4096 * 5, kSecond = 4096 * 9, kThird = 4096 * 13;
    const Bytes first(512, 0xA7), second(512, 0x5C), third(512, 0x3E);

    // Healthy device: pending bytes are written and the device barrier is issued.
    CHECK(vs.usbCache.write(0, kFirst, first.data(), first.size()));
    CHECK_EQ(g_usbDevice[0].media[kFirst], 0);   // only pending in the cache so far
    const int syncsBefore = g_usbDevice[0].syncCalls;
    CHECK_EQ(io_channel_flush(vs.extFs->io), 0);
    CHECK_EQ(g_usbDevice[0].media[kFirst], 0xA7);
    CHECK(g_usbDevice[0].syncCalls > syncsBefore);

    // Device refuses the data: the flush reports it and the bytes stay pending...
    CHECK(vs.usbCache.write(0, kSecond, second.data(), second.size()));
    g_usbDevice[0].refuseWrites = true;
    CHECK(io_channel_flush(vs.extFs->io) != 0);
    CHECK_EQ(g_usbDevice[0].media[kSecond], 0);
    // ...so a retry after the device recovers persists them.
    g_usbDevice[0].refuseWrites = false;
    CHECK_EQ(io_channel_flush(vs.extFs->io), 0);
    CHECK_EQ(g_usbDevice[0].media[kSecond], 0x5C);

    // Data written but the device-level barrier fails: still an error, not success.
    CHECK(vs.usbCache.write(0, kThird, third.data(), third.size()));
    g_usbDevice[0].refuseSync = true;
    CHECK(io_channel_flush(vs.extFs->io) != 0);
    g_usbDevice[0].refuseSync = false;
    CHECK_EQ(io_channel_flush(vs.extFs->io), 0);
    CHECK_EQ(g_usbDevice[0].media[kThird], 0x3E);

    vs.isUsbSource = false;
    vs.usbCache.clear();
}

// Every mutating operation ends in ext2fs_flush(), and on a USB source that reaches the device barrier
// through extIoFlush. The operations used to ignore ext2fs_flush()'s result and report success, so a
// refused barrier looked exactly like a durable write to the caller. They must now report the failure
// (the in-memory change stays in place; the point is that the caller is not told it is safe on the device).
static void test_mutations_report_a_failed_usb_flush() {
    Vol v;
    CHECK(v.format("ext4", 16));
    VolumeState& vs = volumes[0];
    g_usbDevice[0].reset(16u << 20);
    vs.isUsbSource = true;
    CHECK(extCreateDirectory(0, "/d"));
    CHECK(putFile(0, "/seed", pseudoRandom(3000, 5)));
    CHECK(putFile(0, "/victim", pseudoRandom(100, 6)));

    g_usbDevice[0].refuseSync = true;
    const int syncsBefore = g_usbDevice[0].syncCalls;
    CHECK(!putFile(0, "/w", pseudoRandom(100, 7)));                    // extWriteFileChunk
    CHECK(!extCreateDirectory(0, "/e"));                               // extCreateDirectory
    CHECK(!extRenameFile(0, "/seed", "/seed2"));                       // extRenameFile
    CHECK(!extSetLastModifiedTime(0, "/seed2", 1600000000));           // extSetLastModifiedTime
    CHECK(!extCopyFile(0, "/seed2", 0, "/seed-copy"));                 // extCopyFile
    CHECK(!extDeleteFile(0, "/victim"));                               // extDeleteFile
    CHECK(g_usbDevice[0].syncCalls > syncsBefore);                     // the barrier was really attempted

    // Device recovered: the same kinds of operation succeed again.
    g_usbDevice[0].refuseSync = false;
    CHECK(putFile(0, "/ok", pseudoRandom(100, 8)));
    CHECK(extCreateDirectory(0, "/ok-dir"));
    CHECK(extRenameFile(0, "/ok", "/ok2"));
    CHECK(extSetLastModifiedTime(0, "/ok2", 1600000000));
    CHECK(extCopyFile(0, "/ok2", 0, "/ok-copy"));
    CHECK(extDeleteFile(0, "/ok-copy"));

    vs.isUsbSource = false;
    vs.usbCache.clear();
    v.fsckClean("failed USB flush");
}
// Locking tears the filesystem down. extFlushForLock() is the non-consuming first half (a failure must
// leave the volume untouched and usable) and extUnmount() the consuming second half (a failure must be
// reported, and with keepOnFailure the still-valid filesystem must stay in volumes[].extFs for a retry,
// because libext2fs' ext2fs_close() returns before freeing it on error). Both used to ignore every
// libext2fs result, so a failed flush became an ordinary successful lock.
static void test_lock_flush_and_unmount_report_failures_and_keep_state() {
    Vol v;
    CHECK(v.format("ext4", 16));
    VolumeState& vs = volumes[0];
    g_usbDevice[0].reset(16u << 20);
    vs.isUsbSource = true;
    const Bytes data = pseudoRandom(5000, 31);
    CHECK(putFile(0, "/f", data));
    CHECK(extFlushForLock(0));                        // healthy device

    // Device barrier refused: the flush reports it and nothing was torn down.
    g_usbDevice[0].refuseSync = true;
    CHECK(!extFlushForLock(0));
    CHECK(vs.extFs != nullptr);
    CHECK(getFile(0, "/f") == data);                  // the volume is still fully usable

    // A stream is open when the lock arrives. keepOnFailure: refused, filesystem kept, retry possible.
    CHECK(extOpenStream(0, "/f") != nullptr);
    CHECK_EQ(vs.openExtStreams.size(), static_cast<size_t>(1));
    CHECK(!extUnmount(0, true));
    CHECK(vs.extFs != nullptr);
    g_usbDevice[0].refuseSync = false;                // device recovered: the same call now succeeds
    CHECK(extUnmount(0, true));
    CHECK(vs.extFs == nullptr);
    CHECK(vs.openExtStreams.empty());

    // Without keepOnFailure (every other caller) the filesystem is always released, failure or not.
    CHECK(v.mount());
    g_usbDevice[0].refuseSync = true;
    CHECK(!extUnmount(0, false));
    CHECK(vs.extFs == nullptr);
    g_usbDevice[0].refuseSync = false;

    // A read-only mount has nothing to flush and must never be written.
    vs.isUsbSource = false;
    vs.usbCache.clear();
    volumes[0].readOnly = true;
    CHECK(v.mount());
    CHECK(extFlushForLock(0));
    CHECK(extUnmount(0, true));
    volumes[0].readOnly = false;

    CHECK(v.mount());
    CHECK(getFile(0, "/f") == data);
    v.fsckClean("lock flush/unmount");
}
// flushVolumeBacking() is the one definition of "everything below the filesystem is durable" shared by
// FatFs' CTRL_SYNC, ntfsSync and the lock path. The USB cache and the fd write-behind buffer both keep
// acknowledged bytes after a failed flush -- but VolumeState::reset() drops them, so a caller that
// ignored the result and then reset lost data. Real UsbBlockCache / FdWriteBuffer here; the failing
// "device" is the fake USB device and an RLIMIT_FSIZE ceiling (EFBIG) on a real fd.
static void test_backing_flush_reports_failures_and_keeps_the_bytes() {
    VolumeState& vs = volumes[0];
    const Bytes px(512, 0x42);

    // USB: a refused barrier is reported, the bytes stay pending, a retry persists them.
    g_usbDevice[0].reset(1u << 20);
    vs.isUsbSource = true;
    CHECK(vs.usbCache.write(0, 4096, px.data(), px.size()));
    g_usbDevice[0].refuseSync = true;
    CHECK(!flushVolumeBacking(vs, 0));
    g_usbDevice[0].refuseSync = false;
    CHECK(flushVolumeBacking(vs, 0));
    CHECK_EQ(g_usbDevice[0].media[4096], 0x42);
    vs.isUsbSource = false;
    vs.usbCache.clear();

    // fd write-behind: a failed flush is reported (the old ntfsSync/unmountVolume dropped this result),
    // the buffer keeps the bytes, and a retry after the failure clears persists them.
    char path[] = "/tmp/ve_backing_flushXXXXXX";
    const int fd = mkstemp(path);
    CHECK(fd >= 0);
    if (fd < 0) return;
    unlink(path);
    vs.fd = fd;
    CHECK(vs.fdWriteBuffer.write(fd, 4096, px.data(), px.size()));
    std::signal(SIGXFSZ, SIG_IGN);
    struct rlimit saved;
    getrlimit(RLIMIT_FSIZE, &saved);
    struct rlimit tight = {1024, saved.rlim_max};
    setrlimit(RLIMIT_FSIZE, &tight);
    CHECK(!flushVolumeBacking(vs, 0));
    setrlimit(RLIMIT_FSIZE, &saved);
    CHECK(flushVolumeBacking(vs, 0));
    unsigned char b = 0;
    CHECK_EQ(pread(fd, &b, 1, 4096), 1);
    CHECK_EQ(b, 0x42);
    vs.fdWriteBuffer.reset();
    vs.fd = -1;
    close(fd);

    CHECK(flushVolumeBacking(vs, 0));   // no backing store to flush: nothing to report
}

// ---- Growing the file system after the container was expanded ------------------------
// Extends the image file by [addMiB] (zeros, or random bytes to mimic a quick expand whose new area
// decrypts to garbage), re-reads the device size, then runs the production grow.
static bool extendImage(Vol& v, uint64_t addMiB, bool garbage) {
    VolumeState& vs = volumes[v.id];
    if (vs.extFs) { ext2fs_flush(vs.extFs); }
    fflush(g_images[v.id]);
    fseeko(g_images[v.id], 0, SEEK_END);
    const uint64_t old = static_cast<uint64_t>(ftello(g_images[v.id]));
    const std::string cmd = "truncate -s " + std::to_string(old + addMiB * 1048576) + " '" + v.path + "'";
    if (std::system(cmd.c_str()) != 0) return false;
    if (garbage) {
        const Bytes noise = pseudoRandom(1048576, 99);
        for (uint64_t i = 0; i < addMiB; ++i) {
            fseeko(g_images[v.id], static_cast<off_t>(old + i * 1048576), SEEK_SET);
            fwrite(noise.data(), 1, noise.size(), g_images[v.id]);
        }
        fflush(g_images[v.id]);
    }
    fseeko(g_images[v.id], 0, SEEK_END);
    vs.dataAreaLengthBytes = static_cast<uint64_t>(ftello(g_images[v.id]));
    return true;
}

static void growAndVerify(Vol& v, uint64_t addMiB, bool garbage, const char* what, bool fillFirst) {
    std::vector<std::pair<std::string, Bytes>> files;
    for (int i = 0; i < 6; ++i) {
        files.push_back({"/f" + std::to_string(i), pseudoRandom(150000 + i * 40000, 7 + i)});
        CHECK(putFile(v.id, files.back().first, files.back().second));
    }
    CHECK(extCreateDirectory(v.id, "/dir"));
    CHECK(putFile(v.id, "/dir/inner", pseudoRandom(70000, 5)));
    if (fillFirst) {   // fill the fs until a write fails: the usual reason to expand
        for (int i = 0; i < 4000; ++i) {
            if (!putFile(v.id, "/fill" + std::to_string(i), pseudoRandom(262144, 100 + i))) break;
        }
        CHECK(freeBytes(v.id) < 1048576);
    }
    const uint64_t totalBefore = [&] { uint64_t t = 0, f = 0; extGetSpaceInfo(v.id, t, f); return t; }();
    CHECK(v.fsckClean(what));
    CHECK(extendImage(v, addMiB, garbage));
    CHECK(extGrowToFit(v.id) == FsGrowStatus::kGrown);
    uint64_t totalAfter = 0, freeAfter = 0;
    extGetSpaceInfo(v.id, totalAfter, freeAfter);
    CHECK(totalAfter >= totalBefore + (addMiB - 2) * 1048576);
    CHECK(freeAfter >= (addMiB - 4) * 1048576 / 2);
    for (const auto& f : files) CHECK(getFile(v.id, f.first) == f.second);
    CHECK(getFile(v.id, "/dir/inner") == pseudoRandom(70000, 5));
    CHECK(v.fsckClean((std::string(what) + " after grow").c_str()));
    // The new space is really usable, to the last megabyte.
    CHECK(putFile(v.id, "/big_after_grow", pseudoRandom(static_cast<size_t>((addMiB / 2) * 1048576), 3)));
    CHECK(getFile(v.id, "/big_after_grow") == pseudoRandom(static_cast<size_t>((addMiB / 2) * 1048576), 3));
    CHECK(extGrowToFit(v.id) == FsGrowStatus::kAlreadyFills);
    CHECK(v.fsckClean((std::string(what) + " after use").c_str()));
}

static void test_grow_variants_pass_fsck() {
    struct Case { const char* variant; uint64_t mib; uint64_t add; bool garbage; bool full; };
    const Case cases[] = {{"ext2", 16, 40, false, false}, {"ext3", 64, 100, false, false},
                          {"ext4", 16, 40, true, false},  {"ext4", 32, 700, false, false},
                          {"ext4", 16, 64, true, true},   {"ext2", 16, 64, false, true}};
    for (const auto& c : cases) {
        Vol v;
        CHECK(v.format(c.variant, c.mib));
        const std::string what = std::string("grow ") + c.variant + " " + std::to_string(c.mib) + "+" + std::to_string(c.add);
        growAndVerify(v, c.add, c.garbage, what.c_str(), c.full);
    }
}

static void test_grow_images_made_by_system_mkfs() {
    if (!g_haveMkfs) { ++g_skips; std::printf("    SKIP (mkfs.ext4 not on PATH)\n"); return; }
    struct Case { const char* tool; const char* opts; uint64_t mib; uint64_t add; };
    const Case cases[] = {{"mkfs.ext4", "-b 4096", 32, 200},
                          {"mkfs.ext4", "-b 1024", 16, 120},
                          {"mkfs.ext4", "-b 4096 -O ^resize_inode", 32, 300},   // GDT blocks must move
                          {"mkfs.ext4", "-b 1024 -O ^resize_inode -E lazy_itable_init=1", 8, 300},
                          {"mkfs.ext4", "-b 4096 -O ^flex_bg,^resize_inode", 32, 400},
                          {"mkfs.ext4", "-b 4096 -O 64bit,metadata_csum", 32, 200},
                          {"mkfs.ext3", "-b 4096", 32, 150},
                          {"mkfs.ext2", "-b 2048", 16, 90}};
    for (const auto& c : cases) {
        Vol v;
        CHECK(v.mkfs(c.tool, c.opts, c.mib));
        const std::string what = std::string("grow ") + c.tool + " " + c.opts;
        growAndVerify(v, c.add, true, what.c_str(), false);
    }
}

static void test_grow_refusals() {
    Vol v;
    CHECK(v.format("ext4", 16));
    CHECK(extGrowToFit(v.id) == FsGrowStatus::kAlreadyFills);
    CHECK(putFile(v.id, "/a", pseudoRandom(5000, 1)));
    void* stream = extOpenStream(v.id, "/a");
    CHECK(stream != nullptr);
    CHECK(extendImage(v, 8, false));
    CHECK(extGrowToFit(v.id) == FsGrowStatus::kBusy);     // an open stream pins the handle
    extCloseStream(v.id, stream);
    volumes[v.id].extFs->super->s_state &= ~EXT2_VALID_FS;
    CHECK(extGrowToFit(v.id) == FsGrowStatus::kNeedsCheck);
    volumes[v.id].extFs->super->s_state |= EXT2_VALID_FS;
    volumes[v.id].readOnly = true;
    CHECK(extGrowToFit(v.id) == FsGrowStatus::kFailed);
    volumes[v.id].readOnly = false;
    CHECK(extGrowToFit(v.id) == FsGrowStatus::kGrown);
    CHECK(v.fsckClean("refusals then grow"));
}

// ---- Check & Repair ----------------------------------------------------------------
static std::vector<std::string> g_repairLog;
static FsRepairLog repairLog() {
    g_repairLog.clear();
    return [](const std::string& line) { g_repairLog.push_back(line); };
}
static void printRepairLog() {
    for (const auto& line : g_repairLog) std::printf("      | %s\n", line.c_str());
}
#define CHECK_HEALTH(expr, expected)                 \
    do {                                             \
        const FsHealth health_ = (expr);             \
        CHECK(health_ == (expected));                \
        if (health_ != (expected)) printRepairLog(); \
    } while (0)

// Damages the image behind the backend's back, the way a crash or a bad sector would.
static bool debugfs(Vol& v, const std::string& commands) {
    v.closeFs();
    fflush(g_images[v.id]);
    const std::string script = g_tmp + "/debugfs.cmds";
    const std::string text = commands + "\n";  // never empty
    writeHostFile(script, Bytes(text.begin(), text.end()));
    const std::string cmd = "debugfs -w -f '" + script + "' '" + v.path + "' >/dev/null 2>&1";
    const bool ran = std::system(cmd.c_str()) == 0;
    v.attach();
    return v.mount() && ran;
}
static uint64_t imageHash(Vol& v) {
    fflush(g_images[v.id]);
    return hashHostFile(v.path);
}
static blk64_t blockOf(Vol& v, const std::string& path, blk64_t logical) {
    const ext2_ino_t ino = inoOf(v.id, path);
    blk64_t physical = 0;
    if (!ino || ext2fs_bmap2(volumes[v.id].extFs, ino, nullptr, nullptr, 0, logical, nullptr, &physical) != 0) return 0;
    return physical;
}
// Content of the recovered entry that was inode [ino].
static std::string recovered(ext2_ino_t ino) { return "/lost+found/#" + std::to_string(ino); }

static void test_repair_leaves_healthy_volumes_byte_identical() {
    struct Case { const char* tool; const char* opts; uint64_t mib; bool appWrites; };
    // bigalloc and quota images are filled by mke2fs -d: the app's own writes keep neither up to date.
    const Case cases[] = {{"mkfs.ext2", "", 32, true},
                          {"mkfs.ext3", "", 32, true},
                          {"mkfs.ext4", "", 64, true},
                          {"mkfs.ext4", "-b 1024", 64, true},
                          {"mkfs.ext4", "-O ^metadata_csum,uninit_bg", 300, true},
                          {"mkfs.ext4", "-O bigalloc -C 16384", 300, false},
                          {"mkfs.ext4", "-O quota,project -I 256", 64, false},
                          {"mkfs.ext4", "-O mmp", 64, false},
                          {"mkfs.ext4", "-O meta_bg,^resize_inode", 300, true},
                          {"mkfs.ext4", "-O orphan_file", 64, true},
                          {"mkfs.ext4", "-O inline_data", 64, false},
                          {"mkfs.ext4", "-O ea_inode", 64, true},
                          {"mkfs.ext4", "", 600, true}};
    const std::string tree = g_tmp + "/tree";
    (void)!std::system(("mkdir -p '" + tree + "/docs/sub'; head -c 300000 /dev/urandom > '" + tree +
                        "/docs/a.bin'; head -c 10 /dev/urandom > '" + tree + "/docs/sub/tiny'; ln -sf docs/a.bin '" +
                        tree + "/link'; ln -f '" + tree + "/docs/a.bin' '" + tree + "/docs/sub/hard'").c_str());
    for (const auto& c : cases) {
        Vol v;
        const std::string what = std::string(c.tool) + " " + c.opts;
        const std::string opts = std::string(c.opts) + (c.appWrites ? "" : " -d '" + tree + "'");
        if (!v.mkfs(c.tool, opts.c_str(), c.mib)) {
            std::printf("    SKIP healthy case %s\n", what.c_str());
            ++g_skips;
            continue;
        }
        if (std::string(c.opts).find("quota") != std::string::npos) {  // mke2fs -d leaves the usage counts stale
            v.closeFs();
            fflush(g_images[0]);
            (void)!std::system(("e2fsck -fy '" + v.path + "' >/dev/null 2>&1").c_str());
            v.attach();
            CHECK(v.mount());
        }
        if (c.appWrites) {
            CHECK(extCreateDirectory(0, "/docs"));
            CHECK(extCreateDirectory(0, "/docs/sub"));
            CHECK(putFile(0, "/docs/a.bin", pseudoRandom(300000, 1)));
            CHECK(putFile(0, "/docs/sub/b.bin", pseudoRandom(5000, 2)));
            CHECK(putFile(0, "/docs/tiny", pseudoRandom(10, 3)));
            CHECK(extCreateSymlink(0, "/short-link", "docs/a.bin"));
            CHECK(extCreateSymlink(0, "/long-link", std::string(200, 'x')));
            CHECK(extRenameFile(0, "/docs/tiny", "/tiny-moved"));
            CHECK(extRenameFile(0, "/short-link", "/docs/sub/short-link"));
            CHECK(extCreateDirectory(0, "/empty"));
            CHECK(extRenameFile(0, "/empty", "/docs/sub/empty"));
            CHECK(debugfs(v, "ea_set /docs/a.bin user.note " + std::string(600, 'n') + "\n"));
        }
        CHECK(v.fsckClean(what.c_str()));
        const uint64_t before = imageHash(v);
        const FsHealth checked = extCheckVolume(0, repairLog());
        CHECK(checked == FsHealth::kClean);
        if (checked != FsHealth::kClean) { std::printf("    case: %s\n", what.c_str()); printRepairLog(); }
        CHECK_HEALTH(extRepairVolume(0, repairLog()), FsHealth::kClean);
        CHECK(imageHash(v) == before);
    }
}

static void test_repair_reconnects_lost_files_and_folders() {
    struct Case { const char* tool; const char* opts; };
    const Case cases[] = {{"mkfs.ext2", ""}, {"mkfs.ext4", ""}, {"mkfs.ext4", "-b 1024"},
                          {"mkfs.ext4", "-O ^metadata_csum,uninit_bg"}};
    for (const auto& c : cases) {
        Vol v;
        CHECK(v.mkfs(c.tool, c.opts, 300));
        CHECK(extCreateDirectory(0, "/docs"));
        CHECK(extCreateDirectory(0, "/docs/sub"));
        CHECK(extCreateDirectory(0, "/docs/sub/deeper"));
        CHECK(putFile(0, "/docs/a.bin", pseudoRandom(300000, 11)));
        CHECK(putFile(0, "/docs/sub/b.bin", pseudoRandom(5000, 12)));
        CHECK(putFile(0, "/docs/sub/deeper/c.bin", pseudoRandom(70000, 13)));
        CHECK(putFile(0, "/photo.bin", pseudoRandom(120000, 14)));
        const ext2_ino_t docs = inoOf(0, "/docs"), sub = inoOf(0, "/docs/sub"), photo = inoOf(0, "/photo.bin");
        // Remove names only: the inodes stay allocated, as after a lost directory block.
        CHECK(debugfs(v, "unlink /docs/sub\nunlink /docs\nunlink /photo.bin\n"));
        const uint64_t before = imageHash(v);
        CHECK_HEALTH(extCheckVolume(0, repairLog()), FsHealth::kRepairable);
        CHECK(imageHash(v) == before);  // checking never writes
        CHECK_HEALTH(extRepairVolume(0, repairLog()), FsHealth::kClean);
        CHECK(getFile(0, recovered(docs) + "/a.bin") == pseudoRandom(300000, 11));
        CHECK(getFile(0, recovered(sub) + "/b.bin") == pseudoRandom(5000, 12));
        CHECK(getFile(0, recovered(sub) + "/deeper/c.bin") == pseudoRandom(70000, 13));
        CHECK(getFile(0, recovered(photo)) == pseudoRandom(120000, 14));
        CHECK_EQ(dotdotOf(0, recovered(docs)), inoOf(0, "/lost+found"));
        const std::string what = std::string("reconnect ") + c.tool + " " + c.opts;
        CHECK(v.fsckClean(what.c_str()));
    }
}

static void test_repair_reconnects_more_files_than_lost_found_holds() {
    for (const bool indexed : {false, true}) {
        Vol v;
        CHECK(v.mkfs("mkfs.ext4", "-b 1024", 64));
        CHECK(extCreateDirectory(0, "/bulk"));
        if (indexed) {
            // e2fsck -D breaks mke2fs's preallocated lost+found, so index another folder and give it that name.
            CHECK(extCreateDirectory(0, "/indexed"));
            for (int i = 0; i < 120; ++i) CHECK(putFile(0, "/indexed/kept" + std::to_string(i), pseudoRandom(10, i)));
            v.closeFs();
            fflush(g_images[0]);
            const std::string cmd = "e2fsck -fyD '" + v.path + "' >/dev/null 2>&1";
            (void)!std::system(cmd.c_str());
            v.attach();
            CHECK(v.mount());
            CHECK(debugfs(v, "rmdir lost+found\nln indexed lost+found\nunlink indexed\n"));
            CHECK(v.fsckClean("indexed lost+found before repair"));
            struct ext2_inode inode{};
            CHECK(ext2fs_read_inode(volumes[0].extFs, inoOf(0, "/lost+found"), &inode) == 0);
            CHECK((inode.i_flags & EXT2_INDEX_FL) != 0);
        }
        std::string commands;
        std::vector<ext2_ino_t> inodes;
        for (int i = 0; i < 300; ++i) {
            const std::string path = "/bulk/file" + std::to_string(i);
            CHECK(putFile(0, path, pseudoRandom(64 + i, 100 + i)));
            inodes.push_back(inoOf(0, path));
            commands += "unlink " + path + "\n";
        }
        CHECK(debugfs(v, commands));
        CHECK_HEALTH(extRepairVolume(0, repairLog()), FsHealth::kClean);
        for (int i = 0; i < 300; ++i) CHECK(getFile(0, recovered(inodes[i])) == pseudoRandom(64 + i, 100 + i));
        CHECK(v.fsckClean(indexed ? "reconnect into an indexed lost+found" : "reconnect 300 files"));
    }
}

// Regression: the old repair deleted anything dated more than a year ahead (a whole tree for a folder) and any
// file longer than the volume, then freed it.
static void test_repair_keeps_files_with_unusual_metadata() {
    Vol v;
    CHECK(v.format("ext4", 64));
    CHECK(extCreateDirectory(0, "/camera"));
    CHECK(putFile(0, "/camera/shot.bin", pseudoRandom(90000, 21)));
    CHECK(putFile(0, "/sparse.bin", pseudoRandom(100, 22)));
    CHECK(extTruncateFile(0, "/sparse.bin", 1ull << 30));
    const uint64_t farFuture = 4102444800ull;  // year 2100
    CHECK(extSetLastModifiedTime(0, "/camera/shot.bin", farFuture));
    CHECK(extSetLastModifiedTime(0, "/camera", farFuture));
    v.fsckClean("unusual metadata");
    const uint64_t before = imageHash(v);
    CHECK_HEALTH(extCheckVolume(0, repairLog()), FsHealth::kClean);
    CHECK_HEALTH(extRepairVolume(0, repairLog()), FsHealth::kClean);
    CHECK(imageHash(v) == before);
    CHECK(getFile(0, "/camera/shot.bin") == pseudoRandom(90000, 21));
    CHECK(has(0, "", "sparse.bin"));
}

static void test_repair_recovers_the_contents_of_a_damaged_folder() {
    for (const char* opts : {"", "-O ^metadata_csum"}) {
        Vol v;
        CHECK(v.mkfs("mkfs.ext4", opts, 64));
        CHECK(extCreateDirectory(0, "/keep"));
        CHECK(extCreateDirectory(0, "/broken"));
        CHECK(extCreateDirectory(0, "/broken/inner"));
        CHECK(putFile(0, "/keep/k.bin", pseudoRandom(5000, 31)));
        CHECK(putFile(0, "/broken/a.bin", pseudoRandom(80000, 32)));
        CHECK(putFile(0, "/broken/inner/b.bin", pseudoRandom(9000, 33)));
        const ext2_ino_t a = inoOf(0, "/broken/a.bin"), inner = inoOf(0, "/broken/inner");
        const uint32_t blockSize = volumes[0].extFs->blocksize;
        const blk64_t block = blockOf(v, "/broken", 0);
        CHECK(block != 0);
        v.closeFs();
        const Bytes noise = pseudoRandom(blockSize, 34);
        CHECK(disk_write(0, noise.data(), block * (blockSize / 512), blockSize / 512) == RES_OK);
        v.attach();
        CHECK(v.mount());

        CHECK_HEALTH(extCheckVolume(0, repairLog()), FsHealth::kNeedsExternalTool);
        CHECK_HEALTH(extRepairVolume(0, repairLog()), FsHealth::kNeedsExternalTool);
        CHECK(getFile(0, recovered(a)) == pseudoRandom(80000, 32));
        CHECK(getFile(0, recovered(inner) + "/b.bin") == pseudoRandom(9000, 33));
        CHECK(getFile(0, "/keep/k.bin") == pseudoRandom(5000, 31));
        CHECK(has(0, "", "broken"));  // the damaged folder itself is left for e2fsck
        // A full checker run afterwards keeps what was recovered.
        v.closeFs();
        fflush(g_images[0]);
        const std::string cmd = "e2fsck -fy '" + v.path + "' >/dev/null 2>&1";
        (void)!std::system(cmd.c_str());
        v.attach();
        CHECK(v.mount());
        CHECK(getFile(0, recovered(a)) == pseudoRandom(80000, 32));
        CHECK(getFile(0, recovered(inner) + "/b.bin") == pseudoRandom(9000, 33));
    }
}

static void test_repair_protects_data_marked_as_free() {
    Vol v;
    CHECK(v.format("ext4", 64));
    CHECK(putFile(0, "/a.bin", pseudoRandom(200000, 41)));
    const blk64_t first = blockOf(v, "/a.bin", 0);
    CHECK(first != 0);
    CHECK(debugfs(v, "freeb " + std::to_string(first) + " 20\nfreei /a.bin\n"));
    CHECK_HEALTH(extCheckVolume(0, repairLog()), FsHealth::kRepairable);
    CHECK_HEALTH(extRepairVolume(0, repairLog()), FsHealth::kClean);
    CHECK(v.fsckClean("blocks and inode marked free"));
    for (int i = 0; i < 20; ++i) CHECK(putFile(0, "/new" + std::to_string(i), pseudoRandom(100000, 50 + i)));
    CHECK(getFile(0, "/a.bin") == pseudoRandom(200000, 41));
}

static void test_repair_returns_lost_free_space() {
    Vol v;
    CHECK(v.format("ext4", 64));
    CHECK(putFile(0, "/a.bin", pseudoRandom(100000, 61)));
    const uint64_t freeBefore = freeBytes(0);
    CHECK(debugfs(v, "setb 9000 500\n"));
    CHECK_HEALTH(extCheckVolume(0, repairLog()), FsHealth::kRepairable);
    CHECK_HEALTH(extRepairVolume(0, repairLog()), FsHealth::kClean);
    CHECK_EQ(freeBytes(0), freeBefore);
    CHECK(getFile(0, "/a.bin") == pseudoRandom(100000, 61));
    CHECK(v.fsckClean("leaked blocks"));
}

static void test_repair_clears_the_unclean_flag() {
    Vol v;
    CHECK(v.format("ext4", 64));
    CHECK(putFile(0, "/a.bin", pseudoRandom(1000, 62)));
    CHECK(debugfs(v, "ssv state 0\n"));
    CHECK_HEALTH(extCheckVolume(0, repairLog()), FsHealth::kRepairable);
    CHECK_HEALTH(extRepairVolume(0, repairLog()), FsHealth::kClean);
    CHECK((volumes[0].extFs->super->s_state & EXT2_VALID_FS) != 0);
    CHECK(v.fsckClean("unclean flag"));
}

static void test_repair_raises_link_counts_that_are_too_low() {
    Vol v;
    CHECK(v.format("ext4", 64));
    CHECK(putFile(0, "/a.bin", pseudoRandom(50000, 81)));
    CHECK(debugfs(v, "ln /a.bin second-name\n"));  // a second name, link count left at 1
    CHECK_HEALTH(extRepairVolume(0, repairLog()), FsHealth::kClean);
    CHECK_EQ(linksOf(0, "/a.bin"), 2u);
    CHECK(v.fsckClean("under-linked file"));
    CHECK(extDeleteFile(0, "/second-name"));
    CHECK(getFile(0, "/a.bin") == pseudoRandom(50000, 81));
}

// Found by the fuzz test: unnamed AND marked free, the file was invisible and its blocks were "released".
static void test_repair_recovers_a_lost_file_the_bitmap_calls_free() {
    for (const char* tool : {"mkfs.ext2", "mkfs.ext4"}) {
        Vol v;
        CHECK(v.mkfs(tool, "", 64));
        CHECK(putFile(0, "/a.bin", pseudoRandom(20000, 82)));
        const ext2_ino_t ino = inoOf(0, "/a.bin");
        const blk64_t first = blockOf(v, "/a.bin", 0);
        CHECK(debugfs(v, "freeb " + std::to_string(first) + " 3\nunlink /a.bin\nfreei <" + std::to_string(ino) + ">\n"));
        CHECK_HEALTH(extRepairVolume(0, repairLog()), FsHealth::kClean);
        CHECK(getFile(0, recovered(ino)) == pseudoRandom(20000, 82));
        CHECK(v.fsckClean("lost file marked free"));
    }
}

static void test_repair_lowers_link_counts_that_are_too_high() {
    Vol v;
    CHECK(v.format("ext4", 64));
    CHECK(extCreateDirectory(0, "/d"));
    CHECK(putFile(0, "/d/a.bin", pseudoRandom(1000, 83)));
    CHECK(debugfs(v, "sif /d/a.bin links_count 3\nsif /d links_count 7\n"));
    CHECK_HEALTH(extCheckVolume(0, repairLog()), FsHealth::kRepairable);
    CHECK_HEALTH(extRepairVolume(0, repairLog()), FsHealth::kClean);
    CHECK_EQ(linksOf(0, "/d/a.bin"), 1u);
    CHECK_EQ(linksOf(0, "/d"), 2u);
    CHECK(v.fsckClean("surplus links"));
}

// A name inside a lost folder is still a name: it must count before any link count is judged "too high".
static void test_repair_counts_names_inside_lost_folders() {
    Vol v;
    CHECK(v.format("ext4", 64));
    CHECK(extCreateDirectory(0, "/keep"));
    CHECK(extCreateDirectory(0, "/lost"));
    CHECK(putFile(0, "/keep/a.bin", pseudoRandom(30000, 84)));
    const ext2_ino_t lost = inoOf(0, "/lost");
    CHECK(debugfs(v, "ln /keep/a.bin /lost/second\nsif /keep/a.bin links_count 2\nunlink /lost\n"));
    CHECK_HEALTH(extRepairVolume(0, repairLog()), FsHealth::kClean);
    CHECK_EQ(linksOf(0, "/keep/a.bin"), 2u);
    CHECK(v.fsckClean("hard link into a lost folder"));
    CHECK(extDeleteFile(0, recovered(lost) + "/second"));
    CHECK(putFile(0, "/fill", Bytes(1u << 20, 0x5A)));
    CHECK(getFile(0, "/keep/a.bin") == pseudoRandom(30000, 84));
}

static void test_repair_writes_nothing_when_it_cannot_be_safe() {
    {   // The journal has not been replayed: whatever is on disk is stale.
        Vol v;
        CHECK(v.format("ext4", 64));
        CHECK(putFile(0, "/a.bin", pseudoRandom(1000, 71)));
        CHECK(debugfs(v, "unlink /a.bin\nfeature needs_recovery\nssv state 0\n"));
        const uint64_t before = imageHash(v);
        CHECK_HEALTH(extCheckVolume(0, repairLog()), FsHealth::kNeedsExternalTool);
        CHECK_HEALTH(extRepairVolume(0, repairLog()), FsHealth::kNeedsExternalTool);
        CHECK(imageHash(v) == before);
    }
    {   // One file's block list is garbage: "nothing uses this block" cannot be known.
        Vol v;
        CHECK(v.mkfs("mkfs.ext2", "-b 1024", 32));
        CHECK(putFile(0, "/big.bin", pseudoRandom(100000, 72)));
        CHECK(putFile(0, "/lost.bin", pseudoRandom(100, 73)));
        CHECK(debugfs(v, "sif /big.bin block[IND] 99999999\nunlink /lost.bin\n"));
        const uint64_t before = imageHash(v);
        CHECK_HEALTH(extRepairVolume(0, repairLog()), FsHealth::kNeedsExternalTool);
        CHECK(imageHash(v) == before);
    }
    {
        Vol v;
        CHECK(v.format("ext4", 64));
        CHECK(putFile(0, "/a.bin", pseudoRandom(1000, 74)));
        CHECK(debugfs(v, "unlink /a.bin\n"));
        volumes[0].readOnly = true;
        const uint64_t before = imageHash(v);
        CHECK_HEALTH(extRepairVolume(0, repairLog()), FsHealth::kNeedsExternalTool);
        CHECK(imageHash(v) == before);
        volumes[0].readOnly = false;
    }
}

// The guarantee that matters, on randomly damaged volumes: every file that could be read before a repair reads the
// same after it -- also after the recovered files are deleted again and the free space is overwritten.
static void collectFiles(const std::string& dir, int depth, std::vector<std::pair<std::string, Bytes>>& out) {
    if (depth > 6) return;
    for (const auto& entry : list(0, dir)) {
        const std::string path = dir + "/" + entry.name;
        if (entry.isDir) collectFiles(path, depth + 1, out);
        else if (entry.size <= (1u << 20)) out.emplace_back(path, getFile(0, path));
    }
}
static void deleteTree(const std::string& dir, int depth) {
    if (depth > 6) return;
    for (const auto& entry : list(0, dir)) {
        const std::string path = dir + "/" + entry.name;
        if (entry.isDir) deleteTree(path, depth + 1);
        extDeleteFile(0, path);
    }
}

static int g_fuzzSeeds = 40;

static void test_fuzzed_damage_never_costs_a_readable_file() {
    int wrote = 0, refused = 0;
    for (int seed = 1; seed <= g_fuzzSeeds; ++seed) {
        Vol v;
        const char* opts = seed % 3 == 0 ? "" : seed % 3 == 1 ? "-O ^metadata_csum" : "-b 1024 -O ^metadata_csum";
        CHECK(v.mkfs(seed % 5 == 0 ? "mkfs.ext2" : "mkfs.ext4", seed % 5 == 0 ? "" : opts, 32));
        const Bytes noise = pseudoRandom(4096, seed);
        size_t at = 0;
        auto rnd = [&](uint32_t below) {
            const uint32_t r = noise[at % 4096] | (noise[(at + 1) % 4096] << 8) | (noise[(at + 2) % 4096] << 16);
            at += 3;
            return r % below;
        };
        std::vector<std::string> dirs{""};
        std::vector<std::string> paths;
        for (int i = 0; i < 20; ++i) {
            const std::string path = dirs[rnd(static_cast<uint32_t>(dirs.size()))] + "/n" + std::to_string(i);
            if (rnd(4) == 0) {
                if (extCreateDirectory(0, path)) dirs.push_back(path);
            } else {
                putFile(0, path, pseudoRandom(rnd(60000), seed * 100 + i));
                paths.push_back(path);
            }
        }
        ext2_filsys fs = volumes[0].extFs;
        std::string commands;
        for (int hits = 1 + static_cast<int>(rnd(3)); hits > 0 && !paths.empty(); --hits) {
            const std::string victim = paths[rnd(static_cast<uint32_t>(paths.size()))];
            const std::string folder = dirs[rnd(static_cast<uint32_t>(dirs.size()))];
            const blk64_t block = blockOf(v, victim, 0);
            const ext2_ino_t ino = inoOf(0, victim);
            switch (rnd(10)) {
                case 8:
                case 9:  // a second name in another folder, which may then be lost
                    if (ino && !folder.empty()) {
                        commands += "ln " + victim + " " + folder + "/hl" + std::to_string(hits) + "\nsif " + victim +
                                    " links_count 2\n";
                        if (rnd(3) != 0) commands += "unlink " + folder + "\n";
                    }
                    break;
                case 0: commands += "unlink " + victim + "\n"; break;
                case 1: if (!folder.empty()) commands += "unlink " + folder + "\n"; break;
                case 2: if (block) commands += "freeb " + std::to_string(block) + " " + std::to_string(1 + rnd(8)) + "\n"; break;
                case 3: if (ino) commands += "freei <" + std::to_string(ino) + ">\n"; break;
                case 4: commands += "setb " + std::to_string(2000 + rnd(3000)) + " " + std::to_string(1 + rnd(200)) + "\n"; break;
                case 5: if (ino) commands += "sif " + victim + " links_count " + std::to_string(rnd(3)) + "\n"; break;
                case 6: if (ino && block) {  // a second file claims this one's first block
                    const std::string other = paths[rnd(static_cast<uint32_t>(paths.size()))];
                    commands += "sif " + other + " block[0] " + std::to_string(block) + "\n";
                } break;
                default: {  // scribble into a folder's first block
                    const blk64_t dirBlock = folder.empty() ? 0 : blockOf(v, folder, 0);
                    if (dirBlock) {
                        const unsigned per = fs->blocksize / 512;
                        Bytes data(fs->blocksize);
                        fflush(g_images[0]);
                        disk_read(0, data.data(), dirBlock * per, per);
                        for (int i = 0; i < 24; ++i) data[rnd(fs->blocksize)] = static_cast<uint8_t>(rnd(256));
                        disk_write(0, data.data(), dirBlock * per, per);
                    }
                }
            }
        }
        CHECK(debugfs(v, commands));
        std::vector<std::pair<std::string, Bytes>> before;
        collectFiles("", 0, before);

        const FsHealth health = extRepairVolume(0, repairLog());
        v.closeFs();
        v.attach();
        CHECK(v.mount());
        bool intact = true;
        for (const auto& file : before) intact = intact && getFile(0, file.first) == file.second;
        CHECK(intact);
        if (!intact) { std::printf("    seed %d (after repair)\n%s", seed, commands.c_str()); printRepairLog(); continue; }
        if (health != FsHealth::kClean) {
            ++refused;
            continue;
        }
        ++wrote;
        const std::string what = "fuzz seed " + std::to_string(seed);
        if (!v.fsckClean(what.c_str())) { std::printf("%s", commands.c_str()); printRepairLog(); continue; }
        std::vector<std::pair<std::string, Bytes>> recoveredFiles;
        deleteTree("/lost+found", 0);
        putFile(0, "/fill", Bytes(1u << 20, 0xA5));
        for (const auto& file : before) {
            if (file.first.rfind("/lost+found/", 0) != 0) intact = intact && getFile(0, file.first) == file.second;
        }
        CHECK(intact);
        if (!intact) std::printf("    seed %d (after deleting recovered data)\n", seed);
    }
    std::printf("    %d volumes clean after repair, %d left for e2fsck\n", wrote, refused);
}

// ---- Runner -------------------------------------------------------------------------
static void closeAllVolumes() {
    for (int i = 0; i < FF_VOLUMES; ++i) {
        Vol v;
        v.id = i;
        v.closeFs();
        if (g_images[i]) { fclose(g_images[i]); g_images[i] = nullptr; }
    }
}

int main() {
    if (const char* seeds = std::getenv("EXT_FUZZ_SEEDS")) g_fuzzSeeds = std::atoi(seeds);
    if (!makeScratchDir("ext_backend_test")) return 2;
    if (!g_haveFsck) std::printf("NOTE: e2fsck not found; filesystem-consistency checks will be skipped.\n");
    const TestCase tests[] = {
        T(test_format_variants_pass_fsck),
        T(test_format_over_stale_payload_passes_fsck),
        T(test_reformat_over_existing_filesystem_passes_fsck),
        T(test_mounts_images_made_by_system_mkfs),
        T(test_mkdir_rules),
        T(test_names_wire_format_and_limits),
        T(test_chunked_io_roundtrip),
        T(test_write_offset_rules),
        T(test_host_file_roundtrip_overwrite_and_cancel),
        T(test_rename_rules),
        T(test_directory_move_repoints_dotdot),
        T(test_directory_cannot_move_into_itself),
        T(test_delete_rules),
        T(test_writes_refuse_non_regular_targets),
        T(test_large_directory_grows),
        T(test_set_last_modified_time),
        T(test_space_info_tracks_usage),
        T(test_copy_between_and_within_volumes),
        T(test_streams_read_ranges),
        T(test_read_only_mount_changes_nothing),
        T(test_native_symlinks_follow_and_manage_link_identity),
        T(test_usb_io_flush_reaches_the_device),
        T(test_mutations_report_a_failed_usb_flush),
        T(test_lock_flush_and_unmount_report_failures_and_keep_state),
        T(test_backing_flush_reports_failures_and_keeps_the_bytes),
        T(test_grow_variants_pass_fsck),
        T(test_grow_images_made_by_system_mkfs),
        T(test_grow_refusals),
        T(test_failed_transfers_leave_no_damage),
        T(test_in_place_write_changes_the_time),
        T(test_unreadable_folder_is_not_an_empty_one),
        T(test_repair_leaves_healthy_volumes_byte_identical),
        T(test_repair_reconnects_lost_files_and_folders),
        T(test_repair_reconnects_more_files_than_lost_found_holds),
        T(test_repair_keeps_files_with_unusual_metadata),
        T(test_repair_recovers_the_contents_of_a_damaged_folder),
        T(test_repair_protects_data_marked_as_free),
        T(test_repair_returns_lost_free_space),
        T(test_repair_clears_the_unclean_flag),
        T(test_repair_raises_link_counts_that_are_too_low),
        T(test_repair_recovers_a_lost_file_the_bitmap_calls_free),
        T(test_repair_lowers_link_counts_that_are_too_high),
        T(test_repair_counts_names_inside_lost_folders),
        T(test_repair_writes_nothing_when_it_cannot_be_safe),
        T(test_fuzzed_damage_never_costs_a_readable_file),
    };
    return runTests("ext_backend", tests, sizeof(tests) / sizeof(tests[0]), closeAllVolumes);
}