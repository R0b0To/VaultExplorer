// See ve_mount_registry.h.

#include "ve_mount_registry.h"

#include <algorithm>
#include <cstdlib>
#include <cstring>
#include <map>
#include <mutex>
#include <vector>

#include "ve_engine.h"
#include "ve_mount_internal.h"

extern "C" void ve_log_dispatch(int prio, const char* tag, const char* message);

namespace vemount {
namespace {

std::mutex gMu;
std::map<int64_t, std::shared_ptr<MountBase>> gMounts;
std::atomic<int64_t> gNextId{1};

std::mutex gCbMu;
void (*gCallback)(int64_t, int32_t) = nullptr;

std::mutex gErrMu;
std::string gLastError;

std::shared_ptr<MountBase> findMount(int64_t id) {
    std::lock_guard<std::mutex> g(gMu);
    auto it = gMounts.find(id);
    return it == gMounts.end() ? nullptr : it->second;
}

}  // namespace

int64_t nextMountId() { return gNextId.fetch_add(1); }

void addMount(const std::shared_ptr<MountBase>& m) {
    std::lock_guard<std::mutex> g(gMu);
    gMounts[m->id] = m;
}

void removeMount(int64_t id) {
    std::lock_guard<std::mutex> g(gMu);
    gMounts.erase(id);
}

bool mountExists(const std::string& mountPoint, std::optional<int32_t> vol) {
    std::lock_guard<std::mutex> g(gMu);
    for (auto& kv : gMounts) {
        if (kv.second->mountPoint == mountPoint && (!vol || kv.second->vol == *vol)) return true;
    }
    return false;
}

void fireMountCallback(int64_t id, int32_t event) {
    void (*cb)(int64_t, int32_t) = nullptr;
    {
        std::lock_guard<std::mutex> g(gCbMu);
        cb = gCallback;
    }
    if (cb) cb(id, event);
}

void copyOut(const std::string& s, char* buf, size_t cap) {
    if (!buf || cap == 0) return;
    const size_t n = std::min(s.size(), cap - 1);
    std::memcpy(buf, s.data(), n);
    buf[n] = '\0';
}

std::string sanitizeVolumeName(const char* name, size_t maxLen) {
    std::string out = name && *name ? name : "VaultExplorer";
    for (char& c : out) {
        const bool ok = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == ' ' ||
                        c == '_' || c == '-' || c == '.';
        if (!ok) c = '_';
    }
    if (out.size() > maxLen) out.resize(maxLen);
    return out;
}

}  // namespace vemount

// ── last error ───────────────────────────────────────────────────────────────────────────────────────

void ve_mount_set_error(const std::string& message) {
    std::lock_guard<std::mutex> g(vemount::gErrMu);
    vemount::gLastError = message;
    ve_log_dispatch(5, "VaultExplorer_mount", message.c_str());
}

extern "C" VE_API int32_t ve_mount_last_error(char* buf, size_t cap) {
    std::lock_guard<std::mutex> g(vemount::gErrMu);
    vemount::copyOut(vemount::gLastError, buf, cap);
    return static_cast<int32_t>(vemount::gLastError.size());
}

// ── the part of the public C ABI that only needs the table ────────────────────────────────────────────

extern "C" VE_API int32_t ve_unmount(int64_t id, int32_t force) {
    auto m = vemount::findMount(id);
    if (!m) return VE_OK;  // already gone
    return vemount::unmountBackend(m, force != 0);
}

extern "C" VE_API int32_t ve_list_mounts(ve_buffer* out) {
    if (!out) return VE_ERR_INVALID_ARG;
    out->data = nullptr;
    out->len = 0;
    std::vector<std::string> rows;
    {
        std::lock_guard<std::mutex> g(vemount::gMu);
        for (auto& kv : vemount::gMounts) {
            const auto& m = kv.second;
            rows.push_back(std::to_string(m->id) + "|" + std::to_string(m->vol) + "|" +
                           (m->loopEnded.load() ? "ended" : "active") + "|" + m->mountPoint);
        }
    }
    std::vector<uint8_t> packed;
    auto putU32 = [&](uint32_t v) {
        for (int i = 0; i < 4; ++i) packed.push_back(static_cast<uint8_t>(v >> (8 * i)));
    };
    putU32(static_cast<uint32_t>(rows.size()));
    for (auto& r : rows) {
        putU32(static_cast<uint32_t>(r.size()));
        packed.insert(packed.end(), r.begin(), r.end());
    }
    out->data = static_cast<uint8_t*>(std::malloc(packed.size()));
    if (!out->data) return VE_ERR_FAILED;
    std::memcpy(out->data, packed.data(), packed.size());
    out->len = packed.size();
    return VE_OK;
}

extern "C" VE_API void ve_set_mount_callback(void (*cb)(int64_t, int32_t)) {
    std::lock_guard<std::mutex> g(vemount::gCbMu);
    vemount::gCallback = cb;
}

void ve_internal_unmount_volume(int32_t vol) {
    std::vector<std::shared_ptr<vemount::MountBase>> mine;
    {
        std::lock_guard<std::mutex> g(vemount::gMu);
        for (auto& kv : vemount::gMounts) {
            if (kv.second->vol == vol) mine.push_back(kv.second);
        }
    }
    for (auto& m : mine) {
        // Locking is an explicit, security-relevant action: try the polite way, then do not let open files
        // keep the keys alive.
        if (vemount::unmountBackend(m, false) == VE_ERR_BUSY) vemount::unmountBackend(m, true);
    }
}
