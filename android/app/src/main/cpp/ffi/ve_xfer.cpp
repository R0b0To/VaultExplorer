// Desktop C ABI for the container splitter / joiner (see ve_engine.h, "split and join"). The logic is
// xfer/ (part naming, sequence resolution, manifest, copy loops, clean-up on failure), shared with
// Android's JNI bridge (jni/xfer_bridge.cpp, behind SplitJoinHandlers.kt); this file only carries
// host paths in and a result out.
#include "ve_engine.h"

#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <exception>
#include <filesystem>
#include <string>

#include "../platform/xfer_observer.h"
#include "../xfer/xfer_host.h"

namespace {

namespace fs = std::filesystem;

// Hands the message (UTF-8, may be empty) to the caller in a malloc'd ve_buffer.
void emitMessage(const std::string& msg, ve_buffer* out) {
    if (!out) return;
    out->data = nullptr;
    out->len = 0;
    if (msg.empty()) return;
    auto* mem = static_cast<uint8_t*>(std::malloc(msg.size()));
    if (!mem) return;
    std::memcpy(mem, msg.data(), msg.size());
    out->data = mem;
    out->len = msg.size();
}

int32_t toCode(xfer::Result r) {
    switch (r) {
        case xfer::Result::Ok: return VE_OK;
        case xfer::Result::Cancelled: return VE_ERR_CANCELLED;
        default: return VE_ERR_FAILED;
    }
}

}  // namespace

extern "C" VE_API int32_t ve_xfer_split(const char* source_path, const char* dest_dir, uint64_t chunk_size,
                                        int32_t op_id, ve_buffer* error_out) {
    emitMessage("", error_out);
    if (!source_path || !dest_dir || chunk_size == 0) {
        emitMessage("sourceUri, destinationPath, and a positive chunkSizeBytes are required", error_out);
        return VE_ERR_INVALID_ARG;
    }
    try {
        EngineXferObserver obs(op_id);
        std::string error;
        const xfer::Result r = xfer::splitFile(xfer::pathFromUtf8(source_path), xfer::pathFromUtf8(dest_dir),
                                               chunk_size, &obs, nullptr, &error);
        if (r == xfer::Result::Failed) emitMessage(error, error_out);
        return toCode(r);
    } catch (const std::exception& e) {
        emitMessage(e.what(), error_out);
        return VE_ERR_EXCEPTION;
    }
}

extern "C" VE_API int32_t ve_xfer_join(const char* first_part_path, const char* output_path, int32_t op_id,
                                       ve_buffer* error_out) {
    emitMessage("", error_out);
    if (!first_part_path || !output_path) {
        emitMessage("firstPartUri and destinationPath are required", error_out);
        return VE_ERR_INVALID_ARG;
    }
    try {
        const fs::path output = xfer::pathFromUtf8(output_path);
        // The output may sit in a folder that does not exist yet (the tool offers one next to the parts or a
        // new one); the shared join itself never creates folders.
        std::error_code ec;
        if (output.has_parent_path()) fs::create_directories(output.parent_path(), ec);
        EngineXferObserver obs(op_id);
        std::string error;
        const xfer::Result r = xfer::joinFiles(xfer::pathFromUtf8(first_part_path), output, &obs, &error);
        if (r == xfer::Result::Failed) emitMessage(error, error_out);
        return toCode(r);
    } catch (const std::exception& e) {
        emitMessage(e.what(), error_out);
        return VE_ERR_EXCEPTION;
    }
}
