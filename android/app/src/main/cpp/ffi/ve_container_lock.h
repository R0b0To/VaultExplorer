// One writer per container file, across processes (desktop only).
//
// The app and the command-line tool (packages/ve_cli) are separate processes with separate engines. Two of them
// mounting one container read-write would each cache the file system and silently corrupt it, so ve_unlock takes an
// advisory lock on the container: exclusive for a read-write mount, shared for a read-only one.
//
//   * POSIX: flock(). It belongs to the open file description, so a dup() of the engine's descriptor keeps it held,
//     and closing other descriptors of the same file (probing, header reads) does not drop it.
//   * Windows: LockFileEx() on one byte far past any real file size, so ordinary reads and writes are unaffected
//     (ve_win_lock_fd in ffi/ve_win_platform.cpp).
//
// Folder vaults use the same class on a lock file in the local state directory (ffi/ve_foldervault.cpp).
//
// The lock is per process as far as this class is concerned: a file this process already holds (the app re-unlocking
// an open vault into its slot) is never refused. A file system that cannot lock at all (some network and FUSE
// mounts) is allowed through, as before this lock existed.
#pragma once

#include <mutex>
#include <vector>

#include "platform/file_identity.h"

#if defined(_WIN32)
#  include <io.h>
// 1 locked, 0 another process holds a conflicting lock, -1 this file cannot be locked.
extern "C" int ve_win_lock_fd(int fd, int exclusive);
#else
#  include <cerrno>
#  include <sys/file.h>
#  include <unistd.h>
#endif

namespace velock {

class ContainerLocks {
public:
    explicit ContainerLocks(int slots) : held_(static_cast<size_t>(slots)) {}

    // Claims the file behind [fd] before it is unlocked. Returns false when another process holds it. On true,
    // [*claim] keeps the lock (or is -1 when the file cannot be locked); hand it to adopt() or drop().
    bool claim(int fd, bool exclusive, int* claim) {
        std::lock_guard<std::mutex> guard(mutex_);
        *claim = -1;
        for (Held& h : held_) {
            if (h.fd < 0 || !engineDescriptorsShareFile(h.fd, fd)) continue;
            // Already ours. Upgrade a shared lock if this mount wants to write.
            if (exclusive && !h.exclusive) {
                if (tryLock(h.fd, true) == 0) {
                    tryLock(h.fd, false);  // the failed upgrade may have dropped the shared lock
                    return false;
                }
                h.exclusive = true;
            }
            *claim = duplicate(h.fd);
            return true;
        }
        const int got = tryLock(fd, exclusive);
        if (got == 0) return false;
        if (got == 1) *claim = duplicate(fd);
        return true;
    }

    // The unlock succeeded: the slot now owns [claim], replacing whatever it held.
    void adopt(int slot, int claim, bool exclusive) {
        std::lock_guard<std::mutex> guard(mutex_);
        Held& h = held_[static_cast<size_t>(slot)];
        closeFd(h.fd);
        h.fd = claim;
        h.exclusive = exclusive;
    }

    // The unlock failed.
    void drop(int claim) { closeFd(claim); }

    // The slot was locked.
    void release(int slot) {
        std::lock_guard<std::mutex> guard(mutex_);
        Held& h = held_[static_cast<size_t>(slot)];
        closeFd(h.fd);
        h.fd = -1;
        h.exclusive = false;
    }

private:
    struct Held {
        int fd = -1;
        bool exclusive = false;
    };

    static int tryLock(int fd, bool exclusive) {
#if defined(_WIN32)
        return ve_win_lock_fd(fd, exclusive ? 1 : 0);
#else
        if (flock(fd, (exclusive ? LOCK_EX : LOCK_SH) | LOCK_NB) == 0) return 1;
        return errno == EWOULDBLOCK ? 0 : -1;
#endif
    }

    static int duplicate(int fd) {
#if defined(_WIN32)
        return _dup(fd);
#else
        return fcntl(fd, F_DUPFD_CLOEXEC, 0);
#endif
    }

    static void closeFd(int fd) {
        if (fd < 0) return;
#if defined(_WIN32)
        _close(fd);
#else
        close(fd);
#endif
    }

    std::mutex mutex_;
    std::vector<Held> held_;
};

}  // namespace velock
