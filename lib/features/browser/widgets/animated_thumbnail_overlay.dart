import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/rendering.dart' show RenderAbstractViewport, RenderBox;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/services/playback_throttle_controller.dart';
import 'package:vaultexplorer/core/utils/image_dimensions.dart';
import 'package:vaultexplorer/core/utils/lru_cache.dart';
import 'package:vaultexplorer/core/widgets/thumbnail/thumbnail_concurrency.dart';
import 'package:vaultexplorer/data/models/animated_thumbnail_mode.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/thumbnail_quality.dart';
import 'package:vaultexplorer/features/settings/file_manager_toolbar_settings_controller.dart';

/// What a gallery tile animates.
enum AnimatedThumbnailKind { gif, video }

/// Largest GIF a tile will read whole to play. Bigger ones stay a still
/// frame: the file is read across the platform channel and held in memory
/// for as long as the tile animates.
const int maxAnimatedGifBytes = 4 * 1024 * 1024;

/// Most pixels (per frame) a GIF may have to be played in a tile.
const int _maxAnimatedGifPixels = 16 * 1000 * 1000;

/// Where in the clip a video's preview frames are taken, as a fraction of
/// its length. The native extractor clamps this to 5%-90%.
const List<double> _videoPreviewPositions = [0.10, 0.30, 0.50, 0.70, 0.90];

const Duration _videoFrameInterval = Duration(milliseconds: 700);

/// How many frames a video must have before its preview starts; the rest
/// join the loop as they arrive.
const int _videoFramesToStart = 2;

/// A tile that has been on screen this long (and not scrolling) may start
/// animating, so a fling past hundreds of tiles starts nothing.
const Duration _settleDelay = Duration(milliseconds: 600);
const Duration _recheckEvery = Duration(milliseconds: 800);

/// After this many full loops a video lets another waiting tile have its
/// slot (there is only ever one video preview at a time).
const int _videoLoopsBeforeRotating = 2;
const Duration _videoRotationCooldown = Duration(seconds: 10);

/// The process-wide pool of tiles allowed to animate at once.
///
/// Every animating tile holds decoded frames and, for a video, a native
/// extraction at a time, so the pool keeps a screen full of GIFs from
/// turning into a screen full of decoders, and keeps video previews (which
/// compete with the thumbnail extractor and ExoPlayer for hardware decoders)
/// to a single tile.
class AnimatedThumbnailSlots {
  AnimatedThumbnailSlots._();

  static const int maxGifs = 12;
  static const int maxVideos = 1;

  static int _gifs = 0;
  static int _videos = 0;

  /// Tiles that wanted a slot and were turned away; a video that has played
  /// for a while gives its slot up when this is not empty.
  static final Set<Object> _waiting = <Object>{};

  static bool get hasWaiting => _waiting.isNotEmpty;

  static bool tryAcquire(AnimatedThumbnailKind kind, Object owner) {
    final ok = switch (kind) {
      AnimatedThumbnailKind.gif => _gifs < maxGifs,
      AnimatedThumbnailKind.video => _videos < maxVideos,
    };
    if (!ok) {
      _waiting.add(owner);
      return false;
    }
    _waiting.remove(owner);
    switch (kind) {
      case AnimatedThumbnailKind.gif:
        _gifs++;
      case AnimatedThumbnailKind.video:
        _videos++;
    }
    return true;
  }

  static void release(AnimatedThumbnailKind kind) {
    switch (kind) {
      case AnimatedThumbnailKind.gif:
        if (_gifs > 0) _gifs--;
      case AnimatedThumbnailKind.video:
        if (_videos > 0) _videos--;
    }
  }

  static void forget(Object owner) => _waiting.remove(owner);
}

/// Plays a gallery tile's file on top of its still thumbnail.
///
/// The still [child] is always built and stays underneath, so a tile that is
/// not (yet) animating, was refused a slot, or whose file cannot be played
/// looks exactly as it did before. With the setting off this widget is its
/// child and nothing else.
///
/// * GIF: the file's own bytes are read (up to [maxAnimatedGifBytes]) and
///   handed to `Image.memory`, which plays it, decoded at tile size.
/// * Video: a handful of frames across the clip are extracted at thumbnail
///   size and cycled with a cross-fade -- a muted preview in the spirit of
///   Google Photos, without opening a player per tile.
///
/// A tile only starts once it has been on screen and still for a moment,
/// holds a slot in [AnimatedThumbnailSlots] while it plays, and lets go of
/// it when it scrolls away or is disposed.
class AnimatedThumbnailOverlay extends ConsumerStatefulWidget {
  final MountedContainer container;
  final String filePath;
  final AnimatedThumbnailKind kind;
  final ThumbnailQuality quality;
  final Widget child;

  const AnimatedThumbnailOverlay._({
    super.key,
    required this.container,
    required this.filePath,
    required this.kind,
    required this.quality,
    required this.child,
  });

  /// Wraps [child] (a tile's still thumbnail) for [filePath], or returns it
  /// untouched when the file is not something that animates or lives inside
  /// an archive (those are extracted on demand and never played here).
  static Widget wrap({
    required MountedContainer container,
    required String filePath,
    required AnimatedThumbnailKind kind,
    required ThumbnailQuality quality,
    required Widget child,
    bool insideArchive = false,
  }) {
    if (insideArchive) return child;
    if (kind == AnimatedThumbnailKind.gif &&
        !filePath.toLowerCase().endsWith('.gif')) {
      return child;
    }
    return AnimatedThumbnailOverlay._(
      key: ValueKey('anim:${container.volId}:$filePath'),
      container: container,
      filePath: filePath,
      kind: kind,
      quality: quality,
      child: child,
    );
  }

  @override
  ConsumerState<AnimatedThumbnailOverlay> createState() =>
      _AnimatedThumbnailOverlayState();
}

class _AnimatedThumbnailOverlayState
    extends ConsumerState<AnimatedThumbnailOverlay> {
  /// Bytes of recently played GIFs, so scrolling back to one does not read
  /// it again.
  static final LruCache<String, Uint8List> _gifBytes =
      LruCache<String, Uint8List>(24);

  /// Preview frames of recently played videos.
  static final LruCache<String, List<Uint8List>> _videoFrames =
      LruCache<String, List<Uint8List>>(24);

  /// Files known not to play (too large, undecodable, no frames), so a tile
  /// does not retry them every time it scrolls back in.
  static final Set<String> _unplayable = <String>{};

  bool _enabled = false;
  Timer? _tickTimer;
  Timer? _cycleTimer;
  bool _holdsSlot = false;
  int _generation = 0;
  DateTime _skipUntil = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime? _onScreenSince;

  Uint8List? _gif;
  List<Uint8List> _frames = const [];
  int _frame = 0;
  int _loops = 0;

  String get _key =>
      '${widget.container.volId}:'
      '${widget.container.mountedAt.millisecondsSinceEpoch}:'
      '${widget.filePath}';

  @override
  void didUpdateWidget(AnimatedThumbnailOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filePath != widget.filePath ||
        oldWidget.container.volId != widget.container.volId ||
        oldWidget.container.mountedAt != widget.container.mountedAt) {
      _stop();
      if (_enabled) _scheduleTick();
    }
  }

  @override
  void dispose() {
    _enabled = false;
    _stop();
    _tickTimer?.cancel();
    AnimatedThumbnailSlots.forget(this);
    super.dispose();
  }

  // ── lifecycle of one animation ────────────────────────────────────────────

  void _syncEnabled(bool enabled) {
    if (enabled == _enabled) return;
    _enabled = enabled;
    if (enabled) {
      _scheduleTick();
    } else {
      _tickTimer?.cancel();
      _tickTimer = null;
      AnimatedThumbnailSlots.forget(this);
      if (_holdsSlot || _gif != null || _frames.isNotEmpty) {
        _stop();
        if (mounted) setState(() {});
      }
    }
  }

  void _scheduleTick([Duration after = _recheckEvery]) {
    _tickTimer?.cancel();
    _tickTimer = Timer(after, _tick);
  }

  void _tick() {
    _tickTimer = null;
    if (!mounted || !_enabled) return;

    final state = _viewState();
    if (!state.onScreen) {
      _onScreenSince = null;
      if (!_holdsSlot) AnimatedThumbnailSlots.forget(this);
    }
    if (state.onScreen) _onScreenSince ??= DateTime.now();

    if (_holdsSlot) {
      if (!state.onScreen) {
        _stop();
        if (mounted) setState(() {});
      } else if (widget.kind == AnimatedThumbnailKind.video &&
          _loops >= _videoLoopsBeforeRotating &&
          AnimatedThumbnailSlots.hasWaiting) {
        _skipUntil = DateTime.now().add(_videoRotationCooldown);
        _stop();
        if (mounted) setState(() {});
      }
    } else if (state.onScreen &&
        !state.scrolling &&
        _onScreenSince != null &&
        DateTime.now().difference(_onScreenSince!) >= _settleDelay &&
        DateTime.now().isAfter(_skipUntil) &&
        !_unplayable.contains(_key) &&
        !(widget.kind == AnimatedThumbnailKind.video &&
            PlaybackThrottleController.isPlaybackActive.value) &&
        AnimatedThumbnailSlots.tryAcquire(widget.kind, this)) {
      _holdsSlot = true;
      final generation = ++_generation;
      if (widget.kind == AnimatedThumbnailKind.gif) {
        unawaited(_startGif(generation));
      } else {
        unawaited(_startVideo(generation));
      }
    }
    _scheduleTick();
  }

  /// Whether this tile is on screen (no margin: only what the person can
  /// see animates) and whether its scrollable is moving.
  ({bool onScreen, bool scrolling}) _viewState() {
    const hidden = (onScreen: false, scrolling: false);
    try {
      final object = context.findRenderObject();
      if (object is! RenderBox || !object.attached || !object.hasSize) {
        return hidden;
      }
      if (!TickerMode.valuesOf(context).enabled) return hidden;
      final viewport = RenderAbstractViewport.maybeOf(object);
      final scrollable = Scrollable.maybeOf(context);
      if (viewport == null || scrollable == null) {
        // Not inside a scrollable (e.g. a folder preview): always visible.
        return (onScreen: true, scrolling: false);
      }
      final position = scrollable.position;
      if (!position.hasPixels || !position.hasViewportDimension) {
        return hidden;
      }
      final vertical =
          scrollable.axisDirection == AxisDirection.down ||
          scrollable.axisDirection == AxisDirection.up;
      final extent = vertical ? object.size.height : object.size.width;
      final start = viewport.getOffsetToReveal(object, 0.0).offset;
      final end = start + extent;
      final from = position.pixels;
      final to = position.pixels + position.viewportDimension;
      return (
        onScreen: end > from && start < to,
        scrolling: position.isScrollingNotifier.value,
      );
    } catch (_) {
      return hidden;
    }
  }

  /// Ends the current animation (if any) and gives its slot back.
  void _stop() {
    _generation++;
    _cycleTimer?.cancel();
    _cycleTimer = null;
    if (_holdsSlot) {
      AnimatedThumbnailSlots.release(widget.kind);
      _holdsSlot = false;
    }
    _gif = null;
    _frames = const [];
    _frame = 0;
    _loops = 0;
  }

  bool _stale(int generation) =>
      !mounted || !_enabled || generation != _generation || !_holdsSlot;

  // ── GIF ───────────────────────────────────────────────────────────────────

  Future<void> _startGif(int generation) async {
    final fileIo = ref.read(vaultFileIoApiProvider);
    final bytes = await _readGif(fileIo);
    if (_stale(generation)) return;
    if (bytes == null) {
      _unplayable.add(_key);
      _stop();
      return;
    }
    setState(() => _gif = bytes);
  }

  Future<Uint8List?> _readGif(VaultFileIoApi fileIo) async {
    final cached = _gifBytes[_key];
    if (cached != null) return cached;

    final limiter = ThumbnailConcurrency.imageLimiter;
    final turn = Completer<void>();
    try {
      await limiter.acquire(turn, priority: TaskPriority.adjacent);
    } catch (_) {
      return null;
    }
    try {
      final size = await fileIo.getFileSize(widget.container, widget.filePath);
      if (size <= 0 || size > maxAnimatedGifBytes) return null;
      final raw = await fileIo.readFileChunk(
        widget.container,
        widget.filePath,
        0,
        size,
      );
      if (raw == null || raw.isEmpty) return null;
      final dimensions = extractImageDimensionsFromBytes(raw);
      if (dimensions == null ||
          dimensions.$1 * dimensions.$2 > _maxAnimatedGifPixels) {
        return null;
      }
      _gifBytes[_key] = raw;
      return raw;
    } catch (_) {
      return null;
    } finally {
      limiter.release(turn);
    }
  }

  // ── video ─────────────────────────────────────────────────────────────────

  Future<void> _startVideo(int generation) async {
    final cached = _videoFrames[_key];
    if (cached != null && cached.length >= _videoFramesToStart) {
      _beginCycling(generation, cached);
      return;
    }

    final fileIo = ref.read(vaultFileIoApiProvider);
    final frames = <Uint8List>[];
    final limiter = ThumbnailConcurrency.videoLimiter;
    for (final position in _videoPreviewPositions) {
      if (_stale(generation) ||
          PlaybackThrottleController.isPlaybackActive.value) {
        break;
      }
      final turn = Completer<void>();
      try {
        await limiter.acquire(turn, priority: TaskPriority.adjacent);
      } catch (_) {
        break;
      }
      Uint8List? frame;
      try {
        frame = await fileIo.getVideoThumbnail(
          widget.container,
          widget.filePath,
          quality: widget.quality.jpegQuality,
          targetSize: widget.quality.scaledSize(180),
          strategy: 'frameAtPercentage',
          framePosition: position,
        );
      } catch (_) {
        frame = null;
      } finally {
        limiter.release(turn);
      }
      if (_stale(generation)) return;
      if (frame != null && frame.isNotEmpty) {
        frames.add(frame);
        if (frames.length == _videoFramesToStart) {
          _beginCycling(generation, frames);
        } else if (frames.length > _videoFramesToStart) {
          // The loop is already running on the same list.
        }
      }
    }
    if (_stale(generation)) return;
    if (frames.length < _videoFramesToStart) {
      _unplayable.add(_key);
      _stop();
      if (mounted) setState(() {});
      return;
    }
    _videoFrames[_key] = List<Uint8List>.unmodifiable(frames);
  }

  void _beginCycling(int generation, List<Uint8List> frames) {
    if (_stale(generation)) return;
    setState(() {
      _frames = frames;
      _frame = 0;
      _loops = 0;
    });
    _cycleTimer?.cancel();
    _cycleTimer = Timer.periodic(_videoFrameInterval, (_) {
      if (_stale(generation) || _frames.length < 2) return;
      setState(() {
        _frame = (_frame + 1) % _frames.length;
        if (_frame == 0) _loops++;
      });
    });
  }

  // ── build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(
      fileManagerToolbarSettingsProvider(
        null,
      ).select((s) => s.config.animatedThumbnails),
    );
    final enabled = widget.kind == AnimatedThumbnailKind.gif
        ? mode.animatesGifs
        : mode.animatesVideos;
    if (enabled != _enabled) {
      // Start/stop timers after this frame, not during build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncEnabled(enabled);
      });
    }

    final layer = _enabled ? _buildLayer(context) : null;
    if (layer == null) return widget.child;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        IgnorePointer(child: RepaintBoundary(child: layer)),
      ],
    );
  }

  Widget? _buildLayer(BuildContext context) {
    switch (widget.kind) {
      case AnimatedThumbnailKind.gif:
        final bytes = _gif;
        if (bytes == null) return null;
        return LayoutBuilder(
          builder: (context, constraints) {
            final dpr = MediaQuery.devicePixelRatioOf(context);
            final width = constraints.maxWidth.isFinite
                ? (constraints.maxWidth * dpr).round().clamp(96, 480).toInt()
                : null;
            return Image.memory(
              bytes,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              cacheWidth: width,
              filterQuality: FilterQuality.low,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
              frameBuilder: (context, child, frame, sync) => AnimatedOpacity(
                opacity: frame == null && !sync ? 0 : 1,
                duration: const Duration(milliseconds: 200),
                child: child,
              ),
            );
          },
        );
      case AnimatedThumbnailKind.video:
        if (_frames.isEmpty) return null;
        final index = _frame % _frames.length;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Image.memory(
            _frames[index],
            key: ValueKey<int>(index),
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            filterQuality: FilterQuality.low,
            gaplessPlayback: true,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        );
    }
  }
}
