// Host test for filesystems/fat_backend.cpp on RAM disks, against the FatFs commit CMakeLists.txt pins and
// this repo's ffconf.h. Covers the long-name, fixed-root-directory, 8.3 alias, read-only and self-copy cases,
// and that a short source file is never reported as written. Run with run_fat_backend_test.sh.
#include "fat_backend.h"

#include <cstdio>
#include <cstring>
#include <fcntl.h>
#include <mutex>
#include <string>
#include <sys/stat.h>
#include <unistd.h>
#include <vector>

#include "container_utils.h"
#include "diskio.h"
#include "ff.h"
#include "filesystem_paths.h"
#include "io/host_file.h"
#include "volume_state.h"

VolumeState volumes[FF_VOLUMES];
std::mutex slotAllocMutex;
bool CompositeBlockDevice::sync() { return true; }

static std::vector<uint8_t> g_disk[FF_VOLUMES];

extern "C" {
DSTATUS disk_status(BYTE) { return 0; }
DSTATUS disk_initialize(BYTE) { return 0; }
DRESULT disk_read(BYTE d, BYTE* out, LBA_t sector, UINT count) {
    std::memcpy(out, g_disk[d].data() + sector * 512, count * 512ULL);
    return RES_OK;
}
DRESULT disk_write(BYTE d, const BYTE* in, LBA_t sector, UINT count) {
    std::memcpy(g_disk[d].data() + sector * 512, in, count * 512ULL);
    return RES_OK;
}
DRESULT disk_ioctl(BYTE d, BYTE cmd, void* out) {
    if (cmd == GET_SECTOR_COUNT) *static_cast<LBA_t*>(out) = g_disk[d].size() / 512;
    if (cmd == GET_SECTOR_SIZE) *static_cast<WORD*>(out) = 512;
    if (cmd == GET_BLOCK_SIZE) *static_cast<DWORD*>(out) = 1;
    return RES_OK;
}
DWORD get_fattime(void) { return (static_cast<DWORD>(46) << 25) | (1 << 21) | (1 << 16); }
}

static int g_checks = 0, g_failures = 0;
#define CHECK(condition)                                                        \
    do {                                                                        \
        ++g_checks;                                                             \
        if (!(condition)) {                                                     \
            ++g_failures;                                                       \
            std::printf("    FAILED %s:%d: %s\n", __FILE__, __LINE__, #condition); \
        }                                                                       \
    } while (0)

// Formats volume 0 the way containers/container_create.cpp does. rootEntries 0 = what the app uses.
static bool format(uint64_t bytes, BYTE type = FM_FAT | FM_FAT32, UINT rootEntries = 0) {
    static BYTE work[65536];
    f_mount(nullptr, drivePaths[0], 0);
    g_disk[0].assign(bytes, 0);
    MKFS_PARM mp{};
    mp.fmt = static_cast<BYTE>(type | FM_SFD);
    mp.n_fat = type == FM_EXFAT ? 1 : 2;
    mp.n_root = rootEntries ? rootEntries : vc_fat_root_entries(bytes);
    mp.au_size = type == FM_EXFAT ? 0 : vc_fat_cluster_size(bytes);
    if (f_mkfs(drivePaths[0], &mp, work, sizeof work) != FR_OK) return false;
    volumes[0].fatRootDirFull = false;
    return f_mount(&volumes[0].fatfs, drivePaths[0], 1) == FR_OK;
}

static std::vector<std::string> names(const std::string& dir) {
    std::vector<std::string> wire, out;
    CHECK(fatListDirectory(0, dir, wire));
    for (const auto& entry : wire) {
        size_t at = 0;
        for (int i = 0; i < 3; ++i) at = entry.find('|', at) + 1;
        out.push_back(entry.substr(at));
    }
    return out;
}
static bool put(const std::string& path, const std::string& text) {
    return fatWriteFileChunk(0, path, 0, reinterpret_cast<const uint8_t*>(text.data()), text.size());
}
static std::string get(const std::string& path) {
    std::vector<uint8_t> out;
    if (!fatReadFileChunk(0, path, 0, 4096, out)) return "<unreadable>";
    return std::string(out.begin(), out.end());
}
static std::string repeated(const char* unit, int count) {
    std::string out;
    for (int i = 0; i < count; ++i) out += unit;
    return out;
}
static std::string numbered(const char* prefix, int n) {
    char name[64];
    std::snprintf(name, sizeof name, "%s_%06d_from_a_phone.jpg", prefix, n);
    return name;
}

static void longNamesSurviveListing(BYTE type) {
    CHECK(format(64ULL << 20, type));
    // 255 characters is the most a FAT name can have; 3 bytes each in UTF-8.
    const std::string longest = repeated("\xe6\x97\xa5", 251) + ".jpg";
    const std::string cyrillic = repeated("\xd0\x94", 130) + ".password";
    CHECK(put(longest, "a"));
    CHECK(put(cyrillic, "b"));
    const auto listed = names("");
    CHECK(listed.size() == 2);
    for (const auto& name : listed) CHECK(name == longest || name == cyrillic);
    CHECK(get(longest) == "a");
    CHECK(fatDeleteFile(0, longest));
    CHECK(fatDeleteFile(0, cyrillic));
}
static void testLongNamesFat() { longNamesSurviveListing(FM_FAT | FM_FAT32); }
static void testLongNamesExFat() { longNamesSurviveListing(FM_EXFAT); }

static void testRootDirectoryFullIsReported() {
    CHECK(format(32ULL << 20, FM_FAT, 512));  // the root size containers created before this had
    CHECK(fatCreateDirectory(0, "sub"));
    int files = 0;
    while (put(numbered("IMG", files), "x")) ++files;
    CHECK(files > 100 && files < 200);
    CHECK(volumes[0].fatRootDirFull);
    CHECK(!fatCreateDirectory(0, "a folder name much longer than the entries that are left"));
    CHECK(volumes[0].fatRootDirFull);
    CHECK(!fatRenameFile(0, numbered("IMG", 0), repeated("longer ", 8) + ".jpg"));
    CHECK(volumes[0].fatRootDirFull);
    // Subfolders grow as needed.
    CHECK(put("sub/" + numbered("IMG", 1), "y"));
    CHECK(!volumes[0].fatRootDirFull);
    CHECK(!put(numbered("NEW", 0), "z"));
    CHECK(volumes[0].fatRootDirFull);
    CHECK(fatDeleteFile(0, numbered("IMG", 1)));
    CHECK(!volumes[0].fatRootDirFull);
    CHECK(put(numbered("NEW", 0), "z"));
}

static void testFullVolumeIsNotReportedAsRootFull() {
    CHECK(format(2ULL << 20));
    std::vector<uint8_t> block(64 << 10, 7);
    uint64_t at = 0;
    while (fatWriteFileChunk(0, "big.bin", at, block.data(), block.size())) at += block.size();
    CHECK(!fatCreateDirectory(0, "no room"));
    CHECK(!volumes[0].fatRootDirFull);
}

static void testNewVolumesHoldManyMoreRootEntries() {
    CHECK(format(32ULL << 20));
    int files = 0;
    while (files < 1000 && put(numbered("IMG", files), "")) ++files;
    CHECK(files == 1000);
}

// The larger root must not make any size fail to format that formatted with 512 entries.
static void testEverySizeThatFormattedStillFormats() {
    for (uint64_t bytes = 1ULL << 20; bytes <= (80ULL << 20); bytes += 52ULL << 10) {
        if (format(bytes, FM_FAT | FM_FAT32, 512)) CHECK(format(bytes));
    }
}

static void testShortAliasCannotReachAnotherFile() {
    CHECK(format(32ULL << 20));
    CHECK(put("photograph of mum.jpg", "original"));
    CHECK(!put("PHOTOG~1.JPG", "other"));
    CHECK(!put("photog~1.jpg", "other"));
    CHECK(!fatDeleteFile(0, "PHOTOG~1.JPG"));
    CHECK(!fatTruncateFile(0, "PHOTOG~1.JPG", 0));
    CHECK(!fatRenameFile(0, "PHOTOG~1.JPG", "stolen.jpg"));
    CHECK(put("source.txt", "other"));
    CHECK(!fatCopyFile(0, "source.txt", 0, "PHOTOG~1.JPG"));
    CHECK(get("photograph of mum.jpg") == "original");
    // Names that merely look like aliases are ordinary names.
    CHECK(put("NOTES~1.TXT", "mine"));
    CHECK(put("NOTES~1.TXT", "mine again"));
    CHECK(put("~$report.docx", "lock"));
    CHECK(fatDeleteFile(0, "NOTES~1.TXT"));
}

static void testReadOnlyEntriesCanBeDeleted() {
    CHECK(format(32ULL << 20));
    CHECK(fatCreateDirectory(0, "from windows"));
    CHECK(put("from windows/a.txt", "a"));
    CHECK(put("b.txt", "b"));
    for (const char* path : {"0:/from windows/a.txt", "0:/from windows", "0:/b.txt"}) {
        CHECK(f_chmod(path, AM_RDO, AM_RDO) == FR_OK);
    }
    CHECK(fatDeleteFile(0, "b.txt"));
    CHECK(fatDeleteFile(0, "from windows"));
    CHECK(names("").empty());
}

static void testWindowsBookkeepingFolderIsHidden() {
    CHECK(format(32ULL << 20));
    CHECK(put("SYSTEM~1", "a real file"));
    CHECK(fatCreateDirectory(0, "System Volume Information"));
    CHECK(names("") == std::vector<std::string>{"SYSTEM~1"});
}

static void testCopyOntoItselfLeavesTheFile() {
    CHECK(format(32ULL << 20));
    std::vector<uint8_t> block(3 << 20, 9);
    CHECK(fatCreateDirectory(0, "Dir"));
    CHECK(fatWriteFileChunk(0, "Dir/Photo of mum.bin", 0, block.data(), block.size()));
    CHECK(!fatCopyFile(0, "Dir/Photo of mum.bin", 0, "Dir/Photo of mum.bin"));
    CHECK(!fatCopyFile(0, "Dir/Photo of mum.bin", 0, "dir/PHOTO OF MUM.BIN"));
    CHECK(!fatCopyFile(0, "Dir/Photo of mum.bin", 0, "Dir/PHOTOO~1.BIN"));
    CHECK(fatGetFileSize(0, "Dir/Photo of mum.bin") == static_cast<int64_t>(block.size()));
    CHECK(fatCopyFile(0, "Dir/Photo of mum.bin", 0, "Dir/copy.bin"));
    CHECK(fatGetFileSize(0, "Dir/copy.bin") == static_cast<int64_t>(block.size()));
}

static void testCopyOntoItselfExFat() {
    CHECK(format(64ULL << 20, FM_EXFAT));
    CHECK(put("Photo.bin", "keep me"));
    CHECK(!fatCopyFile(0, "Photo.bin", 0, "PHOTO.BIN"));
    CHECK(get("Photo.bin") == "keep me");
}

static void testFolderCannotMoveIntoItself() {
    for (const BYTE type : {static_cast<BYTE>(FM_FAT | FM_FAT32), static_cast<BYTE>(FM_EXFAT)}) {
        CHECK(format(64ULL << 20, type));
        CHECK(fatCreateDirectory(0, "Holiday Photos"));
        CHECK(fatCreateDirectory(0, "Holiday Photos/2026"));
        CHECK(put("Holiday Photos/2026/a.jpg", "a"));
        CHECK(!fatRenameFile(0, "Holiday Photos", "Holiday Photos/inside"));
        CHECK(!fatRenameFile(0, "Holiday Photos", "holiday photos/inside"));
        CHECK(!fatRenameFile(0, "Holiday Photos", "HOLIDAY PHOTOS/2026/inside"));
        if (type != FM_EXFAT) CHECK(!fatRenameFile(0, "Holiday Photos", "HOLIDA~1/inside"));
        CHECK(get("Holiday Photos/2026/a.jpg") == "a");
        // Ordinary renames, including a change of case only, still work.
        CHECK(fatRenameFile(0, "Holiday Photos", "holiday photos"));
        CHECK(fatCreateDirectory(0, "Archive"));
        CHECK(fatRenameFile(0, "holiday photos", "Archive/holiday photos"));
        CHECK(get("Archive/holiday photos/2026/a.jpg") == "a");
    }
}

static void testFailedSourceReadIsAFailedWrite() {
    CHECK(format(32ULL << 20));
    char dir[] = "/tmp/fat_wb.XXXXXX";
    CHECK(mkdtemp(dir) != nullptr);
    // read() on a directory fails with EISDIR after the destination has been preallocated.
    CHECK(!fatWriteBackFile(0, "from a directory.bin", dir));
    CHECK(names("").empty());

    const std::string source = std::string(dir) + "/source";
    const int fd = open(source.c_str(), O_CREAT | O_RDWR, 0600);
    CHECK(fd >= 0 && write(fd, "hello", 5) == 5);
    CHECK(hostReadWasComplete(fd, 5));
    CHECK(!hostReadWasComplete(fd, 4));
    close(fd);
    CHECK(fatWriteBackFile(0, "whole.txt", source));
    CHECK(get("whole.txt") == "hello");
    unlink(source.c_str());
    rmdir(dir);
}

int main() {
    const struct { const char* name; void (*run)(); } tests[] = {
        {"long names, FAT", testLongNamesFat},
        {"long names, exFAT", testLongNamesExFat},
        {"root directory full is reported", testRootDirectoryFullIsReported},
        {"full volume is not root full", testFullVolumeIsNotReportedAsRootFull},
        {"new volumes hold more root entries", testNewVolumesHoldManyMoreRootEntries},
        {"every size still formats", testEverySizeThatFormattedStillFormats},
        {"8.3 alias cannot reach another file", testShortAliasCannotReachAnotherFile},
        {"read-only entries can be deleted", testReadOnlyEntriesCanBeDeleted},
        {"Windows bookkeeping folder is hidden", testWindowsBookkeepingFolderIsHidden},
        {"copy onto itself leaves the file", testCopyOntoItselfLeavesTheFile},
        {"copy onto itself, exFAT", testCopyOntoItselfExFat},
        {"folder cannot move into itself", testFolderCannotMoveIntoItself},
        {"failed source read is a failed write", testFailedSourceReadIsAFailedWrite},
    };
    for (const auto& test : tests) {
        const int before = g_failures;
        test.run();
        std::printf("[ %s ] %s\n", g_failures == before ? " OK " : "FAIL", test.name);
    }
    std::printf("\n%zu tests, %d checks, %d failed checks\n", sizeof tests / sizeof tests[0], g_checks, g_failures);
    return g_failures == 0 ? 0 : 1;
}
