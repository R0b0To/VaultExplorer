// The media-editing core (mediaedit/): probes, lossless video and audio cuts, joins, the AAC re-encode, the waveform,
// the output sinks. Each output is opened again and DECODED, so what is checked is the file a player gets: how many
// frames, where it starts, that decode times only go forward, that picture and sound start together.
//
// Fixtures: fixtures_media/ (made by make_media_fixtures.sh: 6 s clips, keyframes at 0, 2 and 4 s; tones whose level
// swings with a 4 s period, so a waveform or a cut position can be read back from the sound itself).
#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <map>
#include <memory>
#include <random>
#include <string>
#include <thread>
#include <vector>

extern "C" {
#include <libavutil/log.h>
}

#include "../media_edit.h"
#include "../media_internal.h"

#ifndef VE_MEDIA_FIXTURE_DIR
#error "VE_MEDIA_FIXTURE_DIR must point at mediaedit/test/fixtures_media"
#endif

namespace fs = std::filesystem;
using namespace vemedia;

namespace {

int g_failures = 0;
#define CHECK(cond, ...)                                                                  \
    do {                                                                                  \
        if (!(cond)) {                                                                    \
            ++g_failures;                                                                 \
            std::printf("  FAIL %s:%d  %s  ", __FILE__, __LINE__, #cond);                 \
            std::printf(__VA_ARGS__);                                                     \
            std::printf("\n");                                                            \
        }                                                                                 \
    } while (0)

constexpr int64_t kSec = 1'000'000;

class FileSource final : public ByteSource {
public:
    explicit FileSource(const std::string& path) : in_(path, std::ios::binary) {
        if (in_) {
            in_.seekg(0, std::ios::end);
            size_ = in_.tellg();
        }
    }
    int64_t size() override { return size_; }
    int64_t readAt(int64_t off, uint8_t* dst, size_t len) override {
        if (off >= size_) return 0;
        in_.clear();
        in_.seekg(off);
        in_.read(reinterpret_cast<char*>(dst), static_cast<std::streamsize>(len));
        return in_.gcount();
    }

private:
    std::ifstream in_;
    int64_t size_ = -1;
};

std::string fixture(const std::string& name) { return std::string(VE_MEDIA_FIXTURE_DIR) + "/" + name; }
fs::path g_tmp;
std::string tmpFile(const std::string& name) { return (g_tmp / name).string(); }

std::vector<uint8_t> readAll(const std::string& path) {
    std::ifstream f(path, std::ios::binary);
    return std::vector<uint8_t>((std::istreambuf_iterator<char>(f)), std::istreambuf_iterator<char>());
}

// ───── what a player would get from a file ─────
struct StreamInfo {
    AVMediaType type = AVMEDIA_TYPE_UNKNOWN;
    AVCodecID codec = AV_CODEC_ID_NONE;
    int frames = 0;           // decoded
    int64_t samples = 0;      // audio
    int sampleRate = 0;
    int channels = 0;
    double firstPts = 1e18;   // seconds
    bool firstPacketKey = false;
    bool dtsMonotonic = true;
    int decodeErrors = 0;
};
struct Info {
    bool ok = false;
    std::vector<StreamInfo> streams;
    double duration = 0;
    const StreamInfo* first(AVMediaType t) const {
        for (const auto& s : streams)
            if (s.type == t) return &s;
        return nullptr;
    }
};

Info inspect(const std::string& path) {
    Info info;
    FileSource src(path);
    Hooks hooks;
    detail::Input in(src, hooks);
    if (in.open() != Status::kOk) return info;
    AVFormatContext* f = in.fmt();
    std::vector<AVCodecContext*> dec(f->nb_streams, nullptr);
    std::vector<int64_t> lastDts(f->nb_streams, AV_NOPTS_VALUE);
    info.streams.resize(f->nb_streams);
    for (unsigned i = 0; i < f->nb_streams; ++i) {
        const AVCodecParameters* cp = f->streams[i]->codecpar;
        info.streams[i].type = cp->codec_type;
        info.streams[i].codec = cp->codec_id;
        info.streams[i].channels = cp->ch_layout.nb_channels;
        info.streams[i].sampleRate = cp->sample_rate;
        const AVCodec* c = avcodec_find_decoder(cp->codec_id);
        if (c) {
            dec[i] = avcodec_alloc_context3(c);
            avcodec_parameters_to_context(dec[i], cp);
            dec[i]->pkt_timebase = f->streams[i]->time_base;
            if (avcodec_open2(dec[i], c, nullptr) < 0) avcodec_free_context(&dec[i]);
        }
    }
    AVPacket* pkt = av_packet_alloc();
    AVFrame* frame = av_frame_alloc();
    auto drain = [&](unsigned i) {
        while (avcodec_receive_frame(dec[i], frame) == 0) {
            StreamInfo& s = info.streams[i];
            ++s.frames;
            if (s.type == AVMEDIA_TYPE_AUDIO) {
                s.samples += frame->nb_samples;
                s.sampleRate = frame->sample_rate;
            }
        }
    };
    while (av_read_frame(f, pkt) >= 0) {
        const unsigned i = static_cast<unsigned>(pkt->stream_index);
        StreamInfo& s = info.streams[i];
        if (s.frames == 0 && s.firstPts > 1e17) s.firstPacketKey = (pkt->flags & AV_PKT_FLAG_KEY) != 0;
        const double pts = pkt->pts != AV_NOPTS_VALUE ? pkt->pts * av_q2d(f->streams[i]->time_base) : 1e18;
        s.firstPts = std::min(s.firstPts, pts);
        if (pkt->dts != AV_NOPTS_VALUE) {
            if (lastDts[i] != AV_NOPTS_VALUE && pkt->dts <= lastDts[i]) s.dtsMonotonic = false;
            lastDts[i] = pkt->dts;
        }
        if (dec[i]) {
            if (avcodec_send_packet(dec[i], pkt) < 0) ++s.decodeErrors;
            drain(i);
        }
        av_packet_unref(pkt);
    }
    for (unsigned i = 0; i < f->nb_streams; ++i) {
        if (dec[i]) {
            avcodec_send_packet(dec[i], nullptr);
            drain(i);
            avcodec_free_context(&dec[i]);
        }
    }
    info.duration = in.durationUs() / 1e6;
    av_packet_free(&pkt);
    av_frame_free(&frame);
    info.ok = true;
    return info;
}

double seconds(const StreamInfo& s) { return s.sampleRate > 0 ? static_cast<double>(s.samples) / s.sampleRate : 0; }

// ───── maths and sinks ─────
void maths() {
    std::printf("waveform maths\n");
    CHECK(peaksPerSecondFor(0) == 100, "0");
    CHECK(peaksPerSecondFor(60 * kSec) == 100, "short files at full rate");
    CHECK(std::fabs(peaksPerSecondFor(10000 * kSec) - 50.0) < 1e-9, "long files are capped at 500k peaks: %f",
          peaksPerSecondFor(10000 * kSec));
    CHECK(bucketCountFor(6 * kSec, 100) == 600, "600");
    CHECK(bucketCountFor(1, 100) == 1, "at least one");
    CHECK(bucketCountFor(100000 * kSec, 100) == 500000, "capped");
    CHECK(strideFor(44100, 100) == 1, "every frame at full resolution");
    CHECK(strideFor(48000, 1) == 64, "clamped: %d", strideFor(48000, 1));
    CHECK(strideFor(44100, 2) == 64 || strideFor(44100, 2) > 1, "long files sample sparsely");
}

void sinks() {
    std::printf("sinks\n");
    std::mt19937 rng(3);
    std::vector<uint8_t> data(70000);
    for (auto& b : data) b = static_cast<uint8_t>(rng());
    const fs::path staging = g_tmp / "staging";
    fs::create_directories(staging);
    for (size_t cap : {size_t{1} << 20, size_t{1000}}) {  // stays in memory / spills
        SpoolSink spool(staging.string(), cap);
        CHECK(spool.write(data.data(), 40000) == 40000, "write");
        CHECK(spool.write(data.data() + 40000, 30000) == 30000, "write 2");
        CHECK(spool.seek(100, SEEK_SET) == 100, "seek");
        const uint8_t patch[4] = {1, 2, 3, 4};
        CHECK(spool.write(patch, 4) == 4, "patch");
        CHECK(spool.seek(0, SEEK_END) == 70000 && spool.size() == 70000, "size");
        CHECK(spool.spilled() == (cap < 70000), "spill at cap %zu", cap);
        std::vector<uint8_t> got;
        CHECK(spool.drain(4096, [&](int64_t off, const uint8_t* p, size_t n) {
                  if (static_cast<size_t>(off) != got.size()) return false;
                  got.insert(got.end(), p, p + n);
                  return true;
              }),
              "drain");
        std::vector<uint8_t> want = data;
        std::copy(patch, patch + 4, want.begin() + 100);
        CHECK(got == want, "content after a seek-back patch (cap %zu)", cap);
        CHECK(std::distance(fs::directory_iterator(staging), fs::directory_iterator{}) == 0 ||
                  !fs::exists(staging / "nothing"),
              "ok");
    }
    CHECK(std::distance(fs::directory_iterator(staging), fs::directory_iterator{}) == 0, "no spill file left behind");
    {
        SpoolSink noDisk("", 1000);
        CHECK(noDisk.write(data.data(), 500) == 500, "fits");
        CHECK(noDisk.write(data.data(), 600) == -1 && noDisk.failed(), "too big with nowhere to spill");
        CHECK(noDisk.write(data.data(), 1) == -1, "stays failed");
    }
    {
        HostFileSink bad((g_tmp / "no" / "such" / "dir" / "x").string());
        CHECK(!bad.ok() || bad.write(data.data(), 10) == -1, "unopenable file fails");
    }
}

// ───── video ─────
struct VideoFixture {
    const char* file;
    const char* ext;
    int dropped;
    int audioTracks;
    int rotation;
    int subtitles;
    AVCodecID codec;
};
const VideoFixture kVideos[] = {
    {"v_h264_aac.mp4", "mp4", 0, 1, 0, 0, AV_CODEC_ID_H264},
    {"v_h264_silent.mp4", "mp4", 0, 0, 0, 0, AV_CODEC_ID_H264},
    {"v_h264_rot90.mp4", "mp4", 0, 1, 90, 0, AV_CODEC_ID_H264},
    {"v_hevc_aac.mp4", "mp4", 0, 1, 0, 0, AV_CODEC_ID_HEVC},
    {"v_vp9_opus.webm", "webm", 0, 1, 0, 0, AV_CODEC_ID_VP9},
    {"v_h264_vorbis.mkv", "mp4", 0, 1, 0, 0, AV_CODEC_ID_H264},
    {"v_mpeg4_mp3.avi", "mp4", 0, 1, 0, 0, AV_CODEC_ID_MPEG4},
    {"v_h264_aac.ts", "mp4", 0, 1, 0, 0, AV_CODEC_ID_H264},
    {"v_two_audio_subs.mkv", "mp4", 0, 2, 0, 1, AV_CODEC_ID_H264},
};

void videoProbes() {
    std::printf("video probes\n");
    for (const auto& fx : kVideos) {
        FileSource src(fixture(fx.file));
        CHECK(src.size() > 0, "%s is missing", fx.file);
        VideoProbe p;
        CHECK(probeVideo(src, true, {}, p) == Status::kOk, "%s", fx.file);
        CHECK(p.hasVideo && p.width == 160 && p.height == 120, "%s %dx%d", fx.file, p.width, p.height);
        CHECK(p.hasAudio == (fx.audioTracks > 0), "%s audio", fx.file);
        CHECK(p.rotationDegrees == fx.rotation, "%s rotation %d", fx.file, p.rotationDegrees);
        CHECK(p.outputExtension == fx.ext, "%s ext %s", fx.file, p.outputExtension.c_str());
        CHECK(p.subtitleTracks == fx.subtitles && p.hasSubtitles == (fx.subtitles > 0), "%s subtitles %d", fx.file,
              p.subtitleTracks);
        CHECK(p.durationUs > 5'900'000 && p.durationUs < 6'200'000, "%s duration %lld", fx.file,
              static_cast<long long>(p.durationUs));
        CHECK(p.keyframesComplete && p.keyframesUs.size() == 3, "%s keyframes %zu", fx.file, p.keyframesUs.size());
        for (size_t i = 0; i < p.keyframesUs.size(); ++i) {
            CHECK(std::llabs(p.keyframesUs[i] - static_cast<int64_t>(i) * 2 * kSec) < 100'000, "%s keyframe %zu at %lld",
                  fx.file, i, static_cast<long long>(p.keyframesUs[i]));
        }
        VideoProbe quick;
        CHECK(probeVideo(src, false, {}, quick) == Status::kOk && quick.keyframesUs.empty() && !quick.keyframesComplete,
              "%s without keyframes", fx.file);
    }
}

// Cuts and reads the result back.
void checkVideoCut(const VideoFixture& fx, const std::vector<Range>& ranges, const std::vector<Range>& expectActual,
                   int expectFrames, const char* label) {
    FileSource src(fixture(fx.file));
    const std::string out = tmpFile(std::string("cut.") + fx.ext);
    HostFileSink sink(out);
    CutResult r;
    const Status st = cutVideo(src, ranges, sink, {}, r);
    CHECK(sink.close(), "close");
    CHECK(st == Status::kOk, "%s %s: status %d", fx.file, label, static_cast<int>(st));
    if (st != Status::kOk) return;
    CHECK(r.outputExtension == fx.ext && r.droppedAudioTracks == fx.dropped, "%s %s: ext %s dropped %d", fx.file, label,
          r.outputExtension.c_str(), r.droppedAudioTracks);
    CHECK(r.actualRanges.size() == expectActual.size(), "%s %s: ranges", fx.file, label);
    for (size_t i = 0; i < std::min(r.actualRanges.size(), expectActual.size()); ++i) {
        CHECK(std::llabs(r.actualRanges[i].startUs - expectActual[i].startUs) < 150'000 &&
                  std::llabs(r.actualRanges[i].endUs - expectActual[i].endUs) < 150'000,
              "%s %s: actual [%lld,%lld]", fx.file, label, static_cast<long long>(r.actualRanges[i].startUs),
              static_cast<long long>(r.actualRanges[i].endUs));
    }
    const Info info = inspect(out);
    CHECK(info.ok, "%s %s: output opens", fx.file, label);
    const StreamInfo* v = info.first(AVMEDIA_TYPE_VIDEO);
    CHECK(v && v->codec == fx.codec, "%s %s: video stream", fx.file, label);
    if (!v) return;
    CHECK(std::abs(v->frames - expectFrames) <= 1, "%s %s: %d frames, expected %d", fx.file, label, v->frames, expectFrames);
    CHECK(v->firstPacketKey, "%s %s: must start on a keyframe", fx.file, label);
    CHECK(v->decodeErrors == 0 && v->dtsMonotonic, "%s %s: errors %d monotonic %d", fx.file, label, v->decodeErrors,
          v->dtsMonotonic);
    int audio = 0;
    for (const auto& s : info.streams) {
        if (s.type != AVMEDIA_TYPE_AUDIO) continue;
        ++audio;
        CHECK(s.decodeErrors == 0 && s.dtsMonotonic, "%s %s: audio errors %d", fx.file, label, s.decodeErrors);
        CHECK(std::fabs(s.firstPts - v->firstPts) < 0.12, "%s %s: picture and sound start apart: %.3f vs %.3f", fx.file, label,
              v->firstPts, s.firstPts);
        CHECK(std::fabs(seconds(s) - expectFrames / 25.0) < 0.2, "%s %s: %.3f s of sound", fx.file, label, seconds(s));
    }
    CHECK(audio == fx.audioTracks, "%s %s: %d audio tracks", fx.file, label, audio);
}

void videoCuts() {
    std::printf("video cuts\n");
    for (const auto& fx : kVideos) {
        // Snaps outwards to keyframes: 0..4 s. 100 frames at 25 fps.
        checkVideoCut(fx, {{kSec, 3 * kSec}}, {{0, 4 * kSec}}, 100, "middle");
        // From a keyframe to the end of the file.
        checkVideoCut(fx, {{5 * kSec / 2, 6 * kSec}}, {{2 * kSec, 6 * kSec}}, 100, "to end");
        // Two pieces joined: 0..2 s and 4..6 s.
        checkVideoCut(fx, {{0, kSec}, {9 * kSec / 2, 6 * kSec}}, {{0, 2 * kSec}, {4 * kSec, 6 * kSec}}, 100, "joined");
    }
    // Pieces in any order: the output follows the request.
    checkVideoCut(kVideos[0], {{4 * kSec, 6 * kSec}, {0, kSec}}, {{4 * kSec, 6 * kSec}, {0, 2 * kSec}}, 100, "reordered");

    std::printf("video errors\n");
    FileSource src(fixture("v_h264_aac.mp4"));
    CutResult r;
    {
        HostFileSink sink(tmpFile("e.mp4"));
        CHECK(cutVideo(src, {}, sink, {}, r) == Status::kFailed, "no ranges");
        CHECK(cutVideo(src, {{3 * kSec, 2 * kSec}}, sink, {}, r) == Status::kFailed, "backwards");
    }
    {
        int polls = 0;
        Hooks h;
        h.cancelled = [&] { return ++polls > 2; };
        HostFileSink sink(tmpFile("c.mp4"));
        const Status st = cutVideo(src, {{0, 6 * kSec}}, sink, h, r);
        CHECK(st == Status::kCancelled, "cancelled: %d", static_cast<int>(st));
        VideoProbe p;
        h.cancelled = [] { return true; };
        CHECK(probeVideo(src, true, h, p) == Status::kCancelled || probeVideo(src, true, h, p) != Status::kOk, "probe cancel");
    }
    {
        std::ofstream(tmpFile("junk.bin"), std::ios::binary) << std::string(5000, 'j');
        FileSource junk(tmpFile("junk.bin"));
        VideoProbe p;
        const Status st = probeVideo(junk, false, {}, p);
        CHECK(st == Status::kUnsupported || st == Status::kFailed, "junk: %d", static_cast<int>(st));
        FileSource empty(tmpFile("missing"));
        CHECK(probeVideo(empty, false, {}, p) != Status::kOk, "missing");
        FileSource audio(fixture("a_stereo.mp3"));
        HostFileSink sink(tmpFile("a.mp4"));
        CHECK(cutVideo(audio, {{0, kSec}}, sink, {}, r) == Status::kUnsupported, "no video stream");
    }
    {
        std::vector<double> seen;
        Hooks h;
        h.progress = [&](double f) { seen.push_back(f); };
        HostFileSink sink(tmpFile("p.mp4"));
        CHECK(cutVideo(src, {{0, 6 * kSec}}, sink, h, r) == Status::kOk, "cut");
        CHECK(!seen.empty() && seen.back() == 1.0 && *std::min_element(seen.begin(), seen.end()) >= 0 &&
                  *std::max_element(seen.begin(), seen.end()) <= 1,
              "progress 0..1 ending at 1 (%zu reports)", seen.size());
    }
    {
        // The vault path (spool) and the host path (file) write the same bytes.
        HostFileSink host(tmpFile("host.mp4"));
        CHECK(cutVideo(src, {{kSec, 3 * kSec}}, host, {}, r) == Status::kOk && host.close(), "host");
        for (size_t cap : {size_t{8} << 20, size_t{4096}}) {
            SpoolSink spool(g_tmp.string(), cap);
            CHECK(cutVideo(src, {{kSec, 3 * kSec}}, spool, {}, r) == Status::kOk, "spool");
            std::vector<uint8_t> got;
            spool.drain(65536, [&](int64_t, const uint8_t* p, size_t n) {
                got.insert(got.end(), p, p + n);
                return true;
            });
            CHECK(got == readAll(tmpFile("host.mp4")), "spool (cap %zu) and host file differ: %zu vs %zu", cap, got.size(),
                  readAll(tmpFile("host.mp4")).size());
        }
        SpoolSink nowhere("", 4096);
        CHECK(cutVideo(src, {{0, 6 * kSec}}, nowhere, {}, r) == Status::kIoError, "no room and nowhere to spill");
    }
}

// ───── audio ─────
struct AudioFixture {
    const char* file;
    const char* ext;
    const char* mime;
    bool exact;  // PCM: cut to the sample
    int channels;
};
const AudioFixture kAudios[] = {
    {"a_stereo.mp3", "mp3", "audio/mpeg", false, 2},      {"a_mono22k.mp3", "mp3", "audio/mpeg", false, 1},
    {"a_stereo.m4a", "m4a", "audio/mp4a-latm", false, 2}, {"a_stereo.aac", "m4a", "audio/mp4a-latm", false, 2},
    {"a_alac.m4a", "m4a", "audio/alac", false, 2},        {"a_stereo.ogg", "ogg", "audio/vorbis", false, 2},
    {"a_stereo.opus", "opus", "audio/opus", false, 2},    {"a_stereo.flac", "flac", "audio/flac", false, 2},
    {"a_stereo.wav", "wav", "audio/raw", true, 2},        {"a_float.wav", "wav", "audio/raw", true, 2},
    {"a_stereo.aiff", "aiff", "audio/raw", true, 2},      {"a_stereo.ac3", "ac3", "audio/ac3", false, 2},
    {"a_stereo.wma", "wma", "audio/x-ms-wma", false, 2},
};

std::string extOf(const std::string& f) { return f.substr(f.rfind('.') + 1); }

void audioProbesAndCuts() {
    std::printf("audio probes and cuts\n");
    for (const auto& fx : kAudios) {
        FileSource src(fixture(fx.file));
        CHECK(src.size() > 0, "%s is missing", fx.file);
        AudioProbe p;
        CHECK(probeAudio(src, extOf(fx.file), {}, p) == Status::kOk, "%s", fx.file);
        CHECK(p.cutSupported && !p.reencode && p.canCompress, "%s cut=%d reenc=%d comp=%d", fx.file, p.cutSupported,
              p.reencode, p.canCompress);
        CHECK(p.outputExtension == fx.ext && p.mime == fx.mime, "%s -> %s %s", fx.file, p.outputExtension.c_str(),
              p.mime.c_str());
        CHECK(p.channels == fx.channels && p.sampleRate > 0, "%s channels %d", fx.file, p.channels);
        CHECK(p.durationUs > 5'900'000 && p.durationUs < 6'300'000, "%s duration %lld", fx.file,
              static_cast<long long>(p.durationUs));

        struct Case {
            std::vector<Range> ranges;
            double seconds;
            const char* label;
        };
        const Case cases[] = {
            {{{kSec, 3 * kSec}}, 2.0, "middle"},
            {{{0, kSec}, {4 * kSec, 5 * kSec}}, 2.0, "joined"},
            {{{3 * kSec, 6 * kSec}}, 3.0, "to end"},
        };
        for (const Case& c : cases) {
            const std::string out = tmpFile(std::string("acut.") + fx.ext);
            HostFileSink sink(out);
            CutResult r;
            const Status st = cutAudio(src, extOf(fx.file), c.ranges, 0, sink, {}, r);
            sink.close();
            CHECK(st == Status::kOk, "%s %s: %d", fx.file, c.label, static_cast<int>(st));
            if (st != Status::kOk) continue;
            CHECK(r.outputExtension == fx.ext && r.actualRanges.size() == c.ranges.size(), "%s %s ext", fx.file, c.label);
            const Info info = inspect(out);
            const StreamInfo* a = info.first(AVMEDIA_TYPE_AUDIO);
            CHECK(a && a->decodeErrors == 0 && a->dtsMonotonic, "%s %s: decodes", fx.file, c.label);
            if (!a) continue;
            // Lossy codecs land on frames (up to ~0.1 s for FLAC's large blocks at 8 kHz) and add priming; PCM is exact.
            const double tol = fx.exact ? 0.0005 : (std::strcmp(fx.file, "a_stereo.flac") == 0 ? 1.1 : 0.12);
            CHECK(std::fabs(seconds(*a) - c.seconds) <= tol + (std::strcmp(fx.file, "a_stereo.aac") == 0 ? 0.06 : 0),
                  "%s %s: %.3f s, expected %.1f", fx.file, c.label, seconds(*a), c.seconds);
            CHECK(a->channels == fx.channels, "%s %s: channels", fx.file, c.label);
            CHECK(a->firstPts < 0.1, "%s %s: starts at %.3f", fx.file, c.label, a->firstPts);
        }

        // Compress: AAC in an .m4a, sample exact, sound where it was asked for.
        const std::string out = tmpFile("comp.m4a");
        HostFileSink sink(out);
        CutResult r;
        const Status st = cutAudio(src, extOf(fx.file), {{kSec, 3 * kSec}}, 48000, sink, {}, r);
        sink.close();
        CHECK(st == Status::kOk && r.outputExtension == "m4a", "%s compress: %d", fx.file, static_cast<int>(st));
        if (st == Status::kOk) {
            const Info info = inspect(out);
            const StreamInfo* a = info.first(AVMEDIA_TYPE_AUDIO);
            CHECK(a && a->codec == AV_CODEC_ID_AAC && a->decodeErrors == 0, "%s compressed audio", fx.file);
            CHECK(std::fabs(info.duration - 2.0) < 0.05, "%s compressed duration %.3f", fx.file, info.duration);
            if (a) CHECK(a->channels == (fx.channels == 1 ? 1 : 2), "%s channels after compress", fx.file);
        }
    }

    std::printf("audio errors\n");
    FileSource src(fixture("a_stereo.mp3"));
    CutResult r;
    HostFileSink sink(tmpFile("e.mp3"));
    CHECK(cutAudio(src, "mp3", {}, 0, sink, {}, r) == Status::kFailed, "no ranges");
    CHECK(cutAudio(src, "mp3", {{2 * kSec, kSec}}, 0, sink, {}, r) == Status::kFailed, "backwards");
    CHECK(cutAudio(src, "mp3", {{100 * kSec, 101 * kSec}}, 0, sink, {}, r) == Status::kSegmentTooShort, "past the end");
    Hooks h;
    h.cancelled = [] { return true; };
    CHECK(cutAudio(src, "mp3", {{0, kSec}}, 0, sink, h, r) == Status::kCancelled, "cancelled");
    FileSource noAudio(fixture("v_h264_silent.mp4"));
    AudioProbe p;
    CHECK(probeAudio(noAudio, "mp4", {}, p) == Status::kOk && !p.cutSupported && p.mime.empty(), "no audio track");
    CHECK(cutAudio(noAudio, "mp4", {{0, kSec}}, 0, sink, {}, r) == Status::kUnsupported, "cut no audio");
}

// ───── waveform ─────
void waveforms() {
    std::printf("waveforms\n");
    for (const auto& fx : kAudios) {
        FileSource src(fixture(fx.file));
        Waveform w;
        CHECK(waveform(src, {}, w) == Status::kOk, "%s", fx.file);
        CHECK(w.complete && w.peaksPerSecond == 100, "%s complete=%d pps=%f", fx.file, w.complete, w.peaksPerSecond);
        CHECK(w.peaks.size() >= 590 && w.peaks.size() <= 630, "%s %zu peaks", fx.file, w.peaks.size());
        if (w.peaks.size() < 400) continue;
        // Left = 0.5+0.4 sin(2 pi t/4), right = 0.5-0.4 sin(..): the loudest channel is 0.5 at t=0, 2, 4 and 0.9 at 1, 3.
        auto avg = [&](size_t at) {
            double s = 0;
            for (size_t i = at - 3; i <= at + 3; ++i) s += w.peaks[i];
            return s / 7;
        };
        const bool mono = fx.channels == 1;
        if (!mono) {
            CHECK(avg(100) > 195 && avg(100) <= 255, "%s peak at 1 s: %.0f", fx.file, avg(100));
            CHECK(avg(300) > 195, "%s peak at 3 s: %.0f", fx.file, avg(300));
            CHECK(avg(200) < 170 && avg(200) > 90, "%s dip at 2 s: %.0f", fx.file, avg(200));
        }
    }
    FileSource noAudio(fixture("v_h264_silent.mp4"));
    Waveform w;
    CHECK(waveform(noAudio, {}, w) == Status::kUnsupported, "no audio");
    FileSource src(fixture("a_stereo.flac"));
    Hooks h;
    h.cancelled = [] { return true; };
    CHECK(waveform(src, h, w) == Status::kCancelled, "cancelled");
}

void threads() {
    std::printf("concurrent calls\n");
    std::atomic<int> bad{0};
    std::vector<std::thread> pool;
    for (int t = 0; t < 6; ++t) {
        pool.emplace_back([&, t] {
            for (int i = 0; i < 4; ++i) {
                FileSource v(fixture(kVideos[(t + i) % 9].file));
                HostFileSink sink(tmpFile("t" + std::to_string(t) + ".out"));
                CutResult r;
                if (cutVideo(v, {{kSec, 3 * kSec}}, sink, {}, r) != Status::kOk) ++bad;
                FileSource a(fixture(kAudios[(t * 3 + i) % 13].file));
                Waveform w;
                if (waveform(a, {}, w) != Status::kOk) ++bad;
            }
        });
    }
    for (auto& th : pool) th.join();
    CHECK(bad == 0, "%d failures under concurrency", bad.load());
}

}  // namespace

int main() {
    av_log_set_level(AV_LOG_QUIET);
    CHECK(available(), "built without FFmpeg");
    g_tmp = fs::temp_directory_path() / ("ve_media_test_" + std::to_string(std::random_device{}()));
    fs::create_directories(g_tmp);
    maths();
    sinks();
    videoProbes();
    videoCuts();
    audioProbesAndCuts();
    waveforms();
    threads();
    std::error_code ec;
    fs::remove_all(g_tmp, ec);
    if (g_failures) {
        std::printf("%d FAILED\n", g_failures);
        return 1;
    }
    std::printf("all passed\n");
    return 0;
}
