// Host test for filesystems/fat_repair.cpp on real FAT12/16/32 and exFAT images,
// through the same FatFs the app ships. fsck.fat / fsck.exfat are the
// independent judges. Run with run_fat_repair_test.sh.
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <string>
#include <vector>

#include "diskio.h"
#include "ff.h"
#include "filesystems/fat_repair.h"

#include "fs_test_support.h"

static std::string g_image;
static FILE* g_disk = nullptr;
static uint64_t g_sectors = 0;

extern "C" {
DSTATUS disk_initialize(BYTE) { return g_disk ? 0 : STA_NOINIT; }
DSTATUS disk_status(BYTE) { return g_disk ? 0 : STA_NOINIT; }
DRESULT disk_read(BYTE, BYTE* out, LBA_t sector, UINT count) {
    if (!g_disk || sector + count > g_sectors || fseeko(g_disk, static_cast<off_t>(sector) * 512, SEEK_SET) != 0) return RES_ERROR;
    return fread(out, 512, count, g_disk) == count ? RES_OK : RES_ERROR;
}
DRESULT disk_write(BYTE, const BYTE* data, LBA_t sector, UINT count) {
    if (!g_disk || sector + count > g_sectors || fseeko(g_disk, static_cast<off_t>(sector) * 512, SEEK_SET) != 0) return RES_ERROR;
    return fwrite(data, 512, count, g_disk) == count ? RES_OK : RES_ERROR;
}
DRESULT disk_ioctl(BYTE, BYTE command, void* buffer) {
    switch (command) {
        case CTRL_SYNC: fflush(g_disk); return RES_OK;
        case GET_SECTOR_COUNT: *static_cast<LBA_t*>(buffer) = g_sectors; return RES_OK;
        case GET_SECTOR_SIZE: *static_cast<WORD*>(buffer) = 512; return RES_OK;
        case GET_BLOCK_SIZE: *static_cast<DWORD*>(buffer) = 1; return RES_OK;
        default: return RES_PARERR;
    }
}
DWORD get_fattime() { return (static_cast<DWORD>(2026 - 1980) << 25) | (12u << 21) | (1u << 16); }
}

static FATFS g_fs;
static std::vector<std::string> g_log;
static const FsRepairLog logLine = [](const std::string& line) { g_log.push_back(line); };
static void printLog() {
    for (const auto& line : g_log) std::printf("      | %s\n", line.c_str());
}
#define CHECK_HEALTH(expr, expected)                 \
    do {                                             \
        g_log.clear();                               \
        const FsHealth health_ = (expr);             \
        CHECK(health_ == (expected));                \
        if (health_ != (expected)) printLog();       \
    } while (0)
#define CHECK_REPAIR(expected) CHECK_HEALTH(fatRepairVolume(&g_fs, "0:", logLine), expected)
#define CHECK_FAT(expected) CHECK_HEALTH(fatCheckVolume(&g_fs, "0:", logLine), expected)

// ---- volume helpers -------------------------------------------------------------------------------------------
static bool openImage() {
    if (g_disk) fclose(g_disk);
    g_disk = fopen(g_image.c_str(), "r+b");
    if (!g_disk) return false;
    fseeko(g_disk, 0, SEEK_END);
    g_sectors = static_cast<uint64_t>(ftello(g_disk)) / 512;
    return true;
}
static bool remount() { return f_mount(&g_fs, "0:", 1) == FR_OK; }
static bool makeImage(uint64_t mib) {
    if (g_disk) { fclose(g_disk); g_disk = nullptr; }
    g_image = g_tmp + "/fat.img";
    const std::string cmd = "rm -f '" + g_image + "'; truncate -s " + std::to_string(mib) + "M '" + g_image + "'";
    return std::system(cmd.c_str()) == 0;
}
static bool mkfsTool(const char* opts, uint64_t mib) {
    if (!makeImage(mib)) return false;
    const std::string cmd = std::string("mkfs.fat ") + opts + " '" + g_image + "' >/dev/null 2>&1";
    return std::system(cmd.c_str()) == 0 && openImage() && remount();
}
static bool mkfsFatFs(BYTE format, uint64_t mib, DWORD cluster = 0) {
    if (!makeImage(mib) || !openImage()) return false;
    static BYTE work[1 << 16];
    const MKFS_PARM parm = {static_cast<BYTE>(format | FM_SFD), 2, 0, 0, cluster};
    return f_mkfs("0:", &parm, work, sizeof(work)) == FR_OK && remount();
}
static uint64_t imageHash() {
    fflush(g_disk);
    return hashHostFile(g_image);
}
static bool putFile(const std::string& path, const Bytes& data) {
    FIL file{};
    if (f_open(&file, ("0:/" + path).c_str(), FA_CREATE_ALWAYS | FA_WRITE) != FR_OK) return false;
    UINT written = 0;
    const bool ok = data.empty() || (f_write(&file, data.data(), data.size(), &written) == FR_OK && written == data.size());
    return f_close(&file) == FR_OK && ok;
}
static Bytes getFile(const std::string& path) {
    FIL file{};
    Bytes out;
    if (f_open(&file, ("0:/" + path).c_str(), FA_READ) != FR_OK) return out;
    out.resize(static_cast<size_t>(f_size(&file)));
    UINT got = 0;
    if (!out.empty()) f_read(&file, out.data(), out.size(), &got);
    out.resize(got);
    f_close(&file);
    return out;
}
static bool makeDir(const std::string& path) { return f_mkdir(("0:/" + path).c_str()) == FR_OK; }
static std::vector<std::string> list(const std::string& path) {
    std::vector<std::string> names;
    DIR dir{};
    FILINFO info{};
    if (f_opendir(&dir, ("0:/" + path).c_str()) != FR_OK) return names;
    while (f_readdir(&dir, &info) == FR_OK && info.fname[0]) names.push_back(info.fname);
    f_closedir(&dir);
    return names;
}
static DWORD firstCluster(const std::string& path) {
    FIL file{};
    if (f_open(&file, ("0:/" + path).c_str(), FA_READ) != FR_OK) return 0;
    const DWORD cluster = file.obj.sclust;
    f_close(&file);
    return cluster;
}
// A recovered chain is rounded up to whole clusters, so it starts with the original bytes.
static bool startsWith(const Bytes& data, const Bytes& prefix) {
    return data.size() >= prefix.size() && std::equal(prefix.begin(), prefix.end(), data.begin());
}
static bool foundContains(const Bytes& original) {
    for (const auto& name : list("FOUND.000")) {
        if (startsWith(getFile("FOUND.000/" + name), original)) return true;
    }
    return false;
}
static bool fsckClean(const char* what) {
    fflush(g_disk);
    const bool exfat = g_fs.fs_type == FS_EXFAT;
    const char* tool = exfat ? "fsck.exfat" : "fsck.fat";
    if (!commandExists(tool)) { ++g_skips; return true; }
    const std::string cmd = std::string(tool) + " -n '" + g_image + "' >'" + g_tmp + "/fsck.log' 2>&1";
    const bool clean = std::system(cmd.c_str()) == 0;
    ++g_checks;
    if (!clean) {
        ++g_failures;
        std::printf("    FAIL fsck clean: %s\n", what);
        std::fflush(stdout);
        std::system(("sed 's/^/        /' '" + g_tmp + "/fsck.log' | head -20").c_str());
    }
    return clean;
}

// ---- raw damage -----------------------------------------------------------------------------------------------
static Bytes readSector(uint64_t sector) {
    Bytes data(512);
    disk_read(0, data.data(), sector, 1);
    return data;
}
static void writeSector(uint64_t sector, const Bytes& data) { disk_write(0, data.data(), sector, 1); }
static uint64_t clusterSector(DWORD cluster) { return g_fs.database + static_cast<uint64_t>(cluster - 2) * g_fs.csize; }

// [copies]: 1 = first FAT only, 2 = second only, 3 = both.
static void setFat(DWORD cluster, DWORD value, int copies = 3) {
    for (unsigned copy = 0; copy < g_fs.n_fats; ++copy) {
        if (!(copies & (1 << copy))) continue;
        const uint64_t base = g_fs.fatbase + copy * g_fs.fsize;
        auto patch = [&](uint64_t at, uint8_t mask, uint8_t bits) {
            Bytes s = readSector(base + at / 512);
            s[at % 512] = static_cast<uint8_t>((s[at % 512] & ~mask) | (bits & mask));
            writeSector(base + at / 512, s);
        };
        if (g_fs.fs_type == FS_FAT32) {
            for (int i = 0; i < 4; ++i) patch(cluster * 4ull + i, 0xFF, static_cast<uint8_t>(value >> (8 * i)));
        } else if (g_fs.fs_type == FS_FAT16) {
            for (int i = 0; i < 2; ++i) patch(cluster * 2ull + i, 0xFF, static_cast<uint8_t>(value >> (8 * i)));
        } else {
            const uint64_t at = cluster + cluster / 2;
            if (cluster & 1) {
                patch(at, 0xF0, static_cast<uint8_t>(value << 4));
                patch(at + 1, 0xFF, static_cast<uint8_t>(value >> 4));
            } else {
                patch(at, 0xFF, static_cast<uint8_t>(value));
                patch(at + 1, 0x0F, static_cast<uint8_t>(value >> 8));
            }
        }
    }
    remount();
}
static DWORD endMark() { return g_fs.fs_type == FS_FAT32 ? 0x0FFFFFFF : g_fs.fs_type == FS_FAT16 ? 0xFFFF : 0xFFF; }

// Marks the entry named [shortName] ("PHOTO   BIN") in [dir] ("" = root) deleted without freeing its clusters:
// what a lost directory sector or an interrupted delete leaves behind.
static bool dropName(const std::string& dir, const char* shortName) {
    std::vector<uint64_t> sectors;
    DIR handle{};
    DWORD cluster = 0;
    if (!dir.empty()) {
        if (f_opendir(&handle, ("0:/" + dir).c_str()) != FR_OK) return false;
        cluster = handle.obj.sclust;
        f_closedir(&handle);
    } else if (g_fs.fs_type == FS_FAT32) {
        cluster = static_cast<DWORD>(g_fs.dirbase);
    }
    if (cluster == 0) {
        for (unsigned i = 0; i < g_fs.n_rootdir / 16u; ++i) sectors.push_back(g_fs.dirbase + i);
    } else {
        for (unsigned i = 0; i < g_fs.csize; ++i) sectors.push_back(clusterSector(cluster) + i);
    }
    for (const uint64_t number : sectors) {
        Bytes data = readSector(number);
        for (int at = 0; at < 512; at += 32) {
            if (std::memcmp(data.data() + at, shortName, 11) == 0) {
                data[at] = 0xE5;
                writeSector(number, data);
                return remount();
            }
        }
    }
    return false;
}

// ---- tests ----------------------------------------------------------------------------------------------------
struct Format { const char* name; bool (*make)(); };
static const Format kFormats[] = {
    {"FAT12", [] { return mkfsTool("-F 12 -s 4", 4); }},
    {"FAT16", [] { return mkfsTool("-F 16", 64); }},
    {"FAT32", [] { return mkfsTool("-F 32 -s 1", 64); }},
    {"FAT32 by FatFs", [] { return mkfsFatFs(FM_FAT32, 300); }},
};

static void test_healthy_volumes_are_left_byte_identical() {
    std::vector<Format> formats(std::begin(kFormats), std::end(kFormats));
    formats.push_back({"exFAT by FatFs", [] { return mkfsFatFs(FM_EXFAT, 64); }});
    for (const Format& format : formats) {
        CHECK(format.make());
        CHECK(makeDir("DOCS"));
        CHECK(makeDir("DOCS/a long folder name"));
        CHECK(putFile("DOCS/A.BIN", pseudoRandom(100000, 1)));
        CHECK(putFile("DOCS/a long folder name/r\xC3\xA9sum\xC3\xA9 file.txt", pseudoRandom(3000, 2)));
        CHECK(putFile("EMPTY", {}));
        // Regression: the old repair deleted anything dated more than a year ahead, folders recursively.
        FILINFO when{};
        when.fdate = static_cast<WORD>(((2100 - 1980) << 9) | (1 << 5) | 1);
        CHECK(f_utime("0:/DOCS", &when) == FR_OK);
        CHECK(f_utime("0:/DOCS/A.BIN", &when) == FR_OK);
        CHECK(remount());
        CHECK(fsckClean(format.name));
        const uint64_t before = imageHash();
        CHECK_FAT(FsHealth::kClean);
        CHECK_REPAIR(FsHealth::kClean);
        CHECK(imageHash() == before);
        CHECK(getFile("DOCS/A.BIN") == pseudoRandom(100000, 1));
    }
}

static void test_lost_files_are_saved_in_found() {
    for (const Format& format : kFormats) {
        CHECK(format.make());
        CHECK(makeDir("KEEP"));
        CHECK(putFile("KEEP/K.BIN", pseudoRandom(20000, 10)));
        CHECK(putFile("PHOTO.BIN", pseudoRandom(70000, 11)));
        CHECK(putFile("KEEP/NOTES.BIN", pseudoRandom(900, 12)));
        CHECK(dropName("", "PHOTO   BIN"));
        CHECK(dropName("KEEP", "NOTES   BIN"));
        const uint64_t before = imageHash();
        CHECK_FAT(FsHealth::kRepairable);
        CHECK(imageHash() == before);  // checking never writes
        CHECK_REPAIR(FsHealth::kClean);
        CHECK_EQ(list("FOUND.000").size(), static_cast<size_t>(2));
        CHECK(foundContains(pseudoRandom(70000, 11)));
        CHECK(foundContains(pseudoRandom(900, 12)));
        CHECK(getFile("KEEP/K.BIN") == pseudoRandom(20000, 10));
        CHECK(fsckClean(format.name));
        CHECK_FAT(FsHealth::kClean);
    }
}

static void test_a_lost_folder_comes_back_as_a_folder() {
    for (const Format& format : kFormats) {
        CHECK(format.make());
        CHECK(makeDir("TRIP"));
        CHECK(makeDir("TRIP/DAY1"));
        CHECK(putFile("TRIP/MAP.BIN", pseudoRandom(30000, 20)));
        CHECK(putFile("TRIP/EMPTY", {}));
        CHECK(putFile("TRIP/DAY1/IMG.BIN", pseudoRandom(50000, 21)));
        CHECK(dropName("", "TRIP       "));
        CHECK_REPAIR(FsHealth::kClean);
        CHECK_EQ(list("FOUND.000").size(), static_cast<size_t>(1));
        CHECK(startsWith(getFile("FOUND.000/DIR00000/MAP.BIN"), pseudoRandom(30000, 20)));
        CHECK(getFile("FOUND.000/DIR00000/MAP.BIN").size() == 30000);
        CHECK(getFile("FOUND.000/DIR00000/DAY1/IMG.BIN") == pseudoRandom(50000, 21));
        CHECK_EQ(list("FOUND.000/DIR00000").size(), static_cast<size_t>(3));
        CHECK(fsckClean(format.name));
    }
}

static void test_a_lost_folder_that_overlaps_live_data_is_saved_as_loose_files() {
    CHECK(mkfsTool("-F 32 -s 1", 64));
    CHECK(putFile("LIVE.BIN", pseudoRandom(5000, 30)));
    CHECK(makeDir("OLD"));
    CHECK(putFile("OLD/PART.BIN", pseudoRandom(400, 31)));
    const DWORD live = firstCluster("LIVE.BIN"), part = firstCluster("OLD/PART.BIN");
    CHECK(dropName("", "OLD        "));
    setFat(part, live);  // the lost file now runs into a live one
    CHECK_REPAIR(FsHealth::kClean);
    CHECK(list("FOUND.000").size() >= 2);
    for (const auto& name : list("FOUND.000")) CHECK(name.find("DIR") != 0);
    CHECK(foundContains(pseudoRandom(400, 31)));
    CHECK(fsckClean("overlapping lost folder"));
    for (const auto& name : list("FOUND.000")) CHECK(f_unlink(("0:/FOUND.000/" + name).c_str()) == FR_OK);
    CHECK(getFile("LIVE.BIN") == pseudoRandom(5000, 30));  // deleting recovered files cannot touch it
    CHECK(fsckClean("after deleting the recovered files"));
}

static void test_a_lost_loop_is_cut_and_saved() {
    CHECK(mkfsTool("-F 16", 64));
    CHECK(putFile("LOOP.BIN", pseudoRandom(10000, 35)));
    const DWORD first = firstCluster("LOOP.BIN");
    const DWORD clusters = (10000 + g_fs.csize * 512 - 1) / (g_fs.csize * 512);
    CHECK(dropName("", "LOOP    BIN"));
    setFat(first + clusters - 1, first);
    CHECK_REPAIR(FsHealth::kClean);
    CHECK(foundContains(pseudoRandom(10000, 35)));
    CHECK(fsckClean("lost loop"));
}

static void test_more_lost_files_than_one_folder_cluster_holds() {
    CHECK(mkfsTool("-F 32 -s 1", 64));
    for (int i = 0; i < 150; ++i) {
        char name[13];
        std::snprintf(name, sizeof(name), "F%03d.BIN", i);
        CHECK(putFile(name, pseudoRandom(100 + i, 100 + i)));
    }
    for (int i = 0; i < 150; ++i) {
        char name[12];
        std::snprintf(name, sizeof(name), "F%03d    BIN", i);
        // The root spans several clusters: search each.
        std::vector<DWORD> root;
        for (DWORD c = static_cast<DWORD>(g_fs.dirbase); c >= 2 && c < g_fs.n_fatent;) {
            root.push_back(c);
            Bytes fat = readSector(g_fs.fatbase + c / 128);
            const uint8_t* at = fat.data() + (c % 128) * 4;
            c = (at[0] | (at[1] << 8) | (at[2] << 16) | (static_cast<DWORD>(at[3]) << 24)) & 0x0FFFFFFF;
        }
        bool done = false;
        for (const DWORD c : root) {
            Bytes data = readSector(clusterSector(c));
            for (int at = 0; !done && at < 512; at += 32) {
                if (std::memcmp(data.data() + at, name, 11) == 0) {
                    data[at] = 0xE5;
                    writeSector(clusterSector(c), data);
                    done = true;
                }
            }
        }
        CHECK(done);
    }
    CHECK(remount());
    CHECK_REPAIR(FsHealth::kClean);
    CHECK_EQ(list("FOUND.000").size(), static_cast<size_t>(150));
    CHECK(fsckClean("150 lost files"));
}

// A damaged table is what recovery tools work from: not one byte may change.
static void test_a_damaged_table_is_left_untouched() {
    for (const Format& format : kFormats) {
        for (int damage = 0; damage < 4; ++damage) {
            CHECK(format.make());
            CHECK(putFile("A.BIN", pseudoRandom(20000, 40)));
            CHECK(putFile("B.BIN", pseudoRandom(20000, 41)));
            CHECK(putFile("LOST.BIN", pseudoRandom(3000, 42)));
            const DWORD a = firstCluster("A.BIN"), b = firstCluster("B.BIN");
            CHECK(dropName("", "LOST    BIN"));
            if (damage == 0) setFat(a + 1, 0);                 // chain runs into a free cluster
            if (damage == 1) setFat(b, a);                     // two files share clusters
            if (damage == 2) setFat(a + 1, g_fs.n_fatent + 5); // chain leaves the volume
            if (damage == 3) setFat(b + 1, endMark(), 2);      // only the second copy differs
            const uint64_t before = imageHash();
            CHECK_FAT(FsHealth::kNeedsExternalTool);
            CHECK_REPAIR(FsHealth::kNeedsExternalTool);
            CHECK(imageHash() == before);
        }
    }
}

static void test_a_short_file_keeps_the_unclean_flag_but_lost_data_is_still_saved() {
    CHECK(mkfsTool("-F 16", 64));
    CHECK(putFile("CUT.BIN", pseudoRandom(20000, 45)));
    const DWORD first = firstCluster("CUT.BIN");
    setFat(first, endMark());  // the rest of the file is now lost data
    CHECK_REPAIR(FsHealth::kNeedsExternalTool);
    CHECK_EQ(list("FOUND.000").size(), static_cast<size_t>(1));
    CHECK_EQ(getFile("FOUND.000/FILE0000.CHK").size() + g_fs.csize * 512u >= 20000, true);
    CHECK_EQ(list("").size(), static_cast<size_t>(2));  // CUT.BIN is still listed
}

static void test_the_unclean_flag_and_free_count_are_fixed() {
    for (const Format& format : {kFormats[1], kFormats[2]}) {
        CHECK(format.make());
        CHECK(putFile("A.BIN", pseudoRandom(5000, 50)));
        const bool fat32 = g_fs.fs_type == FS_FAT32;
        setFat(1, fat32 ? 0x07FFFFFF : 0x7FFF);
        CHECK_FAT(FsHealth::kRepairable);
        CHECK_REPAIR(FsHealth::kClean);
        CHECK(fsckClean("unclean flag"));
        CHECK_FAT(FsHealth::kClean);
        DWORD free = 0;
        FATFS* mounted = nullptr;
        CHECK(f_getfree("0:", &free, &mounted) == FR_OK);
        g_fs.free_clst = free - 7;
        CHECK_FAT(FsHealth::kRepairable);
        CHECK_REPAIR(FsHealth::kClean);
        CHECK_EQ(g_fs.free_clst, free);
        CHECK(fsckClean("free count"));
    }
}

static void test_a_full_volume_keeps_the_lost_data() {
    CHECK(mkfsTool("-F 12 -s 8", 4));
    CHECK(putFile("LOST.BIN", pseudoRandom(8000, 55)));
    CHECK(dropName("", "LOST    BIN"));
    DWORD free = 0;
    FATFS* mounted = nullptr;
    CHECK(f_getfree("0:", &free, &mounted) == FR_OK);
    CHECK(putFile("FILL.BIN", Bytes(static_cast<size_t>(free) * g_fs.csize * 512, 7)));
    CHECK_REPAIR(FsHealth::kNeedsExternalTool);
    CHECK(remount());
    CHECK_FAT(FsHealth::kRepairable);  // still there for another attempt once space is freed
    CHECK(f_unlink("0:/FILL.BIN") == FR_OK);
    CHECK_REPAIR(FsHealth::kClean);
    CHECK(foundContains(pseudoRandom(8000, 55)));
    CHECK(fsckClean("recovered after freeing space"));
}

static void test_exfat_dirty_flag_and_damaged_folder() {
    CHECK(mkfsFatFs(FM_EXFAT, 64));
    CHECK(makeDir("DOCS"));
    CHECK(putFile("DOCS/A.BIN", pseudoRandom(100000, 60)));
    Bytes boot = readSector(g_fs.volbase);
    boot[0x6A] |= 0x02;
    writeSector(g_fs.volbase, boot);
    CHECK(remount());
    CHECK_FAT(FsHealth::kRepairable);
    CHECK_REPAIR(FsHealth::kClean);
    CHECK_EQ(readSector(g_fs.volbase)[0x6A] & 0x02, 0);
    CHECK(fsckClean("exFAT dirty flag"));
    CHECK(getFile("DOCS/A.BIN") == pseudoRandom(100000, 60));
}

// The guarantee that matters, on randomly damaged volumes: every file that could be read before a repair reads the
// same after it -- also after the recovered files are deleted again and the free space is overwritten.
static void collectFiles(const std::string& dir, int depth, std::vector<std::pair<std::string, Bytes>>& out) {
    if (depth > 6) return;
    DIR handle{};
    FILINFO info{};
    if (f_opendir(&handle, ("0:/" + dir).c_str()) != FR_OK) return;
    std::vector<std::pair<std::string, bool>> entries;
    while (entries.size() < 200 && f_readdir(&handle, &info) == FR_OK && info.fname[0]) {
        entries.emplace_back(info.fname, (info.fattrib & AM_DIR) != 0);
    }
    f_closedir(&handle);
    for (const auto& entry : entries) {
        const std::string path = dir.empty() ? entry.first : dir + "/" + entry.first;
        if (entry.second) {
            collectFiles(path, depth + 1, out);
            continue;
        }
        FIL file{};
        if (f_open(&file, ("0:/" + path).c_str(), FA_READ) != FR_OK) continue;
        Bytes data(static_cast<size_t>(std::min<FSIZE_t>(f_size(&file), 1u << 20)));
        UINT got = 0;
        const bool ok = data.empty() || (f_read(&file, data.data(), data.size(), &got) == FR_OK && got == data.size());
        f_close(&file);
        if (ok) out.emplace_back(path, std::move(data));
    }
}

static int g_fuzzSeeds = 120;

static void test_fuzzed_damage_never_costs_a_readable_file() {
    int wrote = 0, refused = 0;
    for (int seed = 1; seed <= g_fuzzSeeds; ++seed) {
        const Format& format = kFormats[seed % 3];
        CHECK(format.make());
        const Bytes noise = pseudoRandom(4096, seed);
        size_t at = 0;
        auto rnd = [&](uint32_t below) {
            const uint32_t v = noise[at % 4096] | (noise[(at + 1) % 4096] << 8) | (noise[(at + 2) % 4096] << 16);
            at += 3;
            return v % below;
        };
        std::vector<std::string> dirs{""};
        std::vector<DWORD> clusters;
        for (int i = 0; i < 24; ++i) {
            const std::string parent = dirs[rnd(static_cast<uint32_t>(dirs.size()))];
            const std::string path = (parent.empty() ? "" : parent + "/") + "N" + std::to_string(i);
            if (rnd(4) == 0) {
                if (makeDir(path)) dirs.push_back(path);
            } else {
                putFile(path, pseudoRandom(rnd(30000), seed * 100 + i));
                clusters.push_back(firstCluster(path));
            }
        }
        // Lose some names, then scribble over the table and some folders.
        for (int i = static_cast<int>(rnd(3)); i >= 0; --i) {
            char name[16];
            std::snprintf(name, sizeof(name), "%-11s", ("N" + std::to_string(rnd(24))).c_str());
            dropName(dirs[rnd(static_cast<uint32_t>(dirs.size()))], name);
        }
        const int hits = static_cast<int>(rnd(4));
        for (int i = 0; i < hits && !clusters.empty(); ++i) {
            const DWORD victim = clusters[rnd(static_cast<uint32_t>(clusters.size()))] + rnd(4);
            const DWORD values[] = {0, endMark(), clusters[rnd(static_cast<uint32_t>(clusters.size()))], victim,
                                    2 + rnd(200), static_cast<DWORD>(g_fs.n_fatent + 9)};
            if (victim >= 2 && victim < g_fs.n_fatent) setFat(victim, values[rnd(6)], rnd(8) == 0 ? 1 : 3);
        }
        std::vector<std::pair<std::string, Bytes>> before;
        collectFiles("", 0, before);

        g_log.clear();
        const FsHealth health = fatRepairVolume(&g_fs, "0:", logLine);
        CHECK(remount());
        bool intact = true;
        for (const auto& file : before) intact = intact && getFile(file.first) == file.second;
        CHECK(intact);
        if (!intact) { std::printf("    seed %d (after repair)\n", seed); printLog(); continue; }
        if (health == FsHealth::kNeedsExternalTool) {
            ++refused;
            continue;
        }
        ++wrote;
        CHECK(fsckClean(("fuzz seed " + std::to_string(seed)).c_str()));
        std::vector<std::pair<std::string, Bytes>> found;
        collectFiles("FOUND.000", 0, found);
        for (const auto& file : found) f_unlink(("0:/" + file.first).c_str());
        putFile("FILL.BIN", Bytes(2u << 20, 0xA5));
        for (const auto& file : before) intact = intact && getFile(file.first) == file.second;
        CHECK(intact);
        if (!intact) std::printf("    seed %d (after deleting recovered data)\n", seed);
    }
    std::printf("    %d volumes repaired, %d left for an external tool\n", wrote, refused);
}

static void closeImage() {
    f_mount(nullptr, "0:", 0);
    if (g_disk) { fclose(g_disk); g_disk = nullptr; }
}

int main() {
    if (const char* seeds = std::getenv("FAT_FUZZ_SEEDS")) g_fuzzSeeds = std::atoi(seeds);
    if (!makeScratchDir("fat_repair_test")) return 2;
    if (!commandExists("mkfs.fat")) { std::printf("mkfs.fat (dosfstools) is required.\n"); return 2; }
    const TestCase tests[] = {
        T(test_healthy_volumes_are_left_byte_identical),
        T(test_lost_files_are_saved_in_found),
        T(test_a_lost_folder_comes_back_as_a_folder),
        T(test_a_lost_folder_that_overlaps_live_data_is_saved_as_loose_files),
        T(test_a_lost_loop_is_cut_and_saved),
        T(test_more_lost_files_than_one_folder_cluster_holds),
        T(test_a_damaged_table_is_left_untouched),
        T(test_a_short_file_keeps_the_unclean_flag_but_lost_data_is_still_saved),
        T(test_the_unclean_flag_and_free_count_are_fixed),
        T(test_a_full_volume_keeps_the_lost_data),
        T(test_exfat_dirty_flag_and_damaged_folder),
        T(test_fuzzed_damage_never_costs_a_readable_file),
    };
    return runTests("fat_repair", tests, sizeof(tests) / sizeof(tests[0]), closeImage);
}
