// ve_tree_scan: "every file with one of these extensions under this folder", in one call (ABI 22).
//
// The desktop's counterpart of Android's MediaStore query (`queryCategoryIndex`): the category and gallery views of
// Local Storage ask for everything of a kind under a root. treescan/tree_scan.cpp does the walk (a few threads, the
// size and date read with the directory where the OS allows, nothing allocated per entry beyond the answer);
// this file is only the C boundary: split the option lists, poll the engine's cancel flag, and print the answer in
// the directory-entry wire format the Dart side already reads (`F|<size>|<mtime>|<path>`).
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <new>
#include <string>
#include <vector>

#include "../platform/engine_hooks.h"
#include "../treescan/tree_scan.h"
#include "ve_engine.h"

namespace {

// Newline-separated list -> items; null and "" are no items. A name with a newline in it cannot be listed (the
// scanner leaves such names out on the way back, too).
std::vector<std::string> splitList(const char* text) {
    std::vector<std::string> items;
    if (!text) return items;
    const char* start = text;
    for (const char* p = text;; ++p) {
        if (*p == '\n' || *p == '\0') {
            if (p > start) items.emplace_back(start, static_cast<size_t>(p - start));
            if (*p == '\0') break;
            start = p + 1;
        }
    }
    return items;
}

constexpr uint32_t kDefaultMaxResults = 50001;
constexpr uint32_t kHardMaxResults = 5000000;
constexpr uint32_t kHardMaxFolders = 5000000;

}  // namespace

extern "C" VE_API int32_t ve_tree_scan(const char* root_utf8, const char* extensions, const char* pruned_names,
                                       const char* skipped_paths, uint32_t flags, uint32_t max_results,
                                       uint32_t max_folders, uint32_t threads, int32_t op_id, ve_buffer* entries_out,
                                       int64_t* stats_out) {
    if (!entries_out) return VE_ERR_INVALID_ARG;
    entries_out->data = nullptr;
    entries_out->len = 0;
    if (stats_out) {
        for (int i = 0; i < 4; ++i) stats_out[i] = 0;
    }
    if (!root_utf8 || !*root_utf8) return VE_ERR_INVALID_ARG;

    try {
        vets::Options opt;
        opt.extensions = splitList(extensions);
        for (std::string& e : opt.extensions) {
            for (char& c : e) c = (c >= 'A' && c <= 'Z') ? static_cast<char>(c + 32) : c;
        }
        opt.prunedNames = splitList(pruned_names);
        opt.skippedPaths = splitList(skipped_paths);
        opt.skipHidden = (flags & VE_TREE_SCAN_SKIP_HIDDEN) != 0;
        opt.respectNoMedia = (flags & VE_TREE_SCAN_RESPECT_NOMEDIA) != 0;
        opt.maxResults = max_results == 0 ? kDefaultMaxResults : std::min(max_results, kHardMaxResults);
        if (max_folders != 0) opt.maxFolders = std::min(max_folders, kHardMaxFolders);
        opt.threads = threads;

        vets::Result result;
        const vets::Status st = vets::scanTree(
            std::string(root_utf8), opt, [op_id] { return op_id > 0 && isCopyCancelled(op_id); }, result);

        if (stats_out) {
            stats_out[0] = static_cast<int64_t>(result.foldersVisited);
            stats_out[1] = static_cast<int64_t>(result.foldersUnreadable);
            stats_out[2] = result.truncated ? 1 : 0;
            stats_out[3] = static_cast<int64_t>(result.entries.size());
        }
        switch (st) {
            case vets::Status::kOk: break;
            case vets::Status::kCancelled: return VE_ERR_CANCELLED;
            case vets::Status::kInvalidArg: return VE_ERR_INVALID_ARG;
            case vets::Status::kNoMemory: return VE_ERR_NO_MEMORY;
            case vets::Status::kUnreadableRoot:
            case vets::Status::kFailed: return VE_ERR_FAILED;
        }

        // "F|<size>|<mtime>|<path>" and a NUL after each entry (a path can hold anything but a NUL).
        size_t total = 0;
        for (const vets::Entry& e : result.entries) total += 2 + 20 + 1 + 20 + 1 + e.path.size() + 1;
        auto* mem = static_cast<uint8_t*>(std::malloc(total ? total : 1));
        if (!mem) return VE_ERR_NO_MEMORY;
        size_t at = 0;
        for (const vets::Entry& e : result.entries) {
            mem[at++] = 'F';
            mem[at++] = '|';
            at += static_cast<size_t>(std::snprintf(reinterpret_cast<char*>(mem + at), 22, "%llu",
                                                    static_cast<unsigned long long>(e.size)));
            mem[at++] = '|';
            at += static_cast<size_t>(std::snprintf(reinterpret_cast<char*>(mem + at), 22, "%lld",
                                                    static_cast<long long>(e.mtimeSecs)));
            mem[at++] = '|';
            std::memcpy(mem + at, e.path.data(), e.path.size());
            at += e.path.size();
            mem[at++] = '\0';
        }
        entries_out->data = mem;
        entries_out->len = at;
        return VE_OK;
    } catch (const std::bad_alloc&) {
        return VE_ERR_NO_MEMORY;
    } catch (...) {
        return VE_ERR_EXCEPTION;
    }
}
