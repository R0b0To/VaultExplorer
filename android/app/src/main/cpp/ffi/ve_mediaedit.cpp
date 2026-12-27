// Media editing (ABI 23): probe, waveform and lossless cut / AAC re-encode of audio and video, in place in a vault or on
// the host. mediaedit/ does the work over FFmpeg; this file is the C boundary: where the bytes come from, where the
// output goes (straight to a host path, or through the bounded spool into the vault in order), JSON answers, progress
// events and cancellation.
//
// Nothing here logs a path or a name.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <new>
#include <string>
#include <vector>

#include "../mediaedit/media_edit.h"
#include "../platform/engine_hooks.h"
#include "ve_engine.h"
#include "ve_events_internal.h"
#include "ve_sources.h"

namespace {

using namespace vemedia;

// An output up to this stays in memory on its way into a vault; a bigger one spills into the staging directory.
constexpr size_t kSpoolMemoryCap = 64u << 20;
constexpr size_t kCommitChunk = 4u << 20;

int32_t toCode(Status s) {
    switch (s) {
        case Status::kOk: return VE_OK;
        case Status::kUnsupported: return VE_ERR_UNSUPPORTED;
        case Status::kCancelled: return VE_ERR_CANCELLED;
        case Status::kNoMemory: return VE_ERR_NO_MEMORY;
        case Status::kSegmentTooShort: return VE_ERR_SEGMENT_TOO_SHORT;
        case Status::kFailed:
        case Status::kIoError: break;
    }
    return VE_ERR_FAILED;
}

// ───── a small JSON writer: what the answers need and no more ─────
class Json {
public:
    Json& open(char c) {
        sep();
        out_ += c;
        first_ = true;
        return *this;
    }
    Json& close(char c) {
        out_ += c;
        first_ = false;
        return *this;
    }
    Json& key(const char* k) {
        sep();
        quote(k);
        out_ += ':';
        first_ = true;
        return *this;
    }
    Json& str(const std::string& v) {
        sep();
        quote(v);
        return *this;
    }
    // "" is how the engine says "none".
    Json& strOrNull(const std::string& v) { return v.empty() ? null() : str(v); }
    Json& num(int64_t v) {
        sep();
        out_ += std::to_string(v);
        return *this;
    }
    Json& numOrNull(int64_t v) { return v < 0 ? null() : num(v); }
    Json& real(double v) {
        sep();
        char b[32];
        std::snprintf(b, sizeof(b), "%.6g", v);
        out_ += b;
        return *this;
    }
    Json& boolean(bool v) {
        sep();
        out_ += v ? "true" : "false";
        return *this;
    }
    Json& null() {
        sep();
        out_ += "null";
        return *this;
    }
    const std::string& text() const { return out_; }

private:
    void sep() {
        if (!first_) out_ += ',';
        first_ = false;
    }
    void quote(const std::string& s) {
        out_ += '"';
        for (unsigned char c : s) {
            if (c == '"' || c == '\\') {
                out_ += '\\';
                out_ += static_cast<char>(c);
            } else if (c < 0x20) {
                char b[8];
                std::snprintf(b, sizeof(b), "\\u%04x", c);
                out_ += b;
            } else {
                out_ += static_cast<char>(c);
            }
        }
        out_ += '"';
    }
    std::string out_;
    bool first_ = true;
};

int32_t giveBytes(const uint8_t* data, size_t len, ve_buffer* out) {
    auto* mem = static_cast<uint8_t*>(std::malloc(len ? len : 1));
    if (!mem) return VE_ERR_NO_MEMORY;
    if (len) std::memcpy(mem, data, len);
    out->data = mem;
    out->len = len;
    return VE_OK;
}
int32_t giveText(const std::string& s, ve_buffer* out) {
    return giveBytes(reinterpret_cast<const uint8_t*>(s.data()), s.size(), out);
}

// Runs fn(source) on a vault file (vol_id >= 0) or a host file.
template <class Fn>
int32_t withSource(int32_t vol_id, const char* path, Fn&& fn) {
    if (vol_id >= 0) return vesrc::withVaultSource(vol_id, path, 0, fn);
    vesrc::HostSource src{std::string(path)};
    if (!src.ok() || src.size() <= 0) return VE_ERR_FAILED;
    return fn(src);
}

// Progress for op [opId] as events, not more often than every half percent.
Hooks hooksFor(int32_t op_id, bool progress) {
    Hooks h;
    if (op_id > 0) h.cancelled = [op_id] { return isCopyCancelled(op_id); };
    if (op_id > 0 && progress) {
        h.progress = [op_id, last = int64_t{-1}](double f) mutable {
            const int64_t m = static_cast<int64_t>(std::lround(f * 1e6));
            if (m >= 1000000 || last < 0 || m - last >= 5000) {
                last = m;
                veReportMediaProgress(op_id, 0, m);
            }
        };
    }
    return h;
}

void hostRemove(const char* utf8) {
    std::error_code ec;
    std::filesystem::remove(std::filesystem::path(std::u8string(utf8, utf8 + std::strlen(utf8))), ec);
}

// Streams a finished spool into the vault, in order from offset 0 (the one way every vault kind accepts), then settles
// it. A failed or cancelled commit removes what it wrote.
int32_t commitToVault(SpoolSink& spool, int32_t vol_id, const char* path, int32_t op_id) {
    int32_t rc = VE_OK;
    const int64_t total = spool.size();
    const bool all = spool.drain(kCommitChunk, [&](int64_t offset, const uint8_t* data, size_t len) {
        if (op_id > 0 && isCopyCancelled(op_id)) {
            rc = VE_ERR_CANCELLED;
            return false;
        }
        rc = ve_write_file_chunk(vol_id, path, offset, data, len);
        if (rc == VE_OK && total > 0) {
            veReportMediaProgress(op_id, 1, static_cast<int64_t>((offset + static_cast<int64_t>(len)) * 1000000 / total));
        }
        return rc == VE_OK;
    });
    if (!all && rc == VE_OK) rc = VE_ERR_FAILED;
    if (rc == VE_OK) {
        const int32_t fin = ve_fv_finish_write(vol_id, path);
        // A block container has nothing to settle and says it is not a folder vault.
        if (fin != VE_OK && fin != VE_ERR_NOT_UNLOCKED) rc = fin;
    }
    if (rc != VE_OK) ve_delete_file(vol_id, path);
    return rc;
}

void writeVideoProbe(Json& j, const VideoProbe& p) {
    j.open('{');
    j.key("durationUs").num(p.durationUs);
    j.key("width").num(p.width);
    j.key("height").num(p.height);
    j.key("rotationDegrees").num(p.rotationDegrees);
    j.key("hasVideo").boolean(p.hasVideo);
    j.key("hasAudio").boolean(p.hasAudio);
    j.key("videoMime").strOrNull(p.videoMime);
    j.key("audioMime").strOrNull(p.audioMime);
    j.key("videoBitrate").numOrNull(p.videoBitrate);
    j.key("audioBitrate").numOrNull(p.audioBitrate);
    j.key("frameRate");
    if (p.frameRate > 0) j.real(p.frameRate);
    else j.null();
    j.key("audioSampleRate").numOrNull(p.hasAudio ? p.audioSampleRate : -1);
    j.key("audioChannels").numOrNull(p.hasAudio ? p.audioChannels : -1);
    j.key("keyframesUs").open('[');
    for (int64_t k : p.keyframesUs) j.num(k);
    j.close(']');
    j.key("keyframesComplete").boolean(p.keyframesComplete);
    j.key("outputExtension").str(p.outputExtension);
    j.key("hasSubtitles").boolean(p.hasSubtitles);
    j.key("subtitleTracks").num(p.subtitleTracks);
    j.key("creationDate").strOrNull(p.creationDate);
    j.close('}');
}

void writeAudioProbe(Json& j, const AudioProbe& p) {
    j.open('{');
    j.key("durationUs").num(p.durationUs);
    j.key("mime").strOrNull(p.mime);
    j.key("bitrate").numOrNull(p.bitrate);
    j.key("sampleRate").numOrNull(p.sampleRate > 0 ? p.sampleRate : -1);
    j.key("channels").numOrNull(p.channels > 0 ? p.channels : -1);
    j.key("outputExtension").str(p.outputExtension);
    j.key("cutSupported").boolean(p.cutSupported);
    j.key("reencode").boolean(p.reencode);
    j.key("unsupportedReason").strOrNull(p.unsupportedReason);
    j.key("canCompress").boolean(p.canCompress);
    j.close('}');
}

}  // namespace

extern "C" VE_API int32_t ve_media_available(void) { return vemedia::available() ? 1 : 0; }

extern "C" VE_API int32_t ve_media_probe_video(int32_t vol_id, const char* path, int32_t include_keyframes,
                                               int32_t op_id, ve_buffer* json_out) {
    if (!json_out) return VE_ERR_INVALID_ARG;
    json_out->data = nullptr;
    json_out->len = 0;
    if (!path || !*path) return VE_ERR_INVALID_ARG;
    try {
        return withSource(vol_id, path, [&](ByteSource& src) -> int32_t {
            VideoProbe p;
            const Status st = probeVideo(src, include_keyframes != 0, hooksFor(op_id, false), p);
            if (st != Status::kOk) return toCode(st);
            Json j;
            writeVideoProbe(j, p);
            return giveText(j.text(), json_out);
        });
    } catch (const std::bad_alloc&) {
        return VE_ERR_NO_MEMORY;
    } catch (...) {
        return VE_ERR_EXCEPTION;
    }
}

extern "C" VE_API int32_t ve_media_probe_audio(int32_t vol_id, const char* path, const char* source_extension,
                                               int32_t op_id, ve_buffer* json_out) {
    if (!json_out) return VE_ERR_INVALID_ARG;
    json_out->data = nullptr;
    json_out->len = 0;
    if (!path || !*path) return VE_ERR_INVALID_ARG;
    try {
        return withSource(vol_id, path, [&](ByteSource& src) -> int32_t {
            AudioProbe p;
            const Status st = probeAudio(src, source_extension ? source_extension : "", hooksFor(op_id, false), p);
            if (st != Status::kOk) return toCode(st);
            Json j;
            writeAudioProbe(j, p);
            return giveText(j.text(), json_out);
        });
    } catch (const std::bad_alloc&) {
        return VE_ERR_NO_MEMORY;
    } catch (...) {
        return VE_ERR_EXCEPTION;
    }
}

extern "C" VE_API int32_t ve_media_waveform(int32_t vol_id, const char* path, int32_t op_id, ve_buffer* peaks_out,
                                            double* peaks_per_second, int32_t* complete) {
    if (!peaks_out || !peaks_per_second || !complete) return VE_ERR_INVALID_ARG;
    peaks_out->data = nullptr;
    peaks_out->len = 0;
    *peaks_per_second = 0;
    *complete = 0;
    if (!path || !*path) return VE_ERR_INVALID_ARG;
    try {
        return withSource(vol_id, path, [&](ByteSource& src) -> int32_t {
            Waveform w;
            const Status st = waveform(src, hooksFor(op_id, true), w);
            if (st != Status::kOk) return toCode(st);
            *peaks_per_second = w.peaksPerSecond;
            *complete = w.complete ? 1 : 0;
            return giveBytes(w.peaks.data(), w.peaks.size(), peaks_out);
        });
    } catch (const std::bad_alloc&) {
        return VE_ERR_NO_MEMORY;
    } catch (...) {
        return VE_ERR_EXCEPTION;
    }
}

extern "C" VE_API int32_t ve_media_cut(int32_t kind, int32_t vol_id, const char* path, const char* source_extension,
                                       const int64_t* ranges_us, int32_t n_ranges,
                                       int32_t compress_bitrate_per_channel, const char* output_path,
                                       const char* temp_dir, int32_t op_id, ve_buffer* json_out) {
    if (!json_out) return VE_ERR_INVALID_ARG;
    json_out->data = nullptr;
    json_out->len = 0;
    if (!path || !*path || !output_path || !*output_path || !ranges_us || n_ranges <= 0 || n_ranges > 1000 ||
        (kind != VE_MEDIA_VIDEO && kind != VE_MEDIA_AUDIO) || std::strcmp(path, output_path) == 0) {
        return VE_ERR_INVALID_ARG;
    }
    const bool toHost = vol_id < 0;
    try {
        std::vector<Range> ranges;
        ranges.reserve(static_cast<size_t>(n_ranges));
        for (int32_t i = 0; i < n_ranges; ++i) ranges.push_back({ranges_us[2 * i], ranges_us[2 * i + 1]});
        return withSource(vol_id, path, [&](ByteSource& src) -> int32_t {
            const Hooks hooks = hooksFor(op_id, true);
            CutResult result;
            auto cut = [&](OutputSink& sink) {
                return kind == VE_MEDIA_VIDEO
                           ? cutVideo(src, ranges, sink, hooks, result)
                           : cutAudio(src, source_extension ? source_extension : "", ranges, compress_bitrate_per_channel,
                                      sink, hooks, result);
            };
            if (toHost) {
                HostFileSink sink{std::string(output_path)};
                if (!sink.ok()) return VE_ERR_FAILED;
                Status st = cut(sink);
                if (st == Status::kOk && !sink.close()) st = Status::kIoError;
                if (st != Status::kOk) {
                    sink.close();
                    hostRemove(output_path);
                    return toCode(st);
                }
            } else {
                SpoolSink spool(temp_dir ? temp_dir : "", kSpoolMemoryCap);
                const Status st = cut(spool);
                if (st != Status::kOk) return toCode(st);
                const int32_t rc = commitToVault(spool, vol_id, output_path, op_id);
                if (rc != VE_OK) return rc;
            }
            Json j;
            j.open('{');
            j.key("droppedAudioTracks").num(result.droppedAudioTracks);
            j.key("actualRangesUs").open('[');
            for (const Range& r : result.actualRanges) {
                j.open('[').num(r.startUs).num(r.endUs).close(']');
            }
            j.close(']');
            j.close('}');
            return giveText(j.text(), json_out);
        });
    } catch (const std::bad_alloc&) {
        return VE_ERR_NO_MEMORY;
    } catch (...) {
        return VE_ERR_EXCEPTION;
    }
}
