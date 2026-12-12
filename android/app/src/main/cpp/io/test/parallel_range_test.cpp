// Tests for io/parallel_range.h (how the volume read/write path splits crypto work over threads).
//
// The thread count is a parameter of parallelrange::run, so the multi-chunk arithmetic is exercised with 1..64
// simulated threads regardless of how many cores the machine running the test has.
#include "io/parallel_range.h"

#include <cstdio>
#include <mutex>
#include <set>
#include <stdexcept>
#include <thread>

namespace {
int g_problems = 0, g_cases = 0, g_split = 0;

#define PROBLEM(...)                       \
    do {                                   \
        ++g_problems;                      \
        std::printf("PROBLEM: " __VA_ARGS__); \
        std::printf("\n");                 \
    } while (0)

auto asyncEnqueue = [](std::function<void()> task) { return std::async(std::launch::async, std::move(task)); };
}  // namespace

int main() {
    for (unsigned hw : {1u, 2u, 3u, 4u, 8u, 16u, 64u}) {
        for (uint32_t count : {0u, 1u, 2u, 255u, 256u, 511u, 512u, 513u, 1023u, 1024u, 2047u, 2048u, 2049u, 4096u, 10000u, 65537u}) {
            for (uint32_t minPer : {0u, 1u, 7u, 256u, 1024u}) {
                std::vector<int> hits(count, 0);
                std::mutex m;
                uint32_t calls = 0;
                parallelrange::run(count, minPer, hw, asyncEnqueue, [&](uint32_t b, uint32_t e) {
                    std::lock_guard<std::mutex> g(m);
                    ++calls;
                    if (b >= e || e > count) {
                        PROBLEM("empty or out-of-range chunk hw=%u count=%u min=%u [%u,%u)", hw, count, minPer, b, e);
                        return;
                    }
                    for (uint32_t i = b; i < e; ++i) ++hits[i];
                });
                ++g_cases;
                if (calls > 1) ++g_split;
                for (uint32_t i = 0; i < count; ++i)
                    if (hits[i] != 1) {
                        PROBLEM("index %u covered %d times (hw=%u count=%u min=%u)", i, hits[i], hw, count, minPer);
                        break;
                    }
                const uint32_t mp = std::max(1u, minPer);
                if (count == 0 && calls != 0) PROBLEM("work invented for count=0");
                if (count > 0 && count < 2 * mp && calls != 1) PROBLEM("expected a single call hw=%u count=%u min=%u got %u", hw, count, minPer, calls);
                if (count >= 2 * mp && calls > std::min<uint32_t>({hw, 8u, std::max(1u, count / mp)}))
                    PROBLEM("too many chunks hw=%u count=%u min=%u calls=%u", hw, count, minPer, calls);
            }
        }
    }
    // the first chunk's exception must reach the caller (and the other chunks must have been started and joined)
    for (int which : {0, 1}) {
        bool caught = false;
        try {
            parallelrange::run(100000, 100, 8, asyncEnqueue, [&](uint32_t b, uint32_t) {
                if ((which == 0 && b == 0) || (which == 1 && b > 0)) throw std::runtime_error("boom");
            });
        } catch (const std::runtime_error&) { caught = true; }
        if (!caught) PROBLEM("exception from chunk kind %d did not propagate", which);
    }
    std::printf("parallel_range_test: %d cases (%d split into several chunks), %d problems\n", g_cases, g_split, g_problems);
    return g_problems == 0 ? 0 : 1;
}
