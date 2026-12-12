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
