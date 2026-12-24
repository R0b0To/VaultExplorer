#include <algorithm>
#include <cstring>

#include "media_internal.h"

namespace vemedia {

using namespace detail;

namespace {

constexpr int64_t kLookaheadAfterEndUs = 5'000'000;  // interleave skew tolerated past the end keyframe
constexpr int kCancelEvery = 64;                      // packets between cancel polls
constexpr int kSeekAttempts = 14;                     // back-off seeks to find a keyframe (0.25 s doubling)

struct SegmentPoints {
    int64_t baseUs = 0;       // absolute presentation time of the keyframe the segment starts on
    int64_t endKeyUs = kEofUs;  // absolute time of the keyframe it ends before, kEofUs = to the end of the file
    int64_t seekAtUs = 0;     // where to seek to so that a read from there meets the base keyframe
};

class VideoCutter {
public:
    VideoCutter(Input& in, const VideoPlan& plan, Output& mux, const Hooks& hooks)
        : in_(in), ifmt_(in.fmt()), plan_(plan), mux_(mux), ofmt_(mux.fmt()), hooks_(hooks) {
        pkt_ = av_packet_alloc();
    }
    ~VideoCutter() { av_packet_free(&pkt_); }

    bool ok() const { return pkt_ != nullptr; }

    Status addStreams() {
        outIndex_.assign(ifmt_->nb_streams, -1);
        lastDts_.clear();
        auto add = [&](int idx) -> bool {
            const AVStream* ist = ifmt_->streams[idx];
            AVStream* ost = avformat_new_stream(ofmt_, nullptr);
            if (!ost || avcodec_parameters_copy(ost->codecpar, ist->codecpar) < 0) return false;
            // The container picks its own tag for the codec; the one the source used may not exist in the new one.
            ost->codecpar->codec_tag = 0;
            if (ist->codecpar->codec_id == AV_CODEC_ID_HEVC && std::strcmp(ofmt_->oformat->name, "mp4") == 0) {
                ost->codecpar->codec_tag = MKTAG('h', 'v', 'c', '1');  // what players (and Apple's) expect of MP4
            }
            ost->time_base = ist->time_base;
            ost->avg_frame_rate = ist->avg_frame_rate;
            ost->sample_aspect_ratio = ist->sample_aspect_ratio;
            ost->disposition = ist->disposition & AV_DISPOSITION_DEFAULT;
            if (const AVDictionaryEntry* lang = av_dict_get(ist->metadata, "language", nullptr, 0)) {
                av_dict_set(&ost->metadata, "language", lang->value, 0);
            }
            outIndex_[idx] = ost->index;
            lastDts_.push_back(AV_NOPTS_VALUE);
            return true;
        };
        if (!add(plan_.videoIndex)) return Status::kNoMemory;
        for (int ai : plan_.audioKept) {
            if (!add(ai)) return Status::kNoMemory;
        }
        // The earliest timestamp of the output is 0, whatever the source's first timestamp or reorder delay was.
        ofmt_->avoid_negative_ts = AVFMT_AVOID_NEG_TS_MAKE_ZERO;
        return mux_.writeHeader() ? Status::kOk : (mux_.sinkFailed() ? Status::kIoError : Status::kFailed);
    }

    // The keyframe a segment starting at [startAbs] has to begin on: the last one at or before it. [seekAt] is the
    // seek target from which a read meets that keyframe (copySegment seeks to it again).
    //
    // What a seek lands on depends on the container. With a keyframe index (MP4, Matroska, AVI) it is the keyframe at
    // or before the target, give or take a B-frame reorder lag (an index holds decode times), so the keyframe found is
    // checked and the seek repeated from further back if it is past the request. Without one (MPEG-TS and the other
    // streams) it is the nearest packet of any kind, often mid-GOP: there the read starts well before the request and
    // the last keyframe at or before it is picked out while reading on, backing further off if there was none.
    Status resolveBase(int64_t startAbs, int64_t& base, int64_t& seekAt) {
        const bool indexed = hasKeyframeIndex();
        int64_t backoff = indexed ? 0 : 1'000'000;
        int64_t t = startAbs - backoff;
        if (indexed) backoff = 250'000;
        for (int attempt = 0; attempt < kSeekAttempts; ++attempt) {
            if (t < in_.startUs()) t = in_.startUs();
            if (!seekTo(t)) return in_.cancelled() ? Status::kCancelled : Status::kFailed;
            int64_t best = kEofUs, first = kEofUs;
            if (indexed) {
                int64_t ptsUs = 0, dtsUs = 0;
                const Status st = nextVideoKeyframe(ptsUs, dtsUs);
                if (st == Status::kSegmentTooShort) {  // no keyframe from there on: the request is past the last one
                    base = startAbs;
                    seekAt = t;
                    return Status::kOk;
                }
                if (st != Status::kOk) return st;
                if (ptsUs <= startAbs) best = ptsUs;
                else {
                    first = ptsUs;
                    t = std::min(t, dtsUs) - backoff;  // a keyframe past the request: look again from further back
                }
            } else {
                const Status st = scanForBase(startAbs, best, first);
                if (st != Status::kOk) return st;
            }
            if (best != kEofUs) {
                base = best;
                seekAt = t;
                return Status::kOk;
            }
            if (t <= in_.startUs()) {
                // Already at the start of the file and no keyframe at or before the request: the first one it has.
                if (first == kEofUs) return Status::kFailed;
                base = first;
                seekAt = t;
                return Status::kOk;
            }
            if (!indexed) t -= backoff;
            backoff *= 2;
        }
        return Status::kFailed;
    }

    // The first keyframe at or after [endAbs], or kEofUs when there is none. The scan starts before [endAbs] (see
    // resolveBase): starting past it would skip a keyframe and end the cut later than it has to.
    Status resolveEnd(int64_t endAbs, int64_t& endKey) {
        int64_t backoff = 250'000;
        int64_t t = endAbs;
        for (int attempt = 0; attempt < kSeekAttempts; ++attempt) {
            if (!seekTo(t)) return in_.cancelled() ? Status::kCancelled : Status::kFailed;
            bool first = true, overshoot = false;
            for (int i = 0; !overshoot; ++i) {
                if ((i & (kCancelEvery - 1)) == 0 && in_.cancelled()) return Status::kCancelled;
                const int r = av_read_frame(ifmt_, pkt_);
                if (r == AVERROR_EOF) {
                    endKey = kEofUs;
                    return Status::kOk;
                }
                if (r < 0) return in_.statusFor(r);
                if (pkt_->stream_index != plan_.videoIndex) {
                    av_packet_unref(pkt_);
                    continue;
                }
                const int64_t ts = pkt_->pts != AV_NOPTS_VALUE ? pkt_->pts : pkt_->dts;
                const bool key = (pkt_->flags & AV_PKT_FLAG_KEY) != 0;
                const int64_t us = ts == AV_NOPTS_VALUE ? 0 : toUs(ts, ifmt_->streams[plan_.videoIndex]->time_base);
                av_packet_unref(pkt_);
                if (ts == AV_NOPTS_VALUE) continue;
                if (first) {
                    first = false;
                    // Landed past the target: a keyframe before it may have been skipped. Look again from further back.
                    if (us > endAbs && t > in_.startUs()) {
                        overshoot = true;
                        break;
                    }
                }
                if (key && us >= endAbs) {
                    endKey = us;
                    return Status::kOk;
                }
            }
            t = std::max(in_.startUs(), t - backoff);
            backoff *= 2;
        }
        return Status::kFailed;
    }

    // Copies one segment; [offsetUs] is where it lands in the output. Returns the length it occupies there.
    Status copySegment(const SegmentPoints& pts, int64_t offsetUs, double doneBefore, double share, int64_t& lengthUs) {
        lengthUs = 0;
        if (!seekTo(pts.seekAtUs)) return in_.cancelled() ? Status::kCancelled : Status::kFailed;
        const int64_t estimate = pts.endKeyUs != kEofUs ? pts.endKeyUs - pts.baseUs
                                                        : std::max<int64_t>(in_.startUs() + in_.durationUs() - pts.baseUs, 1);
        std::vector<char> audioDone(ifmt_->nb_streams, 0);
        std::vector<AVPacket*> held;
        struct Release {
            std::vector<AVPacket*>& v;
            ~Release() {
                for (AVPacket* p : v) av_packet_free(&p);
            }
        } release{held};
        bool videoDone = false;
        int64_t lastRel = 0;
        int written = 0;
        for (int n = 0;; ++n) {
            if ((n & (kCancelEvery - 1)) == 0 && in_.cancelled()) return Status::kCancelled;
            const int r = av_read_frame(ifmt_, pkt_);
            if (r == AVERROR_EOF) break;
            if (r < 0) return in_.statusFor(r);
            const int ii = pkt_->stream_index;
            const int oi = outIndex_[ii];
            const int64_t ts = pkt_->pts != AV_NOPTS_VALUE ? pkt_->pts : pkt_->dts;
            if (oi < 0 || ts == AV_NOPTS_VALUE) {
                av_packet_unref(pkt_);
                continue;
            }
            const AVStream* ist = ifmt_->streams[ii];
            const int64_t us = toUs(ts, ist->time_base);
            const bool isVideo = ii == plan_.videoIndex;
            if (us < pts.baseUs) {  // before the keyframe the segment starts on (an audio frame, a leading B-frame)
                av_packet_unref(pkt_);
                continue;
            }
            if (pts.endKeyUs != kEofUs) {
                bool skip = false;
                if (isVideo) {
                    if (videoDone || ((pkt_->flags & AV_PKT_FLAG_KEY) && us >= pts.endKeyUs)) {
                        videoDone = true;
                        skip = true;
                    }
                } else if (us >= pts.endKeyUs) {
                    audioDone[ii] = 1;
                    skip = true;
                }
                if (skip) {
                    av_packet_unref(pkt_);
                    if (videoDone && allAudioDone(audioDone)) break;
                    if (videoDone && us > pts.endKeyUs + kLookaheadAfterEndUs) break;  // an audio track that ends early
                    continue;
                }
            }
            Status st = Status::kOk;
            if (isVideo && (pkt_->dts == AV_NOPTS_VALUE || !held.empty())) {
                // No decode time (Matroska and friends carry only presentation times, and FFmpeg guesses the decode
                // times after a few packets): hold these back until the first real one shows how far the earlier ones
                // are before it.
                st = holdVideo(held, ii, oi, pts.baseUs, offsetUs);
            } else {
                st = writePacket(pkt_, ii, oi, pts.baseUs, offsetUs);
            }
            if (st != Status::kOk) return st;
            ++written;
            if (isVideo) lastRel = std::max(lastRel, us - pts.baseUs);
            if (hooks_.progress && (n & 31) == 0) {
                const double f = std::min(1.0, static_cast<double>(us - pts.baseUs) / static_cast<double>(estimate));
                hooks_.progress(std::min(1.0, doneBefore + share * f));
            }
        }
        if (!held.empty()) {
            const Status st = flushHeld(held, pts.baseUs, offsetUs, /*hasNext=*/false, 0);
            if (st != Status::kOk) return st;
        }
        if (written == 0) return Status::kSegmentTooShort;
        lengthUs = pts.endKeyUs != kEofUs ? pts.endKeyUs - pts.baseUs : estimate;
        if (lengthUs <= 0) lengthUs = lastRel + 1;
        return Status::kOk;
    }

    // A video packet without a decode time. It is kept until one with a decode time arrives; the held ones then get
    // theirs counted back from it, one frame apart. [held] holds them in decode order, with pkt_ itself added last.
    Status holdVideo(std::vector<AVPacket*>& held, int ii, int oi, int64_t baseUs, int64_t offsetUs) {
        if (pkt_->dts != AV_NOPTS_VALUE) {
            // The first real decode time: count the held packets back from it.
            const int64_t firstReal = pkt_->dts;
            const Status st = flushHeld(held, baseUs, offsetUs, /*hasNext=*/true, firstReal);
            if (st != Status::kOk) return st;
            return writePacket(pkt_, ii, oi, baseUs, offsetUs);
        }
        AVPacket* copy = av_packet_alloc();
        if (!copy) return Status::kNoMemory;
        av_packet_move_ref(copy, pkt_);
        held.push_back(copy);
        if (held.size() > 64) return Status::kFailed;  // far more reordering than any codec has: not a stream to copy
        return Status::kOk;
    }

    // Writes the held packets. [hasNext]: a packet with decode time [nextDts] follows them, so theirs are counted back
    // from it; otherwise (the segment ended first) they have no reordering to speak of and decode at their own pts.
    Status flushHeld(std::vector<AVPacket*>& held, int64_t baseUs, int64_t offsetUs, bool hasNext, int64_t nextDts) {
        const AVStream* v = ifmt_->streams[plan_.videoIndex];
        int64_t step = 0;
        for (AVPacket* p : held) {
            if (p->duration > 0) {
                step = p->duration;
                break;
            }
        }
        if (step <= 0 && v->avg_frame_rate.num > 0 && v->avg_frame_rate.den > 0) {
            step = av_rescale_q(1, AVRational{v->avg_frame_rate.den, v->avg_frame_rate.num}, v->time_base);
        }
        if (step <= 0) step = 1;
        const int n = static_cast<int>(held.size());
        for (int k = 0; k < n; ++k) {
            AVPacket* p = held[static_cast<size_t>(k)];
            if (hasNext) p->dts = nextDts - static_cast<int64_t>(n - k) * step;
            else p->dts = p->pts;
        }
        const int oi = outIndex_[plan_.videoIndex];
        for (AVPacket* p : held) {
            const Status st = writePacket(p, plan_.videoIndex, oi, baseUs, offsetUs);
            if (st != Status::kOk) return st;
            av_packet_free(&p);
        }
        held.clear();
        return Status::kOk;
    }

private:
    // Containers whose seek lands on a keyframe: MP4 / MOV (sample tables), Matroska / WebM (cues), AVI (idx1).
    bool hasKeyframeIndex() const {
        const char* n = ifmt_->iformat && ifmt_->iformat->name ? ifmt_->iformat->name : "";
        return std::strstr(n, "mov") || std::strstr(n, "matroska") || std::strcmp(n, "avi") == 0;
    }

    // Seeks so that a read starts at or before [absUs]. The very start of the file is reached by byte position: asking a
    // time-seek for "before the first packet" can land past the first keyframe in a container that bisects (MPEG-TS).
    bool seekTo(int64_t absUs) {
        if (absUs <= in_.startUs() && startsByByteSeek(ifmt_) && av_seek_frame(ifmt_, -1, 0, AVSEEK_FLAG_BYTE) >= 0) return true;
        return seekVideo(absUs);
    }

    // Reads video packets from where the last seek landed: [best] becomes the presentation time of the last keyframe at or
    // before [startAbs] ([kEofUs] if there is none), [first] that of the first keyframe seen. Stops at the first
    // keyframe after the request, or at the end of the file.
    Status scanForBase(int64_t startAbs, int64_t& best, int64_t& first) {
        const AVStream* v = ifmt_->streams[plan_.videoIndex];
        for (int i = 0;; ++i) {
            if ((i & (kCancelEvery - 1)) == 0 && in_.cancelled()) return Status::kCancelled;
            const int r = av_read_frame(ifmt_, pkt_);
            if (r == AVERROR_EOF) return Status::kOk;
            if (r < 0) return in_.statusFor(r);
            const bool key = pkt_->stream_index == plan_.videoIndex && (pkt_->flags & AV_PKT_FLAG_KEY);
            const int64_t ts = pkt_->pts != AV_NOPTS_VALUE ? pkt_->pts : pkt_->dts;
            av_packet_unref(pkt_);
            if (!key || ts == AV_NOPTS_VALUE) continue;
            const int64_t us = toUs(ts, v->time_base);
            if (first == kEofUs) first = us;
            if (us > startAbs) return Status::kOk;
            best = us;
        }
    }

    bool allAudioDone(const std::vector<char>& done) const {
        for (int ai : plan_.audioKept) {
            if (!done[ai]) return false;
        }
        return true;
    }

    bool seekVideo(int64_t absUs) {
        const AVStream* v = ifmt_->streams[plan_.videoIndex];
        if (av_seek_frame(ifmt_, plan_.videoIndex, fromUs(absUs, v->time_base), AVSEEK_FLAG_BACKWARD) >= 0) return true;
        // A demuxer that cannot seek on this stream may on the file's own clock; failing that, start over.
        if (av_seek_frame(ifmt_, -1, absUs, AVSEEK_FLAG_BACKWARD) >= 0) return true;
        return av_seek_frame(ifmt_, -1, in_.startUs(), AVSEEK_FLAG_BACKWARD) >= 0;
    }

    // Reads on to the first video keyframe. kSegmentTooShort when the file ends first.
    Status nextVideoKeyframe(int64_t& ptsUs, int64_t& dtsUs) {
        const AVStream* v = ifmt_->streams[plan_.videoIndex];
        for (int i = 0; i < 100000; ++i) {
            if ((i & (kCancelEvery - 1)) == 0 && in_.cancelled()) return Status::kCancelled;
            const int r = av_read_frame(ifmt_, pkt_);
            if (r == AVERROR_EOF) return Status::kSegmentTooShort;
            if (r < 0) return in_.statusFor(r);
            const bool match = pkt_->stream_index == plan_.videoIndex && (pkt_->flags & AV_PKT_FLAG_KEY);
            if (match) {
                const int64_t ts = pkt_->pts != AV_NOPTS_VALUE ? pkt_->pts : pkt_->dts;
                const int64_t ds = pkt_->dts != AV_NOPTS_VALUE ? pkt_->dts : ts;
                av_packet_unref(pkt_);
                if (ts == AV_NOPTS_VALUE) continue;
                ptsUs = toUs(ts, v->time_base);
                dtsUs = toUs(ds, v->time_base);
                return Status::kOk;
            }
            av_packet_unref(pkt_);
        }
        return Status::kFailed;
    }

    Status writePacket(AVPacket* pkt_, int ii, int oi, int64_t baseUs, int64_t offsetUs) {
        const AVStream* ist = ifmt_->streams[ii];
        const AVStream* ost = ofmt_->streams[oi];
        const int64_t baseTs = fromUs(baseUs, ist->time_base);
        const int64_t offTs = fromUs(offsetUs, ist->time_base);
        if (pkt_->pts != AV_NOPTS_VALUE) pkt_->pts = pkt_->pts - baseTs + offTs;
        if (pkt_->dts != AV_NOPTS_VALUE) pkt_->dts = pkt_->dts - baseTs + offTs;
        else pkt_->dts = pkt_->pts;
        av_packet_rescale_ts(pkt_, ist->time_base, ost->time_base);
        pkt_->stream_index = oi;
        pkt_->pos = -1;
        // The muxers want strictly increasing decode times per track; a joined segment's first audio frame can land a
        // tick inside the previous one's last. Nudged forward, never dropped.
        int64_t& last = lastDts_[static_cast<size_t>(oi)];
        if (last != AV_NOPTS_VALUE && pkt_->dts <= last) {
            const int64_t delta = last + 1 - pkt_->dts;
            pkt_->dts += delta;
            if (pkt_->pts != AV_NOPTS_VALUE) pkt_->pts += delta;
        }
        last = pkt_->dts;
        const int r = av_interleaved_write_frame(ofmt_, pkt_);
        if (r < 0) return mux_.sinkFailed() ? Status::kIoError : Status::kFailed;
        return Status::kOk;
    }

    Input& in_;
    AVFormatContext* ifmt_;
    const VideoPlan& plan_;
    Output& mux_;
    AVFormatContext* ofmt_;
    const Hooks& hooks_;
    AVPacket* pkt_ = nullptr;
    std::vector<int> outIndex_;
    std::vector<int64_t> lastDts_;
};

}  // namespace

Status cutVideo(ByteSource& src, const std::vector<Range>& ranges, OutputSink& out, const Hooks& hooks, CutResult& result) {
    result = CutResult{};
    if (ranges.empty()) return Status::kFailed;
    try {
        Input in(src, hooks);
        Status st = in.open();
        if (st != Status::kOk) return st;
        VideoPlan plan;
        st = planVideo(in.fmt(), plan);
        if (st != Status::kOk) return st;

        Output mux(out);
        if (!mux.create(plan.muxer)) return Status::kUnsupported;
        VideoCutter cutter(in, plan, mux, hooks);
        if (!cutter.ok()) return Status::kNoMemory;
        st = cutter.addStreams();
        if (st != Status::kOk) return st;

        const int64_t duration = in.durationUs();
        int64_t offsetUs = 0;
        const double share = 1.0 / static_cast<double>(ranges.size());
        for (size_t i = 0; i < ranges.size(); ++i) {
            const Range& r = ranges[i];
            if (r.startUs < 0 || r.endUs <= r.startUs) return Status::kFailed;
            const bool toEnd = duration > 0 && r.endUs >= duration - kEndEpsilonUs;

            SegmentPoints pts;
            st = cutter.resolveBase(r.startUs + in.startUs(), pts.baseUs, pts.seekAtUs);
            if (st != Status::kOk) return st;
            if (toEnd) {
                pts.endKeyUs = kEofUs;
            } else {
                st = cutter.resolveEnd(r.endUs + in.startUs(), pts.endKeyUs);
                if (st != Status::kOk) return st;
                if (pts.endKeyUs != kEofUs && pts.endKeyUs <= pts.baseUs) return Status::kSegmentTooShort;
            }

            int64_t length = 0;
            st = cutter.copySegment(pts, offsetUs, share * static_cast<double>(i), share, length);
            if (st != Status::kOk) return st;
            offsetUs += length;
            result.actualRanges.push_back(
                {pts.baseUs - in.startUs(), pts.endKeyUs == kEofUs ? duration : pts.endKeyUs - in.startUs()});
        }
        if (!mux.writeTrailer()) return out.failed() ? Status::kIoError : Status::kFailed;
        if (hooks.progress) hooks.progress(1.0);
        result.outputExtension = plan.extension;
        result.droppedAudioTracks = plan.audioDropped;
        return Status::kOk;
    } catch (const std::bad_alloc&) {
        return Status::kNoMemory;
    } catch (...) {
        return Status::kFailed;
    }
}

}  // namespace vemedia
