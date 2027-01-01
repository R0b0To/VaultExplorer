#include "fs_ops.h"

#include "volume_state.h"
#include "fat_backend.h"
#include "ntfs_backend.h"
#include "ext_backend.h"
#include "virtual_block_device.h"

bool fsListDirectory(int volId, const std::string& pathSuffix, std::vector<std::string>& outResults) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return fatListDirectory(volId, pathSuffix, outResults);
        case VolumeState::FS_NTFS:  return listNtfsDirectory(volId, pathSuffix, outResults);
        case VolumeState::FS_EXT:   return extListDirectory(volId, pathSuffix, outResults);
        default: return true;
    }
}

void fsListSymlinks(int volId, const std::string& pathSuffix,
                    std::vector<std::string>& outResults) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_NTFS: ntfsListSymlinks(volId, pathSuffix, outResults); break;
        case VolumeState::FS_EXT:  extListSymlinks(volId, pathSuffix, outResults); break;
        // FAT12/16/32 and exFAT have no native symbolic-link entry type.
        case VolumeState::FS_FATFS: default: break;
    }
}

bool fsReadSymlink(int volId, const std::string& path, std::string& outTarget) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_NTFS: return ntfsReadSymlink(volId, path, outTarget);
        case VolumeState::FS_EXT:  return extReadSymlink(volId, path, outTarget);
        case VolumeState::FS_FATFS: default: return false;
    }
}

bool fsCreateSymlink(int volId, const std::string& path, const std::string& target) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_NTFS: return ntfsCreateSymlink(volId, path, target);
        case VolumeState::FS_EXT:  return extCreateSymlink(volId, path, target);
        case VolumeState::FS_FATFS: default: return false;
    }
}

bool fsIsDirectory(int volId, const std::string& path) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return fatIsDirectory(volId, path);
        case VolumeState::FS_NTFS:  return ntfsIsDirectory(volId, path);
        case VolumeState::FS_EXT:   return extIsDirectoryPath(volId, path);
        default: return false;
    }
}

int64_t fsGetFileSize(int volId, const std::string& path) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return fatGetFileSize(volId, path);
        case VolumeState::FS_NTFS:  return ntfsGetFileSize(volId, path);
        case VolumeState::FS_EXT:   return extGetFileSize(volId, path);
        default: return -1;
    }
}

uint64_t fsGetFolderSize(int volId, const std::string& path) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return recursiveFatFolderSize(volId, path);
        case VolumeState::FS_NTFS:  return recursiveNtfsFolderSize(volId, path);
        case VolumeState::FS_EXT:   return recursiveExtFolderSize(volId, path);
        default: return 0;
    }
}

bool fsReadFileChunk(int volId, const std::string& path, uint64_t offset,
                      size_t length, std::vector<uint8_t>& outBuffer) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return fatReadFileChunk(volId, path, offset, length, outBuffer);
        case VolumeState::FS_NTFS:  return ntfsReadFileChunk(volId, path, offset, length, outBuffer);
        case VolumeState::FS_EXT:   return extReadFileChunk(volId, path, offset, length, outBuffer);
        default: return false;
    }
}

bool fsWriteFileChunk(int volId, const std::string& path, uint64_t offset,
                      const uint8_t* data, size_t length) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return fatWriteFileChunk(volId, path, offset, data, length);
        case VolumeState::FS_NTFS:  return ntfsWriteFileChunk(volId, path, offset, data, length);
        case VolumeState::FS_EXT:   return extWriteFileChunk(volId, path, offset, data, length);
        default: return false;
    }
}

bool fsWriteFileAt(int volId, const std::string& path, uint64_t offset,
                   const uint8_t* data, size_t length) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return fatWriteFileAt(volId, path, offset, data, length);
        case VolumeState::FS_NTFS:  return ntfsWriteFileAt(volId, path, offset, data, length);
        case VolumeState::FS_EXT:   return extWriteFileAt(volId, path, offset, data, length);
        default: return false;
    }
}

bool fsTruncateFile(int volId, const std::string& path, uint64_t newSize) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return fatTruncateFile(volId, path, newSize);
        case VolumeState::FS_NTFS:  return ntfsTruncateFile(volId, path, newSize);
        case VolumeState::FS_EXT:   return extTruncateFile(volId, path, newSize);
        default: return false;
    }
}

bool fsCreateEmptyFile(int volId, const std::string& path) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_NTFS:  return ntfsCreateEmptyFile(volId, path);
        case VolumeState::FS_FATFS: return fatWriteFileChunk(volId, path, 0, nullptr, 0);
        case VolumeState::FS_EXT:   return extWriteFileChunk(volId, path, 0, nullptr, 0);
        default: return false;
    }
}

bool fsWriteBackFile(int volId, const std::string& targetPath, const std::string& sourceHostPath,
                      const CopyProgressCallback& onProgress) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return fatWriteBackFile(volId, targetPath, sourceHostPath, onProgress);
        case VolumeState::FS_NTFS:  return ntfsWriteBackFile(volId, targetPath, sourceHostPath, onProgress);
        case VolumeState::FS_EXT:   return extWriteBackFile(volId, targetPath, sourceHostPath, onProgress);
        default: return false;
    }
}

bool fsExtractFile(int volId, const std::string& targetPath, const std::string& destHostPath,
                    const CopyProgressCallback& onProgress) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return fatExtractFile(volId, targetPath, destHostPath, onProgress);
        case VolumeState::FS_NTFS:  return ntfsExtractFile(volId, targetPath, destHostPath, onProgress);
        case VolumeState::FS_EXT:   return extExtractFile(volId, targetPath, destHostPath, onProgress);
        default: return false;
    }
}

bool fsDeleteFile(int volId, const std::string& path) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return fatDeleteFile(volId, path);
        case VolumeState::FS_NTFS:  return ntfsDeleteFile(volId, path);
        case VolumeState::FS_EXT:   return extDeleteFile(volId, path);
        default: return false;
    }
}

bool fsCreateDirectory(int volId, const std::string& path) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return fatCreateDirectory(volId, path);
        case VolumeState::FS_NTFS:  return ntfsCreateDirectory(volId, path);
        case VolumeState::FS_EXT:   return extCreateDirectory(volId, path);
        default: return false;
    }
}

bool fsRenameFile(int volId, const std::string& oldPath, const std::string& newPath) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return fatRenameFile(volId, oldPath, newPath);
        case VolumeState::FS_NTFS:  return ntfsRenameFile(volId, oldPath, newPath);
        case VolumeState::FS_EXT:   return extRenameFile(volId, oldPath, newPath);
        default: return false;
    }
}

bool fsCopyFile(int srcVolId, const std::string& srcPath, int destVolId, const std::string& destPath,
                 const CopyProgressCallback& onProgress) {
    if (volumes[srcVolId].fsType == volumes[destVolId].fsType) {
        switch (volumes[srcVolId].fsType) {
            case VolumeState::FS_FATFS: return fatCopyFile(srcVolId, srcPath, destVolId, destPath, onProgress);
            case VolumeState::FS_NTFS:  return ntfsCopyFile(srcVolId, srcPath, destVolId, destPath, onProgress);
            case VolumeState::FS_EXT:   return extCopyFile(srcVolId, srcPath, destVolId, destPath, onProgress);
            default: break;
        }
    }
    const int64_t size = fsGetFileSize(srcVolId, srcPath);
    if (size < 0) return false;
    const uint64_t fileSize = static_cast<uint64_t>(size);
    void* stream = fsOpenStream(srcVolId, srcPath);
    if (!stream) return false;
    // Create (or empty) the destination first. This also covers an empty source, and if it is refused (the path
    // is a folder, say) nothing of ours is there, so the clean-up below must not run.
    const uint8_t nothing = 0;
    if (!fsWriteFileChunk(destVolId, destPath, 0, &nothing, 0)) {
        fsCloseStream(srcVolId, stream);
        return false;
    }
    constexpr size_t kBufSize = 2097152;
    std::unique_ptr<uint8_t[]> buf(new uint8_t[kBufSize]);
    uint64_t offset = 0;
    bool ok = true;
    while (offset < fileSize && ok) {
        size_t toRead = static_cast<size_t>(std::min<uint64_t>(kBufSize, fileSize - offset));
        int32_t br = fsReadStream(srcVolId, stream, offset, buf.get(), toRead);
        if (br <= 0) { ok = false; break; }
        if (!fsWriteFileChunk(destVolId, destPath, offset, buf.get(), static_cast<size_t>(br))) {
            ok = false;
            break;
        }
        offset += br;
        if (onProgress && !onProgress(static_cast<uint64_t>(br))) {
            ok = false; // cancelled
            break;
        }
    }
    fsCloseStream(srcVolId, stream);
    if (!ok) fsDeleteFile(destVolId, destPath);
    return ok;
}

bool fsSetLastModifiedTime(int volId, const std::string& path, uint64_t epochSeconds) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return fatSetLastModifiedTime(volId, path, epochSeconds);
        case VolumeState::FS_NTFS:  return ntfsSetLastModifiedTime(volId, path, epochSeconds);
        case VolumeState::FS_EXT:   return extSetLastModifiedTime(volId, path, epochSeconds);
        default: return false;
    }
}

void fsGetSpaceInfo(int volId, uint64_t& outTotalBytes, uint64_t& outFreeBytes) {
    outTotalBytes = 0;
    outFreeBytes = 0;
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: fatGetSpaceInfo(volId, outTotalBytes, outFreeBytes); break;
        case VolumeState::FS_NTFS:  ntfsGetSpaceInfo(volId, outTotalBytes, outFreeBytes); break;
        case VolumeState::FS_EXT:   extGetSpaceInfo(volId, outTotalBytes, outFreeBytes); break;
        default: break;
    }
}

std::string fsGetFilesystemLabel(int volId) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return fatGetFilesystemLabel(volId);
        // NTFS-3G doesn't expose an on-disk NTFS version worth surfacing
        // here (unlike FAT/exFAT and ext2/3/4, callers don't distinguish
        // NTFS variants), so this is the one backend with no per-volume
        // detail to dispatch for.
        case VolumeState::FS_NTFS:  return "NTFS";
        case VolumeState::FS_EXT:   return extGetFilesystemLabel(volId);
        default: return std::string();
    }
}

void* fsOpenStream(int volId, const std::string& path) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return fatOpenStream(volId, path);
        case VolumeState::FS_NTFS:  return ntfsOpenStream(volId, path);
        case VolumeState::FS_EXT:   return extOpenStream(volId, path);
        default: return nullptr;
    }
}

int32_t fsReadStream(int volId, void* handle, uint64_t offset, uint8_t* dest, size_t length) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return fatReadStream(volId, handle, offset, dest, length);
        case VolumeState::FS_NTFS:  return ntfsReadStream(volId, handle, offset, dest, length);
        case VolumeState::FS_EXT:   return extReadStream(volId, handle, offset, dest, length);
        default: return -1;
    }
}

void fsCloseStream(int volId, void* handle) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: fatCloseStream(volId, handle); break;
        case VolumeState::FS_NTFS:  ntfsCloseStream(volId, handle); break;
        case VolumeState::FS_EXT:   extCloseStream(volId, handle); break;
        default: break;
    }
}

FsGrowStatus fsGrowToFit(int volId) {
    switch (volumes[volId].fsType) {
        case VolumeState::FS_FATFS: return fatGrowToFit(volId);
        case VolumeState::FS_EXT:   return extGrowToFit(volId);   // remounts itself: resize_fs frees the handle
        case VolumeState::FS_NTFS: {
            const FsGrowStatus status = ntfsGrowToFit(volId);
            if (status != FsGrowStatus::kGrown) return status;
            // Unmount flushes everything to the container; mounting again re-reads the new size.
            unmountVolume(volId);
            return ensureMounted(volId) ? FsGrowStatus::kGrown : FsGrowStatus::kFailed;
        }
        default: return FsGrowStatus::kUnsupported;
    }
}
