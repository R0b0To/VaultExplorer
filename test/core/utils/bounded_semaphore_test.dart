import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/utils/bounded_semaphore.dart';

// Moved verbatim from test/file_operation_service_test.dart, where these were the
// only tests that exercised production code (the rest of that file tested inline
// copies). They cover lib/core/utils/bounded_semaphore.dart.

void main() {
  group('BoundedSemaphore — immediate acquire', () {
    test('acquires immediately when under capacity', () async {
      final sem = BoundedSemaphore(3);
      await sem.acquire();
      await sem.acquire();
      expect(sem.running, 2);
      expect(sem.waiting, 0);
    });

    test('acquires immediately at exact capacity', () async {
      final sem = BoundedSemaphore(1);
      await sem.acquire();
      expect(sem.running, 1);
      expect(sem.waiting, 0);
    });
  });

  group('BoundedSemaphore — queuing', () {
    test('queues when at capacity', () async {
      final sem = BoundedSemaphore(1);
      await sem.acquire();

      var acquired = false;
      final waiter = sem.acquire().then((_) => acquired = true);

      await Future<void>.delayed(Duration.zero);
      expect(acquired, isFalse);
      expect(sem.waiting, 1);

      sem.release();
      await waiter;
      expect(acquired, isTrue);
      expect(sem.waiting, 0);
    });

    test('slot count stays at maxConcurrent when slot is transferred to waiter',
        () async {
      final sem = BoundedSemaphore(2);
      await sem.acquire();
      await sem.acquire();

      final waiter = sem.acquire();
      await Future<void>.delayed(Duration.zero);
      expect(sem.running, 2);

      sem.release();
      await waiter;
      expect(sem.running, 2);
    });

    test('multiple waiters are drained in FIFO order', () async {
      final sem = BoundedSemaphore(1);
      await sem.acquire();

      final order = <int>[];
      final futures = [
        sem.acquire().then((_) { order.add(1); sem.release(); }),
        sem.acquire().then((_) { order.add(2); sem.release(); }),
        sem.acquire().then((_) { order.add(3); sem.release(); }),
      ];

      await Future<void>.delayed(Duration.zero);
      expect(sem.waiting, 3);
      sem.release();

      await Future.wait(futures);
      expect(order, [1, 2, 3]);
    });
  });

  group('BoundedSemaphore — release with no waiters', () {
    test('decrements running when queue is empty', () async {
      final sem = BoundedSemaphore(3);
      await sem.acquire();
      await sem.acquire();
      expect(sem.running, 2);
      sem.release();
      expect(sem.running, 1);
      sem.release();
      expect(sem.running, 0);
    });

    test('running never goes below zero', () async {
      final sem = BoundedSemaphore(2);
      sem.release();
      expect(sem.running, 0);
    });
  });
}
