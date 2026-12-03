import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/browser/viewer/background_playback/preview_playback_registry.dart';

void main() {
  final registry = PreviewPlaybackRegistry.instance;

  setUp(registry.resetForTesting);
  tearDown(registry.resetForTesting);

  test('nothing registered: nothing to release', () async {
    expect(registry.hasActive, isFalse);
    await registry.stopAll();
    expect(registry.hasActive, isFalse);
  });

  test('a registered player counts until it is stopped or unregistered', () {
    final owner = Object();
    registry.register(owner, () async {});
    expect(registry.hasActive, isTrue);
    registry.unregister(owner);
    expect(registry.hasActive, isFalse);
  });

  test('stopAll calls every stop once and waits for all of them', () async {
    final calls = <String>[];
    final slow = Completer<void>();
    registry.register('a', () async => calls.add('a'));
    registry.register('b', () async {
      await slow.future;
      calls.add('b');
    });

    var done = false;
    final stopping = registry.stopAll().then((_) => done = true);
    await Future<void>.delayed(Duration.zero);
    expect(calls, ['a']);
    expect(done, isFalse, reason: 'b is still releasing the player');
    // Not free yet: another player must still ask for a release.
    expect(registry.hasActive, isTrue);

    slow.complete();
    await stopping;
    expect(calls, ['a', 'b']);
    expect(registry.hasActive, isFalse);

    await registry.stopAll();
    expect(calls, ['a', 'b'], reason: 'stop callbacks are never called twice');
  });

  test('a stop that throws does not keep the others from running', () async {
    var secondRan = false;
    registry.register('a', () async => throw StateError('boom'));
    registry.register('b', () async => secondRan = true);
    await registry.stopAll();
    expect(secondRan, isTrue);
    expect(registry.hasActive, isFalse);
  });

  test('a stop may unregister its own owner while it runs', () async {
    final owner = Object();
    registry.register(owner, () async => registry.unregister(owner));
    await registry.stopAll();
    expect(registry.hasActive, isFalse);
  });

  test('a second stopAll during a release waits for it too', () async {
    final release = Completer<void>();
    registry.register('a', () => release.future);

    final first = registry.stopAll();
    var secondDone = false;
    final second = registry.stopAll().then((_) => secondDone = true);
    await Future<void>.delayed(Duration.zero);
    expect(secondDone, isFalse);

    release.complete();
    await Future.wait<void>([first, second]);
    expect(secondDone, isTrue);
    expect(registry.hasActive, isFalse);
  });

  test('registering again replaces the callback of the same owner', () async {
    final owner = Object();
    var oldCalls = 0;
    var newCalls = 0;
    registry.register(owner, () async => oldCalls++);
    registry.register(owner, () async => newCalls++);
    await registry.stopAll();
    expect([oldCalls, newCalls], [0, 1]);
  });
}
