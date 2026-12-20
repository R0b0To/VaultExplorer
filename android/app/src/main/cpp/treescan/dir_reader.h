// One directory, read once, per OS. The scanner (tree_scan.cpp) is the only caller.
#pragma once

#include <cstdint>
#include <string>
#include <string_view>

namespace vets {

// Told about the entries of one folder as they are read. Names are UTF-8, never "." or "..". Symbolic links and
// anything that is neither a regular file nor a folder are not reported at all.
class DirListener {
public:
    virtual ~DirListener() = default;
    // Asked before a file costs anything (a POSIX stat): false skips it.
    virtual bool wantFile(std::string_view name) = 0;
    virtual void onDir(std::string_view name) = 0;
    // Only for a file wantFile() accepted.
    virtual void onFile(std::string_view name, uint64_t size, int64_t mtimeSecs) = 0;
};

// Lists [absPathUtf8]. False when the folder cannot be opened (missing, not a folder, not allowed); a read that breaks
// part-way still counts as true, with what was read before it.
bool listDir(const std::string& absPathUtf8, DirListener& listener);

}  // namespace vets
