#include "media_sink.h"

#include <algorithm>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <random>

#ifdef _WIN32
#ifndef NOMINMAX
#define NOMINMAX
#endif
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#else
#include <fcntl.h>
#include <unistd.h>
#endif

namespace vemedia {

// ───────────────────────────── HostFileSink ─────────────────────────────

struct HostFileSink::Impl {
    std::ofstream out;
    int64_t pos = 0;
    int64_t high = 0;
    bool failed = false;
    bool closed = false;
};

HostFileSink::HostFileSink(const std::string& utf8Path) : impl_(new Impl) {
    impl_->out.open(std::filesystem::path(std::u8string(utf8Path.begin(), utf8Path.end())),
                    std::ios::binary | std::ios::trunc | std::ios::out);
    if (!impl_->out) impl_->failed = true;
}

HostFileSink::~HostFileSink() { close(); }

bool HostFileSink::ok() const { return !impl_->failed || impl_->out.is_open(); }

bool HostFileSink::close() {
    if (impl_->closed) return !impl_->failed;
    impl_->closed = true;
    if (impl_->out.is_open()) {
        impl_->out.flush();
        if (!impl_->out) impl_->failed = true;
        impl_->out.close();
    }
    return !impl_->failed;
}

int64_t HostFileSink::write(const uint8_t* data, size_t len) {
    if (impl_->failed || impl_->closed) return -1;
    impl_->out.write(reinterpret_cast<const char*>(data), static_cast<std::streamsize>(len));
    if (!impl_->out) {
        impl_->failed = true;
        return -1;
    }
    impl_->pos += static_cast<int64_t>(len);
    impl_->high = std::max(impl_->high, impl_->pos);
    return static_cast<int64_t>(len);
}

int64_t HostFileSink::seek(int64_t offset, int whence) {
    if (impl_->failed || impl_->closed) return -1;
    int64_t target;
    switch (whence) {
        case SEEK_SET: target = offset; break;
        case SEEK_CUR: target = impl_->pos + offset; break;
        case SEEK_END: target = impl_->high + offset; break;
        default: return -1;
    }
    if (target < 0) return -1;
    if (target == impl_->pos) return target;
    impl_->out.seekp(static_cast<std::streamoff>(target), std::ios::beg);
    if (!impl_->out) {
        impl_->failed = true;
        return -1;
    }
    impl_->pos = target;
    return target;
}

int64_t HostFileSink::size() const { return impl_->high; }
bool HostFileSink::failed() const { return impl_->failed; }

// ───────────────────────────── SpoolSink ─────────────────────────────

namespace {

// An anonymous temporary file in [dir]: read/write/seek, no name left on disk.
class AnonFile {
public:
    ~AnonFile() { reset(); }

    bool open(const std::string& dir) {
        reset();
        std::mt19937_64 rng{std::random_device{}()};
        for (int attempt = 0; attempt < 16; ++attempt) {
            char name[40];
            std::snprintf(name, sizeof(name), "vx_spool_%016llx", static_cast<unsigned long long>(rng()));
            const std::filesystem::path path = std::filesystem::path(std::u8string(dir.begin(), dir.end())) / name;
#ifdef _WIN32
            h_ = CreateFileW(path.c_str(), GENERIC_READ | GENERIC_WRITE, 0, nullptr, CREATE_NEW,
                             FILE_ATTRIBUTE_TEMPORARY | FILE_FLAG_DELETE_ON_CLOSE, nullptr);
            if (h_ != INVALID_HANDLE_VALUE) return true;
            h_ = INVALID_HANDLE_VALUE;
            if (GetLastError() != ERROR_FILE_EXISTS) return false;
#else
            fd_ = ::open(path.c_str(), O_RDWR | O_CREAT | O_EXCL | O_CLOEXEC, 0600);
            if (fd_ >= 0) {
                ::unlink(path.c_str());  // from here on the file has no name: a crash cannot leave it behind
                return true;
            }
            if (errno != EEXIST) return false;
#endif
        }
        return false;
    }

    bool isOpen() const {
#ifdef _WIN32
        return h_ != INVALID_HANDLE_VALUE;
#else
        return fd_ >= 0;
#endif
    }

    bool writeAt(int64_t offset, const uint8_t* data, size_t len) {
#ifdef _WIN32
        while (len > 0) {
            OVERLAPPED ov{};
            ov.Offset = static_cast<DWORD>(offset & 0xFFFFFFFF);
            ov.OffsetHigh = static_cast<DWORD>(offset >> 32);
            DWORD n = 0;
            if (!WriteFile(h_, data, static_cast<DWORD>(std::min<size_t>(len, 1u << 30)), &n, &ov) || n == 0) return false;
            data += n;
            len -= n;
            offset += n;
        }
        return true;
#else
        while (len > 0) {
            const ssize_t n = ::pwrite(fd_, data, len, static_cast<off_t>(offset));
            if (n <= 0) return false;
            data += n;
            len -= static_cast<size_t>(n);
            offset += n;
        }
        return true;
#endif
    }

    // Reads exactly [len] bytes at [offset] (the caller knows they are there).
    bool readAt(int64_t offset, uint8_t* dst, size_t len) {
#ifdef _WIN32
        while (len > 0) {
            OVERLAPPED ov{};
            ov.Offset = static_cast<DWORD>(offset & 0xFFFFFFFF);
            ov.OffsetHigh = static_cast<DWORD>(offset >> 32);
            DWORD n = 0;
            if (!ReadFile(h_, dst, static_cast<DWORD>(std::min<size_t>(len, 1u << 30)), &n, &ov) || n == 0) return false;
            dst += n;
            len -= n;
            offset += n;
        }
        return true;
#else
        while (len > 0) {
            const ssize_t n = ::pread(fd_, dst, len, static_cast<off_t>(offset));
            if (n <= 0) return false;
            dst += n;
            len -= static_cast<size_t>(n);
            offset += n;
        }
        return true;
#endif
    }

    // Zero-fills the first [size] bytes, so what was written is not left in the freed blocks, then closes.
    void wipeAndClose(int64_t size) {
        if (isOpen()) {
            static const std::vector<uint8_t> zeros(1u << 20, 0);
            for (int64_t at = 0; at < size; at += static_cast<int64_t>(zeros.size())) {
                if (!writeAt(at, zeros.data(), static_cast<size_t>(std::min<int64_t>(zeros.size(), size - at)))) break;
            }
#ifndef _WIN32
            ::fsync(fd_);
#else
            FlushFileBuffers(h_);
#endif
        }
        reset();
    }

private:
    void reset() {
#ifdef _WIN32
        if (h_ != INVALID_HANDLE_VALUE) CloseHandle(h_);
        h_ = INVALID_HANDLE_VALUE;
#else
        if (fd_ >= 0) ::close(fd_);
        fd_ = -1;
#endif
    }
#ifdef _WIN32
    HANDLE h_ = INVALID_HANDLE_VALUE;
#else
    int fd_ = -1;
#endif
};

}  // namespace

struct SpoolSink::Impl {
    std::string tempDir;
    size_t memoryCap = 0;
    std::vector<uint8_t> mem;  // the whole output while it is small
    AnonFile file;             // the whole output once it is not
    bool onDisk = false;
    int64_t pos = 0;
    int64_t high = 0;
    bool failed = false;
};

SpoolSink::SpoolSink(std::string tempDir, size_t memoryCap) : impl_(new Impl) {
    impl_->tempDir = std::move(tempDir);
    impl_->memoryCap = memoryCap;
}

SpoolSink::~SpoolSink() {
    if (impl_->onDisk) impl_->file.wipeAndClose(impl_->high);
    // The memory copy is plain heap: cleared so a finished clip does not linger in a freed block.
    if (!impl_->mem.empty()) std::memset(impl_->mem.data(), 0, impl_->mem.size());
}

bool SpoolSink::spilled() const { return impl_->onDisk; }
int64_t SpoolSink::size() const { return impl_->high; }
bool SpoolSink::failed() const { return impl_->failed; }

bool SpoolSink::spillToFile() {
    if (impl_->tempDir.empty() || !impl_->file.open(impl_->tempDir)) return false;
    if (!impl_->mem.empty() && !impl_->file.writeAt(0, impl_->mem.data(), impl_->mem.size())) return false;
    if (!impl_->mem.empty()) std::memset(impl_->mem.data(), 0, impl_->mem.size());
    std::vector<uint8_t>().swap(impl_->mem);
    impl_->onDisk = true;
    return true;
}

int64_t SpoolSink::write(const uint8_t* data, size_t len) {
    if (impl_->failed) return -1;
    if (len == 0) return 0;
    const int64_t end = impl_->pos + static_cast<int64_t>(len);
    if (!impl_->onDisk && static_cast<uint64_t>(end) > impl_->memoryCap) {
        if (!spillToFile()) {
            impl_->failed = true;
            return -1;
        }
    }
    if (impl_->onDisk) {
        // A seek past the end then a write would leave a hole; a file reads holes back as zeros, like memory does.
        if (!impl_->file.writeAt(impl_->pos, data, len)) {
            impl_->failed = true;
            return -1;
        }
    } else {
        if (static_cast<size_t>(end) > impl_->mem.size()) {
            try {
                impl_->mem.resize(static_cast<size_t>(end));  // zero-fills a gap left by a seek past the end
            } catch (...) {
                impl_->failed = true;
                return -1;
            }
        }
        std::memcpy(impl_->mem.data() + impl_->pos, data, len);
    }
    impl_->pos = end;
    impl_->high = std::max(impl_->high, end);
    return static_cast<int64_t>(len);
}

int64_t SpoolSink::seek(int64_t offset, int whence) {
    if (impl_->failed) return -1;
    int64_t target;
    switch (whence) {
        case SEEK_SET: target = offset; break;
        case SEEK_CUR: target = impl_->pos + offset; break;
        case SEEK_END: target = impl_->high + offset; break;
        default: return -1;
    }
    if (target < 0) return -1;
    impl_->pos = target;
    return target;
}

bool SpoolSink::drain(size_t chunk, const std::function<bool(int64_t, const uint8_t*, size_t)>& fn) {
    if (impl_->failed || chunk == 0) return false;
    if (!impl_->onDisk) {
        for (int64_t at = 0; at < impl_->high; at += static_cast<int64_t>(chunk)) {
            const size_t n = static_cast<size_t>(std::min<int64_t>(static_cast<int64_t>(chunk), impl_->high - at));
            if (!fn(at, impl_->mem.data() + at, n)) return false;
        }
        return true;
    }
    std::vector<uint8_t> buf(static_cast<size_t>(std::min<int64_t>(static_cast<int64_t>(chunk), std::max<int64_t>(impl_->high, 1))));
    for (int64_t at = 0; at < impl_->high; at += static_cast<int64_t>(buf.size())) {
        const size_t n = static_cast<size_t>(std::min<int64_t>(static_cast<int64_t>(buf.size()), impl_->high - at));
        if (!impl_->file.readAt(at, buf.data(), n) || !fn(at, buf.data(), n)) {
            std::memset(buf.data(), 0, buf.size());
            return false;
        }
    }
    std::memset(buf.data(), 0, buf.size());
    return true;
}

}  // namespace vemedia
