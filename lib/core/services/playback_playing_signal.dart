import 'package:flutter/foundation.dart';

/// Whether a video or audio file is playing in the viewer, on every platform (set by `PlaybackThrottleController`).
///
/// Not the same as `PlaybackThrottleController.isPlaybackActive`, which says "hold thumbnail work back": that exists for
/// Android, where a thumbnail decoder and ExoPlayer contend for the same hardware MediaCodec, and stays false on a
/// computer. This one is only the fact, for the few things that care on a computer -- such as the libmpv thumbnail
/// fallback, which software-decodes next to the player.
final ValueNotifier<bool> playbackPlayingSignal = ValueNotifier<bool>(false);
