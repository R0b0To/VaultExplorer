import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/services/device_capability_service.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const mb = 1024 * 1024;

  group('AppSettings memoryProfile', () {
    test('defaults to auto, which keeps the previous hardware-derived sizing', () {
      expect(AppSettings().memoryProfile, kMemoryProfileAuto);
      expect(AppSettings.fromJson(<String, dynamic>{}).memoryProfile,
          kMemoryProfileAuto);
    });

    test('copyWith and JSON round-trip keep the chosen profile', () {
      for (final profile in kMemoryProfiles) {
        final settings = AppSettings().copyWith(memoryProfile: profile);
        expect(settings.memoryProfile, profile);
        expect(AppSettings.fromJson(settings.toJson()).memoryProfile, profile);
      }
    });

    test('an unknown or malformed stored value falls back to auto', () {
      for (final raw in <Object?>['ultra', '', 'LOW', 7, null, true]) {
        expect(
          AppSettings.fromJson(<String, dynamic>{'memoryProfile': raw})
              .memoryProfile,
          kMemoryProfileAuto,
          reason: 'raw value: $raw',
        );
      }
    });

    test('belongs to the behavior export, not the interface export', () {
      final settings = AppSettings(memoryProfile: kMemoryProfileLow);
      expect(settings.configurationToJson()['memoryProfile'], kMemoryProfileLow);
      expect(settings.interfaceToJson().containsKey('memoryProfile'), isFalse);

      final merged = AppSettings().withConfigurationFrom(settings);
      expect(merged.memoryProfile, kMemoryProfileLow);
    });
  });

  group('DeviceCapabilityService.resolveTier', () {
    test('an explicit profile wins over what was detected', () {
      expect(DeviceCapabilityService.resolveTier(kMemoryProfileLow, 'HIGH'), 'LOW');
      expect(DeviceCapabilityService.resolveTier(kMemoryProfileBalanced, 'LOW'),
          'MEDIUM');
      expect(DeviceCapabilityService.resolveTier(kMemoryProfileHigh, 'LOW'), 'HIGH');
    });

    test('an explicit profile applies even when detection failed', () {
      expect(DeviceCapabilityService.resolveTier(kMemoryProfileLow, null), 'LOW');
    });

    test('auto follows the detected tier, and waits if there is none yet', () {
      expect(DeviceCapabilityService.resolveTier(kMemoryProfileAuto, 'HIGH'), 'HIGH');
      expect(DeviceCapabilityService.resolveTier(kMemoryProfileAuto, 'low'), 'LOW');
      expect(DeviceCapabilityService.resolveTier(kMemoryProfileAuto, null), isNull);
    });
  });

  group('DeviceCapabilityService.setProfile', () {
    test('resizes the live image cache as the profile changes', () {
      final cache = PaintingBinding.instance.imageCache;
      final defaultBytes = cache.maximumSizeBytes;
      final defaultCount = cache.maximumSize;

      DeviceCapabilityService.setProfile(kMemoryProfileLow);
      expect(DeviceCapabilityService.appliedTier, 'LOW');
      expect(cache.maximumSizeBytes, 64 * mb);
      expect(cache.maximumSize, 1000);

      DeviceCapabilityService.setProfile(kMemoryProfileHigh);
      expect(DeviceCapabilityService.appliedTier, 'HIGH');
      expect(cache.maximumSizeBytes, 256 * mb);
      expect(cache.maximumSize, 1500);

      // Switching back down must not keep HIGH's larger entry count.
      DeviceCapabilityService.setProfile(kMemoryProfileBalanced);
      expect(DeviceCapabilityService.appliedTier, 'MEDIUM');
      expect(cache.maximumSizeBytes, 128 * mb);
      expect(cache.maximumSize, 1000);

      // Auto with nothing detected leaves the current sizing alone.
      DeviceCapabilityService.setProfile(kMemoryProfileAuto);
      expect(DeviceCapabilityService.appliedTier, 'MEDIUM');
      expect(cache.maximumSizeBytes, 128 * mb);

      expect(defaultBytes, isNot(64 * mb)); // the test really changed something
      expect(defaultCount, 1000);
    });

    test('an unknown profile string is treated as auto', () {
      DeviceCapabilityService.setProfile(kMemoryProfileLow);
      DeviceCapabilityService.setProfile('nonsense');
      // Auto with no detected tier: nothing new is applied, LOW stays in effect.
      expect(DeviceCapabilityService.appliedTier, 'LOW');
    });
  });
}
