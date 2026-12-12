// Splits a range of work units over a thread pool in contiguous chunks.
//
// Kept separate from virtual_block_device.cpp (and parameterised on the pool and the thread count) so that the
// chunking arithmetic can be unit-tested without the engine: see io/test/parallel_range_test.cpp.
#pragma once

#include <algorithm>
#include <cstdint>
#include <future>
#include <vector>

namespace parallelrange {

// Runs rangeFn(begin, end) over [0, count), split into at most min(hwThreads, 8, count / minPerChunk) contiguous
// chunks, each handed to `enqueue` (a callable taking a void() task and returning a std::future<void>). Runs on the
// calling thread when count < 2 * minPerChunk or only one chunk results. Every index is covered exactly once; the
// first exception thrown by a chunk propagates to the caller after all chunks were started.
//
// A single big range per chunk is what the bulk crypto engine wants (it keeps 8-16 blocks in flight and amortises
// per-call set-up); `minPerChunk` is the smallest range worth waking a pool thread for.
//
// min/max are written (std::min)(...) on purpose: some of the platform headers this is included after (e2fsprogs'
// ext2fs.h, ntfs-3g) define min/max as function-like macros, which would otherwise swallow the calls.
template <typename Enqueue, typename RangeFn>
void run(uint32_t count, uint32_t minPerChunk, unsigned hwThreads, Enqueue&& enqueue, RangeFn&& rangeFn) {
    constexpr uint32_t kMaxChunks = 8;
    minPerChunk = (std::max)(1u, minPerChunk);
    if (count < 2 * minPerChunk) {
        if (count > 0) rangeFn(0u, count);
        return;
    }
    const uint32_t numChunks = (std::min)({(std::max)(1u, hwThreads), kMaxChunks, count / minPerChunk});
    if (numChunks <= 1) {
        rangeFn(0u, count);
        return;
    }
    const uint32_t chunkSize = (count + numChunks - 1) / numChunks;
    std::vector<std::future<void>> futures;
    futures.reserve(numChunks);
    for (uint32_t start = 0; start < count; start += chunkSize) {
        const uint32_t end = (std::min)(count, start + chunkSize);
        futures.push_back(enqueue([&rangeFn, start, end]() { rangeFn(start, end); }));
    }
    for (auto& f : futures) f.get();
}

}  // namespace parallelrange
