#include <algorithm>
#include <cerrno>
#include <cstring>
#include <cstdlib>
#include <memory>
#include <mutex>
#include <atomic>
#include <ctime>
#include <thread>
#include <future>
#include <functional>
#include <vector>
#include <cstdarg>
#include <cstdio>
#include "platform/engine_log.h"
#include "ff.h"
#include "diskio.h"
#include "crypto/cascade.h"
#include "crypto/vc_header_layout.h"
#include "crypto/xts_tweak.h"
#include "crypto/thread_pool.h"
#include "container_format.h"
#include "container_utils.h"
#include "containers/vhd_image.h"
#include "containers/vhdx_image.h"
#include "sector_batching.h"
#include "session_prepare.h"
#include "bitlocker_backend.h"
#include "ext_backend.h"
#include "filesystem_paths.h"
#include "ntfs_backend.h"
#include "volume_state.h"
#include "platform/engine_hooks.h"
#include "block_io.h"
#include "backing_flush.h"
#include "filesystems/stream_handles.h"
#include "virtual_block_device.h"
#include "parallel_range.h"

#define LOGI(...) ENGINE_LOG_INFO("VaultExplorer_C++", __VA_ARGS__)

extern "C" {
#include "device.h"
#include "volume.h"
#include "inode.h"
#include "dir.h"
#include "attrib.h"
#include "layout.h"
#include "logging.h"
#include <ext2fs/ext2fs.h>
#include <ext2fs/ext2_io.h>
#include <et/com_err.h>
}

static int android_ntfs_log_handler(const char *, const char *, int, u32, void *, const char *, va_list) {
    return 0;
}
static bool _ntfsLoggingInitialized = []() {
    ntfs_log_set_handler(android_ntfs_log_handler);
    return true;
}();

#undef min
#undef max
#define MAX_VOLUMES FF_VOLUMES
static constexpr uint64_t FALLBACK_SECTOR_COUNT_UNINITIALIZED = 1000000;

static bool _ext2ErrorTableInit = [](){
    initialize_ext2_error_table();
    return true;
}();

bool ensureMounted(int volId) {
    if (volId < 0 || volId >= MAX_VOLUMES) return false;
    auto& v = volumes[volId];
    if (v.fsMounted) {
        if (v.fsType == VolumeState::FS_FATFS && v.fatfs.fs_type == 0) {
            LOGI("ensureMounted: FatFs fs_type is 0 on volume %d, attempting remount", volId);
            FRESULT fr = f_mount(&v.fatfs, drivePaths[volId], 1);
            if (fr == FR_OK) return true;
            v.fsMounted = false;
        } else if (v.fsType == VolumeState::FS_NTFS && !v.ntfsVol) {
            v.fsMounted = false;
        } else if (v.fsType == VolumeState::FS_EXT && !v.extFs) {
            v.fsMounted = false;
        } else {
            return true;
        }
    }

    const uint32_t ss = (v.luksSectorSize >= 512) ? v.luksSectorSize : 512;
    const UINT probeSectors = (ss >= 1536) ? 1 : static_cast<UINT>((1536 + ss - 1) / ss);
    const size_t probeBytes = static_cast<size_t>(probeSectors) * ss;
    std::vector<unsigned char> probe(probeBytes);
    if (disk_read(static_cast<BYTE>(volId), probe.data(), 0, probeSectors) != RES_OK) {
        LOGI("ensureMounted: failed to read boot sector for volume %d", volId);
        return false;
    }

    unsigned char* decS = probe.data();
    unsigned char* extSuperSector = probe.data() + 1024;

    if (decS[510] != 0x55 || decS[511] != 0xAA) {
        if (extSuperSector[0x38] == 0x53 && extSuperSector[0x39] == 0xEF) {
            return mountExtVolume(volId);
        }
        LOGI("ensureMounted: invalid signature in boot sector for volume %d", volId);
        return false;
    }

    if (std::memcmp(&decS[3], "NTFS    ", 8) == 0) {
        v.fsType = VolumeState::FS_NTFS;
        int* privVolId = new int(volId);
        struct ntfs_device* dev = ntfs_device_alloc("vaultexplorer", 0, &vExplorer_ntfs_ops, privVolId);
        if (!dev) {
            delete privVolId;
            return false;
        }
        const unsigned long mountFlags = v.readOnly ? NTFS_MNT_RDONLY : 0;
        v.ntfsVol = ntfs_device_mount(dev, mountFlags);
        if (!v.ntfsVol && !v.readOnly) {
            v.ntfsVol = ntfs_device_mount(dev, NTFS_MNT_RECOVER);
        }
        if (!v.ntfsVol && !v.readOnly) {
            v.ntfsVol = ntfs_device_mount(dev, NTFS_MNT_RECOVER | NTFS_MNT_IGNORE_HIBERFILE);
        }
        if (!v.ntfsVol) {
            ntfs_device_free(dev);
            delete privVolId;
            return false;
        }
        v.fsMounted = true;
        return true;
    } else {
        v.fsType = VolumeState::FS_FATFS;
        FRESULT fr = f_mount(&v.fatfs, drivePaths[volId], 1);
        if (fr == FR_OK) {
            v.fsMounted = true;
            return true;
        }
        return false;
    }
}

bool flushVolumeForLock(int volId) {
    if (volId < 0 || volId >= MAX_VOLUMES) return true;
    auto& v = volumes[volId];
    bool ok = true;
    if (v.fsMounted && !v.readOnly) {
        if (v.fsType == VolumeState::FS_FATFS) {
            for (FIL* f : v.openStreams) {
                if (f_sync(f) != FR_OK) {
                    LOGI("flushVolumeForLock(vol=%d): f_sync failed on an open file", volId);
                    ok = false;
                }
            }
        } else if (v.fsType == VolumeState::FS_NTFS && v.ntfsVol) {
            // Only inodes ntfs-3g itself marks dirty (the guard its own close/umount paths use):
            // ntfs_inode_sync() also rewrites STANDARD_INFORMATION of a clean inode.
            auto syncIfDirty = [&](ntfs_inode* ni) {
                if (!ni || !(NInoDirty(ni) || NInoAttrListDirty(ni))) return;
                if (ntfs_inode_sync(ni) != 0) {
                    LOGI("flushVolumeForLock(vol=%d): ntfs_inode_sync failed (errno=%d)", volId, errno);
                    ok = false;
                }
            };
            for (NtfsStream* ns : v.openNtfsStreams) syncIfDirty(ns->inode);
            syncIfDirty(v.ntfsVol->lcnbmp_ni);
            syncIfDirty(v.ntfsVol->mft_ni);
            syncIfDirty(v.ntfsVol->mftmirr_ni);
        } else if (v.fsType == VolumeState::FS_EXT && v.extFs) {
            if (!extFlushForLock(volId)) ok = false;
        }
    }
    if (!flushVolumeBacking(v, volId)) {
        LOGI("flushVolumeForLock(vol=%d): backing-store flush failed; buffered writes are still pending",
             volId);
        ok = false;
    }
    return ok;
}

bool unmountVolume(int volId, bool keepOnFailure) {
    if (volId < 0 || volId >= MAX_VOLUMES) return true;
    auto& v = volumes[volId];
    bool durable = true;
    if (v.fsMounted) {
        bool keepMounted = false;
        if (v.fsType == VolumeState::FS_FATFS) {
            if (f_mount(nullptr, drivePaths[volId], 0) != FR_OK) {
                LOGI("unmountVolume(vol=%d): f_mount(unregister) failed", volId);
                durable = false;
            }
        } else if (v.fsType == VolumeState::FS_NTFS && v.ntfsVol) {
            void* priv = v.ntfsVol->dev->d_private;
            // ntfs_umount() frees the volume and its device even when it reports an error (its
            // `force` argument is ignored), so there is no state to keep on failure. What can be
            // retried -- dirty inodes and the backing store -- is flushed by flushVolumeForLock()
            // while the volume is still mounted.
            if (ntfs_umount(v.ntfsVol, FALSE) != 0) {
                LOGI("unmountVolume(vol=%d): ntfs_umount failed (errno=%d)", volId, errno);
                durable = false;
            }
            if (priv) delete static_cast<int*>(priv);
            v.ntfsVol = nullptr;
        } else if (v.fsType == VolumeState::FS_EXT && v.extFs) {
            if (!extUnmount(volId, keepOnFailure)) durable = false;
            // With keepOnFailure a filesystem libext2fs refused to close is still valid and
            // still in extFs: leave it mounted so the lock can be retried.
            keepMounted = (v.extFs != nullptr);
        }
        if (!keepMounted) {
            v.fsMounted = false;
            v.fsType = VolumeState::FS_UNKNOWN;
        }
    }

    // Flush dirty buffers and synchronize physical hardware caches. A failed flush leaves the
    // acknowledged bytes pending (USB cache, fd write-behind buffer), so report it instead of
    // swallowing it: the caller must not reset the volume (which drops them) unless it has
    // decided to discard them.
    if (!flushVolumeBacking(v, volId)) {
        LOGI("unmountVolume(vol=%d): backing-store flush failed; buffered writes are still pending",
             volId);
        durable = false;
    }

    std::lock_guard<std::mutex> bufLock(v.ioBufMutex);
    v.ioBuf.reset();
    v.ioBufSize = 0;
    std::lock_guard<std::mutex> cacheLock(v.decryptedBlockCacheMutex);
    v.decryptedBlockCache.clear();
    return durable;
}

static unsigned char* getVolIoBuf(VolumeState& v, size_t neededBytes) {
    if (v.ioBufSize < neededBytes) {
        v.ioBuf.reset(new unsigned char[neededBytes]);
        v.ioBufSize = neededBytes;
    }
    return v.ioBuf.get();
}

extern "C" DSTATUS disk_initialize(BYTE) { return 0; }
extern "C" DSTATUS disk_status(BYTE)     { return 0; }

template <typename WorkFn>
static void parallelCryptoLoop(uint32_t count, WorkFn&& workFn) {
    constexpr uint32_t kMinUnitsForParallel = 256;
    constexpr uint32_t kMaxChunks = 8;
    if (count < kMinUnitsForParallel) {
        for (uint32_t i = 0; i < count; i++) workFn(i);
        return;
    }
    const unsigned hwThreads = std::max(1u, std::thread::hardware_concurrency());
    const uint32_t numChunks = std::min({static_cast<uint32_t>(hwThreads), kMaxChunks,
                                          (count + kMinUnitsForParallel - 1) / kMinUnitsForParallel});
    const uint32_t chunkSize = (count + numChunks - 1) / numChunks;
    std::vector<std::future<void>> futures;
    futures.reserve(numChunks);
    for (uint32_t start = 0; start < count; start += chunkSize) {
        const uint32_t end = std::min(count, start + chunkSize);
        futures.push_back(ThreadPool::getInstance().enqueue([&workFn, start, end]() {
            for (uint32_t i = start; i < end; i++) workFn(i);
        }));
    }
    for (auto& f : futures) f.get();
}

// Runs rangeFn(begin, end) over [0, count) in contiguous chunks on the thread pool (see io/parallel_range.h). Unlike
// parallelCryptoLoop this hands a whole range to one call, which is what the bulk crypto engine wants. `minPerChunk` is
// the smallest range worth a thread: with the engine a 512 KiB range is ~100 us of work, about what waking a pool
// thread costs, so engine-backed callers pass a larger value than callers on the slow per-block path.
template <typename RangeFn>
static void parallelCryptoRange(uint32_t count, uint32_t minPerChunk, RangeFn&& rangeFn) {
    parallelrange::run(count, minPerChunk, std::thread::hardware_concurrency(),
                       [](std::function<void()> task) { return ThreadPool::getInstance().enqueue(std::move(task)); },
                       rangeFn);
}

// 512-byte units per chunk below which splitting a VeraCrypt read/write over threads does not pay.
static uint32_t cryptoChunkUnits(const CascadeContext& c) {
    return cascadeAllLayersBulk(c) ? 1024u /* 512 KiB */ : 256u /* 128 KiB on the per-block path */;
}

// The same for LUKS, counted in logical sectors of [unitLen] bytes.
static uint32_t luksChunkUnits(const VolumeState& v, uint32_t unitLen) {
    return luksCipherBulk(v.luksCipher) ? std::max(1u, (512u << 10) / unitLen) : 256u;
}

extern "C" DRESULT disk_read(BYTE pdrv, BYTE* buff, LBA_t sector, UINT count) {
    if (pdrv >= MAX_VOLUMES || !volumes[pdrv].dataCtxInitialized)
        return RES_NOTRDY;
    if (!volumes[pdrv].isUsbSource && !volumes[pdrv].isCompositeSource && volumes[pdrv].fd < 0)
        return RES_NOTRDY;
    if (count == 0) return RES_PARERR;

    VolumeState& v = volumes[pdrv];
    const uint32_t luksUnit = (v.luksSectorSize >= 512) ? v.luksSectorSize : 512;

  if (v.containerFormat == ContainerFormat::kBitLocker) {
        constexpr size_t MAX_BL_BYTES_PER_BATCH = 4 * 1024 * 1024;
        const uint32_t maxSectorsPerBatch = static_cast<uint32_t>(std::max<size_t>(1, MAX_BL_BYTES_PER_BATCH / luksUnit));
        const auto batches = planSectorBatches(static_cast<uint32_t>(count), maxSectorsPerBatch);
        for (const auto& batch : batches) {
            const uint64_t batchStartSector = static_cast<uint64_t>(sector) + batch.startSector;
            BYTE* curBuf = buff + static_cast<size_t>(batch.startSector) * luksUnit;
            const uint64_t startByte = batchStartSector * luksUnit;
            const size_t totalBytes = static_cast<size_t>(batch.count) * luksUnit;
            {
                std::lock_guard<std::mutex> cacheLock(v.decryptedBlockCacheMutex);
                if (v.decryptedBlockCache.getDirect(startByte, totalBytes, curBuf, 0, totalBytes)) {
                    continue;
                }
            }
            if (!bitlockerRead(pdrv, startByte, curBuf, totalBytes)) {
                return RES_ERROR;
            }
            {
                std::lock_guard<std::mutex> cacheLock(v.decryptedBlockCacheMutex);
                v.decryptedBlockCache.put(startByte, totalBytes, curBuf);
            }
        }
        return RES_OK;
    }

    if (v.containerFormat == ContainerFormat::kPlain) {
        const uint64_t startByte = v.dataOffset + (static_cast<uint64_t>(sector) * luksUnit);
        const size_t totalBytes = static_cast<size_t>(count) * luksUnit;
        bool ok;
        switch (v.plainBacking) {
            case VolumeState::PlainBacking::kVhdx:
                ok = static_cast<VhdxImage*>(v.plainImage)->pread(startByte, buff, totalBytes);
                break;
            case VolumeState::PlainBacking::kVhd:
                ok = static_cast<VhdImage*>(v.plainImage)->pread(startByte, buff, totalBytes);
                break;
            default:
                ok = physicalRead(pdrv, startByte, buff, totalBytes);
                break;
        }
        return ok ? RES_OK : RES_ERROR;
    }

    constexpr size_t MAX_BYTES_PER_BATCH = 4 * 1024 * 1024;
    const uint32_t maxSectorsPerBatch = static_cast<uint32_t>(std::max<size_t>(1, MAX_BYTES_PER_BATCH / luksUnit));
    const auto batches = planSectorBatches(static_cast<uint32_t>(count), maxSectorsPerBatch);

    alignas(16) unsigned char stackBuf[65536];

    for (const auto& batch : batches) {
        const uint64_t batchStartSector = static_cast<uint64_t>(sector) + batch.startSector;
        BYTE* curBuf = buff + static_cast<size_t>(batch.startSector) * luksUnit;
        const uint64_t startByte = v.dataOffset + (batchStartSector * luksUnit);
        const size_t totalBytes = static_cast<size_t>(batch.count) * luksUnit;

        {
            std::lock_guard<std::mutex> cacheLock(v.decryptedBlockCacheMutex);
            if (v.decryptedBlockCache.getDirect(startByte, totalBytes, curBuf, 0, totalBytes)) {
                continue;
            }
        }

        unsigned char* encBuf;
        bool usedPersistent = (totalBytes > sizeof(stackBuf));
        std::unique_lock<std::mutex> bufLock;
        if (usedPersistent) {
            bufLock = std::unique_lock<std::mutex>(v.ioBufMutex);
            encBuf = getVolIoBuf(v, totalBytes);
        } else {
            encBuf = stackBuf;
        }

        if (!physicalRead(pdrv, startByte, encBuf, totalBytes)) {
            return RES_ERROR;
        }

        std::unique_ptr<unsigned char[]> decryptedOut(new unsigned char[totalBytes]);

        if (v.containerFormat == ContainerFormat::kVeraCrypt) {
            // XTS data units are always 512 bytes, also on 1024/2048/4096-byte-sector
            // volumes (upstream: hostOffset / ENCRYPTION_DATA_UNIT_SIZE), so a logical
            // sector is processed as luksUnit/512 consecutive data units.
            const uint64_t firstTweak = (startByte / 512) - v.partitionStartSector;
            parallelCryptoRange(batch.count * (luksUnit / 512), cryptoChunkUnits(v.cascade),
                                [&](uint32_t b, uint32_t e) {
                cascadeDecryptSectors(v.cascade, firstTweak + b, e - b, encBuf + (b * 512),
                                      decryptedOut.get() + (b * 512));
            });
        } else {
            // LUKS: logical sector i has tweak counter firstTweak + i * (luksUnit / 512), in 512-byte units.
            const uint64_t firstTweak = (startByte / 512) - v.partitionStartSector;
            const uint64_t tweakStep = luksUnit / 512;
            parallelCryptoRange(batch.count, luksChunkUnits(v, luksUnit), [&](uint32_t b, uint32_t e) {
                luksCryptUnits(v, false, firstTweak + b * tweakStep, e - b, luksUnit,
                               encBuf + static_cast<size_t>(b) * luksUnit,
                               decryptedOut.get() + static_cast<size_t>(b) * luksUnit);
            });
        }

        std::memcpy(curBuf, decryptedOut.get(), totalBytes);

        {
            std::lock_guard<std::mutex> cacheLock(v.decryptedBlockCacheMutex);
            v.decryptedBlockCache.put(startByte, totalBytes, decryptedOut.get());
        }
    }
    return RES_OK;
}

extern "C" DRESULT disk_write(BYTE pdrv, const BYTE* buff, LBA_t sector, UINT count) {
    if (pdrv >= MAX_VOLUMES || !volumes[pdrv].dataCtxInitialized)
        return RES_NOTRDY;
    if (!volumes[pdrv].isUsbSource && !volumes[pdrv].isCompositeSource && volumes[pdrv].fd < 0)
        return RES_NOTRDY;
    if (count == 0) return RES_PARERR;

    VolumeState& v = volumes[pdrv];
    const uint32_t luksUnit = (v.luksSectorSize >= 512) ? v.luksSectorSize : 512;

     if (volumes[pdrv].containerFormat == ContainerFormat::kBitLocker) {
        const uint64_t startByte = static_cast<uint64_t>(sector) * luksUnit;
        const size_t totalBytes = static_cast<size_t>(count) * luksUnit;
        const bool ok = bitlockerWrite(pdrv, startByte, buff, totalBytes);
        {
            std::lock_guard<std::mutex> cacheLock(v.decryptedBlockCacheMutex);
            v.decryptedBlockCache.invalidateRange(startByte, totalBytes);
        }
        return ok ? RES_OK : RES_ERROR;
    }

    if (v.containerFormat == ContainerFormat::kPlain) {
        const uint64_t startByte = v.dataOffset + (static_cast<uint64_t>(sector) * luksUnit);
        const size_t totalBytes = static_cast<size_t>(count) * luksUnit;
        bool ok;
        switch (v.plainBacking) {
            case VolumeState::PlainBacking::kVhdx:
                ok = static_cast<VhdxImage*>(v.plainImage)->pwrite(startByte, buff, totalBytes);
                break;
            case VolumeState::PlainBacking::kVhd:
                ok = static_cast<VhdImage*>(v.plainImage)->pwrite(startByte, buff, totalBytes);
                break;
            default:
                ok = physicalWrite(pdrv, startByte, buff, totalBytes);
                break;
        }
        return ok ? RES_OK : RES_ERROR;
    }

    constexpr size_t MAX_BYTES_PER_BATCH = 4 * 1024 * 1024;
    const uint32_t maxSectorsPerBatch = static_cast<uint32_t>(std::max<size_t>(1, MAX_BYTES_PER_BATCH / luksUnit));
    const auto batches = planSectorBatches(static_cast<uint32_t>(count), maxSectorsPerBatch);

    alignas(16) unsigned char stackBuf[65536];

    for (const auto& batch : batches) {
        const uint64_t batchStartSector = static_cast<uint64_t>(sector) + batch.startSector;
        const BYTE* curBuf = buff + static_cast<size_t>(batch.startSector) * luksUnit;
        const uint64_t startByte = v.dataOffset + (batchStartSector * luksUnit);
        const size_t totalBytes = static_cast<size_t>(batch.count) * luksUnit;

        unsigned char* encBuf;
        bool usedPersistent = (totalBytes > sizeof(stackBuf));
        std::unique_lock<std::mutex> bufLock;
        if (usedPersistent) {
            bufLock = std::unique_lock<std::mutex>(v.ioBufMutex);
            encBuf = getVolIoBuf(v, totalBytes);
        } else {
            encBuf = stackBuf;
        }

        if (v.containerFormat == ContainerFormat::kVeraCrypt) {
            // XTS data units are always 512 bytes, also on 1024/2048/4096-byte-sector
            // volumes (upstream: hostOffset / ENCRYPTION_DATA_UNIT_SIZE), so a logical
            // sector is processed as luksUnit/512 consecutive data units.
            const uint64_t firstTweak = (startByte / 512) - v.partitionStartSector;
            parallelCryptoRange(batch.count * (luksUnit / 512), cryptoChunkUnits(v.cascade),
                                [&](uint32_t b, uint32_t e) {
                cascadeEncryptSectors(v.cascade, firstTweak + b, e - b, curBuf + (b * 512), encBuf + (b * 512));
            });
        } else {
            const uint64_t firstTweak = (startByte / 512) - v.partitionStartSector;
            const uint64_t tweakStep = luksUnit / 512;
            parallelCryptoRange(batch.count, luksChunkUnits(v, luksUnit), [&](uint32_t b, uint32_t e) {
                luksCryptUnits(v, true, firstTweak + b * tweakStep, e - b, luksUnit,
                               curBuf + static_cast<size_t>(b) * luksUnit, encBuf + static_cast<size_t>(b) * luksUnit);
            });
        }

        const bool wrote = physicalWrite(pdrv, startByte, encBuf, totalBytes);

        // Invalidate even when the write failed: a failure can land after
        // part of the range reached the container, and a cached plaintext
        // block for it would then keep being served in place of the disk.
        {
            std::lock_guard<std::mutex> cacheLock(v.decryptedBlockCacheMutex);
            v.decryptedBlockCache.invalidateRange(startByte, totalBytes);
        }
        if (!wrote) return RES_ERROR;
    }
    return RES_OK;
}

extern "C" DRESULT disk_ioctl(BYTE pdrv, BYTE cmd, void* buff) {
    if (pdrv >= MAX_VOLUMES) return RES_PARERR;
    auto& v = volumes[pdrv];
    const uint32_t sectorSize = (v.luksSectorSize >= 512) ? v.luksSectorSize : 512;

     switch (cmd) {
        case CTRL_SYNC:
            // FatFs calls CTRL_SYNC from f_sync/f_close and trusts the result to mean
            // "everything written so far is durable". A failed USB flush/barrier, composite
            // sync or write-behind flush has to surface here, otherwise the file is reported
            // closed OK while its data/size never reached the container (zero-byte or
            // truncated files). See backing_flush.h for what each backing store reports.
            if (!flushVolumeBacking(v, pdrv)) {
                LOGI("disk_ioctl(CTRL_SYNC): backing-store flush failed on volume %d (errno=%d)",
                     static_cast<int>(pdrv), errno);
                return RES_ERROR;
            }
            return RES_OK;
        case GET_SECTOR_COUNT:
            if (v.dataAreaLengthBytes > 0) {
                *(LBA_t*)buff = static_cast<LBA_t>(v.dataAreaLengthBytes / sectorSize);
            } else if (v.fileSize > VC_DATA_AREA_OFFSET * 2) {
                *(LBA_t*)buff = static_cast<LBA_t>((v.fileSize - VC_DATA_AREA_OFFSET * 2) / sectorSize);
            } else {
                *(LBA_t*)buff = FALLBACK_SECTOR_COUNT_UNINITIALIZED;
            }
            return RES_OK;
        case GET_SECTOR_SIZE:
            *(WORD*)buff = static_cast<WORD>(sectorSize);
            return RES_OK;
        case GET_BLOCK_SIZE:
            *(DWORD*)buff = 1;
            return RES_OK;
    }
    return RES_PARERR;
}

extern "C" DWORD get_fattime() {
    time_t now = time(nullptr);
    struct tm t{};
    localtime_r(&now, &t);
    WORD fdate = static_cast<WORD>(
        (((t.tm_year + 1900 - 1980) & 0x7F) << 9) |
        (((t.tm_mon + 1)            & 0x0F) << 5) |
        ( t.tm_mday                 & 0x1F));
    WORD ftime = static_cast<WORD>(
        ((t.tm_hour & 0x1F) << 11) |
        ((t.tm_min  & 0x3F) << 5)  |
        ((t.tm_sec / 2) & 0x1F));
    return (static_cast<DWORD>(fdate) << 16) | ftime;
}
