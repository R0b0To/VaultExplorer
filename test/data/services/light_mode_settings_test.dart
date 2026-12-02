import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/vault_engine_events.dart';
import 'package:vaultexplorer/core/api/vault_lifecycle_api.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/vault_engine/channel_methods.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppSettings Light mode', () {
    test('is off by default, with a 5 minute delay ready', () {
      final settings = AppSettings();
      expect(settings.lightModeEnabled, isFalse);
      expect(settings.lightModeDelayMins, kDefaultLightModeDelayMins);
      expect(kDefaultLightModeDelayMins, 5);
    });

    test('the supported range is the duration picker range', () {
      expect(kMinLightModeDelayMins, 1);
      expect(kMaxLightModeDelayMins, 24 * 60);
    });

    test('copyWith changes each field independently', () {
      final base = AppSettings();

      final enabled = base.copyWith(lightModeEnabled: true);
      expect(enabled.lightModeEnabled, isTrue);
      expect(enabled.lightModeDelayMins, kDefaultLightModeDelayMins);

      final longer = enabled.copyWith(lightModeDelayMins: 30);
      expect(longer.lightModeEnabled, isTrue);
      expect(longer.lightModeDelayMins, 30);

      // The chosen delay is remembered while the mode is switched off.
      final off = longer.copyWith(lightModeEnabled: false);
      expect(off.lightModeEnabled, isFalse);
      expect(off.lightModeDelayMins, 30);
    });

    test('survives toJson -> fromJson', () {
      final original = AppSettings(
        lightModeEnabled: true,
        lightModeDelayMins: 15,
      );
      final restored = AppSettings.fromJson(original.toJson());
      expect(restored.lightModeEnabled, isTrue);
      expect(restored.lightModeDelayMins, 15);
    });

    test('settings saved before the feature existed load with the defaults', () {
      final restored = AppSettings.fromJson(<String, dynamic>{});
      expect(restored.lightModeEnabled, isFalse);
      expect(restored.lightModeDelayMins, kDefaultLightModeDelayMins);
    });

    test('a delay outside the supported range is clamped on import', () {
      AppSettings load(Object? delay) =>
          AppSettings.fromJson(<String, dynamic>{'lightModeDelayMins': delay});

      expect(load(0).lightModeDelayMins, kMinLightModeDelayMins);
      expect(load(-30).lightModeDelayMins, kMinLightModeDelayMins);
      expect(load(1000000).lightModeDelayMins, kMaxLightModeDelayMins);
      expect(load(60).lightModeDelayMins, 60);
      expect(load(kMaxLightModeDelayMins).lightModeDelayMins,
          kMaxLightModeDelayMins);
    });

    test('a numeric delay stored as a double still loads as an int', () {
      final restored = AppSettings.fromJson(<String, dynamic>{
        'lightModeDelayMins': 7.0,
      });
      expect(restored.lightModeDelayMins, 7);
    });

    test('is part of the behavior export, not the interface export', () {
      final settings = AppSettings(
        lightModeEnabled: true,
        lightModeDelayMins: 15,
      );
      final configuration = settings.configurationToJson();
      expect(configuration['lightModeEnabled'], isTrue);
      expect(configuration['lightModeDelayMins'], 15);

      final interface = settings.interfaceToJson();
      expect(interface.containsKey('lightModeEnabled'), isFalse);
      expect(interface.containsKey('lightModeDelayMins'), isFalse);
    });

    test('importing a configuration carries Light mode with it', () {
      final target = AppSettings();
      final source = AppSettings(
        lightModeEnabled: true,
        lightModeDelayMins: 15,
      );
      final merged = target.withConfigurationFrom(source);
      expect(merged.lightModeEnabled, isTrue);
      expect(merged.lightModeDelayMins, 15);

      // ...while importing an interface export leaves it alone.
      final untouched = source.withInterfaceFrom(AppSettings());
      expect(untouched.lightModeEnabled, isTrue);
      expect(untouched.lightModeDelayMins, 15);
    });
  });

  group('syncBackgroundService Light mode arguments', () {
    const channel = MethodChannel('com.aeidolon.vaultexplorer/engine');
    final log = <MethodCall>[];

    setUp(() {
      log.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            log.add(call);
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    VaultLifecycleApi api() => VaultLifecycleApi(channel, VaultEngineEvents());

    test('sends the delay and the headless verdict when given', () async {
      await api().syncBackgroundService(
        enabled: false,
        allowHeadlessUi: true,
        headlessReleaseDelayMs: 5 * 60 * 1000,
      );
      expect(log.single.method, ChannelMethods.syncBackgroundService);
      expect(log.single.arguments, {
        'enabled': false,
        'allowHeadlessUi': true,
        'headlessReleaseDelayMs': 300000,
      });
    });

    test('a delay of zero (Light mode off) is sent, not dropped', () async {
      await api().syncBackgroundService(
        enabled: true,
        headlessReleaseDelayMs: 0,
      );
      expect(log.single.arguments, {
        'enabled': true,
        'headlessReleaseDelayMs': 0,
      });
    });

    test('sends the screen-off list, including an empty one', () async {
      await api().syncBackgroundService(
        enabled: false,
        lockOnScreenOffUris: ['file:///a.hc', 'file:///b.hc'],
      );
      expect(log.single.arguments, {
        'enabled': false,
        'lockOnScreenOffUris': ['file:///a.hc', 'file:///b.hc'],
      });

      // An empty list means "lock nothing on screen-off" and must replace the old
      // list on the native side, so it has to be sent rather than dropped.
      log.clear();
      await api().syncBackgroundService(enabled: false, lockOnScreenOffUris: []);
      expect(log.single.arguments, {
        'enabled': false,
        'lockOnScreenOffUris': <String>[],
      });
    });

    test('omits both when absent so native keeps its last values', () async {
      await api().syncBackgroundService(enabled: true);
      expect(log.single.arguments, {'enabled': true});
    });
  });
}
