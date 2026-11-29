import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/camera/background/recording_clock.dart';

void main() {
  group('RecordingClock', () {
    late DateTime now;
    DateTime clockNow() => now;

    setUp(() => now = DateTime(2026, 1, 1, 12));

    test('counts time since the start', () {
      final clock = RecordingClock.started(now: clockNow);
      now = now.add(const Duration(seconds: 10));
      expect(clock.elapsed, const Duration(seconds: 10));
    });

    test('is frozen while paused and carries on after resume', () {
      final clock = RecordingClock.started(now: clockNow);
      now = now.add(const Duration(seconds: 10));
      clock.pause();
      now = now.add(const Duration(seconds: 30));
      expect(clock.isPaused, isTrue);
      expect(clock.elapsed, const Duration(seconds: 10));

      clock.resume();
      now = now.add(const Duration(seconds: 7));
      expect(clock.isPaused, isFalse);
      expect(clock.elapsed, const Duration(seconds: 17));
    });

    test('pausing twice or resuming when not paused changes nothing', () {
      final clock = RecordingClock.started(now: clockNow);
      now = now.add(const Duration(seconds: 5));
      clock.pause();
      now = now.add(const Duration(seconds: 5));
      clock.pause();
      now = now.add(const Duration(seconds: 5));
      expect(clock.elapsed, const Duration(seconds: 5));

      clock.resume();
      clock.resume();
      expect(clock.elapsed, const Duration(seconds: 5));
    });

    test('a clock rebuilt from exported state keeps counting', () {
      final clock = RecordingClock.started(now: clockNow);
      now = now.add(const Duration(seconds: 10));
      clock.pause();
      now = now.add(const Duration(seconds: 4));
      clock.resume();
      now = now.add(const Duration(seconds: 7));

      final handedOver = RecordingClock(clock.state, now: clockNow);
      now = now.add(const Duration(seconds: 3));

      expect(handedOver.elapsed, const Duration(seconds: 20));
      expect(handedOver.elapsed, clock.elapsed);
    });

    test('a pause in progress survives the hand-over', () {
      final clock = RecordingClock.started(now: clockNow);
      now = now.add(const Duration(seconds: 20));
      clock.pause();

      final handedOver = RecordingClock(clock.state, now: clockNow);
      now = now.add(const Duration(minutes: 5));

      expect(handedOver.isPaused, isTrue);
      expect(handedOver.elapsed, const Duration(seconds: 20));
    });

    test('a clock that has not started reads zero', () {
      final clock = RecordingClock(
        const RecordingClockState(start: null),
        now: clockNow,
      );
      expect(clock.elapsed, Duration.zero);
    });

    test('elapsed is never negative', () {
      final state = RecordingClockState(
        start: now,
        pausedBefore: const Duration(hours: 1),
      );
      expect(state.elapsedAt(now.add(const Duration(seconds: 1))), Duration.zero);
    });
  });
}
