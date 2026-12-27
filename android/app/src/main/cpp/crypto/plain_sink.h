#pragma once
#include <cstddef>
#include <cstdint>
#include <cstring>

namespace veplain {

// Where a decrypt puts its plaintext. Every format produces it front to back, so appending is all it needs.
class PlainSink {
public:
    virtual ~PlainSink() = default;
    virtual bool write(const uint8_t* p, size_t n) = 0;
};

// A fixed block of memory owned by the caller, who must wipe it. Never grows, so no stray copy of the plaintext is
// left behind by a reallocation. A write that does not fit is refused and remembered in overflowed().
class BufferSink : public PlainSink {
public:
    BufferSink(uint8_t* data, size_t capacity) : data_(data), capacity_(capacity) {}

    bool write(const uint8_t* p, size_t n) override {
        if (n > capacity_ - size_) {
            overflowed_ = true;
            return false;
        }
        if (n > 0) std::memcpy(data_ + size_, p, n);
        size_ += n;
        return true;
    }

    size_t size() const { return size_; }
    bool overflowed() const { return overflowed_; }

private:
    uint8_t* data_;
    size_t capacity_;
    size_t size_ = 0;
    bool overflowed_ = false;
};

}  // namespace veplain
