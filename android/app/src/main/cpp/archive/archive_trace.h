#pragma once
// Opt-in timing and counters for the archive code paths (listing, extracting, split-set discovery, the 7zAES key
// derivation and the vault bulk extractor). Meant for measuring on a real device: switch "Debug logging" on in the
// app's Settings and read logcat with
//
//     adb logcat -s VE_PERF flutter
//
// Everything is behind one atomic flag. While it is off (the default) a trace point costs a relaxed atomic load
// and nothing else: no clock reads, no string work, no allocation. It follows the same switch as the Kotlin
// PerfLog and the Dart PerfTrace, so one toggle turns on all three layers: MainActivity's SET_DEBUG_LOGGING
// handler calls NativeEngine.archiveTraceSetEnabledNative (jni/archive_bridge.cpp), which calls
// archiveTraceSetEnabled() in archive_engine.h.
//
// Lines go out through platform/engine_log.h like the rest of the portable engine: logcat tag `VE_PERF` on
// Android, the host's log sink elsewhere. Each line starts with `[archive-native]` so it can be told from the
// Kotlin (`[native]`) and Dart rows that share the tag prefix.
//
// Log lines never carry a path, a file name or a passphrase: only counts, sizes, durations and format names.
#include <atomic>
#include <chrono>
#include <cstdint>
#include <cstdlib>

#include "../platform/engine_log.h"

namespace archive_trace {

inline std::atomic<bool>& flag() {
    // VE_ARCHIVE_TRACE=1 in the environment turns it on from the start, for host tests and the desktop engine
    // where there is no settings screen to flip it. The Android app drives it through archiveTraceSetEnabled().
    static std::atomic<bool> on{[] {
        const char* env = std::getenv("VE_ARCHIVE_TRACE");
        return env != nullptr && *env != '\0' && *env != '0';
    }()};
    return on;
}

inline bool enabled() { return flag().load(std::memory_order_relaxed); }

inline int64_t nowUs() {
    return std::chrono::duration_cast<std::chrono::microseconds>(
               std::chrono::steady_clock::now().time_since_epoch())
        .count();
}

// Milliseconds with one decimal, for log lines.
inline double ms(int64_t us) { return static_cast<double>(us) / 1000.0; }

// A stopwatch that does nothing when constructed with `on == false`, so a caller decides once per operation
// (`const bool trace = archive_trace::enabled();`) and every later call agrees with it even if the setting is
// flipped midway.
class Timer {
public:
    explicit Timer(bool on) : on_(on), start_(on ? nowUs() : 0) {}
    int64_t us() const { return on_ ? nowUs() - start_ : 0; }
    void restart() {
        if (on_) start_ = nowUs();
    }

private:
    bool on_;
    int64_t start_;
};

// Adds the time between construction and destruction to `total`.
class Accum {
public:
    Accum(bool on, int64_t& total) : on_(on), total_(total), start_(on ? nowUs() : 0) {}
    ~Accum() {
        if (on_) total_ += nowUs() - start_;
    }
    Accum(const Accum&) = delete;
    Accum& operator=(const Accum&) = delete;

private:
    bool on_;
    int64_t& total_;
    int64_t start_;
};

// What libarchive asked of the byte source during one operation. Filled in by the engine's read / skip / seek
// callbacks, so it also covers a split set (the joined source) and a vault (decrypt + lock cost is inside `readUs`).
struct IoStats {
    uint64_t reads = 0;        // source->read() calls
    uint64_t readBytes = 0;
    int64_t readUs = 0;        // time spent inside source->read()
    int64_t maxReadUs = 0;
    uint64_t smallReads = 0;   // reads of 8 KiB or less: the size libarchive uses right after a seek
    uint64_t skips = 0;        // skip callbacks (libarchive jumping over entry data)
    uint64_t skipBytes = 0;
    uint64_t seeks = 0;        // seek callbacks (random access, e.g. to a ZIP's local headers)
};

}  // namespace archive_trace

// One line, only while tracing is on. The arguments are evaluated only then.
#define ARCHIVE_TRACE(...)                                                  \
    do {                                                                    \
        if (::archive_trace::enabled()) ENGINE_LOG_INFO("VE_PERF", "[archive-native] " __VA_ARGS__); \
    } while (0)
