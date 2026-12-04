import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/sync/domain/scheduled_run_tracker.dart';

// 03:00 as the editor stores it: minutes after local midnight.
const int _threeAm = 180;

DateTime _at(int day, int hour, int minute, [int second = 0]) => DateTime(2026, 12, day, hour, minute, second);

void main() {
  group('ScheduledRunTracker', () {
    test('nothing is due before the time, the run is due at it, and only once', () {
      final t = ScheduledRunTracker();
      final schedules = {'rule': _threeAm};

      expect(t.takeDue(scope: 'v', now: _at(4, 2, 59, 50), schedules: schedules), isEmpty);
      expect(t.takeDue(scope: 'v', now: _at(4, 3, 0, 10), schedules: schedules), ['rule']);
      expect(t.takeDue(scope: 'v', now: _at(4, 3, 0, 40), schedules: schedules), isEmpty);
      expect(t.takeDue(scope: 'v', now: _at(4, 12, 0), schedules: schedules), isEmpty);
    });

    test('the next day comes round again', () {
      final t = ScheduledRunTracker();
      final schedules = {'rule': _threeAm};

      expect(t.takeDue(scope: 'v', now: _at(4, 3, 0, 5), schedules: schedules), ['rule']);
      expect(t.takeDue(scope: 'v', now: _at(5, 3, 0, 5), schedules: schedules), ['rule']);
      expect(t.takeDue(scope: 'v', now: _at(5, 3, 0, 35), schedules: schedules), isEmpty);
    });

    test('a computer that wakes shortly after the time still runs it, one that wakes much later does not', () {
      final shortly = ScheduledRunTracker();
      expect(shortly.takeDue(scope: 'v', now: _at(4, 3, 14), schedules: {'rule': _threeAm}), ['rule']);

      final muchLater = ScheduledRunTracker();
      expect(muchLater.takeDue(scope: 'v', now: _at(4, 3, 16), schedules: {'rule': _threeAm}), isEmpty);
      expect(muchLater.takeDue(scope: 'v', now: _at(4, 9, 0), schedules: {'rule': _threeAm}), isEmpty);
    });

    test('the grace period is configurable', () {
      final t = ScheduledRunTracker(grace: const Duration(hours: 2));
      expect(t.takeDue(scope: 'v', now: _at(4, 4, 30), schedules: {'rule': _threeAm}), ['rule']);
    });

    test('a time just before midnight is still due just after it', () {
      final t = ScheduledRunTracker();
      const lateEvening = 23 * 60 + 55;

      expect(t.takeDue(scope: 'v', now: _at(5, 0, 6), schedules: {'rule': lateEvening}), ['rule']);
      expect(t.takeDue(scope: 'v', now: _at(5, 0, 7), schedules: {'rule': lateEvening}), isEmpty);
    });

    test('midnight itself and the last minute of the day are valid times', () {
      final t = ScheduledRunTracker();
      expect(t.takeDue(scope: 'v', now: _at(4, 0, 0, 20), schedules: {'rule': 0}), ['rule']);
      expect(t.takeDue(scope: 'v', now: _at(4, 23, 59, 20), schedules: {'rule': 1439}), ['rule']);
    });

    test('a time outside the day is clamped, not turned into another day', () {
      expect(ScheduledRunTracker.latestSlot(_at(4, 12, 0), -5), _at(4, 0, 0));
      expect(ScheduledRunTracker.latestSlot(_at(4, 12, 0), 5000), _at(3, 23, 59));
    });

    test('rules and vaults are tracked separately', () {
      final t = ScheduledRunTracker();
      final now = _at(4, 3, 0, 5);

      expect(t.takeDue(scope: 'a', now: now, schedules: {'r1': _threeAm, 'r2': _threeAm + 1}), ['r1']);
      expect(t.takeDue(scope: 'b', now: now, schedules: {'r1': _threeAm}), ['r1']);
      expect(t.takeDue(scope: 'a', now: _at(4, 3, 1, 5), schedules: {'r1': _threeAm, 'r2': _threeAm + 1}), ['r2']);
      expect(t.takeDue(scope: 'a', now: _at(4, 3, 1, 35), schedules: {'r1': _threeAm, 'r2': _threeAm + 1}), isEmpty);
    });

    test('moving the time of a rule that already ran today does not run it again', () {
      final t = ScheduledRunTracker();
      expect(t.takeDue(scope: 'v', now: _at(4, 3, 0, 5), schedules: {'rule': _threeAm}), ['rule']);

      // Edited to 02:50 a minute later: today's 02:50 is already past and the rule already ran since then.
      expect(t.takeDue(scope: 'v', now: _at(4, 3, 1), schedules: {'rule': 170}), isEmpty);
      // Edited to 03:10: it runs at 03:10.
      expect(t.takeDue(scope: 'v', now: _at(4, 3, 9, 59), schedules: {'rule': 190}), isEmpty);
      expect(t.takeDue(scope: 'v', now: _at(4, 3, 10, 5), schedules: {'rule': 190}), ['rule']);
    });

    test('a rule that is switched off is never reported', () {
      final t = ScheduledRunTracker();
      expect(t.takeDue(scope: 'v', now: _at(4, 3, 0, 5), schedules: const {}), isEmpty);
    });
  });
}
