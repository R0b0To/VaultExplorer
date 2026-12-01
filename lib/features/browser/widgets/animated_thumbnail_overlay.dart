import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/rendering.dart' show RenderAbstractViewport, RenderBox;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/api/tile_preview_api.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/services/playback_throttle_controller.dart';
import 'package:vaultexplorer/core/utils/image_dimensions.dart';
import 'package:vaultexplorer/core/utils/lru_cache.dart';
import 'package:vaultexplorer/core/widgets/thumbnail/thumbnail_concurrency.dart';
import 'package:vaultexplorer/data/models/animated_thumbnail_mode.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/features/settings/file_manager_toolbar_settings_controller.dart';

/// What a gallery tile animates.
enum AnimatedThumbnailKind { gif, video }

/// Largest GIF a tile will read whole to play. Bigger ones stay a still
/// frame: the file is read across the platform channel and held in memory
/// for as long as the tile animates.
const int maxAnimatedGifBytes = 4 * 1024 * 1024;

/// Most pixels (per frame) a GIF may have to be played in a tile.
const int _maxAnimatedGifPixels = 16 * 1000 * 1000;

/// How much of the start of a video its preview loops.
const Duration _videoPreviewLength = Duration(seconds: 10);

/// A tile that has been on screen this long (and not scrolling) may start
/// animating, so a fling past hundreds of tiles starts nothing.
const Duration _settleDelay = Duration(milliseconds: 600);
const Duration _recheckEvery = Duration(milliseconds: 800);

/// When other video tiles are waiting for the single preview slot, the
/// playing one hands it over after this long and sits out [_rotationCooldown].
/// With only one video on screen it simply keeps looping.
const Duration _videoRotateAfter = Duration(seconds: 12);
const Duration _rotationCooldown = Duration(seconds: 10);

/// The process-wide pool of tiles allowed to animate at once.
///
/// Every animating tile holds decoded frames or a hardware decoder, so the
/// pool keeps a screen full of GIFs from turning into a screen full of
/// decoders, and keeps video previews to a single tile -- the one nearest
/// the middle of the screen -- like Google Photos.
class AnimatedThumbnailSlots {
  AnimatedThumbnailSlots._();

  static const int maxGifs = 12;
  static const int maxVideos = 1;

  static int _gifs = 0;
  static int _videos = 0;

  /// Tiles that wanted a slot and were turned away; a video that has played
  /// for a while gives its slot up when this is not empty.
  static final Set<Object> _waiting = <Object>{};

  /// Video tiles that currently qualify to play, with how far each is from
  /// the middle of the viewport. Only the nearest may take the slot.
  static final Map<Object, double> _videoCandidates = <Object, double>{};

  static bool get hasWaiting => _waiting.isNotEmpty;

  /// Asks for a slot. [distance] (video only) is how far the tile's centre
  /// is from the viewport's centre: the nearest candidate wins the slot, and
  /// a video tile's first ask only registers it (call again on the next
  /// round).
  static bool tryAcquire(
    AnimatedThumbnailKind kind,
    Object owner, {
    double distance = 0,
  }) {
    if (kind == AnimatedThumbnailKind.video) {
      // A tile first has to be seen once and wait a round, so that the tiles
      // that appeared with it can bid too: otherwise whichever one's timer
      // fires first would win over a tile nearer the middle.
      final seenBefore = _videoCandidates.containsKey(owner);
      _videoCandidates[owner] = distance;
      if (!seenBefore) {
        _waiting.add(owner);
        return false;
      }
      Object? best;
      var bestDistance = double.infinity;
      _videoCandidates.forEach((candidate, d) {
        if (d < bestDistance) {
          bestDistance = d;
          best = candidate;
        }
      });
      if (!identical(best, owner)) {
        _waiting.add(owner);
        return false;
      }
    }
    final hasRoom = switch (kind) {
      AnimatedThumbnailKind.gif => _gifs < maxGifs,
      AnimatedThumbnailKind.video => _videos < maxVideos,
    };
    if (!hasRoom) {
      _waiting.add(owner);
      return false;
    }
    _waiting.remove(owner);
    _videoCandidates.remove(owner);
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

  /// [owner] no longer wants (or no longer qualifies for) a slot.
  static void forget(Object owner) {
    _waiting.remove(owner);
    _videoCandidates.remove(owner);
  }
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
/// * Video: the start of the video plays muted on a loop, in a native
///   player of its own (see [TilePreviewApi]). Only one video plays at a
///   time: the one nearest the middle of the screen, handing over to the
///   next after a while when several are visible.
///
/// A tile only starts once it has been on screen and still for a moment,
/// holds a slot in [AnimatedThumbnailSlots] while it plays, and lets go of
/// it when it scrolls away, is covered by another screen, the app leaves
/// the foreground, or it is disposed.
class AnimatedThumbnailOverlay extends ConsumerStatefulWidget {
  final MountedContainer container;
  final String filePath;
  final AnimatedThumbnailKind kind;
  final Widget child;

  const AnimatedThumbnailOverlay._({
    super.key,
    required this.container,
    required this.filePath,
    required this.kind,
    required this.child,
  });

  /// Wraps [child] (a tile's still thumbnail) for [filePath], or returns it
  /// untouched when the file is not something that animates or lives inside
  /// an archive (those are extracted on demand and never played here).
  static Widget wrap({
    required MountedContainer container,
    required String filePath,
    required AnimatedThumbnailKind kind,
    required Widget child,
    bool insideArchive = false,
  }) {
    if (insideArchive) return child;
    if (kind == AnimatedThumbnailKind.gif &&
        !filePath.toLowerCase().endsWith('.gif')) {
      return child;
    }
    if (kind == AnimatedThumbnailKind.video && !TilePreviewApi.isSupported) {
      return child;
    }
    return AnimatedThumbnailOverlay._(
      key: ValueKey('anim:${container.volId}:$filePath'),
      container: container,
      filePath: filePath,
      kind: kind,
      child: child,
    );
  }

  @override
  ConsumerState<AnimatedThumbnailOverlay> createState() =>
      _AnimatedThumbnailOverlayState();
}

typedef _ViewState = ({bool onScreen, bool scrolling, double distance});

class _AnimatedThumbnailOverlayState
    extends ConsumerState<AnimatedThumbnailOverlay>
    with WidgetsBindingObserver {
  /// Bytes of recently played GIFs, so scrolling back to one does not read
  /// it again.
  static final LruCache<String, Uint8List> _gifBytes =
      LruCache<String, Uint8List>(24);

  /// Files known not to play (too large, undecodable, no decoder), so a tile
  /// does not retry them every time it scrolls back in.
  static final Set<String> _unplayable = <String>{};

  bool _enabled = false;
  Timer? _tickTimer;
  bool _holdsSlot = false;
  int _generation = 0;
  DateTime _skipUntil = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime? _onScreenSince;
  DateTime? _playingSince;

  Uint8List? _gif;
  TilePreviewSession? _preview;
  StreamSubscription<int>? _failureSubscription;

  String get _key =>
      '${widget.container.volId}:'
      '${widget.container.mountedAt.millisecondsSinceEpoch}:'
      '${widget.filePath}';

  bool get _isVideo => widget.kind == AnimatedThumbnailKind.video;

  @override
  void initState() {
    super.initState();
    if (_isVideo) WidgetsBinding.instance.addObserver(this);
  }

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
    if (_isVideo) WidgetsBinding.instance.removeObserver(this);
    _enabled = false;
    _stop();
    _tickTimer?.cancel();
    AnimatedThumbnailSlots.forget(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // A video preview never plays while the app is not in front.
    if (state != AppLifecycleState.resumed && _holdsSlot) {
      _stop();
      if (mounted) setState(() {});
    }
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
      if (_holdsSlot || _gif != null || _preview != null) {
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
    final now = DateTime.now();
    if (!state.onScreen) {
      _onScreenSince = null;
    } else {
      _onScreenSince ??= now;
    }

    final playbackBusy =
        _isVideo && PlaybackThrottleController.isPlaybackActive.value;

    if (_holdsSlot) {
      final rotate =
          _isVideo &&
          _playingSince != null &&
          now.difference(_playingSince!) >= _videoRotateAfter &&
          AnimatedThumbnailSlots.hasWaiting;
      if (!state.onScreen || playbackBusy) {
        _stop();
        if (mounted) setState(() {});
      } else if (rotate) {
        _skipUntil = now.add(_rotationCooldown);
        _stop();
        if (mounted) setState(() {});
      }
    } else {
      final eligible =
          state.onScreen &&
          !state.scrolling &&
          _onScreenSince != null &&
          now.difference(_onScreenSince!) >= _settleDelay &&
          now.isAfter(_skipUntil) &&
          !playbackBusy &&
          !_unplayable.contains(_key);
      if (!eligible) {
        AnimatedThumbnailSlots.forget(this);
      } else if (AnimatedThumbnailSlots.tryAcquire(
        widget.kind,
        this,
        distance: state.distance,
      )) {
        _holdsSlot = true;
        final generation = ++_generation;
        if (_isVideo) {
          unawaited(_startVideo(generation));
        } else {
          unawaited(_startGif(generation));
        }
      }
    }
    _scheduleTick();
  }

  /// Whether this tile is on screen (no margin: only what the person can
  /// see animates), whether its scrollable is moving, and how far the tile's
  /// centre is from the viewport's centre.
  _ViewState _viewState() {
    const hidden = (onScreen: false, scrolling: false, distance: 0.0);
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
        return (onScreen: true, scrolling: false, distance: 0.0);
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
      final tileCentre = start + extent / 2;
      final viewportCentre = from + position.viewportDimension / 2;
      return (
        onScreen: end > from && start < to,
        scrolling: position.isScrollingNotifier.value,
        distance: (tileCentre - viewportCentre).abs(),
      );
    } catch (_) {
      return hidden;
    }
  }

  /// Ends the current animation (if any) and gives its slot back.
  void _stop() {
    _generation++;
    final preview = _preview;
    if (_holdsSlot) {
      AnimatedThumbnailSlots.release(widget.kind);
      // A start still in flight has no token yet: -1 ends whatever is
      // starting or playing, and any later start is sent after this stop.
      if (_isVideo) unawaited(TilePreviewApi.stop(preview?.token ?? -1));
      _holdsSlot = false;
    }
    _failureSubscription?.cancel();
    _failureSubscription = null;
    _preview = null;
    _playingSince = null;
    _gif = null;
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
    final session = await TilePreviewApi.start(
      volId: widget.container.volId,
      filePath: widget.filePath,
      isLocalStorage: widget.container.isLocalStorage,
      maxDuration: _videoPreviewLength,
    );
    if (_stale(generation)) {
      // Let go of a preview that finished starting after this tile moved on.
      if (session != null) unawaited(TilePreviewApi.stop(session.token));
      return;
    }
    if (session == null) {
      _unplayable.add(_key);
      _stop();
      if (mounted) setState(() {});
      return;
    }
    _failureSubscription = TilePreviewApi.failures.listen((token) {
      if (_preview?.token != token || !mounted) return;
      _unplayable.add(_key);
      _stop();
      setState(() {});
    });
    setState(() {
      _preview = session;
      _playingSince = DateTime.now();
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
    final enabled = _isVideo ? mode.animatesVideos : mode.animatesGifs;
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
        final preview = _preview;
        if (preview == null) return null;
        final size = preview.size;
        final texture = Texture(textureId: preview.textureId);
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 250),
          builder: (context, opacity, child) =>
              Opacity(opacity: opacity, child: child),
          child: size.width > 0 && size.height > 0
              ? FittedBox(
                  fit: BoxFit.cover,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: size.width,
                    height: size.height,
                    child: texture,
                  ),
                )
              : SizedBox.expand(child: texture),
        );
    }
  }
}
