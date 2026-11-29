#include "jni_callbacks.h"
#include "crypto/thread_pool.h"
#include <android/log.h>
#include <malloc.h>
#include <sys/mman.h>
#include <stdio.h>
#include <string.h>

#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, "VaultExplorer_C++", __VA_ARGS__)

JavaVM*   g_vm = nullptr;
jclass    g_usbBridgeClass = nullptr;
jmethodID g_usbReadMethod = nullptr;
jmethodID g_usbWriteMethod = nullptr;
jmethodID g_usbSyncMethod = nullptr;
jclass    g_progressBridgeClass = nullptr;
jmethodID g_progressReportMethod = nullptr;
jclass    g_hiddenVolumeProtectionBridgeClass = nullptr;
jmethodID g_hiddenVolumeProtectionTriggeredMethod = nullptr;
jclass    g_illegalStateExceptionClass = nullptr;
jclass    g_unlockCancelledExceptionClass = nullptr;
jclass    g_splitJoinProgressBridgeClass = nullptr;
jmethodID g_splitJoinProgressReportMethod = nullptr;
jclass    g_splitJoinCancellationClass = nullptr;
jmethodID g_splitJoinIsCancelledMethod = nullptr;
jclass    g_repairLogBridgeClass = nullptr;
jmethodID g_repairLogReportMethod = nullptr;
jclass    g_copyProgressBridgeClass = nullptr;
jmethodID g_copyProgressReportMethod = nullptr;
jclass    g_copyCancellationClass = nullptr;
jmethodID g_copyIsCancelledMethod = nullptr;
jclass    g_importProgressBridgeClass = nullptr;
jmethodID g_importChunkReportMethod = nullptr;
jclass    g_importCancellationClass = nullptr;
jmethodID g_importIsCancelledMethod = nullptr;
jclass    g_containerSessionRegistryClass = nullptr;
jmethodID g_yieldWriteLockBrieflyMethod = nullptr;
jmethodID g_yieldCopyLocksBrieflyMethod = nullptr;
jmethodID g_importIsTrackingMethod = nullptr;
jclass    g_exportProgressBridgeClass = nullptr;
jmethodID g_exportChunkReportMethod = nullptr;
jmethodID g_exportIsTrackingMethod = nullptr;
jclass    g_exportCancellationClass = nullptr;
jmethodID g_exportIsCancelledMethod = nullptr;

extern "C" JNIEXPORT jint JNICALL JNI_OnLoad(JavaVM* vm, void*) {
    g_vm = vm;
    JNIEnv* env = nullptr;
    if (vm->GetEnv(reinterpret_cast<void**>(&env), JNI_VERSION_1_6) != JNI_OK) return JNI_ERR;

    jclass usbLocal = env->FindClass("com/aeidolon/vaultexplorer/bridge/UsbBlockBridge");
    if (!usbLocal) {
        LOGI("JNI_OnLoad: UsbBlockBridge class not found");
        return JNI_ERR;
    }
    g_usbBridgeClass = static_cast<jclass>(env->NewGlobalRef(usbLocal));
    env->DeleteLocalRef(usbLocal);
    g_usbReadMethod = env->GetStaticMethodID(g_usbBridgeClass, "readSectors", "(IJI)[B");
    g_usbWriteMethod = env->GetStaticMethodID(g_usbBridgeClass, "writeSectors", "(IJI[B)Z");
    g_usbSyncMethod = env->GetStaticMethodID(g_usbBridgeClass, "syncDevice", "(I)Z");
    if (!g_usbReadMethod || !g_usbWriteMethod || !g_usbSyncMethod) {
        LOGI("JNI_OnLoad: UsbBlockBridge methods not found");
        return JNI_ERR;
    }

    jclass progressLocal = env->FindClass("com/aeidolon/vaultexplorer/bridge/UnlockProgressBridge");
    if (!progressLocal) {
        LOGI("JNI_OnLoad: UnlockProgressBridge class not found");
        return JNI_ERR;
    }
    g_progressBridgeClass = static_cast<jclass>(env->NewGlobalRef(progressLocal));
    env->DeleteLocalRef(progressLocal);
    g_progressReportMethod = env->GetStaticMethodID(
        g_progressBridgeClass, "reportProgress", "(IIIIIII)V");
    if (!g_progressReportMethod) {
        LOGI("JNI_OnLoad: UnlockProgressBridge.reportProgress not found");
        return JNI_ERR;
    }

    jclass hiddenProtectionLocal = env->FindClass("com/aeidolon/vaultexplorer/bridge/HiddenVolumeProtectionBridge");
    if (!hiddenProtectionLocal) {
        LOGI("JNI_OnLoad: HiddenVolumeProtectionBridge class not found");
        return JNI_ERR;
    }
    g_hiddenVolumeProtectionBridgeClass = static_cast<jclass>(env->NewGlobalRef(hiddenProtectionLocal));
    env->DeleteLocalRef(hiddenProtectionLocal);
    g_hiddenVolumeProtectionTriggeredMethod = env->GetStaticMethodID(
        g_hiddenVolumeProtectionBridgeClass, "reportTriggered", "(I)V");

    jclass iseLocal = env->FindClass("java/lang/IllegalStateException");
    if (!iseLocal) return JNI_ERR;
    g_illegalStateExceptionClass = static_cast<jclass>(env->NewGlobalRef(iseLocal));
    env->DeleteLocalRef(iseLocal);

    jclass uceLocal = env->FindClass("com/aeidolon/vaultexplorer/cancellation/UnlockCancelledException");
    if (!uceLocal) return JNI_ERR;
    g_unlockCancelledExceptionClass = static_cast<jclass>(env->NewGlobalRef(uceLocal));
    env->DeleteLocalRef(uceLocal);

    jclass sjProgressLocal = env->FindClass("com/aeidolon/vaultexplorer/bridge/SplitJoinProgressBridge");
    if (sjProgressLocal) {
        g_splitJoinProgressBridgeClass = static_cast<jclass>(env->NewGlobalRef(sjProgressLocal));
        env->DeleteLocalRef(sjProgressLocal);
        g_splitJoinProgressReportMethod = env->GetStaticMethodID(
            g_splitJoinProgressBridgeClass, "reportProgress", "(IJJ)V");
    }

    jclass sjCancelLocal = env->FindClass("com/aeidolon/vaultexplorer/cancellation/SplitJoinCancellation");
    if (sjCancelLocal) {
        g_splitJoinCancellationClass = static_cast<jclass>(env->NewGlobalRef(sjCancelLocal));
        env->DeleteLocalRef(sjCancelLocal);
        g_splitJoinIsCancelledMethod = env->GetStaticMethodID(
            g_splitJoinCancellationClass, "isCancelled", "(I)Z");
    }

    jclass repairLogLocal = env->FindClass("com/aeidolon/vaultexplorer/bridge/RepairLogBridge");
    if (repairLogLocal) {
        g_repairLogBridgeClass = static_cast<jclass>(env->NewGlobalRef(repairLogLocal));
        env->DeleteLocalRef(repairLogLocal);
        g_repairLogReportMethod = env->GetStaticMethodID(
            g_repairLogBridgeClass, "reportLog", "(ILjava/lang/String;)V");
    }

    jclass copyProgressLocal = env->FindClass("com/aeidolon/vaultexplorer/bridge/CopyProgressBridge");
    if (copyProgressLocal) {
        g_copyProgressBridgeClass = static_cast<jclass>(env->NewGlobalRef(copyProgressLocal));
        env->DeleteLocalRef(copyProgressLocal);
        g_copyProgressReportMethod = env->GetStaticMethodID(
            g_copyProgressBridgeClass, "reportProgress", "(IJ)V");
    }

    jclass copyCancelLocal = env->FindClass("com/aeidolon/vaultexplorer/cancellation/CopyCancellation");
    if (copyCancelLocal) {
        g_copyCancellationClass = static_cast<jclass>(env->NewGlobalRef(copyCancelLocal));
        env->DeleteLocalRef(copyCancelLocal);
        g_copyIsCancelledMethod = env->GetStaticMethodID(
            g_copyCancellationClass, "isCancelled", "(I)Z");
    }

    jclass importCancelLocal = env->FindClass("com/aeidolon/vaultexplorer/cancellation/ImportCancellation");
    if (importCancelLocal) {
        g_importCancellationClass = static_cast<jclass>(env->NewGlobalRef(importCancelLocal));
        env->DeleteLocalRef(importCancelLocal);
        g_importIsCancelledMethod = env->GetStaticMethodID(
            g_importCancellationClass, "isCancelled", "(I)Z");
    }

    jclass sessionRegistryLocal = env->FindClass("com/aeidolon/vaultexplorer/container/ContainerSessionRegistry");
    if (sessionRegistryLocal) {
        g_containerSessionRegistryClass = static_cast<jclass>(env->NewGlobalRef(sessionRegistryLocal));
        env->DeleteLocalRef(sessionRegistryLocal);
        g_yieldWriteLockBrieflyMethod = env->GetStaticMethodID(
            g_containerSessionRegistryClass, "yieldWriteLockBriefly", "(I)V");
        g_yieldCopyLocksBrieflyMethod = env->GetStaticMethodID(
            g_containerSessionRegistryClass, "yieldCopyLocksBriefly", "(II)V");
    }

     jclass importProgressLocal = env->FindClass("com/aeidolon/vaultexplorer/bridge/ImportProgressBridge");
    if (importProgressLocal) {
        g_importProgressBridgeClass = static_cast<jclass>(env->NewGlobalRef(importProgressLocal));
        env->DeleteLocalRef(importProgressLocal);
        g_importChunkReportMethod = env->GetStaticMethodID(
            g_importProgressBridgeClass, "reportChunk", "(IJ)V");
        g_importIsTrackingMethod = env->GetStaticMethodID(
            g_importProgressBridgeClass, "isTracking", "(I)Z");
    }

    jclass exportProgressLocal = env->FindClass("com/aeidolon/vaultexplorer/bridge/ExportProgressBridge");
    if (exportProgressLocal) {
        g_exportProgressBridgeClass = static_cast<jclass>(env->NewGlobalRef(exportProgressLocal));
        env->DeleteLocalRef(exportProgressLocal);
        g_exportChunkReportMethod = env->GetStaticMethodID(
            g_exportProgressBridgeClass, "reportChunk", "(IJ)V");
        g_exportIsTrackingMethod = env->GetStaticMethodID(
            g_exportProgressBridgeClass, "isTracking", "(I)Z");
    }

    jclass exportCancelLocal = env->FindClass("com/aeidolon/vaultexplorer/cancellation/ExportCancellation");
    if (exportCancelLocal) {
        g_exportCancellationClass = static_cast<jclass>(env->NewGlobalRef(exportCancelLocal));
        env->DeleteLocalRef(exportCancelLocal);
        g_exportIsCancelledMethod = env->GetStaticMethodID(
            g_exportCancellationClass, "isCancelled", "(I)Z");
    }

    ThreadPool::getInstance();
    return JNI_VERSION_1_6;
}

extern "C" JNIEXPORT void JNICALL JNI_OnUnload(JavaVM* vm, void*) {
    JNIEnv* env = nullptr;
    if (vm->GetEnv(reinterpret_cast<void**>(&env), JNI_VERSION_1_6) == JNI_OK) {
        if (g_usbBridgeClass) env->DeleteGlobalRef(g_usbBridgeClass);
        if (g_progressBridgeClass) env->DeleteGlobalRef(g_progressBridgeClass);
        if (g_hiddenVolumeProtectionBridgeClass) env->DeleteGlobalRef(g_hiddenVolumeProtectionBridgeClass);
        if (g_illegalStateExceptionClass) env->DeleteGlobalRef(g_illegalStateExceptionClass);
        if (g_unlockCancelledExceptionClass) env->DeleteGlobalRef(g_unlockCancelledExceptionClass);
        if (g_splitJoinProgressBridgeClass) env->DeleteGlobalRef(g_splitJoinProgressBridgeClass);
        if (g_splitJoinCancellationClass) env->DeleteGlobalRef(g_splitJoinCancellationClass);
        if (g_repairLogBridgeClass) env->DeleteGlobalRef(g_repairLogBridgeClass);
        if (g_copyProgressBridgeClass) env->DeleteGlobalRef(g_copyProgressBridgeClass);
        if (g_copyCancellationClass) env->DeleteGlobalRef(g_copyCancellationClass);
        if (g_importProgressBridgeClass) env->DeleteGlobalRef(g_importProgressBridgeClass);
        if (g_importCancellationClass) env->DeleteGlobalRef(g_importCancellationClass);
        if (g_containerSessionRegistryClass) env->DeleteGlobalRef(g_containerSessionRegistryClass);
    }

     if (g_exportProgressBridgeClass) env->DeleteGlobalRef(g_exportProgressBridgeClass);
    if (g_exportCancellationClass) env->DeleteGlobalRef(g_exportCancellationClass);
    g_exportProgressBridgeClass = nullptr;
    g_exportChunkReportMethod = nullptr;
    g_exportIsTrackingMethod = nullptr;
    g_exportCancellationClass = nullptr;
    g_exportIsCancelledMethod = nullptr;
    g_usbBridgeClass = nullptr;
    g_usbReadMethod = nullptr;
    g_usbWriteMethod = nullptr;
    g_usbSyncMethod = nullptr;
    g_progressBridgeClass = nullptr;
    g_progressReportMethod = nullptr;
    g_hiddenVolumeProtectionBridgeClass = nullptr;
    g_hiddenVolumeProtectionTriggeredMethod = nullptr;
    g_illegalStateExceptionClass = nullptr;
    g_unlockCancelledExceptionClass = nullptr;
    g_splitJoinProgressBridgeClass = nullptr;
    g_splitJoinProgressReportMethod = nullptr;
    g_splitJoinCancellationClass = nullptr;
    g_splitJoinIsCancelledMethod = nullptr;
    g_repairLogBridgeClass = nullptr;
    g_repairLogReportMethod = nullptr;
    g_copyProgressBridgeClass = nullptr;
    g_copyProgressReportMethod = nullptr;
    g_copyCancellationClass = nullptr;
    g_copyIsCancelledMethod = nullptr;
    g_importProgressBridgeClass = nullptr;
    g_importChunkReportMethod = nullptr;
    g_importCancellationClass = nullptr;
    g_importIsCancelledMethod = nullptr;
    g_containerSessionRegistryClass = nullptr;
    g_yieldWriteLockBrieflyMethod = nullptr;
    g_yieldCopyLocksBrieflyMethod = nullptr;
    g_vm = nullptr;
}

// Returns freed-but-retained allocator pages to the OS. The vault process can
// sit in the background for hours serving the DocumentsProvider; after a burst
// of file access the allocator (scudo) keeps the freed buffers (2 MB I/O
// buffers, FFmpeg/libarchive scratch, thumbnail decode buffers...) resident,
// and that still counts towards RSS, which is what lmkd ranks kill candidates
// on. mallopt() simply returns 0 for an option the running allocator doesn't
// know, so both calls are safe on every supported API level. Never throws and
// takes no locks of ours; cheap enough to call from a debounced trim path.
extern "C" JNIEXPORT void JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_purgeAllocatorNative(JNIEnv*, jclass) {
#ifdef M_PURGE_ALL
    mallopt(M_PURGE_ALL, 0);  // also purges other threads' caches (newer Android)
#endif
#ifdef M_PURGE
    mallopt(M_PURGE, 0);
#endif
}

#ifndef MADV_PAGEOUT
#define MADV_PAGEOUT 21  // Linux 5.4+; older kernels answer EINVAL, which we ignore
#endif

// Asks the kernel to reclaim this process's idle private memory right now:
// clean file pages (libflutter, libapp, the engine library, dex/oat) are
// dropped and anonymous pages (Java heap, malloc arenas) go to zram, exactly
// what Android's own app compaction does to *cached* processes. Our process is
// a foreground-service process while it only serves the DocumentsProvider, so
// the system never compacts it, and after the Flutter engine is destroyed
// those pages stay resident for no benefit.
//
// MADV_PAGEOUT is a pure hint: content is never altered, touched pages simply
// fault back in. To stay conservative only *private* readable mappings are
// advised; shared ones (ashmem, memfd JIT cache, graphics buffers under /dev)
// and kernel-provided regions are skipped. Returns the number of bytes advised
// (not necessarily reclaimed), or -1 if the maps file couldn't be read.
static long long compactPrivateMappings() {
    FILE* maps = fopen("/proc/self/maps", "re");
    if (maps == nullptr) return -1;
    long long advised = 0;
    char line[1024];
    while (fgets(line, sizeof line, maps) != nullptr) {
        unsigned long long start = 0, end = 0;
        char perms[8] = {0};
        int pathOffset = 0;
        if (sscanf(line, "%llx-%llx %7s %*s %*s %*s %n", &start, &end, perms, &pathOffset) < 3) continue;
        if (perms[0] != 'r' || perms[3] != 'p') continue;
        const char* path = line + pathOffset;
        if (strncmp(path, "/dev/", 5) == 0 || strncmp(path, "/memfd:", 7) == 0 ||
            strncmp(path, "[vvar", 5) == 0 || strncmp(path, "[vsyscall", 9) == 0 ||
            strncmp(path, "[vectors", 8) == 0) {
            continue;
        }
        if (end <= start || end - start < 4096) continue;
        if (madvise(reinterpret_cast<void*>(static_cast<uintptr_t>(start)),
                    static_cast<size_t>(end - start), MADV_PAGEOUT) == 0) {
            advised += static_cast<long long>(end - start);
        }
    }
    fclose(maps);
    return advised;
}

extern "C" JNIEXPORT jlong JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_compactProcessNative(JNIEnv*, jclass) {
    return static_cast<jlong>(compactPrivateMappings());
}
