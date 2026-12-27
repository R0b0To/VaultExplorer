#include <algorithm>
#include <cmath>
#include <cstring>

#include "media_internal.h"

namespace vemedia {

// Only built when FFmpeg is (media_stub.cpp answers otherwise).
bool available() { return true; }

namespace detail {

namespace {
constexpr int kReadBuffer = 1 << 20;   // one readAt per refill: a vault read costs far more than a memcpy
constexpr int kWriteBuffer = 256 << 10;
}  // namespace

// ───────────────────────────── Input ─────────────────────────────

Input::Input(ByteSource& src, const Hooks& hooks) {
    io_.src = &src;
    io_.hooks = &hooks;
    io_.size = src.size();
}

Input::~Input() {
    if (fmt_) avformat_close_input(&fmt_);  // custom IO: this does not free pb_
    if (pb_) {
        av_freep(&pb_->buffer);
        avio_context_free(&pb_);
    }
}

bool Input::cancelled() const { return io_.hooks && io_.hooks->cancelled && io_.hooks->cancelled(); }

int Input::interrupt(void* opaque) {
    auto* io = static_cast<Io*>(opaque);
    return io->hooks && io->hooks->cancelled && io->hooks->cancelled() ? 1 : 0;
}

int Input::readPacket(void* opaque, uint8_t* buf, int size) {
    auto* io = static_cast<Io*>(opaque);
    const int64_t n = io->src->readAt(io->pos, buf, static_cast<size_t>(size));
    if (n < 0) {
        io->ioError = true;
        return AVERROR(EIO);
    }
    if (n == 0) return AVERROR_EOF;
    io->pos += n;
    return static_cast<int>(n);
}

int64_t Input::seekPacket(void* opaque, int64_t offset, int whence) {
    auto* io = static_cast<Io*>(opaque);
    whence &= ~AVSEEK_FORCE;
    if (whence == AVSEEK_SIZE) return io->size >= 0 ? io->size : AVERROR(ENOSYS);
    int64_t target;
    switch (whence) {
        case SEEK_SET: target = offset; break;
        case SEEK_CUR: target = io->pos + offset; break;
        case SEEK_END:
            if (io->size < 0) return AVERROR(ENOSYS);
            target = io->size + offset;
            break;
        default: return AVERROR(EINVAL);
    }
    if (target < 0) return AVERROR(EINVAL);
    io->pos = target;
    return target;
}

Status Input::statusFor(int averror) const {
    if (io_.ioError) return Status::kIoError;
    if (cancelled() || averror == AVERROR_EXIT) return Status::kCancelled;
    if (averror == AVERROR(ENOMEM)) return Status::kNoMemory;
    if (averror == AVERROR_INVALIDDATA) return Status::kFailed;
    return Status::kFailed;
}

Status Input::open() {
    auto* buffer = static_cast<uint8_t*>(av_malloc(kReadBuffer));
    if (!buffer) return Status::kNoMemory;
    pb_ = avio_alloc_context(buffer, kReadBuffer, 0, &io_, readPacket, nullptr, seekPacket);
    if (!pb_) {
        av_free(buffer);
        return Status::kNoMemory;
    }
    fmt_ = avformat_alloc_context();
    if (!fmt_) return Status::kNoMemory;
    fmt_->pb = pb_;
    fmt_->flags |= AVFMT_FLAG_CUSTOM_IO;
    fmt_->interrupt_callback.callback = interrupt;
    fmt_->interrupt_callback.opaque = &io_;

    int r = avformat_open_input(&fmt_, "", nullptr, nullptr);  // frees fmt_ and nulls it on failure
    if (r < 0) {
        if (io_.ioError) return Status::kIoError;
        if (cancelled()) return Status::kCancelled;
        return Status::kUnsupported;  // not a container this build reads
    }
    r = avformat_find_stream_info(fmt_, nullptr);
    // An interrupted probe can "succeed" with half-known streams: a cancel is a cancel, whatever it returned.
    if (cancelled()) return Status::kCancelled;
    if (io_.ioError) return Status::kIoError;
    if (r < 0) return statusFor(r);

    startUs_ = fmt_->start_time != AV_NOPTS_VALUE ? fmt_->start_time : 0;
    durationUs_ = fmt_->duration != AV_NOPTS_VALUE && fmt_->duration > 0 ? fmt_->duration : 0;
    if (durationUs_ == 0) {
        for (unsigned i = 0; i < fmt_->nb_streams; ++i) {
            const AVStream* st = fmt_->streams[i];
            if (st->duration != AV_NOPTS_VALUE && st->duration > 0) {
                durationUs_ = std::max(durationUs_, toUs(st->duration, st->time_base));
            }
        }
    }
    return Status::kOk;
}

// ───────────────────────────── Output ─────────────────────────────

Output::Output(OutputSink& sink) : sink_(sink) {}

Output::~Output() {
    if (fmt_) {
        fmt_->pb = nullptr;
        avformat_free_context(fmt_);
    }
    if (pb_) {
        av_freep(&pb_->buffer);
        avio_context_free(&pb_);
    }
}

int Output::writePacket(void* opaque, const uint8_t* buf, int size) {
    auto* out = static_cast<Output*>(opaque);
    const int64_t n = out->sink_.write(buf, static_cast<size_t>(size));
    return n < 0 ? AVERROR(EIO) : static_cast<int>(n);
}

int64_t Output::seekPacket(void* opaque, int64_t offset, int whence) {
    auto* out = static_cast<Output*>(opaque);
    whence &= ~AVSEEK_FORCE;
    if (whence == AVSEEK_SIZE) return out->sink_.size();
    const int64_t r = out->sink_.seek(offset, whence);
    return r < 0 ? AVERROR(EIO) : r;
}

bool Output::create(const char* muxer) {
    if (avformat_alloc_output_context2(&fmt_, nullptr, muxer, nullptr) < 0 || !fmt_) return false;
    auto* buffer = static_cast<uint8_t*>(av_malloc(kWriteBuffer));
    if (!buffer) return false;
    pb_ = avio_alloc_context(buffer, kWriteBuffer, 1, this, nullptr, writePacket, seekPacket);
    if (!pb_) {
        av_free(buffer);
        return false;
    }
    fmt_->pb = pb_;
    fmt_->flags |= AVFMT_FLAG_CUSTOM_IO | AVFMT_FLAG_BITEXACT;  // no library-version tags: the output is only the media
    return true;
}

bool Output::writeHeader() {
    if (avformat_write_header(fmt_, nullptr) < 0) return false;
    headerWritten_ = true;
    return true;
}

bool Output::writeTrailer() {
    if (!headerWritten_) return false;
    const int r = av_write_trailer(fmt_);
    avio_flush(pb_);
    return r >= 0 && !sink_.failed();
}

// ───────────────────────────── names ─────────────────────────────

std::string videoMimeOf(AVCodecID id) {
    switch (id) {
        case AV_CODEC_ID_H264: return "video/avc";
        case AV_CODEC_ID_HEVC: return "video/hevc";
        case AV_CODEC_ID_VP8: return "video/x-vnd.on2.vp8";
        case AV_CODEC_ID_VP9: return "video/x-vnd.on2.vp9";
        case AV_CODEC_ID_AV1: return "video/av01";
        case AV_CODEC_ID_MPEG4: return "video/mp4v-es";
        case AV_CODEC_ID_H263: return "video/3gpp";
        case AV_CODEC_ID_MPEG2VIDEO: return "video/mpeg2";
        case AV_CODEC_ID_MPEG1VIDEO: return "video/mpeg";
        case AV_CODEC_ID_MJPEG: return "video/mjpeg";
        case AV_CODEC_ID_THEORA: return "video/theora";
        case AV_CODEC_ID_VC1: return "video/wvc1";
        case AV_CODEC_ID_WMV3: return "video/wmv3";
        default: break;
    }
    const char* name = avcodec_get_name(id);
    return std::string("video/") + (name ? name : "unknown");
}

std::string audioMimeOf(AVCodecID id) {
    switch (id) {
        case AV_CODEC_ID_AAC:
        case AV_CODEC_ID_AAC_LATM: return "audio/mp4a-latm";
        case AV_CODEC_ID_MP3: return "audio/mpeg";
        case AV_CODEC_ID_MP2: return "audio/mpeg-L2";
        case AV_CODEC_ID_MP1: return "audio/mpeg-L1";
        case AV_CODEC_ID_OPUS: return "audio/opus";
        case AV_CODEC_ID_VORBIS: return "audio/vorbis";
        case AV_CODEC_ID_FLAC: return "audio/flac";
        case AV_CODEC_ID_AC3: return "audio/ac3";
        case AV_CODEC_ID_EAC3: return "audio/eac3";
        case AV_CODEC_ID_ALAC: return "audio/alac";
        case AV_CODEC_ID_AMR_NB: return "audio/3gpp";
        case AV_CODEC_ID_AMR_WB: return "audio/amr-wb";
        case AV_CODEC_ID_WMAV1:
        case AV_CODEC_ID_WMAV2: return "audio/x-ms-wma";
        case AV_CODEC_ID_DTS: return "audio/vnd.dts";
        default: break;
    }
    if (id >= AV_CODEC_ID_FIRST_AUDIO && id < AV_CODEC_ID_ADPCM_IMA_QT && id != AV_CODEC_ID_NONE) {
        // The PCM family (and a few raw ones) all read as "raw" to the UI.
        const char* name = avcodec_get_name(id);
        if (name && std::strncmp(name, "pcm_", 4) == 0) return "audio/raw";
    }
    const char* name = avcodec_get_name(id);
    return std::string("audio/") + (name ? name : "unknown");
}

// ───────────────────────────── video container choice ─────────────────────────────

bool startsByByteSeek(const AVFormatContext* f) {
    const char* n = f && f->iformat && f->iformat->name ? f->iformat->name : "";
    return std::strcmp(n, "mpegts") == 0 || std::strcmp(n, "mpeg") == 0;
}

bool isAttachedPicture(const AVStream* st) { return (st->disposition & AV_DISPOSITION_ATTACHED_PIC) != 0; }

int rotationOf(const AVStream* st) {
    const AVPacketSideData* sd = av_packet_side_data_get(st->codecpar->coded_side_data, st->codecpar->nb_coded_side_data,
                                                         AV_PKT_DATA_DISPLAYMATRIX);
    if (!sd || sd->size < 9 * 4) return 0;
    const double ccw = av_display_rotation_get(reinterpret_cast<const int32_t*>(sd->data));
    if (std::isnan(ccw)) return 0;
    int deg = static_cast<int>(std::lround(-ccw));  // the file records counter-clockwise; the editors speak clockwise
    deg %= 360;
    if (deg < 0) deg += 360;
    return (deg / 90 * 90) % 360;  // an odd angle is left out rather than guessed
}

namespace {

bool webmCan(AVCodecID id) {
    return id == AV_CODEC_ID_VP8 || id == AV_CODEC_ID_VP9 || id == AV_CODEC_ID_AV1 || id == AV_CODEC_ID_VORBIS ||
           id == AV_CODEC_ID_OPUS;
}

bool muxerCan(const AVOutputFormat* of, AVCodecID id) {
    return of && avformat_query_codec(of, id, FF_COMPLIANCE_NORMAL) == 1;
}

}  // namespace

Status planVideo(AVFormatContext* in, VideoPlan& plan) {
    plan = VideoPlan{};
    std::vector<int> audio;
    for (unsigned i = 0; i < in->nb_streams; ++i) {
        const AVStream* st = in->streams[i];
        const AVCodecParameters* cp = st->codecpar;
        if (cp->codec_type == AVMEDIA_TYPE_VIDEO && plan.videoIndex < 0 && !isAttachedPicture(st)) {
            plan.videoIndex = static_cast<int>(i);
        } else if (cp->codec_type == AVMEDIA_TYPE_AUDIO && cp->codec_id != AV_CODEC_ID_NONE) {
            audio.push_back(static_cast<int>(i));
        }
    }
    if (plan.videoIndex < 0) return Status::kUnsupported;
    const AVCodecID vid = in->streams[plan.videoIndex]->codecpar->codec_id;

    struct Candidate {
        const char* muxer;
        const char* ext;
    };
    // WebM only when every track is a codec WebM can hold (Android's rule); then MP4; then Matroska, which takes
    // nearly anything.
    const Candidate candidates[] = {{"webm", "webm"}, {"mp4", "mp4"}, {"matroska", "mkv"}};
    int bestDropped = INT32_MAX;
    for (const Candidate& c : candidates) {
        const AVOutputFormat* of = av_guess_format(c.muxer, nullptr, nullptr);
        if (!of) continue;
        const bool isWebm = std::strcmp(c.muxer, "webm") == 0;
        if (isWebm ? !webmCan(vid) : !muxerCan(of, vid)) continue;
        std::vector<int> kept;
        int dropped = 0;
        for (int ai : audio) {
            const AVCodecID aid = in->streams[ai]->codecpar->codec_id;
            if (isWebm ? webmCan(aid) : muxerCan(of, aid)) kept.push_back(ai);
            else ++dropped;
        }
        if (dropped < bestDropped) {
            bestDropped = dropped;
            plan.muxer = c.muxer;
            plan.extension = c.ext;
            plan.audioKept = std::move(kept);
            plan.audioDropped = dropped;
        }
        if (dropped == 0) break;  // the first container that holds everything
    }
    return plan.muxer ? Status::kOk : Status::kUnsupported;
}

}  // namespace detail
}  // namespace vemedia
