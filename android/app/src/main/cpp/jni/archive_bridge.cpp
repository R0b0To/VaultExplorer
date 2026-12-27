#include <jni.h>
#include <string>
#include <vector>
#include <sys/stat.h>
#include <fcntl.h>
#include <unistd.h>
#include <shared_mutex>
#include <cerrno>
#include <climits>
#include <dirent.h>
#include <cstdio>
#include <cstring>
#include <ctime>
#include <functional>
#include <memory>
#include <mutex>
#include <algorithm>
#include <atomic>
#include <unordered_map>
#include <unordered_set>

#include "archive/archive_engine.h"
#include "archive/archive_trace.h"
#include "archive/archive_vault_sink.h"
#include "filesystems/fs_ops.h"
#define DIR FatFs_DIR
#include "session/volume_state.h"
#include "session_guard_jni.h"
#undef DIR
#include "virtual_block_device.h"
#include "jni_bridge_common.h"
#include "jni_map.h"
#include "jni_utf8.h"
#include "jni_callbacks.h"
#include "foldervault_registry.h"

// ── Helper Functions & Builders ────────────────────────────────────────

static void logArchiveFailure(const char* operation, ArchiveOpenStatus status,
                              const std::string& errorMessage) {
    if (status == ArchiveOpenStatus::Ok) return;
    __android_log_print(ANDROID_LOG_ERROR, "VaultExplorer_Archive",
                        "%s failed (status=%d): %s", operation,
                        static_cast<int>(status),
                        errorMessage.empty() ? "<no native error message>" : errorMessage.c_str());
}

// ── Opt-in tracing (see archive/archive_trace.h) ───────────────────────
// Everything below does nothing unless `stats` / `trace` is non-null, and a caller only passes one while the
// app's "Debug logging" switch is on. None of it changes what is locked, read or written; it only reads the clock
// around those calls. Log lines carry counts, sizes and durations, never a path or a name.

// How the volume's exclusive lock was used during one operation.
struct LockStats {
    uint64_t acquisitions = 0;
    int64_t waitUs = 0;      // time spent blocked acquiring it
    int64_t heldUs = 0;      // time spent holding it
    int64_t maxWaitUs = 0;
    int64_t maxHeldUs = 0;
};

// The volume's exclusive lock, optionally timed. With `take == false` it holds nothing (for callers that already
// hold the lock), so a call site can say "lock unless the caller has" in one line.
class TracedLock {
public:
    TracedLock(int volId, LockStats* stats, bool take = true) : stats_(take ? stats : nullptr) {
        if (!take) return;
        if (!stats_) {
            lock_ = std::unique_lock<std::shared_mutex>(volumes[volId].mutex);
            return;
        }
        const int64_t t0 = archive_trace::nowUs();
        lock_ = std::unique_lock<std::shared_mutex>(volumes[volId].mutex);
        acquiredUs_ = archive_trace::nowUs();
        const int64_t wait = acquiredUs_ - t0;
        ++stats_->acquisitions;
        stats_->waitUs += wait;
        if (wait > stats_->maxWaitUs) stats_->maxWaitUs = wait;
    }
    ~TracedLock() {
        if (!stats_) return;
        const int64_t held = archive_trace::nowUs() - acquiredUs_;
        stats_->heldUs += held;
        if (held > stats_->maxHeldUs) stats_->maxHeldUs = held;
    }
    TracedLock(const TracedLock&) = delete;
    TracedLock& operator=(const TracedLock&) = delete;

private:
    LockStats* stats_;
    int64_t acquiredUs_ = 0;
    std::unique_lock<std::shared_mutex> lock_;
};

static void logLockStats(const char* what, const LockStats& s) {
    ARCHIVE_TRACE("  lock[%s] acquisitions=%llu wait=%.1fms (max %.1f) held=%.1fms (max %.1f)", what,
                  static_cast<unsigned long long>(s.acquisitions), archive_trace::ms(s.waitUs),
                  archive_trace::ms(s.maxWaitUs), archive_trace::ms(s.heldUs), archive_trace::ms(s.maxHeldUs));
}

// What the vault-side bulk extractors did to the destination volume. The point of these numbers is to compare
// `dir_create_calls` with `distinct_dirs` (how many times a directory is created again after it already exists)
// and to see how often the volume lock is taken per chunk and how long that costs.
struct VaultBulkTrace {
    LockStats destLock;      // makeDir, writeFileChunk, setModified
    LockStats srcLock;       // source reads and sibling listing/opening (the bulk path locks per call)
    uint64_t dirCreateCalls = 0;   // fsCreateDirectory() calls, all of them
    uint64_t dirCreateFalse = 0;   // ... that returned false
    int64_t dirCreateUs = 0;
    std::unordered_set<size_t> distinctDirs;  // hashes only: no path is kept
    uint64_t makeDirCalls = 0;     // engine -> makeDir callbacks
    int64_t makeDirUs = 0;         // whole callback, lock wait included
    uint64_t chunkCalls = 0;       // engine -> writeFileChunk callbacks
    uint64_t files = 0;            // ... of which offset == 0 (a new file)
    uint64_t chunkBytes = 0;
    int64_t chunkUs = 0;           // whole callback, lock wait included
    int64_t fsWriteUs = 0;         // inside fsWriteFileChunk only
    uint64_t modifiedCalls = 0;
    int64_t modifiedUs = 0;
};

// Directories (full destination paths) this run has already asked the volume to create. A bulk extraction used to
// issue one fsCreateDirectory per path segment for every file, so a tree of 2000 files in a few folders cost tens of
// thousands of directory lookups; each distinct directory is now attempted once. Whether the attempt created the
// folder or found it already there does not matter: it exists afterwards, or the file write that follows fails and
// ends the run.
using MadeDirs = std::unordered_set<std::string>;

static void ensureParentDirs(int volId, const std::string& path, VaultBulkTrace* trace = nullptr,
                             MadeDirs* made = nullptr) {
    size_t pos = 0;
    while ((pos = path.find('/', pos)) != std::string::npos) {
        if (pos > 0) {
            std::string sub = path.substr(0, pos);
            if (!made || made->insert(sub).second) {
                const int64_t t0 = trace ? archive_trace::nowUs() : 0;
                const bool ok = fsCreateDirectory(volId, sub);
                if (trace) {
                    trace->dirCreateUs += archive_trace::nowUs() - t0;
                    ++trace->dirCreateCalls;
                    if (!ok) ++trace->dirCreateFalse;
                    trace->distinctDirs.insert(std::hash<std::string>{}(sub));
                }
            }
        }
        pos++;
    }
}

// The same for the one fsCreateDirectory that makeDir itself issues for the entry's own path.
static bool createDirectoryTraced(int volId, const std::string& path, VaultBulkTrace* trace,
                                  MadeDirs* made = nullptr) {
    if (made && !made->insert(path).second) return true;  // a file listed before its folder already made it
    const int64_t t0 = trace ? archive_trace::nowUs() : 0;
    const bool ok = fsCreateDirectory(volId, path);
    if (trace) {
        trace->dirCreateUs += archive_trace::nowUs() - t0;
        ++trace->dirCreateCalls;
        if (!ok) ++trace->dirCreateFalse;
        trace->distinctDirs.insert(std::hash<std::string>{}(path));
    }
    return ok;
}

// "Was that failed write a full volume?" for the vault destinations. Asked once, after a write has failed: the
// volume's free space is compared with the piece that did not fit plus a margin for the encryption / filesystem
// overhead of the piece (headers, chunk MACs, cluster rounding). A volume that cannot report its size (0 total)
// keeps the generic error rather than being blamed for it.
constexpr uint64_t kVaultSpaceSlackBytes = 1024 * 1024;

static std::function<bool(size_t)> vaultSpaceProbe(int volId, VaultBulkTrace* trace) {
    return [volId, trace](size_t length) -> bool {
        uint64_t total = 0, freeBytes = 0;
        {
            TracedLock fsLock(volId, trace ? &trace->destLock : nullptr);
            if (ensureMounted(volId)) fsGetSpaceInfo(volId, total, freeBytes);
        }
        if (total == 0) return false;
        return freeBytes < static_cast<uint64_t>(length) + kVaultSpaceSlackBytes;
    };
}

static void logVaultBulkTrace(const char* op, const VaultBulkTrace& t, int64_t totalUs, int64_t engineUs,
                              int64_t openUs, int64_t partSetUs, int64_t closeUs) {
    ARCHIVE_TRACE("%s total=%.1fms engine=%.1f open=%.1f part_set=%.1f close=%.1f", op, archive_trace::ms(totalUs),
                  archive_trace::ms(engineUs), archive_trace::ms(openUs), archive_trace::ms(partSetUs),
                  archive_trace::ms(closeUs));
    ARCHIVE_TRACE("  dest: make_dir=%llu/%.1fms write_chunks=%llu files=%llu bytes=%llu chunk_ms=%.1f (in_fs=%.1f) "
                  "mtime=%llu/%.1fms",
                  static_cast<unsigned long long>(t.makeDirCalls), archive_trace::ms(t.makeDirUs),
                  static_cast<unsigned long long>(t.chunkCalls), static_cast<unsigned long long>(t.files),
                  static_cast<unsigned long long>(t.chunkBytes), archive_trace::ms(t.chunkUs),
                  archive_trace::ms(t.fsWriteUs), static_cast<unsigned long long>(t.modifiedCalls),
                  archive_trace::ms(t.modifiedUs));
    ARCHIVE_TRACE("  dirs: dir_create_calls=%llu (returned false %llu) distinct_dirs=%zu dir_create_ms=%.1f%s",
                  static_cast<unsigned long long>(t.dirCreateCalls),
                  static_cast<unsigned long long>(t.dirCreateFalse), t.distinctDirs.size(),
                  archive_trace::ms(t.dirCreateUs),
                  t.dirCreateCalls > 4 * t.distinctDirs.size() && t.dirCreateCalls > 100
                      ? " REPEATED_DIR_CREATE" : "");
    logLockStats("dest", t.destLock);
    logLockStats("src ", t.srcLock);
}

// Directory/file syscalls of the extractors that write to a plain device folder.
struct LocalBulkTrace {
    uint64_t mkdirCalls = 0, openCalls = 0, pwriteCalls = 0, closeCalls = 0, mtimeCalls = 0;
    int64_t mkdirUs = 0, openUs = 0, pwriteUs = 0, closeUs = 0, mtimeUs = 0;
    uint64_t files = 0, bytes = 0;
};

// Runs `fn` (a syscall); while `stats` is non-null also counts and times it. errno is preserved either way,
// because callers read it right afterwards (mkdir -> EEXIST).
template <typename Stats, typename F>
static auto timedSyscall(Stats* stats, uint64_t Stats::*calls, int64_t Stats::*us, F&& fn) -> decltype(fn()) {
    if (!stats) return fn();
    const int64_t t0 = archive_trace::nowUs();
    auto r = fn();
    const int saved = errno;
    stats->*us += archive_trace::nowUs() - t0;
    ++(stats->*calls);
    errno = saved;
    return r;
}

// Gives an extracted entry the time its archive records, instead of the time it was written. Neither helper
// reports a failure: a destination that cannot hold the time (a read-only volume, a filesystem without
// timestamps) must not make the extraction fail.
static void setVaultEntryModified(int volId, const std::string& destDir, const std::string& relPath,
                                  int64_t epochSeconds, VaultBulkTrace* trace = nullptr) {
    if (epochSeconds <= 0) return;
    const std::string fullDest = destDir.empty() ? relPath : (destDir + "/" + relPath);
    const int64_t t0 = trace ? archive_trace::nowUs() : 0;
    {
        TracedLock fsLock(volId, trace ? &trace->destLock : nullptr);
        fsSetLastModifiedTime(volId, fullDest, static_cast<uint64_t>(epochSeconds));
    }
    if (trace) {
        ++trace->modifiedCalls;
        trace->modifiedUs += archive_trace::nowUs() - t0;
    }
}

static void setLocalEntryModified(const std::string& destDir, const std::string& relPath, int64_t epochSeconds,
                                  LocalBulkTrace* trace = nullptr) {
    if (epochSeconds <= 0) return;
    const std::string fullDest = destDir + "/" + relPath;
    struct timespec ts[2];
    ts[0].tv_sec = static_cast<time_t>(epochSeconds);
    ts[0].tv_nsec = 0;
    ts[1] = ts[0];
    timedSyscall(trace, &LocalBulkTrace::mtimeCalls, &LocalBulkTrace::mtimeUs,
                 [&] { return utimensat(AT_FDCWD, fullDest.c_str(), ts, 0); });
}

static bool readModifiedSecs(JNIEnv* env, jlongArray modifiedSecs, jsize count,
                             std::vector<int64_t>& out) {
    if (!modifiedSecs || env->GetArrayLength(modifiedSecs) != count) return false;
    std::vector<jlong> sourceTimes(count);
    env->GetLongArrayRegion(modifiedSecs, 0, count, sourceTimes.data());
    if (env->ExceptionCheck()) return false;
    out.resize(count);
    for (jsize i = 0; i < count; ++i) {
        out[i] = static_cast<int64_t>(sourceTimes[i]);
    }
    return true;
}

// ── Archives that are split into parts ──────────────────────────────────
// Opening any part of a split archive (name.7z.001, name.z01 + name.zip, ...) must open the
// whole set, so every reader goes through these instead of building a one-file source. All the
// recognition and joining lives in the engine (archiveOpenPartSet); this only supplies "list the
// folder" and "open a sibling" for a device folder or a vault.

// Descriptors opened for sibling parts; closed when the last copy of the source goes away.
struct OpenedPartFds {
    std::vector<int> fds;
    ~OpenedPartFds() {
        for (int f : fds) ::close(f);
    }
};

static ArchiveStreamSource singleFdSource(int fd, uint64_t totalSize) {
    ArchiveStreamSource source;
    source.size = [totalSize]() { return totalSize; };
    source.read = [fd](uint64_t offset, uint8_t* dest, size_t length) -> int64_t {
        return static_cast<int64_t>(::pread(fd, dest, length, static_cast<off_t>(offset)));
    };
    return source;
}

// Source for an archive file opened by descriptor. If that file is a part of a split archive that
// lives in a device folder, the result covers the whole set; when the set is incomplete the
// message goes to `partSetError` (if given) and the single file is returned.
static ArchiveStreamSource archiveSourceForFd(int fd, uint64_t totalSize, std::string* partSetError) {
    ArchiveStreamSource single = singleFdSource(fd, totalSize);

    char link[64];
    std::snprintf(link, sizeof(link), "/proc/self/fd/%d", fd);
    char target[PATH_MAX];
    const ssize_t len = ::readlink(link, target, sizeof(target) - 1);
    if (len <= 0) return single;  // not a real path (pipe, proxy fd, ...)
    const std::string path(target, static_cast<size_t>(len));
    const size_t slash = path.rfind('/');
    if (path[0] != '/' || slash == std::string::npos) return single;
    const std::string dir = path.substr(0, slash);
    const std::string name = path.substr(slash + 1);

    auto opened = std::make_shared<OpenedPartFds>();
    ArchivePartSetEnv partEnv;
    partEnv.listSiblings = [dir]() {
        std::vector<std::string> names;
        if (DIR* d = ::opendir(dir.c_str())) {
            while (const dirent* e = ::readdir(d)) {
                if (e->d_type != DT_DIR) names.emplace_back(e->d_name);
            }
            ::closedir(d);
        }
        return names;
    };
    partEnv.openSibling = [dir, opened](const std::string& siblingName, ArchiveStreamSource* out) {
        const int f = ::open((dir + "/" + siblingName).c_str(), O_RDONLY | O_CLOEXEC);
        if (f < 0) return false;
        struct stat st;
        if (::fstat(f, &st) != 0) {
            ::close(f);
            return false;
        }
        opened->fds.push_back(f);
        *out = singleFdSource(f, static_cast<uint64_t>(st.st_size));
        return true;
    };

    ArchiveStreamSource joined;
    std::string error;
    switch (archiveOpenPartSet(name, partEnv, &joined, &error)) {
        case ArchivePartSetStatus::Opened: {
            // The sibling descriptors must live exactly as long as the source.
            auto sizeFn = joined.size;
            auto readFn = joined.read;
            joined.size = [sizeFn, opened]() { return sizeFn(); };
            joined.read = [readFn, opened](uint64_t off, uint8_t* dest, size_t n) { return readFn(off, dest, n); };
            return joined;
        }
        case ArchivePartSetStatus::Missing:
            if (partSetError) *partSetError = error;
            return single;
        case ArchivePartSetStatus::NotASet:
            break;
    }
    return single;
}

// ── Archives inside a folder vault ──────────────────────────────────────
//
// Folder vaults (gocryptfs, Cryptomator, CryFS) are decrypted by their own native session
// (foldervault_bridge.cpp), which returns any byte range of any file it holds. They are not block volumes, so the
// vault functions above do not apply to them, and they are not file descriptors. Kotlin used to copy the WHOLE
// archive out of the vault into a cache file before every listing, every single-entry extraction and every bulk
// extraction (and wipe it afterwards): a 250 MB archive cost its full decrypt-and-write on each call, which added up
// to minutes for an extraction that goes one entry at a time.
//
// Instead Kotlin opens a *folder-vault input* here and hands its number to the descriptor-based functions below in
// place of a file descriptor. Real descriptors are never negative, so the numbers count down from -2 (-1 stays "no
// descriptor"); archiveInputSize / archiveSourceForInput are the only places that tell the two apart. The input holds
// a weak reference to the vault session: when the vault is closed meanwhile, reads fail and the engine reports an
// I/O error, exactly as for any read failure.

constexpr int kVaultInputFdMax = -2;

// What reading the archive cost, kept only while the archive trace is on. Counts and times, never names.
struct VaultInputStats {
    std::atomic<uint64_t> reads{0};
    std::atomic<uint64_t> bytes{0};
    std::atomic<int64_t> readUs{0};
    std::atomic<int64_t> maxReadUs{0};
};

struct VaultArchiveInput {
    std::shared_ptr<const ArchiveFileStore> store;
    std::string path;
    int64_t size = 0;
    std::shared_ptr<VaultInputStats> stats;  // null unless tracing
    int64_t openedUs = 0;
};

static std::mutex g_vaultInputMu;
static std::unordered_map<int, std::shared_ptr<VaultArchiveInput>> g_vaultInputs;
static uint32_t g_vaultInputCounter = 0;

static bool isVaultInputFd(int fd) { return fd <= kVaultInputFdMax; }
static bool isArchiveInputFd(int fd) { return fd >= 0 || isVaultInputFd(fd); }

static std::shared_ptr<VaultArchiveInput> findVaultInput(int fd) {
    std::lock_guard<std::mutex> lock(g_vaultInputMu);
    const auto it = g_vaultInputs.find(fd);
    return it == g_vaultInputs.end() ? nullptr : it->second;
}

// The vault session as a store the engine can read: files by path and offset. The session does its own locking, so
// nothing here takes a volume lock. The decrypted chunk the session hands back is wiped after it is copied out.
static std::shared_ptr<const ArchiveFileStore> makeFolderVaultStore(const std::shared_ptr<fv::Vault>& vault,
                                                                   const std::shared_ptr<VaultInputStats>& stats) {
    auto store = std::make_shared<ArchiveFileStore>();
    const std::weak_ptr<fv::Vault> weak = vault;
    store->fileSize = [weak](const std::string& path) -> int64_t {
        const auto v = weak.lock();
        return v ? v->getFileSize(path) : -1;
    };
    store->read = [weak, stats](const std::string& path, uint64_t offset, uint8_t* dest, size_t length) -> int64_t {
        const auto v = weak.lock();
        if (!v || v->closed() || offset > static_cast<uint64_t>(INT64_MAX)) return -1;
        constexpr size_t kMaxRequest = 8u * 1024 * 1024;
        const int want = static_cast<int>((std::min)(length, kMaxRequest));
        const int64_t t0 = stats ? archive_trace::nowUs() : 0;
        auto chunk = v->readFileChunk(path, static_cast<int64_t>(offset), want);
        if (stats) {
            const int64_t us = archive_trace::nowUs() - t0;
            stats->reads.fetch_add(1, std::memory_order_relaxed);
            stats->readUs.fetch_add(us, std::memory_order_relaxed);
            int64_t prev = stats->maxReadUs.load(std::memory_order_relaxed);
            while (us > prev && !stats->maxReadUs.compare_exchange_weak(prev, us, std::memory_order_relaxed)) {
            }
        }
        if (!chunk) return -1;
        const size_t n = (std::min)(chunk->size(), static_cast<size_t>(want));
        if (n > 0) std::memcpy(dest, chunk->data(), n);
        if (stats) stats->bytes.fetch_add(n, std::memory_order_relaxed);
        if (!chunk->empty()) fv::secureZero(chunk->data(), chunk->size());
        return static_cast<int64_t>(n);
    };
    store->listFiles = [weak](const std::string& dir, std::vector<std::string>* names) {
        const auto v = weak.lock();
        std::vector<fv::DirEntry> entries;
        if (!v || !v->listDirectory(dir, entries)) return false;
        for (const auto& e : entries) {
            if (!e.isDir) names->push_back(e.name);
        }
        return true;
    };
    return store;
}

// Size of the archive a descriptor stands for: a real file's size, or a folder-vault input's.
static bool archiveInputSize(int fd, uint64_t* size) {
    if (isVaultInputFd(fd)) {
        const auto input = findVaultInput(fd);
        if (!input) return false;
        *size = static_cast<uint64_t>(input->size);
        return true;
    }
    struct stat st;
    if (fstat(fd, &st) != 0) return false;
    *size = static_cast<uint64_t>(st.st_size);
    return true;
}

// The source for an archive opened as a descriptor or a folder-vault input; split sets are joined in both cases.
static ArchiveStreamSource archiveSourceForInput(int fd, uint64_t totalSize, std::string* partSetError) {
    if (!isVaultInputFd(fd)) return archiveSourceForFd(fd, totalSize, partSetError);
    ArchiveStreamSource source;
    if (const auto input = findVaultInput(fd)) {
        if (archiveOpenFromStore(input->store, input->path, &source, partSetError)) return source;
    }
    // The input was closed, or its file went away: every read fails, which the engine reports as an I/O error.
    source.size = [totalSize]() { return totalSize; };
    source.read = [](uint64_t, uint8_t*, size_t) -> int64_t { return -1; };
    return source;
}

// Same for an archive inside an unlocked vault. Streams opened for sibling parts are collected so the
// caller can close them (while holding the volume lock) together with the main one.
struct VaultPartStreams {
    std::vector<void*> streams;
    void closeAll(int volId) {
        for (void* s : streams) fsCloseStream(volId, s);
        streams.clear();
    }
};

// `callerHoldsLock`: true when the caller already holds the volume's mutex for the whole read; false when it does
// not (every current caller: the bulk and the single-entry paths), in which case every vault access here takes the
// lock itself. `lockStats` (optional, only meaningful when !callerHoldsLock and only
// while tracing) counts those acquisitions; it must outlive the returned source.
static ArchiveStreamSource vaultArchiveSource(int volId, const std::string& vaultPath, void* mainStream,
                                              uint64_t mainSize, bool callerHoldsLock,
                                              VaultPartStreams& parts, std::string* partSetError,
                                              LockStats* lockStats = nullptr) {
    auto lockedRead = [volId, callerHoldsLock, lockStats](void* stream, uint64_t offset, uint8_t* dest,
                                                          size_t length) -> int64_t {
        if (callerHoldsLock) return fsReadStream(volId, stream, offset, dest, length);
        TracedLock lock(volId, lockStats);
        return fsReadStream(volId, stream, offset, dest, length);
    };
    ArchiveStreamSource single;
    single.size = [mainSize]() { return mainSize; };
    single.read = [mainStream, lockedRead](uint64_t offset, uint8_t* dest, size_t length) -> int64_t {
        return lockedRead(mainStream, offset, dest, length);
    };

    const size_t slash = vaultPath.rfind('/');
    const std::string dir = slash == std::string::npos ? std::string() : vaultPath.substr(0, slash);
    const std::string name = slash == std::string::npos ? vaultPath : vaultPath.substr(slash + 1);
    auto prefix = [dir](const std::string& n) { return dir.empty() ? n : dir + "/" + n; };

    ArchivePartSetEnv partEnv;
    partEnv.listSiblings = [volId, dir, callerHoldsLock, lockStats]() {
        std::vector<std::string> lines;
        {
            TracedLock lock(volId, lockStats, !callerHoldsLock);
            fsListDirectory(volId, dir, lines);
        }
        std::vector<std::string> names;
        for (const auto& line : lines) {
            // "F|size|unixSecs|name" -- the name is everything after the third '|'.
            if (line.size() < 2 || line[0] != 'F') continue;
            size_t bar = 0;
            int seen = 0;
            while (seen < 3 && (bar = line.find('|', bar)) != std::string::npos) {
                ++bar;
                ++seen;
            }
            if (seen == 3) names.push_back(line.substr(bar));
        }
        return names;
    };
    partEnv.openSibling = [volId, callerHoldsLock, lockStats, prefix, lockedRead, &parts](const std::string& n, ArchiveStreamSource* out) {
        const std::string full = prefix(n);
        void* stream = nullptr;
        uint64_t size = 0;
        {
            TracedLock lock(volId, lockStats, !callerHoldsLock);
            stream = fsOpenStream(volId, full);
            if (stream) size = fsGetFileSize(volId, full);
        }
        if (!stream) return false;
        parts.streams.push_back(stream);
        out->size = [size]() { return size; };
        out->read = [stream, lockedRead](uint64_t offset, uint8_t* dest, size_t length) -> int64_t {
            return lockedRead(stream, offset, dest, length);
        };
        return true;
    };

    ArchiveStreamSource joined;
    std::string error;
    switch (archiveOpenPartSet(name, partEnv, &joined, &error)) {
        case ArchivePartSetStatus::Opened:
            return joined;
        case ArchivePartSetStatus::Missing:
            if (partSetError) *partSetError = error;
            return single;
        case ArchivePartSetStatus::NotASet:
            break;
    }
    return single;
}

static jobject buildEntryInfoMap(JNIEnv* env, const ArchiveEntryInfo& entry) {
    JavaMap map(env);
    map.putString("path", entry.path);
    map.putLong("uncompressedSize", entry.uncompressedSize);
    map.putLong("compressedSize", entry.compressedSize);
    map.putLong("modTimeEpochSeconds", static_cast<int64_t>(entry.modTimeEpochSeconds));
    map.putBool("isEncrypted", entry.isEncrypted);
    map.putBool("isDirectory", entry.isDirectory);
    map.putInt("index", entry.index);
    return map.get();
}

static jobject buildIndexResultMap(JNIEnv* env, const ArchiveIndexResult& result) {
    logArchiveFailure("scan", result.status, result.errorMessage);
    JavaMap resMap(env);
    JavaList entriesList(env, static_cast<jsize>(result.entries.size()));
    for (const auto& e : result.entries) {
        jobject eMap = buildEntryInfoMap(env, e);
        entriesList.add(eMap);
        env->DeleteLocalRef(eMap);
    }
    resMap.putInt("status", static_cast<int>(result.status));
    resMap.putBool("isSolid", result.isSolid);
    resMap.putBool("isSevenZip", result.isSevenZip);
    resMap.putString("errorMessage", result.errorMessage);
    resMap.putObject("entries", entriesList.get());
    env->DeleteLocalRef(entriesList.get());
    return resMap.get();
}

static jobject buildExtractResultMap(JNIEnv* env, const ArchiveExtractResult& result) {
    logArchiveFailure("extract", result.status, result.errorMessage);
    JavaMap resMap(env);
    resMap.putInt("status", static_cast<int>(result.status));
    resMap.putString("errorMessage", result.errorMessage);
    if (result.status == ArchiveOpenStatus::Ok) resMap.putBytes("data", result.data.data(), result.data.size());
    return resMap.get();
}

static jobject buildBulkExtractResultMap(JNIEnv* env, const ArchiveBulkExtractResult& result) {
    logArchiveFailure("extract-all", result.status, result.errorMessage);
    JavaMap resMap(env);
    resMap.putInt("status", static_cast<int>(result.status));
    resMap.putInt("extractedCount", result.extractedCount);
    resMap.putString("errorMessage", result.errorMessage);
    return resMap.get();
}

// The optional "extract only these entries" arguments of the bulk extractors: entry indices (positions in the scan)
// and the destination path of each, relative to the destination folder. Both null or both empty means the whole
// archive (or the sub-path). Returns false when the two do not describe the same entries, so a malformed call is
// refused instead of extracting more than was asked for.
static_assert(sizeof(jint) == sizeof(int32_t), "entry indices are copied straight from a jintArray");

static bool readExtractSelection(JNIEnv* env, jintArray indices, jobjectArray destPaths,
                                 ArchiveExtractOptions& out) {
    const jsize n = indices ? env->GetArrayLength(indices) : 0;
    const jsize m = destPaths ? env->GetArrayLength(destPaths) : 0;
    if (n != m) return false;
    if (n == 0) return true;
    out.selectedIndices.resize(static_cast<size_t>(n));
    env->GetIntArrayRegion(indices, 0, n, reinterpret_cast<jint*>(out.selectedIndices.data()));
    if (env->ExceptionCheck()) return false;
    out.selectedDestPaths.reserve(static_cast<size_t>(n));
    for (jsize i = 0; i < n; ++i) {
        jstring item = static_cast<jstring>(env->GetObjectArrayElement(destPaths, i));
        if (!item) return false;
        const char* chars = env->GetStringUTFChars(item, nullptr);
        if (!chars) {
            env->DeleteLocalRef(item);
            return false;
        }
        out.selectedDestPaths.emplace_back(chars);
        env->ReleaseStringUTFChars(item, chars);
        env->DeleteLocalRef(item);
    }
    return true;
}

static jobject rejectedSelectionResult(JNIEnv* env) {
    ArchiveBulkExtractResult res;
    res.status = ArchiveOpenStatus::IoError;
    res.errorMessage = "invalid entry selection";
    return buildBulkExtractResultMap(env, res);
}

// ── In-Vault single-archive runner (scan, single-entry extract) ────────
struct VaultSingleTrace {
    LockStats openClose;  // the volume lock for mounting, opening the stream and closing it
    LockStats reads;      // the lock taken per read / sibling lookup while the archive is decoded
    int64_t mountUs = 0, openUs = 0, partSetUs = 0, engineUs = 0, closeUs = 0;
};

// Opens the archive at `path` in the vault and runs `decode(source)` on it. The volume's exclusive lock is held
// for the mount, the open and the close only; while the archive is decoded every read takes it for that read alone
// (the bulk extractors always worked this way). Holding it across the whole decode kept every other operation on
// the volume (browsing, a copy, a second extraction) waiting for as long as the decode took, and an encrypted 7z can
// take seconds.
template <typename Result, typename Decode>
static Result decodeVaultArchive(int volId, const char* path, bool trace, VaultSingleTrace& t, Decode&& decode) {
    Result res;  // status defaults to IoError, which is right for "volume could not be mounted"
    void* stream = nullptr;
    uint64_t totalSize = 0;
    bool mounted;
    {
        TracedLock fsLock(volId, trace ? &t.openClose : nullptr);
        {
            archive_trace::Accum a(trace, t.mountUs);
            mounted = ensureMounted(volId);
        }
        if (mounted) {
            {
                archive_trace::Accum a(trace, t.openUs);
                stream = fsOpenStream(volId, path);
            }
            if (stream) totalSize = fsGetFileSize(volId, path);
        }
    }
    if (!mounted) return res;
    if (!stream) {
        res.status = ArchiveOpenStatus::IoError;
        res.errorMessage = "Failed to open in-vault stream for archive";
        return res;
    }

    VaultPartStreams vaultParts;
    std::string partSetError;
    ArchiveStreamSource source;
    {
        archive_trace::Accum a(trace, t.partSetUs);
        source = vaultArchiveSource(volId, path, stream, totalSize, false, vaultParts, &partSetError,
                                    trace ? &t.reads : nullptr);
    }
    if (!partSetError.empty()) {
        res.status = ArchiveOpenStatus::IoError;
        res.errorMessage = partSetError;
    } else {
        archive_trace::Accum a(trace, t.engineUs);
        res = decode(source);
    }
    {
        archive_trace::Accum a(trace, t.closeUs);
        TracedLock fsLock(volId, trace ? &t.openClose : nullptr);
        fsCloseStream(volId, stream);
        vaultParts.closeAll(volId);
    }
    return res;
}

// ── Folder-vault archive inputs ────────────────────────────────────────
// Returns a descriptor number for the archive at `vaultPath` inside the folder vault behind `vaultHandle`
// (NativeFolderVault's handle), to be passed to the archive*Fd* functions in place of a file descriptor, and closed
// with archiveCloseFolderVaultInputNative. -1 when the vault is unknown or closed, or the path is not a file.
extern "C" JNIEXPORT jint JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_archiveOpenFolderVaultInputNative(
        JNIEnv* env, jobject, jlong vaultHandle, jstring vaultPath) {
    JNI_TRY
    if (!vaultPath) return -1;
    const std::shared_ptr<fv::Vault> vault = foldervaultShare(vaultHandle);
    if (!vault || vault->closed()) return -1;

    const bool trace = archive_trace::enabled();
    auto input = std::make_shared<VaultArchiveInput>();
    input->path = jniStringToUtf8(env, vaultPath);
    if (trace) {
        input->stats = std::make_shared<VaultInputStats>();
        input->openedUs = archive_trace::nowUs();
    }
    input->store = makeFolderVaultStore(vault, input->stats);
    input->size = input->store->fileSize(input->path);
    if (input->size < 0) return -1;

    std::lock_guard<std::mutex> lock(g_vaultInputMu);
    for (int attempt = 0; attempt < 1024; ++attempt) {
        const int id = kVaultInputFdMax - static_cast<int>(g_vaultInputCounter++ & 0x3fffffffu);
        if (g_vaultInputs.count(id)) continue;
        g_vaultInputs.emplace(id, input);
        if (trace) ARCHIVE_TRACE("folder-vault-input open size=%lld", static_cast<long long>(input->size));
        return id;
    }
    return -1;
    JNI_CATCH_RETURN(-1)
}

extern "C" JNIEXPORT void JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_archiveCloseFolderVaultInputNative(JNIEnv*, jobject, jint fd) {
    if (!isVaultInputFd(fd)) return;
    std::shared_ptr<VaultArchiveInput> input;
    {
        std::lock_guard<std::mutex> lock(g_vaultInputMu);
        const auto it = g_vaultInputs.find(fd);
        if (it == g_vaultInputs.end()) return;
        input = std::move(it->second);
        g_vaultInputs.erase(it);
    }
    if (input->stats) {
        const VaultInputStats& st = *input->stats;
        const uint64_t reads = st.reads.load();
        const uint64_t bytes = st.bytes.load();
        const int64_t readUs = st.readUs.load();
        ARCHIVE_TRACE("folder-vault-input close open_for=%.1fms reads=%llu bytes=%llu vault_read=%.1fms (max %.1f) "
                      "avg_read=%.1fKiB",
                      archive_trace::ms(archive_trace::nowUs() - input->openedUs),
                      static_cast<unsigned long long>(reads), static_cast<unsigned long long>(bytes),
                      archive_trace::ms(readUs), archive_trace::ms(st.maxReadUs.load()),
                      reads ? static_cast<double>(bytes) / static_cast<double>(reads) / 1024.0 : 0.0);
    }
}

// ── In-Vault Archive Scan ──────────────────────────────────────────────
extern "C" JNIEXPORT jobject JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_archiveScanVaultNative(
        JNIEnv* env, jobject, jint volId, jstring vaultPath, jstring passphrase) {
    JNI_TRY
    if (!requireActiveSession(volId, "archiveScanVault")) {
        throwNotUnlocked(env, volId, "archiveScanVault");
        return nullptr;
    }

    const char* nativePath = env->GetStringUTFChars(vaultPath, nullptr);
    const char* nativePass = passphrase ? env->GetStringUTFChars(passphrase, nullptr) : nullptr;
    std::string passStr = nativePass ? nativePass : "";

    const bool trace = archive_trace::enabled();
    archive_trace::Timer totalTimer(trace);
    VaultSingleTrace vt;
    const ArchiveIndexResult res = decodeVaultArchive<ArchiveIndexResult>(
        volId, nativePath, trace, vt, [&](const ArchiveStreamSource& source) { return archiveScanEntries(source, passStr); });
    if (trace) {
        ARCHIVE_TRACE("vault-scan total=%.1fms engine=%.1f mount=%.1f open_stream=%.1f part_set=%.1f close=%.1f "
                      "entries=%zu status=%d",
                      archive_trace::ms(totalTimer.us()), archive_trace::ms(vt.engineUs), archive_trace::ms(vt.mountUs),
                      archive_trace::ms(vt.openUs), archive_trace::ms(vt.partSetUs), archive_trace::ms(vt.closeUs),
                      res.entries.size(), static_cast<int>(res.status));
        // `open/close` is the only time the volume is held across a stretch of this call; `reads` is one short
        // acquisition per archive read, which is what any other operation on the volume interleaves with.
        logLockStats("open/close", vt.openClose);
        logLockStats("reads     ", vt.reads);
    }

    env->ReleaseStringUTFChars(vaultPath, nativePath);
    if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);

    return buildIndexResultMap(env, res);
    JNI_CATCH_RETURN(nullptr)
}

// ── In-Vault Single-Entry Extract ──────────────────────────────────────
extern "C" JNIEXPORT jobject JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_archiveExtractVaultEntryNative(
        JNIEnv* env, jobject, jint volId, jstring vaultPath, jint targetIndex, jstring passphrase) {
    JNI_TRY
    if (!requireActiveSession(volId, "archiveExtractVaultEntry")) {
        throwNotUnlocked(env, volId, "archiveExtractVaultEntry");
        return nullptr;
    }

    const char* nativePath = env->GetStringUTFChars(vaultPath, nullptr);
    const char* nativePass = passphrase ? env->GetStringUTFChars(passphrase, nullptr) : nullptr;
    std::string passStr = nativePass ? nativePass : "";

    const bool trace = archive_trace::enabled();
    archive_trace::Timer totalTimer(trace);
    VaultSingleTrace vt;
    const ArchiveExtractResult res = decodeVaultArchive<ArchiveExtractResult>(
        volId, nativePath, trace, vt,
        [&](const ArchiveStreamSource& source) { return archiveExtractEntry(source, targetIndex, passStr); });
    if (trace) {
        ARCHIVE_TRACE("vault-extract-entry total=%.1fms engine=%.1f mount=%.1f open_stream=%.1f part_set=%.1f "
                      "close=%.1f out_bytes=%zu status=%d",
                      archive_trace::ms(totalTimer.us()), archive_trace::ms(vt.engineUs), archive_trace::ms(vt.mountUs),
                      archive_trace::ms(vt.openUs), archive_trace::ms(vt.partSetUs), archive_trace::ms(vt.closeUs),
                      res.data.size(), static_cast<int>(res.status));
        logLockStats("open/close", vt.openClose);
        logLockStats("reads     ", vt.reads);
    }

    env->ReleaseStringUTFChars(vaultPath, nativePath);
    if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);

    return buildExtractResultMap(env, res);
    JNI_CATCH_RETURN(nullptr)
}

// ── In-Vault Bulk Extract to Vault Folder ──────────────────────────────
extern "C" JNIEXPORT jobject JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_archiveExtractVaultAllNative(
        JNIEnv* env, jobject, jint volId, jstring vaultPath, jstring destDirPath,
        jstring subPath, jstring passphrase, jint opId,
        jintArray entryIndices, jobjectArray destRelPaths) {
    JNI_TRY
    if (!requireActiveSession(volId, "archiveExtractVaultAll")) {
        throwNotUnlocked(env, volId, "archiveExtractVaultAll");
        return nullptr;
    }

    ArchiveExtractOptions extractOptions;
    if (!readExtractSelection(env, entryIndices, destRelPaths, extractOptions)) {
        if (env->ExceptionCheck()) return nullptr;
        return rejectedSelectionResult(env);
    }

    const char* nativePath = env->GetStringUTFChars(vaultPath, nullptr);
    const char* nativeDestDir = destDirPath ? env->GetStringUTFChars(destDirPath, nullptr) : nullptr;
    const char* nativeSubPath = subPath ? env->GetStringUTFChars(subPath, nullptr) : nullptr;
    const char* nativePass = passphrase ? env->GetStringUTFChars(passphrase, nullptr) : nullptr;

    std::string targetDirPath = nativeDestDir ? nativeDestDir : "";
    std::string subPathStr = nativeSubPath ? nativeSubPath : "";
    std::string passStr = nativePass ? nativePass : "";

    while (!targetDirPath.empty() && targetDirPath.front() == '/') targetDirPath.erase(targetDirPath.begin());
    while (!targetDirPath.empty() && targetDirPath.back() == '/') targetDirPath.pop_back();

    const bool trace = archive_trace::enabled();
    archive_trace::Timer totalTimer(trace);
    VaultBulkTrace bulkTrace;
    VaultBulkTrace* bt = trace ? &bulkTrace : nullptr;  // the callbacks below run on this thread, inside archiveExtractAll
    int64_t openUs = 0, partSetUs = 0, engineUs = 0, closeUs = 0;

    ArchiveBulkExtractResult res;
    void* stream = nullptr;
    uint64_t totalSize = 0;

    {
        archive_trace::Accum a(trace, openUs);
        TracedLock fsLock(volId, bt ? &bt->destLock : nullptr);
        if (ensureMounted(volId)) {
            stream = fsOpenStream(volId, nativePath);
            if (stream) {
                totalSize = fsGetFileSize(volId, nativePath);
            }
        }
    }

    if (!stream) {
        res.status = ArchiveOpenStatus::IoError;
        res.errorMessage = "Failed to open archive stream in vault";
    } else {
        VaultPartStreams vaultParts;
        std::string partSetError;
        ArchiveStreamSource source;
        {
            archive_trace::Accum a(trace, partSetUs);
            source = vaultArchiveSource(volId, nativePath, stream, totalSize, false, vaultParts, &partSetError,
                                        bt ? &bt->srcLock : nullptr);
        }

        MadeDirs made;  // see ensureParentDirs
        auto makeDir = [volId, targetDirPath, bt, &made](const std::string& relPath) -> bool {
            std::string fullDest = targetDirPath.empty() ? relPath : (targetDirPath + "/" + relPath);
            const int64_t t0 = bt ? archive_trace::nowUs() : 0;
            bool ok;
            {
                TracedLock fsLock(volId, bt ? &bt->destLock : nullptr);
                ensureParentDirs(volId, fullDest, bt, &made);
                ok = createDirectoryTraced(volId, fullDest, bt, &made);
            }
            if (bt) {
                ++bt->makeDirCalls;
                bt->makeDirUs += archive_trace::nowUs() - t0;
            }
            return ok;
        };

        auto writeFileChunk = [volId, targetDirPath, bt, &made](const std::string& relPath, uint64_t offset, const uint8_t* data, size_t length) -> bool {
            std::string fullDest = targetDirPath.empty() ? relPath : (targetDirPath + "/" + relPath);
            const int64_t t0 = bt ? archive_trace::nowUs() : 0;
            bool ok;
            {
                TracedLock fsLock(volId, bt ? &bt->destLock : nullptr);
                if (offset == 0) {
                    ensureParentDirs(volId, fullDest, bt, &made);
                }
                const int64_t w0 = bt ? archive_trace::nowUs() : 0;
                ok = fsWriteFileChunk(volId, fullDest, offset, data, length);
                if (bt) bt->fsWriteUs += archive_trace::nowUs() - w0;
            }
            if (bt) {
                ++bt->chunkCalls;
                if (offset == 0) ++bt->files;
                bt->chunkBytes += length;
                bt->chunkUs += archive_trace::nowUs() - t0;
            }
            return ok;
        };

        auto progressCb = [opId](int32_t count, const std::string&) -> bool {
            if (opId > 0) {
                reportSplitJoinProgress(opId, count, 0);
                if (isSplitJoinCancelled(opId) || isCopyCancelled(opId)) return false;
            }
            return true;
        };

        if (!partSetError.empty()) {
            res.status = ArchiveOpenStatus::IoError;
            res.errorMessage = partSetError;
        } else {
            auto setModified = [volId, targetDirPath, bt](const std::string& relPath, int64_t epochSeconds) {
                setVaultEntryModified(volId, targetDirPath, relPath, epochSeconds, bt);
            };
            extractOptions.writeFailedForSpace = vaultSpaceProbe(volId, bt);
            archive_trace::Accum a(trace, engineUs);
            res = archiveExtractAll(source, passStr, subPathStr, makeDir, writeFileChunk, progressCb, setModified,
                                    &extractOptions);
        }

        {
            archive_trace::Accum a(trace, closeUs);
            TracedLock fsLock(volId, bt ? &bt->destLock : nullptr);
            fsCloseStream(volId, stream);
            vaultParts.closeAll(volId);
        }
    }
    if (bt) logVaultBulkTrace("vault-extract-all", *bt, totalTimer.us(), engineUs, openUs, partSetUs, closeUs);

    env->ReleaseStringUTFChars(vaultPath, nativePath);
    if (destDirPath && nativeDestDir) env->ReleaseStringUTFChars(destDirPath, nativeDestDir);
    if (subPath && nativeSubPath) env->ReleaseStringUTFChars(subPath, nativeSubPath);
    if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);

    return buildBulkExtractResultMap(env, res);
    JNI_CATCH_RETURN(nullptr)
}

// ── Local File Bulk Extract to Vault Folder ────────────────────────────
extern "C" JNIEXPORT jobject JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_archiveExtractFdToVaultNative(
        JNIEnv* env, jobject, jint fd, jint destVolId, jstring destDirPath,
        jstring subPath, jstring passphrase, jint opId,
        jintArray entryIndices, jobjectArray destRelPaths) {
    JNI_TRY
    if (!isArchiveInputFd(fd) || !requireActiveSession(destVolId, "archiveExtractFdToVault")) {
        throwNotUnlocked(env, destVolId, "archiveExtractFdToVault");
        return nullptr;
    }

    ArchiveExtractOptions extractOptions;
    if (!readExtractSelection(env, entryIndices, destRelPaths, extractOptions)) {
        if (env->ExceptionCheck()) return nullptr;
        return rejectedSelectionResult(env);
    }

    const char* nativeDestDir = destDirPath ? env->GetStringUTFChars(destDirPath, nullptr) : nullptr;
    const char* nativeSubPath = subPath ? env->GetStringUTFChars(subPath, nullptr) : nullptr;
    const char* nativePass = passphrase ? env->GetStringUTFChars(passphrase, nullptr) : nullptr;

    std::string targetDirPath = nativeDestDir ? nativeDestDir : "";
    std::string subPathStr = nativeSubPath ? nativeSubPath : "";
    std::string passStr = nativePass ? nativePass : "";

    while (!targetDirPath.empty() && targetDirPath.front() == '/') targetDirPath.erase(targetDirPath.begin());
    while (!targetDirPath.empty() && targetDirPath.back() == '/') targetDirPath.pop_back();

    uint64_t totalSize = 0;
    if (!archiveInputSize(fd, &totalSize)) {
        if (destDirPath && nativeDestDir) env->ReleaseStringUTFChars(destDirPath, nativeDestDir);
        if (subPath && nativeSubPath) env->ReleaseStringUTFChars(subPath, nativeSubPath);
        if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);
        return nullptr;
    }

    const bool trace = archive_trace::enabled();
    archive_trace::Timer totalTimer(trace);
    VaultBulkTrace bulkTrace;
    VaultBulkTrace* bt = trace ? &bulkTrace : nullptr;  // the callbacks below run on this thread, inside archiveExtractAll
    int64_t partSetUs = 0, engineUs = 0;

    ArchiveStreamSource source;
    {
        archive_trace::Accum a(trace, partSetUs);
        source = archiveSourceForInput(fd, totalSize, nullptr);
    }

    MadeDirs made;  // see ensureParentDirs
    auto makeDir = [destVolId, targetDirPath, bt, &made](const std::string& relPath) -> bool {
        std::string fullDest = targetDirPath.empty() ? relPath : (targetDirPath + "/" + relPath);
        const int64_t t0 = bt ? archive_trace::nowUs() : 0;
        bool ok;
        {
            TracedLock fsLock(destVolId, bt ? &bt->destLock : nullptr);
            ensureParentDirs(destVolId, fullDest, bt, &made);
            ok = createDirectoryTraced(destVolId, fullDest, bt, &made);
        }
        if (bt) {
            ++bt->makeDirCalls;
            bt->makeDirUs += archive_trace::nowUs() - t0;
        }
        return ok;
    };

    auto writeFileChunk = [destVolId, targetDirPath, bt, &made](const std::string& relPath, uint64_t offset, const uint8_t* data, size_t length) -> bool {
        std::string fullDest = targetDirPath.empty() ? relPath : (targetDirPath + "/" + relPath);
        const int64_t t0 = bt ? archive_trace::nowUs() : 0;
        bool ok;
        {
            TracedLock fsLock(destVolId, bt ? &bt->destLock : nullptr);
            if (offset == 0) {
                ensureParentDirs(destVolId, fullDest, bt, &made);
            }
            const int64_t w0 = bt ? archive_trace::nowUs() : 0;
            ok = fsWriteFileChunk(destVolId, fullDest, offset, data, length);
            if (bt) bt->fsWriteUs += archive_trace::nowUs() - w0;
        }
        if (bt) {
            ++bt->chunkCalls;
            if (offset == 0) ++bt->files;
            bt->chunkBytes += length;
            bt->chunkUs += archive_trace::nowUs() - t0;
        }
        return ok;
    };

    auto progressCb = [opId](int32_t count, const std::string&) -> bool {
        if (opId > 0) {
            reportSplitJoinProgress(opId, count, 0);
            if (isSplitJoinCancelled(opId) || isCopyCancelled(opId)) return false;
        }
        return true;
    };

    auto setModified = [destVolId, targetDirPath, bt](const std::string& relPath, int64_t epochSeconds) {
        setVaultEntryModified(destVolId, targetDirPath, relPath, epochSeconds, bt);
    };
    ArchiveBulkExtractResult res;
    {
        extractOptions.writeFailedForSpace = vaultSpaceProbe(destVolId, bt);
        archive_trace::Accum a(trace, engineUs);
        res = archiveExtractAll(source, passStr, subPathStr, makeDir, writeFileChunk, progressCb, setModified,
                                &extractOptions);
    }
    // The source here is a plain device file: its reads take no vault lock, so `lock[src]` stays at zero.
    if (bt) logVaultBulkTrace("fd-extract-to-vault", *bt, totalTimer.us(), engineUs, 0, partSetUs, 0);

    if (destDirPath && nativeDestDir) env->ReleaseStringUTFChars(destDirPath, nativeDestDir);
    if (subPath && nativeSubPath) env->ReleaseStringUTFChars(subPath, nativeSubPath);
    if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);

    return buildBulkExtractResultMap(env, res);
    JNI_CATCH_RETURN(nullptr)
}

// ── Extraction straight into a folder vault ────────────────────────────
// The folder-vault counterpart of archiveExtractFdToVaultNative: decoded data is encrypted into the vault as it
// arrives (archive/archive_vault_sink.h), with no plaintext temporary tree on the device. Null when the vault is
// unknown, closed or read-only.
extern "C" JNIEXPORT jobject JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_archiveExtractFdToFolderVaultNative(
        JNIEnv* env, jobject, jint fd, jlong vaultHandle, jstring destDirPath,
        jstring subPath, jstring passphrase, jint opId,
        jintArray entryIndices, jobjectArray destRelPaths) {
    JNI_TRY
    const std::shared_ptr<fv::Vault> vault = foldervaultShare(vaultHandle);
    if (!isArchiveInputFd(fd) || !vault || vault->closed() || vault->readOnly()) return nullptr;

    ArchiveExtractOptions extractOptions;
    if (!readExtractSelection(env, entryIndices, destRelPaths, extractOptions)) {
        if (env->ExceptionCheck()) return nullptr;
        return rejectedSelectionResult(env);
    }
    // Vault names are standard UTF-8. The selection was read as the JVM's modified UTF-8, which differs for
    // characters outside the BMP (emoji), so read it again.
    for (size_t i = 0; i < extractOptions.selectedDestPaths.size(); ++i) {
        jstring item = static_cast<jstring>(env->GetObjectArrayElement(destRelPaths, static_cast<jsize>(i)));
        extractOptions.selectedDestPaths[i] = jniStringToUtf8(env, item);
        env->DeleteLocalRef(item);
    }

    std::string targetDirPath = destDirPath ? jniStringToUtf8(env, destDirPath) : std::string();
    while (!targetDirPath.empty() && targetDirPath.front() == '/') targetDirPath.erase(targetDirPath.begin());
    while (!targetDirPath.empty() && targetDirPath.back() == '/') targetDirPath.pop_back();
    const std::string subPathStr = subPath ? jniStringToUtf8(env, subPath) : std::string();

    uint64_t totalSize = 0;
    if (!archiveInputSize(fd, &totalSize)) return nullptr;
    const ArchiveStreamSource source = archiveSourceForInput(fd, totalSize, nullptr);

    // The passphrase is read the way every other extraction route reads it.
    const char* nativePass = passphrase ? env->GetStringUTFChars(passphrase, nullptr) : nullptr;
    const std::string passStr = nativePass ? nativePass : "";
    if (nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);

    auto progressCb = [opId](int32_t count, const std::string&) -> bool {
        if (opId > 0) {
            reportSplitJoinProgress(opId, count, 0);
            if (isSplitJoinCancelled(opId) || isCopyCancelled(opId)) return false;
        }
        return true;
    };

    ArchiveBulkExtractResult res;
    int32_t skipped = 0;
    {
        ArchiveVaultSink sink(*vault, targetDirPath, kVaultSpaceSlackBytes);
        extractOptions.finishFile = [&sink](const std::string& rel, uint64_t bytes) { return sink.finish(rel, bytes); };
        extractOptions.writeFailedForSpace = [&sink](size_t) { return sink.outOfSpace(); };
        res = archiveExtractAll(
            source, passStr, subPathStr,
            [&sink](const std::string& rel) { return sink.makeDir(rel); },
            [&sink](const std::string& rel, uint64_t offset, const uint8_t* data, size_t length) {
                return sink.write(rel, offset, data, length);
            },
            progressCb,
            [&sink](const std::string& rel, int64_t seconds) { sink.setModified(rel, seconds); },
            &extractOptions);
        sink.commit();
        skipped = sink.skipped();
    }
    if (skipped > 0) {
        res.extractedCount = res.extractedCount > skipped ? res.extractedCount - skipped : 0;
        if (res.status == ArchiveOpenStatus::Ok) {
            res.status = ArchiveOpenStatus::IoError;
            res.errorMessage = std::to_string(skipped) + " file(s) could not be written to the vault";
        }
    }
    return buildBulkExtractResultMap(env, res);
    JNI_CATCH_RETURN(nullptr)
}

extern "C" JNIEXPORT jobject JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_archiveExtractFdToLocalDirNative(
        JNIEnv* env, jobject, jint fd, jstring destDirPath,
        jstring subPath, jstring passphrase, jint opId,
        jintArray entryIndices, jobjectArray destRelPaths) {
    JNI_TRY
    if (!isArchiveInputFd(fd)) return nullptr;

    ArchiveExtractOptions extractOptions;
    if (!readExtractSelection(env, entryIndices, destRelPaths, extractOptions)) {
        if (env->ExceptionCheck()) return nullptr;
        return rejectedSelectionResult(env);
    }

    const char* nativeDestDir = destDirPath ? env->GetStringUTFChars(destDirPath, nullptr) : nullptr;
    const char* nativeSubPath = subPath ? env->GetStringUTFChars(subPath, nullptr) : nullptr;
    const char* nativePass = passphrase ? env->GetStringUTFChars(passphrase, nullptr) : nullptr;

    std::string targetDirPath = nativeDestDir ? nativeDestDir : "";
    std::string subPathStr = nativeSubPath ? nativeSubPath : "";
    std::string passStr = nativePass ? nativePass : "";

    while (!targetDirPath.empty() && targetDirPath.back() == '/') targetDirPath.pop_back();

    uint64_t totalSize = 0;
    if (!archiveInputSize(fd, &totalSize)) {
        if (destDirPath && nativeDestDir) env->ReleaseStringUTFChars(destDirPath, nativeDestDir);
        if (subPath && nativeSubPath) env->ReleaseStringUTFChars(subPath, nativeSubPath);
        if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);
        return nullptr;
    }

    const bool trace = archive_trace::enabled();
    archive_trace::Timer totalTimer(trace);
    LocalBulkTrace localTrace;
    LocalBulkTrace* lt = trace ? &localTrace : nullptr;  // the callbacks below run on this thread, inside archiveExtractAll
    int64_t partSetUs = 0, engineUs = 0;

    ArchiveStreamSource source;
    {
        archive_trace::Accum a(trace, partSetUs);
        source = archiveSourceForInput(fd, totalSize, nullptr);
    }

    auto mkdirTraced = [lt](const std::string& path) {
        return timedSyscall(lt, &LocalBulkTrace::mkdirCalls, &LocalBulkTrace::mkdirUs,
                            [&] { return mkdir(path.c_str(), 0755); });
    };

    // Each directory is created once per run (a file at depth d used to cost d mkdir calls), and the file being
    // written stays open across its chunks instead of being opened and closed for every one.
    MadeDirs madeDirs;
    auto ensureLocalParents = [&](const std::string& fullDest) {
        size_t pos = 0;
        while ((pos = fullDest.find('/', pos)) != std::string::npos) {
            if (pos > 0) {
                const std::string sub = fullDest.substr(0, pos);
                if (madeDirs.insert(sub).second) mkdirTraced(sub);
            }
            pos++;
        }
    };

    auto makeDir = [&](const std::string& relPath) -> bool {
        const std::string fullDest = targetDirPath + "/" + relPath;
        ensureLocalParents(fullDest);
        if (!madeDirs.insert(fullDest).second) return true;
        return mkdirTraced(fullDest) == 0 || errno == EEXIST;
    };

    int curFd = -1;
    std::string curPath;
    bool lastFailureWasNoSpace = false;  // read by the engine's writeFailedForSpace probe, right after a failure
    struct FdGuard {
        int& fd;
        ~FdGuard() {
            if (fd >= 0) close(fd);
        }
    } fdGuard{curFd};
    auto closeCurrent = [&] {
        if (curFd < 0) return;
        const int toClose = curFd;
        curFd = -1;
        timedSyscall(lt, &LocalBulkTrace::closeCalls, &LocalBulkTrace::closeUs, [&] { return close(toClose); });
    };
    auto noteFailure = [&](int err) { lastFailureWasNoSpace = (err == ENOSPC || err == EDQUOT); };

    auto writeFileChunk = [&](const std::string& relPath, uint64_t offset, const uint8_t* data, size_t length) -> bool {
        const std::string fullDest = targetDirPath + "/" + relPath;
        if (lt) lt->bytes += length;
        if (!data && offset == 0) {
            // The engine announces every file with an empty write before its data: create (or truncate) it.
            if (lt) ++lt->files;
            closeCurrent();
            ensureLocalParents(fullDest);
            curFd = timedSyscall(lt, &LocalBulkTrace::openCalls, &LocalBulkTrace::openUs,
                                 [&] { return open(fullDest.c_str(), O_CREAT | O_TRUNC | O_WRONLY, 0644); });
            if (curFd < 0) {
                noteFailure(errno);
                return false;
            }
            curPath = fullDest;
            return true;
        }
        if (length == 0) return true;
        if (curFd < 0 || curPath != fullDest) {
            closeCurrent();
            ensureLocalParents(fullDest);
            curFd = timedSyscall(lt, &LocalBulkTrace::openCalls, &LocalBulkTrace::openUs, [&] {
                return open(fullDest.c_str(), offset == 0 ? (O_CREAT | O_TRUNC | O_WRONLY) : O_WRONLY, 0644);
            });
            if (curFd < 0) {
                noteFailure(errno);
                return false;
            }
            curPath = fullDest;
        }
        size_t done = 0;
        while (done < length) {
            const ssize_t n = timedSyscall(lt, &LocalBulkTrace::pwriteCalls, &LocalBulkTrace::pwriteUs, [&] {
                return pwrite(curFd, data + done, length - done, static_cast<off_t>(offset + done));
            });
            if (n < 0) {
                if (errno == EINTR) continue;
                noteFailure(errno);
                return false;
            }
            if (n == 0) {  // nothing written for a non-empty request: the filesystem has no room left
                noteFailure(ENOSPC);
                return false;
            }
            done += static_cast<size_t>(n);
        }
        return true;
    };

    auto progressCb = [opId](int32_t count, const std::string&) -> bool {
        if (opId > 0) {
            reportSplitJoinProgress(opId, count, 0);
            if (isSplitJoinCancelled(opId) || isCopyCancelled(opId)) return false;
        }
        return true;
    };

    auto setModified = [targetDirPath, lt](const std::string& relPath, int64_t epochSeconds) {
        setLocalEntryModified(targetDirPath, relPath, epochSeconds, lt);
    };
    ArchiveBulkExtractResult res;
    {
        extractOptions.writeFailedForSpace = [&lastFailureWasNoSpace](size_t) { return lastFailureWasNoSpace; };
        archive_trace::Accum a(trace, engineUs);
        res = archiveExtractAll(source, passStr, subPathStr, makeDir, writeFileChunk, progressCb, setModified,
                                &extractOptions);
    }
    closeCurrent();
    if (lt) {
        ARCHIVE_TRACE("fd-extract-to-local-dir total=%.1fms engine=%.1f part_set=%.1f files=%llu bytes=%llu",
                      archive_trace::ms(totalTimer.us()), archive_trace::ms(engineUs), archive_trace::ms(partSetUs),
                      static_cast<unsigned long long>(lt->files), static_cast<unsigned long long>(lt->bytes));
        ARCHIVE_TRACE("  syscalls: mkdir=%llu/%.1fms open=%llu/%.1fms pwrite=%llu/%.1fms close=%llu/%.1fms "
                      "utimensat=%llu/%.1fms%s",
                      static_cast<unsigned long long>(lt->mkdirCalls), archive_trace::ms(lt->mkdirUs),
                      static_cast<unsigned long long>(lt->openCalls), archive_trace::ms(lt->openUs),
                      static_cast<unsigned long long>(lt->pwriteCalls), archive_trace::ms(lt->pwriteUs),
                      static_cast<unsigned long long>(lt->closeCalls), archive_trace::ms(lt->closeUs),
                      static_cast<unsigned long long>(lt->mtimeCalls), archive_trace::ms(lt->mtimeUs),
                      lt->openCalls > 2 * lt->files && lt->files > 0 ? " OPEN_CLOSE_PER_CHUNK" : "");
    }

    if (destDirPath && nativeDestDir) env->ReleaseStringUTFChars(destDirPath, nativeDestDir);
    if (subPath && nativeSubPath) env->ReleaseStringUTFChars(subPath, nativeSubPath);
    if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);

    return buildBulkExtractResultMap(env, res);
    JNI_CATCH_RETURN(nullptr)
}

// ── Local File Archive Scan ────────────────────────────────────────────
extern "C" JNIEXPORT jobject JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_archiveScanFdNative(
        JNIEnv* env, jobject, jint fd, jstring passphrase) {
    JNI_TRY
    if (!isArchiveInputFd(fd)) return nullptr;

    const char* nativePass = passphrase ? env->GetStringUTFChars(passphrase, nullptr) : nullptr;
    std::string passStr = nativePass ? nativePass : "";

    uint64_t totalSize = 0;
    if (!archiveInputSize(fd, &totalSize)) {
        if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);
        return nullptr;
    }

    std::string partSetError;
    ArchiveStreamSource source = archiveSourceForInput(fd, totalSize, &partSetError);

    ArchiveIndexResult res;
    if (!partSetError.empty()) {
        res.status = ArchiveOpenStatus::IoError;
        res.errorMessage = partSetError;
    } else {
        res = archiveScanEntries(source, passStr);
    }

    if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);
    return buildIndexResultMap(env, res);
    JNI_CATCH_RETURN(nullptr)
}

// ── Local File Single-Entry Extract ────────────────────────────────────
extern "C" JNIEXPORT jobject JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_archiveExtractFdEntryNative(
        JNIEnv* env, jobject, jint fd, jint targetIndex, jstring passphrase) {
    JNI_TRY
    if (!isArchiveInputFd(fd)) return nullptr;

    const char* nativePass = passphrase ? env->GetStringUTFChars(passphrase, nullptr) : nullptr;
    std::string passStr = nativePass ? nativePass : "";

    uint64_t totalSize = 0;
    if (!archiveInputSize(fd, &totalSize)) {
        if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);
        ArchiveExtractResult res;
        res.status = ArchiveOpenStatus::IoError;
        res.errorMessage = "Failed to stat archive file descriptor";
        return buildExtractResultMap(env, res);
    }

    ArchiveStreamSource source = archiveSourceForInput(fd, totalSize, nullptr);

    ArchiveExtractResult res = archiveExtractEntry(source, targetIndex, passStr);

    if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);
    return buildExtractResultMap(env, res);
    JNI_CATCH_RETURN(nullptr)
}

// ── Local File Single-Entry Stream to File Descriptor ──────────────────
extern "C" JNIEXPORT jobject JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_archiveExtractFdEntryToFdNative(
        JNIEnv* env, jobject, jint sourceFd, jint targetIndex, jstring passphrase, jint destFd) {
    JNI_TRY
    ArchiveExtractResult result;
    if (!isArchiveInputFd(sourceFd) || destFd < 0) {
        result.errorMessage = "source and destination file descriptors are required";
        return buildExtractResultMap(env, result);
    }

    const char* nativePass = passphrase ? env->GetStringUTFChars(passphrase, nullptr) : nullptr;
    const std::string passStr = nativePass ? nativePass : "";

    uint64_t totalSize = 0;
    if (!archiveInputSize(sourceFd, &totalSize)) {
        if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);
        result.errorMessage = "Failed to stat archive file descriptor";
        return buildExtractResultMap(env, result);
    }

    ArchiveStreamSource source = archiveSourceForInput(sourceFd, totalSize, nullptr);

    uint64_t destinationOffset = 0;
    result = archiveExtractEntryToSink(
        source,
        targetIndex,
        passStr,
        [destFd, &destinationOffset](const uint8_t* data, size_t length) -> bool {
            size_t written = 0;
            while (written < length) {
                const ssize_t n = pwrite(
                    destFd,
                    data + written,
                    length - written,
                    static_cast<off_t>(destinationOffset + written)
                );
                if (n <= 0) return false;
                written += static_cast<size_t>(n);
            }
            destinationOffset += length;
            return true;
        }
    );

    if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);
    return buildExtractResultMap(env, result);
    JNI_CATCH_RETURN(nullptr)
}

// Progress/cancel hook shared by the archiveCreate* entry points. The engine
// reports progress on a 0..totalSourceBytes scale, where the total is the sum of
// the files going in, so Dart can keep showing "done / total" in real file
// sizes. For 7z and ISO the top part of that scale covers copying the buffered
// output to the destination, so a store doesn't sit at 100% while it finishes.
// (It used to report bytes written to the destination with a total of 0, which
// for those formats stays at 0 until the archive is closed.)
static std::function<bool(uint64_t)> makeCreateProgress(jint opId, uint64_t totalSourceBytes) {
    return [opId, totalSourceBytes](uint64_t sourceBytesProcessed) -> bool {
        if (opId > 0) {
            reportSplitJoinProgress(opId, sourceBytesProcessed, totalSourceBytes);
            if (isSplitJoinCancelled(opId) || isCopyCancelled(opId)) return false;
        }
        return true;
    };
}

// Maps the Dart/Kotlin method code onto the engine enum. An unknown code
// falls back to the format's default instead of being cast blindly, so a stale
// caller can't select a codec that doesn't exist.
static ArchiveCompressionMethod toCompressionMethod(jint code) {
    switch (code) {
        case 1: return ArchiveCompressionMethod::Deflate;
        case 2: return ArchiveCompressionMethod::Lzma;
        case 3: return ArchiveCompressionMethod::Lzma2;
        default: return ArchiveCompressionMethod::Default;
    }
}

// A caller keeps an empty folder in an archive by sending an entry name with a
// trailing '/'. The folder's own path is never opened or measured. libarchive
// gets the name without the slash: its ZIP and TAR writers add it themselves,
// while the 7z writer stores names exactly as given.
static bool hasDirectoryMarker(const std::string& entryName) {
    return !entryName.empty() && entryName.back() == '/';
}

static std::string withoutDirectoryMarker(std::string entryName) {
    while (entryName.size() > 1 && entryName.back() == '/') entryName.pop_back();
    return entryName;
}

// ── Create Archive: In-Vault Files -> Local File Descriptor ────────────
extern "C" JNIEXPORT jboolean JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_archiveCreateVaultToFdNative(
        JNIEnv* env, jobject,
        jint srcVolId, jobjectArray vaultPaths, jobjectArray entryNames, jlongArray modifiedSecs,
        jint destFd, jint format, jstring passphrase, jboolean encryptFilenames,
        jint compressionLevel, jint compressionMethod, jint opId) {
    JNI_TRY
    if (destFd < 0 || !vaultPaths || !entryNames || !modifiedSecs) return JNI_FALSE;
    if (!requireActiveSession(srcVolId, "archiveCreateVaultToFd")) {
        throwNotUnlocked(env, srcVolId, "archiveCreateVaultToFd");
        return JNI_FALSE;
    }

    const jsize count = env->GetArrayLength(vaultPaths);
    std::vector<int64_t> sourceModifiedSecs;
    if (!readModifiedSecs(env, modifiedSecs, count, sourceModifiedSecs)) return JNI_FALSE;
    const char* nativePass = passphrase ? env->GetStringUTFChars(passphrase, nullptr) : nullptr;
    std::string passStr = nativePass ? nativePass : "";

    std::vector<std::string> vPaths(count);
    std::vector<std::string> inArchivePaths(count);
    for (jsize i = 0; i < count; i++) {
        jstring jvp = static_cast<jstring>(env->GetObjectArrayElement(vaultPaths, i));
        jstring jnp = static_cast<jstring>(env->GetObjectArrayElement(entryNames, i));
        const char* vp = env->GetStringUTFChars(jvp, nullptr);
        const char* np = env->GetStringUTFChars(jnp, nullptr);
        vPaths[i] = vp;
        inArchivePaths[i] = np;
        env->ReleaseStringUTFChars(jvp, vp);
        env->ReleaseStringUTFChars(jnp, np);
        env->DeleteLocalRef(jvp);
        env->DeleteLocalRef(jnp);
    }

    uint64_t destOffset = 0;
    ArchiveSink sink;
    sink.write = [destFd, &destOffset](const uint8_t* data, size_t length) -> int64_t {
        ssize_t n = pwrite(destFd, data, length, static_cast<off_t>(destOffset));
        if (n < 0 || static_cast<size_t>(n) != length) return -1;
        destOffset += length;
        return static_cast<int64_t>(n);
    };

    std::vector<ArchiveSourceEntry> entries(count);
    std::vector<void*> openStreams(count, nullptr);
    std::vector<uint64_t> streamOffsets(count, 0);

    {
        std::unique_lock<std::shared_mutex> fsLock(volumes[srcVolId].mutex);
        if (!ensureMounted(srcVolId)) {
            if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);
            return JNI_FALSE;
        }

        for (jsize i = 0; i < count; i++) {
            entries[i].modTimeEpochSeconds = sourceModifiedSecs[i];
            if (hasDirectoryMarker(inArchivePaths[i])) {
                entries[i].pathInArchive = withoutDirectoryMarker(inArchivePaths[i]);
                entries[i].isDirectory = true;
                continue;
            }
            entries[i].pathInArchive = inArchivePaths[i];
            entries[i].uncompressedSize = fsGetFileSize(srcVolId, vPaths[i]);
            entries[i].isDirectory = false;

            void* stream = fsOpenStream(srcVolId, vPaths[i]);
            openStreams[i] = stream;

            entries[i].readData = [srcVolId, stream, &streamOffsets, i](uint8_t* dest, size_t length) -> int64_t {
                if (!stream) return -1;
                int32_t n = fsReadStream(srcVolId, stream, streamOffsets[i], dest, length);
                if (n > 0) streamOffsets[i] += static_cast<uint64_t>(n);
                return n;
            };
        }
    }

    uint64_t totalSourceBytes = 0;
    for (const auto& e : entries) {
        if (!e.isDirectory) totalSourceBytes += e.uncompressedSize;
    }

    ArchiveCreateResult res = archiveCreate(
        sink, static_cast<ArchiveFormat>(format), entries, passStr,
        encryptFilenames == JNI_TRUE, makeCreateProgress(opId, totalSourceBytes),
        static_cast<int>(compressionLevel),
        toCompressionMethod(compressionMethod)
    );

    {
        std::unique_lock<std::shared_mutex> fsLock(volumes[srcVolId].mutex);
        for (void* s : openStreams) {
            if (s) fsCloseStream(srcVolId, s);
        }
    }

    if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);
    logArchiveFailure("create-vault-to-fd", res.status, res.errorMessage);
    return (res.status == ArchiveOpenStatus::Ok) ? JNI_TRUE : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}

// ── Create Archive: In-Vault Files -> In-Vault Target File ─────────────
extern "C" JNIEXPORT jboolean JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_archiveCreateVaultToVaultNative(
        JNIEnv* env, jobject,
        jint srcVolId, jobjectArray vaultPaths, jobjectArray entryNames, jlongArray modifiedSecs,
        jint destVolId, jstring destVaultPath, jint format, jstring passphrase,
        jboolean encryptFilenames, jint compressionLevel, jint compressionMethod, jint opId) {
    JNI_TRY
    if (!vaultPaths || !entryNames || !modifiedSecs || !destVaultPath) return JNI_FALSE;
    if (!requireActiveSession(srcVolId, "archiveCreateVaultToVault (src)") ||
        !requireActiveSession(destVolId, "archiveCreateVaultToVault (dest)")) {
        throwNotUnlocked(env, srcVolId, "archiveCreateVaultToVault");
        return JNI_FALSE;
    }

    const jsize count = env->GetArrayLength(vaultPaths);
    std::vector<int64_t> sourceModifiedSecs;
    if (!readModifiedSecs(env, modifiedSecs, count, sourceModifiedSecs)) return JNI_FALSE;
    const char* nativeDestPath = env->GetStringUTFChars(destVaultPath, nullptr);
    const char* nativePass = passphrase ? env->GetStringUTFChars(passphrase, nullptr) : nullptr;
    std::string passStr = nativePass ? nativePass : "";
    std::string targetVaultPath = nativeDestPath;

    std::vector<std::string> vPaths(count);
    std::vector<std::string> inArchivePaths(count);
    for (jsize i = 0; i < count; i++) {
        jstring jvp = static_cast<jstring>(env->GetObjectArrayElement(vaultPaths, i));
        jstring jnp = static_cast<jstring>(env->GetObjectArrayElement(entryNames, i));
        const char* vp = env->GetStringUTFChars(jvp, nullptr);
        const char* np = env->GetStringUTFChars(jnp, nullptr);
        vPaths[i] = vp;
        inArchivePaths[i] = np;
        env->ReleaseStringUTFChars(jvp, vp);
        env->ReleaseStringUTFChars(jnp, np);
        env->DeleteLocalRef(jvp);
        env->DeleteLocalRef(jnp);
    }

    uint64_t destOffset = 0;
    ArchiveSink sink;
    sink.write = [destVolId, targetVaultPath, &destOffset](const uint8_t* data, size_t length) -> int64_t {
        std::unique_lock<std::shared_mutex> fsLock(volumes[destVolId].mutex);
        if (destOffset == 0) {
            ensureParentDirs(destVolId, targetVaultPath);
        }
        bool ok = fsWriteFileChunk(destVolId, targetVaultPath, destOffset, data, length);
        if (!ok) return -1;
        destOffset += length;
        return static_cast<int64_t>(length);
    };

    std::vector<ArchiveSourceEntry> entries(count);
    std::vector<void*> openStreams(count, nullptr);
    std::vector<uint64_t> streamOffsets(count, 0);

    {
        std::unique_lock<std::shared_mutex> fsLock(volumes[srcVolId].mutex);
        if (!ensureMounted(srcVolId)) {
            env->ReleaseStringUTFChars(destVaultPath, nativeDestPath);
            if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);
            return JNI_FALSE;
        }

        for (jsize i = 0; i < count; i++) {
            entries[i].modTimeEpochSeconds = sourceModifiedSecs[i];
            if (hasDirectoryMarker(inArchivePaths[i])) {
                entries[i].pathInArchive = withoutDirectoryMarker(inArchivePaths[i]);
                entries[i].isDirectory = true;
                continue;
            }
            entries[i].pathInArchive = inArchivePaths[i];
            entries[i].uncompressedSize = fsGetFileSize(srcVolId, vPaths[i]);
            entries[i].isDirectory = false;

            void* stream = fsOpenStream(srcVolId, vPaths[i]);
            openStreams[i] = stream;

            entries[i].readData = [srcVolId, stream, &streamOffsets, i](uint8_t* dest, size_t length) -> int64_t {
                if (!stream) return -1;
                std::unique_lock<std::shared_mutex> streamLock(volumes[srcVolId].mutex);
                int32_t n = fsReadStream(srcVolId, stream, streamOffsets[i], dest, length);
                if (n > 0) streamOffsets[i] += static_cast<uint64_t>(n);
                return n;
            };
        }
    }

    uint64_t totalSourceBytes = 0;
    for (const auto& e : entries) {
        if (!e.isDirectory) totalSourceBytes += e.uncompressedSize;
    }

    ArchiveCreateResult res = archiveCreate(
        sink, static_cast<ArchiveFormat>(format), entries, passStr,
        encryptFilenames == JNI_TRUE, makeCreateProgress(opId, totalSourceBytes),
        static_cast<int>(compressionLevel),
        toCompressionMethod(compressionMethod)
    );

    {
        std::unique_lock<std::shared_mutex> fsLock(volumes[srcVolId].mutex);
        for (void* s : openStreams) {
            if (s) fsCloseStream(srcVolId, s);
        }
    }

    env->ReleaseStringUTFChars(destVaultPath, nativeDestPath);
    if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);
    logArchiveFailure("create-vault-to-vault", res.status, res.errorMessage);
    return (res.status == ArchiveOpenStatus::Ok) ? JNI_TRUE : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}

// ── Create Archive: Local Files -> Local File Descriptor ───────────────
extern "C" JNIEXPORT jboolean JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_archiveCreateLocalToFdNative(
        JNIEnv* env, jobject,
        jobjectArray localPaths, jobjectArray entryNames, jlongArray modifiedSecs,
        jint destFd, jint format, jstring passphrase, jboolean encryptFilenames,
        jint compressionLevel, jint compressionMethod, jint opId) {
    JNI_TRY
    if (destFd < 0 || !localPaths || !entryNames || !modifiedSecs) return JNI_FALSE;

    const jsize count = env->GetArrayLength(localPaths);
    std::vector<int64_t> sourceModifiedSecs;
    if (!readModifiedSecs(env, modifiedSecs, count, sourceModifiedSecs)) return JNI_FALSE;
    const char* nativePass = passphrase ? env->GetStringUTFChars(passphrase, nullptr) : nullptr;
    std::string passStr = nativePass ? nativePass : "";

    std::vector<std::string> lPaths(count);
    std::vector<std::string> inArchivePaths(count);
    for (jsize i = 0; i < count; i++) {
        jstring jlp = static_cast<jstring>(env->GetObjectArrayElement(localPaths, i));
        jstring jnp = static_cast<jstring>(env->GetObjectArrayElement(entryNames, i));
        const char* lp = env->GetStringUTFChars(jlp, nullptr);
        const char* np = env->GetStringUTFChars(jnp, nullptr);
        lPaths[i] = lp;
        inArchivePaths[i] = np;
        env->ReleaseStringUTFChars(jlp, lp);
        env->ReleaseStringUTFChars(jnp, np);
        env->DeleteLocalRef(jlp);
        env->DeleteLocalRef(jnp);
    }

    uint64_t destOffset = 0;
    ArchiveSink sink;
    sink.write = [destFd, &destOffset](const uint8_t* data, size_t length) -> int64_t {
        ssize_t n = pwrite(destFd, data, length, static_cast<off_t>(destOffset));
        if (n < 0 || static_cast<size_t>(n) != length) return -1;
        destOffset += length;
        return static_cast<int64_t>(n);
    };

    std::vector<ArchiveSourceEntry> entries(count);
    std::vector<int> openFds(count, -1);
    std::vector<uint64_t> readOffsets(count, 0);

    for (jsize i = 0; i < count; i++) {
        if (hasDirectoryMarker(inArchivePaths[i])) {
            entries[i].pathInArchive = withoutDirectoryMarker(inArchivePaths[i]);
            entries[i].isDirectory = true;
            entries[i].modTimeEpochSeconds = sourceModifiedSecs[i];
            continue;
        }
        entries[i].pathInArchive = inArchivePaths[i];

        struct stat st;
        if (stat(lPaths[i].c_str(), &st) == 0) {
            entries[i].isDirectory = S_ISDIR(st.st_mode);
            entries[i].uncompressedSize = entries[i].isDirectory ? 0 : static_cast<uint64_t>(st.st_size);
            entries[i].modTimeEpochSeconds = sourceModifiedSecs[i] > 0
                ? sourceModifiedSecs[i]
                : static_cast<int64_t>(st.st_mtime);

            if (!entries[i].isDirectory) {
                int sfd = open(lPaths[i].c_str(), O_RDONLY);
                openFds[i] = sfd;
                entries[i].readData = [&openFds, &readOffsets, i](uint8_t* dest, size_t length) -> int64_t {
                    int sfd = openFds[i];
                    if (sfd < 0) return -1;
                    ssize_t n = pread(sfd, dest, length, static_cast<off_t>(readOffsets[i]));
                    if (n > 0) readOffsets[i] += static_cast<uint64_t>(n);
                    return static_cast<int64_t>(n);
                };
            }
        }
    }

    uint64_t totalSourceBytes = 0;
    for (const auto& e : entries) {
        if (!e.isDirectory) totalSourceBytes += e.uncompressedSize;
    }

    ArchiveCreateResult res = archiveCreate(
        sink, static_cast<ArchiveFormat>(format), entries, passStr,
        encryptFilenames == JNI_TRUE, makeCreateProgress(opId, totalSourceBytes),
        static_cast<int>(compressionLevel),
        toCompressionMethod(compressionMethod)
    );

    for (int sfd : openFds) {
        if (sfd >= 0) close(sfd);
    }

    if (passphrase && nativePass) env->ReleaseStringUTFChars(passphrase, nativePass);
    logArchiveFailure("create-local-to-fd", res.status, res.errorMessage);
    return (res.status == ArchiveOpenStatus::Ok) ? JNI_TRUE : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}


// ── Split (multi-part) archive creation ─────────────────────────────────
//
// One entry point for every source/destination combination: a negative volume
// id means "plain device path", otherwise the path lives inside that unlocked
// vault. The archive engine only asks for "part N" / "part N is finished"; all
// naming and file handling is here.
//
//   7z : <archive>.7z.001, .002, ...        (archive path already ends in .7z)
//   ZIP: <archive>.z01, .z02, ... and the last part <archive>.zip
//
// The last ZIP part's name is only known once the archive is complete, so each
// part is created under its numbered name and the final one is renamed.

namespace {

std::vector<std::string> readJavaStringArray(JNIEnv* env, jobjectArray arr) {
    const jsize n = env->GetArrayLength(arr);
    std::vector<std::string> out(static_cast<size_t>(n));
    for (jsize i = 0; i < n; ++i) {
        jstring js = static_cast<jstring>(env->GetObjectArrayElement(arr, i));
        const char* c = env->GetStringUTFChars(js, nullptr);
        out[static_cast<size_t>(i)] = c ? c : "";
        if (c) env->ReleaseStringUTFChars(js, c);
        env->DeleteLocalRef(js);
    }
    return out;
}

bool endsWithIgnoreCase(const std::string& s, const char* suffix) {
    const size_t n = std::strlen(suffix);
    if (s.size() < n) return false;
    for (size_t i = 0; i < n; ++i) {
        const char a = s[s.size() - n + i];
        const char b = suffix[i];
        if ((a >= 'A' && a <= 'Z' ? a - 'A' + 'a' : a) != b) return false;
    }
    return true;
}

// Names of the parts of one split archive.
struct SplitNaming {
    bool zip = false;
    std::string base;   // 7z: the archive path; zip: the path without ".zip"

    static SplitNaming forArchive(const std::string& archivePath, bool zip) {
        SplitNaming n;
        n.zip = zip;
        n.base = (zip && endsWithIgnoreCase(archivePath, ".zip"))
                     ? archivePath.substr(0, archivePath.size() - 4)
                     : archivePath;
        return n;
    }
    // Name a part has while it is being written.
    std::string working(uint32_t index) const {
        char suffix[24];
        if (zip) std::snprintf(suffix, sizeof(suffix), ".z%02u", index + 1);
        else std::snprintf(suffix, sizeof(suffix), ".%03u", index + 1);
        return base + suffix;
    }
    // Name once the archive is complete (only differs for the last ZIP part).
    std::string finalName(uint32_t index, bool isLast) const {
        return (zip && isLast) ? base + ".zip" : working(index);
    }
};

// Part target writing to plain files next to each other.
struct LocalPartFiles {
    SplitNaming naming;
    int fd = -1;
    std::string current;
    std::vector<std::string> created;

    bool open(uint32_t index) {
        current = naming.working(index);
        fd = ::open(current.c_str(), O_WRONLY | O_CREAT | O_EXCL, 0644);
        if (fd < 0) {
            __android_log_print(ANDROID_LOG_ERROR, "VaultExplorer_Archive", "cannot create part %s: %s",
                                current.c_str(), std::strerror(errno));
            return false;
        }
        created.push_back(current);
        return true;
    }
    int64_t write(const uint8_t* data, size_t length) {
        size_t done = 0;
        while (done < length) {
            const ssize_t n = ::write(fd, data + done, length - done);
            if (n < 0) {
                if (errno == EINTR) continue;
                return -1;
            }
            done += static_cast<size_t>(n);
        }
        return static_cast<int64_t>(length);
    }
    bool close(uint32_t index, bool isLast) {
        const int rc = ::close(fd);
        fd = -1;
        if (rc != 0) return false;
        const std::string finalPath = naming.finalName(index, isLast);
        if (finalPath == current) return true;
        if (::access(finalPath.c_str(), F_OK) == 0) return false;  // never replace a file
        if (::rename(current.c_str(), finalPath.c_str()) != 0) return false;
        created.back() = finalPath;
        return true;
    }
    void abort() {
        if (fd >= 0) {
            ::close(fd);
            fd = -1;
        }
        for (const auto& path : created) ::unlink(path.c_str());
        created.clear();
    }
};

// Part target writing into an unlocked vault.
struct VaultPartFiles {
    int volId = -1;
    SplitNaming naming;
    std::string current;
    uint64_t offset = 0;
    std::vector<std::string> created;

    bool open(uint32_t index) {
        current = naming.working(index);
        std::unique_lock<std::shared_mutex> lock(volumes[volId].mutex);
        if (!ensureMounted(volId)) return false;
        if (fsGetFileSize(volId, current) > 0) return false;  // never replace a file
        if (created.empty()) ensureParentDirs(volId, current);
        offset = 0;
        created.push_back(current);
        return true;
    }
    int64_t write(const uint8_t* data, size_t length) {
        std::unique_lock<std::shared_mutex> lock(volumes[volId].mutex);
        if (!fsWriteFileChunk(volId, current, offset, data, length)) return -1;
        offset += length;
        return static_cast<int64_t>(length);
    }
    bool close(uint32_t index, bool isLast) {
        const std::string finalPath = naming.finalName(index, isLast);
        if (finalPath == current) return true;
        std::unique_lock<std::shared_mutex> lock(volumes[volId].mutex);
        if (fsGetFileSize(volId, finalPath) > 0) return false;
        if (!fsRenameFile(volId, current, finalPath)) return false;
        created.back() = finalPath;
        return true;
    }
    void abort() {
        std::unique_lock<std::shared_mutex> lock(volumes[volId].mutex);
        for (const auto& path : created) fsDeleteFile(volId, path);
        created.clear();
    }
};

// Reads one source file only while the archive is working on it, so a
// selection with thousands of files never holds thousands of descriptors.
struct LazySource {
    std::string path;
    uint64_t size = 0;
    uint64_t offset = 0;
    int fd = -1;              // device source
    void* stream = nullptr;   // vault source
    bool opened = false;
    bool finished = false;
};

}  // namespace

extern "C" JNIEXPORT jboolean JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_archiveCreateSplitNative(
        JNIEnv* env, jobject,
        jint srcVolId, jobjectArray srcPaths, jobjectArray entryNames, jlongArray modifiedSecs,
        jint destVolId, jstring destArchivePath, jlong partSize, jint format,
        jstring passphrase, jboolean encryptFilenames,
        jint compressionLevel, jint compressionMethod, jint opId) {
    JNI_TRY
    if (!srcPaths || !entryNames || !modifiedSecs || !destArchivePath || partSize <= 0) return JNI_FALSE;
    if (srcVolId >= 0 && !requireActiveSession(srcVolId, "archiveCreateSplit (src)")) {
        throwNotUnlocked(env, srcVolId, "archiveCreateSplit");
        return JNI_FALSE;
    }
    if (destVolId >= 0 && !requireActiveSession(destVolId, "archiveCreateSplit (dest)")) {
        throwNotUnlocked(env, destVolId, "archiveCreateSplit");
        return JNI_FALSE;
    }

    const jsize count = env->GetArrayLength(srcPaths);
    std::vector<int64_t> sourceModifiedSecs;
    if (!readModifiedSecs(env, modifiedSecs, count, sourceModifiedSecs)) return JNI_FALSE;
    const std::vector<std::string> sources = readJavaStringArray(env, srcPaths);
    const std::vector<std::string> inArchivePaths = readJavaStringArray(env, entryNames);

    std::string passStr;
    if (passphrase) {
        const char* p = env->GetStringUTFChars(passphrase, nullptr);
        if (p) {
            passStr = p;
            env->ReleaseStringUTFChars(passphrase, p);
        }
    }
    std::string archivePath;
    {
        const char* d = env->GetStringUTFChars(destArchivePath, nullptr);
        archivePath = d ? d : "";
        if (d) env->ReleaseStringUTFChars(destArchivePath, d);
    }

    const ArchiveFormat fmt = static_cast<ArchiveFormat>(format);
    const SplitNaming naming = SplitNaming::forArchive(archivePath, fmt == ArchiveFormat::Zip);

    // Where the parts go.
    LocalPartFiles localParts;
    VaultPartFiles vaultParts;
    ArchivePartTarget target;
    if (destVolId < 0) {
        localParts.naming = naming;
        target.openPart = [&localParts](uint32_t i) { return localParts.open(i); };
        target.writePart = [&localParts](const uint8_t* d, size_t n) { return localParts.write(d, n); };
        target.closePart = [&localParts](uint32_t i, bool last) { return localParts.close(i, last); };
        target.abort = [&localParts]() { localParts.abort(); };
    } else {
        vaultParts.volId = destVolId;
        vaultParts.naming = naming;
        target.openPart = [&vaultParts](uint32_t i) { return vaultParts.open(i); };
        target.writePart = [&vaultParts](const uint8_t* d, size_t n) { return vaultParts.write(d, n); };
        target.closePart = [&vaultParts](uint32_t i, bool last) { return vaultParts.close(i, last); };
        target.abort = [&vaultParts]() { vaultParts.abort(); };
    }

    // What goes in.
    std::vector<LazySource> lazy(static_cast<size_t>(count));
    std::vector<ArchiveSourceEntry> entries(static_cast<size_t>(count));
    if (srcVolId >= 0) {
        std::unique_lock<std::shared_mutex> fsLock(volumes[srcVolId].mutex);
        if (!ensureMounted(srcVolId)) return JNI_FALSE;
        for (jsize i = 0; i < count; ++i) {
            lazy[i].path = sources[i];
            if (hasDirectoryMarker(inArchivePaths[i])) continue;
            lazy[i].size = fsGetFileSize(srcVolId, sources[i]);
        }
    } else {
        for (jsize i = 0; i < count; ++i) {
            lazy[i].path = sources[i];
            struct stat st;
            if (stat(sources[i].c_str(), &st) == 0 && !S_ISDIR(st.st_mode)) {
                lazy[i].size = static_cast<uint64_t>(st.st_size);
                if (sourceModifiedSecs[i] <= 0) sourceModifiedSecs[i] = static_cast<int64_t>(st.st_mtime);
            }
        }
    }
    for (jsize i = 0; i < count; ++i) {
        entries[i].modTimeEpochSeconds = sourceModifiedSecs[i];
        if (hasDirectoryMarker(inArchivePaths[i])) {
            entries[i].pathInArchive = withoutDirectoryMarker(inArchivePaths[i]);
            entries[i].isDirectory = true;
            continue;
        }
        entries[i].pathInArchive = inArchivePaths[i];
        entries[i].isDirectory = false;
        entries[i].uncompressedSize = lazy[i].size;
        entries[i].readData = [&lazy, srcVolId, i](uint8_t* dest, size_t length) -> int64_t {
            LazySource& s = lazy[i];
            if (s.finished) return 0;
            int64_t n = -1;
            if (srcVolId >= 0) {
                std::unique_lock<std::shared_mutex> lock(volumes[srcVolId].mutex);
                if (!s.opened) {
                    s.stream = fsOpenStream(srcVolId, s.path);
                    s.opened = true;
                }
                if (!s.stream) return -1;
                n = fsReadStream(srcVolId, s.stream, s.offset, dest, length);
                if (n <= 0 || s.offset + static_cast<uint64_t>(n) >= s.size) {
                    fsCloseStream(srcVolId, s.stream);
                    s.stream = nullptr;
                    s.finished = true;
                }
            } else {
                if (!s.opened) {
                    s.fd = ::open(s.path.c_str(), O_RDONLY);
                    s.opened = true;
                }
                if (s.fd < 0) return -1;
                n = ::pread(s.fd, dest, length, static_cast<off_t>(s.offset));
                if (n <= 0 || s.offset + static_cast<uint64_t>(n) >= s.size) {
                    ::close(s.fd);
                    s.fd = -1;
                    s.finished = true;
                }
            }
            if (n > 0) s.offset += static_cast<uint64_t>(n);
            return n;
        };
    }

    uint64_t totalSourceBytes = 0;
    for (const auto& src : lazy) totalSourceBytes += src.size;

    const ArchiveCreateResult res = archiveCreateSplit(
        target, static_cast<uint64_t>(partSize), fmt, entries, passStr,
        encryptFilenames == JNI_TRUE, makeCreateProgress(opId, totalSourceBytes),
        static_cast<int>(compressionLevel), toCompressionMethod(compressionMethod));

    // Anything the archive stopped reading before the end (failure, cancel).
    for (auto& s : lazy) {
        if (s.fd >= 0) ::close(s.fd);
        if (s.stream && srcVolId >= 0) {
            std::unique_lock<std::shared_mutex> lock(volumes[srcVolId].mutex);
            fsCloseStream(srcVolId, s.stream);
        }
    }

    logArchiveFailure("create-split", res.status, res.errorMessage);
    return (res.status == ArchiveOpenStatus::Ok) ? JNI_TRUE : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}

// ── Diagnostics switch ─────────────────────────────────────────────────
// Follows the app's "Debug logging" setting (MainActivity's SET_DEBUG_LOGGING handler calls this next to
// VeLog.enabled). While it is off the archive trace points cost one relaxed atomic load each.
extern "C" JNIEXPORT void JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_archiveTraceSetEnabledNative(JNIEnv*, jobject, jboolean enabled) {
    archiveTraceSetEnabled(enabled == JNI_TRUE);
}