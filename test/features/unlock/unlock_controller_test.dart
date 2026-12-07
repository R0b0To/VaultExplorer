import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/vault_crypto_api.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/features/unlock/unlock_controller.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations_en.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.aeidolon.vaultexplorer/engine');
  late ProviderContainer container;

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'hasAllFilesAccess':
          return true;
        case 'warmContainer':
          return null;
        case 'documentExists':
          return true;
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

  group('UnlockController Tests', () {
    const params = UnlockParams(
      initialUri: 'file:///vault.hc',
      initialName: 'My Vault',
    );

    test('initializes with provided parameters and defaults', () {
      final state = container.read(unlockControllerProvider(params));

      expect(state.selectedUri, 'file:///vault.hc');
      expect(state.selectedName, 'My Vault');
      expect(state.remember, isTrue);
      expect(state.readOnly, isFalse);
      expect(state.protectHiddenVolume, isFalse);
    });

    test('toggles readOnly and updates hidden volume compatibility', () {
      final controller = container.read(unlockControllerProvider(params).notifier);

      controller.setProtectHiddenVolume(true);
      expect(container.read(unlockControllerProvider(params)).protectHiddenVolume, isTrue);

      // Setting read-only must automatically disable hidden volume protection
      controller.setReadOnly(true);
      expect(container.read(unlockControllerProvider(params)).readOnly, isTrue);
      expect(container.read(unlockControllerProvider(params)).protectHiddenVolume, isFalse);
    });

    test('initializes the session toggle from the persistent vault default', () async {
      const record = ContainerRecord(
        uri: 'file:///read-only-vault.hc',
        label: 'Read-only Vault',
        alwaysOpenReadOnly: true,
      );
      final localContainer = ProviderContainer(
        overrides: [
          containerRepositoryProvider.overrideWith(
            (ref) => _SingleRecordRepository(record),
          ),
        ],
      );
      addTearDown(localContainer.dispose);

      final localParams = UnlockParams(initialUri: record.uri);
      localContainer.listen(unlockControllerProvider(localParams), (_, _) {});
      for (var i = 0; i < 100; i++) {
        if (!localContainer.read(unlockControllerProvider(localParams)).loadingAuth) break;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }

      final controller = localContainer.read(unlockControllerProvider(localParams).notifier);
      expect(localContainer.read(unlockControllerProvider(localParams)).readOnly, isTrue);

      controller.setReadOnly(false);
      expect(localContainer.read(unlockControllerProvider(localParams)).readOnly, isFalse);
      // The per-unlock override is held only in UnlockState; the saved vault
      // preference remains the default for a future unlock.
      expect(record.alwaysOpenReadOnly, isTrue);
    });

    test('setSelectedVaultKind clears current selection and switches format', () {
      final controller = container.read(unlockControllerProvider(params).notifier);

      controller.setSelectedVaultKind('directory_vault');
      final state = container.read(unlockControllerProvider(params));

      expect(state.containerFormat, 'directory_vault');
      expect(state.isFolderVault, isTrue);
      expect(state.selectedUri, isNull);
      expect(state.selectedName, isNull);
    });

    test('removeKeyfile and removeHiddenKeyfile remove specific items', () {
      final controller = container.read(unlockControllerProvider(params).notifier);

      const k1 = (uri: 'content://k1', displayName: 'k1.key');
      const k2 = (uri: 'content://k2', displayName: 'k2.key');

      // Manipulate outer keyfiles
      controller.removeKeyfile(k1);
      expect(container.read(unlockControllerProvider(params)).keyfiles, isEmpty);

      controller.removeHiddenKeyfile(k2);
      expect(container.read(unlockControllerProvider(params)).hiddenKeyfiles, isEmpty);
    });

    test('initializes correctly when initialCompositeCarriers are provided', () {
      const compositeParams = UnlockParams(
        initialCompositeCarriers: [
          (uri: 'file:///carrier1.png', displayName: 'carrier1.png'),
          (uri: 'file:///carrier2.mp4', displayName: 'carrier2.mp4'),
        ],
        initialName: 'My Composite Vault',
      );

      final state = container.read(unlockControllerProvider(compositeParams));

      expect(state.isComposite, isTrue);
      expect(state.compositeCarrierUris, ['file:///carrier1.png', 'file:///carrier2.mp4']);
      expect(state.compositeCarrierCount, 2);
      expect(state.containerFormat, 'composite');
      expect(state.hasAdvancedSettings, isTrue);
      // Picker display names carry over so the carrier list is readable.
      expect(state.compositeCarriers.map((c) => c.displayName),
          ['carrier1.png', 'carrier2.mp4']);
    });

    test('carriers pre-selected via the shortcut can be edited like a normal pick', () {
      const compositeParams = UnlockParams(
        initialCompositeCarriers: [
          (uri: 'file:///carrier1.png', displayName: 'carrier1.png'),
          (uri: 'file:///carrier2.mp4', displayName: 'carrier2.mp4'),
        ],
        initialName: 'Composite Container (2 files)',
      );
      final controller =
          container.read(unlockControllerProvider(compositeParams).notifier);

      controller.removeCompositeCarrier('file:///carrier2.mp4');
      var state = container.read(unlockControllerProvider(compositeParams));
      expect(state.compositeCarrierUris, ['file:///carrier1.png']);
      expect(state.isComposite, isTrue);
      // Caller-supplied default name follows the edited carrier set.
      expect(state.selectedName, isNot('Composite Container (2 files)'));

      controller.removeCompositeCarrier('file:///carrier1.png');
      state = container.read(unlockControllerProvider(compositeParams));
      expect(state.isComposite, isFalse);
      expect(state.selectedUri, isNull);
    });

    test('initializes correctly when initialUri has composite scheme', () {
      const compositeUriParams = UnlockParams(
        initialUri: 'composite:abc123hash',
        initialName: 'Saved Composite Vault',
      );

      final state = container.read(unlockControllerProvider(compositeUriParams));

      expect(state.isComposite, isTrue);
      expect(state.containerFormat, 'composite');
      expect(state.hasAdvancedSettings, isTrue);
    });

    test('setCompositeCarriers updates carrier files, name, and format', () {
      final controller = container.read(unlockControllerProvider(params).notifier);

      controller.setCompositeCarriers([
        (uri: 'file:///img1.jpg', displayName: 'img1.jpg'),
        (uri: 'file:///img2.jpg', displayName: 'img2.jpg'),
        (uri: 'file:///img3.jpg', displayName: 'img3.jpg'),
      ]);
      final state = container.read(unlockControllerProvider(params));

      expect(state.isComposite, isTrue);
      expect(state.compositeCarrierCount, 3);
      expect(state.containerFormat, 'composite');
      expect(state.selectedName, 'Composite Container (3 files)');
    });

    test('clearSelection resets composite carriers and restores format', () {
      final controller = container.read(unlockControllerProvider(params).notifier);

      controller.setCompositeCarriers([
        (uri: 'file:///img1.jpg', displayName: 'img1.jpg'),
        (uri: 'file:///img2.jpg', displayName: 'img2.jpg'),
      ]);
      expect(container.read(unlockControllerProvider(params)).isComposite, isTrue);

      controller.clearSelection();
      final state = container.read(unlockControllerProvider(params));

      expect(state.compositeCarrierUris, isEmpty);
      expect(state.isComposite, isFalse);
      expect(state.selectedUri, isNull);
      expect(state.selectedName, isNull);
    });

    test('pickFile automatically recognizes multi-selection as composite container', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'pickCryptoFiles':
            return [
              {'uri': 'file:///img1.jpg', 'displayName': 'img1.jpg'},
              {'uri': 'file:///img2.jpg', 'displayName': 'img2.jpg'},
            ];
          case 'hasAllFilesAccess':
            return true;
          default:
            return null;
        }
      });

      const emptyParams = UnlockParams();
      final sub = container.listen(unlockControllerProvider(emptyParams), (_, _) {});
      final controller = container.read(unlockControllerProvider(emptyParams).notifier);
      await controller.pickFile(AppLocalizationsEn());

      final state = container.read(unlockControllerProvider(emptyParams));
      expect(state.isComposite, isTrue);
      expect(state.compositeCarrierCount, 2);
      expect(state.compositeCarrierUris, ['file:///img1.jpg', 'file:///img2.jpg']);
      expect(state.containerFormat, 'composite');
      sub.close();
    });

    test('pickFile automatically recognizes single carrier file via trailer', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'pickCryptoFiles':
            return [
              {'uri': 'file:///carrier.jpg', 'displayName': 'carrier.jpg'},
            ];
          case 'profileCarriers':
            return {
              'totalAllocatableBytes': 500000,
              'carriers': [
                {
                  'fileIndex': 0,
                  'path': 'file:///carrier.jpg',
                  'detectedFormat': 'composite_carrier',
                  'fileSize': 1000000,
                  'payloadOffset': 500000,
                  'allocatableBytes': 500000,
                  'tier': 2,
                }
              ],
            };
          case 'hasAllFilesAccess':
            return true;
          default:
            return null;
        }
      });

      const emptyParams = UnlockParams();
      final sub = container.listen(unlockControllerProvider(emptyParams), (_, _) {});
      final controller = container.read(unlockControllerProvider(emptyParams).notifier);
      await controller.pickFile(AppLocalizationsEn());

      final state = container.read(unlockControllerProvider(emptyParams));
      expect(state.isComposite, isTrue);
      expect(state.compositeCarrierCount, 1);
      expect(state.compositeCarrierUris, ['file:///carrier.jpg']);
      expect(state.containerFormat, 'composite');
      sub.close();
    });

    // Regression: pickFile used to go through pickCryptoFiles() without the
    // native side ever re-opening the picker as a folder picker for split
    // parts, so a split container picked without folder access could never
    // find its sibling parts. The opt-in flag is what makes native do that.
    test('pickFile asks native to request split-part folder access', () async {
      Object? pickArgs;
      var pickCalls = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'pickCryptoFiles':
            pickCalls++;
            pickArgs = call.arguments;
            return [
              {'uri': 'content://x/vault.001', 'displayName': 'vault.001'},
            ];
          case 'hasAllFilesAccess':
            return true;
          default:
            return null;
        }
      });

      const emptyParams = UnlockParams();
      final sub = container.listen(unlockControllerProvider(emptyParams), (_, _) {});
      final controller = container.read(unlockControllerProvider(emptyParams).notifier);
      await controller.pickFile(AppLocalizationsEn());

      expect(pickCalls, 1);
      expect(pickArgs, isA<Map>());
      expect((pickArgs as Map)['requestSplitFolderAccess'], isTrue);
      // The sheet picks a single document (composite sets are built by adding
      // carriers), so native must not ask for a multi-select picker.
      expect((pickArgs as Map)['allowMultiple'], isFalse);

      // The result is still just the one picked file, untouched by the
      // (native-only) follow-up prompt.
      final state = container.read(unlockControllerProvider(emptyParams));
      expect(state.selectedUri, 'content://x/vault.001');
      expect(state.selectedName, 'vault.001');
      expect(state.containerFormat, 'container');
      sub.close();
    });

    test('pickCryptoFiles does not request folder access unless asked to', () async {
      Object? pickArgs = 'unset';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'pickCryptoFiles') {
          pickArgs = call.arguments;
          return <Object?>[];
        }
        return null;
      });

      // The hash verifier, crypto tool and composite builder all call it
      // with no arguments and must never get a surprise folder prompt.
      await container.read(vaultLifecycleApiProvider).pickCryptoFiles();
      expect(pickArgs, isNull);
    });

    test('pickCryptoFiles only sends allowMultiple when it is turned off', () async {
      Object? pickArgs = 'unset';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'pickCryptoFiles') {
          pickArgs = call.arguments;
          return <Object?>[];
        }
        return null;
      });

      await container
          .read(vaultLifecycleApiProvider)
          .pickCryptoFiles(allowMultiple: false);
      expect((pickArgs as Map)['allowMultiple'], isFalse);
      expect((pickArgs as Map).containsKey('requestSplitFolderAccess'), isFalse);
    });
  });

  group('tryAppStorageVault', () {
    const vaultUri =
        'file:///data/user/0/com.aeidolon.vaultexplorer/files/vaults/a.hc';

    test('skips a vault that is already mounted without selecting it', () async {
      const mountedParams = UnlockParams(mountedUris: [vaultUri]);
      container.listen(unlockControllerProvider(mountedParams), (_, _) {});
      final controller = container.read(
        unlockControllerProvider(mountedParams).notifier,
      );

      final opened = await controller.tryAppStorageVault(
        uri: vaultUri,
        name: 'a.hc',
        folderFormat: null,
        password: 'pw',
        l10n: AppLocalizationsEn(),
      );

      expect(opened, isFalse);
      expect(
        container.read(unlockControllerProvider(mountedParams)).selectedUri,
        isNull,
      );
    });

    test('never opens a raw disk image with whatever password was typed', () async {
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        switch (call.method) {
          case 'hasAllFilesAccess':
            return true;
          case 'probeContainerFormat':
            return 'plain';
          default:
            return null;
        }
      });
      const searchParams = UnlockParams();
      container.listen(unlockControllerProvider(searchParams), (_, _) {});
      final controller = container.read(
        unlockControllerProvider(searchParams).notifier,
      );

      final opened = await controller.tryAppStorageVault(
        uri: vaultUri,
        name: 'a.hc',
        folderFormat: null,
        password: 'anything',
        l10n: AppLocalizationsEn(),
      );

      expect(opened, isFalse);
      expect(calls, contains('probeContainerFormat'));
      expect(calls, isNot(contains('unlockContainer')));
    });

    group('format probe vs. the saved format', () {
      // Opening a saved vault starts the format probe and the read of its saved
      // record side by side. The first probe after a cold start is slow (it
      // loads the native library), so it can answer after the record has been
      // applied. [probeAnswer] stands in for that: the probe stays pending
      // until the test completes it.
      Future<ProviderContainer> openSavedVault(
        ContainerRecord record,
        Completer<String> probeAnswer,
      ) async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'hasAllFilesAccess':
              return true;
            case 'documentExists':
              return true;
            case 'probeContainerFormat':
              return probeAnswer.future;
            default:
              return null;
          }
        });
        final local = ProviderContainer(
          overrides: [
            containerRepositoryProvider.overrideWith(
              (ref) => _SingleRecordRepository(record),
            ),
          ],
        );
        addTearDown(local.dispose);
        final p = UnlockParams(initialUri: record.uri, initialName: record.label);
        local.listen(unlockControllerProvider(p), (_, _) {});
        for (var i = 0; i < 100; i++) {
          if (!local.read(unlockControllerProvider(p)).loadingAuth) break;
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        return local;
      }

      for (final format in ['cryptomator', 'gocryptfs', 'cryfs']) {
        test('a late probe answer does not turn a saved $format vault into VeraCrypt', () async {
          final record = ContainerRecord(
            uri: 'file:///data/user/0/app/files/vaults/$format',
            label: format,
            containerFormat: format,
          );
          final probeAnswer = Completer<String>();
          final local = await openSavedVault(record, probeAnswer);
          final p = UnlockParams(initialUri: record.uri, initialName: record.label);

          // The saved format is in place and the probe is still out.
          expect(local.read(unlockControllerProvider(p)).containerFormat, format);

          // The engine has no header to read in a folder and falls back to
          // "veracrypt" for what it cannot recognise.
          probeAnswer.complete('veracrypt');
          await Future<void>.delayed(const Duration(milliseconds: 50));

          final state = local.read(unlockControllerProvider(p));
          expect(state.containerFormat, format);
          expect(state.isFolderVault, isTrue);
          expect(state.isVeraCrypt, isFalse);
          expect(state.checkingContainer, isFalse);
        });
      }

      test('still adopts the probe answer for a single-file container', () async {
        final record = ContainerRecord(
          uri: 'file:///data/user/0/app/files/vaults/disk.img',
          label: 'disk',
          containerFormat: 'veracrypt',
        );
        final probeAnswer = Completer<String>();
        final local = await openSavedVault(record, probeAnswer);
        final p = UnlockParams(initialUri: record.uri, initialName: record.label);

        probeAnswer.complete('luks2');
        await Future<void>.delayed(const Duration(milliseconds: 50));

        final state = local.read(unlockControllerProvider(p));
        expect(state.containerFormat, 'luks2');
        expect(state.checkingContainer, isFalse);
      });
    });

    test('loads saved documentProvider & mountTarget as session override without mutating record', () async {
      const record = ContainerRecord(
        uri: 'file:///mount-vault.hc',
        label: 'Mounted Vault',
        documentProvider: true,
        mountLocationMode: DesktopMountMode.driveLetter,
        mountDriveLetter: 'M',
      );
      final localContainer = ProviderContainer(
        overrides: [
          containerRepositoryProvider.overrideWith(
            (ref) => _SingleRecordRepository(record),
          ),
        ],
      );
      addTearDown(localContainer.dispose);

      final localParams = UnlockParams(initialUri: record.uri);
      localContainer.listen(unlockControllerProvider(localParams), (_, _) {});
      for (var i = 0; i < 100; i++) {
        if (!localContainer.read(unlockControllerProvider(localParams)).loadingAuth) break;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }

      final stateBefore = localContainer.read(unlockControllerProvider(localParams));
      expect(stateBefore.documentProvider, isTrue);
      expect(stateBefore.mountLocationMode, DesktopMountMode.driveLetter);
      expect(stateBefore.mountDriveLetter, 'M');

      final notifier = localContainer.read(unlockControllerProvider(localParams).notifier);
      notifier.setDocumentProvider(false);
      notifier.setMountTarget(
        const DesktopMountTarget(
          mode: DesktopMountMode.folder,
          folder: '/tmp/session-only',
        ),
      );

      final stateAfter = localContainer.read(unlockControllerProvider(localParams));
      expect(stateAfter.documentProvider, isFalse);
      expect(stateAfter.mountLocationMode, DesktopMountMode.folder);
      expect(stateAfter.mountFolder, '/tmp/session-only');
      expect(record.documentProvider, isTrue);
      expect(record.mountLocationMode, DesktopMountMode.driveLetter);
    });
  });
}

class _SingleRecordRepository extends ContainerRepository {
  _SingleRecordRepository(this.record)
    : super.withCryptoApi(_NoopVaultCryptoApi());

  final ContainerRecord record;

  @override
  Future<Map<String, ContainerRecord>> loadAll() async => {record.uri: record};
}

class _NoopVaultCryptoApi implements VaultCryptoApi {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
