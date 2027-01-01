#include "fat_repair.h"

#include <algorithm>
#include <cstdio>
#include <cstring>
#include <set>
#include <string>
#include <unordered_set>
#include <vector>

#include "diskio.h"

namespace {

constexpr uint32_t kFree = 0;
constexpr uint32_t kBad = 0xFFFFFFFEu;
constexpr uint32_t kEnd = 0xFFFFFFFFu;
constexpr uint64_t kMaxFatBytes = 128ull << 20;  // 32M FAT32 clusters
constexpr uint8_t kFileModified = 0x40;          // ff.c's FA_MODIFIED: f_close() then writes the directory entry
constexpr uint8_t kAttrDirectory = 0x10;
constexpr uint8_t kAttrVolumeLabel = 0x08;
constexpr uint8_t kAttrLongName = 0x0F;

uint16_t le16(const uint8_t* p) { return static_cast<uint16_t>(p[0] | (p[1] << 8)); }
uint32_t le32(const uint8_t* p) { return le16(p) | (static_cast<uint32_t>(le16(p + 2)) << 16); }
void put16(uint8_t* p, uint32_t v) {
    p[0] = static_cast<uint8_t>(v);
    p[1] = static_cast<uint8_t>(v >> 8);
}
void put32(uint8_t* p, uint32_t v) {
    put16(p, v);
    put16(p + 2, v >> 16);
}

uint32_t sectorSize(const FATFS* fs) {
#if FF_MAX_SS != FF_MIN_SS
    return fs->ssize;
#else
    (void)fs;
    return FF_MAX_SS;
#endif
}

bool readSectors(const FATFS* fs, uint64_t sector, uint8_t* out, UINT count = 1) {
    return disk_read(fs->pdrv, out, static_cast<LBA_t>(sector), count) == RES_OK;
}
bool writeSectors(const FATFS* fs, uint64_t sector, const uint8_t* data, UINT count = 1) {
    return disk_write(fs->pdrv, data, static_cast<LBA_t>(sector), count) == RES_OK;
}

// ---- the file allocation table -----------------------------------------------------------------------------------

struct Fat {
    FATFS* fs = nullptr;
    std::vector<uint8_t> bytes;  // the first copy, up to the last cluster
    std::set<uint32_t> changed;  // sectors to write back

    bool load() {
        const uint64_t ss = sectorSize(fs);
        const uint64_t need = fs->fs_type == FS_FAT32   ? static_cast<uint64_t>(fs->n_fatent) * 4
                              : fs->fs_type == FS_FAT16 ? static_cast<uint64_t>(fs->n_fatent) * 2
                                                        : (static_cast<uint64_t>(fs->n_fatent) * 3 + 1) / 2;
        const uint64_t sectors = (need + ss - 1) / ss;
        if (need > kMaxFatBytes || sectors > fs->fsize) return false;
        bytes.resize(static_cast<size_t>(sectors * ss));
        for (uint64_t i = 0; i < sectors; i += 64) {
            const UINT count = static_cast<UINT>(std::min<uint64_t>(64, sectors - i));
            if (!readSectors(fs, fs->fatbase + i, bytes.data() + i * ss, count)) return false;
        }
        return true;
    }

    // The second copy agrees on every cluster (entries 0 and 1 hold flags that may legitimately differ).
    bool copiesMatch() const {
        if (fs->n_fats < 2) return true;
        const uint64_t ss = sectorSize(fs);
        std::vector<uint8_t> other(static_cast<size_t>(ss));
        const size_t first = fs->fs_type == FS_FAT32 ? 8 : fs->fs_type == FS_FAT16 ? 4 : 3;
        const size_t last = fs->fs_type == FS_FAT32   ? static_cast<size_t>(fs->n_fatent) * 4
                            : fs->fs_type == FS_FAT16 ? static_cast<size_t>(fs->n_fatent) * 2
                                                      : (static_cast<size_t>(fs->n_fatent) * 3 + 1) / 2;
        for (size_t base = 0; base < last; base += ss) {
            if (!readSectors(fs, fs->fatbase + fs->fsize + base / ss, other.data())) return false;
            const size_t from = std::max(base, first);
            const size_t to = std::min<size_t>(base + ss, last);
            if (to > from && std::memcmp(bytes.data() + from, other.data() + (from - base), to - from) != 0) return false;
        }
        return true;
    }

    uint32_t get(uint32_t cluster) const {
        uint32_t value, bad, end;
        if (fs->fs_type == FS_FAT32) {
            value = le32(bytes.data() + static_cast<size_t>(cluster) * 4) & 0x0FFFFFFFu;
            bad = 0x0FFFFFF7u;
            end = 0x0FFFFFF8u;
        } else if (fs->fs_type == FS_FAT16) {
            value = le16(bytes.data() + static_cast<size_t>(cluster) * 2);
            bad = 0xFFF7u;
            end = 0xFFF8u;
        } else {
            const size_t at = cluster + cluster / 2;
            value = le16(bytes.data() + at);
            value = (cluster & 1) ? value >> 4 : value & 0x0FFF;
            bad = 0x0FF7u;
            end = 0x0FF8u;
        }
        return value >= end ? kEnd : value == bad ? kBad : value;
    }

    void endChainAt(uint32_t cluster) {
        size_t at;
        if (fs->fs_type == FS_FAT32) {
            at = static_cast<size_t>(cluster) * 4;
            put32(bytes.data() + at, (le32(bytes.data() + at) & 0xF0000000u) | 0x0FFFFFFFu);
            touch(at, 4);
        } else if (fs->fs_type == FS_FAT16) {
            at = static_cast<size_t>(cluster) * 2;
            put16(bytes.data() + at, 0xFFFF);
            touch(at, 2);
        } else {
            at = cluster + cluster / 2;
            const uint32_t old = le16(bytes.data() + at);
            put16(bytes.data() + at, (cluster & 1) ? (old | 0xFFF0u) : (old | 0x0FFFu));
            touch(at, 2);
        }
    }

    // FAT16/32 keep a "shut down cleanly" bit in entry 1; FAT12 has none.
    bool isUnclean() const {
        if (fs->fs_type == FS_FAT32) return (le32(bytes.data() + 4) & 0x08000000u) == 0;
        if (fs->fs_type == FS_FAT16) return (le16(bytes.data() + 2) & 0x8000u) == 0;
        return false;
    }
    void markClean() {
        if (fs->fs_type == FS_FAT32) put32(bytes.data() + 4, le32(bytes.data() + 4) | 0x08000000u);
        else put16(bytes.data() + 2, le16(bytes.data() + 2) | 0x8000u);
        touch(0, 8);
    }

    void touch(size_t at, size_t length) {
        const uint32_t ss = sectorSize(fs);
        changed.insert(static_cast<uint32_t>(at / ss));
        changed.insert(static_cast<uint32_t>((at + length - 1) / ss));
    }
    bool flush() {
        const uint32_t ss = sectorSize(fs);
        for (const uint32_t sector : changed) {
            for (unsigned int copy = 0; copy < fs->n_fats; ++copy) {
                if (!writeSectors(fs, static_cast<uint64_t>(fs->fatbase) + copy * fs->fsize + sector,
                                  bytes.data() + static_cast<size_t>(sector) * ss)) {
                    return false;
                }
            }
        }
        changed.clear();
        return true;
    }

    bool isCluster(uint32_t c) const { return c >= 2 && c < fs->n_fatent; }
    uint64_t clusterSector(uint32_t c) const {
        return static_cast<uint64_t>(fs->database) + static_cast<uint64_t>(c - 2) * fs->csize;
    }
    uint64_t clusterBytes() const { return static_cast<uint64_t>(fs->csize) * sectorSize(fs); }
    uint32_t startOf(const uint8_t* entry) const {
        return le16(entry + 26) | (fs->fs_type == FS_FAT32 ? static_cast<uint32_t>(le16(entry + 20)) << 16 : 0u);
    }
};

// ---- directory entries -------------------------------------------------------------------------------------------

struct Entry {
    std::string name;
    uint32_t start;
    uint32_t size;
    bool isDir;
};

void appendUtf8(std::string& out, uint32_t c) {
    if (c < 0x80) {
        out += static_cast<char>(c);
    } else if (c < 0x800) {
        out += static_cast<char>(0xC0 | (c >> 6));
        out += static_cast<char>(0x80 | (c & 0x3F));
    } else if (c < 0x10000) {
        out += static_cast<char>(0xE0 | (c >> 12));
        out += static_cast<char>(0x80 | ((c >> 6) & 0x3F));
        out += static_cast<char>(0x80 | (c & 0x3F));
    } else {
        out += static_cast<char>(0xF0 | (c >> 18));
        out += static_cast<char>(0x80 | ((c >> 12) & 0x3F));
        out += static_cast<char>(0x80 | ((c >> 6) & 0x3F));
        out += static_cast<char>(0x80 | (c & 0x3F));
    }
}

// The long name collected from LFN entries (for messages only), else the 8.3 name.
std::string nameOf(const uint8_t* entry, const std::vector<uint16_t>& longName) {
    std::string out;
    for (size_t i = 0; i < longName.size() && longName[i] && longName[i] != 0xFFFF; ++i) {
        uint32_t c = longName[i];
        if (c >= 0xD800 && c < 0xDC00 && i + 1 < longName.size()) c = 0x10000 + ((c - 0xD800) << 10) + (longName[++i] - 0xDC00);
        appendUtf8(out, c);
    }
    if (!out.empty()) return out;
    for (int i = 0; i < 11; ++i) {
        if (i == 8 && entry[8] != ' ') out += '.';
        if (entry[i] != ' ') out += entry[i] >= 0x20 && entry[i] < 0x7F ? static_cast<char>(entry[i]) : '_';
    }
    return out;
}

// Reads the entries stored in [sectors]; false when one cannot be read.
bool readEntries(const Fat& fat, const std::vector<uint64_t>& sectors, std::vector<Entry>& out) {
    const uint32_t ss = sectorSize(fat.fs);
    std::vector<uint8_t> sector(ss);
    std::vector<uint16_t> longName;
    for (const uint64_t number : sectors) {
        if (!readSectors(fat.fs, number, sector.data())) return false;
        for (uint32_t offset = 0; offset + 32 <= ss; offset += 32) {
            const uint8_t* e = sector.data() + offset;
            if (e[0] == 0) return true;  // end of the directory
            if (e[0] == 0xE5) {
                longName.clear();
                continue;
            }
            if ((e[11] & 0x3F) == kAttrLongName) {
                const int order = e[0] & 0x1F;
                if (order < 1 || order > 20) continue;
                if (longName.size() < static_cast<size_t>(order) * 13) longName.resize(static_cast<size_t>(order) * 13, 0);
                static const int at[13] = {1, 3, 5, 7, 9, 14, 16, 18, 20, 22, 24, 28, 30};
                for (int i = 0; i < 13; ++i) longName[(order - 1) * 13 + i] = le16(e + at[i]);
                continue;
            }
            if (!(e[11] & kAttrVolumeLabel) && e[0] != '.') {
                out.push_back({nameOf(e, longName), fat.startOf(e), le32(e + 28), (e[11] & kAttrDirectory) != 0});
            }
            longName.clear();
        }
    }
    return true;
}

std::vector<uint64_t> sectorsOf(const Fat& fat, const std::vector<uint32_t>& chain) {
    std::vector<uint64_t> sectors;
    sectors.reserve(chain.size() * fat.fs->csize);
    for (const uint32_t cluster : chain) {
        for (unsigned int i = 0; i < fat.fs->csize; ++i) sectors.push_back(fat.clusterSector(cluster) + i);
    }
    return sectors;
}

// ---- the scan ----------------------------------------------------------------------------------------------------

struct Scan {
    bool readable = true;       // FAT and every folder
    bool copiesMatch = true;
    int brokenChains = 0;       // a named chain runs into free, bad or nonsense clusters
    int crossLinks = 0;         // two names share clusters (or a chain loops)
    int shortFiles = 0;         // size says more than the clusters hold
    uint32_t lostClusters = 0;  // allocated, but no name leads to them
    uint32_t freeClusters = 0;
    bool counterWrong = false;
    bool unclean = false;
    std::vector<uint8_t> used;  // per cluster: reached from the root

    // Writing anything could destroy what a recovery tool needs.
    bool unsafe() const { return !readable || !copiesMatch || brokenChains > 0 || crossLinks > 0; }
    bool damaged() const { return unsafe() || shortFiles > 0; }
};

// Follows the chain of a named file from [start]; false when it is broken or shared.
bool claimChain(const Fat& fat, Scan& scan, uint32_t start, std::vector<uint32_t>& chain) {
    chain.clear();
    for (uint32_t cluster = start;;) {
        if (!fat.isCluster(cluster)) break;
        if (scan.used[cluster]) {
            ++scan.crossLinks;
            return false;
        }
        const uint32_t next = fat.get(cluster);
        if (next == kFree || next == kBad) break;
        scan.used[cluster] = 1;
        chain.push_back(cluster);
        if (next == kEnd) return true;
        cluster = next;
    }
    ++scan.brokenChains;
    return false;
}

void walkTree(const Fat& fat, Scan& scan, const FsRepairLog& log) {
    struct Pending {
        std::string path;
        std::vector<uint64_t> sectors;
    };
    std::vector<Pending> pending;
    std::vector<uint32_t> chain;
    if (fat.fs->fs_type == FS_FAT32) {
        if (!claimChain(fat, scan, static_cast<uint32_t>(fat.fs->dirbase), chain)) log("The root folder is damaged.");
        pending.push_back({"", sectorsOf(fat, chain)});
    } else {
        std::vector<uint64_t> sectors;
        const uint32_t ss = sectorSize(fat.fs);
        for (uint32_t i = 0; i < (static_cast<uint32_t>(fat.fs->n_rootdir) * 32 + ss - 1) / ss; ++i) {
            sectors.push_back(static_cast<uint64_t>(fat.fs->dirbase) + i);
        }
        pending.push_back({"", std::move(sectors)});
    }
    std::vector<Entry> entries;
    while (!pending.empty()) {
        const Pending dir = std::move(pending.back());
        pending.pop_back();
        entries.clear();
        if (!readEntries(fat, dir.sectors, entries)) {
            scan.readable = false;
            log("Folder /" + dir.path + " cannot be read completely.");
        }
        for (const Entry& entry : entries) {
            const std::string path = dir.path.empty() ? entry.name : dir.path + "/" + entry.name;
            if (entry.start == 0) {
                if (entry.isDir) {
                    ++scan.brokenChains;
                    log("Folder /" + path + " has lost its location.");
                } else if (entry.size > 0) {
                    ++scan.shortFiles;
                    log("/" + path + " has a size but no data.");
                }
                continue;
            }
            if (!claimChain(fat, scan, entry.start, chain)) {
                log("/" + path + " has a damaged cluster chain.");
                continue;
            }
            if (entry.isDir) {
                pending.push_back({path, sectorsOf(fat, chain)});
            } else if (entry.size > chain.size() * fat.clusterBytes()) {
                ++scan.shortFiles;
                log("/" + path + " is shorter on disk than its size says.");
            }
        }
    }
}

bool scanFat(FATFS* fs, Fat& fat, Scan& scan, uint32_t cachedFree, const FsRepairLog& log) {
    fat.fs = fs;
    if (!fat.load()) {
        log(static_cast<uint64_t>(fs->n_fatent) * 4 > kMaxFatBytes ? "This volume is too large to check here."
                                                                  : "The file allocation table cannot be read.");
        return false;
    }
    scan.used.assign(fs->n_fatent, 0);
    scan.copiesMatch = fat.copiesMatch();
    scan.unclean = fat.isUnclean();
    walkTree(fat, scan, log);
    for (uint32_t cluster = 2; cluster < fs->n_fatent; ++cluster) {
        const uint32_t value = fat.get(cluster);
        if (value == kFree) ++scan.freeClusters;
        else if (value != kBad && !scan.used[cluster]) ++scan.lostClusters;
    }
    scan.counterWrong = cachedFree <= fs->n_fatent - 2 && cachedFree != scan.freeClusters;

    if (scan.unclean) log("The volume was not shut down cleanly.");
    if (!scan.copiesMatch) log("The two copies of the file allocation table differ; one of them may still be good.");
    if (scan.crossLinks > 0) log(std::to_string(scan.crossLinks) + " file(s) share clusters with another file.");
    if (scan.lostClusters > 0) {
        log(std::to_string(scan.lostClusters) + " cluster(s) hold data that no file name leads to.");
    }
    if (scan.counterWrong) log("The free-space count is wrong.");
    return true;
}

// ---- lost chains -------------------------------------------------------------------------------------------------

struct LostChain {
    std::vector<uint32_t> clusters;
    bool mustTerminate = false;  // runs into something that is not part of it
};

struct Found {
    uint32_t start;
    bool isDir;
    uint64_t bytes;
};

class LostData {
public:
    LostData(Fat& fat, const Scan& scan) : fat_(fat), lost_(fat.fs->n_fatent, 0) {
        std::vector<uint8_t> targeted(fat.fs->n_fatent, 0);
        for (uint32_t c = 2; c < fat.fs->n_fatent; ++c) {
            const uint32_t value = fat.get(c);
            if (value == kFree || value == kBad || scan.used[c]) continue;
            lost_[c] = 1;
            if (fat.isCluster(value)) targeted[value] = 1;
        }
        for (uint32_t c = 2; c < fat.fs->n_fatent; ++c) {
            if (lost_[c] && !targeted[c]) heads_.push_back(c);
        }
        for (const uint32_t head : heads_) headSet_.insert(head);
    }

    // Splits the lost clusters into folders (with their contents) and loose files.
    std::vector<Found> collect() {
        std::vector<Found> out;
        collectFolders(out);
        for (const uint32_t head : heads_) takeLoose(head, out);
        for (uint32_t c = 2; c < fat_.fs->n_fatent; ++c) {
            if (lost_[c]) takeLoose(c, out);  // only loops are left
        }
        return out;
    }

    const std::vector<uint32_t>& chainEnds() const { return ends_; }

private:
    LostChain chainFrom(uint32_t head) const {
        LostChain chain;
        std::unordered_set<uint32_t> seen;
        for (uint32_t c = head;;) {
            chain.clusters.push_back(c);
            seen.insert(c);
            const uint32_t next = fat_.get(c);
            if (next == kEnd) break;
            if (!fat_.isCluster(next) || !lost_[next] || seen.count(next)) {
                chain.mustTerminate = true;
                break;
            }
            c = next;
        }
        return chain;
    }

    void take(const LostChain& chain) {
        for (const uint32_t c : chain.clusters) lost_[c] = 0;
        if (chain.mustTerminate) ends_.push_back(chain.clusters.back());
    }

    void takeLoose(uint32_t head, std::vector<Found>& out) {
        if (!lost_[head]) return;
        const LostChain chain = chainFrom(head);
        take(chain);
        out.push_back({head, false, chain.clusters.size() * fat_.clusterBytes()});
    }

    bool looksLikeFolder(uint32_t head) const {
        std::vector<uint8_t> sector(sectorSize(fat_.fs));
        if (!readSectors(fat_.fs, fat_.clusterSector(head), sector.data())) return false;
        const uint8_t* dot = sector.data();
        const uint8_t* dotDot = dot + 32;
        return std::memcmp(dot, ".          ", 11) == 0 && (dot[11] & kAttrDirectory) && fat_.startOf(dot) == head &&
               std::memcmp(dotDot, "..         ", 11) == 0 && (dotDot[11] & kAttrDirectory);
    }

    // A lost folder comes back as a folder only if everything it names is itself intact lost data: otherwise a
    // recovered name could share clusters with a live file, and deleting it would destroy that file.
    bool subtree(uint32_t head, std::vector<LostChain>& chains, std::unordered_set<uint32_t>& claimed) const {
        const LostChain dir = chainFrom(head);
        if (dir.mustTerminate) return false;
        for (const uint32_t c : dir.clusters) {
            if (!claimed.insert(c).second) return false;
        }
        chains.push_back(dir);
        std::vector<Entry> entries;
        if (!readEntries(fat_, sectorsOf(fat_, dir.clusters), entries)) return false;
        for (const Entry& entry : entries) {
            if (entry.start == 0) {
                if (entry.isDir) return false;
                continue;
            }
            if (!fat_.isCluster(entry.start) || !lost_[entry.start] || !headSet_.count(entry.start)) return false;
            if (entry.isDir) {
                if (!looksLikeFolder(entry.start) || !subtree(entry.start, chains, claimed)) return false;
                continue;
            }
            const LostChain file = chainFrom(entry.start);
            if (file.mustTerminate) return false;
            for (const uint32_t c : file.clusters) {
                if (!claimed.insert(c).second) return false;
            }
            chains.push_back(file);
        }
        return true;
    }

    void collectFolders(std::vector<Found>& out) {
        std::vector<uint32_t> folders;
        std::unordered_set<uint32_t> nested;
        for (const uint32_t head : heads_) {
            if (!looksLikeFolder(head)) continue;
            folders.push_back(head);
            std::vector<Entry> entries;
            if (readEntries(fat_, sectorsOf(fat_, chainFrom(head).clusters), entries)) {
                for (const Entry& entry : entries) nested.insert(entry.start);
            }
        }
        for (const uint32_t head : folders) {
            if (nested.count(head) || !lost_[head]) continue;
            std::vector<LostChain> chains;
            std::unordered_set<uint32_t> claimed;
            if (!subtree(head, chains, claimed)) continue;
            for (const LostChain& chain : chains) take(chain);
            out.push_back({head, true, 0});
        }
    }

    Fat& fat_;
    std::vector<uint8_t> lost_;  // still to be given a name
    std::vector<uint32_t> heads_;
    std::unordered_set<uint32_t> headSet_;
    std::vector<uint32_t> ends_;
};

// Gives each recovered chain a name in a new /FOUND.nnn folder. False when one could not be saved.
bool saveFound(FATFS* fs, const std::string& drive, const std::vector<Found>& found, const Fat& fat,
               const FsRepairLog& log) {
    std::string folder;
    std::string folderName;
    for (int n = 0; n < 1000; ++n) {
        char name[16];
        std::snprintf(name, sizeof(name), "FOUND.%03d", n);
        const std::string path = drive + "/" + name;
        const FRESULT result = f_mkdir(path.c_str());
        if (result == FR_EXIST) continue;
        if (result == FR_OK) {
            folder = path;
            folderName = name;
        }
        break;
    }
    DIR dir{};
    if (folder.empty() || f_opendir(&dir, folder.c_str()) != FR_OK) {
        log("Could not create a FOUND folder (is the volume full?). The lost data was left where it is.");
        return false;
    }
    const uint32_t folderCluster = static_cast<uint32_t>(dir.obj.sclust);
    f_closedir(&dir);

    bool all = true;
    unsigned int files = 0, folders = 0;
    for (const Found& item : found) {
        char name[24];
        if (item.isDir) std::snprintf(name, sizeof(name), "DIR%05u", folders++);
        else std::snprintf(name, sizeof(name), "FILE%04u.CHK", files++);
        const std::string path = folder + "/" + name;
        FIL file{};
        if (f_open(&file, path.c_str(), FA_CREATE_NEW | FA_WRITE) != FR_OK) {
            log(std::string("Could not create ") + name + "; that data was left where it is.");
            all = false;
            continue;
        }
        const uint64_t entrySector = file.dir_sect;
        const size_t entryOffset = static_cast<size_t>(file.dir_ptr - fs->win);
        file.obj.sclust = item.start;
        file.obj.objsize = static_cast<FSIZE_t>(std::min<uint64_t>(item.bytes, 0xFFFFFFFFull));
        file.flag |= kFileModified;
        if (f_close(&file) != FR_OK) {
            log(std::string("Could not save ") + name + ".");
            all = false;
            continue;
        }
        if (item.isDir) {
            // Turn the new entry into a folder, and point its ".." at FOUND.
            std::vector<uint8_t> sector(sectorSize(fs));
            bool ok = readSectors(fs, entrySector, sector.data());
            if (ok) {
                sector[entryOffset + 11] = kAttrDirectory;
                put32(sector.data() + entryOffset + 28, 0);
                ok = writeSectors(fs, entrySector, sector.data());
                if (ok && fs->winsect == entrySector) std::memcpy(fs->win, sector.data(), sector.size());
            }
            if (ok) ok = readSectors(fs, fat.clusterSector(item.start), sector.data());
            if (ok) {
                uint8_t* dotDot = sector.data() + 32;
                put16(dotDot + 26, folderCluster);
                put16(dotDot + 20, fs->fs_type == FS_FAT32 ? folderCluster >> 16 : 0);
                ok = writeSectors(fs, fat.clusterSector(item.start), sector.data());
            }
            if (!ok) {
                log(std::string("Could not restore the folder ") + name + ".");
                all = false;
                continue;
            }
        }
        log("Recovered a lost " + std::string(item.isDir ? "folder" : "file") + " to /" + folderName + "/" + name);
    }
    return all;
}

// Writes the FAT32 FSInfo free count (other systems trust it) and FatFs's cached copy.
bool saveFreeCount(FATFS* fs, uint32_t freeClusters) {
    fs->free_clst = freeClusters;
    if (fs->fs_type != FS_FAT32) return true;
    std::vector<uint8_t> boot(sectorSize(fs));
    if (!readSectors(fs, fs->volbase, boot.data())) return false;
    const uint16_t reserved = le16(boot.data() + 14);
    const uint16_t info = le16(boot.data() + 48);
    if (info == 0 || info >= reserved) return true;  // no FSInfo sector
    std::vector<uint8_t> sector(sectorSize(fs));
    if (!readSectors(fs, static_cast<uint64_t>(fs->volbase) + info, sector.data())) return false;
    if (le32(sector.data()) != 0x41615252u || le32(sector.data() + 484) != 0x61417272u) return true;
    put32(sector.data() + 488, freeClusters);
    return writeSectors(fs, static_cast<uint64_t>(fs->volbase) + info, sector.data());
}

// ---- exFAT -------------------------------------------------------------------------------------------------------

bool exFatFoldersReadable(const std::string& root, const FsRepairLog& log) {
    std::vector<std::string> pending{root};
    bool healthy = true;
    while (!pending.empty()) {
        const std::string path = std::move(pending.back());
        pending.pop_back();
        DIR dir{};
        FILINFO info{};
        FRESULT result = f_opendir(&dir, path.c_str());
        if (result == FR_OK) {
            while ((result = f_readdir(&dir, &info)) == FR_OK && info.fname[0]) {
                if (info.fattrib & AM_DIR) pending.push_back(path + "/" + info.fname);
            }
            f_closedir(&dir);
        }
        if (result != FR_OK) {
            healthy = false;
            log("Folder " + path.substr(root.size()) + "/ cannot be read completely.");
        }
    }
    return healthy;
}

FsHealth exFat(FATFS* fs, const std::string& drive, bool repair, const FsRepairLog& log) {
    std::vector<uint8_t> boot(sectorSize(fs));
    if (!readSectors(fs, fs->volbase, boot.data())) return FsHealth::kNeedsExternalTool;
    const bool unclean = (le16(boot.data() + 0x6A) & 0x0002) != 0;
    if (unclean) log("The volume was not shut down cleanly.");
    const DWORD cached = fs->free_clst;
    const bool readable = exFatFoldersReadable(drive, log);

    DWORD fresh = 0;
    FATFS* mounted = nullptr;
    fs->free_clst = 0xFFFFFFFF;  // makes f_getfree() count the allocation bitmap again
    const bool counted = f_getfree(drive.c_str(), &fresh, &mounted) == FR_OK;
    const bool counterWrong = counted && cached <= fs->n_fatent - 2 && cached != fresh;
    if (!repair) fs->free_clst = cached;
    if (counterWrong) log("The free-space count is wrong.");

    if (!readable || !counted) {
        if (repair) log("Nothing was changed. Copy your files out, then run chkdsk /f on this volume in Windows.");
        return FsHealth::kNeedsExternalTool;
    }
    if (!repair) return unclean || counterWrong ? FsHealth::kRepairable : FsHealth::kClean;
    if (unclean) {
        if (!readSectors(fs, fs->volbase, boot.data())) return FsHealth::kNeedsExternalTool;
        put16(boot.data() + 0x6A, le16(boot.data() + 0x6A) & ~0x0002u);
        if (!writeSectors(fs, fs->volbase, boot.data())) return FsHealth::kNeedsExternalTool;
        if (fs->winsect == fs->volbase) std::memcpy(fs->win, boot.data(), boot.size());
        log("Cleared the dirty flag: every folder can be read. This is not a full chkdsk.");
    }
    return FsHealth::kClean;
}

}  // namespace

FsHealth fatCheckVolume(FATFS* fs, const char* path, const FsRepairLog& log) {
    if (fs->fs_type == FS_EXFAT) return exFat(fs, path, false, log);
    Fat fat;
    Scan scan;
    if (!scanFat(fs, fat, scan, fs->free_clst, log)) return FsHealth::kNeedsExternalTool;
    if (scan.damaged()) return FsHealth::kNeedsExternalTool;
    return scan.lostClusters > 0 || scan.counterWrong || scan.unclean ? FsHealth::kRepairable : FsHealth::kClean;
}

FsHealth fatRepairVolume(FATFS* fs, const char* path, const FsRepairLog& log) {
    if (fs->fs_type == FS_EXFAT) return exFat(fs, path, true, log);
    const uint32_t cachedFree = fs->free_clst;
    Fat fat;
    Scan scan;
    if (!scanFat(fs, fat, scan, cachedFree, log)) return FsHealth::kNeedsExternalTool;
    if (scan.unsafe()) {
        log("Nothing was changed, so that recovery tools still find everything. Copy your files out, then run "
            "chkdsk on this volume.");
        return FsHealth::kNeedsExternalTool;
    }
    const bool mayClearFlag = scan.unclean && !scan.damaged();
    if (scan.lostClusters == 0 && !scan.counterWrong && !mayClearFlag) {
        return scan.damaged() ? FsHealth::kNeedsExternalTool : FsHealth::kClean;  // nothing to write
    }

    bool recovered = true;
    if (scan.lostClusters > 0) {
        LostData lost(fat, scan);
        const std::vector<Found> found = lost.collect();
        for (const uint32_t cluster : lost.chainEnds()) fat.endChainAt(cluster);
        // Remount so FatFs forgets any FAT sector it had cached before using it again.
        if (!fat.flush() || f_mount(fs, path, 1) != FR_OK) {
            log("Writing to the volume failed.");
            return FsHealth::kNeedsExternalTool;
        }
        recovered = saveFound(fs, path, found, fat, log);
        if (f_mount(fs, path, 1) != FR_OK) return FsHealth::kNeedsExternalTool;
    }

    Fat after;
    Scan now;
    if (!scanFat(fs, after, now, 0xFFFFFFFFu, [](const std::string&) {})) return FsHealth::kNeedsExternalTool;
    if (!saveFreeCount(fs, now.freeClusters)) {
        log("The free-space count could not be saved.");
        return FsHealth::kNeedsExternalTool;
    }
    if (!recovered || now.damaged() || now.lostClusters > 0) {
        log("Problems remain that this app will not rewrite. Copy your files out, then run chkdsk on this volume.");
        return FsHealth::kNeedsExternalTool;
    }
    if (now.unclean) {
        after.markClean();
        if (!after.flush() || f_mount(fs, path, 1) != FR_OK) return FsHealth::kNeedsExternalTool;
        log("Marked the volume as cleanly shut down.");
    }
    disk_ioctl(fs->pdrv, CTRL_SYNC, nullptr);
    return FsHealth::kClean;
}
