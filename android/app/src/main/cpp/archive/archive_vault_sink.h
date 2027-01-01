#pragma once
// Writes what archiveExtractAll decodes straight into a mounted volume. For a folder vault (gocryptfs / Cryptomator /
// CryFS) that means an extraction needs no plaintext copy on the device: every piece is encrypted as it arrives.
// Disk images use the same class through a small Store adapter, for the rule below.
//
// An existing file is never opened for writing. Its replacement is written next to it under a temporary name and
// swapped in by commit(), once the archive has been read. So a wrong passphrase or a damaged entry leaves the old
// file as it was, and an archive holding a file with its own name can't pull the source out from under the reader.
//
// One extraction on one thread: construct, hand the methods to archiveExtractAll, then commit().

#include <cstddef>
#include <cstdint>
#include <string>
#include <unordered_set>
#include <utility>
#include <vector>

#include "../foldervault/fv_vault.h"

// Store: beginBatchWrite, endBatchWrite, createDirectory (true if already there), writeFileChunk (offset 0 creates
// or empties), finishWrite, getFileSize (-1 for missing AND for a folder), setLastModifiedTime, deleteFile,
// renameFile (refuses an existing destination is fine), spaceInfo, closed. fv::Vault is one.
template <class Store>
class ArchiveVolumeSink {
public:
    /// [baseDir] is the destination folder in the vault: '/'-separated, no leading or trailing '/', "" = root.
    ArchiveVolumeSink(Store& vault, std::string baseDir, uint64_t spaceSlackBytes)
        : vault_(vault), base_(std::move(baseDir)), slack_(spaceSlackBytes) {
        vault_.beginBatchWrite();
    }
    ~ArchiveVolumeSink() {
        discard();
        vault_.endBatchWrite();
    }
    ArchiveVolumeSink(const ArchiveVolumeSink&) = delete;
    ArchiveVolumeSink& operator=(const ArchiveVolumeSink&) = delete;

    /// The engine's makeDir.
    bool makeDir(const std::string& relPath) { return ensureDirs(join(relPath)); }

    /// The engine's writeFileChunk. False ends the run: the vault is full, closed, or refusing file after file.
    bool write(const std::string& relPath, uint64_t offset, const uint8_t* data, size_t length) {
        if (relPath != rel_) start(relPath);
        // Nothing is created until there are bytes to put in it (or finish() says the file is empty), so a wrong
        // passphrase leaves no empty files behind.
        if (length == 0 || failed_) return !fatal_;
        if (!open_) open();
        if (!failed_ && !vault_.writeFileChunk(target_, static_cast<int64_t>(offset), data, length)) fail(length);
        return !fatal_;
    }

    /// The engine's finishFile.
    bool finish(const std::string& relPath, uint64_t totalBytes) {
        if (relPath != rel_) start(relPath);
        if (!failed_ && !open_) open();  // an empty file
        bool replaces = false;
        if (!failed_) {
            if (vault_.finishWrite(target_)) {
                open_ = false;
                failuresInARow_ = 0;
                replaces = target_ != path_;
                if (replaces) replacements_.push_back({target_, path_, 0});
            } else {
                fail(totalBytes);
            }
        }
        if (failed_ && !fatal_) ++skipped_;
        finishedRel_ = relPath;
        finishedFailed_ = failed_;
        finishedReplaces_ = replaces;
        rel_.clear();
        return !fatal_;
    }

    /// The engine's setModifiedTime: right after finish() for a file, after the last entry for folders.
    void setModified(const std::string& relPath, int64_t epochSeconds) {
        if (relPath == finishedRel_) {
            finishedRel_.clear();
            if (finishedFailed_) return;
            if (finishedReplaces_) {
                replacements_.back().modified = epochSeconds;
                return;
            }
        } else {
            folderTimes_.emplace_back(join(relPath), epochSeconds);
        }
        vault_.setLastModifiedTime(join(relPath), epochSeconds);
    }

    /// Swaps the replacements in. Call once after archiveExtractAll returns, whatever it returned: everything
    /// waiting here was written completely.
    void commit() {
        discard();
        if (replacements_.empty()) return;
        for (const Replacement& r : replacements_) {
            if (swapIn(r)) {
                if (r.modified > 0) vault_.setLastModifiedTime(r.path, r.modified);
            } else {
                vault_.deleteFile(r.temp);
                ++skipped_;
            }
        }
        replacements_.clear();
        for (const auto& f : folderTimes_) vault_.setLastModifiedTime(f.first, f.second);  // the renames moved them
    }

    bool outOfSpace() const { return outOfSpace_; }
    /// Files the vault refused (a name it can't hold, a folder in the way) while the run carried on.
    int skipped() const { return skipped_; }

private:
    static constexpr int kMaxFailuresInARow = 16;

    struct Replacement {
        std::string temp, path;
        int64_t modified;
    };

    std::string join(const std::string& rel) const { return base_.empty() ? rel : base_ + "/" + rel; }

    static std::string parentOf(const std::string& path) {
        const size_t slash = path.rfind('/');
        return slash == std::string::npos ? std::string() : path.substr(0, slash);
    }

    // Each folder is created once; createDirectory answers true for one that is already there.
    bool ensureDirs(const std::string& path) {
        bool ok = true;
        for (size_t end = 0; !path.empty() && end != std::string::npos;) {
            end = path.find('/', end + 1);
            const std::string dir = path.substr(0, end);
            if (made_.count(dir)) continue;
            ok = vault_.createDirectory(dir);
            if (ok) made_.insert(dir);
        }
        return ok;
    }

    std::string freeSibling(const std::string& path) {
        const std::string parent = parentOf(path);
        const std::string stem = (parent.empty() ? std::string() : parent + "/") + ".ve-extract-";
        std::string name;
        do {
            name = stem + std::to_string(++tempCounter_) + ".part";
        } while (vault_.getFileSize(name) >= 0);
        return name;
    }

    void start(const std::string& relPath) {
        discard();
        rel_ = relPath;
        path_ = join(relPath);
        failed_ = false;
    }

    void open() {
        ensureDirs(parentOf(path_));
        target_ = vault_.getFileSize(path_) < 0 ? path_ : freeSibling(path_);
        static const uint8_t kNothing = 0;
        if (vault_.writeFileChunk(target_, 0, &kNothing, 0)) open_ = true;
        else fail(0);
    }

    // Drops an unfinished file. [target_] is a name this run made up or one that held no file, so nothing of the
    // user's can be removed; getFileSize also answers -1 for a folder, which is therefore never deleted.
    void discard() {
        if (!open_) return;
        open_ = false;
        vault_.finishWrite(target_);  // releases the write handle, if a failed write has not already
        if (vault_.getFileSize(target_) >= 0) vault_.deleteFile(target_);
    }

    void fail(uint64_t bytes) {
        const bool full = isFull(bytes);  // asked before the partial file gives its space back
        discard();
        failed_ = true;
        if (full) outOfSpace_ = fatal_ = true;
        else if (++failuresInARow_ >= kMaxFailuresInARow || vault_.closed()) fatal_ = true;
    }

    bool isFull(uint64_t bytes) {
        int64_t total = 0, freeBytes = 0;
        if (!vault_.spaceInfo(total, freeBytes) || total <= 0 || freeBytes < 0) return false;
        return static_cast<uint64_t>(freeBytes) < bytes + slack_;
    }

    bool swapIn(const Replacement& r) {
        if (vault_.getFileSize(r.path) < 0) return vault_.renameFile(r.temp, r.path);
        const std::string backup = freeSibling(r.path);
        if (!vault_.renameFile(r.path, backup)) return false;
        if (!vault_.renameFile(r.temp, r.path)) {
            vault_.renameFile(backup, r.path);
            return false;
        }
        vault_.deleteFile(backup);
        return true;
    }

    Store& vault_;
    const std::string base_;
    const uint64_t slack_;

    std::unordered_set<std::string> made_;
    std::vector<Replacement> replacements_;
    std::vector<std::pair<std::string, int64_t>> folderTimes_;

    std::string rel_, path_, target_;  // the file being written
    bool open_ = false, failed_ = false;

    std::string finishedRel_;  // the last finished file, for the setModified call that follows it
    bool finishedFailed_ = false, finishedReplaces_ = false;

    bool fatal_ = false, outOfSpace_ = false;
    int failuresInARow_ = 0, skipped_ = 0, tempCounter_ = 0;
};

using ArchiveVaultSink = ArchiveVolumeSink<fv::Vault>;
