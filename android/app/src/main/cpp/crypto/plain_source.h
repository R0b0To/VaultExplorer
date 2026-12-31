#pragma once
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <sys/stat.h>
#include <unistd.h>

namespace veplain {

// Where an encrypt reads its plaintext: a file, or memory for text that was typed and must never become a file.
class PlainSource {
public:
    virtual ~PlainSource() = default;
    virtual uint64_t size() const = 0;
    // Exactly [n] bytes starting at [offset], or false.
    virtual bool readAt(uint64_t offset, uint8_t* p, size_t n) = 0;
};

// A file read with pread, so its offset is untouched. The size is taken once, when the source is made.
class FdSource : public PlainSource {
public:
    explicit FdSource(int fd) : fd_(fd) {
        struct stat st{};
        ok_ = fd >= 0 && fstat(fd, &st) == 0 && st.st_size >= 0;
        if (ok_) size_ = static_cast<uint64_t>(st.st_size);
    }

    bool ok() const { return ok_; }
    uint64_t size() const override { return size_; }

    bool readAt(uint64_t offset, uint8_t* p, size_t n) override {
        while (n > 0) {
            const ssize_t r = pread(fd_, p, n, static_cast<off_t>(offset));
            if (r <= 0) return false;
            p += r;
            n -= static_cast<size_t>(r);
            offset += static_cast<uint64_t>(r);
        }
        return true;
    }

private:
    int fd_;
    bool ok_ = false;
    uint64_t size_ = 0;
};

// Memory owned by the caller, who keeps it alive during the call and wipes it afterwards.
class BufferSource : public PlainSource {
public:
    BufferSource(const uint8_t* data, size_t size) : data_(data), size_(size) {}

    uint64_t size() const override { return size_; }

    bool readAt(uint64_t offset, uint8_t* p, size_t n) override {
        if (offset > size_ || n > size_ - offset) return false;
        if (n > 0) std::memcpy(p, data_ + offset, n);
        return true;
    }

private:
    const uint8_t* data_;
    size_t size_;
};

}  // namespace veplain
