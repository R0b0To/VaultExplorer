// Host-filesystem front end of the transfer helpers: files and folders on the machine the
// program runs on (a desktop's disks, or app-private storage on Android), via
// std::filesystem. Paths cross the API as std::filesystem::path; the part and manifest names
// that xfer_split.h works with are UTF-8 strings and converted here.
//
// Not used for Android's SAF "content://" locations -- those are streams the Kotlin side
// provides, which plug into the stream-level API of xfer_split.h / xfer_hash.h instead.
#pragma once

#include <filesystem>
#include <memory>
#include <string>
#include <vector>

#include "xfer_hash.h"
#include "xfer_io.h"
#include "xfer_split.h"

namespace xfer {

std::filesystem::path pathFromUtf8(const std::string& utf8);
std::string utf8FromPath(const std::filesystem::path& p);

// Sequential reader of a regular file; null (and `error`) when it cannot be opened. `size`, if
// given, receives the file size.
std::unique_ptr<ByteSource> openFileSource(const std::filesystem::path& file, std::string* error = nullptr,
                                           uint64_t* size = nullptr);

// Creates (or truncates) `file`. Its discard() removes it again; a missing parent folder is an
// error, not created.
std::unique_ptr<ByteSink> createFileSink(const std::filesystem::path& file, std::string* error = nullptr);

// Hashes a file in one pass over `algos`.
Result hashFile(const std::filesystem::path& file, const std::vector<HashAlgo>& algos, Observer* obs,
                std::vector<Digest>& out, std::string* error = nullptr);

struct SplitSummary {
    std::string displayName;   // the source's file name, as used for the part names
    uint64_t totalSize = 0;
    int parts = 0;
};

// Splits `source` into "<name>.001", "<name>.002", ... of `chunkSize` bytes inside `destDir`
// (created if missing) and writes manifest.json beside them, best effort. See xfer_split.h
// for what stays behind on failure.
Result splitFile(const std::filesystem::path& source, const std::filesystem::path& destDir, uint64_t chunkSize,
                 Observer* obs, SplitSummary* summary = nullptr, std::string* error = nullptr);

// Joins the part sequence `firstPart` belongs to (see resolvePartSequence) into `output`. The
// output may not be one of the parts. A single picked file that is not part of any sequence is
// copied as is. The result is written under a temporary name beside `output` and renamed into
// place only when complete, so a failed or cancelled join leaves nothing half-written -- and a
// file that was already at `output` is untouched until the join has succeeded.
Result joinFiles(const std::filesystem::path& firstPart, const std::filesystem::path& output, Observer* obs,
                 std::string* error = nullptr);

// The same join into a sink the caller made (an Android SAF output, say). The parts are host
// files, found and opened one at a time. `outputHint`, when not empty, is where the sink's file
// will live: it is refused if that is one of the parts. On failure or cancel the sink is
// discarded, on success closed.
Result joinPartsTo(const std::filesystem::path& firstPart, ByteSink& out, const std::filesystem::path& outputHint,
                   Observer* obs, std::string* error = nullptr);

// True when `candidate` is one of the files joinPartsTo / joinFiles would read for `firstPart`. A caller that
// creates its output before joining (Android: the output document is made first) asks this first, so
// that creating it cannot replace a part.
bool isPartOfSequence(const std::filesystem::path& firstPart, const std::filesystem::path& candidate);

// The names of the part sequence `firstPart` belongs to (what joinFiles would read), in order.
std::vector<std::string> partSequenceNames(const std::filesystem::path& firstPart);

}  // namespace xfer
