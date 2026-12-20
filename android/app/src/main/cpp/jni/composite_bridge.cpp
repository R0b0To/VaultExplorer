#include <jni.h>
#include <vector>
#include <string>
#include <algorithm>
#include <android/log.h>
#include "containers/carrier_profiler.h"
#include "containers/composite_block_device.h"
#include "containers/composite_map.h"
#include "containers/container_create_composite.h"
#include "session_guard_jni.h"
#include "session/volume_state.h"
#include "virtual_block_device.h"
#include "filesystems/fs_ops.h"
#include "jni_bridge_common.h"
#include "jni_map.h"
#include "session/session_prepare.h"

#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, "VaultExplorer_Composite", __VA_ARGS__)

namespace {
std::vector<CarrierTarget> parseCarrierTargets(
    JNIEnv* env, jobjectArray carrierPaths, jintArray carrierFds
) {
    std::vector<CarrierTarget> targets;
    jsize count = 0;
    if (carrierPaths) count = env->GetArrayLength(carrierPaths);
    else if (carrierFds) count = env->GetArrayLength(carrierFds);
    if (count <= 0) return targets;

    jint* fds = carrierFds ? env->GetIntArrayElements(carrierFds, nullptr) : nullptr;
    for (jsize i = 0; i < count; ++i) {
        CarrierTarget t;
        if (fds) t.fd = fds[i];
        t.inputIndex = static_cast<uint32_t>(i);
        if (carrierPaths) {
            jstring jstr = static_cast<jstring>(env->GetObjectArrayElement(carrierPaths, i));
            if (jstr) {
                const char* utf = env->GetStringUTFChars(jstr, nullptr);
                t.path = utf ? utf : "";
                env->ReleaseStringUTFChars(jstr, utf);
                env->DeleteLocalRef(jstr);
            }
        }
        if (t.fd >= 0) {
            t.closeOnDestruct = true;
        }
        targets.push_back(t);
    }
    if (fds) env->ReleaseIntArrayElements(carrierFds, fds, JNI_ABORT);
    return targets;
}
}

extern "C" JNIEXPORT jobject JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_profileCarriersNative(
    JNIEnv* env, jobject, jobjectArray carrierPaths, jintArray carrierFds, jint safetyMarginPct
) {
    JNI_TRY
    auto carriers = parseCarrierTargets(env, carrierPaths, carrierFds);
    if (carriers.empty()) return nullptr;

    // 1. Sort canonically so UI, Create, and Unlock always use the identical order
    CompositeMap::sortCanonical(carriers);

    unsigned pct = (safetyMarginPct > 0 && safetyMarginPct <= 100) ? static_cast<unsigned>(safetyMarginPct) : 10;
    auto profile = CarrierProfiler::profileForAllocation(carriers, pct);

    JavaMap resMap(env);
    JavaList carriersList(env, static_cast<jsize>(profile.perFile.size()));

    for (const auto& b : profile.perFile) {
        JavaMap item(env);
        item.putInt("fileIndex", static_cast<int>(b.fileIndex));
        item.putInt("inputIndex", static_cast<int>(b.inputIndex));
        item.putString("path", b.path);
        item.putString("detectedFormat", b.detectedFormat);
        item.putLong("fileSize", b.fileSize);
        item.putLong("payloadOffset", b.payloadOffset);
        item.putLong("allocatableBytes", b.allocatableBytes);
        item.putInt("tier", static_cast<int>(b.tier));
        carriersList.add(item.get());
        env->DeleteLocalRef(item.get());
    }

    resMap.putLong("totalAllocatableBytes", static_cast<int64_t>(profile.totalAllocatableBytes));
    resMap.putObject("carriers", carriersList.get());
    env->DeleteLocalRef(carriersList.get());

    return resMap.get();
    JNI_CATCH_RETURN(nullptr)
}

extern "C" JNIEXPORT jboolean JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_createCompositeContainerNative(
    JNIEnv* env, jobject,
    jint volId,
    jobjectArray carrierPaths,
    jintArray carrierFds,
    jlongArray payloadOffsets,
    jlongArray extentLengths,
    jint safetyMarginPct,
    jstring password,
    jint pim,
    jstring fileSystem,
    jint containerFormat,
    jint cipherId,
    jint hashId,
    jintArray keyfileFds,
    jboolean quickFormat,
    jstring operationId,
    jbyteArray userEntropy // Exactly 16 parameters, matching NativeEngine.kt
) {
    JNI_TRY
    ScopedJniUserEntropy entropyScope(env, userEntropy);
    auto carriers = parseCarrierTargets(env, carrierPaths, carrierFds);
    if (carriers.empty()) return JNI_FALSE;

    // 1. Sort carriers canonically
    CompositeMap::sortCanonical(carriers);

    // 2. Read the user-requested capacity from the sum of Java's extentLengths
    uint64_t requestedTotalBytes = 0;
    if (extentLengths) {
        jsize lenCount = env->GetArrayLength(extentLengths);
        if (lenCount > 0) {
            jlong* lens = env->GetLongArrayElements(extentLengths, nullptr);
            for (jsize i = 0; i < lenCount; ++i) {
                if (lens[i] > 0) requestedTotalBytes += static_cast<uint64_t>(lens[i]);
            }
            env->ReleaseLongArrayElements(extentLengths, lens, JNI_ABORT);
        }
    }

    // 3. Profile carriers and derive extents matching the requested capacity proportionally
    unsigned growthPct = (safetyMarginPct > 0 && safetyMarginPct <= 50)
        ? static_cast<unsigned>(safetyMarginPct) : 10;
    auto profile = CarrierProfiler::profileForAllocation(carriers, growthPct);
    auto extents = CompositeMap::deriveExtents(profile.perFile, requestedTotalBytes);
    if (extents.empty()) {
        LOGI("createCompositeContainerNative: derived 0 extents for %zu carriers", carriers.size());
        return JNI_FALSE;
    }
    uint64_t derivedTotalBytes = 0;
    for (const auto& extent : extents) derivedTotalBytes += extent.lengthBytes;
    // The profile shown to the user and the files opened for creation must
    // still agree. A carrier changed between analysis and creation otherwise
    // produces a smaller vault than the displayed capacity.
    if (requestedTotalBytes > 0 && derivedTotalBytes != requestedTotalBytes) {
        LOGI("createCompositeContainerNative: carrier capacity changed (requested=%llu derived=%llu)",
             (unsigned long long)requestedTotalBytes, (unsigned long long)derivedTotalBytes);
        return JNI_FALSE;
    }

    const char* nativePass = vcGetPasswordUtf8(env, password);
    const char* nativeFS = env->GetStringUTFChars(fileSystem, nullptr);
    const char* nativeOpId = operationId ? env->GetStringUTFChars(operationId, nullptr) : nullptr;
    std::vector<int> kf = extractKeyfileFds(env, keyfileFds);

    auto result = createCompositeContainer(
        volId, carriers, extents, nativePass, pim, nativeFS, containerFormat, cipherId, hashId,
        kf.empty() ? nullptr : kf.data(), static_cast<int>(kf.size()), quickFormat,
        nativeOpId ? nativeOpId : ""
    );

    vcReleasePasswordUtf8(nativePass);
    env->ReleaseStringUTFChars(fileSystem, nativeFS);
    if (operationId && nativeOpId) env->ReleaseStringUTFChars(operationId, nativeOpId);

    return result.success ? JNI_TRUE : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}

// Builds the Map<String, Any?> handed back to Kotlin for a composite unlock
// attempt. Keys: "success" (Boolean); on success also "files" (ArrayList<String>,
// currently always empty -- the composite path doesn't pre-populate a root
// listing); on failure also "errorCode" (String) -- one of the codes documented
// on CompositeUnlockResult in container_create_composite.h, plus the
// bridge-local NO_CARRIERS / NO_EXTENTS_DETECTED / FILESYSTEM_MOUNT_FAILED for
// failures that happen before/after prepareCompositeSession runs.
static jobject buildCompositeUnlockResultMap(
    JNIEnv* env, bool success, const std::string& errorCode
) {
    JavaMap result(env);
    result.putBool("success", success);
    if (success) {
        JavaList files(env);
        result.putObject("files", files.get());
        env->DeleteLocalRef(files.get());
    } else {
        result.putString("errorCode", errorCode);
    }
    return result.get();
}

extern "C" JNIEXPORT jobject JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_unlockCompositeContainerNative(
    JNIEnv* env, jobject,
    jint volId,
    jobjectArray carrierPaths,
    jintArray carrierFds,
    jlongArray payloadOffsets,
    jlongArray extentLengths,
    jstring password,
    jint pim,
    jint cipherId,
    jint hashId,
    jintArray keyfileFds,
    jboolean readOnly
) {
    JNI_TRY

    clearUnlockCancellation(volId);
    
    auto carriers = parseCarrierTargets(env, carrierPaths, carrierFds);
    if (carriers.empty()) return buildCompositeUnlockResultMap(env, false, "NO_CARRIERS");

    // 1. Sort carriers into the identical canonical order
    CompositeMap::sortCanonical(carriers);

    // 2. Auto-detect extent boundaries using unique header-keyed blind trailers
    auto profile = CarrierProfiler::profileForRecovery(carriers);
    auto extents = CompositeMap::deriveExtents(profile.perFile);
    if (extents.empty()) {
        LOGI("unlockCompositeContainerNative: derived 0 extents for %zu carriers", carriers.size());
        return buildCompositeUnlockResultMap(env, false, "NO_EXTENTS_DETECTED");
    }

    const char* nativePass = vcGetPasswordUtf8(env, password);
    size_t passLen = nativePass ? std::strlen(nativePass) : 0;
    std::vector<int> kf = extractKeyfileFds(env, keyfileFds);

    CompositeUnlockResult unlockResult = prepareCompositeSession(
        volId, carriers, extents,
        reinterpret_cast<const unsigned char*>(nativePass), passLen,
        pim, cipherId, hashId,
        kf.empty() ? nullptr : kf.data(), static_cast<int>(kf.size()),
        readOnly == JNI_TRUE
    );

    vcReleasePasswordUtf8(nativePass);
    if (!unlockResult.success) {
        LOGI("unlockCompositeContainerNative: prepareCompositeSession failed for volId=%d code=%s",
             volId, unlockResult.errorCode.c_str());
        return buildCompositeUnlockResultMap(env, false, unlockResult.errorCode);
    }

    bool mountOk = false;
    {
        std::unique_lock<std::shared_mutex> fsLock(volumes[volId].mutex);
        mountOk = ensureMounted(volId);
    }
    if (!mountOk) {
        LOGI("unlockCompositeContainerNative: filesystem mount failed for volId=%d", volId);
        return buildCompositeUnlockResultMap(env, false, "FILESYSTEM_MOUNT_FAILED");
    }

    return buildCompositeUnlockResultMap(env, true, "");
    JNI_CATCH_RETURN(nullptr)
}
