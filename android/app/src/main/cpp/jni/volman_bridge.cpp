// JNI bridge for the platform-neutral volume manager (../volman).
//
// Kotlin side: com.aeidolon.vaultexplorer.volman.NativeVolumeManager.
//
// The manager can already do far more (chunked I/O, streams, the other namespace calls -- see
// volman/vm_manager.h), but the Android app moves over one operation at a time. Today that is
// listing a folder, and copying a file between any two unlocked volumes.
//
// Slots are filled lazily and cleaned up for free. Kotlin calls nativeAttach* right before
// it needs a volume in the manager; nothing has to hook "unlocked" / "locked" events:
//   * a block-device slot dies when the session layer locks the container -- VolumeState's
//     session epoch changes, vm::BlockVolume::alive() turns false, and the manager frees the
//     slot on the next attach;
//   * a folder-vault slot dies when anyone closes the vault (NativeFolderVault.nativeClose
//     included), which fv::Vault::closed() reports.
// Every slot carries a tag naming its unlock session (the engine's session epoch for a disk
// image, the vault handle for a folder vault), so one left over from an earlier unlock is never
// mistaken for the current one, and a slot belonging to another live vault is never taken over.
//
// Strings cross as UTF-16 -> UTF-8 (jni_utf8.h), not NewStringUTF/GetStringUTFChars.
#include <jni.h>
#include <android/log.h>

#include <algorithm>
#include <memory>
#include <string>
#include <vector>

#include "container_utils.h"
#include "jni_bridge_common.h"
#include "session_guard_jni.h"
#include "jni_callbacks.h"
#include "jni_utf8.h"
#include "foldervault_registry.h"
#include "volman/vm_block_volume.h"
#include "volman/vm_foldervault.h"
#include "volman/vm_manager.h"

namespace {

vm::VolumeManager& manager() {
    // Never destroyed: at process exit its destructor would close volumes while engine globals
    // such as volumes[] may already be gone.
    static vm::VolumeManager* m = new vm::VolumeManager(MAX_VOLUMES);
    return *m;
}

// NativeVolumeManager.COPY_*.
constexpr jint kCopyOk = 0;
constexpr jint kCopyFailed = 1;
constexpr jint kCopyNotAttached = 2;
constexpr jint kCopyCancelled = 3;

// Progress and cancellation of a copy, on the same per-operation channels the other native copy
// paths use (CopyProgressBridge / CopyCancellation, keyed by opId). opId <= 0 means "not tracked".
class CopyObserver final : public vm::Observer {
public:
    explicit CopyObserver(int opId) : opId_(opId) {}
    void onBytes(uint64_t bytes) override {
        if (opId_ > 0) reportCopyProgress(opId_, bytes);
    }
    bool cancelled() override { return opId_ > 0 && isCopyCancelled(opId_); }

private:
    int opId_;
};

// True when `volId` holds a live volume tagged `tag` afterwards: the one just attached, or one an
// earlier call (or a racing thread) attached for the same session. A slot held by a *different*
// live session is left alone and reported as false, so the caller keeps using its own path.
template <class Make>
bool attachTagged(int volId, const std::string& tag, Make&& make) {
    vm::VolumeManager& m = manager();
    if (m.isUnlocked(volId)) return m.tagOf(volId) == tag;
    std::shared_ptr<vm::Volume> v = make();
    if (!v || !v->alive()) return false;
    if (m.attach(volId, std::move(v), tag)) return true;
    return m.isUnlocked(volId) && m.tagOf(volId) == tag;
}

}  // namespace

#define VM_JNI(ret, name) extern "C" JNIEXPORT ret JNICALL Java_com_aeidolon_vaultexplorer_volman_NativeVolumeManager_##name

// Probe for NativeVolumeManager.isAvailable: resolves the library, does nothing else.
VM_JNI(void, nativeInit)(JNIEnv*, jclass) {}

// Puts the engine's block-device volume `volId` into manager slot `volId`. False when that
// volume is not unlocked, or the slot belongs to a live folder vault.
VM_JNI(jboolean, nativeAttachBlock)(JNIEnv* env, jclass, jint volId) {
    JNI_TRY
    return vm::attachBlockVolume(manager(), volId) ? JNI_TRUE : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}

// Puts the folder vault behind NativeFolderVault handle `handle` into manager slot `volId`. The
// manager and the handle's registry share one session. False for an unknown or closed handle, or
// when the slot belongs to another live session.
VM_JNI(jboolean, nativeAttachFolderVault)(JNIEnv* env, jclass, jint volId, jlong handle, jstring tag) {
    JNI_TRY
    if (volId < 0 || volId >= MAX_VOLUMES) return JNI_FALSE;
    const std::string t = jniStringToUtf8(env, tag);
    return attachTagged(volId, t,
                        [&]() -> std::shared_ptr<vm::Volume> {
                            auto vault = foldervaultShare(handle);
                            if (!vault) return nullptr;
                            return vm::wrapFolderVault(std::move(vault));
                        })
               ? JNI_TRUE
               : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}

static jobjectArray toStringArray(JNIEnv* env, std::vector<std::string>& entries, bool scrub) {
    jclass stringClass = env->FindClass("java/lang/String");
    jobjectArray result = env->NewObjectArray(static_cast<jsize>(entries.size()), stringClass, nullptr);
    for (size_t i = 0; result && i < entries.size(); ++i) {
        if (scrub) sanitizeString(entries[i]);
        jstring entry = jniStringFromUtf8(env, entries[i]);
        env->SetObjectArrayElement(result, static_cast<jsize>(i), entry);
        env->DeleteLocalRef(entry);
    }
    env->DeleteLocalRef(stringClass);
    return result;
}

// One folder of the attached volume in slot `volId`, as wire entries (filesystems/dir_entry_wire.h).
// null means the folder could not be read (or the slot is empty), never that it is empty.
VM_JNI(jobjectArray, nativeListDirectory)(JNIEnv* env, jclass, jint volId, jstring path) {
    JNI_TRY
    const std::shared_ptr<vm::Volume> volume = manager().get(volId);
    if (!volume) return nullptr;
    std::vector<std::string> entries;
    if (!vm::ok(manager().listDirectory(volId, jniStringToUtf8(env, path), entries))) return nullptr;
    // Names on a disk image come out of an untrusted filesystem: scrub control characters and
    // malformed UTF-8. A folder vault's names are passed through as they are, so that they can
    // be handed back to open the same entry.
    const bool scrub = volume->family() == vm::Family::BlockDevice;
    return toStringArray(env, entries, scrub);
    JNI_CATCH_RETURN(nullptr)
}

// -1 when the file cannot be read.
VM_JNI(jlong, nativeGetFileSize)(JNIEnv* env, jclass, jint volId, jstring path) {
    JNI_TRY
    int64_t size = -1;
    if (!vm::ok(manager().getFileSize(volId, jniStringToUtf8(env, path), size))) return -1;
    return size;
    JNI_CATCH_RETURN(-1)
}

// Total size of the files under a folder. A disk image that cannot tell (and an empty slot)
// answers 0; a folder vault's own answer, -1 included, is passed on.
VM_JNI(jlong, nativeGetFolderSize)(JNIEnv* env, jclass, jint volId, jstring path) {
    JNI_TRY
    const std::shared_ptr<vm::Volume> volume = manager().get(volId);
    if (!volume) return 0;
    int64_t size = 0;
    manager().getFolderSize(volId, jniStringToUtf8(env, path), size);
    if (size < 0 && volume->family() == vm::Family::BlockDevice) return 0;
    return size;
    JNI_CATCH_RETURN(-1)
}

// The disk-image entry points these replaced raised READ_ONLY rather than just failing, and the
// app words the two differently.
static bool refusedReadOnly(JNIEnv* env, int volId, const char* operation) {
    const std::shared_ptr<vm::Volume> volume = manager().get(volId);
    if (!volume || volume->family() != vm::Family::BlockDevice) return false;
    // BlockVolume is the only adapter of that family.
    if (!std::static_pointer_cast<vm::BlockVolume>(volume)->unlockedReadOnly()) return false;
    throwReadOnly(env, volId, operation);
    return true;
}

VM_JNI(jboolean, nativeCreateDirectory)(JNIEnv* env, jclass, jint volId, jstring path) {
    JNI_TRY
    if (refusedReadOnly(env, volId, "createDirectory")) return JNI_FALSE;
    return vm::ok(manager().createDirectory(volId, jniStringToUtf8(env, path))) ? JNI_TRUE : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}

VM_JNI(jboolean, nativeRenameFile)(JNIEnv* env, jclass, jint volId, jstring from, jstring to) {
    JNI_TRY
    if (refusedReadOnly(env, volId, "renameFile")) return JNI_FALSE;
    return vm::ok(manager().renameFile(volId, jniStringToUtf8(env, from), jniStringToUtf8(env, to)))
               ? JNI_TRUE
               : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}

VM_JNI(jboolean, nativeDeleteFile)(JNIEnv* env, jclass, jint volId, jstring path) {
    JNI_TRY
    if (refusedReadOnly(env, volId, "deleteFile")) return JNI_FALSE;
    return vm::ok(manager().deleteFile(volId, jniStringToUtf8(env, path))) ? JNI_TRUE : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}

VM_JNI(jboolean, nativeSetLastModifiedTime)(JNIEnv* env, jclass, jint volId, jstring path, jlong epochSeconds) {
    JNI_TRY
    if (refusedReadOnly(env, volId, "setLastModifiedTime")) return JNI_FALSE;
    return vm::ok(manager().setLastModifiedTime(volId, jniStringToUtf8(env, path), epochSeconds)) ? JNI_TRUE
                                                                                                  : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}

// Symlinks are not part of a folder listing; only callers that can show one ask. null: could not
// be read.
VM_JNI(jobjectArray, nativeListSymlinks)(JNIEnv* env, jclass, jint volId, jstring path) {
    JNI_TRY
    std::vector<std::string> entries;
    if (!vm::ok(manager().listSymlinks(volId, jniStringToUtf8(env, path), entries))) return nullptr;
    return toStringArray(env, entries, /*scrub=*/false);
    JNI_CATCH_RETURN(nullptr)
}

VM_JNI(jstring, nativeReadSymlink)(JNIEnv* env, jclass, jint volId, jstring path) {
    JNI_TRY
    std::string target;
    if (!vm::ok(manager().readSymlink(volId, jniStringToUtf8(env, path), target))) return nullptr;
    return jniStringFromUtf8(env, target);
    JNI_CATCH_RETURN(nullptr)
}

VM_JNI(jboolean, nativeCreateSymlink)(JNIEnv* env, jclass, jint volId, jstring path, jstring target) {
    JNI_TRY
    if (refusedReadOnly(env, volId, "createSymlink")) return JNI_FALSE;
    return vm::ok(manager().createSymlink(volId, jniStringToUtf8(env, path), jniStringToUtf8(env, target)))
               ? JNI_TRUE
               : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}

// Entries a folder vault holds but does not list (sync-conflict copies, undecryptable names).
// -1 = unknown.
VM_JNI(jint, nativeHiddenEntryCount)(JNIEnv* env, jclass, jint volId, jstring path) {
    JNI_TRY
    int count = -1;
    if (!vm::ok(manager().hiddenEntryCount(volId, jniStringToUtf8(env, path), count))) return -1;
    return count;
    JNI_CATCH_RETURN(-1)
}

// Read handles come from the manager and die with the volume they were opened on, so reading and
// closing need no attach. 0 = the file could not be opened.
VM_JNI(jlong, nativeOpenStream)(JNIEnv* env, jclass, jint volId, jstring path) {
    JNI_TRY
    uint64_t handle = 0;
    if (!vm::ok(manager().openStream(volId, jniStringToUtf8(env, path), handle))) return 0;
    return static_cast<jlong>(handle);
    JNI_CATCH_RETURN(0)
}

// Bytes read into the start of `out`, 0 at end of file, -1 on failure.
VM_JNI(jint, nativeReadStream)(JNIEnv* env, jclass, jint volId, jlong handle, jlong offset, jbyteArray out, jint length) {
    JNI_TRY
    if (handle <= 0 || offset < 0 || out == nullptr) return -1;
    length = std::min(length, static_cast<jint>(env->GetArrayLength(out)));   // never past the caller's array
    if (length <= 0) return -1;
    jbyte* destination = env->GetByteArrayElements(out, nullptr);
    if (!destination) return -1;
    const int64_t read = manager().readStream(volId, static_cast<uint64_t>(handle), static_cast<uint64_t>(offset),
                                              reinterpret_cast<uint8_t*>(destination), static_cast<size_t>(length));
    env->ReleaseByteArrayElements(out, destination, 0);
    return static_cast<jint>(read);
    JNI_CATCH_RETURN(-1)
}

VM_JNI(void, nativeCloseStream)(JNIEnv* env, jclass, jint volId, jlong handle) {
    JNI_TRY
    if (handle > 0) manager().closeStream(volId, static_cast<uint64_t>(handle));
    JNI_CATCH_VOID
}

// The longest single request a disk image accepts, as before.
static constexpr jint kMaxDiskRequest = 64 * 1024 * 1024;

VM_JNI(jbyteArray, nativeReadFileChunk)(JNIEnv* env, jclass, jint volId, jstring path, jlong offset, jint length) {
    JNI_TRY
    const std::shared_ptr<vm::Volume> volume = manager().get(volId);
    if (!volume || length < 0) return nullptr;
    // A disk image answers null, never an empty array, at end of file and for an empty or
    // over-long request: callers stop on null. A folder vault may answer an empty array.
    const bool disk = volume->family() == vm::Family::BlockDevice;
    if (disk && (length == 0 || length > kMaxDiskRequest)) return nullptr;
    vm::Bytes plain;
    if (!vm::ok(manager().readFileChunk(volId, jniStringToUtf8(env, path), offset, static_cast<size_t>(length), plain)))
        return nullptr;
    if (disk && plain.empty()) return nullptr;
    jbyteArray result = env->NewByteArray(static_cast<jsize>(plain.size()));
    if (result && !plain.empty())
        env->SetByteArrayRegion(result, 0, static_cast<jsize>(plain.size()), reinterpret_cast<const jbyte*>(plain.data()));
    vm::secureZero(plain.data(), plain.size());
    return result;
    JNI_CATCH_RETURN(nullptr)
}

VM_JNI(jboolean, nativeWriteFileChunk)(JNIEnv* env, jclass, jint volId, jstring path, jlong offset, jbyteArray data) {
    JNI_TRY
    const std::shared_ptr<vm::Volume> volume = manager().get(volId);
    if (!volume || data == nullptr) return JNI_FALSE;
    const jsize length = env->GetArrayLength(data);
    if (volume->family() == vm::Family::BlockDevice && length > kMaxDiskRequest) return JNI_FALSE;
    if (refusedReadOnly(env, volId, "writeFileChunk")) return JNI_FALSE;
    const std::string target = jniStringToUtf8(env, path);
    vm::Bytes plain(static_cast<size_t>(length));
    if (length > 0) env->GetByteArrayRegion(data, 0, length, reinterpret_cast<jbyte*>(plain.data()));
    const bool written = vm::ok(manager().writeFileChunk(volId, target, offset, plain.data(), plain.size()));
    vm::secureZero(plain.data(), plain.size());
    return written ? JNI_TRUE : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}

// Writes inside an existing file without truncating it. Disk images only.
VM_JNI(jboolean, nativeWriteFileAt)(JNIEnv* env, jclass, jint volId, jstring path, jlong offset, jbyteArray data) {
    JNI_TRY
    if (data == nullptr) return JNI_FALSE;
    const jsize length = env->GetArrayLength(data);
    if (length > kMaxDiskRequest) return JNI_FALSE;
    if (refusedReadOnly(env, volId, "writeFileAt")) return JNI_FALSE;
    const std::string target = jniStringToUtf8(env, path);
    vm::Bytes plain(static_cast<size_t>(length));
    if (length > 0) env->GetByteArrayRegion(data, 0, length, reinterpret_cast<jbyte*>(plain.data()));
    const bool written = vm::ok(manager().writeFileAt(volId, target, offset, plain.data(), plain.size()));
    vm::secureZero(plain.data(), plain.size());
    return written ? JNI_TRUE : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}

VM_JNI(jboolean, nativeTruncateFile)(JNIEnv* env, jclass, jint volId, jstring path, jlong size) {
    JNI_TRY
    if (refusedReadOnly(env, volId, "truncateFile")) return JNI_FALSE;
    return vm::ok(manager().truncateFile(volId, jniStringToUtf8(env, path), size)) ? JNI_TRUE : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}

// Commits a folder vault's staged writes. A disk image has nothing to commit.
VM_JNI(jboolean, nativeFinishWrite)(JNIEnv* env, jclass, jint volId, jstring path) {
    JNI_TRY
    return vm::ok(manager().finishWrite(volId, jniStringToUtf8(env, path))) ? JNI_TRUE : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}

// Copies one file between two attached volumes (any families, the same volume allowed), through
// memory only -- no temp file for any pair. Replaces the destination; a copy that fails or is
// cancelled deletes what it created under `dstPath`. Progress and cancellation follow `opId`
// (0 = untracked). Returns NativeVolumeManager.COPY_*: OK, FAILED, NOT_ATTACHED (a slot is empty
// or its container was locked: the caller should fall back), CANCELLED.
VM_JNI(jint, nativeCopyFile)(JNIEnv* env, jclass, jint srcVol, jstring srcPath, jint dstVol, jstring dstPath, jint opId) {
    JNI_TRY
    const std::string src = jniStringToUtf8(env, srcPath);
    const std::string dst = jniStringToUtf8(env, dstPath);
    CopyObserver obs(opId);
    switch (manager().copyFile(srcVol, src, dstVol, dst, &obs)) {
        case vm::Status::Ok: return kCopyOk;
        case vm::Status::NotUnlocked: return kCopyNotAttached;
        case vm::Status::Cancelled: return kCopyCancelled;
        case vm::Status::Failed: break;
    }
    return kCopyFailed;
    JNI_CATCH_RETURN(kCopyFailed)
}
