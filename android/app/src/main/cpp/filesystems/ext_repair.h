#pragma once

// <algorithm> must come before <ext2fs/ext2fs.h>, whose clamp() macro otherwise breaks libstdc++ (see ext_backend.h).
#include <algorithm>

#include "fs_repair.h"

extern "C" {
#include <ext2fs/ext2fs.h>
}

// Check & Repair for a mounted ext2/3/4 filesystem (see fs_repair.h for the
// rule it follows). [fs] must have its bitmaps loaded.

// Read-only.
FsHealth extCheckFilesystem(ext2_filsys fs, const FsRepairLog& log);

// In this order: marks everything a file uses as used, reconnects files and
// folders that no directory names into /lost+found, and -- only when the whole
// tree could be read and nothing is left unaccounted for -- releases blocks that
// no inode uses and rebuilds the free counters. The unclean-unmount flag is
// cleared only if the result is consistent. Writes nothing when the journal
// needs replay or some file's block list cannot be read. Returns the state
// afterwards. [fs] must be open read-write.
FsHealth extRepairFilesystem(ext2_filsys fs, const FsRepairLog& log);
