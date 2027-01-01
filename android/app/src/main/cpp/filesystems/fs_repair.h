// Shared vocabulary of the mounted-filesystem Check & Repair (ext_repair.*,
// fat_repair.*, ntfs_backend.cpp), orchestrated by containers/container_repair.cpp.
//
// The one rule every implementation follows: repair never removes a directory
// entry and never frees anything it cannot prove is unused. Lost data is
// reconnected (lost+found, FOUND.000). Where the on-disk structures contradict
// each other, nothing is rewritten: the damage is reported so the files can be
// copied out and a full checker (chkdsk, e2fsck) run on the volume.
#pragma once

#include <functional>
#include <string>

enum class FsHealth {
    kClean,              // nothing to do
    kRepairable,         // the safe repair can deal with all of it
    kNeedsExternalTool,  // damage the app will not rewrite
};

// Receives one human-readable line per finding or action.
using FsRepairLog = std::function<void(const std::string&)>;
