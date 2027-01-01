#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "copy_progress_callback.h"
#include "fs_grow.h"
#include "fs_repair.h"

struct _ntfs_volume;
typedef struct _ntfs_volume ntfs_volume;
struct _ntfs_inode;
typedef struct _ntfs_inode ntfs_inode;
struct ntfs_device_operations;

constexpr size_t NTFS_DIRECTORY_MAX_ENTRIES = 50000;

extern "C" ntfs_device_operations vExplorer_ntfs_ops;

uint64_t recursiveNtfsFolderSize(int volumeId, const std::string& path);
ntfs_inode* createNtfsFile(ntfs_volume* volume, const std::string& path);

bool listNtfsDirectory(int volumeId, const std::string& pathSuffix,
                       std::vector<std::string>& results);
void ntfsListSymlinks(int volumeId, const std::string& pathSuffix,
                      std::vector<std::string>& results);
bool ntfsReadSymlink(int volumeId, const std::string& path, std::string& outTarget);
bool ntfsCreateSymlink(int volumeId, const std::string& path, const std::string& target);

bool ntfsIsDirectory(int volumeId, const std::string& path);
int64_t ntfsGetFileSize(int volumeId, const std::string& path);
bool ntfsReadFileChunk(int volumeId, const std::string& path, uint64_t offset, size_t length, std::vector<uint8_t>& outBuffer);
bool ntfsWriteFileChunk(int volumeId, const std::string& path, uint64_t offset, const uint8_t* data, size_t length);
bool ntfsWriteFileAt(int volumeId, const std::string& path, uint64_t offset, const uint8_t* data, size_t length);
bool ntfsTruncateFile(int volumeId, const std::string& path, uint64_t newSize);
bool ntfsCreateEmptyFile(int volumeId, const std::string& path);
bool ntfsWriteBackFile(int volumeId, const std::string& targetPath, const std::string& sourceHostPath,
                        const CopyProgressCallback& onProgress = nullptr);
bool ntfsExtractFile(int volumeId, const std::string& targetPath, const std::string& destHostPath,
                      const CopyProgressCallback& onProgress = nullptr);
bool ntfsDeleteFile(int volumeId, const std::string& path);
bool ntfsCreateDirectory(int volumeId, const std::string& path);
bool ntfsRenameFile(int volumeId, const std::string& oldPath, const std::string& newPath);
bool ntfsCopyFile(int srcVolId, const std::string& srcPath, int destVolId, const std::string& destPath,
                   const CopyProgressCallback& onProgress = nullptr);
bool ntfsSetLastModifiedTime(int volumeId, const std::string& path, uint64_t epochSeconds);
void ntfsGetSpaceInfo(int volumeId, uint64_t& outTotalBytes, uint64_t& outFreeBytes);
void* ntfsOpenStream(int volumeId, const std::string& path);
int32_t ntfsReadStream(int volumeId, void* handle, uint64_t offset, uint8_t* dest, size_t length);
void ntfsCloseStream(int volumeId, void* handle);

bool ntfsIsDirty(int volumeId);
bool ntfsClearDirtyFlag(int volumeId);
// Check & Repair (fs_repair.h). The check is read-only; repair only clears the dirty flag, and only when every
// folder and file opens. It never removes a name: that is chkdsk's job.
FsHealth ntfsCheckVolume(int volumeId, const FsRepairLog& log);
FsHealth ntfsRepairVolume(int volumeId, const FsRepairLog& log);

// Grows the mounted NTFS volume into unallocated space at the end of the volume (volumes[volumeId].
// dataAreaLengthBytes larger than the file system), the way ntfsresize does. The caller must unmount and
// remount afterwards (filesystems/fs_ops.cpp fsGrowToFit does).
FsGrowStatus ntfsGrowToFit(int volumeId);
