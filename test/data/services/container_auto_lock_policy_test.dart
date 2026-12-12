import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/container_auto_lock_policy.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';

ContainerRecord _record({
  bool immediately = false,
  bool never = false,
  bool screenLockOnly = false,
  int mins = 0,
}) => ContainerRecord(
  uri: 'file:///storage/emulated/0/vault.hc',
  label: 'vault',
  containerFormat: 'veracrypt',
  unlockMethod: ContainerUnlockMethod.password,
  autoCloseImmediately: immediately,
  autoCloseNever: never,
  autoCloseScreenLockOnly: screenLockOnly,
  autoCloseMins: mins,
);

void main() {
  final immediateAppWide = AppSettings(autoLockMins: 0, lockContainersOnScreenLock: true);

  group('isAppWideAutoLockImmediate', () {
    test('a zero timer with the vault lock on is "Immediately"', () {
      expect(isAppWideAutoLockImmediate(immediateAppWide), isTrue);
    });

    test('the out-of-the-box settings are "Immediately"', () {
      expect(isAppWideAutoLockImmediate(AppSettings()), isTrue);
    });

    test('a timeout in minutes is not', () {
      expect(
        isAppWideAutoLockImmediate(AppSettings(autoLockMins: 5, lockContainersOnScreenLock: true)),
        isFalse,
      );
    });

    test('Screen Lock Only is not', () {
      expect(
        isAppWideAutoLockImmediate(
          AppSettings(autoLockMins: 0, lockContainersOnScreenLock: true, autoLockScreenLockOnly: true),
        ),
        isFalse,
      );
    });

    test('the vault lock being off is not', () {
      expect(
        isAppWideAutoLockImmediate(AppSettings(autoLockMins: 0, lockContainersOnScreenLock: false)),
        isFalse,
      );
    });
  });

  group('appWideAutoLockTimeout', () {
    test('is the timeout when the vault lock is on and set to minutes', () {
      expect(
        appWideAutoLockTimeout(AppSettings(autoLockMins: 7, lockContainersOnScreenLock: true)),
        const Duration(minutes: 7),
      );
    });

    test('is null for a zero timer, Screen Lock Only and the vault lock being off', () {
      expect(appWideAutoLockTimeout(AppSettings(autoLockMins: 0, lockContainersOnScreenLock: true)), isNull);
      expect(
        appWideAutoLockTimeout(
          AppSettings(autoLockMins: 7, lockContainersOnScreenLock: true, autoLockScreenLockOnly: true),
        ),
        isNull,
      );
      expect(
        appWideAutoLockTimeout(AppSettings(autoLockMins: 7, lockContainersOnScreenLock: false)),
        isNull,
      );
    });

    test('is never set at the same time as the app-wide Immediately', () {
      for (final mins in [0, 1, 5, 60]) {
        final settings = AppSettings(autoLockMins: mins, lockContainersOnScreenLock: true);
        expect(
          isAppWideAutoLockImmediate(settings) && appWideAutoLockTimeout(settings) != null,
          isFalse,
        );
      }
    });
  });

  group('locksWhenAppIsLeft', () {
    test('an explicit "Immediately" always does, whatever the app-wide lock says', () {
      final off = AppSettings(autoLockMins: 0, lockContainersOnScreenLock: false);
      expect(locksWhenAppIsLeft(_record(immediately: true), off), isTrue);
      expect(locksWhenAppIsLeft(_record(immediately: true), immediateAppWide), isTrue);
    });

    test('following the app default does when the app-wide lock is "Immediately"', () {
      expect(locksWhenAppIsLeft(_record(), immediateAppWide), isTrue);
    });

    test('following the app default does not when the app-wide lock is a timeout', () {
      expect(
        locksWhenAppIsLeft(_record(), AppSettings(autoLockMins: 10, lockContainersOnScreenLock: true)),
        isFalse,
      );
    });

    test('an explicit "Never", "Screen Lock Only" or duration does not, even under an app-wide "Immediately"', () {
      expect(locksWhenAppIsLeft(_record(never: true), immediateAppWide), isFalse);
      expect(locksWhenAppIsLeft(_record(screenLockOnly: true), immediateAppWide), isFalse);
      expect(locksWhenAppIsLeft(_record(mins: 15), immediateAppWide), isFalse);
    });

    test('a container without a record follows the app default', () {
      expect(locksWhenAppIsLeft(null, immediateAppWide), isTrue);
      expect(
        locksWhenAppIsLeft(null, AppSettings(autoLockMins: 5, lockContainersOnScreenLock: true)),
        isFalse,
      );
    });
  });
}
