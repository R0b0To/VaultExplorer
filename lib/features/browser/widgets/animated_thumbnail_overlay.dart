import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter/rendering.dart' show RenderAbstractViewport, RenderBox;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/api/tile_animation_api.dart';
import 'package:vaultexplorer/core/api/tile_preview_api.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/filesystem/local_storage_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/services/playback_throttle_controller.dart';
import 'package:vaultexplorer/core/utils/image_dimensions.dart';
import 'package:vaultexplorer/core/widgets/thumbnail/thumbnail_concurrency.dart';
import 'package:vaultexplorer/data/models/animated_thumbnail_mode.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/features/settings/file_manager_toolbar_settings_controller.dart';

/// What a gallery tile animates.
enum AnimatedThumbnailKind { gif, video }

/// Largest GIF a tile will read whole to play. Bigger ones stay a still
/// frame: the file is read across the platform channel and held in memory
/// for as long as the tile animates (see [AnimatedThumbnailSlots.gifByteBudget]
/// for the limit on all playing GIFs together).
const int maxAnimatedGifBytes = 24 * 1024 * 1024;

/// GIFs up to this size stay in a small cache after their tile stops, so
/// scrolling back to one does not read it again.
const int _gifCacheEntryMaxBytes = 4 * 1024 * 1024;
const int _gifCacheBudgetBytes = 32 * 1024 * 1024;

/// A GIF that could not be read is tried again after [_retryBackoff], up to
/// this many times in all, before it is left as a still.
const int _readRetries = 3;
const Duration _retryBackoff = Duration(seconds: 4);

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

  static const int maxGifs = 24;

  /// Encoded GIF bytes held by all playing tiles together.
  static const int gifByteBudget = 96 * 1024 * 1024;
  static const int maxVideos = 1;

  static int _gifs = 0;
  static int _videos = 0;
  static int _gifBytes = 0;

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

  /// Reserves [bytes] of the GIF byte budget; false when it would not fit.
  static bool reserveGifBytes(int bytes) {
    if (_gifBytes + bytes > gifByteBudget) return false;
    _gifBytes += bytes;
    return true;
  }

  static void releaseGifBytes(int bytes) {
    _gifBytes = _gifBytes - bytes < 0 ? 0 : _gifBytes - bytes;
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
/// * GIF and animated WebP: played by the platform's own decoder into a
///   texture, scaled to the tile (see [TileAnimationApi]); the file is read
///   natively, so big files play. Where that is not available (before
///   Android 9, other platforms) a GIF's bytes are read (up to
///   [maxAnimatedGifBytes]) and played by Flutter's image codec instead.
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
    if (kind == AnimatedThumbnailKind.gif) {
      final lower = filePath.toLowerCase();
      // Animated WebP is only played by the native decoder.
      final playable =
          lower.endsWith('.gif') ||
          (lower.endsWith('.webp') && TileAnimationApi.isSupported);
      if (!playable) return child;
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
  /// Bytes of recently played small GIFs.
  static final _GifBytesCache _gifCache = _GifBytesCache();

  /// How many times reading each GIF has failed.
  static final Map<String, int> _readFailures = <String, int>{};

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

  ImageProvider? _gifImage;
  int _reservedGifBytes = 0;

  /// A GIF or WebP playing in the native decoder, and the token it was
  /// started with (known from the start, so a start in flight can be stopped).
  TilePreviewSession? _nativeGif;
  int? _nativeGifToken;
  TilePreviewSession? _preview;
  StreamSubscription<int>? _failureSubscription;

  String get _key =>
      '${widget.container.volId}:'
      '${widget.container.mountedAt.millisecondsSinceEpoch}:'
      '${widget.filePath}';

  bool get _isVideo => widget.kind == AnimatedThumbnailKind.video;

  /// Native animations (video previews, GIFs and WebPs) must not keep
  /// running while the app is in the background.
  bool get _isNative => _isVideo || TileAnimationApi.isSupported;

  @override
  void initState() {
    super.initState();
    if (_isNative) WidgetsBinding.instance.addObserver(this);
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
    if (_isNative) WidgetsBinding.instance.removeObserver(this);
    _enabled = false;
    _stop();
    _tickTimer?.cancel();
    AnimatedThumbnailSlots.forget(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // A native animation never plays while the app is not in front.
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
      if (_holdsSlot ||
          _gifImage != null ||
          _nativeGif != null ||
          _preview != null) {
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
    // Flutter's image cache would otherwise keep the codec (and with it the
    // whole encoded GIF) alive long after the tile stopped playing.
    final nativeToken = _nativeGifToken;
    _nativeGifToken = null;
    _nativeGif = null;
    if (nativeToken != null) unawaited(TileAnimationApi.stop(nativeToken));
    final image = _gifImage;
    _gifImage = null;
    if (image != null) unawaited(image.evict());
    if (_reservedGifBytes > 0) {
      AnimatedThumbnailSlots.releaseGifBytes(_reservedGifBytes);
      _reservedGifBytes = 0;
    }
  }

  bool _stale(int generation) =>
      !mounted || !_enabled || generation != _generation || !_holdsSlot;

  // ── GIF ───────────────────────────────────────────────────────────────────

  /// The tile's width in physical pixels: what animations are decoded at.
  int _targetWidthPx() {
    final object = context.findRenderObject();
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return object is RenderBox && object.hasSize
        ? (object.size.width * dpr).round().clamp(96, 512).toInt()
        : 320;
  }

  Future<void> _startGif(int generation) async {
    if (TileAnimationApi.isSupported) {
      final token = TileAnimationApi.newToken();
      _nativeGifToken = token;
      final result = await TileAnimationApi.start(
        token: token,
        volId: widget.container.volId,
        filePath: widget.filePath,
        isLocalStorage: widget.container.isLocalStorage,
        targetWidth: _targetWidthPx(),
      );
      // _stop() has already told the native side to end `token`.
      if (_stale(generation)) return;
      final session = result.session;
      if (session != null) {
        _failureSubscription = TileAnimationApi.failures.listen((failed) {
          if (_nativeGifToken != failed || !mounted) return;
          _unplayable.add(_key);
          _stop();
          setState(() {});
        });
        setState(() => _nativeGif = session);
        return;
      }
      _nativeGifToken = null;
      final failure = result.failure ?? TileAnimationFailure.undecodable;
      if (failure != TileAnimationFailure.unsupported) {
        _giveUpOnGif(_outcomeFor(failure));
        return;
      }
      // No native decoder on this device. Only GIFs can be played in Dart.
      if (!widget.filePath.toLowerCase().endsWith('.gif')) {
        _giveUpOnGif(_GifOutcome.undecodable);
        return;
      }
    }
    await _startGifInDart(generation);
  }

  _GifOutcome _outcomeFor(TileAnimationFailure failure) => switch (failure) {
    TileAnimationFailure.tooLarge => _GifOutcome.tooLarge,
    TileAnimationFailure.budget => _GifOutcome.noBudget,
    TileAnimationFailure.unreadable => _GifOutcome.unreadable,
    TileAnimationFailure.cancelled => _GifOutcome.cancelled,
    TileAnimationFailure.unsupported ||
    TileAnimationFailure.notAnimated ||
    TileAnimationFailure.undecodable => _GifOutcome.undecodable,
  };

  /// Plays the GIF with Flutter's own codec: its bytes are read into Dart
  /// memory first, hence the size limits.
  Future<void> _startGifInDart(int generation) async {
    final fileIo = ref.read(vaultFileIoApiProvider);
    final (bytes, outcome) = await _readGif(fileIo, generation);
    if (_stale(generation)) return;
    if (bytes == null) {
      _giveUpOnGif(outcome);
      return;
    }
    final width = _targetWidthPx();
    setState(() => _gifImage = ResizeImage(MemoryImage(bytes), width: width));
  }

  /// Reads the GIF's bytes, or says why it cannot be played. Reserves their
  /// size from the shared byte budget (released by [_stop]).
  Future<(Uint8List?, _GifOutcome)> _readGif(
    VaultFileIoApi fileIo,
    int generation,
  ) async {
    final cached = _gifCache.get(_key);
    if (cached != null) {
      if (!AnimatedThumbnailSlots.reserveGifBytes(cached.length)) {
        return (null, _GifOutcome.noBudget);
      }
      _reservedGifBytes = cached.length;
      return (cached, _GifOutcome.ok);
    }

    final limiter = ThumbnailConcurrency.imageLimiter;
    final turn = Completer<void>();
    try {
      await limiter.acquire(turn, priority: TaskPriority.adjacent);
    } catch (_) {
      return (null, _GifOutcome.unreadable);
    }
    try {
      // The tile may have scrolled away while waiting for its turn.
      if (_stale(generation)) return (null, _GifOutcome.cancelled);
      final size = await fileIo.getFileSize(widget.container, widget.filePath);
      if (size <= 0) return (null, _GifOutcome.unreadable);
      if (size > maxAnimatedGifBytes) return (null, _GifOutcome.tooLarge);
      if (_stale(generation)) return (null, _GifOutcome.cancelled);
      if (!AnimatedThumbnailSlots.reserveGifBytes(size)) {
        return (null, _GifOutcome.noBudget);
      }
      _reservedGifBytes = size;

      final raw = await fileIo.readFileChunk(
        widget.container,
        widget.filePath,
        0,
        size,
      );
      if (_stale(generation)) return (null, _GifOutcome.cancelled);
      if (raw == null || raw.length != size) {
        return (null, _GifOutcome.unreadable);
      }
      final dimensions = extractImageDimensionsFromBytes(raw);
      if (dimensions == null) return (null, _GifOutcome.undecodable);
      if (dimensions.$1 * dimensions.$2 > _maxAnimatedGifPixels) {
        return (null, _GifOutcome.tooManyPixels);
      }
      _gifCache.put(_key, raw);
      return (raw, _GifOutcome.ok);
    } catch (_) {
      return (null, _GifOutcome.unreadable);
    } finally {
      limiter.release(turn);
    }
  }

  /// This GIF stays a still: for good when the file itself is the problem,
  /// for a while when only this attempt was (unreadable, no budget left).
  void _giveUpOnGif(_GifOutcome outcome) {
    switch (outcome) {
      case _GifOutcome.tooLarge:
      case _GifOutcome.tooManyPixels:
      case _GifOutcome.undecodable:
        _unplayable.add(_key);
      case _GifOutcome.unreadable:
        final failures = (_readFailures[_key] ?? 0) + 1;
        _readFailures[_key] = failures;
        if (failures >= _readRetries) {
          _unplayable.add(_key);
        } else {
          _skipUntil = DateTime.now().add(_retryBackoff);
        }
      case _GifOutcome.noBudget:
        _skipUntil = DateTime.now().add(_retryBackoff);
      case _GifOutcome.cancelled:
      case _GifOutcome.ok:
        break;
    }
    if (kDebugMode) {
      debugPrint(
        'AnimatedThumbnail: ${widget.filePath} stays a still (${outcome.name})',
      );
    }
    _stop();
    if (mounted) setState(() {});
  }

  /// Flutter's codec could not decode the GIF: leave it as a still.
  void _onGifDecodeFailed(ImageProvider failed) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !identical(_gifImage, failed)) return;
      _unplayable.add(_key);
      if (kDebugMode) {
        debugPrint(
          'AnimatedThumbnail: ${widget.filePath} stays a still (undecodable)',
        );
      }
      _stop();
      setState(() {});
    });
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

  /// A native texture (video preview, GIF, WebP) fitted to cover the tile.
  Widget _textureLayer(TilePreviewSession session) {
    final size = session.size;
    final texture = Texture(textureId: session.textureId);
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

  Widget? _buildLayer(BuildContext context) {
    switch (widget.kind) {
      case AnimatedThumbnailKind.gif:
        final native = _nativeGif;
        if (native != null) return _textureLayer(native);
        final image = _gifImage;
        if (image == null) return null;
        return Image(
          image: image,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          filterQuality: FilterQuality.low,
          gaplessPlayback: true,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) {
            _onGifDecodeFailed(image);
            return const SizedBox.shrink();
          },
          frameBuilder: (context, child, frame, sync) => AnimatedOpacity(
            opacity: frame == null && !sync ? 0 : 1,
            duration: const Duration(milliseconds: 200),
            child: child,
          ),
        );
      case AnimatedThumbnailKind.video:
        final preview = _preview;
        if (preview == null) return null;
        return _textureLayer(preview);
    }
  }
}

/// Why a GIF could (or could not) be turned into bytes to play.
enum _GifOutcome {
  ok,

  /// Bigger than [maxAnimatedGifBytes]: a still, for good.
  tooLarge,

  /// More pixels per frame than a tile will decode: a still, for good.
  tooManyPixels,

  /// Not a GIF Flutter can decode: a still, for good.
  undecodable,

  /// A read failed or came back short: retried a few times.
  unreadable,

  /// The shared byte budget is full of other GIFs: retried later.
  noBudget,

  /// The tile moved on first; nothing to report.
  cancelled,
}

/// Small byte-budgeted cache of recently played GIFs (insertion order is
/// recency: a hit moves the entry to the end).
class _GifBytesCache {
  final Map<String, Uint8List> _entries = <String, Uint8List>{};
  int _bytes = 0;

  Uint8List? get(String key) {
    final entry = _entries.remove(key);
    if (entry != null) _entries[key] = entry;
    return entry;
  }

  void put(String key, Uint8List bytes) {
    if (bytes.length > _gifCacheEntryMaxBytes) return;
    final old = _entries.remove(key);
    if (old != null) _bytes -= old.length;
    _entries[key] = bytes;
    _bytes += bytes.length;
    while (_bytes > _gifCacheBudgetBytes && _entries.isNotEmpty) {
      final oldest = _entries.keys.first;
      _bytes -= _entries.remove(oldest)!.length;
    }
  }
}
