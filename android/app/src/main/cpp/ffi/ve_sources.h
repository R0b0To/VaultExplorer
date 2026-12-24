// Byte sources over what the engine can read, shared by every ABI that decodes a file in place (pictures, video
// thumbnails, QR codes, media editing): a file inside an unlocked slot (read straight through the engine, decrypted
// on demand, never staged on disk) and a file on the host. Header-only: each translation unit gets its own inline
// copy, and nothing here has state of its own.
#pragma once

#include <algorithm>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <string>

#include "../imaging/thumb.h"
#include "ve_engine.h"

namespace vesrc {

inline constexpr size_t kVaultReadStep = 1u << 20;  // one ve_read_stream call never asks for more than this

// A file inside an unlocked slot. The size is asked once up front, so a read never runs past the end (where the
// block-volume and folder-vault streams do not agree on what "end" returns).
class VaultSource final : public veimg::ByteSource {
public:
    VaultSource(int32_t vol, int64_t handle, int64_t size) : vol_(vol), handle_(handle), size_(size) {}

    int64_t size() override { return size_; }

    int64_t readAt(int64_t offset, uint8_t* dst, size_t len) override {
        if (offset < 0) return -1;
        if (offset >= size_) return 0;
        len = std::min<size_t>(len, static_cast<size_t>(size_ - offset));
        size_t done = 0;
        while (done < len) {
            const int32_t step = static_cast<int32_t>(std::min(len - done, kVaultReadStep));
            const int32_t n = ve_read_stream(vol_, handle_, offset + static_cast<int64_t>(done), dst + done, step);
            if (n < 0) return done ? static_cast<int64_t>(done) : -1;  // the error shows on the next read
            if (n == 0) break;
            done += static_cast<size_t>(n);
        }
        return static_cast<int64_t>(done);
    }

private:
    int32_t vol_;
    int64_t handle_;
    int64_t size_;
};

// A file on the host.
class HostSource final : public veimg::ByteSource {
public:
    explicit HostSource(const std::string& utf8Path)
        : in_(std::filesystem::path(std::u8string(utf8Path.begin(), utf8Path.end())), std::ios::binary) {
        if (in_) {
            in_.seekg(0, std::ios::end);
            const std::streamoff end = in_.tellg();
            size_ = end < 0 ? -1 : static_cast<int64_t>(end);
            in_.seekg(0, std::ios::beg);
        }
    }

    bool ok() const { return static_cast<bool>(in_) && size_ >= 0; }
    int64_t size() override { return size_; }

    int64_t readAt(int64_t offset, uint8_t* dst, size_t len) override {
        if (offset < 0) return -1;
        if (offset >= size_) return 0;
        in_.clear();
        in_.seekg(static_cast<std::streamoff>(offset), std::ios::beg);
        in_.read(reinterpret_cast<char*>(dst), static_cast<std::streamsize>(len));
        const std::streamsize got = in_.gcount();
        if (got <= 0 && in_.bad()) return -1;
        return static_cast<int64_t>(std::max<std::streamsize>(got, 0));
    }

private:
    std::ifstream in_;
    int64_t size_ = -1;
};

// Opens `path` in slot `vol_id` and calls fn(source) on it. The stream is closed afterwards.
template <class Fn>
inline int32_t withVaultSource(int32_t vol_id, const char* path, int64_t maxSourceBytes, Fn&& fn) {
    const int64_t size = ve_get_file_size(vol_id, path);
    if (size < -1) return static_cast<int32_t>(-size);  // a session error (not unlocked, invalid argument, ...)
    if (size <= 0) return VE_ERR_FAILED;                // missing, a folder, or empty
    if (maxSourceBytes > 0 && size > maxSourceBytes) return VE_ERR_TOO_LARGE;
    const int64_t handle = ve_open_stream(vol_id, path);
    if (handle == 0) return VE_ERR_FAILED;
    struct Closer {
        int32_t vol;
        int64_t handle;
        ~Closer() { ve_close_stream(vol, handle); }
    } closer{vol_id, handle};
    VaultSource src(vol_id, handle, size);
    return fn(src);
}

}  // namespace vesrc
