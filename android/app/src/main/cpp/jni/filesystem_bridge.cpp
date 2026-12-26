#include <jni.h>
#include <string>
#include <vector>
#include <mutex>
#include <shared_mutex>

#include "session_prepare.h"
#include "container_utils.h"
#include "session_guard_jni.h"
#include "volume_state.h"
#include "virtual_block_device.h"
#include "filesystems/fs_ops.h"
#include "jni_callbacks.h"

#include "jni_bridge_common.h"
#include "jni_utf8.h"
#include "jni_map.h"

static constexpr size_t MAX_CHUNK_SIZE = 64 * 1024 * 1024;  // 64 MB per JNI read/write call

extern "C" JNIEXPORT jbyteArray JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_readFileChunk(
        JNIEnv* env, jobject,
        jstring fileName, jlong offset, jint length, jint volId) {
    JNI_TRY
    if (length <= 0 || static_cast<size_t>(length) > MAX_CHUNK_SIZE) return nullptr;
    if (!requireActiveSession(volId, "readFileChunk")) {
        throwNotUnlocked(env, volId, "readFileChunk"); return nullptr;
    }
   const char* targetName = env->GetStringUTFChars(fileName, nullptr);
    jbyteArray retArray = nullptr;
    {
        std::unique_lock<std::shared_mutex> fsLock(volumes[volId].mutex);
        if (ensureMounted(volId)) {
            std::vector<uint8_t> buffer;
            if (fsReadFileChunk(volId, targetName, static_cast<uint64_t>(offset),
                                 static_cast<size_t>(length), buffer)) {
                retArray = env->NewByteArray(static_cast<jsize>(buffer.size()));
                env->SetByteArrayRegion(retArray, 0, static_cast<jsize>(buffer.size()),
                                        reinterpret_cast<jbyte*>(buffer.data()));
            }
        }
    }
    env->ReleaseStringUTFChars(fileName, targetName);
    return retArray;
    JNI_CATCH_RETURN(nullptr)
}

extern "C" JNIEXPORT jboolean JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_writeFileChunk(
        JNIEnv* env, jobject,
        jstring fileName, jlong offset, jbyteArray data, jint volId) {
    JNI_TRY

    jsize len = env->GetArrayLength(data);
    if (len < 0 || static_cast<size_t>(len) > MAX_CHUNK_SIZE) return JNI_FALSE;
    if (!requireActiveSession(volId, "writeFileChunk")) {
        throwNotUnlocked(env, volId, "writeFileChunk"); return JNI_FALSE;
    }
    if (isVolumeReadOnly(volId)) {
        throwReadOnly(env, volId, "writeFileChunk"); return JNI_FALSE;
    }
   const char* targetName = env->GetStringUTFChars(fileName, nullptr);
    jbyte* body = env->GetByteArrayElements(data, nullptr);
    bool success = false;

    std::unique_lock<std::shared_mutex> fsLock(volumes[volId].mutex);
    if (ensureMounted(volId)) {
        success = fsWriteFileChunk(volId, targetName, static_cast<uint64_t>(offset),
                                    reinterpret_cast<const uint8_t*>(body), static_cast<size_t>(len));
    }

    env->ReleaseByteArrayElements(data, body, JNI_ABORT);
    env->ReleaseStringUTFChars(fileName, targetName);
    return success ? JNI_TRUE : JNI_FALSE;

    JNI_CATCH_RETURN(JNI_FALSE)
}

extern "C" JNIEXPORT jboolean JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_writeBackFile(
        JNIEnv* env, jobject,
        jstring targetFileName, jstring sourcePath, jint volId, jint opId) {
    JNI_TRY

    if (!requireActiveSession(volId, "writeBackFile")) {
        throwNotUnlocked(env, volId, "writeBackFile"); return JNI_FALSE;
    }
    if (isVolumeReadOnly(volId)) {
        throwReadOnly(env, volId, "writeBackFile"); return JNI_FALSE;
    }
     const char* targetName = env->GetStringUTFChars(targetFileName, nullptr);
    const char* source     = env->GetStringUTFChars(sourcePath, nullptr);
    bool success = false;
    {
        std::unique_lock<std::shared_mutex> fsLock(volumes[volId].mutex);
        if (ensureMounted(volId)) {
            success = fsWriteBackFile(volId, targetName, source,
                [opId, volId, &fsLock](uint64_t bytesWritten) -> bool {
                    reportWriteBackChunkProgress(opId, bytesWritten);
                    if (isWriteBackCancelled(opId)) return false;

                    fsLock.unlock();
                    yieldContainerWriteLock(volId);
                    fsLock.lock();

                    return ensureMounted(volId);
                });
        }
    }
    env->ReleaseStringUTFChars(targetFileName, targetName);
    env->ReleaseStringUTFChars(sourcePath, source);
    return success ? JNI_TRUE : JNI_FALSE;

    JNI_CATCH_RETURN(JNI_FALSE)
}

extern "C" JNIEXPORT jboolean JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_extractFile(
        JNIEnv* env, jobject,
        jstring targetFileName, jstring destPath, jint volId, jint opId) {
    JNI_TRY

    if (!requireActiveSession(volId, "extractFile")) {
        throwNotUnlocked(env, volId, "extractFile"); return JNI_FALSE;
    }
    const char* targetName  = env->GetStringUTFChars(targetFileName, nullptr);
    const char* destination = env->GetStringUTFChars(destPath, nullptr);
    bool success = false;
    {
        std::unique_lock<std::shared_mutex> fsLock(volumes[volId].mutex);
        if (ensureMounted(volId)) {
            success = fsExtractFile(volId, targetName, destination,
                [opId, volId, &fsLock](uint64_t bytesWritten) -> bool {
                    reportExtractChunkProgress(opId, bytesWritten);
                    if (isExtractCancelled(opId)) return false;

                    fsLock.unlock();
                    yieldContainerWriteLock(volId);
                    fsLock.lock();

                    return ensureMounted(volId);
                });
        }
    }
    env->ReleaseStringUTFChars(targetFileName, targetName);
    env->ReleaseStringUTFChars(destPath, destination);
    return success ? JNI_TRUE : JNI_FALSE;

    JNI_CATCH_RETURN(JNI_FALSE)
}

extern "C" JNIEXPORT jboolean JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_copyFile(
        JNIEnv* env, jobject,
        jstring srcPath, jint srcVolId, jstring destPath, jint destVolId, jint opId) {
    JNI_TRY
    if (!requireActiveSession(srcVolId, "copyFile (src)")) {
        throwNotUnlocked(env, srcVolId, "copyFile"); return JNI_FALSE;
    }
    if (!requireActiveSession(destVolId, "copyFile (dest)")) {
        throwNotUnlocked(env, destVolId, "copyFile"); return JNI_FALSE;
    }
    if (isVolumeReadOnly(destVolId)) {
        throwReadOnly(env, destVolId, "copyFile"); return JNI_FALSE;
    }
      const char* nativeSrc = env->GetStringUTFChars(srcPath, nullptr);
    const char* nativeDest = env->GetStringUTFChars(destPath, nullptr);
    bool success = false;
    {
        const bool sameVolume = (srcVolId == destVolId);
        std::unique_lock<std::shared_mutex> destLock(volumes[destVolId].mutex, std::defer_lock);
        std::unique_lock<std::shared_mutex> srcLock(volumes[srcVolId].mutex, std::defer_lock);
        if (sameVolume) {
            destLock.lock();
        } else {
            std::lock(srcLock, destLock);
        }
        const bool srcMounted = ensureMounted(srcVolId);
        if (srcMounted && ensureMounted(destVolId)) {
            success = fsCopyFile(srcVolId, nativeSrc, destVolId, nativeDest,
                [opId, srcVolId, destVolId, sameVolume, &destLock, &srcLock]
                (uint64_t bytesWritten) -> bool {
                    reportCopyProgress(opId, bytesWritten);
                    if (isCopyCancelled(opId)) return false;

                    if (sameVolume) {
                        destLock.unlock();
                        yieldContainerCopyLocks(srcVolId, destVolId);
                        destLock.lock();
                        return ensureMounted(destVolId);
                    }

                    destLock.unlock();
                    srcLock.unlock();
                    yieldContainerCopyLocks(srcVolId, destVolId);
                    std::lock(srcLock, destLock);

                    return ensureMounted(srcVolId) && ensureMounted(destVolId);
                });
        }
    }
    env->ReleaseStringUTFChars(srcPath, nativeSrc);
    env->ReleaseStringUTFChars(destPath, nativeDest);
    return success ? JNI_TRUE : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}

extern "C" JNIEXPORT jlongArray JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_getSpaceInfo(
        JNIEnv* env, jobject, jint volId) {
    JNI_TRY

    if (!requireActiveSession(volId, "getSpaceInfo")) {
        throwNotUnlocked(env, volId, "getSpaceInfo"); return nullptr;
    }
    uint64_t totalBytes = 0, freeBytes = 0;
    {
        std::unique_lock<std::shared_mutex> fsLock(volumes[volId].mutex);
        if (ensureMounted(volId)) {
            fsGetSpaceInfo(volId, totalBytes, freeBytes);
        }
    }
    // A mounted filesystem never has zero total capacity, so 0 means the
    // query itself failed (mount/f_getfree error). Report "unknown" (null)
    // instead of [0, 0]: callers treat null as "don't block" but would
    // treat 0 free bytes as real and reject imports/copies as out of space.
    if (totalBytes == 0) return nullptr;
    jlongArray ret = env->NewLongArray(2);
    if (!ret) return nullptr;
    const jlong tmp[2] = {static_cast<jlong>(totalBytes), static_cast<jlong>(freeBytes)};
    env->SetLongArrayRegion(ret, 0, 2, tmp);
    return ret;

    JNI_CATCH_RETURN(nullptr)
}

// Vault Settings' "Vault Information" screen (native block-device formats
// only -- Cryptomator/gocryptfs/CryFS answer the equivalent Kotlin-side
// VaultBackend.getVaultInfo() instead, see ContainerEngine.getVaultInfo()).
// Most fields here come from the crypto/session layer (VolumeState), not
// the mounted filesystem, so they stay valid even for a format this app
// can unlock but whose filesystem type isn't recognized. fileSystem is the
// one exception -- it needs the volume actually mounted, which normally
// only happens lazily on first browse (see ensureMounted()'s callers), and
// Vault Settings is reachable without ever opening the file browser. So
// this does call ensureMounted() itself, best-effort: on failure (or for
// an unrecognized filesystem) fileSystem is simply left out of the map,
// same as every other field above already degrades to being absent rather
// than failing the whole call.
extern "C" JNIEXPORT jobject JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_getVaultInfo(
        JNIEnv* env, jobject, jint volId) {
    JNI_TRY

    if (!requireActiveSession(volId, "getVaultInfo")) {
        throwNotUnlocked(env, volId, "getVaultInfo"); return nullptr;
    }

    ContainerFormat format;
    bool isHidden;
    bool readOnly;
    uint64_t volumeSize;
    int cipherId;
    int hashId;
    uint32_t sectorSize;
    std::string fileSystemLabel;
    {
        std::unique_lock<std::shared_mutex> fsLock(volumes[volId].mutex);
        VolumeState& v = volumes[volId];
        format = v.containerFormat;
        isHidden = v.isHiddenVolume;
        readOnly = v.readOnly;
        volumeSize = v.dataAreaLengthBytes;
        cipherId = v.matchedCipherId;
        hashId = v.matchedHashId;
        sectorSize = v.luksSectorSize;
        if (ensureMounted(volId)) {
            fileSystemLabel = fsGetFilesystemLabel(volId);
        }
    }

    JavaMap result(env);

    result.putBool("readOnly", readOnly);
    result.putLong("volumeSizeBytes", static_cast<int64_t>(volumeSize));
    // All three formats below are block-device-backed ("file containers"),
    // so an inner filesystem is always meaningful -- unlike the folder-vault
    // formats (Cryptomator/gocryptfs/CryFS), which store individual
    // encrypted files directly and have no such thing.
    if (!fileSystemLabel.empty()) result.putString("fileSystem", fileSystemLabel);

    switch (format) {
        case ContainerFormat::kVeraCrypt:
            result.putInt("cipherId", cipherId);
            result.putInt("hashId", hashId);
            result.putBool("hiddenVolume", isHidden);
            break;
        case ContainerFormat::kLuks1:
        case ContainerFormat::kLuks2:
            result.putInt("luksVersion", format == ContainerFormat::kLuks1 ? 1 : 2);
            result.putInt("cipherId", cipherId);
            result.putInt("sectorSize", static_cast<int>(sectorSize));
            break;
        case ContainerFormat::kBitLocker:
            // This app's dislocker-backed BitLocker support (see
            // bitlocker_backend.h) doesn't parse/retain the FVE metadata's
            // cipher/version fields -- readOnly/volumeSizeBytes/fileSystem
            // above are all that's available for this format.
            break;
    }

    return result.get();

    JNI_CATCH_RETURN(nullptr)
}
