// Audio: the probe and the plan for what a cut is written as, the lossless cut, the AAC re-encode ("compress", and the
// fallback for a codec with no file kind of its own), and the waveform. The rules are AudioEditMath.kt's / the Android
// cutters' (see media_edit.h).
#include <algorithm>
#include <cmath>
#include <cstring>

extern "C" {
#include <libavutil/audio_fifo.h>
#include <libavutil/crc.h>
#include <libavutil/opt.h>
#include <libavutil/samplefmt.h>
#include <libswresample/swresample.h>
}

#include "media_internal.h"

namespace vemedia {

using namespace detail;

// ───────────────────────────── the pure waveform maths (AudioEditMath.kt) ─────────────────────────────

double peaksPerSecondFor(int64_t durationUs) {
    const double seconds = static_cast<double>(durationUs) / 1e6;
    if (seconds <= 0.0) return kTargetPeaksPerSecond;
    return std::min(kTargetPeaksPerSecond, kMaxPeaks / seconds);
}

int bucketCountFor(int64_t durationUs, double peaksPerSecond) {
    const double raw = std::ceil(static_cast<double>(durationUs) / 1e6 * peaksPerSecond);
    if (!(raw >= 1)) return 1;
    return raw > kMaxPeaks ? kMaxPeaks : static_cast<int>(raw);
}

int strideFor(int sampleRate, double peaksPerSecond) {
    if (sampleRate <= 0 || peaksPerSecond <= 0.0) return 1;
    const double framesPerPeak = sampleRate / peaksPerSecond;
    return std::clamp(static_cast<int>(framesPerPeak / 256), 1, 64);
}

namespace {

constexpr int kCancelEvery = 64;
constexpr int kSeekAttempts = 10;
constexpr int64_t kPrerollUs = 1'000'000;  // decoded and thrown away before a re-encoded cut starts

bool isPcm(AVCodecID id) { return id >= AV_CODEC_ID_PCM_S16LE && id < AV_CODEC_ID_ADPCM_IMA_QT; }

bool aacRateOk(int hz) {
    static const int rates[] = {96000, 88200, 64000, 48000, 44100, 32000, 24000, 22050, 16000, 12000, 11025, 8000, 7350};
    return std::find(std::begin(rates), std::end(rates), hz) != std::end(rates);
}

std::string lowered(std::string s) {
    for (char& c : s) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    return s;
}

// Whether muxer [name] exists and takes [id]. A few muxers (Ogg) do not publish what they take: avformat_query_codec
// answers "don't know" (AVERROR_PATCHWELCOME) for them, and the pairs asked about here come from the table in
// planAudio, which only names pairs that muxer is known to write.
bool muxerAccepts(const char* name, AVCodecID id) {
    const AVOutputFormat* of = av_guess_format(name, nullptr, nullptr);
    if (!of) return false;
    const int r = avformat_query_codec(of, id, FF_COMPLIANCE_NORMAL);
    return r == 1 || (r == AVERROR_PATCHWELCOME && std::strcmp(name, "ogg") == 0);
}

struct Pkt {
    AVPacket* p = av_packet_alloc();
    ~Pkt() { av_packet_free(&p); }
    Pkt() = default;
    Pkt(const Pkt&) = delete;
    Pkt& operator=(const Pkt&) = delete;
};

// ───────────────────────────── plan ─────────────────────────────

struct AudioPlan {
    int index = -1;
    const char* muxer = nullptr;  // null: no lossless file kind
    std::string ext;
    bool copy = false;
    bool decoderOk = false;
    bool encoderOk = false;
};

AudioPlan planAudio(AVFormatContext* f, const std::string& srcExtIn) {
    AudioPlan plan;
    for (unsigned i = 0; i < f->nb_streams; ++i) {
        const AVCodecParameters* cp = f->streams[i]->codecpar;
        if (cp->codec_type == AVMEDIA_TYPE_AUDIO && cp->codec_id != AV_CODEC_ID_NONE) {
            plan.index = static_cast<int>(i);
            break;
        }
    }
    if (plan.index < 0) return plan;
    const AVCodecID id = f->streams[plan.index]->codecpar->codec_id;
    const std::string srcExt = lowered(srcExtIn);

    const char* muxer = nullptr;
    std::string ext;
    switch (id) {
        case AV_CODEC_ID_AAC:
        case AV_CODEC_ID_AAC_LATM:
        case AV_CODEC_ID_ALAC: muxer = "ipod"; ext = "m4a"; break;
        case AV_CODEC_ID_MP3: muxer = "mp3"; ext = "mp3"; break;
        case AV_CODEC_ID_FLAC: muxer = "flac"; ext = "flac"; break;
        case AV_CODEC_ID_OPUS:
            muxer = "ogg";
            ext = (srcExt == "opus" || srcExt == "oga") ? srcExt : "ogg";
            break;
        case AV_CODEC_ID_VORBIS:
            muxer = "ogg";
            ext = srcExt == "oga" ? "oga" : "ogg";
            break;
        case AV_CODEC_ID_AC3: muxer = "ac3"; ext = "ac3"; break;
        case AV_CODEC_ID_EAC3: muxer = "eac3"; ext = "eac3"; break;
        case AV_CODEC_ID_WMAV1:
        case AV_CODEC_ID_WMAV2: muxer = "asf"; ext = "wma"; break;
        case AV_CODEC_ID_AMR_NB:
        case AV_CODEC_ID_AMR_WB: muxer = "amr"; ext = "amr"; break;
        default:
            if (isPcm(id)) {
                if (muxerAccepts("wav", id)) {
                    muxer = "wav";
                    ext = "wav";
                } else if (muxerAccepts("aiff", id)) {
                    muxer = "aiff";
                    ext = (srcExt == "aif" || srcExt == "aifc") ? srcExt : "aiff";
                }
            }
            break;
    }
    if (muxer && muxerAccepts(muxer, id)) {
        plan.muxer = muxer;
        plan.ext = ext;
        plan.copy = true;
    }
    plan.decoderOk = avcodec_find_decoder(id) != nullptr;
    plan.encoderOk = avcodec_find_encoder(AV_CODEC_ID_AAC) != nullptr;
    return plan;
}

int64_t bitrateOf(const Input& in, const AVCodecParameters* cp, int64_t sourceSize) {
    if (cp->bit_rate > 0) return cp->bit_rate;
    if (in.fmt()->bit_rate > 0) return in.fmt()->bit_rate;
    if (sourceSize > 0 && in.durationUs() > 0) return static_cast<int64_t>(sourceSize * 8.0e6 / static_cast<double>(in.durationUs()));
    return -1;
}

// ───────────────────────────── seeking and decoding ─────────────────────────────

// Seeks the audio stream so a read starts at or before [absUs]; the very start of the file by byte position (a
// time-seek to "before the first packet" can land past it in a container that bisects).
bool seekAudio(Input& in, int idx, int64_t absUs) {
    AVFormatContext* f = in.fmt();
    if (absUs <= in.startUs() && startsByByteSeek(f) && av_seek_frame(f, -1, 0, AVSEEK_FLAG_BYTE) >= 0) return true;
    const AVStream* st = f->streams[idx];
    if (av_seek_frame(f, idx, fromUs(absUs, st->time_base), AVSEEK_FLAG_BACKWARD) >= 0) return true;
    return av_seek_frame(f, -1, std::max(absUs, in.startUs()), AVSEEK_FLAG_BACKWARD) >= 0;
}

// Reads on to the next packet of stream [idx] into [pkt]. kOk; kSegmentTooShort at the end of the file.
Status nextAudioPacket(Input& in, int idx, AVPacket* pkt) {
    for (int i = 0;; ++i) {
        if ((i & (kCancelEvery - 1)) == 0 && in.cancelled()) return Status::kCancelled;
        const int r = av_read_frame(in.fmt(), pkt);
        if (r == AVERROR_EOF) return Status::kSegmentTooShort;
        if (r < 0) return in.statusFor(r);
        if (pkt->stream_index == idx) return Status::kOk;
        av_packet_unref(pkt);
    }
}

// A decoder over one stream, handing out frames in order.
class FrameReader {
public:
    FrameReader(Input& in, int idx) : in_(in), idx_(idx) {
        const AVStream* st = in.fmt()->streams[idx];
        const AVCodec* codec = avcodec_find_decoder(st->codecpar->codec_id);
        if (!codec) return;
        ctx_ = avcodec_alloc_context3(codec);
        if (!ctx_) return;
        if (avcodec_parameters_to_context(ctx_, st->codecpar) < 0) {
            avcodec_free_context(&ctx_);
            return;
        }
        ctx_->pkt_timebase = st->time_base;
        if (avcodec_open2(ctx_, codec, nullptr) < 0) avcodec_free_context(&ctx_);
        frame_ = av_frame_alloc();
        pkt_ = av_packet_alloc();
    }
    ~FrameReader() {
        av_frame_free(&frame_);
        av_packet_free(&pkt_);
        avcodec_free_context(&ctx_);
    }
    bool ok() const { return ctx_ && frame_ && pkt_; }
    const AVCodecContext* codec() const { return ctx_; }

    // Forget the decoder's state (after a seek).
    void flush() {
        avcodec_flush_buffers(ctx_);
        eofSent_ = false;
        nextSample_ = AV_NOPTS_VALUE;
    }

    // The next frame. kOk with [frame] set; kSegmentTooShort at the end of the stream (it is drained).
    Status next(AVFrame*& frame, int64_t& startSample) {
        const AVStream* st = in_.fmt()->streams[idx_];
        for (;;) {
            int r = avcodec_receive_frame(ctx_, frame_);
            if (r == 0) {
                const int sr = frame_->sample_rate > 0 ? frame_->sample_rate : ctx_->sample_rate;
                int64_t ts = frame_->best_effort_timestamp;
                if (ts == AV_NOPTS_VALUE) ts = frame_->pts;
                int64_t s0;
                if (ts != AV_NOPTS_VALUE) s0 = av_rescale_q(ts, st->time_base, AVRational{1, sr});
                else s0 = nextSample_ != AV_NOPTS_VALUE ? nextSample_ : 0;
                nextSample_ = s0 + frame_->nb_samples;
                startSample = s0;
                frame = frame_;
                return Status::kOk;
            }
            if (r == AVERROR_EOF) return Status::kSegmentTooShort;
            if (r != AVERROR(EAGAIN)) return in_.statusFor(r) == Status::kFailed ? Status::kFailed : in_.statusFor(r);
            // needs input
            if (eofSent_) return Status::kSegmentTooShort;
            const Status st2 = nextAudioPacket(in_, idx_, pkt_);
            if (st2 == Status::kSegmentTooShort) {
                avcodec_send_packet(ctx_, nullptr);
                eofSent_ = true;
                continue;
            }
            if (st2 != Status::kOk) return st2;
            r = avcodec_send_packet(ctx_, pkt_);
            av_packet_unref(pkt_);
            // A packet the decoder rejects (damaged data) is skipped, not fatal.
            if (r < 0 && r != AVERROR(EAGAIN) && r != AVERROR_INVALIDDATA) return Status::kFailed;
        }
    }

private:
    Input& in_;
    int idx_;
    AVCodecContext* ctx_ = nullptr;
    AVFrame* frame_ = nullptr;
    AVPacket* pkt_ = nullptr;
    bool eofSent_ = false;
    int64_t nextSample_ = AV_NOPTS_VALUE;
};

// ───────────────────────────── FLAC ─────────────────────────────
//
// A FLAC frame says where it is: a frame number (fixed block size) or a sample number (variable). Copied out of the
// middle of a file, frames would keep the source's numbers, so a player would think the cut starts minutes in and seek
// wrongly. So each copied frame is renumbered, which means a new header CRC-8 and frame CRC-16 (the audio bits are not
// touched); the STREAMINFO's sample count and checksum are corrected afterwards.

int flacNumberLength(uint8_t lead) {
    if (!(lead & 0x80)) return 1;
    for (int n = 2; n <= 7; ++n) {
        const uint8_t mask = static_cast<uint8_t>(0xFF << (7 - n));
        if ((lead & mask) == static_cast<uint8_t>(0xFF << (8 - n))) return n;
    }
    return 0;
}

void appendFlacNumber(std::vector<uint8_t>& out, uint64_t v) {
    if (v < 0x80) {
        out.push_back(static_cast<uint8_t>(v));
        return;
    }
    int n = 2;
    while (n < 7 && v >= (1ull << (5 * n + 1))) ++n;  // n bytes hold 5n+1 bits (the 7-byte form 36)
    out.push_back(static_cast<uint8_t>((0xFF << (8 - n)) | (v >> (6 * (n - 1)))));
    for (int i = n - 2; i >= 0; --i) out.push_back(static_cast<uint8_t>(0x80 | ((v >> (6 * i)) & 0x3F)));
}

// [out] is the frame [data] with its number replaced. False when [data] does not look like a FLAC frame.
bool renumberFlacFrame(const uint8_t* data, size_t size, bool variable, uint64_t number, std::vector<uint8_t>& out) {
    if (size < 8 || data[0] != 0xFF || (data[1] & 0xFE) != 0xF8) return false;
    const int len = flacNumberLength(data[4]);
    if (len == 0) return false;
    const int bs = data[2] >> 4, sr = data[2] & 0x0F;
    const size_t extra = (bs == 6 ? 1 : bs == 7 ? 2 : 0) + (sr == 12 ? 1 : (sr == 13 || sr == 14) ? 2 : 0);
    const size_t crcAt = 4 + static_cast<size_t>(len) + extra;  // the header CRC-8
    if (crcAt + 3 > size) return false;
    out.clear();
    out.reserve(size + 8);
    out.push_back(0xFF);
    out.push_back(variable ? 0xF9 : 0xF8);
    out.push_back(data[2]);
    out.push_back(data[3]);
    appendFlacNumber(out, number);
    out.insert(out.end(), data + 4 + len, data + crcAt);
    out.push_back(static_cast<uint8_t>(av_crc(av_crc_get_table(AV_CRC_8_ATM), 0, out.data(), out.size())));
    out.insert(out.end(), data + crcAt + 1, data + size - 2);
    const uint32_t crc = av_crc(av_crc_get_table(AV_CRC_16_ANSI), 0, out.data(), out.size());
    out.push_back(static_cast<uint8_t>(crc & 0xFF));
    out.push_back(static_cast<uint8_t>((crc >> 8) & 0xFF));
    return true;
}

// STREAMINFO is the first metadata block: "fLaC" + 4 header bytes, then 34 bytes. Sets the total sample count and clears
// the MD5 of the audio (zero = "not computed").
bool patchFlacStreamInfo(OutputSink& out, const uint8_t* extradata, uint64_t totalSamples) {
    const uint8_t high = static_cast<uint8_t>(extradata[13] & 0xF0);  // the bit depth's low nibble shares this byte
    const uint8_t total[5] = {static_cast<uint8_t>(high | ((totalSamples >> 32) & 0x0F)),
                              static_cast<uint8_t>(totalSamples >> 24), static_cast<uint8_t>(totalSamples >> 16),
                              static_cast<uint8_t>(totalSamples >> 8), static_cast<uint8_t>(totalSamples)};
    const uint8_t noMd5[16] = {};
    return out.seek(8 + 13, SEEK_SET) >= 0 && out.write(total, sizeof(total)) == static_cast<int64_t>(sizeof(total)) &&
           out.write(noMd5, sizeof(noMd5)) == static_cast<int64_t>(sizeof(noMd5));
}

// ───────────────────────────── lossless copy ─────────────────────────────

Status copyAudio(Input& in, const AudioPlan& plan, const std::vector<Range>& ranges, OutputSink& out, const Hooks& hooks,
                 CutResult& result) {
    AVFormatContext* ifmt = in.fmt();
    const AVStream* ist = ifmt->streams[plan.index];
    const AVCodecParameters* cp = ist->codecpar;

    Output mux(out);
    if (!mux.create(plan.muxer)) return Status::kUnsupported;
    AVStream* ost = avformat_new_stream(mux.fmt(), nullptr);
    if (!ost || avcodec_parameters_copy(ost->codecpar, cp) < 0) return Status::kNoMemory;
    ost->codecpar->codec_tag = 0;
    ost->time_base = ist->time_base;
    if (!mux.writeHeader()) return mux.sinkFailed() ? Status::kIoError : Status::kFailed;

    const bool pcm = isPcm(cp->codec_id);
    const int sr = cp->sample_rate;
    int blockAlign = cp->block_align;
    if (pcm && blockAlign <= 0) blockAlign = cp->ch_layout.nb_channels * av_get_bits_per_sample(cp->codec_id) / 8;
    if (pcm && (blockAlign <= 0 || sr <= 0)) return Status::kUnsupported;
    const AVRational tbSamples{1, sr > 0 ? sr : 1};
    const int64_t duration = in.durationUs();

    // FLAC: frames are renumbered; with a segment that runs to the source's (short) last frame ahead of another, the
    // block sizes vary mid-stream and frames have to be addressed by sample.
    const bool flac = cp->codec_id == AV_CODEC_ID_FLAC && cp->extradata_size >= 34;
    bool flacVariable = false;
    for (size_t i = 0; flac && i + 1 < ranges.size(); ++i) {
        if (duration > 0 && ranges[i].endUs >= duration - kEndEpsilonUs) flacVariable = true;
    }
    uint64_t flacFrames = 0, flacSamples = 0;
    std::vector<uint8_t> flacFrame;

    Pkt held, cur;
    if (!held.p || !cur.p) return Status::kNoMemory;
    int64_t offsetUs = 0;
    int64_t lastDts = AV_NOPTS_VALUE;
    const double share = 1.0 / static_cast<double>(ranges.size());

    for (size_t ri = 0; ri < ranges.size(); ++ri) {
        const Range& r = ranges[ri];
        if (r.startUs < 0 || r.endUs <= r.startUs) return Status::kFailed;
        const bool toEnd = duration > 0 && r.endUs >= duration - kEndEpsilonUs;
        const int64_t startAbs = r.startUs + in.startUs();
        const int64_t endAbs = toEnd ? kEofUs : r.endUs + in.startUs();

        // Land at or before the start; a seek that overshoots (an inexact one) is repeated from further back.
        bool have = false;
        int64_t backoff = 500'000, t = startAbs;
        for (int attempt = 0; attempt < kSeekAttempts && !have; ++attempt) {
            if (!seekAudio(in, plan.index, t)) return in.cancelled() ? Status::kCancelled : Status::kFailed;
            const Status st = nextAudioPacket(in, plan.index, held.p);
            if (st == Status::kSegmentTooShort) break;  // the start is past the end of the audio
            if (st != Status::kOk) return st;
            const int64_t ts = held.p->pts != AV_NOPTS_VALUE ? held.p->pts : held.p->dts;
            const int64_t us = ts == AV_NOPTS_VALUE ? startAbs : toUs(ts, ist->time_base);
            const int64_t tol = std::max<int64_t>(toUs(std::max<int64_t>(held.p->duration, 0), ist->time_base), 1000);
            if (us > startAbs + tol && t > in.startUs()) {
                av_packet_unref(held.p);
                t = std::max(in.startUs(), t - backoff);
                backoff *= 2;
                continue;
            }
            have = true;
        }
        if (!have) return Status::kSegmentTooShort;

        // PCM is cut to the sample, everything else to the nearest frame.
        const int64_t startFrame = av_rescale_q(startAbs, AVRational{1, 1000000}, tbSamples);
        const int64_t endFrame = toEnd ? INT64_MAX : av_rescale_q(endAbs, AVRational{1, 1000000}, tbSamples);
        int64_t firstTs = AV_NOPTS_VALUE, lastEndTs = 0;          // lossy: in the stream's time base
        int64_t keptFrames = 0;                                    // PCM
        int64_t firstUs = 0, lastEndUs = 0;
        bool any = false, usingHeld = true;
        const int64_t estimate = std::max<int64_t>(1, (toEnd ? duration + in.startUs() : endAbs) - startAbs);

        for (int n = 0;; ++n) {
            AVPacket* pk = cur.p;
            if (usingHeld) {
                av_packet_move_ref(cur.p, held.p);
                usingHeld = false;
            } else {
                if ((n & (kCancelEvery - 1)) == 0 && in.cancelled()) return Status::kCancelled;
                const Status st = nextAudioPacket(in, plan.index, cur.p);
                if (st == Status::kSegmentTooShort) break;
                if (st != Status::kOk) return st;
            }
            const int64_t ts = pk->pts != AV_NOPTS_VALUE ? pk->pts : pk->dts;
            if (ts == AV_NOPTS_VALUE) {
                av_packet_unref(pk);
                continue;
            }
            const int64_t us = toUs(ts, ist->time_base);
            Pkt trimmed;
            AVPacket* w = pk;
            int64_t outTs;  // where it lands, in the stream's time base (lossy) or in samples (PCM)

            if (pcm) {
                const int64_t ps = av_rescale_q(ts, ist->time_base, tbSamples);
                const int64_t frames = pk->size / blockAlign;
                if (frames <= 0 || ps + frames <= startFrame) {
                    av_packet_unref(pk);
                    continue;
                }
                if (ps >= endFrame) {
                    av_packet_unref(pk);
                    break;
                }
                const int64_t f0 = std::max(ps, startFrame), f1 = std::min(ps + frames, endFrame);
                if (!trimmed.p || av_new_packet(trimmed.p, static_cast<int>((f1 - f0) * blockAlign)) < 0) return Status::kNoMemory;
                std::memcpy(trimmed.p->data, pk->data + (f0 - ps) * blockAlign, static_cast<size_t>((f1 - f0) * blockAlign));
                trimmed.p->duration = f1 - f0;
                outTs = keptFrames;
                keptFrames += f1 - f0;
                if (!any) firstUs = us;
                lastEndUs = av_rescale_q(f1, tbSamples, AVRational{1, 1000000});
                w = trimmed.p;
                w->pts = w->dts = av_rescale_q(av_rescale_q(offsetUs, AVRational{1, 1000000}, tbSamples) + outTs, tbSamples,
                                               ost->time_base);
                w->duration = av_rescale_q(f1 - f0, tbSamples, ost->time_base);
            } else {
                const int64_t dur = pk->duration > 0 ? pk->duration : 0;
                const int64_t durUs = toUs(dur, ist->time_base);
                const int64_t center = us + durUs / 2;
                if (center < startAbs) {
                    av_packet_unref(pk);
                    continue;
                }
                if (!toEnd && center >= endAbs) {
                    av_packet_unref(pk);
                    break;
                }
                if (firstTs == AV_NOPTS_VALUE) {
                    firstTs = ts;
                    firstUs = us;
                }
                lastEndTs = ts + dur;
                lastEndUs = toUs(lastEndTs, ist->time_base);
                outTs = ts - firstTs + fromUs(offsetUs, ist->time_base);
                pk->pts = pk->dts = outTs;
                if (flac) {
                    const bool variable = flacVariable || (pk->size > 1 && pk->data[1] == 0xF9);
                    if (renumberFlacFrame(pk->data, static_cast<size_t>(pk->size), variable,
                                          variable ? flacSamples : flacFrames, flacFrame)) {
                        if (!trimmed.p || av_new_packet(trimmed.p, static_cast<int>(flacFrame.size())) < 0) return Status::kNoMemory;
                        std::memcpy(trimmed.p->data, flacFrame.data(), flacFrame.size());
                        trimmed.p->pts = pk->pts;
                        trimmed.p->dts = pk->dts;
                        trimmed.p->duration = pk->duration;
                        w = trimmed.p;
                    }
                    ++flacFrames;
                    flacSamples += static_cast<uint64_t>(av_rescale_q(pk->duration, ist->time_base, tbSamples));
                }
                av_packet_rescale_ts(w, ist->time_base, ost->time_base);
            }
            any = true;
            w->stream_index = 0;
            w->pos = -1;
            if (lastDts != AV_NOPTS_VALUE && w->dts <= lastDts) {  // a joined segment's first frame inside the last one's tick
                const int64_t d = lastDts + 1 - w->dts;
                w->dts += d;
                w->pts += d;
            }
            lastDts = w->dts;
            const int wr = av_interleaved_write_frame(mux.fmt(), w);
            if (w != pk) av_packet_unref(pk);  // (a written packet is consumed by the muxer either way)
            if (wr < 0) return mux.sinkFailed() ? Status::kIoError : Status::kFailed;
            if (hooks.progress && (n & 31) == 0) {
                const double f = std::min(1.0, static_cast<double>(us - startAbs) / static_cast<double>(estimate));
                hooks.progress(std::min(1.0, share * (static_cast<double>(ri) + f)));
            }
        }
        if (!any) return Status::kSegmentTooShort;
        const int64_t length = pcm ? av_rescale_q(keptFrames, tbSamples, AVRational{1, 1000000})
                                   : toUs(lastEndTs - firstTs, ist->time_base);
        offsetUs += std::max<int64_t>(length, 1);
        result.actualRanges.push_back(pcm ? Range{r.startUs, toEnd ? duration : r.endUs}
                                          : Range{firstUs - in.startUs(), lastEndUs - in.startUs()});
    }
    if (!mux.writeTrailer()) return out.failed() ? Status::kIoError : Status::kFailed;
    if (flac && !patchFlacStreamInfo(out, cp->extradata, flacSamples)) return Status::kIoError;
    return Status::kOk;
}


// ───────────────────────────── re-encode to AAC ─────────────────────────────

struct SwrHolder {
    SwrContext* s = nullptr;
    ~SwrHolder() { swr_free(&s); }
};
struct FifoHolder {
    AVAudioFifo* f = nullptr;
    ~FifoHolder() { av_audio_fifo_free(f); }
};
struct CodecHolder {
    AVCodecContext* c = nullptr;
    ~CodecHolder() { avcodec_free_context(&c); }
};
struct FrameHolder {
    AVFrame* f = av_frame_alloc();
    ~FrameHolder() { av_frame_free(&f); }
};

// AudioEditMath.reencodeBitrate: a lossy source keeps roughly its own bitrate, anything else 96 kbit/s per channel,
// held to 64..160 kbit/s per channel.
int64_t reencodeBitrate(int64_t sourceBitrate, int inputChannels) {
    const int ch = inputChannels <= 1 ? 1 : 2;
    const int64_t floorBr = 64000LL * ch, ceilBr = 160000LL * ch;
    const int64_t base = (sourceBitrate >= 1 && sourceBitrate <= ceilBr) ? sourceBitrate : 96000LL * ch;
    return std::clamp(base, floorBr, ceilBr);
}

// Decodes the selected ranges, mixes them down to mono / stereo and resamples where AAC needs it, and encodes AAC-LC into
// an .m4a. One continuous encoder stream, so joined segments have no seam.
Status reencodeAudio(Input& in, const AudioPlan& plan, const std::vector<Range>& ranges, int perChannelBitrate,
                     int64_t sourceBitrate, OutputSink& out, const Hooks& hooks, CutResult& result) {
    AVFormatContext* ifmt = in.fmt();
    const AVCodecParameters* cp = ifmt->streams[plan.index]->codecpar;
    FrameReader reader(in, plan.index);
    if (!reader.ok()) return Status::kUnsupported;

    const int inRate = reader.codec()->sample_rate > 0 ? reader.codec()->sample_rate : cp->sample_rate;
    const int inCh = std::max(1, reader.codec()->ch_layout.nb_channels > 0 ? reader.codec()->ch_layout.nb_channels
                                                                           : cp->ch_layout.nb_channels);
    if (inRate <= 0) return Status::kUnsupported;
    const int outCh = inCh <= 1 ? 1 : 2;
    const int outRate = aacRateOk(inRate) ? inRate : (inRate % 44100 == 0 ? 44100 : 48000);
    const int64_t bitrate = perChannelBitrate > 0 ? static_cast<int64_t>(std::clamp(perChannelBitrate, 16000, 160000)) * outCh
                                                  : reencodeBitrate(sourceBitrate, inCh);

    const AVCodec* encCodec = avcodec_find_encoder(AV_CODEC_ID_AAC);
    if (!encCodec) return Status::kUnsupported;
    CodecHolder enc;
    enc.c = avcodec_alloc_context3(encCodec);
    if (!enc.c) return Status::kNoMemory;
    enc.c->sample_fmt = AV_SAMPLE_FMT_FLTP;
    enc.c->sample_rate = outRate;
    av_channel_layout_default(&enc.c->ch_layout, outCh);
    enc.c->bit_rate = bitrate;
    enc.c->time_base = AVRational{1, outRate};

    Output mux(out);
    if (!mux.create("ipod")) return Status::kUnsupported;
    if (mux.fmt()->oformat->flags & AVFMT_GLOBALHEADER) enc.c->flags |= AV_CODEC_FLAG_GLOBAL_HEADER;
    if (avcodec_open2(enc.c, encCodec, nullptr) < 0) return Status::kFailed;
    AVStream* ost = avformat_new_stream(mux.fmt(), nullptr);
    if (!ost || avcodec_parameters_from_context(ost->codecpar, enc.c) < 0) return Status::kNoMemory;
    ost->time_base = enc.c->time_base;
    if (!mux.writeHeader()) return mux.sinkFailed() ? Status::kIoError : Status::kFailed;

    FifoHolder fifo;
    fifo.f = av_audio_fifo_alloc(AV_SAMPLE_FMT_FLTP, outCh, enc.c->frame_size > 0 ? enc.c->frame_size : 1024);
    FrameHolder encFrame;
    Pkt encPkt;
    if (!fifo.f || !encFrame.f || !encPkt.p) return Status::kNoMemory;
    const int frameSize = enc.c->frame_size > 0 ? enc.c->frame_size : 1024;
    int64_t encodedSamples = 0;

    auto writeEncoded = [&]() -> Status {
        for (;;) {
            const int r = avcodec_receive_packet(enc.c, encPkt.p);
            if (r == AVERROR(EAGAIN) || r == AVERROR_EOF) return Status::kOk;
            if (r < 0) return Status::kFailed;
            av_packet_rescale_ts(encPkt.p, enc.c->time_base, ost->time_base);
            encPkt.p->stream_index = 0;
            const int w = av_interleaved_write_frame(mux.fmt(), encPkt.p);
            if (w < 0) return mux.sinkFailed() ? Status::kIoError : Status::kFailed;
        }
    };
    // Encodes whole frames from the FIFO (and, at the end, the partial last one).
    auto encodeFifo = [&](bool all) -> Status {
        while (av_audio_fifo_size(fifo.f) >= frameSize || (all && av_audio_fifo_size(fifo.f) > 0)) {
            const int n = std::min(frameSize, av_audio_fifo_size(fifo.f));
            AVFrame* f = encFrame.f;
            av_frame_unref(f);
            f->nb_samples = n;
            f->format = AV_SAMPLE_FMT_FLTP;
            f->sample_rate = outRate;
            av_channel_layout_copy(&f->ch_layout, &enc.c->ch_layout);
            if (av_frame_get_buffer(f, 0) < 0) return Status::kNoMemory;
            if (av_audio_fifo_read(fifo.f, reinterpret_cast<void**>(f->data), n) < n) return Status::kFailed;
            f->pts = encodedSamples;
            encodedSamples += n;
            if (avcodec_send_frame(enc.c, f) < 0) return Status::kFailed;
            const Status st = writeEncoded();
            if (st != Status::kOk) return st;
        }
        return Status::kOk;
    };

    SwrHolder swr;
    AVChannelLayout outLayout{};
    av_channel_layout_default(&outLayout, outCh);
    int swrFmt = -1, swrRate = 0;
    AVChannelLayout swrLayout{};
    auto ensureSwr = [&](const AVFrame* fr) -> bool {
        if (swr.s && swrFmt == fr->format && swrRate == fr->sample_rate && av_channel_layout_compare(&swrLayout, &fr->ch_layout) == 0) return true;
        swr_free(&swr.s);
        if (swr_alloc_set_opts2(&swr.s, &outLayout, AV_SAMPLE_FMT_FLTP, outRate, &fr->ch_layout,
                                static_cast<AVSampleFormat>(fr->format), fr->sample_rate, 0, nullptr) < 0 ||
            swr_init(swr.s) < 0) {
            return false;
        }
        av_channel_layout_uninit(&swrLayout);
        av_channel_layout_copy(&swrLayout, &fr->ch_layout);
        swrFmt = fr->format;
        swrRate = fr->sample_rate;
        return true;
    };
    auto pushConverted = [&](const uint8_t** inPtrs, int inSamples) -> Status {
        const int cap = swr_get_out_samples(swr.s, inSamples) + 64;
        uint8_t** data = nullptr;
        if (av_samples_alloc_array_and_samples(&data, nullptr, outCh, cap, AV_SAMPLE_FMT_FLTP, 0) < 0) return Status::kNoMemory;
        const int got = swr_convert(swr.s, data, cap, inPtrs, inSamples);
        Status st = Status::kOk;
        if (got < 0) st = Status::kFailed;
        else if (got > 0 && av_audio_fifo_write(fifo.f, reinterpret_cast<void**>(data), got) < got) st = Status::kNoMemory;
        av_freep(&data[0]);
        av_freep(&data);
        return st;
    };

    const double totalUs = [&] {
        double t = 0;
        for (const Range& r : ranges) t += static_cast<double>(std::min<int64_t>(r.endUs, in.durationUs() > 0 ? in.durationUs() : r.endUs) - r.startUs);
        return std::max(t, 1.0);
    }();
    double doneUs = 0;
    const int64_t duration = in.durationUs();
    const AVStream* ist = ifmt->streams[plan.index];
    const AVRational tbIn{1, inRate};
    Status failure = Status::kOk;

    for (const Range& r : ranges) {
        if (r.startUs < 0 || r.endUs <= r.startUs) return Status::kFailed;
        const bool toEnd = duration > 0 && r.endUs >= duration - kEndEpsilonUs;
        const int64_t startAbs = r.startUs + in.startUs();
        const int64_t endAbs = toEnd ? kEofUs : r.endUs + in.startUs();
        const int64_t rs0 = av_rescale_q(startAbs, AVRational{1, 1000000}, tbIn);
        const int64_t rs1 = toEnd ? INT64_MAX : av_rescale_q(endAbs, AVRational{1, 1000000}, tbIn);

        // Decode from a little before the start (a decoder needs a frame or two to settle), dropping what precedes it.
        bool ready = false;
        int64_t t = std::max(in.startUs(), startAbs - kPrerollUs), backoff = kPrerollUs;
        for (int attempt = 0; attempt < kSeekAttempts && !ready; ++attempt) {
            if (!seekAudio(in, plan.index, t)) return in.cancelled() ? Status::kCancelled : Status::kFailed;
            reader.flush();
            ready = true;
            AVFrame* fr = nullptr;
            int64_t s0 = 0;
            // Peek at the first frame: if it starts after the request, the seek overshot.
            for (;;) {
                const Status st = reader.next(fr, s0);
                if (st == Status::kSegmentTooShort) {
                    failure = Status::kSegmentTooShort;
                    break;
                }
                if (st != Status::kOk) return st;
                if (s0 > rs0 + fr->nb_samples && t > in.startUs()) {
                    ready = false;
                    t = std::max(in.startUs(), t - backoff);
                    backoff *= 2;
                    break;
                }
                // process this first frame like the rest
                if (s0 + fr->nb_samples > rs0) {
                    if (!ensureSwr(fr)) return Status::kFailed;
                    const int64_t from = std::max<int64_t>(s0, rs0) - s0;
                    const int64_t to = std::min<int64_t>(s0 + fr->nb_samples, rs1) - s0;
                    if (to > from) {
                        const uint8_t* ptrs[AV_NUM_DATA_POINTERS] = {};
                        const int bps = av_get_bytes_per_sample(static_cast<AVSampleFormat>(fr->format));
                        const int chs = fr->ch_layout.nb_channels;
                        if (av_sample_fmt_is_planar(static_cast<AVSampleFormat>(fr->format))) {
                            for (int c = 0; c < chs && c < AV_NUM_DATA_POINTERS; ++c) ptrs[c] = fr->extended_data[c] + from * bps;
                        } else {
                            ptrs[0] = fr->extended_data[0] + from * bps * chs;
                        }
                        const Status ps = pushConverted(ptrs, static_cast<int>(to - from));
                        if (ps != Status::kOk) return ps;
                    }
                }
                break;
            }
            if (failure == Status::kSegmentTooShort) break;
        }
        if (failure != Status::kOk) return failure;
        if (!ready) return Status::kSegmentTooShort;

        // The rest of the range.
        for (int n = 0;; ++n) {
            if ((n & (kCancelEvery - 1)) == 0 && in.cancelled()) return Status::kCancelled;
            AVFrame* fr = nullptr;
            int64_t s0 = 0;
            const Status st = reader.next(fr, s0);
            if (st == Status::kSegmentTooShort) break;
            if (st != Status::kOk) return st;
            if (s0 >= rs1) break;
            if (s0 + fr->nb_samples <= rs0) continue;
            if (!ensureSwr(fr)) return Status::kFailed;
            const int64_t from = std::max<int64_t>(s0, rs0) - s0;
            const int64_t to = std::min<int64_t>(s0 + fr->nb_samples, rs1) - s0;
            if (to <= from) continue;
            const uint8_t* ptrs[AV_NUM_DATA_POINTERS] = {};
            const int bps = av_get_bytes_per_sample(static_cast<AVSampleFormat>(fr->format));
            const int chs = fr->ch_layout.nb_channels;
            if (av_sample_fmt_is_planar(static_cast<AVSampleFormat>(fr->format))) {
                for (int c = 0; c < chs && c < AV_NUM_DATA_POINTERS; ++c) ptrs[c] = fr->extended_data[c] + from * bps;
            } else {
                ptrs[0] = fr->extended_data[0] + from * bps * chs;
            }
            Status ps = pushConverted(ptrs, static_cast<int>(to - from));
            if (ps != Status::kOk) return ps;
            ps = encodeFifo(false);
            if (ps != Status::kOk) return ps;
            if (hooks.progress && (n & 15) == 0) {
                const double us = static_cast<double>(av_rescale_q(s0, tbIn, AVRational{1, 1000000})) - static_cast<double>(startAbs);
                hooks.progress(std::min(1.0, (doneUs + std::max(0.0, us)) / totalUs));
            }
        }
        // The resampler holds a few samples back: let them out before the next segment (or the end).
        if (swr.s) {
            for (;;) {
                const int cap = swr_get_out_samples(swr.s, 0) + 64;
                uint8_t** data = nullptr;
                if (av_samples_alloc_array_and_samples(&data, nullptr, outCh, cap, AV_SAMPLE_FMT_FLTP, 0) < 0) return Status::kNoMemory;
                const int got = swr_convert(swr.s, data, cap, nullptr, 0);
                if (got > 0) av_audio_fifo_write(fifo.f, reinterpret_cast<void**>(data), got);
                av_freep(&data[0]);
                av_freep(&data);
                if (got <= 0) break;
            }
        }
        doneUs += static_cast<double>(std::min<int64_t>(r.endUs, duration > 0 ? duration : r.endUs) - r.startUs);
        result.actualRanges.push_back({r.startUs, toEnd ? duration : r.endUs});
    }
    av_channel_layout_uninit(&swrLayout);
    av_channel_layout_uninit(&outLayout);
    (void)ist;

    Status st = encodeFifo(true);
    if (st != Status::kOk) return st;
    avcodec_send_frame(enc.c, nullptr);
    st = writeEncoded();
    if (st != Status::kOk) return st;
    if (!mux.writeTrailer()) return out.failed() ? Status::kIoError : Status::kFailed;
    return Status::kOk;
}

}  // namespace

// ───────────────────────────── entry points ─────────────────────────────

Status probeAudio(ByteSource& src, const std::string& sourceExtension, const Hooks& hooks, AudioProbe& out) {
    out = AudioProbe{};
    try {
        Input in(src, hooks);
        Status st = in.open();
        if (st != Status::kOk) return st;
        const AudioPlan plan = planAudio(in.fmt(), sourceExtension);
        out.durationUs = in.durationUs();
        if (plan.index < 0) {
            out.unsupportedReason = "No audio track";
            return Status::kOk;
        }
        const AVCodecParameters* cp = in.fmt()->streams[plan.index]->codecpar;
        out.mime = audioMimeOf(cp->codec_id);
        out.bitrate = bitrateOf(in, cp, src.size());
        out.sampleRate = cp->sample_rate;
        out.channels = cp->ch_layout.nb_channels;
        out.canCompress = plan.decoderOk && plan.encoderOk && out.sampleRate > 0 && out.channels > 0;
        if (plan.copy) {
            out.cutSupported = true;
            out.outputExtension = plan.ext;
        } else if (out.canCompress) {
            out.cutSupported = true;
            out.reencode = true;
            out.outputExtension = "m4a";
        } else {
            out.cutSupported = false;
            out.unsupportedReason = std::string("No decoder for ") + avcodec_get_name(cp->codec_id);
        }
        return in.cancelled() ? Status::kCancelled : Status::kOk;
    } catch (const std::bad_alloc&) {
        return Status::kNoMemory;
    } catch (...) {
        return Status::kFailed;
    }
}

Status cutAudio(ByteSource& src, const std::string& sourceExtension, const std::vector<Range>& ranges,
                int compressBitratePerChannel, OutputSink& out, const Hooks& hooks, CutResult& result) {
    result = CutResult{};
    if (ranges.empty()) return Status::kFailed;
    try {
        Input in(src, hooks);
        Status st = in.open();
        if (st != Status::kOk) return st;
        const AudioPlan plan = planAudio(in.fmt(), sourceExtension);
        if (plan.index < 0) return Status::kUnsupported;
        const bool reencode = compressBitratePerChannel > 0 || !plan.copy;
        if (reencode) {
            if (!plan.decoderOk || !plan.encoderOk) return Status::kUnsupported;
            const AVCodecParameters* cp = in.fmt()->streams[plan.index]->codecpar;
            st = reencodeAudio(in, plan, ranges, compressBitratePerChannel, bitrateOf(in, cp, src.size()), out, hooks, result);
            result.outputExtension = "m4a";
        } else {
            st = copyAudio(in, plan, ranges, out, hooks, result);
            result.outputExtension = plan.ext;
        }
        if (st == Status::kOk && hooks.progress) hooks.progress(1.0);
        return st;
    } catch (const std::bad_alloc&) {
        return Status::kNoMemory;
    } catch (...) {
        return Status::kFailed;
    }
}

// ───────────────────────────── waveform ─────────────────────────────

namespace {

// 0..255 loudest level of any channel in the sample frames [0, n) of [fr], looking at every [stride]-th, each added to
// the bucket its position falls in.
struct PeakState {
    uint8_t* peaks;
    int buckets;
    double bucketsPerFrame;
    int64_t frameBase;  // sample frames decoded before this frame
};

template <typename T, bool kPlanar>
void scanFrame(const AVFrame* fr, int stride, double scale, double bias, PeakState& ps) {
    const int ch = fr->ch_layout.nb_channels;
    const int n = fr->nb_samples;
    for (int i = 0; i < n; i += stride) {
        double amp = 0;
        for (int c = 0; c < ch; ++c) {
            const T v = kPlanar ? reinterpret_cast<const T*>(fr->extended_data[c])[i]
                                : reinterpret_cast<const T*>(fr->extended_data[0])[static_cast<size_t>(i) * ch + c];
            const double a = std::fabs((static_cast<double>(v) - bias) * scale);
            if (a > amp) amp = a;
        }
        int level = static_cast<int>(amp * 255.0 + 0.5);
        if (level > 255) level = 255;
        int b = static_cast<int>(static_cast<double>(ps.frameBase + i) * ps.bucketsPerFrame);
        if (b >= ps.buckets) b = ps.buckets - 1;
        if (b >= 0 && level > ps.peaks[b]) ps.peaks[b] = static_cast<uint8_t>(level);
    }
}

bool scanFrameAny(const AVFrame* fr, int stride, PeakState& ps) {
    switch (static_cast<AVSampleFormat>(fr->format)) {
        case AV_SAMPLE_FMT_U8: scanFrame<uint8_t, false>(fr, stride, 1.0 / 128.0, 128.0, ps); return true;
        case AV_SAMPLE_FMT_U8P: scanFrame<uint8_t, true>(fr, stride, 1.0 / 128.0, 128.0, ps); return true;
        case AV_SAMPLE_FMT_S16: scanFrame<int16_t, false>(fr, stride, 1.0 / 32768.0, 0, ps); return true;
        case AV_SAMPLE_FMT_S16P: scanFrame<int16_t, true>(fr, stride, 1.0 / 32768.0, 0, ps); return true;
        case AV_SAMPLE_FMT_S32: scanFrame<int32_t, false>(fr, stride, 1.0 / 2147483648.0, 0, ps); return true;
        case AV_SAMPLE_FMT_S32P: scanFrame<int32_t, true>(fr, stride, 1.0 / 2147483648.0, 0, ps); return true;
        case AV_SAMPLE_FMT_FLT: scanFrame<float, false>(fr, stride, 1.0, 0, ps); return true;
        case AV_SAMPLE_FMT_FLTP: scanFrame<float, true>(fr, stride, 1.0, 0, ps); return true;
        case AV_SAMPLE_FMT_DBL: scanFrame<double, false>(fr, stride, 1.0, 0, ps); return true;
        case AV_SAMPLE_FMT_DBLP: scanFrame<double, true>(fr, stride, 1.0, 0, ps); return true;
        case AV_SAMPLE_FMT_S64: scanFrame<int64_t, false>(fr, stride, 1.0 / 9223372036854775808.0, 0, ps); return true;
        case AV_SAMPLE_FMT_S64P: scanFrame<int64_t, true>(fr, stride, 1.0 / 9223372036854775808.0, 0, ps); return true;
        default: return false;
    }
}

}  // namespace

Status waveform(ByteSource& src, const Hooks& hooks, Waveform& out) {
    out = Waveform{};
    try {
        Input in(src, hooks);
        Status st = in.open();
        if (st != Status::kOk) return st;
        const AudioPlan plan = planAudio(in.fmt(), "");
        if (plan.index < 0 || !plan.decoderOk) return Status::kUnsupported;
        FrameReader reader(in, plan.index);
        if (!reader.ok()) return Status::kUnsupported;

        int64_t durationUs = in.durationUs();
        if (durationUs <= 0) {
            // A raw stream that declares no length (.ac3): measure it from its packets, then read it from the start.
            Pkt p;
            if (!p.p) return Status::kNoMemory;
            const AVStream* ist = in.fmt()->streams[plan.index];
            int64_t first = AV_NOPTS_VALUE, last = 0, lastDur = 0;
            for (;;) {
                const Status ps = nextAudioPacket(in, plan.index, p.p);
                if (ps == Status::kSegmentTooShort) break;
                if (ps != Status::kOk) return ps;
                const int64_t ts = p.p->pts != AV_NOPTS_VALUE ? p.p->pts : p.p->dts;
                if (ts != AV_NOPTS_VALUE) {
                    if (first == AV_NOPTS_VALUE) first = ts;
                    last = ts;
                    lastDur = p.p->duration;
                }
                av_packet_unref(p.p);
            }
            if (first != AV_NOPTS_VALUE) durationUs = toUs(last + lastDur - first, ist->time_base);
            // Raw streams with no index rewind by byte position (there is no header to land in).
            if (av_seek_frame(in.fmt(), -1, 0, AVSEEK_FLAG_BYTE) < 0 && !seekAudio(in, plan.index, in.startUs())) return Status::kFailed;
            reader.flush();
        }
        if (durationUs <= 0) return Status::kFailed;

        const int sampleRate = reader.codec()->sample_rate > 0 ? reader.codec()->sample_rate : in.fmt()->streams[plan.index]->codecpar->sample_rate;
        if (sampleRate <= 0) return Status::kUnsupported;
        out.peaksPerSecond = peaksPerSecondFor(durationUs);
        const int buckets = bucketCountFor(durationUs, out.peaksPerSecond);
        out.peaks.assign(static_cast<size_t>(buckets), 0);
        const int stride = strideFor(sampleRate, out.peaksPerSecond);
        const double totalFrames = static_cast<double>(durationUs) / 1e6 * sampleRate;

        PeakState ps{out.peaks.data(), buckets, out.peaksPerSecond / sampleRate, 0};
        int64_t decoded = 0;
        bool reachedEnd = false;
        for (int n = 0;; ++n) {
            if ((n & 15) == 0 && in.cancelled()) return Status::kCancelled;
            AVFrame* fr = nullptr;
            int64_t s0 = 0;
            const Status r = reader.next(fr, s0);
            if (r == Status::kSegmentTooShort) {
                reachedEnd = true;
                break;
            }
            if (r != Status::kOk) {
                if (r == Status::kIoError) return r;
                break;  // a damaged tail: what was measured stands, the rest is flat (complete = false)
            }
            ps.frameBase = decoded;
            if (!scanFrameAny(fr, stride, ps)) return Status::kUnsupported;
            decoded += fr->nb_samples;
            if (hooks.progress && (n & 31) == 0) hooks.progress(std::min(1.0, static_cast<double>(decoded) / totalFrames));
        }
        // "Complete" means the decode got to the end of the file, not that it covered the declared length to the sample
        // (container durations are rounded and MP3 padding comes and goes).
        out.complete = reachedEnd && static_cast<double>(decoded) >= totalFrames * 0.9;
        if (hooks.progress) hooks.progress(1.0);
        return Status::kOk;
    } catch (const std::bad_alloc&) {
        return Status::kNoMemory;
    } catch (...) {
        return Status::kFailed;
    }
}

}  // namespace vemedia
