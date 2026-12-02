import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/vault_engine_events.dart';
import 'package:vaultexplorer/core/api/vault_lifecycle_api.dart';
import 'package:vaultexplorer/data/models/light_mode_status.dart';
import 'package:vaultexplorer/data/services/vault_engine/channel_methods.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LightModeBlocker.fromCode', () {
    test('maps the codes native sends', () {
      expect(LightModeBlocker.fromCode('screen_lock_policy'),
          LightModeBlocker.screenLockPolicy);
      expect(LightModeBlocker.fromCode('keep_running_off'),
          LightModeBlocker.keepRunningOff);
      expect(LightModeBlocker.fromCode('usb_vault'), LightModeBlocker.usbVault);
      expect(LightModeBlocker.fromCode('busy'), LightModeBlocker.busy);
    });

    test('unknown codes (a newer or older native build) are ignored', () {
      expect(LightModeBlocker.fromCode('something_new'), isNull);
      expect(LightModeBlocker.fromCode(''), isNull);
    });
  });

  group('LightModeStatus.fromMap', () {
    test('null (platform without the method) means not enabled', () {
      final status = LightModeStatus.fromMap(null);
      expect(status.enabled, isFalse);
      expect(status.blockers, isEmpty);
      expect(status.isReady, isFalse);
    });

    test('an enabled status with no blockers is ready', () {
      final status = LightModeStatus.fromMap({'enabled': true, 'blockers': []});
      expect(status.isReady, isTrue);
      expect(status.primaryBlocker, isNull);
    });

    test('keeps blocker order, drops unknown codes and duplicates', () {
      final status = LightModeStatus.fromMap({
        'enabled': true,
        'blockers': ['keep_running_off', 'bogus', 'busy', 'keep_running_off', 7, null],
      });
      expect(status.blockers, [LightModeBlocker.keepRunningOff, LightModeBlocker.busy]);
      expect(status.primaryBlocker, LightModeBlocker.keepRunningOff);
      expect(status.isReady, isFalse);
    });

    test('a malformed blockers value is treated as none', () {
      final status = LightModeStatus.fromMap({'enabled': true, 'blockers': 'busy'});
      expect(status.blockers, isEmpty);
    });

    test('only an explicit true counts as enabled', () {
      expect(LightModeStatus.fromMap({'enabled': 1}).enabled, isFalse);
      expect(LightModeStatus.fromMap({}).enabled, isFalse);
      expect(LightModeStatus.fromMap({'enabled': true}).enabled, isTrue);
    });
  });

  group('LightModeStatus.withDartVerdict', () {
    const readyFromNative = LightModeStatus(enabled: true);

    test('adds the lock-policy blocker first when Dart says a mounted vault needs the UI', () {
      final status = const LightModeStatus(
        enabled: true,
        blockers: [LightModeBlocker.keepRunningOff],
      ).withDartVerdict(hasMountedVaults: true, allowsHeadlessUi: false);
      expect(status.blockers, [
        LightModeBlocker.screenLockPolicy,
        LightModeBlocker.keepRunningOff,
      ]);
    });

    test("replaces native's possibly stale copy of that blocker with Dart's live answer", () {
      // Native still holds the old verdict (the user just changed the policy), Dart knows better.
      const stale = LightModeStatus(
        enabled: true,
        blockers: [LightModeBlocker.screenLockPolicy],
      );
      final fixed = stale.withDartVerdict(hasMountedVaults: true, allowsHeadlessUi: true);
      expect(fixed.blockers, isEmpty);
      expect(fixed.isReady, isTrue);
    });

    test('never reports the lock-policy blocker when nothing is mounted', () {
      const stale = LightModeStatus(
        enabled: true,
        blockers: [LightModeBlocker.screenLockPolicy],
      );
      final fixed = stale.withDartVerdict(hasMountedVaults: false, allowsHeadlessUi: false);
      expect(fixed.blockers, isEmpty);
    });

    test('leaves every other blocker alone and in order', () {
      final status = const LightModeStatus(
        enabled: true,
        blockers: [LightModeBlocker.usbVault, LightModeBlocker.busy],
      ).withDartVerdict(hasMountedVaults: true, allowsHeadlessUi: true);
      expect(status.blockers, [LightModeBlocker.usbVault, LightModeBlocker.busy]);
    });

    test('preserves whether native has the setting', () {
      expect(
        const LightModeStatus(enabled: false)
            .withDartVerdict(hasMountedVaults: true, allowsHeadlessUi: false)
            .enabled,
        isFalse,
      );
      expect(
        readyFromNative
            .withDartVerdict(hasMountedVaults: false, allowsHeadlessUi: true)
            .isReady,
        isTrue,
      );
    });
  });

  group('VaultLifecycleApi.getLightModeStatus', () {
    const channel = MethodChannel('com.aeidolon.vaultexplorer/engine');
    final calls = <String>[];
    Object? Function() reply = () => null;

    setUp(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        calls.add(call.method);
        return reply();
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    VaultLifecycleApi api() => VaultLifecycleApi(channel, VaultEngineEvents());

    test('parses the native reply', () async {
      reply = () => <String, Object?>{
            'enabled': true,
            'blockers': ['screen_lock_policy', 'busy'],
          };
      final status = await api().getLightModeStatus();
      expect(calls, [ChannelMethods.getLightModeStatus]);
      expect(status.enabled, isTrue);
      expect(status.blockers, [LightModeBlocker.screenLockPolicy, LightModeBlocker.busy]);
    });

    test('a missing reply means not enabled', () async {
      reply = () => null;
      final status = await api().getLightModeStatus();
      expect(status.enabled, isFalse);
      expect(status.blockers, isEmpty);
    });

    test('a platform error is swallowed and reported as not enabled', () async {
      reply = () => throw PlatformException(code: 'unavailable');
      final status = await api().getLightModeStatus();
      expect(status.enabled, isFalse);
    });
  });
}
