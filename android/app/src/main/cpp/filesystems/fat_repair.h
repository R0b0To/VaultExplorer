#pragma once

#include "ff.h"
#include "fs_repair.h"

// Check & Repair for a mounted FAT12/16/32 or exFAT volume (see fs_repair.h for
// the rule it follows). [fs] is mounted at FatFs drive [path] ("0:") and no
// file on it may be open.
//
// FAT: finds cluster chains no directory entry names and saves them in
// /FOUND.nnn (lost folders come back as folders), fixes the free-space count and
// clears the unclean-shutdown bit. When the two FAT copies differ, a chain is
// broken or cross-linked, or a folder cannot be read, nothing is written: those
// are the cases where writing destroys what a recovery tool would need.
//
// exFAT: walks the folders, recounts free space and clears the dirty bit.

// Read-only.
FsHealth fatCheckVolume(FATFS* fs, const char* path, const FsRepairLog& log);

// Returns the state afterwards. The volume must be writable.
FsHealth fatRepairVolume(FATFS* fs, const char* path, const FsRepairLog& log);
