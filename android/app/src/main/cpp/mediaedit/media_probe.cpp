#include <chrono>
#include <cstring>

#include "media_internal.h"

namespace vemedia {

using namespace detail;
using Clock = std::chrono::steady_clock;

namespace {

// The first video packet at or after the file's start: its pts - dts is the reorder delay an index (which holds dts)
// is short by. 0 when there is none or the stream has no reordering.
int64_t firstKeyframeDelay(Input& in, int vidx) {
    AVFormatContext* fmt = in.fmt();
    if (av_seek_frame(fmt, -1, in.startUs(), AVSEEK_FLAG_BACKWARD) < 0) return 0;
    AVPacket* pkt = av_packet_alloc();
    if (!pkt) return 0;
    int64_t delay = 0;
    for (int i = 0; i < 400; ++i) {
        if (av_read_frame(fmt, pkt) < 0) break;
        const bool match = pkt->stream_index == vidx;
        if (match && pkt->pts != AV_NOPTS_VALUE && pkt->dts != AV_NOPTS_VALUE) delay = pkt->pts - pkt->dts;
        av_packet_unref(pkt);
        if (match) break;
    }
    av_packet_free(&pkt);
    return delay > 0 ? delay : 0;
}

// The video track's keyframes, as presentation times from the file's start.
void scanKeyframes(Input& in, int vidx, const Hooks& hooks, VideoProbe& out) {
    AVFormatContext* fmt = in.fmt();
    AVStream* st = fmt->streams[vidx];
    const std::string fmtName = fmt->iformat && fmt->iformat->name ? fmt->iformat->name : "";

    // MP4 / MOV: the sample tables are read when the file is opened, so every keyframe is known for free.
    if (fmtName.find("mov") != std::string::npos) {
        const int n = avformat_index_get_entries_count(st);
        if (n > 0) {
            const int64_t delay = firstKeyframeDelay(in, vidx);
            for (int i = 0; i < n; ++i) {
                const AVIndexEntry* e = avformat_index_get_entry(st, i);
                if (e && (e->flags & AVINDEX_KEYFRAME)) {
                    out.keyframesUs.push_back(toUs(e->timestamp + delay, st->time_base) - in.startUs());
                }
                if (static_cast<int>(out.keyframesUs.size()) >= kMaxKeyframes) break;
            }
            if (!out.keyframesUs.empty()) {
                out.keyframesComplete = static_cast<int>(out.keyframesUs.size()) < kMaxKeyframes;
                return;
            }
        }
    }

    // Everything else: read the video packets and note the keyframes. The other tracks are told to be skipped, which
    // spares the demuxer building their packets (the bytes still have to be read: the container has no index to jump by).
    for (unsigned i = 0; i < fmt->nb_streams; ++i) {
        if (static_cast<int>(i) != vidx) fmt->streams[i]->discard = AVDISCARD_ALL;
    }
    AVPacket* pkt = av_packet_alloc();
    if (!pkt) return;
    const auto started = Clock::now();
    bool reachedEnd = false;
    for (;;) {
        if (in.cancelled()) break;
        if (std::chrono::duration_cast<std::chrono::milliseconds>(Clock::now() - started).count() > kKeyframeScanBudgetMs) break;
        const int r = av_read_frame(fmt, pkt);
        if (r < 0) {
            reachedEnd = r == AVERROR_EOF;
            break;
        }
        if (pkt->stream_index == vidx && (pkt->flags & AV_PKT_FLAG_KEY)) {
            const int64_t ts = pkt->pts != AV_NOPTS_VALUE ? pkt->pts : pkt->dts;
            if (ts != AV_NOPTS_VALUE) out.keyframesUs.push_back(toUs(ts, st->time_base) - in.startUs());
        }
        av_packet_unref(pkt);
        if (static_cast<int>(out.keyframesUs.size()) >= kMaxKeyframes) break;
    }
    av_packet_free(&pkt);
    out.keyframesComplete = reachedEnd && static_cast<int>(out.keyframesUs.size()) < kMaxKeyframes;
    (void)hooks;
}

}  // namespace

Status probeVideo(ByteSource& src, bool includeKeyframes, const Hooks& hooks, VideoProbe& out) {
    out = VideoProbe{};
    Input in(src, hooks);
    try {
        Status st = in.open();
        if (st != Status::kOk) return st;
        AVFormatContext* fmt = in.fmt();

        VideoPlan plan;
        planVideo(fmt, plan);  // a file with no video still gets its audio described

        out.durationUs = in.durationUs();
        if (const AVDictionaryEntry* t = av_dict_get(fmt->metadata, "creation_time", nullptr, 0)) {
            out.creationDate = t->value;
        }
        const AVStream* audio = nullptr;
        for (unsigned i = 0; i < fmt->nb_streams; ++i) {
            const AVStream* s = fmt->streams[i];
            if (s->codecpar->codec_type == AVMEDIA_TYPE_AUDIO && !audio && s->codecpar->codec_id != AV_CODEC_ID_NONE) audio = s;
            if (s->codecpar->codec_type == AVMEDIA_TYPE_SUBTITLE) ++out.subtitleTracks;
        }
        out.hasSubtitles = out.subtitleTracks > 0;

        if (plan.videoIndex >= 0) {
            AVStream* v = fmt->streams[plan.videoIndex];
            out.hasVideo = true;
            out.width = v->codecpar->width;
            out.height = v->codecpar->height;
            out.rotationDegrees = rotationOf(v);
            out.videoMime = videoMimeOf(v->codecpar->codec_id);
            out.videoBitrate = v->codecpar->bit_rate > 0 ? v->codecpar->bit_rate : -1;
            const AVRational fr = av_guess_frame_rate(fmt, v, nullptr);
            out.frameRate = fr.num > 0 && fr.den > 0 ? av_q2d(fr) : 0;
        }
        if (audio) {
            out.hasAudio = true;
            out.audioMime = audioMimeOf(audio->codecpar->codec_id);
            out.audioBitrate = audio->codecpar->bit_rate > 0 ? audio->codecpar->bit_rate : -1;
            out.audioSampleRate = audio->codecpar->sample_rate;
            out.audioChannels = audio->codecpar->ch_layout.nb_channels;
        }
        if (!out.hasVideo && !out.hasAudio) return Status::kUnsupported;
        out.outputExtension = plan.extension ? plan.extension : "mp4";

        if (includeKeyframes && out.hasVideo) scanKeyframes(in, plan.videoIndex, hooks, out);
        if (in.cancelled()) return Status::kCancelled;
        if (in.ioError()) return Status::kIoError;
        return Status::kOk;
    } catch (const std::bad_alloc&) {
        return Status::kNoMemory;
    } catch (...) {
        return Status::kFailed;
    }
}

}  // namespace vemedia
