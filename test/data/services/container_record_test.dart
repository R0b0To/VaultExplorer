import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';

void main() {
  group('ContainerRecord isExemptFromGlobalLock', () {
    test('is false when container is at App Default (autoCloseMins == 0, autoCloseNever == false)', () {
      const record = ContainerRecord(
        uri: 'file:///vault.hc',
        label: 'Default Vault',
        autoCloseMins: 0,
        autoCloseNever: false,
      );
      expect(record.isExemptFromGlobalLock, isFalse);
    });

    test('is true when container explicitly has autoCloseNever set to true', () {
      const record = ContainerRecord(
        uri: 'file:///vault.hc',
        label: 'Never Lock Vault',
        autoCloseMins: 0,
        autoCloseNever: true,
      );
      expect(record.isExemptFromGlobalLock, isTrue);
    });

    test('is true when container explicitly has autoCloseMins > 0 (e.g. 1 minute)', () {
      const record = ContainerRecord(
        uri: 'file:///vault.hc',
        label: '1-Min Vault',
        autoCloseMins: 1,
        autoCloseNever: false,
      );
      expect(record.isExemptFromGlobalLock, isTrue);
    });

    test('is true when container explicitly has custom duration (e.g. 15 minutes)', () {
      const record = ContainerRecord(
        uri: 'file:///vault.hc',
        label: '15-Min Vault',
        autoCloseMins: 15,
        autoCloseNever: false,
      );
      expect(record.isExemptFromGlobalLock, isTrue);
    });

    test('is true when container explicitly has autoCloseImmediately set to true', () {
      const record = ContainerRecord(
        uri: 'file:///vault.hc',
        label: 'Immediate Lock Vault',
        autoCloseMins: 0,
        autoCloseImmediately: true,
      );
      expect(record.isExemptFromGlobalLock, isTrue);
    });

    test('is true when container explicitly has autoCloseScreenLockOnly set to true', () {
      const record = ContainerRecord(
        uri: 'file:///vault.hc',
        label: 'Screen Lock Only Vault',
        autoCloseMins: 0,
        autoCloseScreenLockOnly: true,
      );
      expect(record.isExemptFromGlobalLock, isTrue);
    });
  });

  group('ContainerRecord.autoCloseImmediately', () {
    test('defaults to false, same as pre-upgrade records with no key for it', () {
      const record = ContainerRecord(uri: 'file:///vault.hc', label: 'Default Vault');
      expect(record.autoCloseImmediately, isFalse);

      final fromLegacyJson = ContainerRecord.fromJson({
        'uri': 'file:///vault.hc',
        'label': 'Default Vault',
        'autoCloseMins': 0,
        'autoCloseNever': false,
      });
      expect(fromLegacyJson.autoCloseImmediately, isFalse);
    });

    test('round-trips through toJson/fromJson', () {
      const record = ContainerRecord(
        uri: 'file:///vault.hc',
        label: 'Immediate Lock Vault',
        autoCloseImmediately: true,
      );

      final restored = ContainerRecord.fromJson(record.toJson());

      expect(restored.autoCloseImmediately, isTrue);
      expect(restored.autoCloseNever, isFalse);
      expect(restored.autoCloseMins, 0);
    });

    test('copyWith can set and clear it independently of autoCloseNever', () {
      const record = ContainerRecord(uri: 'file:///vault.hc', label: 'Vault');

      final immediate = record.copyWith(autoCloseImmediately: true);
      expect(immediate.autoCloseImmediately, isTrue);
      expect(immediate.autoCloseNever, isFalse);

      final never = immediate.copyWith(autoCloseImmediately: false, autoCloseNever: true);
      expect(never.autoCloseImmediately, isFalse);
      expect(never.autoCloseNever, isTrue);
    });
  });

  group('ContainerRecord.autoCloseScreenLockOnly', () {
    test('defaults to false, same as pre-upgrade records with no key for it', () {
      const record = ContainerRecord(uri: 'file:///vault.hc', label: 'Default Vault');
      expect(record.autoCloseScreenLockOnly, isFalse);

      final fromLegacyJson = ContainerRecord.fromJson({
        'uri': 'file:///vault.hc',
        'label': 'Default Vault',
        'autoCloseMins': 0,
        'autoCloseNever': false,
        'autoCloseImmediately': false,
      });
      expect(fromLegacyJson.autoCloseScreenLockOnly, isFalse);
    });

    test('round-trips through toJson/fromJson', () {
      const record = ContainerRecord(
        uri: 'file:///vault.hc',
        label: 'Screen Lock Only Vault',
        autoCloseScreenLockOnly: true,
      );

      final restored = ContainerRecord.fromJson(record.toJson());

      expect(restored.autoCloseScreenLockOnly, isTrue);
      expect(restored.autoCloseImmediately, isFalse);
      expect(restored.autoCloseNever, isFalse);
      expect(restored.autoCloseMins, 0);
    });

    test('copyWith can set and clear it independently of the other explicit flags', () {
      const record = ContainerRecord(uri: 'file:///vault.hc', label: 'Vault');

      final screenLockOnly = record.copyWith(autoCloseScreenLockOnly: true);
      expect(screenLockOnly.autoCloseScreenLockOnly, isTrue);
      expect(screenLockOnly.autoCloseImmediately, isFalse);
      expect(screenLockOnly.autoCloseNever, isFalse);

      final immediate = screenLockOnly.copyWith(
        autoCloseScreenLockOnly: false,
        autoCloseImmediately: true,
      );
      expect(immediate.autoCloseScreenLockOnly, isFalse);
      expect(immediate.autoCloseImmediately, isTrue);
    });
  });

  group('ContainerRecord.alwaysOpenReadOnly', () {
    test('defaults to false and round-trips as a vault setting', () {
      const record = ContainerRecord(uri: 'file:///vault.hc', label: 'Vault');
      expect(record.alwaysOpenReadOnly, isFalse);

      final configured = record.copyWith(alwaysOpenReadOnly: true);
      final restored = ContainerRecord.fromJson(configured.toJson());

      expect(restored.alwaysOpenReadOnly, isTrue);
      expect(configured.toJson().containsKey('alwaysOpenReadOnly'), isTrue);
      expect(configured.toJson().containsKey('readOnly'), isFalse);
    });

    test('migrates the previous persisted readOnly value as the default', () {
      final legacy = ContainerRecord.fromJson({
        'uri': 'file:///vault.hc',
        'label': 'Legacy Vault',
        'readOnly': true,
      });

      expect(legacy.alwaysOpenReadOnly, isTrue);
    });
  });

  group('ContainerRecord desktop mount settings', () {
    test('defaults to inherit with null drive letter and folder', () {
      const record = ContainerRecord(uri: 'file:///vault.hc', label: 'Vault');
      expect(record.mountLocationMode, DesktopMountMode.inherit);
      expect(record.mountDriveLetter, isNull);
      expect(record.mountFolder, isNull);
      expect(record.desktopMountTarget, DesktopMountTarget.inherit);

      final legacy = ContainerRecord.fromJson({
        'uri': 'file:///vault.hc',
        'label': 'Legacy',
      });
      expect(legacy.mountLocationMode, DesktopMountMode.inherit);
      expect(legacy.mountDriveLetter, isNull);
      expect(legacy.mountFolder, isNull);
    });

    test('round-trips mode, drive letter, and folder through toJson/fromJson', () {
      const record = ContainerRecord(
        uri: 'file:///vault.hc',
        label: 'Work Vault',
        documentProvider: true,
        mountLocationMode: DesktopMountMode.folder,
        mountDriveLetter: 'm:',
        mountFolder: r' C:\Mounts\Work ',
      );

      final json = record.toJson();
      expect(json['mountLocationMode'], 'folder');
      expect(json['mountDriveLetter'], 'M');
      expect(json['mountFolder'], r'C:\Mounts\Work');

      final restored = ContainerRecord.fromJson(json);
      expect(restored.documentProvider, isTrue);
      expect(restored.mountLocationMode, DesktopMountMode.folder);
      expect(restored.mountDriveLetter, 'M');
      expect(restored.mountFolder, r'C:\Mounts\Work');
      expect(
        restored.desktopMountTarget,
        const DesktopMountTarget(
          mode: DesktopMountMode.folder,
          driveLetter: 'M',
          folder: r'C:\Mounts\Work',
        ),
      );
    });

    test('copyWith updates and clears nullable mount fields cleanly', () {
      const record = ContainerRecord(uri: 'file:///vault.hc', label: 'Vault');
      final withLetter = record.copyWith(
        mountLocationMode: DesktopMountMode.driveLetter,
        mountDriveLetter: 'x:',
        mountFolder: '/mnt/work',
      );
      expect(withLetter.mountLocationMode, DesktopMountMode.driveLetter);
      expect(withLetter.mountDriveLetter, 'X');
      expect(withLetter.mountFolder, '/mnt/work');

      final clearedLetter = withLetter.copyWith(
        mountLocationMode: DesktopMountMode.inherit,
        mountDriveLetter: null,
        mountFolder: null,
      );
      expect(clearedLetter.mountLocationMode, DesktopMountMode.inherit);
      expect(clearedLetter.mountDriveLetter, isNull);
      expect(clearedLetter.mountFolder, isNull);
    });
  });
}
