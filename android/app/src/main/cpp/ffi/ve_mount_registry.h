// Bookkeeping shared by the Linux (FUSE) and Windows (WinFsp) mount glue: the table of live mounts, the
// "mount ended" callback and the last-error slot. The parts of the public C ABI that only touch that table
// (ve_unmount, ve_list_mounts, ve_set_mount_callback, ve_mount_last_error) and ve_internal_unmount_volume live
// in ve_mount_registry.cpp, so they exist exactly once. A platform file supplies only what differs: how a mount
// is started (ve_mount) and how one is torn down (unmountBackend).
#pragma once

#include <atomic>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <thread>

#include "ve_mount_fs.h"

namespace vemount {

// What every mount has, whatever the backend. A backend derives from it and adds its own handles
// (the fuse object, uid/gid, ...). The libfuse/WinFsp callbacks receive the derived object as private_data.
struct MountBase {
    int64_t id = 0;
    int32_t vol = -1;
    std::string mountPoint;  // as handed to the backend: a directory path, or "X:" on Windows
    std::unique_ptr<MountFs> fs;
    std::thread loop;
    std::atomic<bool> unmountRequested{false};
    std::atomic<bool> loopEnded{false};
    std::atomic<bool> probeSeen{false};
    std::atomic<bool> reaped{false};
};

// ── the table (thread-safe) ────────────────────────────────────────────────────────────────────────
int64_t nextMountId();
// Mounts enter the table once they are really mounted and leave it when torn down (the backend removes
// its own mount at the end of unmountBackend).
void addMount(const std::shared_ptr<MountBase>& m);
void removeMount(int64_t id);
// True if a mount already uses `mountPoint` -- narrowed to the given volume when `vol` is set.
bool mountExists(const std::string& mountPoint, std::optional<int32_t> vol = std::nullopt);

// Reports an event for mount `id` to the callback registered with ve_set_mount_callback (1 = ended on its own).
void fireMountCallback(int64_t id, int32_t event);

// ── shared helpers ─────────────────────────────────────────────────────────────────────────────────
// Copies `s` into a caller buffer as a NUL-terminated string, truncating to fit. No-op for a null/empty buffer.
void copyOut(const std::string& s, char* buf, size_t cap);
// A volume name that is safe to put into a mount-option string: letters, digits, space and _-. only,
// at most `maxLen` characters, "VaultExplorer" if empty.
std::string sanitizeVolumeName(const char* name, size_t maxLen);

// ── supplied by the platform glue (ve_mount_fuse.cpp / ve_mount_winfsp.cpp) ───────────────────────────
// Tears one mount down and removes it from the table. force=false refuses (VE_ERR_BUSY) while files are open.
int32_t unmountBackend(const std::shared_ptr<MountBase>& m, bool force);

}  // namespace vemount
