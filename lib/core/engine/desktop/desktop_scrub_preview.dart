// Scrub-preview frames for the desktop player: the picture the seekbar shows while its thumb is being dragged.
//
// Android decodes these with a MediaCodec session of its own, opened when a drag starts and closed when it ends
// (NativePlayerManager.startScrubPreview / getScrubPreviewFrame / endScrubPreview), so the playing video is never
// disturbed. The desktop counterpart asks the engine's own FFmpeg thumbnailer (ve_video_thumbnail, the one behind
// desktop_video_thumbnails.dart) for the keyframe at or before each position:
//
//   seekbar drag -> VideoScrubPreviewController (debounce, cache) -> DesktopVideoBackend -> [this class: session
//   rules] -> DesktopEngineHost.scrubPreviewFrame -> ve_video_thumbnail (thumbnail pool, one blocking call)
//
// One native call is the container header plus one keyframe (tens of milliseconds for 1080p), already upright and
// correctly coloured, JPEG out at the size and quality the viewer asked for. It runs on a worker isolate, needs no
// player and no media-server session, and so nothing decrypted touches storage, as for playback.
//
// libmpv is deliberately NOT the source here: media_kit's Player.screenshot encodes its JPEG in pure Dart, one pixel
// at a time, which is fine for the single frame of a thumbnail and far too slow to run on every tick of a drag.
//
// A frame is the nearest keyframe at or before the position, so on a video with sparse keyframes the preview moves in
// steps (Android's scrub decoder, which decodes forward from the keyframe, is finer). A video the engine cannot decode
// (AV1, an unusual container, an engine built without FFmpeg) is reported as "no preview", which makes the viewer
// hide the preview for it, exactly as Android does for a codec it has no decoder for.
//
// This file is plain Dart on purpose (no Flutter, no media_kit, no engine): the source of pictures is handed in, so
// the session rules can be tested without any of them.
import 'dart:typed_data';

import 'desktop_native_thumbnails.dart' show NativeImageOutcome, NativeImageThumb;

/// Makes one picture of the video at [position]: at most [maxSize] px on its longest edge, as a JPEG of [quality]
/// (1-100), upright as the viewer shows the video. Anything but a [NativeImageThumb] means no picture could be made.
typedef ScrubFrameSource = Future<NativeImageOutcome> Function(
  Duration position, {
  required int maxSize,
  required int quality,
});

/// The preview session of ONE video, shared by whoever scrubs it (the seekbar, swipe-to-seek).
///
/// Like Android's, there is at most one session at a time: [start] closes the one before it, [end] closes it, and a
/// picture that was still being made for a session that is gone, or for a position that was since replaced by a newer
/// request, is dropped instead of being delivered out of order.
class DesktopScrubPreview {
  DesktopScrubPreview({required ScrubFrameSource source, void Function(String message)? log})
      : _source = source,
        _log = log ?? ((_) {});

  /// Size and quality of the picture [start] asks for. It is only thrown away (it answers "can this video be
  /// previewed at all"), so it is as small as can be; what costs is decoding the keyframe, and that is the same for
  /// any size.
  static const int probeSize = 32;
  static const int probeQuality = 30;

  final ScrubFrameSource _source;
  final void Function(String message) _log;

  /// Bumped by every [start] and [end]: work that began under an older value belongs to a session that is gone.
  int _generation = 0;

  /// Bumped by every [frame] call; only the newest one's picture is delivered.
  int _requests = 0;
  bool _open = false;

  /// Whether a session is open, i.e. [start] has answered true and [end] has not been called since.
  bool get isOpen => _open;

  /// Opens a session, closing any earlier one. Answers whether this video can be previewed at all: false when the
  /// engine cannot open or decode it, it has no picture (audio only), or the session was ended or replaced while the
  /// answer was being worked out. The viewer shows no preview for a false answer and asks for no frames.
  Future<bool> start() async {
    final generation = ++_generation;
    _open = false;
    final NativeImageOutcome outcome;
    try {
      outcome = await _source(Duration.zero, maxSize: probeSize, quality: probeQuality);
    } on Object catch (e) {
      _log('the scrub preview could not be opened: $e');
      return false;
    }
    if (generation != _generation) return false;
    _open = outcome is NativeImageThumb;
    return _open;
  }

  /// The JPEG of the picture nearest [position], or null when there is no session, no picture could be made, or the
  /// request was overtaken (a newer one, or [end] / [start]) before its picture was ready. The caller keeps showing
  /// whatever it already has on null.
  Future<Uint8List?> frame(Duration position, {required int maxSize, required int quality}) async {
    if (!_open) return null;
    final generation = _generation;
    final request = ++_requests;
    final NativeImageOutcome outcome;
    try {
      // The engine reads a negative time as "no explicit time" and would pick a frame by its own strategy.
      outcome = await _source(position.isNegative ? Duration.zero : position, maxSize: maxSize, quality: quality);
    } on Object catch (e) {
      _log('the scrub preview frame at $position could not be made: $e');
      return null;
    }
    if (generation != _generation || request != _requests) return null;
    return outcome is NativeImageThumb ? outcome.bytes : null;
  }

  /// Closes the session. Safe to call when none is open. A picture still being made is dropped when it arrives.
  void end() {
    _generation++;
    _open = false;
  }
}
