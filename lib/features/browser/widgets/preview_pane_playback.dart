import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/models/thumbnail_quality.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/models/thumbnail_cache_mode.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/features/browser/models/tab_id.dart';
import 'package:vaultexplorer/features/browser/viewer/background_playback/background_playback_host.dart';
import 'package:vaultexplorer/features/browser/viewer/background_playback/preview_playback_registry.dart';
import 'package:vaultexplorer/features/browser/viewer/media_playback_paths.dart';
import 'package:vaultexplorer/features/browser/viewer/native_video_controller.dart';
import 'package:vaultexplorer/features/browser/viewer/video_playback_manager.dart';
import 'package:vaultexplorer/features/browser/widgets/preview_pane_handoff.dart';

/// What a preview player widget says about the file it plays.
abstract interface class PreviewPlayerTarget {
  MountedContainer get container;
  String get filePath;

  /// The folder the file was selected in, and the thumbnail settings: carried into
  /// the background session so that expanding it into the full viewer behaves as
  /// if it had been opened here.
  String? get startingFolder;
  ThumbnailQuality get quality;
  ThumbnailCacheMode get cacheMode;

  /// The workspace tab the pane is in: it shows the "playing" indicator while the
  /// preview plays, and after it is popped out.
  TabId? get tabId;
}

/// The native-player lifecycle and controls shared by the preview pane's video
/// and audio players.
mixin PreviewPanePlayback<W extends StatefulWidget> on State<W> {
  PreviewPlayerTarget get target;

  /// Whether popping out opens the floating player (video) rather than a
  /// background audio session.
  bool get popsOutFloating;

  Future<void> togglePlay(NativeVideoController controller);

  /// Whether the transport has a mute button (video only).
  bool get canMute => false;

  /// The pane's mute choice. It is the viewer's own `videoMuted` setting, so
  /// muting in either place holds in both.
  bool _muted = false;

  VideoPlaybackManager? _manager;
  NativeVideoController? _controller;
  bool _starting = false;
  double? _dragMs;

  /// The running player, or null before play is pressed and after hand-off.
  NativeVideoController? get previewController => _controller;

  /// True once the player belongs to [BackgroundPlaybackHost]: this pane must
  /// then neither dispose nor drive it any more.
  bool _handedOff = false;

  /// The player's creation, which is asynchronous: a manager must not be
  /// disposed under it.
  Future<void>? _activation;

  @override
  void dispose() {
    PreviewPlaybackRegistry.instance.unregister(this);
    _clearAudible();
    if (!_handedOff) {
      _controller?.removeListener(_onTick);
      final manager = _manager;
      if (manager != null) {
        final pending = _activation;
        if (pending != null && _controller == null) {
          unawaited(
            pending.then<void>((_) {}, onError: (_) {}).whenComplete(
              manager.dispose,
            ),
          );
        } else {
          manager.dispose();
        }
      }
    }
    super.dispose();
  }

  void _onTick() {
    _reportAudible();
    if (mounted) setState(() {});
  }

  /// Tells the host whether this pane is making sound, so the tab it is in can
  /// show its "playing" indicator while the preview plays.
  void _reportAudible() {
    final controller = _controller;
    BackgroundPlaybackHost.instance.setViewerAudible(
      this,
      target.tabId,
      audible:
          !_handedOff &&
          controller != null &&
          !controller.isDisposed &&
          !_muted &&
          controller.value.isPlaying,
    );
  }

  void _clearAudible() => BackgroundPlaybackHost.instance.setViewerAudible(
    this,
    null,
    audible: false,
  );

  Future<bool> _loadMuted() async {
    try {
      final settings = await ProviderScope.containerOf(
        context,
        listen: false,
      ).read(appSettingsServiceProvider).loadSettings();
      return settings.videoMuted;
    } catch (_) {
      // Keep the current mute state if the saved preference cannot be read.
      return _muted;
    }
  }

  Future<void> _saveMuted(bool muted) async {
    try {
      await ProviderScope.containerOf(context, listen: false)
          .read(appSettingsServiceProvider)
          .updateSettings((s) => s.copyWith(videoMuted: muted));
    } catch (_) {
      // The player is muted all the same; only the preference was not kept.
    }
  }

  void _toggleMute(NativeVideoController controller) {
    final muted = !_muted;
    setState(() => _muted = muted);
    unawaited(controller.setVolume(muted ? 0 : 100));
    _reportAudible();
    unawaited(_saveMuted(muted));
  }

  Future<void> _start() async {
    if (_starting || _manager != null) return;
    setState(() => _starting = true);
    // The app has a single native player; background playback lets go of it first.
    if (BackgroundPlaybackHost.instance.needsRelease) {
      await BackgroundPlaybackHost.instance.closeAndWait();
      if (!mounted) return;
    }
    if (canMute) {
      _muted = await _loadMuted();
      if (!mounted) return;
    }
    // Played through a manager, like the viewer does, so the running player can be
    // handed over as it is (see _popOut).
    final manager = VideoPlaybackManager();
    _handedOff = false;
    _manager = manager;
    // From here on this pane holds the native player: anything else that
    // starts playing (the viewer, music mode, an editor) stops it first.
    PreviewPlaybackRegistry.instance.register(this, _stopForOtherPlayback);
    final activation = manager.activate(
      fileName: target.filePath,
      volId: target.container.volId,
      filePath: nativePlaybackPathFor(target.container, target.filePath),
      isLocalStorage: target.container.isLocalStorage,
      // A muted player is started below, once it has been silenced.
      autoPlay: !_muted,
      playbackSpeed: 1,
    );
    _activation = activation;
    try {
      await activation;
    } catch (_) {
      // Stopped for another playback meanwhile: that already took the player.
      if (!identical(_manager, manager)) return;
      PreviewPlaybackRegistry.instance.unregister(this);
      if (mounted) {
        setState(() {
          _manager = null;
          _starting = false;
        });
        manager.dispose();
      }
      return;
    }
    // Disposed while the player was being created: dispose() took care of it.
    // Stopped for another playback: _stopForOtherPlayback did.
    if (!mounted || !identical(_manager, manager)) return;
    final controller = manager.activeController;
    if (controller == null || controller.isDisposed) {
      setState(() => _starting = false);
      return;
    }
    controller.addListener(_onTick);
    setState(() {
      _controller = controller;
      _starting = false;
    });
    if (_muted) {
      // Silenced first, then started, so that not even a blip is heard.
      unawaited(controller.setVolume(0));
      unawaited(controller.playWhenReady());
    }
    _reportAudible();
  }

  /// The pop-out button: what is playing moves to [BackgroundPlaybackHost] and
  /// carries on there, so it survives the selection changing.
  void _popOut() {
    final manager = _manager;
    final controller = _controller;
    if (_handedOff || manager == null || controller == null) return;
    final handedOff = handOffPreviewPlayback(
      context: context,
      container: target.container,
      filePath: target.filePath,
      manager: manager,
      controller: controller,
      quality: target.quality,
      cacheMode: target.cacheMode,
      startingFolder: target.startingFolder,
      originTabId: target.tabId,
      floating: popsOutFloating,
      muted: _muted,
    );
    if (!handedOff) return;
    // The player belongs to the background host now, which steers it, and the
    // sound is reported through its session (which carries the tab).
    PreviewPlaybackRegistry.instance.unregister(this);
    controller.removeListener(_onTick);
    _clearAudible();
    setState(() {
      _handedOff = true;
      _manager = null;
      _controller = null;
    });
  }

  /// Registered with [PreviewPlaybackRegistry] while this pane holds the
  /// native player: something else is about to play, so the player is stopped
  /// and released, and the pane goes back to its idle state.
  Future<void> _stopForOtherPlayback() async {
    final manager = _manager;
    if (_handedOff || manager == null) return;
    final started = _controller != null;
    final pending = _activation;
    _controller?.removeListener(_onTick);
    _manager = null;
    _controller = null;
    _activation = null;
    _dragMs = null;
    _clearAudible();
    if (mounted) setState(() => _starting = false);
    // A manager must not be disposed under a player that is still being
    // created, so that is waited for first (as dispose() does).
    if (!started && pending != null) {
      await pending.then<void>((_) {}, onError: (_) {});
    }
    try {
      manager.pauseActive();
      await manager.invalidateActive();
    } finally {
      manager.dispose();
    }
  }

  Widget buildPlayButton() => Material(
    color: Colors.black54,
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: _start,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: _starting
            ? const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 32,
              ),
      ),
    ),
  );

  Widget buildPopOutButton(String tooltip) => Material(
    color: Colors.black54,
    shape: const CircleBorder(),
    child: IconButton(
      visualDensity: VisualDensity.compact,
      color: Colors.white,
      iconSize: 18,
      tooltip: tooltip,
      icon: const Icon(Icons.picture_in_picture_alt_rounded),
      onPressed: _popOut,
    ),
  );

  /// Play/pause, mute (with [canMute]), seek bar and (with [showTime]) the
  /// clock. The clock, then the seek bar, give way in a narrow pane.
  Widget buildTransport(NativeVideoController controller, {bool showTime = true}) {
    final value = controller.value;
    final durationMs = value.duration.inMilliseconds.toDouble();
    final positionMs = (_dragMs ?? value.position.inMilliseconds.toDouble())
        .clamp(0.0, durationMs > 0 ? durationMs : 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final showClock = showTime && width >= (canMute ? 250 : 210);
        final showSeekBar = width >= (canMute ? 130 : 90);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              visualDensity: VisualDensity.compact,
              color: Colors.white,
              iconSize: 22,
              icon: Icon(
                value.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
              ),
              onPressed: value.isInitialized
                  ? () => togglePlay(controller)
                  : null,
            ),
            if (canMute)
              IconButton(
                visualDensity: VisualDensity.compact,
                color: Colors.white,
                iconSize: 20,
                tooltip: _muted
                    ? context.l10n.unmuteTooltip
                    : context.l10n.muteTooltip,
                icon: Icon(
                  _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                ),
                onPressed: () => _toggleMute(controller),
              ),
            if (showSeekBar)
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6,
                    ),
                    overlayShape: SliderComponentShape.noOverlay,
                  ),
                  child: Slider(
                    min: 0,
                    max: durationMs > 0 ? durationMs : 1.0,
                    value: positionMs,
                    onChanged: durationMs > 0
                        ? (v) => setState(() => _dragMs = v)
                        : null,
                    onChangeEnd: (v) async {
                      setState(() => _dragMs = null);
                      await controller.seekTo(
                        Duration(milliseconds: v.round()),
                      );
                    },
                  ),
                ),
              ),
            if (showClock)
              Padding(
                padding: const EdgeInsets.only(right: 10, left: 4),
                child: Text(
                  '${formatClockDuration(Duration(milliseconds: positionMs.round()))} / ${formatClockDuration(value.duration)}',
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
          ],
        );
      },
    );
  }
}
