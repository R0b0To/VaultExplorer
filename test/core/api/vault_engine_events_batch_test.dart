import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/vault_engine_events.dart';

void main() {
  group('lock guard and batches', () {
    test('a plain batch blocks the lock until it ends', () {
      final events = VaultEngineEvents();
      events.beginBatch(7);
      expect(events.hasActiveBatch(7), isTrue);
      expect(events.hasBlockingBatch(7), isTrue);
      expect(events.acquireLockGuard(7), isFalse);

      events.endBatch(7);
      expect(events.hasActiveBatch(7), isFalse);
      expect(events.acquireLockGuard(7), isTrue);
    });

    test('an interruptible batch (a transfer) does not block the lock', () {
      final events = VaultEngineEvents();
      events.beginBatch(7, interruptible: true);
      expect(events.hasActiveBatch(7), isTrue);
      expect(events.hasBlockingBatch(7), isFalse);
      expect(events.acquireLockGuard(7), isTrue);
      events.releaseLockGuard(7);
      events.endBatch(7, interruptible: true);
      expect(events.hasActiveBatch(7), isFalse);
    });

    test('a blocking batch next to an interruptible one still blocks', () {
      final events = VaultEngineEvents();
      events.beginBatch(7, interruptible: true);
      events.beginBatch(7); // e.g. a delete in the same vault
      expect(events.acquireLockGuard(7), isFalse);

      events.endBatch(7);
      expect(events.acquireLockGuard(7), isTrue);
    });

    test('the lock guard is exclusive per volume', () {
      final events = VaultEngineEvents();
      expect(events.acquireLockGuard(1), isTrue);
      expect(events.acquireLockGuard(1), isFalse);
      expect(events.acquireLockGuard(2), isTrue);
      events.releaseLockGuard(1);
      expect(events.acquireLockGuard(1), isTrue);
    });

    test('unbalanced end calls are harmless', () {
      final events = VaultEngineEvents();
      events.endBatch(3);
      events.endBatch(3, interruptible: true);
      expect(events.hasActiveBatch(3), isFalse);
    });
  });
}
