import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';

void main() {
  group('AppSettings mount location', () {
    test('defaults to automatic', () {
      final settings = AppSettings();
      expect(settings.mountDriveLetter, isNull);
      expect(settings.mountFolder, isNull);
      final fromEmpty = AppSettings.fromJson(<String, dynamic>{});
      expect(fromEmpty.mountDriveLetter, isNull);
      expect(fromEmpty.mountFolder, isNull);
    });

    test('copyWith and JSON round-trip keep the choice', () {
      final settings = AppSettings().copyWith(
        mountDriveLetter: 'M',
        mountFolder: '/srv/vault-mounts',
      );
      final back = AppSettings.fromJson(settings.toJson());
      expect(back.mountDriveLetter, 'M');
      expect(back.mountFolder, '/srv/vault-mounts');
    });

    test('copyWith can put either one back to automatic', () {
      final chosen = AppSettings(mountDriveLetter: 'M', mountFolder: '/x');

      expect(chosen.copyWith(clearMountDriveLetter: true).mountDriveLetter, isNull);
      expect(chosen.copyWith(clearMountDriveLetter: true).mountFolder, '/x');
      expect(chosen.copyWith(clearMountFolder: true).mountFolder, isNull);
      expect(chosen.copyWith(clearMountFolder: true).mountDriveLetter, 'M');
      // Not mentioning them leaves them alone.
      expect(chosen.copyWith(videoAutoPlay: false).mountDriveLetter, 'M');
    });

    test('a malformed stored value means automatic', () {
      for (final raw in <Object?>[7, true, <String>['M'], null]) {
        final settings = AppSettings.fromJson(<String, dynamic>{
          'mountDriveLetter': raw,
          'mountFolder': raw,
        });
        expect(settings.mountDriveLetter, isNull, reason: 'raw value: $raw');
        expect(settings.mountFolder, isNull, reason: 'raw value: $raw');
      }
    });

    test('belongs to the behavior export, not the interface export', () {
      final settings = AppSettings(mountDriveLetter: 'M', mountFolder: '/x');
      expect(settings.configurationToJson()['mountDriveLetter'], 'M');
      expect(settings.configurationToJson()['mountFolder'], '/x');
      expect(settings.interfaceToJson().containsKey('mountDriveLetter'), isFalse);
      expect(settings.interfaceToJson().containsKey('mountFolder'), isFalse);
    });

    test('importing a configuration copies the choice, including "automatic"', () {
      final chosen = AppSettings(mountDriveLetter: 'M', mountFolder: '/x');

      final copied = AppSettings().withConfigurationFrom(chosen);
      expect(copied.mountDriveLetter, 'M');
      expect(copied.mountFolder, '/x');

      // A backup made with "automatic" clears a choice made on this device.
      final cleared = chosen.withConfigurationFrom(AppSettings());
      expect(cleared.mountDriveLetter, isNull);
      expect(cleared.mountFolder, isNull);
    });
  });
}
