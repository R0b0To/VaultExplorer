// Where a finished cut is written. Platform-neutral C++17, no FFmpeg in this header: the muxers (media_cut.cpp)
// reach a sink through an AVIO context built in media_io.cpp.
//
// Two sinks, because the two places an output can go have different rules:
//   HostFileSink  a file on the host (Local Storage). The muxer writes straight to the destination, seeking back where
//                 its container format wants to (MP4 sizes, WAV header): nothing is staged anywhere.
//   SpoolSink     a vault. A vault cannot be written at random (a folder vault takes chunks in order from offset 0),
//                 but MP4 / WAV / MP3 / Matroska need to seek back, so the muxer writes to a spool and the finished
//                 file is then streamed into the vault in order (drain()). The spool is memory up to a cap (an audio
//                 clip, a short video clip: nothing ever touches the disk); only a bigger output spills into an
//                 ANONYMOUS temporary file in the hardened staging directory the caller passes in -- unlinked at
//                 creation on POSIX, delete-on-close on Windows, so a crash leaves no name behind -- and the file's
//                 bytes are zero-filled before it is closed. The same rule as the archive engine's 7z / ISO spool.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <memory>
#include <string>
#include <vector>

namespace vemedia {

class OutputSink {
public:
    virtual ~OutputSink() = default;
    // Writes at the current position. Returns the bytes written (all of them), or -1 on failure (disk full ...).
    virtual int64_t write(const uint8_t* data, size_t len) = 0;
    // fseek-style: whence is SEEK_SET / SEEK_CUR / SEEK_END. Returns the new position, or -1.
    virtual int64_t seek(int64_t offset, int whence) = 0;
    // Bytes in the output so far (the high-water mark of everything written).
    virtual int64_t size() const = 0;
    // True once any write or seek failed: the output must be thrown away.
    virtual bool failed() const = 0;
};

// A file on the host: created (or truncated) at [utf8Path]. Nothing is written until the first write().
class HostFileSink final : public OutputSink {
public:
    explicit HostFileSink(const std::string& utf8Path);
    ~HostFileSink() override;
    bool ok() const;     // the file could be opened
    bool close();        // flushes and closes; false if that failed. Safe to call twice.
    int64_t write(const uint8_t* data, size_t len) override;
    int64_t seek(int64_t offset, int whence) override;
    int64_t size() const override;
    bool failed() const override;

private:
    struct Impl;
    std::unique_ptr<Impl> impl_;
};

class SpoolSink final : public OutputSink {
public:
    // [tempDir]: where an output bigger than [memoryCap] may spill to ("" = never spill: such an output fails with
    // failed() set, which the caller reports as "too large to hold").
    SpoolSink(std::string tempDir, size_t memoryCap);
    ~SpoolSink() override;  // wipes the spill file, if any
    int64_t write(const uint8_t* data, size_t len) override;
    int64_t seek(int64_t offset, int whence) override;
    int64_t size() const override;
    bool failed() const override;
    bool spilled() const;

    // Hands the finished output to [fn] in order, in pieces of at most [chunk] bytes: fn(offset, data, len) returns
    // false to stop (drain() then returns false). The spool is left as it was.
    bool drain(size_t chunk, const std::function<bool(int64_t, const uint8_t*, size_t)>& fn);

private:
    bool spillToFile();

    struct Impl;
    std::unique_ptr<Impl> impl_;
};

}  // namespace vemedia
