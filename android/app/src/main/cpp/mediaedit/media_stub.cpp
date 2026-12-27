// The engine built without FFmpeg (-DVE_WITH_FFMPEG=OFF): media editing is not available, and every call says so.
#include "media_edit.h"

namespace vemedia {

bool available() { return false; }
Status probeVideo(ByteSource&, bool, const Hooks&, VideoProbe&) { return Status::kUnsupported; }
Status probeAudio(ByteSource&, const std::string&, const Hooks&, AudioProbe&) { return Status::kUnsupported; }
Status waveform(ByteSource&, const Hooks&, Waveform&) { return Status::kUnsupported; }
Status cutVideo(ByteSource&, const std::vector<Range>&, OutputSink&, const Hooks&, CutResult&) { return Status::kUnsupported; }
Status cutAudio(ByteSource&, const std::string&, const std::vector<Range>&, int, OutputSink&, const Hooks&, CutResult&) {
    return Status::kUnsupported;
}

}  // namespace vemedia
