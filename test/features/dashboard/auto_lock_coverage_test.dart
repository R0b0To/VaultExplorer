import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/container_auto_lock_policy.dart';
import 'package:vaultexplorer/features/dashboard/auto_lock_coverage.dart';

ContainerRecord _record({
  int autoCloseMins = 0,
  bool autoCloseNever = false,
  bool autoCloseImmediately = false,
  bool autoCloseScreenLockOnly = false,
}) =>
    ContainerRecord(
      uri: 'file:///v.hc',
      label: 'V',
      autoCloseMins: autoCloseMins,
      autoCloseNever: autoCloseNever,
      autoCloseImmediately: autoCloseImmediately,
      autoCloseScreenLockOnly: autoCloseScreenLockOnly,
    );

AppSettings _appWide({
  bool lockOnScreenLock = true,
  bool screenLockOnly = false,
  int mins = 0,
}) =>
    AppSettings(
      lockContainersOnScreenLock: lockOnScreenLock,
      autoLockScreenLockOnly: screenLockOnly,
      autoLockMins: mins,
    );

/// These mirror `SessionLockController.handleScreenOff` (what Dart locks
/// immediately on a screen-off) and decide what Light mode may rely on native
/// for once the Flutter engine is released.
void main() {
  group('the default app-wide policy', () {
    test('is "lock on screen lock" with a zero timer, i.e. immediate', () {
      final defaults = AppSettings();
      expect(defaults.lockContainersOnScreenLock, isTrue);
      expect(defaults.autoLockMins, 0);
      expect(defaults.autoLockScreenLockOnly, isFalse);
      expect(appWideLockIsImmediateOnScreenOff(defaults), isTrue);
    });
  });

  group('appWideLockIsImmediateOnScreenOff', () {
    test('"Screen Lock Only" is immediate whatever the timer says', () {
      expect(
        appWideLockIsImmediateOnScreenOff(_appWide(screenLockOnly: true, mins: 30)),
        isTrue,
      );
    });

    test('a zero timer is immediate', () {
      expect(appWideLockIsImmediateOnScreenOff(_appWide(mins: 0)), isTrue);
    });

    test('a real timer is not: it arms a countdown on the live engine', () {
      expect(appWideLockIsImmediateOnScreenOff(_appWide(mins: 5)), isFalse);
    });

    test('is never immediate when the app-wide lock is off', () {
      expect(
        appWideLockIsImmediateOnScreenOff(
          _appWide(lockOnScreenLock: false, screenLockOnly: true),
        ),
        isFalse,
      );
    });
  });

  group('locksImmediatelyOnScreenOff', () {
    test('a container set to "Screen Lock Only" locks, whatever the app-wide policy', () {
      final screenLockOnly = _record(autoCloseScreenLockOnly: true);
      expect(locksImmediatelyOnScreenOff(screenLockOnly, _appWide(mins: 30)), isTrue);
      expect(
        locksImmediatelyOnScreenOff(screenLockOnly, _appWide(lockOnScreenLock: false)),
        isTrue,
      );
    });

    test('a container set to "Immediately" locks, whatever the app-wide policy', () {
      final immediately = _record(autoCloseImmediately: true);
      expect(locksImmediatelyOnScreenOff(immediately, _appWide(mins: 30)), isTrue);
    });

    test('"Never" and a per-container timer do not lock on screen-off', () {
      expect(
        locksImmediatelyOnScreenOff(_record(autoCloseNever: true), _appWide()),
        isFalse,
      );
      expect(
        locksImmediatelyOnScreenOff(_record(autoCloseMins: 10), _appWide()),
        isFalse,
      );
    });

    test('a container following an app-wide "Screen Lock Only" locks', () {
      expect(
        locksImmediatelyOnScreenOff(_record(), _appWide(screenLockOnly: true, mins: 30)),
        isTrue,
      );
    });

    test('a container following an app-wide timer does not (it waits for the countdown)', () {
      expect(locksImmediatelyOnScreenOff(_record(), _appWide(mins: 5)), isFalse);
    });

    test('a container with no known record follows the app-wide policy', () {
      // performVaultLock only skips a container whose record says it is exempt.
      expect(locksImmediatelyOnScreenOff(null, _appWide()), isTrue);
      expect(locksImmediatelyOnScreenOff(null, _appWide(mins: 5)), isFalse);
    });

    test('nothing follows an app-wide policy that is switched off', () {
      expect(
        locksImmediatelyOnScreenOff(_record(), _appWide(lockOnScreenLock: false)),
        isFalse,
      );
    });
  });

  group('lockedWithoutEngine (what Light mode may rely on native for)', () {
    test('"Screen Lock Only" per container is covered: the service locks it on screen-off', () {
      expect(
        lockedWithoutEngine(_record(autoCloseScreenLockOnly: true), _appWide(mins: 30)),
        isTrue,
      );
    });

    test('an app-wide "Screen Lock Only" is covered', () {
      expect(
        lockedWithoutEngine(_record(), _appWide(screenLockOnly: true, mins: 30)),
        isTrue,
      );
    });

    test('an immediate app-wide policy (the default) is covered', () {
      expect(lockedWithoutEngine(_record(), _appWide()), isTrue);
    });

    test('"Never", a per-container timer and "Immediately" are covered', () {
      expect(lockedWithoutEngine(_record(autoCloseNever: true), _appWide(mins: 5)), isTrue);
      expect(lockedWithoutEngine(_record(autoCloseMins: 10), _appWide(mins: 5)), isTrue);
      expect(lockedWithoutEngine(_record(autoCloseImmediately: true), _appWide(mins: 5)), isTrue);
    });

    test('an app-wide lock that is off needs nothing from the engine', () {
      expect(
        lockedWithoutEngine(_record(), _appWide(lockOnScreenLock: false, mins: 5)),
        isTrue,
      );
    });

    test('the app-wide TIMED lock is covered too: a native deadline is armed when the app is left', () {
      // Its inactivity timer is a Dart timer and dies with the engine, but the
      // deadline armed at the moment of leaving does not need one.
      expect(lockedWithoutEngine(_record(), _appWide(mins: 5)), isTrue);
    });

    test('a container with no known record is not covered unless it is definitely safe', () {
      expect(lockedWithoutEngine(null, _appWide()), isFalse);
    });

    test('whatever is covered natively on screen-off is actually in the pushed list', () {
      // Consistency between the two functions: if a container is only "covered"
      // because native locks it on screen-off, locksImmediatelyOnScreenOff must
      // say so, or Light mode would release the UI and nothing would lock it.
      final policies = [
        _appWide(),
        _appWide(screenLockOnly: true, mins: 30),
        _appWide(mins: 5),
        _appWide(lockOnScreenLock: false),
      ];
      final records = [
        _record(),
        _record(autoCloseScreenLockOnly: true),
        _record(autoCloseImmediately: true),
      ];
      for (final settings in policies) {
        for (final record in records) {
          final coveredByScreenOff = lockedWithoutEngine(record, settings) &&
              !record.autoCloseNever &&
              record.autoCloseMins == 0 &&
              settings.lockContainersOnScreenLock &&
              // The timed lock is covered by the deadline armed on leaving, not
              // by the screen-off receiver.
              (record.isExemptFromGlobalLock || appWideAutoLockTimeout(settings) == null);
          if (coveredByScreenOff) {
            expect(
              locksImmediatelyOnScreenOff(record, settings),
              isTrue,
              reason: 'covered but not pushed: $record with $settings',
            );
          }
        }
      }
    });
  });
}
