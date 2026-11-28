import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/services/desktop_thumbnail_slots.dart';
import 'package:vaultexplorer/core/services/playback_playing_signal.dart';
import 'package:vaultexplorer/core/widgets/thumbnail/thumbnail_concurrency.dart';

class PlaybackThrottleController {
  PlaybackThrottleController._();

  /// "Hold thumbnail work back": while true, background thumbnail work is gated, adjacent work (the carousel's
  /// neighbours) runs one at a time, queued video thumbnails are cancelled when it turns on, and video thumbnails are
  /// not persisted. It exists because on Android a thumbnail decoder and ExoPlayer contend for the same hardware
  /// MediaCodec, so it is only ever true on Android: a computer's thumbnails are decoded in software by the engine
  /// (desktop_native_thumbnails.dart) and nothing contends. What is playing is in [isPlaybackPlaying] on every platform.
  static final ValueNotifier<bool> isPlaybackActive = ValueNotifier<bool>(
    false,
  );

  /// Whether something is playing in the viewer, on every platform (see [playbackPlayingSignal]).
  static ValueNotifier<bool> get isPlaybackPlaying => playbackPlayingSignal;

  static VaultFileIoApi? _fileIoApi;

  /// Connects this process-wide playback signal to the engine API during app
  /// bootstrap. Keeping the UI-side signal static preserves the existing
  /// thumbnail throttling behaviour for callers without a [BuildContext].
  static void configure(VaultFileIoApi fileIoApi) {
    _fileIoApi = fileIoApi;
  }

  /// Completes when the current playback initialization finishes (or
  /// immediately if no playback session is initializing). Video thumbnail
  /// extraction tasks await this before starting, ensuring the ExoPlayer
  /// MediaCodec claim is resolved before a thumbnail decoder contends for
  /// the same hardware instance.
  static Completer<void>? _initGate;

  /// Call at the start of ExoPlayer initialization to lock the gate.
  static void setInitializing() {
    _initGate ??= Completer<void>();
  }

  /// Call after ExoPlayer initialization completes (success or failure)
  /// to release any tasks waiting on the gate.
  static void setInitialized() {
    if (_initGate != null && !_initGate!.isCompleted) {
      _initGate!.complete();
    }
    _initGate = null;
  }

  /// A future that completes once the active ExoPlayer initialization is
  /// finished. Returns immediately if no initialization is in progress.
  ///
  /// Immediate on a computer: the gate protects the hardware MediaCodec claim, which only Android has, and waiting for
  /// the player to initialise would only hold the carousel's and the prefetch's thumbnails back.
  static Future<void> get initGate => isDesktopPlatform ? Future.value() : (_initGate?.future ?? Future.value());

  /// What the engine was last told, so it hears every change whatever the thumbnail throttle does.
  static bool _engineActive = false;

  static Future<void> setActive(bool active) async {
    playbackPlayingSignal.value = active;
    // The thumbnail throttle is Android's (see [isPlaybackActive]); on a computer it stays off while playing.
    final throttle = active && !isDesktopPlatform;
    if (isPlaybackActive.value != throttle) {
      isPlaybackActive.value = throttle;
      if (throttle) {
        ThumbnailConcurrency.videoLimiter.cancelAll();
      }
    }
    if (_engineActive != active) {
      _engineActive = active;
      await _fileIoApi?.setPlaybackActive(active);
    } else if (active) {
      await _fileIoApi?.setPlaybackActive(true);
    }
  }
}
