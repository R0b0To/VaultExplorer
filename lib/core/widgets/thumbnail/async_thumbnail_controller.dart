import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/services/playback_throttle_controller.dart';
import 'package:vaultexplorer/core/services/thumbnail_refresh_signal.dart';
import 'package:vaultexplorer/core/services/thumbnail_retry_signal.dart';
import 'package:vaultexplorer/core/utils/lru_cache.dart';
import 'package:vaultexplorer/core/utils/perf_trace.dart';
import 'package:vaultexplorer/core/utils/image_preview_exception.dart';
import 'package:vaultexplorer/core/utils/retry.dart';
import 'package:vaultexplorer/core/widgets/thumbnail/thumbnail_concurrency.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/models/thumbnail_quality.dart';

part 'async_thumbnail_controller.g.dart';

typedef ThumbnailFetchFn = Future<Uint8List> Function(MountedContainer, String);
typedef ThumbnailSyncLookup = Uint8List? Function();
typedef ThumbnailCacheLookup = Future<Uint8List?> Function();
class AsyncThumbnailState {
  final Uint8List? bytes;
  final bool isLoading;
  final bool hasError;

  const AsyncThumbnailState({this.bytes, this.isLoading = true, this.hasError = false});

  AsyncThumbnailState _copy({Uint8List? bytes, bool? isLoading, bool? hasError}) {
    return AsyncThumbnailState(
      bytes: bytes ?? this.bytes,
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
    );
  }
}

/// Family-scoped replacement for `_AsyncThumbnailState`'s manual
/// load/cancel/retry/debounce logic. Family key is (volId, mountedAt,
/// filePath, quality) -- identity-only, deliberately excluding [fetchFn]/
/// [syncLookup]/[cache]/[limiter], which can't be family arguments (fresh
/// closure identity on every parent rebuild would make Riverpod treat
/// every rebuild as a new family instance). Those are instead handed to
/// [ensureLoaded] imperatively by the widget's `initState`/
/// `didUpdateWidget` -- guarded by [_started] so only the first call per
/// provider instance actually does anything, mirroring the old
/// `initState`-runs-once contract this replaces.
///
/// Every call site keys the widget itself by content
/// (`ValueKey('img:$filePath')` etc., never by list position), so a
/// filePath change in practice always means Flutter tears down the old
/// Element and mounts a fresh one -- a new family instance, not this same
/// instance being redirected. The old `_loadingPath`/`targetPath`
/// staleness comparisons this replaces are therefore collapsed to a
/// single [ref.mounted] check throughout: there is no "this instance now
/// wants a different path" case to distinguish anymore, since a
/// different path is a different family instance entirely.
@riverpod
class AsyncThumbnailLoader extends _$AsyncThumbnailLoader {
  MountedContainer? _container;
  ThumbnailFetchFn? _fetchFn;
  ThumbnailSyncLookup? _syncLookup;
  ThumbnailCacheLookup? _cacheLookup;
  LruCache<String, Future<Uint8List>>? _cache;  PriorityTaskQueue? _limiter;
  Duration _debounce = const Duration(milliseconds: 30);
  TaskPriority _priority = TaskPriority.visible;
  TaskPriority Function()? _priorityResolver;
  bool _started = false;
  Completer<void>? _limiterCompleter;
  final Map<Timer, Completer<Uint8List>> _watchdogs = {};

  /// Guards the cancellation-retry path in [_load] against looping
  /// forever. A dequeued/cancelled request is worth retrying (see there),
  /// but nothing previously capped how many times: a tile whose fetch
  /// kept coming back cancelled re-entered [_load] every 150ms
  /// indefinitely, and since each pass leaves [state] in its loading form,
  /// the user just sees a spinner that never resolves to either an image
  /// or the file-type fallback. Past this many attempts the error state
  /// wins, which at least shows the correct fallback icon and lets a
  /// later rebuild (scroll away and back, pull-to-refresh) start clean.
  static const _maxCancellationRetries = 20;
  int _cancellationRetries = 0;
  int _loadGeneration = 0;

  /// Hard ceiling on how long a single tile will sit on its spinner.
  ///
  /// Neither half of a thumbnail fetch is cancellable once it's running:
  /// a `MethodChannel` call can't be interrupted, and the queue slot it's
  /// waiting for is only freed by whoever holds it. So if either one
  /// never comes back, [state] stays in its loading form forever and the
  /// tile spins for as long as the screen is alive -- there is no failure
  /// for the widget to fall back from, only the absence of a result.
  ///
  /// Timing out here is deliberately a display decision, not a
  /// cancellation: the underlying fetch is left running, and if it does
  /// eventually finish it still populates the cache for next time. All
  /// that changes is that this tile stops pretending something is about
  /// to happen and shows its plain file-type icon instead. Generous
  /// enough to cover a long queue on a slow device -- the queue admits
  /// two at a time, so a folder full of large files legitimately makes
  /// the last tile wait a while -- and [ThumbnailRetrySignal] gives a
  /// timed-out tile another go the next time the app is foregrounded.
  static const _watchdogTimeout = Duration(seconds: 45);

  @override
  AsyncThumbnailState build(int volId, DateTime mountedAt, String filePath, ThumbnailQuality quality) {
    PlaybackThrottleController.isPlaybackActive.addListener(_onPlaybackActiveChanged);
    ThumbnailRetrySignal.generation.addListener(_onRetrySignal);
    ThumbnailRefreshSignal.invalidation.addListener(_onRefreshSignal);
    ref.onDispose(() {
      PlaybackThrottleController.isPlaybackActive.removeListener(_onPlaybackActiveChanged);
      ThumbnailRetrySignal.generation.removeListener(_onRetrySignal);
      ThumbnailRefreshSignal.invalidation.removeListener(_onRefreshSignal);
      _cancel();
    });
    return const AsyncThumbnailState();
  }

  void ensureLoaded({
    required MountedContainer container,
    required ThumbnailFetchFn fetchFn,
    required LruCache<String, Future<Uint8List>> cache,
    required PriorityTaskQueue limiter,
    ThumbnailSyncLookup? syncLookup,
    ThumbnailCacheLookup? cacheLookup,
    Duration debounce = const Duration(milliseconds: 30),
    TaskPriority priority = TaskPriority.visible,
    TaskPriority Function()? priorityResolver,
  }) {
    if (_started) return;
    _started = true;
    _priorityResolver = priorityResolver;
    _container = container;
    _fetchFn = fetchFn;
    _syncLookup = syncLookup;
    _cacheLookup = cacheLookup;
    _cache = cache;    _limiter = limiter;
    _debounce = debounce;
    _priority = priority;

    // This is called from `initState`/`didUpdateWidget`, which run while
    // the widget tree is still building -- writing `state` synchronously
    // from here (either branch below) trips Riverpod's
    // "modifying a provider during a widget life-cycle" assertion.
    // Deferring to a microtask (Riverpod's own suggested fix) lets the
    // current build finish first; `_load()`'s own first line does the
    // same kind of synchronous write, so it needs to start inside this
    // deferred callback too, not just be scheduled from it.
    scheduleMicrotask(() {
      if (!ref.mounted) return;
      final syncBytes = syncLookup?.call();
      if (syncBytes != null) {
        PerfTrace.count('thumb.tile.mem_hit');
        state = AsyncThumbnailState(bytes: syncBytes, isLoading: false);
      } else {
        _load();
      }
    });
  }

  /// The app came back to the foreground (see [ThumbnailRetrySignal]).
  ///
  /// Anything already showing an image is left strictly alone -- this is
  /// a recovery path for tiles that ended up with neither bytes nor an
  /// error, not a refresh. Those are restarted from scratch: the shared
  /// in-flight entry is dropped first, since the whole reason to be here
  /// is that whatever it points at may never complete, and a second
  /// attempt that awaits the same dead future would be no attempt at all.
  void _onRetrySignal() {
    if (!ref.mounted) return;
    if (state.bytes != null && state.bytes!.isNotEmpty) return;
    _restart();
  }

  /// A file was edited while this tile was still mounted. Unlike the
  /// foreground retry signal, this deliberately refreshes even a tile that
  /// already has bytes, and only when the changed path is this loader's path.
  void _onRefreshSignal() {
    if (!ref.mounted) return;
    final change = ThumbnailRefreshSignal.invalidation.value;
    final container = _container;
    if (change == null || container == null) return;
    if (change.volId != container.volId ||
        change.mountedAtMillis != container.mountedAt.millisecondsSinceEpoch ||
        change.filePath != filePath) {
      return;
    }
    _restart();
  }

  /// Key of this tile's entry in the shared in-flight map. Auto-sized
  /// requests include their size so a sharper re-request (after a zoom
  /// change) never joins an older, smaller fetch of the same file and ends
  /// up showing its bytes. Fixed-size requests keep the original key, which
  /// is also what the viewer prefetch uses to coalesce with tiles.
  String _inFlightKey(MountedContainer container) {
    final base =
        '${container.volId}:${container.mountedAt.millisecondsSinceEpoch}:$filePath';
    return quality.auto ? '$base|${quality.size}' : base;
  }

  void _restart() {
    if (!_started) return;
    final container = _container;
    if (container == null) return;
    // Invalidate any older asynchronous completion before starting the new
    // fetch. Native thumbnail calls themselves cannot be cancelled once
    // running, but their result must not overwrite the refreshed state.
    _loadGeneration++;
    _cancel();
    final cacheKey = _inFlightKey(container);
    _cache?.remove(cacheKey);
    _cancellationRetries = 0;
    state = const AsyncThumbnailState();
    _load();
  }

  void _onPlaybackActiveChanged() {
    if (PlaybackThrottleController.isPlaybackActive.value) return;
    if (!ref.mounted) return;
    if (state.bytes != null && state.bytes!.isNotEmpty && !state.hasError) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!ref.mounted) return;
      final container = _container;
      if (container == null) return;
      final cache = _cache;
      final cacheKey = _inFlightKey(container);
      cache?.remove(cacheKey);
      state = const AsyncThumbnailState();
      _load();
    });
  }

  void _cancel() {
    // Future.timeout cannot be cancelled when the tile is disposed or
    // restarted. Stop only our wait, leaving the shared fetch running.
    for (final entry in _watchdogs.entries) {
      entry.key.cancel();
      entry.value.completeError(Exception('Cancelled thumbnail wait'));
    }
    _watchdogs.clear();
    if (_limiterCompleter != null) {
      _limiter?.cancel(_limiterCompleter!);
      _limiterCompleter = null;
    }
  }

  Future<Uint8List> _withWatchdog(Future<Uint8List> future) {
    final result = Completer<Uint8List>();
    late final Timer timer;
    timer = Timer(_watchdogTimeout, () {
      _watchdogs.remove(timer);
      result.completeError(
        TimeoutException('Thumbnail load timed out', _watchdogTimeout),
      );
    });
    _watchdogs[timer] = result;
    future.then<void>((bytes) {
      if (_watchdogs.remove(timer) == null) return;
      timer.cancel();
      result.complete(bytes);
    }, onError: (Object error, StackTrace stack) {
      if (_watchdogs.remove(timer) == null) return;
      timer.cancel();
      result.completeError(error, stack);
    });
    return result.future;
  }

  Future<void> _load() async {
    final generation = _loadGeneration;
    final container = _container;
    final fetchFn = _fetchFn;
    final cache = _cache;
    final limiter = _limiter;
    if (container == null || fetchFn == null || cache == null || limiter == null) return;

    // Time from "this tile wants a thumbnail" to "the bytes are on screen",
    // including the debounce, the queue and the fetch: what the user feels.
    final loadT0 = PerfTrace.begin();
    final cacheKey = _inFlightKey(container);
    var future = cache[cacheKey];

    if (future == null) {
      if (ref.mounted && (!state.isLoading || state.hasError)) {
        state = state._copy(isLoading: true, hasError: false);
      }

      if (_debounce > Duration.zero) {
        await Future.delayed(_debounce);
      } else {
        // Still yield once so a tile that is built and disposed within the
        // same frame never reaches the queue.
        await Future<void>.value();
      }
      if (!ref.mounted || generation != _loadGeneration) return;

      final syncBytes = _syncLookup?.call();
      if (syncBytes != null) {
        PerfTrace.count('thumb.tile.mem_hit_after_debounce');
        state = AsyncThumbnailState(bytes: syncBytes, isLoading: false);
        return;
      }

      future = cache[cacheKey];
      if (future == null) {
        // Decided now, not when the tile was built: by this point the tile has
        // been laid out, so it is known whether it is on screen or only built
        // ahead of the viewport.
        final priority = _priorityResolver?.call() ?? _priority;
        if (priority != TaskPriority.visible) {
          PerfTrace.count('thumb.tile.queued_${priority.name}');
        }
        future = _fetchWithQueue(container, filePath, fetchFn, limiter, priority);
        cache[cacheKey] = future;
        final storedFuture = future;
        unawaited(
          storedFuture.then((_) => null, onError: (_) => null).whenComplete(() {
            if (cache[cacheKey] == storedFuture) cache.remove(cacheKey);
          }),
        );
      }
    }

    try {
      final data = await _withWatchdog(future);
      if (!ref.mounted || generation != _loadGeneration) return;
      _cancellationRetries = 0;
      PerfTrace.end('thumb.tile_latency', loadT0, slowMs: 500);
      state = AsyncThumbnailState(bytes: data, isLoading: false);
    } catch (e) {
      if (!ref.mounted || generation != _loadGeneration) return;
      final errStr = e.toString();
      final isCancellation = errStr.contains('Cancelled') || errStr.contains('cancelled');
      PerfTrace.count(isCancellation ? 'thumb.tile.cancelled' : 'thumb.tile.failed');
      if (isCancellation && _cancellationRetries < _maxCancellationRetries) {
        // Dequeued/cancelled due to rapid scrolling, not a missing or
        // corrupt file. Retry after a brief delay if this instance is
        // still live -- bounded by [_maxCancellationRetries], see there.
        _cancellationRetries++;
        // Back off so a burst of cancellations doesn't retry in lockstep.
        final delayMs = (40 * _cancellationRetries).clamp(40, 200);
        Future.delayed(Duration(milliseconds: delayMs), () {
          if (ref.mounted) _load();
        });
      } else {
        state = state._copy(isLoading: false, hasError: true);
      }
    }
  }

 Future<Uint8List> _fetchWithQueue(
    MountedContainer container,
    String targetPath,
    ThumbnailFetchFn fetchFn,
    PriorityTaskQueue limiter,
    TaskPriority priority,
  ) async {
    final cacheLookup = _cacheLookup;
    if (cacheLookup != null) {
      final diskT0 = PerfTrace.begin();
      final cached = await cacheLookup();
      PerfTrace.end('thumb.disk_cache', diskT0);
      if (!ref.mounted) {
        throw Exception('Cancelled before processing');
      }
      if (cached != null && cached.isNotEmpty) {
        PerfTrace.count('thumb.tile.disk_hit');
        return cached;
      }
    }

    final completer = Completer<void>();
    _limiterCompleter = completer;
    bool acquired = false;

    try {
      final queueT0 = PerfTrace.begin();
      await limiter.acquire(completer, priority: priority);
      PerfTrace.end('thumb.queue_wait', queueT0);
      // Which tier waited how long: if on-screen tiles still wait long, the
      // queue is the problem; if only the ahead-of-viewport ones do, it is
      // working as intended.
      if (queueT0 != 0) {
        PerfTrace.end('thumb.queue_wait.${priority.name}', queueT0);
      }
      acquired = true;

      if (!ref.mounted) {
        throw Exception('Cancelled before processing');
      }

      final fetchT0 = PerfTrace.begin();
      final data = await retryWithBackoff<Uint8List>((attempt) {
        if (!ref.mounted) {
          throw Exception('Cancelled before retry attempt $attempt');
        }
        return fetchFn(container, targetPath);
      },
          // A deliberate "too large / not enough memory" refusal will just be
          // refused again; don't re-run the native attempt three times. Same
          // for a file that has nothing to show (see
          // [PermanentThumbnailFailure]).
          retryIf: (e) =>
              e is! ImagePreviewUnavailableException &&
              e is! PermanentThumbnailFailure);
      PerfTrace.end('thumb.fetch', fetchT0, slowMs: 300);
      if (fetchT0 != 0) {
        final fetchDone = PerfTrace.begin();
        if (fetchDone - fetchT0 >= 300000) {
          final dot = targetPath.lastIndexOf('.');
          final ext = dot < 0 ? '' : targetPath.substring(dot + 1).toLowerCase();
          PerfTrace.sink('SLOW thumb.fetch_ext ext=$ext us=${fetchDone - fetchT0}');
        }
      }
      return data;
    } finally {
      if (_limiterCompleter == completer) _limiterCompleter = null;
      if (acquired) limiter.release(completer);
    }
  }
}
