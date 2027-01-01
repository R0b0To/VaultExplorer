#pragma once

// Small common interface over the three mounted-filesystem backends
// (FAT/exFAT via FatFs, NTFS via NTFS-3G, ext2/3/4 via libext2fs).
//
// Every jni/filesystem_bridge.cpp JNI entry point used to branch on
// volumes[volId].fsType inline, with FAT/NTFS/ext logic for the same
// operation living side-by-side in the same function. These functions are
// that dispatch, pulled out to one place: filesystem_bridge.cpp now calls a
// single fsXxx(...) function per operation and handles only JNI marshalling
// (jstring/jbyteArray conversion, exception throwing) — the per-filesystem
// implementations live in filesystems/{fat,ntfs,ext}_backend.cpp, unchanged
// in behavior from their original inline form.
//
// All functions take a plain volId and look up volumes[volId] themselves,
// matching the convention already used by recursiveFatFolderSize /
// recursiveNtfsFolderSize / recursiveExtFolderSize / listNtfsDirectory.
// None of this takes a JNIEnv* or any JNI type — that keeps it callable
// (and testable) without the JVM, and keeps JNI concerns entirely inside
// filesystem_bridge.cpp.
//
// Every function here assumes the caller already holds volumes[volId].mutex
// and has already called ensureMounted(volId) successfully — same
// precondition every original inline branch assumed implicitly.

#include <cstdint>
#include <string>
#include <vector>

#include "copy_progress_callback.h"
#include "fs_grow.h"

// ── Directory listing ──────────────────────────────────────────────────
// Returns false when the listing failed and outResults can't be trusted (so an
// unreadable folder isn't mistaken for an empty one). A listing that could only
// be read in part ends with "System:TRUNCATED".
bool fsListDirectory(int volId, const std::string& pathSuffix,
                      std::vector<std::string>& outResults);
// Symlinks are kept out of ordinary listings and surfaced through a separate
// list, so generic scanners never mistake a link target for file content.
void fsListSymlinks(int volId, const std::string& pathSuffix,
                    std::vector<std::string>& outResults);
bool fsReadSymlink(int volId, const std::string& path, std::string& outTarget);
bool fsCreateSymlink(int volId, const std::string& path, const std::string& target);

// ── Size queries ───────────────────────────────────────────────────────
// fsGetFileSize returns the size in bytes, or -1 on any failure (e.g. path not found).
int64_t fsGetFileSize(int volId, const std::string& path);
// True for an existing folder. (fsGetFileSize reports a size for one on NTFS/ext.)
bool fsIsDirectory(int volId, const std::string& path);
uint64_t fsGetFolderSize(int volId, const std::string& path);

// ── Whole/partial file I/O ─────────────────────────────────────────────
// fsReadFileChunk: on success, outBuffer is resized to the number of bytes
// actually read (which may be less than length, e.g. at EOF) and returns
// true. On failure/zero bytes read, returns false and outBuffer is left
// empty.
bool fsReadFileChunk(int volId, const std::string& path, uint64_t offset,
                      size_t length, std::vector<uint8_t>& outBuffer);

// fsWriteFileChunk: writes exactly `length` bytes from `data` at `offset`,
// creating the file if it doesn't exist. Matches the original semantics of
// truncate-on-offset-0 (a write starting at offset 0 replaces the file's
// contents rather than just overwriting the first `length` bytes).
bool fsWriteFileChunk(int volId, const std::string& path, uint64_t offset,
                      const uint8_t* data, size_t length);

// fsWriteBackFile / fsExtractFile: copy a whole file across the JNI
// boundary via a host-filesystem path (used for "share/open externally"
// and "import from device storage" flows) rather than chunk-by-chunk.
// onProgress: see fsCopyFile's comment above -- same callback type, same
// per-chunk cadence, same progress+cancellation semantics.
// fsWriteFileAt: in-place write of `length` bytes at `offset` into an EXISTING file, with none of
// fsWriteFileChunk's truncate-at-offset-0 behaviour. `offset` must be <= the current size (grow with
// fsTruncateFile first). Used by the desktop mount layer, whose callers do real random-access I/O.
bool fsWriteFileAt(int volId, const std::string& path, uint64_t offset,
                   const uint8_t* data, size_t length);
// fsTruncateFile: sets the size of an existing file; growing zero-fills.
bool fsTruncateFile(int volId, const std::string& path, uint64_t newSize);
// fsCreateEmptyFile: creates an empty file, or empties an existing one.
bool fsCreateEmptyFile(int volId, const std::string& path);

bool fsWriteBackFile(int volId, const std::string& targetPath, const std::string& sourceHostPath,
                      const CopyProgressCallback& onProgress = nullptr);
bool fsExtractFile(int volId, const std::string& targetPath, const std::string& destHostPath,
                    const CopyProgressCallback& onProgress = nullptr);

// ── Directory-entry mutation ───────────────────────────────────────────
bool fsDeleteFile(int volId, const std::string& path);
bool fsCreateDirectory(int volId, const std::string& path);
bool fsRenameFile(int volId, const std::string& oldPath, const std::string& newPath);
// onProgress, when set, is invoked after each successfully-written buffer
// chunk with the bytes just written (see copy_progress_callback.h). Optional
// so every existing caller that doesn't care about progress is unaffected.
bool fsCopyFile(int srcVolId, const std::string& srcPath, int destVolId, const std::string& destPath,
                 const CopyProgressCallback& onProgress = nullptr);
bool fsSetLastModifiedTime(int volId, const std::string& path, uint64_t epochSeconds);

// ── Volume-level info ──────────────────────────────────────────────────
// Leaves both outputs at 0 if the volume's fsType doesn't match any known
// backend (shouldn't happen once ensureMounted() has succeeded).
void fsGetSpaceInfo(int volId, uint64_t& outTotalBytes, uint64_t& outFreeBytes);

// Human-readable name of the mounted filesystem, for Vault Settings'
// "Vault Information" screen -- e.g. "FAT12", "FAT16", "FAT32", "exFAT",
// "NTFS", "ext2", "ext3", "ext4". Returns an empty string if the volume's
// fsType doesn't match any known backend (shouldn't happen once
// ensureMounted() has succeeded) or the format/version can't be told apart
// (see fatGetFilesystemLabel / extGetFilesystemLabel for how each backend
// tells its variants apart).
std::string fsGetFilesystemLabel(int volId);

// ── Streaming read handles (used for media playback) ───────────────────
// The returned handle is one of FIL*/NtfsStream*/ExtStream* under the
// hood, already pushed onto the matching volumes[volId].open*Streams
// vector by fsOpenStream — same ownership/storage model as before this
// split (session_bridge.cpp's lockNative and virtual_block_device.cpp's
// unmountVolume still walk those vectors directly to force-close anything
// left open, and are unaffected by this header). Callers only ever pass
// the handle back into fsReadStream/fsCloseStream; nothing outside
// filesystems/*_backend.cpp needs to know its real type, matching how
// filesystem_bridge.cpp treated it as an opaque jlong before.
void* fsOpenStream(int volId, const std::string& path);
// Returns bytes read, or -1 if `handle` isn't a currently-open handle for
// this volume, or on any I/O error.
int32_t fsReadStream(int volId, void* handle, uint64_t offset, uint8_t* dest, size_t length);
void fsCloseStream(int volId, void* handle);

// ── Growing the file system to fill the volume ─────────────────────────
// After the container itself was expanded (containers/vc_expand.h) the file system inside still ends where it
// did: grows it into the added space in place -- NTFS (ntfsresize's grow path) and ext2/3/4 (resize2fs's
// engine). FAT/exFAT can't, and report kUnsupported when there is unallocated space. On kGrown the file
// system has been unmounted and mounted again; any handle obtained before (streams) is gone, which is why
// kBusy is returned while streams are open. Same locking precondition as the rest of this header.
FsGrowStatus fsGrowToFit(int volId);
