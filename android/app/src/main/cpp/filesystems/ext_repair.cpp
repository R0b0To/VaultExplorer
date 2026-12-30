#include "ext_repair.h"

#include <algorithm>
#include <cstring>
#include <ctime>
#include <unordered_map>
#include <unordered_set>
#include <vector>

namespace {

struct Entry {
    ext2_ino_t ino;
    std::string name;
    int type;  // EXT2_FT_*, 0 when the filesystem does not record it

    bool isDot() const { return name == "." || name == ".."; }
};

int collectEntry(ext2_ino_t, int, struct ext2_dir_entry* entry, int, int, char*, void* data) {
    if (!entry->inode) return 0;
    const unsigned int length = ext2fs_dirent_name_len(entry);
    static_cast<std::vector<Entry>*>(data)->push_back(
        {entry->inode, std::string(entry->name, length), ext2fs_dirent_file_type(entry)});
    return 0;
}

// Every entry, "." and ".." included.
bool listAll(ext2_filsys fs, ext2_ino_t dir, std::vector<Entry>& out) {
    out.clear();
    return ext2fs_dir_iterate2(fs, dir, 0, nullptr, collectEntry, &out) == 0;
}

// The files and folders inside [dir].
bool listDirectory(ext2_filsys fs, ext2_ino_t dir, std::vector<Entry>& out) {
    const bool complete = listAll(fs, dir, out);
    out.erase(std::remove_if(out.begin(), out.end(), [](const Entry& e) { return e.isDot(); }), out.end());
    return complete;
}

int entryType(__u16 mode) {
    if (LINUX_S_ISREG(mode)) return EXT2_FT_REG_FILE;
    if (LINUX_S_ISDIR(mode)) return EXT2_FT_DIR;
    if (LINUX_S_ISLNK(mode)) return EXT2_FT_SYMLINK;
    if (LINUX_S_ISCHR(mode)) return EXT2_FT_CHRDEV;
    if (LINUX_S_ISBLK(mode)) return EXT2_FT_BLKDEV;
    if (LINUX_S_ISFIFO(mode)) return EXT2_FT_FIFO;
    if (LINUX_S_ISSOCK(mode)) return EXT2_FT_SOCK;
    return EXT2_FT_UNKNOWN;
}

// An inode that holds a file: deleted ones have no links and a deletion time.
bool isLive(const struct ext2_inode& inode) {
    return inode.i_links_count > 0 && inode.i_mode != 0 && inode.i_dtime == 0;
}

// Inodes the filesystem itself owns: allocated, but named by no directory.
bool isSystemInode(ext2_filsys fs, ext2_ino_t ino, const struct ext2_inode& inode) {
    const struct ext2_super_block* sb = fs->super;
    return ino == sb->s_journal_inum || ino == sb->s_usr_quota_inum || ino == sb->s_grp_quota_inum ||
           ino == sb->s_prj_quota_inum || ino == sb->s_orphan_file_inum ||
           (inode.i_flags & EXT4_EA_INODE_FL) != 0;
}

// Inodes in the part of a table that was never initialized hold whatever was on the disk before.
bool neverUsed(ext2_filsys fs, ext2_ino_t ino) {
    if (!ext2fs_has_group_desc_csum(fs)) return false;
    const dgrp_t group = (ino - 1) / fs->super->s_inodes_per_group;
    const ext2_ino_t index = (ino - 1) % fs->super->s_inodes_per_group;
    return ext2fs_bg_flags_test(fs, group, EXT2_BG_INODE_UNINIT) ||
           index >= fs->super->s_inodes_per_group - ext2fs_bg_itable_unused(fs, group);
}

bool needsJournalReplay(ext2_filsys fs) {
    return EXT2_HAS_INCOMPAT_FEATURE(fs->super, EXT3_FEATURE_INCOMPAT_RECOVER) != 0;
}

bool isMarkedDirty(ext2_filsys fs) {
    return (fs->super->s_state & EXT2_VALID_FS) == 0 || (fs->super->s_state & EXT2_ERROR_FS) != 0;
}

struct Scan {
    bool treeComplete = true;    // every reachable directory could be listed
    bool inodesReadable = true;
    bool blocksComplete = true;  // every file's block list could be followed
    int badEntries = 0;          // names that point at nothing usable
    uint64_t sharedBlocks = 0;   // blocks claimed by two files
    std::unordered_map<ext2_ino_t, uint32_t> references;  // names found for each inode
    std::unordered_set<ext2_ino_t> directories;           // reachable from the root
    std::vector<ext2_ino_t> unmarkedInodes;               // named, but marked free
    std::vector<ext2_ino_t> underLinked;                  // files with more names than their link count says
    std::unordered_map<ext2_ino_t, uint32_t> subfolders;  // per reachable folder
    std::vector<std::pair<ext2_ino_t, uint32_t>> surplusLinks;  // inode, correct count (only for a sound tree)
    std::vector<ext2_ino_t> orphans;                      // live, but named nowhere reachable
    std::vector<blk64_t> unmarkedBlocks;                  // used by a file, but marked free
    std::vector<blk64_t> leakedBlocks;                    // marked used, but used by nothing
    bool countersWrong = false;

    bool damaged() const {
        return !treeComplete || !inodesReadable || !blocksComplete || badEntries > 0 || sharedBlocks > 0;
    }
    bool inconsistent() const {
        return !unmarkedInodes.empty() || !underLinked.empty() || !surplusLinks.empty() || !orphans.empty() ||
               !unmarkedBlocks.empty() || !leakedBlocks.empty() || countersWrong;
    }
};

void walkTree(ext2_filsys fs, Scan& scan, const FsRepairLog& log) {
    struct Pending {
        ext2_ino_t ino;
        ext2_ino_t parent;
        std::string path;
    };
    std::vector<Pending> pending{{EXT2_ROOT_INO, EXT2_ROOT_INO, ""}};
    const bool recordsType = ext2fs_has_feature_filetype(fs->super);
    scan.directories.insert(EXT2_ROOT_INO);
    std::vector<Entry> entries;
    while (!pending.empty()) {
        const Pending dir = std::move(pending.back());
        pending.pop_back();
        if (!listAll(fs, dir.ino, entries)) {
            scan.treeComplete = false;
            log("Folder /" + dir.path + " is damaged and cannot be read completely.");
        }
        int dots = 0;
        for (const Entry& entry : entries) {
            if (entry.isDot()) {
                const bool typeOk = !recordsType || entry.type == EXT2_FT_UNKNOWN || entry.type == EXT2_FT_DIR;
                if (typeOk && entry.ino == (entry.name == "." ? dir.ino : dir.parent)) ++dots;
            }
        }
        if (dots != 2) {
            ++scan.badEntries;
            log("Folder /" + dir.path + " has damaged \".\" or \"..\" entries.");
        }
        for (const Entry& entry : entries) {
            if (entry.isDot()) continue;
            const std::string path = dir.path.empty() ? entry.name : dir.path + "/" + entry.name;
            struct ext2_inode inode{};
            if (entry.ino > fs->super->s_inodes_count || ext2fs_read_inode(fs, entry.ino, &inode) != 0) {
                ++scan.badEntries;
                log("/" + path + " points at data that cannot be read (left in place).");
                continue;
            }
            if (inode.i_links_count == 0 || inode.i_mode == 0) {
                ++scan.badEntries;
                log("/" + path + " points at a deleted file (left in place).");
                continue;
            }
            ++scan.references[entry.ino];
            if (recordsType && entry.type != EXT2_FT_UNKNOWN && entry.type != entryType(inode.i_mode)) {
                ++scan.badEntries;
                log("/" + path + " has a damaged directory entry.");
            }
            if (LINUX_S_ISDIR(inode.i_mode)) {
                ++scan.subfolders[dir.ino];
                if (scan.directories.insert(entry.ino).second) {
                    pending.push_back({entry.ino, dir.ino, path});
                } else {
                    ++scan.badEntries;
                    log("Folder /" + path + " is linked into the tree twice.");
                }
            }
        }
    }
}

void findOrphans(ext2_filsys fs, Scan& scan) {
    for (const auto& reference : scan.references) {
        if (!ext2fs_test_inode_bitmap2(fs->inode_map, reference.first)) scan.unmarkedInodes.push_back(reference.first);
        struct ext2_inode inode{};
        if (ext2fs_read_inode(fs, reference.first, &inode) == 0 && !LINUX_S_ISDIR(inode.i_mode) &&
            inode.i_links_count < reference.second) {
            scan.underLinked.push_back(reference.first);
        }
    }
    // The inode table, not the bitmap, is the authority: a live file the bitmap calls free is still a file, and
    // treating its blocks as unused would let them be overwritten.
    for (ext2_ino_t ino = EXT2_FIRST_INO(fs->super); ino <= fs->super->s_inodes_count; ++ino) {
        const bool marked = ext2fs_test_inode_bitmap2(fs->inode_map, ino) != 0;
        if (scan.references.count(ino) || (!marked && neverUsed(fs, ino))) continue;
        struct ext2_inode inode{};
        if (ext2fs_read_inode(fs, ino, &inode) != 0) {
            scan.inodesReadable = false;
            continue;
        }
        if (!isLive(inode) || isSystemInode(fs, ino, inode)) continue;
        scan.orphans.push_back(ino);
        if (!marked) scan.unmarkedInodes.push_back(ino);
    }
}

// Link counts that are too high only leak space, and lowering one is only safe once every name has been seen --
// including the names inside lost folders, so not before those are reconnected.
void findSurplusLinks(ext2_filsys fs, Scan& scan) {
    if (!scan.treeComplete || !scan.inodesReadable || scan.badEntries > 0 || !scan.orphans.empty()) return;
    struct ext2_inode inode{};
    for (const auto& reference : scan.references) {
        if (ext2fs_read_inode(fs, reference.first, &inode) == 0 && !LINUX_S_ISDIR(inode.i_mode) &&
            inode.i_links_count > reference.second) {
            scan.surplusLinks.emplace_back(reference.first, reference.second);
        }
    }
    for (const ext2_ino_t dir : scan.directories) {
        const auto found = scan.subfolders.find(dir);
        const uint32_t expected = 2 + (found == scan.subfolders.end() ? 0 : found->second);
        // 1 means "too many sub-folders to count" (dir_nlink).
        if (ext2fs_read_inode(fs, dir, &inode) == 0 && inode.i_links_count != 1 && expected < 65000 &&
            inode.i_links_count != expected) {
            scan.surplusLinks.emplace_back(dir, expected);
        }
    }
}

struct BlockClaims {
    ext2fs_block_bitmap all = nullptr;    // everything something uses
    ext2fs_block_bitmap files = nullptr;  // file data only, to spot blocks two files share
    bool detectSharing = false;
    bool valid = true;
    uint64_t shared = 0;
};

int claimBlock(ext2_filsys fs, blk64_t* block, e2_blkcnt_t, blk64_t, int, void* data) {
    auto* claims = static_cast<BlockClaims*>(data);
    if (*block == 0) return 0;
    if (*block < fs->super->s_first_data_block || *block >= ext2fs_blocks_count(fs->super)) {
        claims->valid = false;
        return 0;
    }
    if (claims->detectSharing) {
        if (ext2fs_test_block_bitmap2(claims->files, *block)) ++claims->shared;
        ext2fs_mark_block_bitmap2(claims->files, *block);
    }
    ext2fs_mark_block_bitmap2(claims->all, *block);
    return 0;
}

void claimMetadata(ext2_filsys fs, ext2fs_block_bitmap map) {
    const blk64_t total = ext2fs_blocks_count(fs->super);
    for (dgrp_t group = 0; group < fs->group_desc_count; ++group) {
        ext2fs_reserve_super_and_bgd(fs, group, map);
        ext2fs_mark_block_bitmap2(map, ext2fs_block_bitmap_loc(fs, group));
        ext2fs_mark_block_bitmap2(map, ext2fs_inode_bitmap_loc(fs, group));
        const blk64_t table = ext2fs_inode_table_loc(fs, group);
        for (unsigned int i = 0; i < fs->inode_blocks_per_group; ++i) {
            if (table + i < total) ext2fs_mark_block_bitmap2(map, table + i);
        }
    }
    if (ext2fs_has_feature_mmp(fs->super) && fs->super->s_mmp_block > fs->super->s_first_data_block &&
        fs->super->s_mmp_block < total) {
        ext2fs_mark_block_bitmap2(map, fs->super->s_mmp_block);
    }
}

void compareBlocks(ext2_filsys fs, Scan& scan) {
    BlockClaims claims;
    if (ext2fs_allocate_block_bitmap(fs, "blocks in use", &claims.all) != 0 ||
        ext2fs_allocate_block_bitmap(fs, "file blocks", &claims.files) != 0) {
        if (claims.all) ext2fs_free_block_bitmap(claims.all);
        scan.blocksComplete = false;
        return;
    }
    ext2fs_clear_block_bitmap(claims.all);
    ext2fs_clear_block_bitmap(claims.files);
    claimMetadata(fs, claims.all);

    const blk64_t total = ext2fs_blocks_count(fs->super);
    const std::unordered_set<ext2_ino_t> orphans(scan.orphans.begin(), scan.orphans.end());
    for (ext2_ino_t ino = 1; ino <= fs->super->s_inodes_count; ++ino) {
        if (!ext2fs_test_inode_bitmap2(fs->inode_map, ino) && !scan.references.count(ino) && !orphans.count(ino)) {
            continue;
        }
        struct ext2_inode inode{};
        if (ext2fs_read_inode(fs, ino, &inode) != 0) {
            claims.valid = false;
            continue;
        }
        const blk64_t attributes = ext2fs_file_acl_block(fs, &inode);
        if (attributes) {
            if (attributes >= fs->super->s_first_data_block && attributes < total) {
                ext2fs_mark_block_bitmap2(claims.all, attributes);
            } else {
                claims.valid = false;
            }
        }
        if (!ext2fs_inode_has_valid_blocks2(fs, &inode)) continue;  // short symlinks, devices, inline data
        // Reserved inodes overlap filesystem metadata by design, and clusters are shared between blocks.
        claims.detectSharing = EXT2FS_CLUSTER_RATIO(fs) == 1 &&
                               (ino == EXT2_ROOT_INO || ino >= EXT2_FIRST_INO(fs->super));
        const errcode_t error = ext2fs_block_iterate3(fs, ino, BLOCK_FLAG_READ_ONLY, nullptr, claimBlock, &claims);
        if (error != 0 && error != EXT2_ET_INLINE_DATA_CANT_ITERATE) claims.valid = false;
    }
    scan.blocksComplete = claims.valid;
    scan.sharedBlocks = claims.shared;
    for (blk64_t block = fs->super->s_first_data_block; block < total; block += EXT2FS_CLUSTER_RATIO(fs)) {
        const bool marked = ext2fs_test_block_bitmap2(fs->block_map, block) != 0;
        const bool used = ext2fs_test_block_bitmap2(claims.all, block) != 0;
        if (used && !marked) scan.unmarkedBlocks.push_back(block);
        // With an unreadable block list, "nothing uses it" cannot be known.
        if (marked && !used && claims.valid) scan.leakedBlocks.push_back(block);
    }
    ext2fs_free_block_bitmap(claims.files);
    ext2fs_free_block_bitmap(claims.all);
}

// Compares (and with [apply] rewrites) the free block / inode counters against the bitmaps.
bool reconcileCounters(ext2_filsys fs, bool apply) {
    bool differs = false;
    uint64_t freeClusters = 0;
    uint64_t freeInodes = 0;
    for (dgrp_t group = 0; group < fs->group_desc_count; ++group) {
        uint32_t groupBlocks = 0;
        const blk64_t first = ext2fs_group_first_block2(fs, group);
        const blk64_t last = ext2fs_group_last_block2(fs, group);
        for (blk64_t block = first; block <= last; block += EXT2FS_CLUSTER_RATIO(fs)) {
            if (!ext2fs_test_block_bitmap2(fs->block_map, block)) ++groupBlocks;
        }
        uint32_t groupInodes = 0;
        const ext2_ino_t firstIno = group * fs->super->s_inodes_per_group + 1;
        for (ext2_ino_t i = 0; i < fs->super->s_inodes_per_group; ++i) {
            if (!ext2fs_test_inode_bitmap2(fs->inode_map, firstIno + i)) ++groupInodes;
        }
        freeClusters += groupBlocks;
        freeInodes += groupInodes;
        if (ext2fs_bg_free_blocks_count(fs, group) != groupBlocks ||
            ext2fs_bg_free_inodes_count(fs, group) != groupInodes) {
            differs = true;
            if (apply) {
                ext2fs_bg_free_blocks_count_set(fs, group, groupBlocks);
                ext2fs_bg_free_inodes_count_set(fs, group, groupInodes);
                ext2fs_group_desc_csum_set(fs, group);
            }
        }
    }
    const uint64_t freeBlocks = freeClusters * EXT2FS_CLUSTER_RATIO(fs);
    if (ext2fs_free_blocks_count(fs->super) != freeBlocks || fs->super->s_free_inodes_count != freeInodes) {
        differs = true;
        if (apply) {
            ext2fs_free_blocks_count_set(fs->super, freeBlocks);
            fs->super->s_free_inodes_count = static_cast<__u32>(freeInodes);
        }
    }
    if (differs && apply) ext2fs_mark_super_dirty(fs);
    return differs;
}

Scan scanFilesystem(ext2_filsys fs, const FsRepairLog& log) {
    Scan scan;
    walkTree(fs, scan, log);
    findOrphans(fs, scan);
    findSurplusLinks(fs, scan);
    compareBlocks(fs, scan);
    scan.countersWrong = reconcileCounters(fs, false);
    return scan;
}

void report(const Scan& scan, const FsRepairLog& log) {
    auto count = [&log](size_t n, const char* what) {
        if (n > 0) log(std::to_string(n) + what);
    };
    if (!scan.inodesReadable) log("Part of the inode table cannot be read.");
    if (!scan.blocksComplete) log("Some files' block lists cannot be followed.");
    count(scan.sharedBlocks, " block(s) are claimed by two files.");
    count(scan.orphans.size(), " file(s) or folder(s) are not in any folder; repair puts them in /lost+found.");
    count(scan.unmarkedInodes.size(), " file(s) in use are marked as free.");
    count(scan.underLinked.size() + scan.surplusLinks.size(), " link count(s) are wrong.");
    count(scan.unmarkedBlocks.size(), " block(s) in use are marked as free.");
    count(scan.leakedBlocks.size(), " block(s) are marked as used by nothing (lost free space).");
    if (scan.countersWrong) log("The free-space counters are wrong.");
}

// ---- reconnecting orphans ----------------------------------------------------------------------------------------

int setParentEntry(ext2_ino_t, int, struct ext2_dir_entry* entry, int, int, char*, void* data) {
    if (ext2fs_dirent_name_len(entry) == 2 && entry->name[0] == '.' && entry->name[1] == '.') {
        entry->inode = *static_cast<ext2_ino_t*>(data);
        return DIRENT_CHANGED;
    }
    return 0;
}

// A directory's link count: its own name, its ".", and one ".." per sub-folder.
bool fixDirectoryLinks(ext2_filsys fs, ext2_ino_t dir) {
    std::vector<Entry> entries;
    struct ext2_inode inode{};
    if (!listDirectory(fs, dir, entries) || ext2fs_read_inode(fs, dir, &inode) != 0) return false;
    if (inode.i_links_count == 1) return true;  // dir_nlink: too many sub-folders to count
    unsigned int links = 2;
    for (const Entry& entry : entries) {
        struct ext2_inode child{};
        if (entry.ino <= fs->super->s_inodes_count && ext2fs_read_inode(fs, entry.ino, &child) == 0 &&
            LINUX_S_ISDIR(child.i_mode)) {
            ++links;
        }
    }
    inode.i_links_count = static_cast<__u16>(std::min(links, 65000u));
    return ext2fs_write_inode(fs, dir, &inode) == 0;
}

errcode_t lostAndFound(ext2_filsys fs, ext2_ino_t* out) {
    if (ext2fs_lookup(fs, EXT2_ROOT_INO, "lost+found", 10, nullptr, out) == 0) {
        struct ext2_inode inode{};
        const errcode_t error = ext2fs_read_inode(fs, *out, &inode);
        if (error) return error;
        return LINUX_S_ISDIR(inode.i_mode) ? 0 : EXT2_ET_NO_DIRECTORY;
    }
    errcode_t error = ext2fs_mkdir(fs, EXT2_ROOT_INO, 0, "lost+found");
    if (error == EXT2_ET_DIR_NO_SPACE) {
        error = ext2fs_expand_dir(fs, EXT2_ROOT_INO);
        if (!error) error = ext2fs_mkdir(fs, EXT2_ROOT_INO, 0, "lost+found");
    }
    if (error) return error;
    return ext2fs_lookup(fs, EXT2_ROOT_INO, "lost+found", 10, nullptr, out);
}

// Gives every orphan that no other orphan folder contains a name in /lost+found (the files inside an orphan folder
// come with it). The caller's next scan finds any that are still unreachable.
void reconnectOrphans(ext2_filsys fs, const Scan& scan, const FsRepairLog& log) {
    std::unordered_map<ext2_ino_t, uint32_t> namedByOrphans;
    std::unordered_map<ext2_ino_t, std::vector<ext2_ino_t>> contents;
    std::vector<Entry> entries;
    for (const ext2_ino_t ino : scan.orphans) {
        struct ext2_inode inode{};
        if (ext2fs_read_inode(fs, ino, &inode) != 0 || !LINUX_S_ISDIR(inode.i_mode)) continue;
        if (!listDirectory(fs, ino, entries)) log("Lost folder #" + std::to_string(ino) + " is damaged.");
        for (const Entry& entry : entries) {
            ++namedByOrphans[entry.ino];
            contents[ino].push_back(entry.ino);
        }
    }

    ext2_ino_t target = 0;
    if (const errcode_t error = lostAndFound(fs, &target)) {
        log(std::string("Could not create /lost+found: ") + error_message(error));
        return;
    }

    std::unordered_set<ext2_ino_t> reached;
    std::vector<ext2_ino_t> pending;
    for (const ext2_ino_t ino : scan.orphans) {
        if (namedByOrphans.count(ino)) continue;
        struct ext2_inode inode{};
        if (ext2fs_read_inode(fs, ino, &inode) != 0) continue;

        std::string name = "#" + std::to_string(ino);
        ext2_ino_t existing = 0;
        for (int n = 1; ext2fs_lookup(fs, target, name.c_str(), static_cast<int>(name.size()), nullptr, &existing) == 0;
             ++n) {
            name = "#" + std::to_string(ino) + "." + std::to_string(n);
        }
        const bool isDir = LINUX_S_ISDIR(inode.i_mode);
        const int type = isDir ? EXT2_FT_DIR : LINUX_S_ISLNK(inode.i_mode) ? EXT2_FT_SYMLINK : EXT2_FT_REG_FILE;
        // EXPAND lets the library grow the folder: an indexed one must not be grown with ext2fs_expand_dir().
        const errcode_t error = ext2fs_link(fs, target, name.c_str(), ino, type | EXT2FS_LINK_EXPAND);
        if (error) {
            log("Could not reconnect " + name + ": " + error_message(error));
            continue;
        }

        ext2_ino_t oldParent = 0;
        if (isDir) {
            if (ext2fs_lookup(fs, ino, "..", 2, nullptr, &oldParent) != 0) oldParent = 0;
            ext2_ino_t parent = target;
            if (ext2fs_dir_iterate2(fs, ino, 0, nullptr, setParentEntry, &parent) != 0) {
                log("Could not update the parent of " + name + ".");
            }
        } else {
            // Over-counting links only leaks space; under-counting frees a file that still has a name. So when
            // part of the tree could not be read, keep room for a name hiding there.
            const uint32_t found = namedByOrphans[ino] + 1;
            const uint32_t links = scan.treeComplete ? found : std::max<uint32_t>(inode.i_links_count + 1u, found);
            inode.i_links_count = static_cast<__u16>(std::min(links, 65000u));
        }
        // The iteration above may have rewritten the folder's inode: read it again before changing it.
        if (isDir && ext2fs_read_inode(fs, ino, &inode) != 0) continue;
        inode.i_dtime = 0;
        ext2fs_write_inode(fs, ino, &inode);
        if (isDir && oldParent && oldParent != target && scan.directories.count(oldParent)) {
            fixDirectoryLinks(fs, oldParent);
        }
        reached.insert(ino);
        pending.push_back(ino);
        log(std::string("Recovered a ") + (isDir ? "folder" : "file") + " to /lost+found/" + name);
    }
    while (!pending.empty()) {
        const ext2_ino_t dir = pending.back();
        pending.pop_back();
        for (const ext2_ino_t child : contents[dir]) {
            if (reached.insert(child).second) pending.push_back(child);
        }
    }
    // A recovered folder may have lost sub-folders before it was reconnected: count again.
    for (const ext2_ino_t ino : reached) {
        struct ext2_inode inode{};
        if (ext2fs_read_inode(fs, ino, &inode) == 0 && LINUX_S_ISDIR(inode.i_mode)) fixDirectoryLinks(fs, ino);
    }
    fixDirectoryLinks(fs, target);
}

}  // namespace

FsHealth extCheckFilesystem(ext2_filsys fs, const FsRepairLog& log) {
    if (needsJournalReplay(fs)) {
        log("The journal still holds changes that were never written back. This app cannot replay it: copy your files "
            "out, then run e2fsck on this volume.");
        return FsHealth::kNeedsExternalTool;
    }
    if (isMarkedDirty(fs)) log("The filesystem was not unmounted cleanly.");
    const Scan scan = scanFilesystem(fs, log);
    report(scan, log);
    if (scan.damaged()) return FsHealth::kNeedsExternalTool;
    return (scan.inconsistent() || isMarkedDirty(fs)) ? FsHealth::kRepairable : FsHealth::kClean;
}

namespace {

bool flush(ext2_filsys fs, const FsRepairLog& log) {
    const errcode_t error = ext2fs_flush(fs);
    if (error) log(std::string("Writing failed: ") + error_message(error));
    return error == 0;
}

void setLinks(ext2_filsys fs, ext2_ino_t ino, uint32_t links) {
    struct ext2_inode inode{};
    if (ext2fs_read_inode(fs, ino, &inode) != 0) return;
    inode.i_links_count = static_cast<__u16>(std::min(links, 65000u));
    ext2fs_write_inode(fs, ino, &inode);
}

// Marks everything a file uses as used and raises link counts that are too low, so that nothing done afterwards
// (here or in normal use) can overwrite or free data that still has a name.
void protect(ext2_filsys fs, const Scan& scan) {
    for (const ext2_ino_t ino : scan.unmarkedInodes) {
        struct ext2_inode inode{};
        if (ext2fs_read_inode(fs, ino, &inode) != 0) continue;
        ext2fs_inode_alloc_stats2(fs, ino, +1, LINUX_S_ISDIR(inode.i_mode) ? 1 : 0);
    }
    for (const blk64_t block : scan.unmarkedBlocks) ext2fs_block_alloc_stats2(fs, block, +1);
    for (const ext2_ino_t ino : scan.underLinked) setLinks(fs, ino, scan.references.at(ino));
}

}  // namespace

FsHealth extRepairFilesystem(ext2_filsys fs, const FsRepairLog& log) {
    if (needsJournalReplay(fs)) {
        log("Nothing was changed: the journal has to be replayed first (e2fsck). Copy your files out before that.");
        return FsHealth::kNeedsExternalTool;
    }
    Scan scan = scanFilesystem(fs, log);
    report(scan, log);
    if (!scan.blocksComplete) {
        log("Nothing was changed: writing without knowing which blocks are in use could overwrite your files. Copy "
            "your files out, then run e2fsck.");
        return FsHealth::kNeedsExternalTool;
    }
    if (!scan.inconsistent() && (scan.damaged() || !isMarkedDirty(fs))) {
        if (!scan.damaged()) return FsHealth::kClean;  // healthy: not a single write
        log("Nothing was changed. Copy your files out, then run e2fsck.");
        return FsHealth::kNeedsExternalTool;
    }

    // 1. Protect, then recover lost files and folders.
    protect(fs, scan);
    if (!flush(fs, log)) return FsHealth::kNeedsExternalTool;
    if (!scan.orphans.empty()) {
        reconnectOrphans(fs, scan, log);
        if (!flush(fs, log)) return FsHealth::kNeedsExternalTool;
        // Every recovered name is visible now: look again before judging counts or free space.
        scan = scanFilesystem(fs, [](const std::string&) {});
        if (!scan.blocksComplete) return FsHealth::kNeedsExternalTool;
        protect(fs, scan);
    }

    // 2. Only a fully readable, fully accounted filesystem may lower counts or give space back.
    for (const auto& [ino, links] : scan.surplusLinks) setLinks(fs, ino, links);
    if (!scan.damaged() && scan.orphans.empty()) {
        for (const blk64_t block : scan.leakedBlocks) ext2fs_block_alloc_stats2(fs, block, -1);
        if (!scan.leakedBlocks.empty()) log("Released " + std::to_string(scan.leakedBlocks.size()) + " unused block(s).");
    } else if (!scan.leakedBlocks.empty()) {
        log("Unused-looking blocks were kept: they may hold data from the damaged parts.");
    }
    reconcileCounters(fs, true);
    if (!flush(fs, log)) return FsHealth::kNeedsExternalTool;

    // 3. The clean flag goes on only if a fresh scan agrees; otherwise a full checker still has to look.
    const Scan after = scanFilesystem(fs, [](const std::string&) {});
    if (after.damaged() || after.inconsistent()) {
        log("Problems remain that this app will not rewrite. Copy your files out, then run e2fsck.");
        return FsHealth::kNeedsExternalTool;
    }
    if (isMarkedDirty(fs)) {
        fs->super->s_state |= EXT2_VALID_FS;
        fs->super->s_state &= ~EXT2_ERROR_FS;
        fs->super->s_lastcheck = static_cast<__u32>(time(nullptr));
        ext2fs_mark_super_dirty(fs);
        if (!flush(fs, log)) return FsHealth::kNeedsExternalTool;
        log("Marked the filesystem as clean.");
    }
    return FsHealth::kClean;
}
