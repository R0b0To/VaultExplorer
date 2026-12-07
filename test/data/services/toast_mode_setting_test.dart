import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/data/models/toast_mode.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';

// The "Pop-up messages" preference: everything by default, saved across
// launches, and carried with the interface half of a settings export. What each
// choice hides is covered in test/core/widgets/feedback/app_toast_test.dart.
void main() {
  const key = 'toastMode';

  group('ToastMode', () {
    test('round-trips through JSON', () {
      for (final mode in ToastMode.values) {
        expect(ToastMode.fromJson(mode.toJson()), mode);
      }
    });

    test('unknown or missing values mean all', () {
      expect(ToastMode.fromJson(null), ToastMode.all);
      expect(ToastMode.fromJson('loud'), ToastMode.all);
      expect(ToastMode.fromJson(3), ToastMode.all);
    });
  });

  group('AppSettings.toastMode', () {
    test('is all by default', () {
      expect(AppSettings().toastMode, ToastMode.all);
    });

    test('an older settings file without it reads as all', () {
      final stored = AppSettings().toJson()..remove(key);

      expect(AppSettings.fromJson(stored).toastMode, ToastMode.all);
      expect(AppSettings.fromJson({}).toastMode, ToastMode.all);
    });

    test('is saved and read back', () {
      for (final mode in ToastMode.values) {
        final restored = AppSettings.fromJson(
          AppSettings(toastMode: mode).toJson(),
        );
        expect(restored.toastMode, mode);
      }
    });

    test('copyWith changes only it', () {
      final base = AppSettings(appBarAtBottom: true, autoLockMins: 3);

      final off = base.copyWith(toastMode: ToastMode.off);
      expect(off.toastMode, ToastMode.off);
      expect(off.appBarAtBottom, isTrue);
      expect(off.autoLockMins, 3);

      // Changing something else must not reset it.
      expect(off.copyWith(autoLockMins: 9).toastMode, ToastMode.off);
    });

    test('travels with the interface export, not configuration or skins', () {
      final settings = AppSettings(toastMode: ToastMode.problemsOnly);

      expect(settings.interfaceToJson()[key], 'problemsOnly');
      expect(settings.configurationToJson(), isNot(contains(key)));
      expect(settings.skinsToJson(), isNot(contains(key)));
      expect(settings.toJson()[key], 'problemsOnly');
    });

    test('an interface import applies it and a configuration import does not', () {
      final source = AppSettings(toastMode: ToastMode.off);
      final target = AppSettings();

      expect(target.withInterfaceFrom(source).toastMode, ToastMode.off);
      expect(target.withConfigurationFrom(source).toastMode, ToastMode.all);
    });
  });
}
