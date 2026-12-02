import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/features/dashboard/vault_dashboard_controller.dart';

MountedContainer _vault(int volId) => MountedContainer(
      volId: volId,
      uri: 'file:///vault$volId.hc',
      displayName: 'Vault $volId',
      rootFiles: const [],
      mountedAt: DateTime(2026, 1, 1),
      totalSpace: 1000000,
      freeSpace: 500000,
      readOnly: false,
      containerFormat: 'veracrypt',
    );

ContainerRecord _record(
  int volId, {
  int autoCloseMins = 0,
  bool autoCloseNever = false,
  bool autoCloseImmediately = false,
  bool autoCloseScreenLockOnly = false,
}) =>
    ContainerRecord(
      uri: 'file:///vault$volId.hc',
      label: 'Vault $volId',
      autoCloseMins: autoCloseMins,
      autoCloseNever: autoCloseNever,
      autoCloseImmediately: autoCloseImmediately,
      autoCloseScreenLockOnly: autoCloseScreenLockOnly,
    );

/// Whether native may close the Flutter UI (Light mode) while vaults are
/// mounted, and what is pushed to native for it. This is the Dart half of
/// HeadlessUiPolicy.kt / ScreenOffLockPolicy.kt. The full policy matrix (with
/// explicit app-wide settings) is in auto_lock_coverage_test.dart; these tests
/// drive the controller itself, under the default app-wide settings.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.aeidolon.vaultexplorer/engine');
  late ProviderContainer container;
  late List<MethodCall> syncCalls;

  setUp(() {
    syncCalls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'syncBackgroundService':
          syncCalls.add(call);
          return null;
        case 'deleteSecure':
        case 'writeSecure':
          return true;
        case 'readSecure':
          return null;
        case 'getSpaceInfo':
          return [1000000, 500000];
        case 'hasAllFilesAccess':
          return true;
        case 'getActiveContainerSessions':
          return {'sessions': <Map<String, dynamic>>[]};
        default:
          return null;
      }
    });
    container = ProviderContainer();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    container.dispose();
  });

  Future<VaultDashboardController> controller() async {
    final c = container.read(vaultDashboardControllerProvider.notifier);
    await c.loadAll();
    return c;
  }

  group('allowsHeadlessUi', () {
    test('is true with nothing mounted: there is no lock to preserve', () async {
      // Regression: Light mode did nothing when the app was simply backgrounded,
      // because this used to answer false for an empty list.
      final c = await controller();
      expect(c.allowsHeadlessUi(), isTrue);
    });

    test('is true for a vault following the default app-wide policy', () async {
      // The default policy is "lock on screen lock, immediately": native locks the
      // vault on screen-off when there is no UI (see ScreenOffLockPolicy.kt).
      final c = await controller();
      c.onContainerMounted(_vault(1), record: _record(1));
      expect(c.allowsHeadlessUi(), isTrue);
    });

    test('is true when auto-close is set to never', () async {
      final c = await controller();
      c.onContainerMounted(_vault(1), record: _record(1, autoCloseNever: true));
      expect(c.allowsHeadlessUi(), isTrue);
    });

    test('is true when auto-close is a timer (backed by a native alarm)', () async {
      final c = await controller();
      c.onContainerMounted(_vault(1), record: _record(1, autoCloseMins: 5));
      c.cancelAutoClose(1);
      expect(c.allowsHeadlessUi(), isTrue);
    });

    test('is true when auto-close is immediately (handled natively)', () async {
      final c = await controller();
      c.onContainerMounted(_vault(1), record: _record(1, autoCloseImmediately: true));
      expect(c.allowsHeadlessUi(), isTrue);
    });

    test('is true for "screen lock only": native now handles the screen-off', () async {
      // Previously this refused, because only the live engine received the signal.
      final c = await controller();
      c.onContainerMounted(
        _vault(1),
        record: _record(1, autoCloseScreenLockOnly: true),
      );
      expect(c.allowsHeadlessUi(), isTrue);
    });

    test('is false when the vault has no known record', () async {
      final c = await controller();
      c.onContainerMounted(_vault(1));
      expect(c.allowsHeadlessUi(), isFalse);
    });

    test('one uncovered vault is enough to refuse, and locking it allows again', () async {
      final c = await controller();
      c.onContainerMounted(_vault(1), record: _record(1, autoCloseNever: true));
      c.onContainerMounted(_vault(2)); // no record: not known to be covered
      expect(c.allowsHeadlessUi(), isFalse);

      c.onContainerLocked(2);
      expect(c.allowsHeadlessUi(), isTrue);
    });
  });

  group('lockOnScreenOffUris', () {
    test('lists exactly the vaults Dart would lock immediately on a screen-off', () async {
      final c = await controller();
      c.onContainerMounted(_vault(1), record: _record(1, autoCloseNever: true)); // never: stays
      c.onContainerMounted(_vault(2), record: _record(2, autoCloseScreenLockOnly: true));
      c.onContainerMounted(_vault(3), record: _record(3)); // follows the immediate default
      c.onContainerMounted(_vault(4), record: _record(4, autoCloseMins: 5)); // timer: stays
      c.onContainerMounted(_vault(5), record: _record(5, autoCloseImmediately: true));

      c.cancelAutoClose(4);
      expect(
        c.lockOnScreenOffUris(),
        unorderedEquals([
          'file:///vault2.hc',
          'file:///vault3.hc',
          'file:///vault5.hc',
        ]),
      );
    });

    test('is empty with nothing mounted', () async {
      final c = await controller();
      expect(c.lockOnScreenOffUris(), isEmpty);
    });
  });

  group('what is pushed to native with syncBackgroundService', () {
    Future<Map<Object?, Object?>> lastSyncArguments() async {
      await pumpEventQueue();
      expect(syncCalls, isNotEmpty);
      return syncCalls.last.arguments as Map<Object?, Object?>;
    }

    test('sends allowHeadlessUi=false while a vault of unknown policy is mounted', () async {
      final c = await controller();
      c.onContainerMounted(_vault(1));
      expect((await lastSyncArguments())['allowHeadlessUi'], isFalse);
    });

    test('sends allowHeadlessUi=true once every mounted vault is covered', () async {
      final c = await controller();
      c.onContainerMounted(_vault(1), record: _record(1, autoCloseScreenLockOnly: true));
      expect((await lastSyncArguments())['allowHeadlessUi'], isTrue);
    });

    test('sends the screen-off list so native can lock those vaults without a UI', () async {
      final c = await controller();
      c.onContainerMounted(_vault(1), record: _record(1, autoCloseScreenLockOnly: true));
      c.onContainerMounted(_vault(2), record: _record(2, autoCloseNever: true));
      expect((await lastSyncArguments())['lockOnScreenOffUris'], ['file:///vault1.hc']);
    });

    test('sends a zero Light mode delay while the mode is off', () async {
      final c = await controller();
      c.onContainerMounted(_vault(1), record: _record(1, autoCloseNever: true));
      expect((await lastSyncArguments())['headlessReleaseDelayMs'], 0);
    });
  });
}
