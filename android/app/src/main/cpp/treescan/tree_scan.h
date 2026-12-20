// Walks a directory tree on this machine and answers "every file with one of these extensions", in one call.
//
// What it replaces: the desktop's category / gallery scan of Local Storage was a Dart walk (Directory.list plus an
// awaited stat per match, one isolate's event loop, a string built and parsed per entry). On Android the same question
// is one MediaStore query; the desktop has no OS index, so this is its counterpart. Where the OS hands over size and
// date with the directory read (Windows) there is no per-file call at all; elsewhere a match costs one fstatat, and
// only a match does.
//
// Platform-neutral C++17 over a tiny per-OS directory reader (dir_reader_posix.cpp / dir_reader_win.cpp). No engine,
// no Dart, no JNI: unit-tested on the host (test/tree_scan_test.cpp).
//
// The rules are the ones the Dart category scan applies as it walks (features/browser/services/category_scan.dart and
// category_walk_policy.dart), so the native answer and a walk agree:
//   * symbolic links are never followed or listed (a link is not a file or a folder here); on Windows only real
//     links (symlink / mount point) count, so OneDrive-style placeholders are ordinary files;
//   * a folder named in prunedNames (any depth, compared lower-cased) or whose root-relative path is in skippedPaths
//     is not entered;
//   * hidden names (a leading '.', or the system folders lost+found, System Volume Information, $RECYCLE.BIN ...) are
//     skipped, files and folders alike, unless skipHidden is off;
//   * a folder holding a `.nomedia` file is left out together with everything beneath it, unless respectNoMedia is
//     off. Never applied to the root itself (a root someone chose is never pruned away);
//   * names that are not valid UTF-8, or hold a control character, are skipped (the app could not open them anyway).
#pragma once

#include <cstdint>
#include <functional>
#include <string>
#include <string_view>
#include <vector>

namespace vets {

enum class Status {
    kOk = 0,
    kInvalidArg,      // an empty root
    kUnreadableRoot,  // the root is missing, not a folder, or cannot be listed
    kCancelled,
    kNoMemory,
    kFailed,
};

struct Options {
    // Wanted file extensions: lower-case, no dot. Empty = every file.
    std::vector<std::string> extensions;
    // Folder names never entered, at any depth. Compared lower-cased, so list them lower-case.
    std::vector<std::string> prunedNames;
    // Folders never entered, by path from the root ('/'-separated, no leading or trailing slash).
    std::vector<std::string> skippedPaths;
    bool skipHidden = true;
    bool respectNoMedia = true;
    // The scan stops (and says so) once it holds this many files / has listed this many folders.
    uint32_t maxResults = 50001;
    uint32_t maxFolders = 500000;
    // Folders deeper than this (the root is depth 0) are not entered.
    uint32_t maxDepth = 64;
    // Folders listed at once. 0 = a sensible default for this machine.
    uint32_t threads = 0;
};

struct Entry {
    std::string path;     // from the root, '/'-separated, the file name last
    uint64_t size = 0;
    int64_t mtimeSecs = 0;  // last modified, Unix seconds
};

struct Result {
    std::vector<Entry> entries;   // in no particular order
    bool truncated = false;       // stopped at maxResults or maxFolders: there may be more
    uint64_t foldersVisited = 0;  // folders listed (the root included)
    uint64_t foldersUnreadable = 0;
};

// Scans [rootUtf8]. [cancelled] is polled between folders (may be empty); on kCancelled [out] holds what was found so far.
Status scanTree(const std::string& rootUtf8, const Options& opt, const std::function<bool()>& cancelled, Result& out);

// The hidden-name rule on its own (a name, not a path), shared with the tests. Mirrors isHiddenSingleName in
// features/browser/file_browser_predicates.dart.
bool isHiddenName(std::string_view name);

}  // namespace vets
