import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/vault_crypto_api.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/core/api/vault_lifecycle_api.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/widgets/inputs/auto_lock_duration_options.dart'
    show kImmediateAutoLockDuration, kInheritAutoLockDuration, kScreenLockOnlyAutoLockDuration;
import 'package:vaultexplorer/data/models/thumbnail_cache_mode.dart';
import 'package:vaultexplorer/data/models/thumbnail_quality.dart';
import 'package:vaultexplorer/data/services/app_secure_storage.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/features/dashboard/widgets/container_config_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  group('ContainerConfigController Tests', () {
    const params = ContainerConfigParams(
      uri: 'file:///vault.hc',
      currentLabel: 'My Vault',
      containerFormat: 'veracrypt',
    );
    final provider = containerConfigControllerProvider(params);

    test('initializes with default container configuration parameters', () {
      final state = container.read(provider);

      expect(state.label, 'My Vault');
      expect(state.unlockMethod, ContainerUnlockMethod.password);
      // A never-configured container defaults to "App Default", not "Never"
      // -- it must stay subject to the app-wide lock-all sweep.
      expect(state.autoCloseMins, kInheritAutoLockDuration);
      expect(state.documentProvider, isFalse);
      expect(state.alwaysOpenReadOnly, isFalse);
      expect(state.cacheDerivedKey, isFalse);
      expect(state.cipherId, 255);
      expect(state.hashId, 255);
    });

    test('setUnlockMethod switches unlock mode', () {
      final controller = container.read(provider.notifier);

      controller.setUnlockMethod(ContainerUnlockMethod.pin);
      expect(container.read(provider).unlockMethod, ContainerUnlockMethod.pin);

      controller.setUnlockMethod(ContainerUnlockMethod.biometrics);
      expect(container.read(provider).unlockMethod, ContainerUnlockMethod.biometrics);
    });

    test('configuration mutators update respective parameters', () {
      final controller = container.read(provider.notifier);

      controller.setAutoCloseMins(15);
      expect(container.read(provider).autoCloseMins, 15);

      controller.setDocumentProvider(true);
      expect(container.read(provider).documentProvider, isTrue);

      controller.setAlwaysOpenReadOnly(true);
      expect(container.read(provider).alwaysOpenReadOnly, isTrue);
      expect(container.read(provider).isModified('', 'My Vault'), isTrue);

      controller.setThumbnailCacheMode(ThumbnailCacheMode.inContainer);
      expect(container.read(provider).thumbnailCacheMode, ThumbnailCacheMode.inContainer);

      controller.setThumbnailQuality(const ThumbnailQuality(quality: 90, size: 280));
      expect(container.read(provider).thumbnailQuality?.quality, 90);

      controller.setCacheDerivedKey(true);
      expect(container.read(provider).cacheDerivedKey, isTrue);
    });

    test('canSave returns false when required PIN or pattern hash is missing', () {
      final controller = container.read(provider.notifier);

      controller.setUnlockMethod(ContainerUnlockMethod.pin);
      controller.setPinHash(null);
      expect(container.read(provider).canSave('password123'), isFalse);

      controller.setPinHash('salt:hash');
      expect(container.read(provider).canSave('password123'), isTrue);

      controller.setUnlockMethod(ContainerUnlockMethod.pattern);
      controller.setPatternHash(null);
      expect(container.read(provider).canSave('password123'), isFalse);

      controller.setPatternHash('salt:hash');
      expect(container.read(provider).canSave('password123'), isTrue);
    });

    test('saveContainer preserves compositeCarriers and read-only default', () async {
      final fakeRepo = _FakeContainerRepo();
      final fakeStorage = _FakeAppSecureStorage();
      final fakeLifecycle = _FakeVaultLifecycleApi();
      final localContainer = ProviderContainer(
        overrides: [
          containerRepositoryProvider.overrideWith((ref) => fakeRepo),
          appSecureStorageProvider.overrideWith((ref) => fakeStorage),
          vaultLifecycleApiProvider.overrideWith((ref) => fakeLifecycle),
        ],
      );
      addTearDown(localContainer.dispose);

      final controller = localContainer.read(provider.notifier);
      controller.setAlwaysOpenReadOnly(true);

      const existingRecord = ContainerRecord(
        uri: 'composite:test123hash',
        label: 'My Composite Vault',
        compositeCarriers: [
          {'uri': 'file:///carrier1.jpg', 'name': 'carrier1.jpg'},
          {'uri': 'file:///carrier2.png', 'name': 'carrier2.png'},
        ],
      );

      final saved = await controller.saveContainer(
        passwordText: 'secret',
        labelText: 'Renamed Composite Vault',
        existingRecord: existingRecord,
      );

      expect(saved, isNotNull);
      expect(saved!.compositeCarriers, [
        {'uri': 'file:///carrier1.jpg', 'name': 'carrier1.jpg'},
        {'uri': 'file:///carrier2.png', 'name': 'carrier2.png'},
      ]);
      expect(saved.alwaysOpenReadOnly, isTrue);
    });
  });

  group('Cryptomator key-file backup switch', () {
    const cryptomatorParams = ContainerConfigParams(
      uri: 'content://tree/vault',
      currentLabel: 'My Vault',
      containerFormat: 'cryptomator',
    );
    const veracryptParams = ContainerConfigParams(
      uri: 'file:///vault.hc',
      currentLabel: 'My Vault',
      containerFormat: 'veracrypt',
    );

    late _BackupFlagLifecycleApi lifecycle;
    late ProviderContainer localContainer;

    setUp(() {
      lifecycle = _BackupFlagLifecycleApi();
      localContainer = ProviderContainer(
        overrides: [
          containerRepositoryProvider.overrideWith((ref) => _FakeContainerRepo()),
          appSecureStorageProvider.overrideWith((ref) => _FakeAppSecureStorage()),
          vaultLifecycleApiProvider.overrideWith((ref) => lifecycle),
        ],
      );
      addTearDown(localContainer.dispose);
    });

    Future<void> initFromRecord(ContainerConfigParams params) async {
      final provider = containerConfigControllerProvider(params);
      localContainer.listen(provider, (_, _) {});
      localContainer.read(provider.notifier).initializeFromRecord(
            rec: ContainerRecord(uri: params.uri, label: 'My Vault', containerFormat: params.containerFormat),
            appSettings: null,
            mountedContainer: null,
          );
      for (var i = 0; i < 500; i++) {
        if (!localContainer.read(provider).loadingPassword) return;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      fail('controller never finished loading');
    }

    // The probe runs after the sheet is usable (it must not delay it), so give it a moment to land.
    Future<void> untilFormatIs(CryptomatorVaultFormat expected) async {
      final provider = containerConfigControllerProvider(cryptomatorParams);
      for (var i = 0; i < 500; i++) {
        if (localContainer.read(provider).cryptomatorFormat == expected) return;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      fail('probe result never arrived');
    }

    Future<void> save(ContainerConfigParams params) => localContainer
        .read(containerConfigControllerProvider(params).notifier)
        .saveContainer(
          passwordText: '',
          labelText: 'My Vault',
          existingRecord: ContainerRecord(uri: params.uri, label: 'My Vault', containerFormat: params.containerFormat),
        );

    test('defaults to on and is unmodified before any change', () {
      final state = localContainer.read(containerConfigControllerProvider(cryptomatorParams));
      expect(state.backupKeyFiles, isTrue);
      expect(state.initialBackupKeyFiles, isTrue);
      expect(state.isModified('', 'My Vault'), isFalse);
    });

    test('loads the stored value for a Cryptomator vault', () async {
      lifecycle.stored = false;
      await initFromRecord(cryptomatorParams);

      final state = localContainer.read(containerConfigControllerProvider(cryptomatorParams));
      expect(state.backupKeyFiles, isFalse);
      expect(state.initialBackupKeyFiles, isFalse);
      expect(state.isModified('', 'My Vault'), isFalse);
      expect(lifecycle.getCalls, ['content://tree/vault']);
    });

    test('toggling marks the settings as modified', () async {
      await initFromRecord(cryptomatorParams);
      final provider = containerConfigControllerProvider(cryptomatorParams);

      localContainer.read(provider.notifier).setBackupKeyFiles(false);
      expect(localContainer.read(provider).isModified('', 'My Vault'), isTrue);

      localContainer.read(provider.notifier).setBackupKeyFiles(true);
      expect(localContainer.read(provider).isModified('', 'My Vault'), isFalse);
    });

    test('save calls the setter once with the new value', () async {
      await initFromRecord(cryptomatorParams);
      localContainer
          .read(containerConfigControllerProvider(cryptomatorParams).notifier)
          .setBackupKeyFiles(false);

      await save(cryptomatorParams);

      expect(lifecycle.setCalls, [('content://tree/vault', false)]);
      expect(
        localContainer.read(containerConfigControllerProvider(cryptomatorParams)).initialBackupKeyFiles,
        isFalse,
      );
    });

    test('save does not call the setter when the switch was not touched', () async {
      await initFromRecord(cryptomatorParams);
      await save(cryptomatorParams);
      expect(lifecycle.setCalls, isEmpty);
    });

    test('init probes a Cryptomator vault and exposes the format', () async {
      lifecycle.probeResult = CryptomatorVaultFormat.legacy7;
      await initFromRecord(cryptomatorParams);
      await untilFormatIs(CryptomatorVaultFormat.legacy7);

      expect(lifecycle.probeCalls, ['content://tree/vault']);
      // the probe is information, not a setting: it never makes the sheet "modified"
      expect(
        localContainer
            .read(containerConfigControllerProvider(cryptomatorParams))
            .isModified('', 'My Vault'),
        isFalse,
      );
    });

    test('refreshCryptomatorFormat re-reads the probe (row disappears after an upgrade)', () async {
      lifecycle.probeResult = CryptomatorVaultFormat.legacy7;
      await initFromRecord(cryptomatorParams);
      await untilFormatIs(CryptomatorVaultFormat.legacy7);

      lifecycle.probeResult = CryptomatorVaultFormat.current;
      await localContainer
          .read(containerConfigControllerProvider(cryptomatorParams).notifier)
          .refreshCryptomatorFormat();

      expect(
        localContainer.read(containerConfigControllerProvider(cryptomatorParams)).cryptomatorFormat,
        CryptomatorVaultFormat.current,
      );
    });

    test('other formats never probe', () async {
      await initFromRecord(veracryptParams);
      await localContainer
          .read(containerConfigControllerProvider(veracryptParams).notifier)
          .refreshCryptomatorFormat();

      expect(lifecycle.probeCalls, isEmpty);
      expect(
        localContainer.read(containerConfigControllerProvider(veracryptParams)).cryptomatorFormat,
        CryptomatorVaultFormat.unknown,
      );
    });

    test('other formats never read or write the flag', () async {
      await initFromRecord(veracryptParams);
      final provider = containerConfigControllerProvider(veracryptParams);
      localContainer.read(provider.notifier).setBackupKeyFiles(false);

      await save(veracryptParams);

      expect(lifecycle.getCalls, isEmpty);
      expect(lifecycle.setCalls, isEmpty);
    });
  });

  group('Thumbnail settings inheritance', () {
    const params = ContainerConfigParams(
      uri: 'file:///vault.hc',
      currentLabel: 'My Vault',
      containerFormat: 'veracrypt',
    );
    final provider = containerConfigControllerProvider(params);

    late ProviderContainer localContainer;

    setUp(() {
      localContainer = ProviderContainer(
        overrides: [
          containerRepositoryProvider.overrideWith((ref) => _FakeContainerRepo()),
          appSecureStorageProvider.overrideWith((ref) => _FakeAppSecureStorage()),
          vaultLifecycleApiProvider.overrideWith((ref) => _FakeVaultLifecycleApi()),
        ],
      );
      localContainer.listen(provider, (_, _) {});
      addTearDown(localContainer.dispose);
    });

    Future<void> initFromRecord(ContainerRecord? record) async {
      localContainer.read(provider.notifier).initializeFromRecord(
            rec: record,
            appSettings: null,
            mountedContainer: null,
          );
      for (var i = 0; i < 500; i++) {
        if (!localContainer.read(provider).loadingPassword) return;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      fail('controller never finished loading');
    }

    Future<ContainerRecord?> save(ContainerRecord? existing) => localContainer
        .read(provider.notifier)
        .saveContainer(passwordText: '', labelText: 'My Vault', existingRecord: existing);

    test('a vault being added follows the global default and is not modified', () async {
      await initFromRecord(null);
      final state = localContainer.read(provider);
      expect(state.useGlobalThumbnails, isTrue);
      expect(state.isModified('', 'My Vault'), isFalse);
    });

    test('loads and saves the persistent read-only default', () async {
      const existing = ContainerRecord(
        uri: 'file:///vault.hc',
        label: 'My Vault',
        alwaysOpenReadOnly: true,
      );
      await initFromRecord(existing);

      final state = localContainer.read(provider);
      expect(state.alwaysOpenReadOnly, isTrue);
      expect(state.isModified('', 'My Vault'), isFalse);

      localContainer.read(provider.notifier).setAlwaysOpenReadOnly(false);
      expect(localContainer.read(provider).isModified('', 'My Vault'), isTrue);

      final saved = await save(existing);
      expect(saved!.alwaysOpenReadOnly, isFalse);
    });

    test('saving a vault that follows the default stores no thumbnail settings '
        '(nothing is snapshotted)', () async {
      await initFromRecord(null);
      final saved = await save(null);
      expect(saved, isNotNull);
      expect(saved!.thumbnailCacheMode, isNull);
      expect(saved.thumbnailQuality, isNull);
      expect(saved.followsGlobalThumbnails, isTrue);
    });

    test('a record that never had settings of its own opens as following', () async {
      await initFromRecord(
        const ContainerRecord(uri: 'file:///vault.hc', label: 'My Vault'),
      );
      expect(localContainer.read(provider).useGlobalThumbnails, isTrue);
    });

    test('editing the hidden values while following is not a change', () async {
      await initFromRecord(null);
      final controller = localContainer.read(provider.notifier);
      controller.setThumbnailCacheMode(ThumbnailCacheMode.inContainer);
      expect(localContainer.read(provider).isModified('', 'My Vault'), isFalse);

      final saved = await save(null);
      expect(saved!.thumbnailCacheMode, isNull);
    });

    test('turning the switch off is a change and keeps the current values', () async {
      await initFromRecord(null);
      final before = localContainer.read(provider);
      final controller = localContainer.read(provider.notifier);

      controller.setUseGlobalThumbnails(false);
      final state = localContainer.read(provider);
      expect(state.isModified('', 'My Vault'), isTrue);
      // Prefilled, so the vault's effective settings do not jump.
      expect(state.thumbnailCacheMode, before.thumbnailCacheMode);
      expect(state.thumbnailCacheMode, isNotNull);
      expect(state.thumbnailQuality, isNotNull);

      final saved = await save(null);
      expect(saved!.thumbnailCacheMode, state.thumbnailCacheMode);
      expect(saved.thumbnailQuality, state.thumbnailQuality);
      expect(saved.followsGlobalThumbnails, isFalse);
    });

    test('a vault with its own settings opens as custom with those values', () async {
      await initFromRecord(
        const ContainerRecord(
          uri: 'file:///vault.hc',
          label: 'My Vault',
          thumbnailCacheMode: ThumbnailCacheMode.inContainer,
          thumbnailQuality: ThumbnailQuality(quality: 90, size: 280),
        ),
      );
      final state = localContainer.read(provider);
      expect(state.useGlobalThumbnails, isFalse);
      expect(state.thumbnailCacheMode, ThumbnailCacheMode.inContainer);
      expect(state.thumbnailQuality?.size, 280);
      expect(state.isModified('', 'My Vault'), isFalse);
    });

    test('switching a custom vault back to the default clears its settings', () async {
      const existing = ContainerRecord(
        uri: 'file:///vault.hc',
        label: 'My Vault',
        thumbnailCacheMode: ThumbnailCacheMode.inContainer,
        thumbnailQuality: ThumbnailQuality(quality: 90, size: 280),
      );
      await initFromRecord(existing);
      localContainer.read(provider.notifier).setUseGlobalThumbnails(true);
      expect(localContainer.read(provider).isModified('', 'My Vault'), isTrue);

      final saved = await save(existing);
      expect(saved!.thumbnailCacheMode, isNull);
      expect(saved.thumbnailQuality, isNull);
    });

    test('editing a custom vault\'s values is a change', () async {
      await initFromRecord(
        const ContainerRecord(
          uri: 'file:///vault.hc',
          label: 'My Vault',
          thumbnailCacheMode: ThumbnailCacheMode.appCache,
          thumbnailQuality: ThumbnailQuality(quality: 90, size: 280),
        ),
      );
      localContainer
          .read(provider.notifier)
          .setThumbnailCacheMode(ThumbnailCacheMode.disabled);
      expect(localContainer.read(provider).isModified('', 'My Vault'), isTrue);
    });
  });

  group('Cached derived key lifetime', () {
    const params = ContainerConfigParams(
      uri: 'file:///vault.hc',
      currentLabel: 'My Vault',
      containerFormat: 'veracrypt',
    );
    final provider = containerConfigControllerProvider(params);

    late _RecordingCryptoApi crypto;
    late ProviderContainer localContainer;

     setUp(() {
      crypto = _RecordingCryptoApi();
      localContainer = ProviderContainer(
        overrides: [
          vaultCryptoApiProvider.overrideWith((ref) => crypto),
          containerRepositoryProvider.overrideWith(
            (ref) => _FakeContainerRepo(cryptoApi: crypto),
          ),
          appSecureStorageProvider.overrideWith((ref) => _FakeAppSecureStorage()),
          vaultLifecycleApiProvider.overrideWith((ref) => _FakeVaultLifecycleApi()),
        ],
      );
      localContainer.listen(provider, (_, _) {});
      addTearDown(localContainer.dispose);
    });

    // initializeFromRecord kicks off _initAsync without awaiting it; wait for
    // it to finish so the stored expiry has been read.
    Future<void> initFromRecord(ContainerRecord record) async {
      localContainer.read(provider.notifier).initializeFromRecord(
            rec: record,
            appSettings: null,
            mountedContainer: null,
          );
      for (var i = 0; i < 500; i++) {
        if (!localContainer.read(provider).loadingPassword) return;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      fail('controller never finished loading');
    }

    Future<ContainerRecord?> save(ContainerRecord? existing) => localContainer
        .read(provider.notifier)
        .saveContainer(passwordText: '', labelText: 'My Vault', existingRecord: existing);

    test('starts untouched: no pending lifetime and no stored expiry', () {
      final state = localContainer.read(provider);
      expect(state.derivedKeyLifetimeDays, isNull);
      expect(state.derivedKeyExpiresAt, isNull);
      expect(state.effectiveDerivedKeyExpiry(), isNull);
    });

    test('picking a number of days counts from the given moment', () {
      final controller = localContainer.read(provider.notifier);
      controller.setCacheDerivedKey(true);
      controller.setDerivedKeyLifetimeDays(30);

      final state = localContainer.read(provider);
      // UTC so the expected date does not depend on the machine's DST rules.
      final now = DateTime.utc(2026, 9, 23, 12);
      expect(state.derivedKeyLifetimeDays, 30);
      expect(
        state.effectiveDerivedKeyExpiry(now),
        DateTime.utc(2026, 10, 23, 12),
      );
      expect(state.isModified('', 'My Vault'), isTrue);
    });

    test('choosing no expiry when none is stored is not a pending change', () {
      final controller = localContainer.read(provider.notifier);
      controller.setDerivedKeyLifetimeDays(7);
      controller.setDerivedKeyLifetimeDays(kNoDerivedKeyExpiry);

      expect(localContainer.read(provider).derivedKeyLifetimeDays, isNull);
    });

    test('a stored expiry is kept until the user overwrites it', () async {
      final stored = DateTime(2026, 10, 1);
      crypto.expiry = stored;
      await initFromRecord(
        const ContainerRecord(uri: 'file:///vault.hc', label: 'My Vault', cacheDerivedKey: true),
      );
      final controller = localContainer.read(provider.notifier);

      expect(localContainer.read(provider).derivedKeyExpiresAt, stored);
      expect(localContainer.read(provider).effectiveDerivedKeyExpiry(), stored);
      expect(localContainer.read(provider).isModified('', 'My Vault'), isFalse);

      controller.setDerivedKeyLifetimeDays(kNoDerivedKeyExpiry);
      expect(localContainer.read(provider).effectiveDerivedKeyExpiry(), isNull);

      controller.setDerivedKeyLifetimeDays(kKeepDerivedKeyExpiry);
      expect(localContainer.read(provider).derivedKeyLifetimeDays, isNull);
      expect(localContainer.read(provider).effectiveDerivedKeyExpiry(), stored);
    });

    test('saving with a picked lifetime sends the new expiry to the platform', () async {
      final controller = localContainer.read(provider.notifier);
      controller.setCacheDerivedKey(true);
      controller.setDerivedKeyLifetimeDays(7);

      final before = DateTime.now();
      await save(null);
      final after = DateTime.now();

      expect(crypto.setExpiryCalls, hasLength(1));
      final call = crypto.setExpiryCalls.single;
      expect(call.path, 'file:///vault.hc');
      expect(call.expiresAt, isNotNull);
      expect(
        call.expiresAt!.isBefore(before.add(const Duration(days: 7))),
        isFalse,
      );
      expect(
        call.expiresAt!.isAfter(after.add(const Duration(days: 7))),
        isFalse,
      );
    });

    test('saving with an untouched picker leaves the stored expiry alone', () async {
      crypto.expiry = DateTime(2026, 10, 1);
      await initFromRecord(
        const ContainerRecord(uri: 'file:///vault.hc', label: 'My Vault', cacheDerivedKey: true),
      );

      await save(null);

      expect(crypto.setExpiryCalls, isEmpty);
      expect(crypto.clearCalls, isEmpty);
    });

    test('saving with "until I turn it off" removes the stored expiry', () async {
      crypto.expiry = DateTime(2026, 10, 1);
      await initFromRecord(
        const ContainerRecord(uri: 'file:///vault.hc', label: 'My Vault', cacheDerivedKey: true),
      );
      localContainer.read(provider.notifier).setDerivedKeyLifetimeDays(kNoDerivedKeyExpiry);

      await save(null);

      expect(crypto.setExpiryCalls.single.expiresAt, isNull);
    });

    test('switching caching off removes the cached key and its expiry', () async {
      await initFromRecord(
        const ContainerRecord(uri: 'file:///vault.hc', label: 'My Vault', cacheDerivedKey: true),
      );
      localContainer.read(provider.notifier).setCacheDerivedKey(false);

      await save(null);

      expect(crypto.clearCalls, [('file:///vault.hc', true)]);
      expect(crypto.setExpiryCalls, isEmpty);
    });

    test('a USB vault is keyed by its device name, not its usb: URI', () async {
      const usbParams = ContainerConfigParams(
        uri: 'usb:/dev/bus/usb/001/002',
        currentLabel: 'Stick',
        containerFormat: 'veracrypt',
      );
      final usbProvider = containerConfigControllerProvider(usbParams);
      final controller = localContainer.read(usbProvider.notifier);
      controller.setCacheDerivedKey(true);
      controller.setDerivedKeyLifetimeDays(1);

      await controller.saveContainer(
        passwordText: '',
        labelText: 'Stick',
        existingRecord: null,
      );

      expect(crypto.setExpiryCalls.single.path, '/dev/bus/usb/001/002');
    });

    test('a container explicitly set to Immediately round-trips through load and save', () async {
      await initFromRecord(
        const ContainerRecord(
          uri: 'file:///vault.hc',
          label: 'My Vault',
          autoCloseImmediately: true,
        ),
      );
      // Distinct from both "Never" (0) and "App Default"
      // (kInheritAutoLockDuration) -- see _resolveInitialAutoCloseMins.
      expect(localContainer.read(provider).autoCloseMins, kImmediateAutoLockDuration);

      final saved = await save(
        const ContainerRecord(uri: 'file:///vault.hc', label: 'My Vault'),
      );

      expect(saved, isNotNull);
      // Persisted as its own flag, not folded into autoCloseMins (which
      // stays 0, same as "App Default" and "Never") -- see the field doc
      // comment on ContainerRecord.autoCloseImmediately.
      expect(saved!.autoCloseMins, 0);
      expect(saved.autoCloseNever, isFalse);
      expect(saved.autoCloseImmediately, isTrue);
      expect(saved.isExemptFromGlobalLock, isTrue);
    });

    test('picking Immediately after a stored "Never" replaces it, not adds to it', () async {
      await initFromRecord(
        const ContainerRecord(uri: 'file:///vault.hc', label: 'My Vault', autoCloseNever: true),
      );
      expect(localContainer.read(provider).autoCloseMins, 0);

      localContainer.read(provider.notifier).setAutoCloseMins(kImmediateAutoLockDuration);
      final saved = await save(
        const ContainerRecord(uri: 'file:///vault.hc', label: 'My Vault', autoCloseNever: true),
      );

      expect(saved, isNotNull);
      expect(saved!.autoCloseNever, isFalse);
      expect(saved.autoCloseImmediately, isTrue);
    });

    test('a container explicitly set to Screen Lock Only round-trips through load and save', () async {
      await initFromRecord(
        const ContainerRecord(
          uri: 'file:///vault.hc',
          label: 'My Vault',
          autoCloseScreenLockOnly: true,
        ),
      );
      // Distinct from "Never" (0), "Immediately" (kImmediateAutoLockDuration),
      // and "App Default" (kInheritAutoLockDuration) -- see
      // _resolveInitialAutoCloseMins.
      expect(localContainer.read(provider).autoCloseMins, kScreenLockOnlyAutoLockDuration);

      final saved = await save(
        const ContainerRecord(uri: 'file:///vault.hc', label: 'My Vault'),
      );

      expect(saved, isNotNull);
      // Persisted as its own flag, not folded into autoCloseMins (which
      // stays 0) -- see the field doc comment on
      // ContainerRecord.autoCloseScreenLockOnly.
      expect(saved!.autoCloseMins, 0);
      expect(saved.autoCloseNever, isFalse);
      expect(saved.autoCloseImmediately, isFalse);
      expect(saved.autoCloseScreenLockOnly, isTrue);
      expect(saved.isExemptFromGlobalLock, isTrue);
    });

    test('picking Screen Lock Only after a stored Immediately replaces it, not adds to it', () async {
      await initFromRecord(
        const ContainerRecord(uri: 'file:///vault.hc', label: 'My Vault', autoCloseImmediately: true),
      );
      expect(localContainer.read(provider).autoCloseMins, kImmediateAutoLockDuration);

      localContainer.read(provider.notifier).setAutoCloseMins(kScreenLockOnlyAutoLockDuration);
      final saved = await save(
        const ContainerRecord(uri: 'file:///vault.hc', label: 'My Vault', autoCloseImmediately: true),
      );

      expect(saved, isNotNull);
      expect(saved!.autoCloseImmediately, isFalse);
      expect(saved.autoCloseScreenLockOnly, isTrue);
    });

    test('mountTarget mutator tracks isModified and persists via saveContainer', () async {
      final repo = _FakeContainerRepo();
      final lifecycle = _FakeVaultLifecycleApi();
      final localContainer = ProviderContainer(
        overrides: [
          containerRepositoryProvider.overrideWithValue(repo),
          appSecureStorageProvider.overrideWithValue(_FakeAppSecureStorage()),
          vaultLifecycleApiProvider.overrideWithValue(lifecycle),
          vaultCryptoApiProvider.overrideWithValue(_RecordingCryptoApi()),
        ],
      );
      addTearDown(localContainer.dispose);

      const initialRec = ContainerRecord(
        uri: 'file:///vault.hc',
        label: 'My Vault',
        documentProvider: true,
        mountLocationMode: DesktopMountMode.inherit,
      );
      localContainer.listen(provider, (_, _) {});
      localContainer.read(provider.notifier).initializeFromRecord(
        rec: initialRec,
        appSettings: null,
        mountedContainer: null,
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final ctrl = localContainer.read(provider.notifier);
      expect(localContainer.read(provider).isModified('', 'My Vault'), isFalse);

      // Switching to driveLetter marks modified; returning to inherit restores clean state.
      ctrl.setMountTarget(
        const DesktopMountTarget(
          mode: DesktopMountMode.driveLetter,
          driveLetter: 'X',
        ),
      );
      expect(localContainer.read(provider).isModified('', 'My Vault'), isTrue);

      ctrl.setMountTarget(
        const DesktopMountTarget(
          mode: DesktopMountMode.inherit,
          driveLetter: 'X',
        ),
      );
      expect(localContainer.read(provider).isModified('', 'My Vault'), isFalse);

      // Persist a per-vault folder choice.
      ctrl.setMountTarget(
        const DesktopMountTarget(
          mode: DesktopMountMode.folder,
          folder: r'C:\Mounts\Personal',
        ),
      );
      final saved = await ctrl.saveContainer(
        passwordText: '',
        labelText: 'My Vault',
        existingRecord: initialRec,
      );
      expect(saved, isNotNull);
      expect(saved!.mountLocationMode, DesktopMountMode.folder);
      expect(saved.mountFolder, r'C:\Mounts\Personal');
    });

    test('refreshOsMountStatus and revealOsMountPoint talk to lifecycle api on desktop', () async {
      PlatformFeatures.debugIsDesktopOverride = true;
      addTearDown(() => PlatformFeatures.debugIsDesktopOverride = null);
      final lifecycle = _FakeVaultLifecycleApi()
        ..osMountStatus = const OsMountStatus(
          supported: true,
          mountPoint: 'W:',
        );
      final localContainer = ProviderContainer(
        overrides: [
          containerRepositoryProvider.overrideWithValue(_FakeContainerRepo()),
          appSecureStorageProvider.overrideWithValue(_FakeAppSecureStorage()),
          vaultLifecycleApiProvider.overrideWithValue(lifecycle),
          vaultCryptoApiProvider.overrideWithValue(_RecordingCryptoApi()),
        ],
      );
      addTearDown(localContainer.dispose);

      localContainer.listen(provider, (_, _) {});
      localContainer.read(provider.notifier).initializeFromRecord(
        rec: const ContainerRecord(uri: 'file:///vault.hc', label: 'My Vault'),
        appSettings: null,
        mountedContainer: null,
      );
      for (var i = 0; i < 50; i++) {
        if (localContainer.read(provider).osMountStatus != null) break;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }

      expect(localContainer.read(provider).osMountStatus?.mountPoint, 'W:');
      expect(await localContainer.read(provider.notifier).revealOsMountPoint(), isTrue);
      expect(lifecycle.revealedUris, ['file:///vault.hc']);
    });
  });
}

class _FakeContainerRepo extends ContainerRepository {
  _FakeContainerRepo({VaultCryptoApi? cryptoApi})
      : super.withCryptoApi(cryptoApi ?? _FakeVaultCryptoApi());

  ContainerRecord? savedRecord;

  @override
  Future<void> save(ContainerRecord record) async {
    savedRecord = record;
  }
}

class _FakeVaultCryptoApi implements VaultCryptoApi {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAppSecureStorage extends AppSecureStorage {
  final Map<String, String> _storage = {};

  @override
  Future<String?> read({required String key}) async => _storage[key];

  @override
  Future<void> write({required String key, required String? value}) async {
    if (value == null) {
      _storage.remove(key);
    } else {
      _storage[key] = value;
    }
  }

  @override
  Future<void> delete({required String key}) async {
    _storage.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    _storage.clear();
  }

  @override
  Future<Map<String, String>> readAll() async => Map.unmodifiable(_storage);

  @override
  Future<Map<String, String>> readAllWithPrefixes(
    List<String> prefixes, {
    List<String> excludePrefixes = const [],
  }) async => {
    for (final e in _storage.entries)
      if (prefixes.any(e.key.startsWith) &&
          !excludePrefixes.any(e.key.startsWith))
        e.key: e.value,
  };

  @override
  Future<bool> containsKey({required String key}) async => _storage.containsKey(key);
}

class _FakeVaultLifecycleApi implements VaultLifecycleApi {
  final List<String> lockedUris = [];
  final List<String> revealedUris = [];
  OsMountStatus? osMountStatus;

  @override
  Future<bool> lockContainer(String filePath, {bool force = false}) async {
    lockedUris.add(filePath);
    return true;
  }

  @override
  Future<OsMountStatus?> getOsMountStatus(String filePath, {String path = ''}) async =>
      osMountStatus;

  @override
  Future<bool> revealOsMountPoint(String filePath, {String path = ''}) async {
    revealedUris.add(filePath);
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _BackupFlagLifecycleApi implements VaultLifecycleApi {
  bool stored = true;
  CryptomatorVaultFormat probeResult = CryptomatorVaultFormat.current;
  final List<String> getCalls = [];
  final List<(String, bool)> setCalls = [];
  final List<String> probeCalls = [];

  @override
  Future<CryptomatorVaultFormat> probeCryptomatorVault(String folderUri) async {
    probeCalls.add(folderUri);
    return probeResult;
  }

  @override
  Future<bool> getCryptomatorKeyFileBackup(String uri) async {
    getCalls.add(uri);
    return stored;
  }

  @override
  Future<bool> setCryptomatorKeyFileBackup(String uri, bool enabled) async {
    setCalls.add((uri, enabled));
    stored = enabled;
    return true;
  }

  @override
  Future<OsMountStatus?> getOsMountStatus(String filePath, {String path = ''}) async =>
      null;

  @override
  Future<bool> lockContainer(String filePath, {bool force = false}) async => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _RecordingCryptoApi implements VaultCryptoApi {
  DateTime? expiry;
  final List<({String path, DateTime? expiresAt})> setExpiryCalls = [];
  final List<(String, bool)> clearCalls = [];

  @override
  Future<DateTime?> getDerivedKeyExpiry(String filePath) async => expiry;

  @override
  Future<bool> setDerivedKeyExpiry(String filePath, DateTime? expiresAt) async {
    setExpiryCalls.add((path: filePath, expiresAt: expiresAt));
    return true;
  }

  @override
  Future<bool> clearDerivedKey(String filePath, {bool removeExpiry = false}) async {
    clearCalls.add((filePath, removeExpiry));
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
