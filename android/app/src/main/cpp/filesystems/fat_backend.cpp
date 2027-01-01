#include "fat_backend.h"
#include "dir_entry_wire.h"
#include <algorithm>
#include "platform/engine_log.h"
#include <cctype>
#include <chrono>
#include <cstring>
#include <fcntl.h>
#include <memory>
#include <strings.h>
#include <sys/stat.h>
#include <vector>
#include <unistd.h>
#include "ff.h"
#include "diskio.h"
#include "filesystem_paths.h"
#include "container_utils.h"
#include "volume_state.h"
#include "io/host_file.h"

uint64_t recursiveFatFolderSize(int volumeId, const std::string& path) {
    std::string fullPath = drivePaths[volumeId];
    if (!path.empty()) fullPath += '/' + path;
    uint64_t total = 0;
    DIR directory;
    FILINFO entry;
    if (f_opendir(&directory, fullPath.c_str()) != FR_OK) return 0;
    while (f_readdir(&directory, &entry) == FR_OK && entry.fname[0]) {
        if (entry.fattrib & AM_DIR) {
            const std::string child = path.empty() ? std::string(entry.fname)
                                                   : path + '/' + entry.fname;
            total += recursiveFatFolderSize(volumeId, child);
        } else {
            total += entry.fsize;
        }
    }
    f_closedir(&directory);
    return total;
}

namespace {
constexpr size_t kMaxDirEntries = 50000;
// FatFs results meaning the volume's I/O or its in-memory state (window,
// free-cluster counters, file-object ids) can't be trusted any more.
bool isIoClassError(FRESULT fr) {
    switch (fr) {
        case FR_DISK_ERR:
        case FR_INT_ERR:
        case FR_NOT_READY:
        case FR_INVALID_OBJECT:
        case FR_NOT_ENABLED:
        case FR_NO_FILESYSTEM:
            return true;
        default:
            return false;
    }
}

// Remembers that this volume saw an I/O-class error so the next operation
// that finds it idle rebuilds the FatFs state (recoverFatIfNeeded). Without
// this a poisoned instance -- e.g. a dirty window that can't be written --
// kept failing every call (empty listings, unreadable files, "disk full")
// until the user unmounted and mounted the container again.
void noteFatError(int volumeId, FRESULT fr) {
    if (isIoClassError(fr)) volumes[volumeId].fatNeedsRemount = true;
}

// Failures in this file used to collapse into a bare `false`, which the Dart
// layer reports as "disk full" whatever the real cause was. Logging the
// FatFs result code (no file names) keeps a field report diagnosable.
void logFatFailure(const char* op, int volumeId, FRESULT fr) {
    ENGINE_LOG_WARN("VaultExplorer_FatIO",
                        "%s failed: vol=%d fr=%d", op, volumeId, static_cast<int>(fr));
    noteFatError(volumeId, fr);
}

// Marks FIL objects a copy/extract/write-back keeps open across its
// lock-yield windows (the native lock is released between chunks so listings
// can interleave). While any exist, remounting would invalidate them.
class FatActiveFileGuard {
public:
    explicit FatActiveFileGuard(int volumeId) : volumeId_(volumeId) {
        ++volumes[volumeId_].fatActiveFiles;
    }
    ~FatActiveFileGuard() {
        if (volumes[volumeId_].fatActiveFiles > 0) --volumes[volumeId_].fatActiveFiles;
    }
    FatActiveFileGuard(const FatActiveFileGuard&) = delete;
    FatActiveFileGuard& operator=(const FatActiveFileGuard&) = delete;

private:
    int volumeId_;
};

// Rebuilds the FatFs state of a volume flagged by noteFatError, once nothing
// holds open files on it. Pending bytes are flushed first; if even that
// fails the backing store is the problem and a remount would only discard
// data, so it waits. f_mount(..., 1) drops the (possibly unwritable) dirty
// window and re-reads the volume; the full FAT scan FF_FS_NOFSINFO forces on
// the next f_getfree also corrects the free-space figures.
void recoverFatIfNeeded(int volumeId) {
    VolumeState& v = volumes[volumeId];
    if (!v.fatNeedsRemount) return;
    if (v.fatActiveFiles > 0) return;
    if (disk_ioctl(static_cast<BYTE>(volumeId), CTRL_SYNC, nullptr) != RES_OK) return;
    {
        std::lock_guard<std::mutex> cacheLock(v.decryptedBlockCacheMutex);
        v.decryptedBlockCache.clear();
    }
    const FRESULT fr = f_mount(&v.fatfs, drivePaths[volumeId], 1);
    ENGINE_LOG_WARN("VaultExplorer_FatIO",
                        "recovery remount: vol=%d fr=%d", volumeId, static_cast<int>(fr));
    if (fr == FR_OK) v.fatNeedsRemount = false;
}

// The retry-after-remount used by the open/opendir paths. Skipped while a
// copy owns open files on this volume: f_mount would invalidate them and
// fail that copy for an error that belongs to someone else's call.
bool fatRemountForRetry(int volumeId, FRESULT fr) {
    if (fr != FR_NOT_READY && fr != FR_DISK_ERR) return false;
    VolumeState& v = volumes[volumeId];
    if (v.fatActiveFiles > 0) {
        noteFatError(volumeId, fr);
        return false;
    }
    f_mount(&v.fatfs, drivePaths[volumeId], 1);
    return true;
}

inline bool ensureFatFsValid(int volumeId) {
    recoverFatIfNeeded(volumeId);
    if (volumes[volumeId].fatfs.fs_type == 0) {
        return f_mount(&volumes[volumeId].fatfs, drivePaths[volumeId], 1) == FR_OK;
    }
    return true;
}

int openHostSource(const std::string& sourceHostPath) {
    if (sourceHostPath.rfind("/proc/self/fd/", 0) == 0) {
        int fd = std::atoi(sourceHostPath.c_str() + 14);
        int duplicated = dup(fd);
        if (duplicated >= 0) {
            lseek(duplicated, 0, SEEK_SET);
            return duplicated;
        }
    }
    return hostOpen(sourceHostPath.c_str(), O_RDONLY | O_CLOEXEC);
}

int openHostDest(const std::string& destHostPath) {
    if (destHostPath.rfind("/proc/self/fd/", 0) == 0) {
        int fd = std::atoi(destHostPath.c_str() + 14);
        int duplicated = dup(fd);
        if (duplicated >= 0) {
            hostEmptyDestination(duplicated);
            lseek(duplicated, 0, SEEK_SET);
            return duplicated;
        }
    }
    return hostOpen(destHostPath.c_str(), O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, 0644);
}

// True when the last component has the shape of a numbered 8.3 alias: "PHOTOG~1.JPG".
bool fatLooksLikeShortAlias(const std::string& fatPath) {
    const size_t start = fatPath.find_last_of('/') + 1;  // npos + 1 == 0
    const size_t dot = fatPath.find_last_of('.');
    const size_t baseEnd = (dot == std::string::npos || dot < start) ? fatPath.size() : dot;
    const size_t tilde = fatPath.find_last_of('~', baseEnd);
    if (tilde == std::string::npos || tilde < start || tilde + 1 >= baseEnd) return false;
    for (size_t i = tilde + 1; i < baseEnd; ++i) {
        if (!std::isxdigit(static_cast<unsigned char>(fatPath[i]))) return false;
    }
    // At most 8 + 3 characters, counted as code points: an alias can hold non-ASCII code page characters.
    const auto characters = [&](size_t from, size_t to) {
        return std::count_if(fatPath.begin() + from, fatPath.begin() + to,
                             [](char c) { return (static_cast<unsigned char>(c) & 0xC0) != 0x80; });
    };
    return characters(start, baseEnd) <= 8 &&
           (baseEnd == fatPath.size() || characters(baseEnd + 1, fatPath.size()) <= 3);
}

// FatFs also matches an entry by its 8.3 alias, which the app never lists, so writing, renaming or deleting
// under such a name would hit a different file ("PHOTOG~1.JPG" is "photograph of mum.jpg"). Only a name
// shaped like an alias costs a lookup here.
bool fatNamesAnotherEntry(const std::string& fatPath) {
    if (!fatLooksLikeShortAlias(fatPath)) return false;
    FILINFO info;
    if (f_stat(fatPath.c_str(), &info) != FR_OK) return false;
    const size_t slash = fatPath.find_last_of('/');
    const char* leaf = fatPath.c_str() + slash + 1;
    if (strcasecmp(info.altname, leaf) != 0) return false;  // not found through a short name
    // f_stat echoes the requested spelling as fname, so the entry's real name has to be read from its
    // folder. Same order and same two matches as FatFs's own lookup.
    std::string folder = fatPath.substr(0, slash);
    if (folder.find('/') == std::string::npos) folder += '/';  // the root, "0:/"
    DIR dir;
    if (f_opendir(&dir, folder.c_str()) != FR_OK) return true;  // can't tell: don't touch it
    bool another = false;
    while (f_readdir(&dir, &info) == FR_OK && info.fname[0]) {
        if (strcasecmp(info.fname, leaf) == 0) break;
        if (strcasecmp(info.altname, leaf) == 0) {
            another = true;
            break;
        }
    }
    f_closedir(&dir);
    if (another) ENGINE_LOG_WARN("VaultExplorer_FatIO", "refused: the name is another entry's 8.3 alias");
    return another;
}

// True when `destination` already is the file `source` is open on, however it is spelled. Files holding data
// each have their own first cluster; an empty one has nothing to lose.
bool fatIsSameFile(const FIL& source, const char* destination) {
    if (source.obj.sclust == 0) return false;
    FIL existing;
    if (f_open(&existing, destination, FA_READ) != FR_OK) return false;
    const bool same = existing.obj.sclust == source.obj.sclust;
    f_close(&existing);
    return same;
}

// FAT12/16 keep the top folder in a fixed area that can fill up while the volume still has free space, and
// FatFs answers that with the same FR_DENIED as a full volume. Called after every create or rename so the UI
// can ask which it was; only a failed one does any work.
void noteCreateResult(int volumeId, const std::string& path, FRESULT fr) {
    VolumeState& v = volumes[volumeId];
    v.fatRootDirFull = false;
    if (fr != FR_DENIED) return;
    if (v.fatfs.fs_type != FS_FAT12 && v.fatfs.fs_type != FS_FAT16) return;
    const size_t first = path.find_first_not_of('/');
    if (first == std::string::npos || path.find('/', first) != std::string::npos) return;  // not top-level
    FILINFO info;
    // An existing entry was refused for some other reason (read-only).
    if (f_stat((std::string(drivePaths[volumeId]) + "/" + path).c_str(), &info) != FR_NO_FILE) return;
    DWORD freeClusters = 0;
    FATFS* fs = nullptr;
    v.fatRootDirFull = f_getfree(drivePaths[volumeId], &freeClusters, &fs) == FR_OK && freeClusters > 0;
}

// f_unlink refuses anything with the read-only attribute (files copied from Windows often have it).
// Deleting was asked for, so clear it and try again.
FRESULT fatUnlinkEvenIfReadOnly(const char* path) {
    FRESULT fr = f_unlink(path);
    if (fr != FR_DENIED) return fr;
    FILINFO info;
    if (f_stat(path, &info) != FR_OK || !(info.fattrib & AM_RDO)) return fr;
    if (f_chmod(path, 0, AM_RDO) != FR_OK) return fr;
    return f_unlink(path);
}
}

bool fatListDirectory(int volumeId, const std::string& pathSuffix, std::vector<std::string>& results) {
    ensureFatFsValid(volumeId);
    std::string fullPath = drivePaths[volumeId];
    if (!pathSuffix.empty()) {
        fullPath += '/';
        fullPath += pathSuffix;
    }
    DIR dir;
    FILINFO fno;
    FRESULT fr = f_opendir(&dir, fullPath.c_str());
    if (fatRemountForRetry(volumeId, fr)) {
        fr = f_opendir(&dir, fullPath.c_str());
    }
    if (fr != FR_OK) {
        // A folder that doesn't exist reads as empty, as before. Anything
        // else (I/O error, volume not mounted, ...) must not look like an
        // empty folder: the browser would show and cache it, and Vault
        // Sync would treat every file on the other side as missing here.
        if (fr == FR_NO_PATH || fr == FR_NO_FILE || fr == FR_INVALID_NAME) return true;
        logFatFailure("opendir", volumeId, fr);
        return false;
    }
    FRESULT readRes = FR_OK;
    while ((readRes = f_readdir(&dir, &fno)) == FR_OK && fno.fname[0]) {
        if (results.size() >= kMaxDirEntries) {
            results.push_back("System:TRUNCATED");
            break;
        }
        const char* name = fno.fname;
        // Windows' own bookkeeping folders (NTFS listings hide the first too).
        if (strcasecmp(name, "System Volume Information") == 0 || strcmp(name, "$RECYCLE.BIN") == 0) continue;
        const uint64_t ts = fatToUnixTimestamp(fno.fdate, fno.ftime);
        const bool isDir = fno.fattrib & AM_DIR;
        results.push_back(encodeDirEntryWire(name, isDir, fno.fsize, ts));
    }
    f_closedir(&dir);
    if (readRes != FR_OK) {
        // A read error part-way used to end the loop like end-of-directory,
        // returning a silently truncated listing.
        logFatFailure("readdir", volumeId, readRes);
        results.clear();
        return false;
    }
    return true;
}

bool fatIsDirectory(int volumeId, const std::string& path) {
    ensureFatFsValid(volumeId);
    FILINFO info{};
    const std::string fatPath = std::string(drivePaths[volumeId]) + "/" + path;
    return f_stat(fatPath.c_str(), &info) == FR_OK && (info.fattrib & AM_DIR);
}

int64_t fatGetFileSize(int volumeId, const std::string& path) {
    ensureFatFsValid(volumeId);
    FIL f;
    int64_t size = -1;
    std::string fatPath = std::string(drivePaths[volumeId]) + "/" + path;
    FRESULT fr = f_open(&f, fatPath.c_str(), FA_READ);
    if (fatRemountForRetry(volumeId, fr)) {
        fr = f_open(&f, fatPath.c_str(), FA_READ);
    }
    if (fr == FR_OK) {
        size = static_cast<int64_t>(f_size(&f));
        f_close(&f);
    } else {
        noteFatError(volumeId, fr);
    }
    return size;
}

bool fatReadFileChunk(int volumeId, const std::string& path, uint64_t offset, size_t length, std::vector<uint8_t>& outBuffer) {
    ensureFatFsValid(volumeId);
    FIL f;
    bool success = false;
    std::string fatPath = std::string(drivePaths[volumeId]) + "/" + path;
    FRESULT fr = f_open(&f, fatPath.c_str(), FA_READ);
    if (fatRemountForRetry(volumeId, fr)) {
        fr = f_open(&f, fatPath.c_str(), FA_READ);
    }
    if (fr == FR_OK) {
        f_lseek(&f, static_cast<FSIZE_t>(offset));
        std::unique_ptr<unsigned char[]> buffer(new unsigned char[length]);
        UINT br = 0;
        const FRESULT readRes = f_read(&f, buffer.get(), static_cast<UINT>(length), &br);
        if (readRes == FR_OK && br > 0) {
            outBuffer.assign(buffer.get(), buffer.get() + br);
            success = true;
        } else if (readRes != FR_OK) {
            logFatFailure("read", volumeId, readRes);
        }
        f_close(&f);
    } else {
        noteFatError(volumeId, fr);
    }
    return success;
}

bool fatWriteFileChunk(int volumeId, const std::string& path, uint64_t offset, const uint8_t* data, size_t length) {
    ensureFatFsValid(volumeId);
    FIL f;
    bool success = false;
    std::string fatPath = std::string(drivePaths[volumeId]) + "/" + path;
    BYTE openMode = (offset == 0) ? (FA_WRITE | FA_CREATE_ALWAYS) : (FA_WRITE | FA_OPEN_ALWAYS);
    if (fatNamesAnotherEntry(fatPath)) return false;
    FRESULT fr = f_open(&f, fatPath.c_str(), openMode);
    if (fatRemountForRetry(volumeId, fr)) {
        fr = f_open(&f, fatPath.c_str(), openMode);
    }
    noteCreateResult(volumeId, path, fr);
    if (fr == FR_OK) {
        const FRESULT seekRes = f_lseek(&f, static_cast<FSIZE_t>(offset));
        if (seekRes == FR_OK) {
            UINT bw = 0;
            const FRESULT writeRes = f_write(&f, data, static_cast<UINT>(length), &bw);
            if (writeRes == FR_OK && bw == static_cast<UINT>(length)) {
                success = true;
            } else {
                // FR_OK with a short write is FatFs's "no free cluster"; any
                // other result is an I/O or internal error, not a full disk.
                logFatFailure(writeRes == FR_OK ? "write(short)" : "write", volumeId, writeRes);
            }
        } else {
            logFatFailure("seek", volumeId, seekRes);
        }
        // f_close commits the directory entry (size) and syncs. Ignoring its
        // result reported success for files whose size/data never landed.
        const FRESULT closeRes = f_close(&f);
        if (closeRes != FR_OK) {
            logFatFailure("close", volumeId, closeRes);
            success = false;
        }
    } else {
        logFatFailure("open(write)", volumeId, fr);
    }
    return success;
}

// Desktop mount layer (ffi/ve_mount_*): in-place write that does NOT truncate at offset 0. The caller
// guarantees offset <= current size (it extends with fatTruncateFile first), so no hole is ever left
// holding stale cluster contents.
bool fatWriteFileAt(int volumeId, const std::string& path, uint64_t offset, const uint8_t* data, size_t length) {
    ensureFatFsValid(volumeId);
    if (sizeof(FSIZE_t) < sizeof(uint64_t) && offset > 0xFFFFFFFFull) return false;  // (FatFs defines a max() macro)
    FIL f;
    bool success = false;
    std::string fatPath = std::string(drivePaths[volumeId]) + "/" + path;
    const BYTE openMode = FA_WRITE | FA_OPEN_ALWAYS;
    if (fatNamesAnotherEntry(fatPath)) return false;
    FRESULT fr = f_open(&f, fatPath.c_str(), openMode);
    if (fatRemountForRetry(volumeId, fr)) {
        fr = f_open(&f, fatPath.c_str(), openMode);
    }
    if (fr == FR_OK) {
        const FRESULT seekRes = f_lseek(&f, static_cast<FSIZE_t>(offset));
        if (seekRes == FR_OK) {
            UINT bw = 0;
            const FRESULT writeRes = f_write(&f, data, static_cast<UINT>(length), &bw);
            if (writeRes == FR_OK && bw == static_cast<UINT>(length)) {
                success = true;
            } else {
                logFatFailure(writeRes == FR_OK ? "writeAt(short)" : "writeAt", volumeId, writeRes);
            }
        } else {
            logFatFailure("seekAt", volumeId, seekRes);
        }
        const FRESULT closeRes = f_close(&f);
        if (closeRes != FR_OK) {
            logFatFailure("closeAt", volumeId, closeRes);
            success = false;
        }
    } else {
        logFatFailure("open(writeAt)", volumeId, fr);
    }
    return success;
}

// Sets the size of an existing file. Shrinking drops the tail; growing appends explicit zeros (FatFs
// would otherwise leave the new clusters uninitialised).
bool fatTruncateFile(int volumeId, const std::string& path, uint64_t newSize) {
    ensureFatFsValid(volumeId);
    if (sizeof(FSIZE_t) < sizeof(uint64_t) && newSize > 0xFFFFFFFFull) return false;
    FIL f;
    std::string fatPath = std::string(drivePaths[volumeId]) + "/" + path;
    const BYTE openMode = FA_READ | FA_WRITE | FA_OPEN_EXISTING;
    if (fatNamesAnotherEntry(fatPath)) return false;
    FRESULT fr = f_open(&f, fatPath.c_str(), openMode);
    if (fatRemountForRetry(volumeId, fr)) {
        fr = f_open(&f, fatPath.c_str(), openMode);
    }
    if (fr != FR_OK) {
        logFatFailure("open(truncate)", volumeId, fr);
        return false;
    }
    bool ok = true;
    const uint64_t cur = static_cast<uint64_t>(f_size(&f));
    if (newSize < cur) {
        ok = f_lseek(&f, static_cast<FSIZE_t>(newSize)) == FR_OK && f_truncate(&f) == FR_OK;
    } else if (newSize > cur) {
        ok = f_lseek(&f, static_cast<FSIZE_t>(cur)) == FR_OK;
        static const uint8_t kZeros[4096] = {0};
        uint64_t pos = cur;
        while (ok && pos < newSize) {
            const UINT n = static_cast<UINT>(std::min<uint64_t>(sizeof(kZeros), newSize - pos));
            UINT bw = 0;
            const FRESULT wr = f_write(&f, kZeros, n, &bw);
            if (wr != FR_OK || bw != n) { ok = false; break; }
            pos += n;
        }
    }
    const FRESULT closeRes = f_close(&f);
    if (closeRes != FR_OK) ok = false;
    return ok;
}

bool fatCopyFile(int srcVolId, const std::string& srcPath, int destVolId, const std::string& destPath,
                  const CopyProgressCallback& onProgress) {
    ensureFatFsValid(srcVolId);
    ensureFatFsValid(destVolId);
    // Both volumes keep a FIL open across the lock-yield in onProgress.
    FatActiveFileGuard srcGuard(srcVolId);
    FatActiveFileGuard destGuard(destVolId);
    std::string srcFatPath = std::string(drivePaths[srcVolId]) + "/" + srcPath;
    std::string destFatPath = std::string(drivePaths[destVolId]) + "/" + destPath;
    FIL srcF, destF;
    if (fatNamesAnotherEntry(destFatPath)) return false;
    if (f_open(&srcF, srcFatPath.c_str(), FA_READ) != FR_OK) return false;
    // Opening the destination below would truncate the source out from under the read (FF_FS_LOCK is off).
    if (srcVolId == destVolId && fatIsSameFile(srcF, destFatPath.c_str())) {
        f_close(&srcF);
        return false;
    }
    const FRESULT destRes = f_open(&destF, destFatPath.c_str(), FA_WRITE | FA_CREATE_ALWAYS);
    noteCreateResult(destVolId, destPath, destRes);
    if (destRes != FR_OK) {
        logFatFailure("copy open", destVolId, destRes);
        f_close(&srcF);
        return false;
    }
    constexpr size_t kBufSize = 2097152;
    std::unique_ptr<unsigned char[]> buf(new unsigned char[kBufSize]);
    UINT br = 0, bw = 0;
    bool ok = true;
    FRESULT readRes = FR_OK;
    while ((readRes = f_read(&srcF, buf.get(), kBufSize, &br)) == FR_OK && br > 0) {
        const FRESULT writeRes = f_write(&destF, buf.get(), br, &bw);
        if (writeRes != FR_OK || bw != br) {
            logFatFailure(writeRes == FR_OK ? "copy write(short)" : "copy write",
                          destVolId, writeRes);
            ok = false;
            break;
        }
        if (onProgress && !onProgress(bw)) {
            ok = false;
            break;
        }
    }
    // A read error ends the loop exactly like EOF does; without this check a
    // source read failure produced a truncated destination reported as OK.
    if (readRes != FR_OK) {
        logFatFailure("copy read", srcVolId, readRes);
        ok = false;
    }
    const FRESULT closeRes = f_close(&destF);
    if (closeRes != FR_OK) {
        logFatFailure("copy close", destVolId, closeRes);
        ok = false;
    }
    f_close(&srcF);
    if (!ok) f_unlink(destFatPath.c_str());
    return ok;
}

bool fatWriteBackFile(int volumeId, const std::string& targetPath, const std::string& sourceHostPath,
                       const CopyProgressCallback& onProgress) {
    constexpr size_t kIoBufferSize = 2097152;
    FatActiveFileGuard activeGuard(volumeId);
    FIL f;
    bool success = false;
    std::string fatPath = std::string(drivePaths[volumeId]) + "/" + targetPath;
    const auto opStart = std::chrono::steady_clock::now();
    int64_t readNanos = 0, writeNanos = 0;
    uint64_t totalBytes = 0;
    int chunkCount = 0;

    if (fatNamesAnotherEntry(fatPath)) return false;
    int srcFd = openHostSource(sourceHostPath);
    if (srcFd < 0) return false;

    const FRESULT openRes = f_open(&f, fatPath.c_str(), FA_WRITE | FA_CREATE_ALWAYS);
    noteCreateResult(volumeId, targetPath, openRes);
    if (openRes != FR_OK) logFatFailure("writeback open", volumeId, openRes);
    if (openRes == FR_OK) {
        struct stat st{};
        if (fstat(srcFd, &st) == 0 && st.st_size > 0) {
            auto expStart = std::chrono::steady_clock::now();
            if (f_expand(&f, static_cast<FSIZE_t>(st.st_size), 1) != FR_OK) {
                if (f_lseek(&f, static_cast<FSIZE_t>(st.st_size)) == FR_OK) {
                    f_lseek(&f, 0);
                }
            }
            writeNanos += (std::chrono::steady_clock::now() - expStart).count();
        }

        std::unique_ptr<char[]> buf(new char[kIoBufferSize]);
        UINT bw;
        bool writeError = false;
        bool readError = false;
        bool cancelled = false;

        while (!writeError && !cancelled) {
            auto rStart = std::chrono::steady_clock::now();
            const ssize_t n = hostRead(srcFd, buf.get(), kIoBufferSize);
            readNanos += (std::chrono::steady_clock::now() - rStart).count();

            if (n <= 0) {
                readError = n < 0;
                break;
            }

            auto wStart = std::chrono::steady_clock::now();
            FRESULT res = f_write(&f, buf.get(), static_cast<UINT>(n), &bw);
            writeNanos += (std::chrono::steady_clock::now() - wStart).count();

            if (res != FR_OK || bw != static_cast<UINT>(n)) {
                logFatFailure(res == FR_OK ? "writeback write(short)" : "writeback write",
                              volumeId, res);
                writeError = true;
            } else {
                totalBytes += bw;
                chunkCount++;
                if (onProgress && !onProgress(bw)) cancelled = true;
            }
        }
        // The destination was preallocated to the source's size, so a short read would otherwise leave a
        // full-size file whose tail is whatever those clusters held before. It is removed below.
        if (!writeError && !cancelled && (readError || !hostReadWasComplete(srcFd, totalBytes))) {
            ENGINE_LOG_WARN("VaultExplorer_FatIO", "writeback source read failed: vol=%d", volumeId);
            readError = true;
        }
        success = !writeError && !readError && !cancelled;
        auto closeStart = std::chrono::steady_clock::now();
        const FRESULT closeRes = f_close(&f);
        writeNanos += (std::chrono::steady_clock::now() - closeStart).count();
        if (closeRes != FR_OK) {
            logFatFailure("writeback close", volumeId, closeRes);
            success = false;
        }
        if (!success) f_unlink(fatPath.c_str());
    }
    close(srcFd);

    const auto totalMs = std::chrono::duration_cast<std::chrono::milliseconds>(
        std::chrono::steady_clock::now() - opStart).count();
    ENGINE_LOG_INFO("VaultExplorer_FatIO",
        "WRITE_BACK target=%s bytes=%llu chunks=%d totalMs=%lld readMs=%lld writeMs=%lld ok=%d",
        targetPath.c_str(), (unsigned long long)totalBytes, chunkCount,
        (long long)totalMs, (long long)(readNanos / 1000000), (long long)(writeNanos / 1000000),
        success ? 1 : 0);
    return success;
}

bool fatExtractFile(int volumeId, const std::string& targetPath, const std::string& destHostPath,
                     const CopyProgressCallback& onProgress) {
    constexpr size_t kIoBufferSize = 2097152;
    FatActiveFileGuard activeGuard(volumeId);
    FIL f;
    bool success = false;
    std::string fatPath = std::string(drivePaths[volumeId]) + "/" + targetPath;

    // The source first: one that cannot be opened must not empty an existing destination.
    if (f_open(&f, fatPath.c_str(), FA_READ) == FR_OK) {
        int destFd = openHostDest(destHostPath);
        if (destFd < 0) {
            f_close(&f);
            return false;
        }
        std::unique_ptr<unsigned char[]> buf(new unsigned char[kIoBufferSize]);
        UINT br;
        bool readError = false;
        bool cancelled = false;
        FRESULT readRes = FR_OK;
        while ((readRes = f_read(&f, buf.get(), kIoBufferSize, &br)) == FR_OK && br > 0) {
            if (!hostWriteAll(destFd, buf.get(), br)) {
                readError = true;
                break;
            }
            if (onProgress && !onProgress(static_cast<uint64_t>(br))) {
                cancelled = true;
                break;
            }
        }
        // f_read failing mid-file used to look like EOF -> truncated export
        // reported as a success.
        if (readRes != FR_OK) {
            logFatFailure("extract read", volumeId, readRes);
            readError = true;
        }
        success = !readError && !cancelled;
        f_close(&f);
        if (!success && destHostPath.rfind("/proc/self/fd/", 0) != 0) {
            unlink(destHostPath.c_str());
        }
        close(destFd);
    }
    return success;
}

static FRESULT fatRemoveRecursive(const char* path) {
    DIR dir;
    FILINFO fno;
    FRESULT fr = f_opendir(&dir, path);
    if (fr == FR_OK) {
        while (f_readdir(&dir, &fno) == FR_OK && fno.fname[0]) {
            if (strcmp(fno.fname, ".") == 0 || strcmp(fno.fname, "..") == 0) continue;
            std::string childPath = std::string(path) + "/" + fno.fname;
            if (fno.fattrib & AM_DIR) {
                fatRemoveRecursive(childPath.c_str());
            } else {
                fatUnlinkEvenIfReadOnly(childPath.c_str());
            }
        }
        f_closedir(&dir);
    }
    return fatUnlinkEvenIfReadOnly(path);
}

bool fatDeleteFile(int volumeId, const std::string& path) {
    ensureFatFsValid(volumeId);
    std::string fatPath = std::string(drivePaths[volumeId]) + "/" + path;
    if (fatNamesAnotherEntry(fatPath)) return false;
    FRESULT fr = fatUnlinkEvenIfReadOnly(fatPath.c_str());
    if (fr == FR_DENIED) {
        fr = fatRemoveRecursive(fatPath.c_str());
    }
    if (fr == FR_OK) volumes[volumeId].fatRootDirFull = false;  // entries were just freed
    noteFatError(volumeId, fr);
    return fr == FR_OK;
}

bool fatCreateDirectory(int volumeId, const std::string& path) {
    ensureFatFsValid(volumeId);
    std::string fullPath = std::string(drivePaths[volumeId]) + "/" + path;
    const FRESULT fr = f_mkdir(fullPath.c_str());
    noteCreateResult(volumeId, path, fr);
    if (fr != FR_OK && fr != FR_EXIST) logFatFailure("mkdir", volumeId, fr);
    return fr == FR_OK;
}

namespace {
// True when `newPath` lies inside the folder `oldPath`. f_rename does not refuse that: it detaches the folder
// from the root, and everything in it is lost. Folders are told apart by their first cluster, so an ancestor
// spelled in another case or by its 8.3 alias is still recognised (f_stat would only echo the spelling).
bool fatMovesIntoItself(int volumeId, const std::string& oldPath, const std::string& newPath) {
    const std::string root = std::string(drivePaths[volumeId]) + "/";
    DIR dir;
    if (f_opendir(&dir, (root + oldPath).c_str()) != FR_OK) return false;  // a file contains nothing
    const DWORD moved = dir.obj.sclust;
    f_closedir(&dir);
    for (size_t slash = newPath.find('/', 1); slash != std::string::npos; slash = newPath.find('/', slash + 1)) {
        if (f_opendir(&dir, (root + newPath.substr(0, slash)).c_str()) != FR_OK) break;
        const bool inside = dir.obj.sclust == moved;
        f_closedir(&dir);
        if (inside) return true;
    }
    return false;
}
}  // namespace

bool fatRenameFile(int volumeId, const std::string& oldPath, const std::string& newPath) {
    std::string fullOld = std::string(drivePaths[volumeId]) + "/" + oldPath;
    std::string fullNew = std::string(drivePaths[volumeId]) + "/" + newPath;
    ensureFatFsValid(volumeId);
    if (fatNamesAnotherEntry(fullOld) || fatMovesIntoItself(volumeId, oldPath, newPath)) return false;
    const FRESULT fr = f_rename(fullOld.c_str(), fullNew.c_str());
    noteCreateResult(volumeId, newPath, fr);
    noteFatError(volumeId, fr);
    return fr == FR_OK;
}

bool fatSetLastModifiedTime(int volumeId, const std::string& path, uint64_t epochSeconds) {
    WORD fdate = 0, ftime = 0;
    unixToFatTimestamp(epochSeconds, fdate, ftime);
    std::string fatPath = std::string(drivePaths[volumeId]) + "/" + path;
    FILINFO fno = {};
    fno.fdate = fdate;
    fno.ftime = ftime;
    return f_utime(fatPath.c_str(), &fno) == FR_OK;
}

void fatGetSpaceInfo(int volumeId, uint64_t& outTotalBytes, uint64_t& outFreeBytes) {
    ensureFatFsValid(volumeId);
    FATFS* fs;
    DWORD fre_clust;
    FRESULT fr = f_getfree(drivePaths[volumeId], &fre_clust, &fs);
    if (fr != FR_OK) {
        logFatFailure("getfree", volumeId, fr);
        // If that flagged the volume, rebuild it (when idle) and ask once more.
        recoverFatIfNeeded(volumeId);
        fr = f_getfree(drivePaths[volumeId], &fre_clust, &fs);
    }
    if (fr == FR_OK) {
        const uint64_t ss = (fs->ssize > 0) ? fs->ssize : 512ULL;
        outTotalBytes = static_cast<uint64_t>(fs->n_fatent - 2) * fs->csize * ss;
        outFreeBytes  = static_cast<uint64_t>(fre_clust) * fs->csize * ss;
    }
}

std::string fatGetFilesystemLabel(int volumeId) {
    switch (volumes[volumeId].fatfs.fs_type) {
        case FS_FAT12: return "FAT12";
        case FS_FAT16: return "FAT16";
        case FS_FAT32: return "FAT32";
        case FS_EXFAT: return "exFAT";
        default:       return std::string();
    }
}

FsGrowStatus fatGrowToFit(int volumeId) {
    const FATFS& fs = volumes[volumeId].fatfs;
    if (fs.fs_type == 0) return FsGrowStatus::kFailed;
    // End of the cluster area, in sectors from the start of the volume (FatFs mounts these volumes with no
    // partition table: volbase == 0).
    const uint64_t fsEnd = static_cast<uint64_t>(fs.database) +
                           static_cast<uint64_t>(fs.csize) * (static_cast<uint64_t>(fs.n_fatent) - 2);
    const uint32_t sectorSize = volumes[volumeId].luksSectorSize >= 512 ? volumes[volumeId].luksSectorSize : 512;
    const uint64_t deviceSectors = volumes[volumeId].dataAreaLengthBytes / sectorSize;
    // Not growable in place: the FAT (and for exFAT the allocation bitmap's position) is sized for the
    // cluster count at format time and sits in front of the data, so more clusters means moving every file.
    // A sliver of leftover space (partial cluster, alignment) is not worth reporting.
    constexpr uint64_t kUnusedSliverBytes = 1024 * 1024;
    return (deviceSectors > fsEnd && (deviceSectors - fsEnd) * sectorSize >= kUnusedSliverBytes)
               ? FsGrowStatus::kUnsupported : FsGrowStatus::kAlreadyFills;
}

void* fatOpenStream(int volumeId, const std::string& path) {
    ensureFatFsValid(volumeId);
    auto& v = volumes[volumeId];
    FIL* f = new FIL();
    std::string fatPath = std::string(drivePaths[volumeId]) + "/" + path;
    FRESULT fr = f_open(f, fatPath.c_str(), FA_READ);
    if (fatRemountForRetry(volumeId, fr)) {
        fr = f_open(f, fatPath.c_str(), FA_READ);
    }
    if (fr == FR_OK) {
        v.openStreams.push_back(f);
        return f;
    }
    noteFatError(volumeId, fr);
    delete f;
    return nullptr;
}

int32_t fatReadStream(int volumeId, void* handle, uint64_t offset, uint8_t* dest, size_t length) {
    auto& v = volumes[volumeId];
    FIL* f = reinterpret_cast<FIL*>(handle);
    auto& streams = v.openStreams;
    if (std::find(streams.begin(), streams.end(), f) == streams.end()) return -1;
    if (f_tell(f) != static_cast<FSIZE_t>(offset)) {
        if (f_lseek(f, static_cast<FSIZE_t>(offset)) != FR_OK) return -1;
    }
    UINT br = 0;
    if (f_read(f, dest, static_cast<UINT>(length), &br) == FR_OK)
        return static_cast<int32_t>(br);
    return -1;
}

void fatCloseStream(int volumeId, void* handle) {
    auto& v = volumes[volumeId];
    FIL* f = reinterpret_cast<FIL*>(handle);
    auto& streams = v.openStreams;
    auto it = std::find(streams.begin(), streams.end(), f);
    if (it == streams.end()) return;
    streams.erase(it);
    f_close(f);
    delete f;
}