#include "container_repair.h"
#include "platform/engine_log.h"
#include <cmath>
#include <cstring>
#include <sys/stat.h>
#include <unistd.h>
#include <vector>
#include <string>
#include <shared_mutex>
#include <mutex>
#include "crypto/ve_crypto.h"
#include "container_format.h"
#include "crypto/luks_header.h"
#include "crypto/vc_header_layout.h"
#include "session/bitlocker_backend.h"
#include "session/session_prepare.h"
#include "session/volume_state.h"
#include "filesystems/ext_backend.h"
#include "filesystems/fat_repair.h"
#include "filesystems/ntfs_backend.h"
#include "containers/vhdx_image.h"
#include "containers/vhd_image.h"
#include "platform/engine_hooks.h"
#include "diskio.h"
#include "ff.h"
#include "filesystems/filesystem_paths.h"
#include "containers/container_utils.h"
#include "containers/vc_header_build.h"
#include "containers/vc_header_backup.h"
#include "io/virtual_block_device.h"

#define LOGI(...) ENGINE_LOG_INFO("VaultExplorer_C++", __VA_ARGS__)

namespace {
bool preadFully(int fd, uint64_t offset, void* buf, size_t len) {
    return pread(fd, buf, len, static_cast<off_t>(offset)) == static_cast<ssize_t>(len);
}

bool pwriteFully(int fd, uint64_t offset, const void* buf, size_t len) {
    return pwrite(fd, buf, len, static_cast<off_t>(offset)) == static_cast<ssize_t>(len);
}

double shannonEntropyBitsPerByte(const uint8_t* data, size_t len) {
    if (len == 0) return 0.0;
    uint32_t counts[256] = {0};
    for (size_t i = 0; i < len; ++i) counts[data[i]]++;
    double entropy = 0.0;
    for (uint32_t c : counts) {
        if (c == 0) continue;
        double p = static_cast<double>(c) / static_cast<double>(len);
        entropy -= p * std::log2(p);
    }
    return entropy;
}

constexpr double kMinPlausibleCiphertextEntropy = 7.0;

inline void rlog(int opId, const char* message) { reportRepairLog(opId, message); }

bool detectBitlockerAnywhereInFile(int fd, uint64_t fileSize, int opId) {
    rlog(opId, "Checking for a BitLocker signature at the start of the file...");
    if (bitlockerDetectFile(fd)) {
        rlog(opId, "BitLocker signature found.");
        return true;
    }
    if (isVhdxContainer(fd)) {
        rlog(opId, "File looks like a VHDX disk image -- checking inside it for BitLocker...");
        VhdxImage probeImg;
        if (probeImg.open(fd, false)) {
            auto vhdxReadSectors = [&probeImg](uint64_t startSector, uint32_t count, unsigned char* out) -> bool {
                return probeImg.pread(startSector * 512ULL, out, static_cast<size_t>(count) * 512ULL);
            };
            auto vhdxDetectAt = [&probeImg](uint64_t byteOffset) -> bool {
                unsigned char header[11];
                if (!probeImg.pread(byteOffset, header, sizeof(header))) return false;
                static const unsigned char kFve[] = {'-', 'F', 'V', 'E', '-', 'F', 'S', '-'};
                static const unsigned char kBtg[] = {'M', 'S', 'W', 'I', 'N', '4', '.', '1'};
                return std::memcmp(header + 3, kFve, 8) == 0 || std::memcmp(header + 3, kBtg, 8) == 0;
            };
            if (vhdxDetectAt(0)) {
                rlog(opId, "BitLocker signature found at the start of the virtual disk.");
                return true;
            }
            rlog(opId, "Scanning the VHDX's partition table for a BitLocker volume...");
            for (const auto& part : scanPartitionTable(vhdxReadSectors)) {
                if (part.sectorCount == 0) continue;
                const uint64_t partStartByte = part.startSector * 512ULL;
                const uint64_t partSizeBytes = part.sectorCount * 512ULL;
                if (partStartByte + partSizeBytes > probeImg.virtualDiskSize()) continue;
                if (vhdxDetectAt(partStartByte)) {
                    rlog(opId, "BitLocker signature found in a VHDX partition.");
                    return true;
                }
            }
        }
        return false;
    }
    const VhdDiskKind vhdKind = probeVhdDiskKind(fd, fileSize);
    if (vhdKind == VhdDiskKind::kDynamic || vhdKind == VhdDiskKind::kDifferencing) {
        rlog(opId, "File looks like a dynamic/differencing VHD disk image -- checking inside it for BitLocker...");
        VhdImage probeImg;
        if (probeImg.open(fd, fileSize, false)) {
            auto vhdReadSectors = [&probeImg](uint64_t startSector, uint32_t count, unsigned char* out) -> bool {
                return probeImg.pread(startSector * 512ULL, out, static_cast<size_t>(count) * 512ULL);
            };
            auto vhdDetectAt = [&probeImg](uint64_t byteOffset) -> bool {
                unsigned char header[11];
                if (!probeImg.pread(byteOffset, header, sizeof(header))) return false;
                static const unsigned char kFve[] = {'-', 'F', 'V', 'E', '-', 'F', 'S', '-'};
                static const unsigned char kBtg[] = {'M', 'S', 'W', 'I', 'N', '4', '.', '1'};
                return std::memcmp(header + 3, kFve, 8) == 0 || std::memcmp(header + 3, kBtg, 8) == 0;
            };
            if (vhdDetectAt(0)) {
                rlog(opId, "BitLocker signature found at the start of the virtual disk.");
                return true;
            }
            rlog(opId, "Scanning the VHD's partition table for a BitLocker volume...");
            for (const auto& part : scanPartitionTable(vhdReadSectors)) {
                if (part.sectorCount == 0) continue;
                const uint64_t partStartByte = part.startSector * 512ULL;
                const uint64_t partSizeBytes = part.sectorCount * 512ULL;
                if (partStartByte + partSizeBytes > probeImg.virtualDiskSize()) continue;
                if (vhdDetectAt(partStartByte)) {
                    rlog(opId, "BitLocker signature found in a VHD partition.");
                    return true;
                }
            }
        }
        return false;
    }
    rlog(opId, "Scanning the file's own partition table for a BitLocker volume...");
    const uint64_t usableBytes = usableFileBytesExcludingVhdFooter(fd, fileSize);
    auto fileReadSectors = [fd, usableBytes](uint64_t startSector, uint32_t count, unsigned char* out) -> bool {
        const uint64_t byteOffset = startSector * 512ULL;
        const uint64_t byteLen = static_cast<uint64_t>(count) * 512ULL;
        if (byteOffset + byteLen > usableBytes) return false;
        return pread(fd, out, byteLen, static_cast<off_t>(byteOffset)) == static_cast<ssize_t>(byteLen);
    };
    for (const auto& part : scanPartitionTable(fileReadSectors)) {
        if (part.sectorCount == 0) continue;
        const uint64_t partStartByte = part.startSector * 512ULL;
        const uint64_t partSizeBytes = part.sectorCount * 512ULL;
        if (partStartByte + partSizeBytes > usableBytes) continue;
        if (bitlockerDetectFile(fd, partStartByte)) {
            rlog(opId, "BitLocker signature found in a disk partition.");
            return true;
        }
    }
    rlog(opId, "No BitLocker signature found anywhere in the file.");
    return false;
}

RepairDiagnosisCode diagnoseLuks1(int fd, uint64_t fileSize, int opId) {
    rlog(opId, "LUKS1 container detected -- checking header fields for sane values...");
    Luks1Phdr phdr{};
    if (!preadFully(fd, 0, &phdr, sizeof(phdr))) return RepairDiagnosisCode::kHeaderCorrupted;
    if (std::memcmp(phdr.magic, LUKS_MAGIC, 6) != 0) return RepairDiagnosisCode::kHeaderCorrupted;
    auto readBE32 = [](const uint8_t* p) {
        return (uint32_t(p[0]) << 24) | (uint32_t(p[1]) << 16) | (uint32_t(p[2]) << 8) | p[3];
    };
    const uint32_t keyBytes = readBE32(reinterpret_cast<const uint8_t*>(&phdr.keyBytes));
    const uint32_t payloadOffsetSectors = readBE32(reinterpret_cast<const uint8_t*>(&phdr.payloadOffset));
    const uint32_t mkDigestIter = readBE32(reinterpret_cast<const uint8_t*>(&phdr.mkDigestIter));
    const uint64_t payloadOffsetBytes = static_cast<uint64_t>(payloadOffsetSectors) * 512;
    const bool keyBytesSane = keyBytes == 16 || keyBytes == 32 || keyBytes == 64;
    const bool payloadOffsetSane = payloadOffsetSectors > 0 && payloadOffsetBytes < fileSize;
    const bool iterationsSane = mkDigestIter > 0;
    rlog(opId, keyBytesSane ? "Key size field looks sane." : "Key size field looks wrong.");
    rlog(opId, payloadOffsetSane ? "Payload offset field looks sane." : "Payload offset field looks wrong.");
    rlog(opId, iterationsSane ? "Key-derivation iteration count looks sane." : "Key-derivation iteration count looks wrong.");
    return (keyBytesSane && payloadOffsetSane && iterationsSane)
               ? RepairDiagnosisCode::kHealthy
               : RepairDiagnosisCode::kHeaderCorrupted;
}

RepairDiagnosisCode diagnoseVeraCrypt(int fd, uint64_t fileSize, int opId) {
    rlog(opId, "No LUKS or BitLocker signature -- treating as a VeraCrypt/TrueCrypt container.");
    if (fileSize < TC_VOLUME_HEADER_GROUP_SIZE + VC_SUPPORTED_SECTOR_SIZE) {
        rlog(opId, "File is too small to hold a valid header -- flagging as corrupted.");
        return RepairDiagnosisCode::kHeaderCorrupted;
    }
    uint8_t primary[VC_FULL_HEADER_SIZE];
    if (!preadFully(fd, 0, primary, sizeof(primary))) return RepairDiagnosisCode::kHeaderCorrupted;
    rlog(opId, "Measuring the entropy of the primary header (a genuine encrypted header reads as near-random)...");
    const double entropy = shannonEntropyBitsPerByte(primary, sizeof(primary));
    char entropyMsg[96];
    std::snprintf(entropyMsg, sizeof(entropyMsg), "Primary header entropy: %.2f bits/byte (out of 8.00).", entropy);
    rlog(opId, entropyMsg);
    return entropy >= kMinPlausibleCiphertextEntropy ? RepairDiagnosisCode::kHealthy
                                                      : RepairDiagnosisCode::kHeaderCorrupted;
}
}

namespace {
// A LUKS2 secondary header whose primary no longer even carries the magic (a
// partitioning tool wiping the first sectors). Only looked for inside the first
// 128 KiB, the range a VeraCrypt volume overwrites with its own header group,
// so leftovers of an earlier container cannot claim a VeraCrypt file.
bool hasOrphanedLuks2Backup(int fd) {
    LuksByteReader reader = [fd](uint64_t offset, void* outData, size_t len) -> bool {
        return offset + len <= TC_VOLUME_HEADER_GROUP_SIZE && preadFully(fd, offset, outData, len);
    };
    bool primaryValid = false, secondaryValid = false;
    return luks2CheckHeaderIntegrity(reader, primaryValid, secondaryValid) && !primaryValid && secondaryValid;
}

RepairDiagnosisCode diagnoseUnmountedContainerFileImpl(int fd, ContainerFormat& outFormat, bool& outFormatKnown,
                                                         int opId) {
    outFormatKnown = false;
    if (fd < 0) return RepairDiagnosisCode::kHeaderCorrupted;
    struct stat st{};
    if (fstat(fd, &st) != 0 || st.st_size <= 0) {
        rlog(opId, "Could not stat the file, or it's empty -- flagging as corrupted.");
        return RepairDiagnosisCode::kHeaderCorrupted;
    }
    const uint64_t fileSize = static_cast<uint64_t>(st.st_size);
    uint8_t magicProbe[6];
    if (!preadFully(fd, 0, magicProbe, sizeof(magicProbe))) {
        rlog(opId, "Could not read the first few bytes of the file -- flagging as corrupted.");
        return RepairDiagnosisCode::kHeaderCorrupted;
    }
    if (isLuksContainer(magicProbe, sizeof(magicProbe))) {
        uint8_t versionBuf[2];
        if (!preadFully(fd, 6, versionBuf, sizeof(versionBuf))) {
            rlog(opId, "LUKS magic found, but the version field couldn't be read -- flagging as corrupted.");
            return RepairDiagnosisCode::kHeaderCorrupted;
        }
        const uint16_t version = (uint16_t(versionBuf[0]) << 8) | versionBuf[1];
        if (version == 1) {
            outFormat = ContainerFormat::kLuks1;
            outFormatKnown = true;
            return diagnoseLuks1(fd, fileSize, opId);
        }
        if (version == 2) {
            outFormat = ContainerFormat::kLuks2;
            outFormatKnown = true;
            rlog(opId, "LUKS2 container detected -- checking primary and secondary header checksums...");
            LuksByteReader reader = [fd](uint64_t offset, void* outData, size_t len) -> bool {
                return preadFully(fd, offset, outData, len);
            };
            bool primaryValid = false, secondaryValid = false;
            if (!luks2CheckHeaderIntegrity(reader, primaryValid, secondaryValid)) {
                rlog(opId, "Could not read the LUKS2 headers -- flagging as corrupted.");
                return RepairDiagnosisCode::kHeaderCorrupted;
            }
            rlog(opId, primaryValid ? "Primary header checksum is valid." : "Primary header checksum is invalid.");
            rlog(opId, secondaryValid ? "Secondary (backup) header checksum is valid."
                                       : "Secondary (backup) header checksum is invalid.");
            return primaryValid ? RepairDiagnosisCode::kHealthy : RepairDiagnosisCode::kHeaderCorrupted;
        }
        rlog(opId, "LUKS magic found, but the version number isn't one this tool recognizes.");
        outFormatKnown = true;
        outFormat = ContainerFormat::kLuks2;
        return RepairDiagnosisCode::kHeaderCorrupted;
    }
    if (detectBitlockerAnywhereInFile(fd, fileSize, opId)) {
        outFormat = ContainerFormat::kBitLocker;
        outFormatKnown = true;
        return RepairDiagnosisCode::kHealthy;
    }
    if (hasOrphanedLuks2Backup(fd)) {
        rlog(opId, "The LUKS2 primary header is gone, but its backup copy is intact and can be restored.");
        outFormat = ContainerFormat::kLuks2;
        outFormatKnown = true;
        return RepairDiagnosisCode::kHeaderCorrupted;
    }
    outFormat = ContainerFormat::kVeraCrypt;
    outFormatKnown = true;
    return diagnoseVeraCrypt(fd, fileSize, opId);
}
}

bool repairFormatNeedsPasswordForRestore(ContainerFormat format) {
    return format == ContainerFormat::kVeraCrypt;
}

RepairDiagnosisCode diagnoseUnmountedContainerFile(int fd, ContainerFormat& outFormat, bool& outFormatKnown,
                                                    int logOpId) {
    RepairDiagnosisCode code = diagnoseUnmountedContainerFileImpl(fd, outFormat, outFormatKnown, logOpId);
    if (fd >= 0) close(fd);
    return code;
}

namespace {
bool restoreLuks2BackupHeaderUnmountedImpl(int fd, int opId) {
    if (fd < 0) return false;
    rlog(opId, "Reading the secondary (backup) header...");
    LuksByteReader reader = [fd](uint64_t offset, void* outData, size_t len) -> bool {
        return preadFully(fd, offset, outData, len);
    };
    LuksByteWriter writer = [fd](uint64_t offset, const void* data, size_t len) -> bool {
        return pwriteFully(fd, offset, data, len);
    };
    rlog(opId, "Verifying the backup header's checksum before trusting it...");
    const bool restored = luks2RestoreHeaderFromBackup(reader, writer) && fsync(fd) == 0;
    rlog(opId, restored ? "Backup header verified -- primary header overwritten from it."
                         : "Backup header did not verify either -- nothing safe to restore from.");
    return restored;
}

VeraCryptRestoreResult restoreVeraCryptBackupHeaderUnmountedImpl(
    int fd, const uint8_t* password, size_t passwordLen, int pim, int cipherId, int hashId, int opId) {
    if (fd < 0 || !password || passwordLen == 0) return VeraCryptRestoreResult::kIoError;
    struct stat st{};
    if (fstat(fd, &st) != 0 || st.st_size <= 0) return VeraCryptRestoreResult::kIoError;
    const uint64_t fileSize = static_cast<uint64_t>(st.st_size);
    if (fileSize < TC_VOLUME_HEADER_GROUP_SIZE + VC_FULL_HEADER_SIZE) {
        rlog(opId, "File is too small to hold a backup header group -- nothing to restore from.");
        return VeraCryptRestoreResult::kIoError;
    }
    struct Slot { uint64_t primaryOffset; uint64_t backupOffset; };
    const uint64_t backupGroupOffset = fileSize - TC_VOLUME_HEADER_GROUP_SIZE;
    const Slot slots[2] = {
        {0, backupGroupOffset},
        {TC_HIDDEN_VOLUME_HEADER_OFFSET, backupGroupOffset + TC_HIDDEN_VOLUME_HEADER_OFFSET},
    };
    rlog(opId, "Checking whether the primary header already decrypts fine (nothing to fix if so)...");
    bool anyPrimaryAlreadyHealthy = false;
    for (const Slot& slot : slots) {
        uint8_t primarySector[VC_FULL_HEADER_SIZE];
        if (preadFully(fd, slot.primaryOffset, primarySector, sizeof(primarySector))) {
            unsigned char keyMaterial[192];
            unsigned char decryptedHeader[VC_HEADER_BODY_SIZE];
            CascadeId matchedCipher;
            HashId matchedHash;
            ParsedHeaderFields fields;
            if (deriveAndValidateHeader(primarySector, password, passwordLen, pim, cipherId, hashId,
                                         keyMaterial, decryptedHeader, matchedCipher, matchedHash, fields)) {
                vecrypto::zeroize(keyMaterial, sizeof(keyMaterial));
                vecrypto::zeroize(decryptedHeader, sizeof(decryptedHeader));
                anyPrimaryAlreadyHealthy = true;
            }
        }
    }
    if (anyPrimaryAlreadyHealthy) {
        rlog(opId, "Primary header already decrypts fine -- nothing to restore.");
        return VeraCryptRestoreResult::kAlreadyHealthy;
    }
    rlog(opId, "Primary header doesn't verify -- trying the backup header slot(s)...");
    for (const Slot& slot : slots) {
        uint8_t backupSector[VC_FULL_HEADER_SIZE];
        if (!preadFully(fd, slot.backupOffset, backupSector, sizeof(backupSector))) {
            rlog(opId, "Could not read a backup header slot -- skipping it.");
            continue;
        }
        unsigned char keyMaterial[192];
        unsigned char decryptedHeader[VC_HEADER_BODY_SIZE];
        CascadeId matchedCipher;
        HashId matchedHash;
        ParsedHeaderFields fields;
        const bool verified = deriveAndValidateHeader(backupSector, password, passwordLen, pim, cipherId, hashId,
                                                        keyMaterial, decryptedHeader, matchedCipher, matchedHash,
                                                        fields);
        vecrypto::zeroize(keyMaterial, sizeof(keyMaterial));
        if (!verified) {
            vecrypto::zeroize(decryptedHeader, sizeof(decryptedHeader));
            rlog(opId, "Backup header slot didn't decrypt/verify under this password -- trying the next slot.");
            continue;
        }
        rlog(opId, "Backup header decrypted and CRC-validated -- it's genuine. Re-encrypting it under a fresh salt and overwriting the primary header...");
        // Upstream re-encrypts the restored header under a new salt rather than
        // copying the backup sector, so primary and backup never end up as
        // byte-identical copies (see vc_header_build.h).
        unsigned char restoredSector[VC_FULL_HEADER_SIZE];
        const bool rebuilt = vcBuildFreshlySaltedHeaderSector(
            decryptedHeader, matchedCipher, matchedHash, password, passwordLen, clampPim(pim), restoredSector);
        vecrypto::zeroize(decryptedHeader, sizeof(decryptedHeader));
        if (!rebuilt) {
            vecrypto::zeroize(backupSector, sizeof(backupSector));
            rlog(opId, "Re-encrypting the restored header failed.");
            return VeraCryptRestoreResult::kIoError;
        }
        if (!pwriteFully(fd, slot.primaryOffset, restoredSector, sizeof(restoredSector)) || fsync(fd) != 0) {
            vecrypto::zeroize(backupSector, sizeof(backupSector));
            vecrypto::zeroize(restoredSector, sizeof(restoredSector));
            rlog(opId, "Writing the restored primary header failed (I/O error).");
            return VeraCryptRestoreResult::kIoError;
        }
        vecrypto::zeroize(backupSector, sizeof(backupSector));
        vecrypto::zeroize(restoredSector, sizeof(restoredSector));
        LOGI("restoreVeraCryptBackupHeaderUnmounted: primary header restored from backup at slot offset %llu",
             static_cast<unsigned long long>(slot.primaryOffset));
        rlog(opId, "Primary header restored from the verified backup.");
        return VeraCryptRestoreResult::kSuccess;
    }
    rlog(opId, "No backup header slot verified under this password.");
    return VeraCryptRestoreResult::kPasswordIncorrect;
}
}

bool restoreLuks2BackupHeaderUnmounted(int fd, int logOpId) {
    bool ok = restoreLuks2BackupHeaderUnmountedImpl(fd, logOpId);
    if (fd >= 0) close(fd);
    return ok;
}

VeraCryptRestoreResult restoreVeraCryptBackupHeaderUnmounted(
    int fd, const uint8_t* password, size_t passwordLen, int pim, int cipherId, int hashId, int logOpId) {
    VeraCryptRestoreResult result =
        restoreVeraCryptBackupHeaderUnmountedImpl(fd, password, passwordLen, pim, cipherId, hashId, logOpId);
    if (fd >= 0) close(fd);
    return result;
}

// ── Header Backup / Restore (Header Exporter tool) ─────────────────────

namespace {
// Same detection this file's own diagnoseUnmountedContainerFileImpl runs
// (LUKS magic+version, else BitLocker-or-VeraCrypt), factored out
// separately rather than reused directly because that function always
// closes its fd and always runs a full diagnosis pass -- this caller needs
// neither (it keeps reading the same fd afterward, and a diagnosis verdict
// isn't the question here, just the format).
bool detectFormatForHeaderBackup(int fd, uint64_t fileSize, ContainerFormat& outFormat, int opId) {
    uint8_t magicProbe[6];
    if (!preadFully(fd, 0, magicProbe, sizeof(magicProbe))) return false;
    if (isLuksContainer(magicProbe, sizeof(magicProbe))) {
        uint8_t versionBuf[2];
        if (!preadFully(fd, 6, versionBuf, sizeof(versionBuf))) return false;
        const uint16_t version = (uint16_t(versionBuf[0]) << 8) | versionBuf[1];
        if (version == 1) { outFormat = ContainerFormat::kLuks1; return true; }
        if (version == 2) { outFormat = ContainerFormat::kLuks2; return true; }
        return false; // LUKS magic but an unrecognized version -- not safe to size a region for.
    }
    if (detectBitlockerAnywhereInFile(fd, fileSize, opId)) {
        outFormat = ContainerFormat::kBitLocker;
        return true;
    }
    outFormat = ContainerFormat::kVeraCrypt;
    return true;
}

// See luks2DataSegmentOffset's doc comment in luks_header.h for the LUKS2
// case; LUKS1's payloadOffset field plays the exact same role and is read
// the same way diagnoseLuks1 above already reads it.
bool regionLengthForFormat(int fd, uint64_t fileSize, ContainerFormat format, uint64_t& outLength, int opId) {
    switch (format) {
        case ContainerFormat::kVeraCrypt: {
            outLength = TC_VOLUME_HEADER_GROUP_SIZE;
            return fileSize >= outLength;
        }
        case ContainerFormat::kLuks1: {
            Luks1Phdr phdr{};
            if (!preadFully(fd, 0, &phdr, sizeof(phdr))) return false;
            auto readBE32 = [](const uint8_t* p) {
                return (uint32_t(p[0]) << 24) | (uint32_t(p[1]) << 16) | (uint32_t(p[2]) << 8) | p[3];
            };
            const uint32_t payloadOffsetSectors = readBE32(reinterpret_cast<const uint8_t*>(&phdr.payloadOffset));
            outLength = static_cast<uint64_t>(payloadOffsetSectors) * 512;
            return outLength > 0 && outLength <= fileSize;
        }
        case ContainerFormat::kLuks2: {
            LuksByteReader reader = [fd](uint64_t offset, void* outData, size_t len) -> bool {
                return preadFully(fd, offset, outData, len);
            };
            return luks2DataSegmentOffset(reader, outLength) && outLength <= fileSize;
        }
        default:
            return false;
    }
}

// LUKS1 has no on-disk checksum to lean on (see luks_header.h's doc
// comment for luks2CheckHeaderIntegrity), so field sanity -- the same
// checks diagnoseLuks1 runs against a live container -- is the strongest
// available check against a backup payload that was never a genuine LUKS1
// header at all. [payloadLen] must equal the declared payload offset
// exactly (not merely fit under it) since the payload *is* defined as
// [0, payloadOffsetBytes) -- a real one always matches itself exactly.
bool luks1PayloadFieldsSane(const uint8_t* payload, size_t payloadLen) {
    if (payloadLen < sizeof(Luks1Phdr)) return false;
    Luks1Phdr phdr{};
    std::memcpy(&phdr, payload, sizeof(phdr));
    if (std::memcmp(phdr.magic, LUKS_MAGIC, 6) != 0) return false;
    auto readBE32 = [](const uint8_t* p) {
        return (uint32_t(p[0]) << 24) | (uint32_t(p[1]) << 16) | (uint32_t(p[2]) << 8) | p[3];
    };
    const uint32_t keyBytes = readBE32(reinterpret_cast<const uint8_t*>(&phdr.keyBytes));
    const uint32_t payloadOffsetSectors = readBE32(reinterpret_cast<const uint8_t*>(&phdr.payloadOffset));
    const uint32_t mkDigestIter = readBE32(reinterpret_cast<const uint8_t*>(&phdr.mkDigestIter));
    const uint64_t payloadOffsetBytes = static_cast<uint64_t>(payloadOffsetSectors) * 512;
    const bool keyBytesSane = keyBytes == 16 || keyBytes == 32 || keyBytes == 64;
    const bool payloadOffsetSane = payloadOffsetBytes == static_cast<uint64_t>(payloadLen);
    return keyBytesSane && payloadOffsetSane && mkDigestIter > 0;
}

HeaderExportResult exportContainerHeaderRegionImpl(int fd, ContainerFormat& outFormat,
                                                     std::vector<uint8_t>& outPayload, int opId) {
    outPayload.clear();
    if (fd < 0) return HeaderExportResult::kIoError;
    struct stat st{};
    if (fstat(fd, &st) != 0 || st.st_size <= 0) {
        rlog(opId, "Could not stat the file, or it's empty.");
        return HeaderExportResult::kIoError;
    }
    const uint64_t fileSize = static_cast<uint64_t>(st.st_size);

    ContainerFormat format;
    if (!detectFormatForHeaderBackup(fd, fileSize, format, opId)) {
        rlog(opId, "Doesn't look like a container this app recognizes.");
        return HeaderExportResult::kUnrecognizedFile;
    }
    outFormat = format;
    if (format == ContainerFormat::kBitLocker || format == ContainerFormat::kPlain) {
        rlog(opId, "This container format doesn't support header backup.");
        return HeaderExportResult::kUnsupportedFormat;
    }

    uint64_t regionLength = 0;
    if (!regionLengthForFormat(fd, fileSize, format, regionLength, opId)) {
        rlog(opId, "Couldn't determine the header region -- run Check & Repair first.");
        return HeaderExportResult::kHeaderUnreadable;
    }

    char sizeMsg[96];
    std::snprintf(sizeMsg, sizeof(sizeMsg), "Reading %llu header bytes...",
                  static_cast<unsigned long long>(regionLength));
    rlog(opId, sizeMsg);
    outPayload.resize(static_cast<size_t>(regionLength));
    if (!preadFully(fd, 0, outPayload.data(), outPayload.size())) {
        rlog(opId, "Reading the header region failed (I/O error).");
        outPayload.clear();
        return HeaderExportResult::kIoError;
    }
    rlog(opId, "Header region read successfully.");
    return HeaderExportResult::kSuccess;
}

HeaderRestoreResult restoreContainerHeaderRegionImpl(
    int fd, ContainerFormat format, const uint8_t* payload, size_t payloadLen,
    const uint8_t* password, size_t passwordLen, int pim, int cipherId, int hashId, int opId,
    bool* outWasHiddenVolume) {
    if (outWasHiddenVolume) *outWasHiddenVolume = false;
    if (fd < 0) return HeaderRestoreResult::kIoError;
    if (!payload || payloadLen == 0) return HeaderRestoreResult::kBackupInvalid;

    struct stat st{};
    if (fstat(fd, &st) != 0 || static_cast<uint64_t>(st.st_size) < payloadLen) {
        rlog(opId, "The selected container is smaller than the backup header -- wrong file?");
        return HeaderRestoreResult::kSizeMismatch;
    }

    switch (format) {
        case ContainerFormat::kLuks1: {
            rlog(opId, "Checking the backup's LUKS1 header fields before restoring...");
            if (!luks1PayloadFieldsSane(payload, payloadLen)) {
                rlog(opId, "This doesn't look like a genuine LUKS1 header backup for this container.");
                return HeaderRestoreResult::kBackupInvalid;
            }
            rlog(opId, "Backup header fields look sane.");
            break;
        }
        case ContainerFormat::kLuks2: {
            rlog(opId, "Verifying the backup's LUKS2 header checksum before restoring...");
            LuksByteReader payloadReader = [payload, payloadLen](uint64_t offset, void* outData, size_t len) -> bool {
                if (offset + len > payloadLen) return false;
                std::memcpy(outData, payload + offset, len);
                return true;
            };
            bool primaryValid = false, secondaryValid = false;
            if (!luks2CheckHeaderIntegrity(payloadReader, primaryValid, secondaryValid) ||
                (!primaryValid && !secondaryValid)) {
                rlog(opId, "Neither header copy in the backup verifies -- refusing to restore from it.");
                return HeaderRestoreResult::kBackupInvalid;
            }
            rlog(opId, "Backup header checksum verified.");
            break;
        }
        case ContainerFormat::kVeraCrypt: {
            rlog(opId, "Decrypting the backup's header to verify it before restoring...");
            if (!password || passwordLen == 0) return HeaderRestoreResult::kPasswordIncorrect;
            if (payloadLen < VC_FULL_HEADER_SIZE) return HeaderRestoreResult::kBackupInvalid;

            // exportContainerHeaderRegion always captures the *full*
            // TC_VOLUME_HEADER_GROUP_SIZE -- the standard-volume header
            // slot at offset 0, followed by the hidden-volume slot at
            // TC_HIDDEN_VOLUME_HEADER_OFFSET -- unconditionally, whether or
            // not this container actually has a hidden volume (the whole
            // point of plausible deniability is that the file never says
            // either way). So a password that only unlocks a hidden volume
            // must still be accepted here rather than rejected as
            // "incorrect" just because it doesn't match the standard slot.
            // Standard slot is tried first (the common case, and cheaper
            // to fail fast on for hidden-less containers); the hidden slot
            // is only attempted if the payload is actually large enough to
            // contain one (a hand-made/legacy backup might only cover the
            // standard 64 KiB).
            const uint64_t candidateOffsets[] = {
                0,
                TC_HIDDEN_VOLUME_HEADER_OFFSET,
            };
            bool verified = false;
            bool verifiedAsHidden = false;
            unsigned char keyMaterial[192];
            unsigned char decryptedHeader[VC_HEADER_BODY_SIZE];
            CascadeId matchedCipher{};
            HashId matchedHash{};
            ParsedHeaderFields fields;
            for (uint64_t slotOffset : candidateOffsets) {
                if (slotOffset != 0 && payloadLen < slotOffset + VC_FULL_HEADER_SIZE) {
                    rlog(opId, "Backup doesn't include a hidden-volume header slot -- skipping it.");
                    continue;
                }
                const bool slotVerified = deriveAndValidateHeader(
                    payload + slotOffset, password, passwordLen, pim, cipherId, hashId,
                    keyMaterial, decryptedHeader, matchedCipher, matchedHash, fields);
                vecrypto::zeroize(keyMaterial, sizeof(keyMaterial));
                if (slotVerified) {
                    verified = true;
                    verifiedAsHidden = fields.isHiddenVolume();
                    break;
                }
                rlog(opId, slotOffset == 0
                               ? "Standard-volume header slot didn't decrypt/verify under this password -- "
                                 "trying the hidden-volume slot..."
                               : "Hidden-volume header slot didn't decrypt/verify under this password either.");
            }
            if (!verified) {
                vecrypto::zeroize(decryptedHeader, sizeof(decryptedHeader));
                rlog(opId, "Backup header didn't decrypt/verify under this password.");
                return HeaderRestoreResult::kPasswordIncorrect;
            }
            rlog(opId, verifiedAsHidden
                           ? "Backup header decrypted and CRC-validated as a genuine hidden volume header."
                           : "Backup header decrypted and CRC-validated as a genuine standard volume header.");
            if (outWasHiddenVolume) *outWasHiddenVolume = verifiedAsHidden;
            // Desktop VeraCrypt semantics (see containers/vc_header_backup.h): write back ONLY the header
            // that decrypted -- the standard-volume slot or the hidden-volume slot, never both, so a
            // restore cannot clobber the other volume's header -- each under its own fresh salt, plus
            // the embedded backup copy of that header at the end of the container.
            rlog(opId, "Re-encrypting the header under fresh salts and writing it plus its embedded backup copy...");
            const VcRestoreApplyResult applied = vcApplyRestoredHeader(
                decryptedHeader, matchedCipher, matchedHash, password, passwordLen, pim,
                verifiedAsHidden, static_cast<uint64_t>(st.st_size),
                [fd](uint64_t off, const unsigned char* data, size_t len) { return pwriteFully(fd, off, data, len); });
            vecrypto::zeroize(decryptedHeader, sizeof(decryptedHeader));
            if (applied == VcRestoreApplyResult::kOk) {
                fsync(fd);
                rlog(opId, "Header restored from the backup file.");
                return HeaderRestoreResult::kSuccess;
            }
            rlog(opId, applied == VcRestoreApplyResult::kVulnerableKey
                           ? "The backup's master key is vulnerable (identical XTS keys) -- refusing to restore it."
                           : "Writing the restored header failed.");
            return applied == VcRestoreApplyResult::kVulnerableKey ? HeaderRestoreResult::kBackupInvalid
                 : applied == VcRestoreApplyResult::kContainerTooSmall ? HeaderRestoreResult::kSizeMismatch
                 : HeaderRestoreResult::kIoError;
        }
        default:
            rlog(opId, "This container format doesn't support header restore.");
            return HeaderRestoreResult::kBackupInvalid;
    }

    rlog(opId, "Overwriting the container's header region with the verified backup...");
    if (!pwriteFully(fd, 0, payload, payloadLen)) {
        rlog(opId, "Writing the restored header failed (I/O error).");
        return HeaderRestoreResult::kIoError;
    }
    rlog(opId, "Header restored from the backup file.");
    return HeaderRestoreResult::kSuccess;
}
}

HeaderExportResult exportContainerHeaderRegion(int fd, ContainerFormat& outFormat,
                                                std::vector<uint8_t>& outPayload, int logOpId) {
    HeaderExportResult result = exportContainerHeaderRegionImpl(fd, outFormat, outPayload, logOpId);
    if (fd >= 0) close(fd);
    return result;
}

HeaderRestoreResult restoreContainerHeaderRegion(
    int fd, ContainerFormat format, const uint8_t* payload, size_t payloadLen,
    const uint8_t* password, size_t passwordLen, int pim, int cipherId, int hashId, int logOpId,
    bool* outWasHiddenVolume) {
    HeaderRestoreResult result = restoreContainerHeaderRegionImpl(
        fd, format, payload, payloadLen, password, passwordLen, pim, cipherId, hashId, logOpId,
        outWasHiddenVolume);
    if (fd >= 0) close(fd);
    return result;
}

// ── Mounted-volume diagnosis & repair ───────────────────────────────────
//
// The rule, implemented per filesystem (filesystems/fs_repair.h): repair never
// removes a name and never frees what it cannot prove unused.
namespace {
FsHealth checkOrRepair(int volId, bool repair, const FsRepairLog& log) {
    VolumeState& v = volumes[volId];
    switch (v.fsType) {
        case VolumeState::FS_EXT: return repair ? extRepairVolume(volId, log) : extCheckVolume(volId, log);
        case VolumeState::FS_NTFS: return repair ? ntfsRepairVolume(volId, log) : ntfsCheckVolume(volId, log);
        case VolumeState::FS_FATFS:
            return repair ? fatRepairVolume(&v.fatfs, drivePaths[volId], log)
                          : fatCheckVolume(&v.fatfs, drivePaths[volId], log);
        default: return FsHealth::kNeedsExternalTool;
    }
}
}  // namespace

RepairDiagnosisCode diagnoseMountedVolumeFilesystem(int volId, int logOpId) {
    if (volId < 0 || volId >= FF_VOLUMES) return RepairDiagnosisCode::kHealthy;
    VolumeState& v = volumes[volId];
    // Held for the whole scan: a write halfway through would look like damage.
    std::unique_lock<std::shared_mutex> lock(v.mutex);
    if (!v.dataCtxInitialized) return RepairDiagnosisCode::kHealthy;  // locked meanwhile
    if (!ensureMounted(volId)) {
        rlog(logOpId, "The filesystem cannot be mounted. Nothing here can repair that without risking your data.");
        return RepairDiagnosisCode::kFilesystemDirty;
    }
    const FsRepairLog log = [logOpId](const std::string& line) { rlog(logOpId, line.c_str()); };
    rlog(logOpId, "Checking the filesystem (read-only)...");
    const FsHealth health = checkOrRepair(volId, false, log);
    if (health == FsHealth::kClean) rlog(logOpId, "No problems found.");
    return health == FsHealth::kClean ? RepairDiagnosisCode::kHealthy : RepairDiagnosisCode::kFilesystemDirty;
}

bool runMountedVolumeFilesystemCheck(int volId, int logOpId) {
    if (volId < 0 || volId >= FF_VOLUMES) return false;
    VolumeState& v = volumes[volId];
    std::unique_lock<std::shared_mutex> lock(v.mutex);
    if (!v.dataCtxInitialized || !ensureMounted(volId)) {
        rlog(logOpId, "Nothing was changed: the filesystem cannot be mounted.");
        return false;
    }
    if (v.readOnly) {
        rlog(logOpId, "Nothing was changed: the volume is open read-only.");
        return false;
    }
    // A file being written has clusters no name points at yet; repair would take them for lost data.
    if (!v.openStreams.empty() || !v.openNtfsStreams.empty() || !v.openExtStreams.empty()) {
        rlog(logOpId, "Nothing was changed: close the open files of this volume first.");
        return false;
    }
    const FsRepairLog log = [logOpId](const std::string& line) { rlog(logOpId, line.c_str()); };
    rlog(logOpId, "Repairing. Nothing is deleted...");
    const FsHealth health = checkOrRepair(volId, true, log);
    if (health == FsHealth::kClean) rlog(logOpId, "The filesystem is consistent.");
    return health == FsHealth::kClean;
}
