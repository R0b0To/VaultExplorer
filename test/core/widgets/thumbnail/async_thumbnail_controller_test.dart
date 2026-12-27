import 'dart:async';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test/test.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/models/thumbnail_quality.dart';
import 'package:vaultexplorer/core/utils/lru_cache.dart';
import 'package:vaultexplorer/core/widgets/thumbnail/async_thumbnail_controller.dart';
import 'package:vaultexplorer/core/widgets/thumbnail/thumbnail_concurrency.dart';

void main() {
  final mountedAt = DateTime(2026);
  final volume = MountedContainer(
    uri: 'test',
    displayName: 'Test',
    volId: 1,
    rootFiles: const [],
    mountedAt: mountedAt,
    totalSpace: 0,
    freeSpace: 0,
  );
  final provider = asyncThumbnailLoaderProvider(
    volume.volId,
    mountedAt,
    'image.jpg',
    ThumbnailQuality.defaultQuality,
  );

  test(
    'disposing a loading tile cancels its watchdog',
    () => fakeAsync((async) {
      final container = ProviderContainer();
      final fetch = Completer<Uint8List>();
      final cache = LruCache<String, Future<Uint8List>>(4);
      container.listen(provider, (_, _) {});
      container
          .read(provider.notifier)
          .ensureLoaded(
            container: volume,
            fetchFn: (_, _) => fetch.future,
            cache: cache,
            limiter: PriorityTaskQueue(1),
            debounce: Duration.zero,
          );
      async.flushMicrotasks();
      expect(cache.length, 1);
      expect(async.nonPeriodicTimerCount, 1);
      container.dispose();
      async.flushMicrotasks();
      expect(async.nonPeriodicTimerCount, 0);
      // The shared fetch can still finish after the tile has been disposed.
      fetch.complete(Uint8List.fromList([1]));
      async.flushMicrotasks();
      expect(cache.length, 0);
    }),
  );

  test(
    'disposing one tile leaves a shared fetch available to another',
    () => fakeAsync((async) {
      final first = ProviderContainer();
      final second = ProviderContainer();
      final fetch = Completer<Uint8List>();
      final cache = LruCache<String, Future<Uint8List>>(4);
      final limiter = PriorityTaskQueue(1);
      var fetchCount = 0;
      for (final container in [first, second]) {
        container.listen(provider, (_, _) {});
        container
            .read(provider.notifier)
            .ensureLoaded(
              container: volume,
              fetchFn: (_, _) {
                fetchCount++;
                return fetch.future;
              },
              cache: cache,
              limiter: limiter,
              debounce: Duration.zero,
            );
        async.flushMicrotasks();
      }
      expect(fetchCount, 1);
      first.dispose();
      async.flushMicrotasks();
      expect(async.nonPeriodicTimerCount, 1);
      final bytes = Uint8List.fromList([1, 2]);
      fetch.complete(bytes);
      async.flushMicrotasks();
      expect(second.read(provider).bytes, bytes);
      expect(async.nonPeriodicTimerCount, 0);
      second.dispose();
    }),
  );

  test(
    'a live tile still times out',
    () => fakeAsync((async) {
      final container = ProviderContainer();
      final fetch = Completer<Uint8List>();
      container.listen(provider, (_, _) {});
      container
          .read(provider.notifier)
          .ensureLoaded(
            container: volume,
            fetchFn: (_, _) => fetch.future,
            cache: LruCache<String, Future<Uint8List>>(4),
            limiter: PriorityTaskQueue(1),
            debounce: Duration.zero,
          );
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 45));
      expect(container.read(provider).hasError, isTrue);
      expect(container.read(provider).isLoading, isFalse);
      fetch.complete(Uint8List.fromList([1]));
      async.flushMicrotasks();
      container.dispose();
    }),
  );
}
