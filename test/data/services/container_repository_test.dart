import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:vaultexplorer/core/api/vault_crypto_api.dart';
import 'package:vaultexplorer/data/models/thumbnail_cache_mode.dart';
import 'package:vaultexplorer/data/models/thumbnail_quality.dart';
import 'package:vaultexplorer/data/models/thumbnail_settings.dart';
import 'package:vaultexplorer/data/services/app_secure_storage.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';

class _FakePathProviderPlatform extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _FakePathProviderPlatform(this.docsPath);
  final String docsPath;

  @override
  Future<String?> getApplicationDocumentsPath() async => docsPath;
}

class _FakeCryptoApi implements VaultCryptoApi {
  final List<String> clearedPaths = [];
  final List<String> deletedBiometricIds = [];

  @override
  Future<bool> deleteBiometricKey(String id) async {
    deletedBiometricIds.add(id);
    return true;
  }

  @override
  Future<bool> clearDerivedKey(String filePath, {bool removeExpiry = false}) async {
    clearedPaths.add(filePath);
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MemorySecureStorage extends AppSecureStorage {
  final Map<String, String> data = {};

  @override
  Future<String?> read({required String key}) async => data[key];

  @override
  Future<void> write({required String key, required String? value}) async {
    if (value == null) {
      data.remove(key);
    } else {
      data[key] = value;
    }
  }

  @override
  Future<void> delete({required String key}) async {
    data.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    data.clear();
  }

  @override
  Future<Map<String, String>> readAll() async => Map.of(data);

  @override
  Future<Map<String, String>> readAllWithPrefixes(
    List<String> prefixes, {
    List<String> excludePrefixes = const [],
  }) async => {
    for (final e in data.entries)
      if (prefixes.any(e.key.startsWith) &&
          !excludePrefixes.any(e.key.startsWith))
        e.key: e.value,
  };

  @override
  Future<bool> containsKey({required String key}) async =>
      data.containsKey(key);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late _MemorySecureStorage secureStorage;
  late _FakeCryptoApi cryptoApi;
  late ContainerRepository repo;

  // URIs representing SAF tree URIs from the same cloud/nested location.
  // They share the first 140+ characters so their base64 encoding exceeds 180 characters.
  const sharedPrefix =
      'content://com.android.externalstorage.documents/tree/primary%3ACloudStorage%2FVeryLongParentDirectoryNameInsideCloudDriveAccount%2FNestedFolderStructure%2FVaults%2F';
  const uriA = '${sharedPrefix}CryptomatorVaultA_WithAVeryLongNameThatExceedsLimits';
  const uriB = '${sharedPrefix}CryptomatorVaultB_WithAVeryLongNameThatExceedsLimits';
  const uriC = '${sharedPrefix}CryptomatorVaultC_WithAVeryLongNameThatExceedsLimits';
  const shortUri = 'file:///storage/emulated/0/vault.hc';

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('container_repo_test_');
    PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir.path);
    secureStorage = _MemorySecureStorage();
    cryptoApi = _FakeCryptoApi();
    repo = ContainerRepository.withCryptoApi(cryptoApi, secureStorage);
  });

  tearDown(() {
    try {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    } catch (_) {}
  });

  group('Key Generation & Collision Avoidance', () {
    test('short URIs match legacy keys exactly for full backward compatibility', () {
      expect(
        ContainerRepository.keystoreKey(shortUri),
        ContainerRepository.legacyKeystoreKey(shortUri),
      );
      expect(
        ContainerRepository.patternHashKey(shortUri),
        ContainerRepository.legacyPatternHashKey(shortUri),
      );
      expect(
        ContainerRepository.pinHashKey(shortUri),
        ContainerRepository.legacyPinHashKey(shortUri),
      );
      expect(
        ContainerRepository.docFoldersKey(shortUri),
        ContainerRepository.legacyDocFoldersKey(shortUri),
      );
      expect(
        ContainerRepository.keyfilesKey(shortUri),
        ContainerRepository.legacyKeyfilesKey(shortUri),
      );
      expect(
        ContainerRepository.compositeCarriersKey(shortUri),
        ContainerRepository.legacyCompositeCarriersKey(shortUri),
      );
    });

    test('long URIs sharing prefixes collide under legacy derivation', () {
      final legacyA = ContainerRepository.legacyKeystoreKey(uriA);
      final legacyB = ContainerRepository.legacyKeystoreKey(uriB);
      final legacyC = ContainerRepository.legacyKeystoreKey(uriC);

      // Verify that the legacy algorithm did in fact collide
      expect(legacyA, equals(legacyB));
      expect(legacyA, equals(legacyC));
    });

    test('long URIs generate unique, collision-free keys with required prefixes', () {
      final keyA = ContainerRepository.keystoreKey(uriA);
      final keyB = ContainerRepository.keystoreKey(uriB);
      final keyC = ContainerRepository.keystoreKey(uriC);

      // Distinct keys
      expect(keyA, isNot(equals(keyB)));
      expect(keyA, isNot(equals(keyC)));
      expect(keyB, isNot(equals(keyC)));

      // Required prefixes for panic wipe / StorageShredder
      expect(keyA.startsWith('vc2_pw_'), isTrue);
      expect(ContainerRepository.patternHashKey(uriA).startsWith('vc2_pattern_'), isTrue);
      expect(ContainerRepository.pinHashKey(uriA).startsWith('vc2_pin_hash_'), isTrue);
      expect(ContainerRepository.marksKey(uriA).startsWith('vc2_marks_'), isTrue);
      expect(ContainerRepository.docFoldersKey(uriA).startsWith('vc2_docfolders_'), isTrue);
      expect(ContainerRepository.keyfilesKey(uriA).startsWith('vc2_keyfiles_'), isTrue);
      expect(ContainerRepository.compositeCarriersKey(uriA).startsWith('vc2_composite_carriers_'), isTrue);

      // Key lengths are bounded and safe
      expect(keyA.length, lessThan(150));
      expect(ContainerRepository.compositeCarriersKey(uriA).length, lessThan(150));
    });
  });

  group('Biometric Credentials Collision Prevention (User Reported Issue)', () {
    test('saving an unremembered vault does not wipe another vault\'s saved password', () async {
      // Step 1: Save Vault A with biometric / remembered password
      final recordA = ContainerRecord(
        uri: uriA,
        label: 'Vault A',
        containerFormat: 'cryptomator',
        unlockMethod: ContainerUnlockMethod.biometrics,
        pendingPassword: 'PasswordA',
      );
      await repo.save(recordA);

      // Step 2: Save Vault B with biometric / remembered password
      final recordB = ContainerRecord(
        uri: uriB,
        label: 'Vault B',
        containerFormat: 'gocryptfs',
        unlockMethod: ContainerUnlockMethod.biometrics,
        pendingPassword: 'PasswordB',
      );
      await repo.save(recordB);

      // Both passwords are saved independently
      expect(await repo.getPassword(uriA), 'PasswordA');
      expect(await repo.getPassword(uriB), 'PasswordB');

      // Step 3: Import Vault C as manual password (unlockMethod == password)
      final recordC = ContainerRecord(
        uri: uriC,
        label: 'Vault C',
        containerFormat: 'cryptomator',
        unlockMethod: ContainerUnlockMethod.password,
      );
      await repo.save(recordC);

      // CRITICAL VERIFICATION:
      // In the legacy code, saving Vault C would have called _secure.delete(legacyKey),
      // which wiped Vault A & Vault B's shared password!
      // In the fixed code, Vault A and Vault B remain fully intact!
      expect(await repo.getPassword(uriA), 'PasswordA');
      expect(await repo.getPassword(uriB), 'PasswordB');
      expect(await repo.getPassword(uriC), isNull);
    });

    test('enabling biometric unlock on Vault C does not overwrite Vault A or B', () async {
      final recordA = ContainerRecord(
        uri: uriA,
        label: 'Vault A',
        containerFormat: 'cryptomator',
        unlockMethod: ContainerUnlockMethod.biometrics,
        pendingPassword: 'PasswordA',
      );
      await repo.save(recordA);

      final recordB = ContainerRecord(
        uri: uriB,
        label: 'Vault B',
        containerFormat: 'cryptomator',
        unlockMethod: ContainerUnlockMethod.biometrics,
        pendingPassword: 'PasswordB',
      );
      await repo.save(recordB);

      final recordC = ContainerRecord(
        uri: uriC,
        label: 'Vault C',
        containerFormat: 'cryptomator',
        unlockMethod: ContainerUnlockMethod.biometrics,
        pendingPassword: 'PasswordC',
      );
      await repo.save(recordC);

      expect(await repo.getPassword(uriA), 'PasswordA');
      expect(await repo.getPassword(uriB), 'PasswordB');
      expect(await repo.getPassword(uriC), 'PasswordC');
    });

    test('switching Vault A back to manual password does not delete Vault B\'s password', () async {
      final recordA = ContainerRecord(
        uri: uriA,
        label: 'Vault A',
        containerFormat: 'cryptomator',
        unlockMethod: ContainerUnlockMethod.biometrics,
        pendingPassword: 'PasswordA',
      );
      await repo.save(recordA);

      final recordB = ContainerRecord(
        uri: uriB,
        label: 'Vault B',
        containerFormat: 'cryptomator',
        unlockMethod: ContainerUnlockMethod.biometrics,
        pendingPassword: 'PasswordB',
      );
      await repo.save(recordB);

      // Switch Vault A to password
      await repo.save(recordA.copyWith(unlockMethod: ContainerUnlockMethod.password));

      expect(await repo.getPassword(uriA), isNull);
      expect(await repo.getPassword(uriB), 'PasswordB');
    });

    test('removing Vault A does not delete Vault B\'s credentials', () async {
      final recordA = ContainerRecord(
        uri: uriA,
        label: 'Vault A',
        containerFormat: 'cryptomator',
        unlockMethod: ContainerUnlockMethod.biometrics,
        pendingPassword: 'PasswordA',
        keyfiles: [
          {'uri': 'file:///keyA', 'name': 'keyA'},
        ],
      );
      await repo.save(recordA);

      final recordB = ContainerRecord(
        uri: uriB,
        label: 'Vault B',
        containerFormat: 'cryptomator',
        unlockMethod: ContainerUnlockMethod.biometrics,
        pendingPassword: 'PasswordB',
        keyfiles: [
          {'uri': 'file:///keyB', 'name': 'keyB'},
        ],
      );
      await repo.save(recordB);

      // Device-only bookmarks of two read-only vaults (VaultMarksStore).
      secureStorage.data[ContainerRepository.marksKey(uriA)] = '{"A":1}';
      secureStorage.data[ContainerRepository.marksKey(uriB)] = '{"B":1}';

      await repo.remove(uriA);

      expect(
        secureStorage.data.containsKey(ContainerRepository.marksKey(uriA)),
        isFalse,
      );
      expect(
        secureStorage.data.containsKey(ContainerRepository.marksKey(uriB)),
        isTrue,
      );

      expect(await repo.getPassword(uriA), isNull);
      expect(await repo.getPassword(uriB), 'PasswordB');

      final loadedB = (await repo.loadAll())[uriB];
      expect(loadedB, isNotNull);
      expect(loadedB!.keyfiles, [
        {'uri': 'file:///keyB', 'name': 'keyB'},
      ]);
    });
  });

  group('Legacy Key Migration on Read', () {
    test('getPassword migrates legacy key to collision-free key', () async {
      final legacyKey = ContainerRepository.legacyKeystoreKey(uriA);
      final primaryKey = ContainerRepository.keystoreKey(uriA);
      expect(legacyKey, isNot(equals(primaryKey)));

      // Simulate a legacy vault saved by an older version of the app
      secureStorage.data[legacyKey] = 'OldSavedPassword';

      // Record in containers file
      final recordA = ContainerRecord(
        uri: uriA,
        label: 'Vault A',
        containerFormat: 'cryptomator',
        unlockMethod: ContainerUnlockMethod.biometrics,
      );
      final containersFile = File('${tempDir.path}/containers_v2.json');
      await containersFile.writeAsString(jsonEncode([recordA.toJson()]));

      // getPassword should find the legacy password, write to primaryKey, and clean up legacyKey
      final pw = await repo.getPassword(uriA);
      expect(pw, 'OldSavedPassword');
      expect(secureStorage.data[primaryKey], 'OldSavedPassword');
      expect(secureStorage.data[legacyKey], isNull);
    });

    test('getPatternHash and getPinHash migrate legacy keys', () async {
      final legacyPatternKey = ContainerRepository.legacyPatternHashKey(uriA);
      final primaryPatternKey = ContainerRepository.patternHashKey(uriA);
      final legacyPinKey = ContainerRepository.legacyPinHashKey(uriA);
      final primaryPinKey = ContainerRepository.pinHashKey(uriA);

      secureStorage.data[legacyPatternKey] = 'pattern_hash_123';
      secureStorage.data[legacyPinKey] = 'pin_hash_456';

      final recordA = ContainerRecord(
        uri: uriA,
        label: 'Vault A',
        containerFormat: 'cryptomator',
        unlockMethod: ContainerUnlockMethod.pattern,
      );
      final containersFile = File('${tempDir.path}/containers_v2.json');
      await containersFile.writeAsString(jsonEncode([recordA.toJson()]));

      expect(await repo.getPatternHash(uriA), 'pattern_hash_123');
      expect(secureStorage.data[primaryPatternKey], 'pattern_hash_123');
      expect(secureStorage.data[legacyPatternKey], isNull);

      expect(await repo.getPinHash(uriA), 'pin_hash_456');
      expect(secureStorage.data[primaryPinKey], 'pin_hash_456');
      expect(secureStorage.data[legacyPinKey], isNull);
    });

    test('preserves legacy key if another cached vault still shares it', () async {
      final legacyKey = ContainerRepository.legacyKeystoreKey(uriA);
      final primaryKeyA = ContainerRepository.keystoreKey(uriA);

      // Both vaults in containers file
      final recordA = ContainerRecord(
        uri: uriA,
        label: 'Vault A',
        containerFormat: 'cryptomator',
        unlockMethod: ContainerUnlockMethod.biometrics,
      );
      final recordB = ContainerRecord(
        uri: uriB,
        label: 'Vault B',
        containerFormat: 'cryptomator',
        unlockMethod: ContainerUnlockMethod.biometrics,
      );
      final containersFile = File('${tempDir.path}/containers_v2.json');
      await containersFile.writeAsString(
        jsonEncode([recordA.toJson(), recordB.toJson()]),
      );

      // Legacy slot has a password
      secureStorage.data[legacyKey] = 'SharedLegacyPassword';

      // Load cache
      await repo.loadAll();

      // Read password for A
      final pwA = await repo.getPassword(uriA);
      expect(pwA, 'SharedLegacyPassword');
      expect(secureStorage.data[primaryKeyA], 'SharedLegacyPassword');
      // Legacy key must NOT be deleted yet because Vault B also shares it!
      expect(secureStorage.data[legacyKey], 'SharedLegacyPassword');

      // Now read password for B
      final pwB = await repo.getPassword(uriB);
      expect(pwB, 'SharedLegacyPassword');
      final primaryKeyB = ContainerRepository.keystoreKey(uriB);
      expect(secureStorage.data[primaryKeyB], 'SharedLegacyPassword');
    });
  });

  group('Hydration & Legacy Migration of Secure Metadata', () {
    test('_hydrate migrates legacy keyfiles and doc folders', () async {
      final legacyKeyfilesKey = ContainerRepository.legacyKeyfilesKey(uriA);
      final primaryKeyfilesKey = ContainerRepository.keyfilesKey(uriA);
      final legacyDocFoldersKey = ContainerRepository.legacyDocFoldersKey(uriA);
      final primaryDocFoldersKey = ContainerRepository.docFoldersKey(uriA);

      secureStorage.data[legacyKeyfilesKey] = jsonEncode([
        {'uri': 'file:///legacy.key', 'name': 'legacy.key'},
      ]);
      secureStorage.data[legacyDocFoldersKey] = jsonEncode([
        {'path': '/legacy/docs', 'autoMount': true},
      ]);

      final recordA = ContainerRecord(
        uri: uriA,
        label: 'Vault A',
        containerFormat: 'cryptomator',
        unlockMethod: ContainerUnlockMethod.password,
      );
      final containersFile = File('${tempDir.path}/containers_v2.json');
      await containersFile.writeAsString(jsonEncode([recordA.toJson()]));

      // Hydrate
      final all = await repo.loadAll();
      final loaded = all[uriA]!;

      expect(loaded.keyfiles, [
        {'uri': 'file:///legacy.key', 'name': 'legacy.key'},
      ]);
      expect(loaded.documentProviderFolders.length, 1);
      expect(loaded.documentProviderFolders.first.path, '/legacy/docs');
      expect(loaded.documentProviderFolders.first.autoMount, isTrue);

      // Should be migrated into primary keys
      expect(
        secureStorage.data[primaryKeyfilesKey],
        jsonEncode([
          {'uri': 'file:///legacy.key', 'name': 'legacy.key'},
        ]),
      );
      expect(
        secureStorage.data[primaryDocFoldersKey],
        jsonEncode([{'path': '/legacy/docs', 'autoMount': true}]),
      );
    });
  });

  group('Saved PIM (custom unlock credentials)', () {
    // Pattern / PIN / biometric unlock replays the saved credentials, so the
    // PIM saved by the config flow has to be readable through the repository.
    test('getPim returns null when no PIM was saved', () async {
      expect(await repo.getPim(shortUri), isNull);
    });

    test('getPim reads the PIM the config flow stored', () async {
      secureStorage.data[pimStorageKey(shortUri)] = ' 485 ';
      expect(await repo.getPim(shortUri), '485');
    });

    test('getPim treats a blank stored value as no PIM', () async {
      secureStorage.data[pimStorageKey(shortUri)] = '   ';
      expect(await repo.getPim(shortUri), isNull);
    });

    test('getPim is keyed per container', () async {
      secureStorage.data[pimStorageKey(uriA)] = '12';
      expect(await repo.getPim(uriA), '12');
      expect(await repo.getPim(uriB), isNull);
    });

    test('setPim saves a PIM that getPim reads back', () async {
      await repo.setPim(shortUri, 485);
      expect(secureStorage.data[pimStorageKey(shortUri)], '485');
      expect(await repo.getPim(shortUri), '485');
    });

    test('setPim with null or 0 clears the saved PIM', () async {
      await repo.setPim(shortUri, 485);
      await repo.setPim(shortUri, 0);
      expect(await repo.getPim(shortUri), isNull);

      await repo.setPim(shortUri, 485);
      await repo.setPim(shortUri, null);
      expect(await repo.getPim(shortUri), isNull);
    });

    test('setTempPim is separate from the saved PIM and clears on 0', () async {
      await repo.setPim(shortUri, 100);
      await repo.setTempPim(shortUri, 485);
      expect(secureStorage.data[tempPimStorageKey(shortUri)], '485');
      expect(await repo.getPim(shortUri), '100');

      await repo.setTempPim(shortUri, 0);
      expect(secureStorage.data.containsKey(tempPimStorageKey(shortUri)), isFalse);
      expect(await repo.getPim(shortUri), '100');
    });

    test('remove drops the saved PIM with the rest of the record', () async {
      await repo.save(
        ContainerRecord(
          uri: shortUri,
          label: 'Vault',
          unlockMethod: ContainerUnlockMethod.pattern,
          pendingPassword: 'pw',
          pendingPatternHash: 'hash',
        ),
      );
      secureStorage.data[pimStorageKey(shortUri)] = '485';

      await repo.remove(shortUri);

      expect(secureStorage.data.containsKey(pimStorageKey(shortUri)), isFalse);
      expect(await repo.getPim(shortUri), isNull);
    });

    test('remove tells the platform layer to forget the vault\'s open options', () async {
      final cleared = <String>[];
      repo.clearVaultOpenPreferences = (uri) async => cleared.add(uri);
      await repo.save(ContainerRecord(uri: shortUri, label: 'Vault', containerFormat: 'cryptomator'));

      await repo.remove(shortUri);

      expect(cleared, [shortUri]);
    });

    test('remove still completes when forgetting the open options fails', () async {
      repo.clearVaultOpenPreferences = (uri) async => throw StateError('channel down');
      await repo.save(ContainerRecord(uri: shortUri, label: 'Vault', containerFormat: 'cryptomator'));

      await repo.remove(shortUri);

      expect((await repo.loadAll()).containsKey(shortUri), isFalse);
    });
  });

  group('Temp keyfiles of the current manual unlock', () {
    const kf = [
      {'uri': 'content://keys/a.key', 'name': 'a.key'},
      {'uri': 'content://keys/b.key', 'name': 'b.key'},
    ];

    test('getTempKeyfiles is empty when nothing was kept', () async {
      expect(await repo.getTempKeyfiles(shortUri), isEmpty);
    });

    test('setTempKeyfiles round-trips uri and name in order', () async {
      await repo.setTempKeyfiles(shortUri, kf);
      expect(await repo.getTempKeyfiles(shortUri), kf);
    });

    test('setTempKeyfiles with an empty list clears them', () async {
      await repo.setTempKeyfiles(shortUri, kf);
      await repo.setTempKeyfiles(shortUri, const []);
      expect(
        secureStorage.data.containsKey(tempKeyfilesStorageKey(shortUri)),
        isFalse,
      );
      expect(await repo.getTempKeyfiles(shortUri), isEmpty);
    });

    test('temp keyfiles are keyed per container', () async {
      await repo.setTempKeyfiles(uriA, kf);
      expect(await repo.getTempKeyfiles(uriA), kf);
      expect(await repo.getTempKeyfiles(uriB), isEmpty);
    });

    test('malformed stored value reads back as no keyfiles', () async {
      secureStorage.data[tempKeyfilesStorageKey(shortUri)] = 'not json';
      expect(await repo.getTempKeyfiles(shortUri), isEmpty);
    });

    test('remove drops temp keyfiles and temp PIM with the record', () async {
      await repo.save(
        ContainerRecord(uri: shortUri, label: 'Vault', keyfiles: kf),
      );
      await repo.setTempKeyfiles(shortUri, kf);
      await repo.setTempPim(shortUri, 485);

      await repo.remove(shortUri);

      expect(
        secureStorage.data.containsKey(tempKeyfilesStorageKey(shortUri)),
        isFalse,
      );
      expect(
        secureStorage.data.containsKey(tempPimStorageKey(shortUri)),
        isFalse,
      );
    });
  });

  group('Thumbnail settings inheritance', () {
    const own = ContainerRecord(
      uri: uriA,
      label: 'Own settings',
      thumbnailCacheMode: ThumbnailCacheMode.inContainer,
      thumbnailQuality: ThumbnailQuality(quality: 90, size: 280),
    );
    const modeOnly = ContainerRecord(
      uri: uriB,
      label: 'Older record',
      thumbnailCacheMode: ThumbnailCacheMode.appCache,
    );
    const follower = ContainerRecord(uri: uriC, label: 'Follower');

    test('a record with no thumbnail fields follows the global default', () {
      expect(follower.followsGlobalThumbnails, isTrue);
      expect(
        follower.ownThumbnailSettings(global: ThumbnailSettings.defaults),
        isNull,
      );
      expect(own.followsGlobalThumbnails, isFalse);
    });

    test('a record that predates quality keeps its own mode and takes the '
        'global quality for the missing half', () {
      const global = ThumbnailSettings(
        cacheMode: ThumbnailCacheMode.disabled,
        quality: ThumbnailQuality(quality: 60, size: 150),
      );
      final resolved = modeOnly.ownThumbnailSettings(global: global);
      expect(resolved?.cacheMode, ThumbnailCacheMode.appCache);
      expect(resolved?.quality, global.quality);
    });

    test('counts split vaults into following and customised', () async {
      await repo.save(own);
      await repo.save(modeOnly);
      await repo.save(follower);

      expect(await repo.countThumbnailOverrides(), 2);
      expect(await repo.countFollowingGlobalThumbnails(), 1);
    });

    test('resetThumbnailOverrides clears only the thumbnail fields and '
        'reports how many vaults changed', () async {
      await repo.save(own);
      await repo.save(modeOnly);
      await repo.save(follower);

      expect(await repo.resetThumbnailOverrides(), 2);

      final records = await repo.loadAll();
      for (final uri in [uriA, uriB, uriC]) {
        expect(records[uri]!.thumbnailCacheMode, isNull);
        expect(records[uri]!.thumbnailQuality, isNull);
        expect(records[uri]!.followsGlobalThumbnails, isTrue);
      }
      // Nothing else about the vault is touched.
      expect(records[uriA]!.label, 'Own settings');
      expect(await repo.countThumbnailOverrides(), 0);
    });

    test('the reset is persisted', () async {
      await repo.save(own);
      await repo.resetThumbnailOverrides();

      final reopened = ContainerRepository.withCryptoApi(
        cryptoApi,
        secureStorage,
      );
      expect((await reopened.loadAll())[uriA]!.followsGlobalThumbnails, isTrue);
    });

    test('resetting when no vault has its own settings changes nothing', () async {
      await repo.save(follower);
      expect(await repo.resetThumbnailOverrides(), 0);
    });
  });

  group('revertBiometricsToPassword', () {
    ContainerRecord biometricRecord(String uri) => ContainerRecord(
      uri: uri,
      label: 'Vault',
      containerFormat: 'cryptomator',
      unlockMethod: ContainerUnlockMethod.biometrics,
      pendingPassword: 'Secret',
      cacheDerivedKey: true,
    );

    test('puts the vault on a manual password and drops what only the '
        'biometric method needed', () async {
      await repo.save(biometricRecord(uriA));
      secureStorage.data[pimStorageKey(uriA)] = '485';
      expect(await repo.getPassword(uriA), 'Secret');

      final reverted = await repo.revertBiometricsToPassword(uriA);

      expect(reverted!.unlockMethod, ContainerUnlockMethod.password);
      expect(reverted.cacheDerivedKey, isFalse);
      expect(reverted.keyfiles, isEmpty);
      expect(await repo.getPassword(uriA), isNull);
      expect(secureStorage.data.containsKey(pimStorageKey(uriA)), isFalse);
      expect(cryptoApi.clearedPaths, contains(derivedKeyPathForUri(uriA)));
      expect(
        cryptoApi.deletedBiometricIds,
        contains(vaultBiometricKeyId(uriA)),
      );
    });

    test('the revert is persisted', () async {
      await repo.save(biometricRecord(uriA));
      await repo.revertBiometricsToPassword(uriA);

      final reopened = ContainerRepository.withCryptoApi(
        cryptoApi,
        secureStorage,
      );
      expect(
        (await reopened.loadAll())[uriA]!.unlockMethod,
        ContainerUnlockMethod.password,
      );
    });

    test('leaves other biometric vaults alone', () async {
      await repo.save(biometricRecord(uriA));
      await repo.save(biometricRecord(uriB));

      await repo.revertBiometricsToPassword(uriA);

      expect(
        (await repo.loadAll())[uriB]!.unlockMethod,
        ContainerUnlockMethod.biometrics,
      );
      expect(await repo.getPassword(uriB), 'Secret');
      expect(
        cryptoApi.deletedBiometricIds,
        isNot(contains(vaultBiometricKeyId(uriB))),
      );
    });

    test('does nothing for a vault that is not using biometrics', () async {
      await repo.save(
        ContainerRecord(
          uri: uriC,
          label: 'Manual',
          containerFormat: 'cryptomator',
          unlockMethod: ContainerUnlockMethod.password,
        ),
      );

      final result = await repo.revertBiometricsToPassword(uriC);

      expect(result!.unlockMethod, ContainerUnlockMethod.password);
      expect(cryptoApi.deletedBiometricIds, isEmpty);
      expect(cryptoApi.clearedPaths, isEmpty);
    });

    test('an unknown vault yields null', () async {
      expect(await repo.revertBiometricsToPassword(uriA), isNull);
    });

    test('removing a vault deletes its biometric sentinel', () async {
      await repo.save(biometricRecord(uriA));
      await repo.remove(uriA);
      expect(
        cryptoApi.deletedBiometricIds,
        contains(vaultBiometricKeyId(uriA)),
      );
    });
  });

  // ---- relocate ---------------------------------------------------------------
  group('Relocating a vault (moving it between a picked location and app storage)', () {
    const oldUri =
        'content://com.android.externalstorage.documents/document/primary%3AVaults%2Fwork.hc';
    const newUri =
        'file:///data/user/0/com.aeidolon.vaultexplorer/files/vaults/work.hc';

    ContainerRecord workRecord({
      ContainerUnlockMethod method = ContainerUnlockMethod.password,
      String? pendingPassword,
      String? pendingPatternHash,
      String? pendingPinHash,
    }) => ContainerRecord(
      uri: oldUri,
      label: 'Work',
      unlockMethod: method,
      rememberPassword: method != ContainerUnlockMethod.password,
      autoCloseMins: 7,
      documentProvider: true,
      documentProviderFolders: const [
        DocumentProviderFolder(path: '/Docs', autoMount: true),
      ],
      cacheDerivedKey: true,
      alwaysOpenReadOnly: true,
      cipherId: 3,
      hashId: 4,
      containerFormat: 'luks',
      keyfiles: const [
        {'uri': 'content://kf/1', 'name': 'first.key'},
      ],
      pendingPassword: pendingPassword,
      pendingPatternHash: pendingPatternHash,
      pendingPinHash: pendingPinHash,
    );

    /// A second repository over the same storage, so what it reads was really persisted.
    ContainerRepository freshRepo() =>
        ContainerRepository.withCryptoApi(cryptoApi, secureStorage);

    test('keeps every setting and re-keys the record to the new URI', () async {
      await repo.save(workRecord());
      final moved = await repo.relocate(oldUri: oldUri, newUri: newUri);

      expect(moved.uri, newUri);
      expect(moved.label, 'Work');
      expect(moved.autoCloseMins, 7);
      expect(moved.documentProvider, isTrue);
      expect(moved.cacheDerivedKey, isTrue);
      expect(moved.alwaysOpenReadOnly, isTrue);
      expect(moved.cipherId, 3);
      expect(moved.hashId, 4);
      expect(moved.containerFormat, 'luks');

      final all = await repo.loadAll();
      expect(all.keys.toList(), [newUri]);
    });

    test('the move survives a restart: only the new URI is on disk', () async {
      await repo.save(workRecord());
      await repo.relocate(oldUri: oldUri, newUri: newUri);

      final reloaded = await freshRepo().loadAll();
      expect(reloaded.keys.toList(), [newUri]);
      expect(reloaded[newUri]!.label, 'Work');
      expect(reloaded[newUri]!.documentProviderFolders, const [
        DocumentProviderFolder(path: '/Docs', autoMount: true),
      ]);
      expect(reloaded[newUri]!.keyfiles, [
        {'uri': 'content://kf/1', 'name': 'first.key'},
      ]);
      final file = File('${tempDir.path}/containers_v2.json');
      final json = file.readAsStringSync();
      expect(json.contains(newUri), isTrue);
      expect(json.contains(oldUri), isFalse);
    });

    test('the vault keeps its place in the list', () async {
      await repo.save(const ContainerRecord(uri: uriA, label: 'First'));
      await repo.save(workRecord());
      await repo.save(const ContainerRecord(uri: uriC, label: 'Last'));
      expect((await repo.loadOrder()), [uriA, oldUri, uriC]);

      await repo.relocate(oldUri: oldUri, newUri: newUri);
      expect((await repo.loadOrder()), [uriA, newUri, uriC]);
      expect((await freshRepo().loadOrder()), [uriA, newUri, uriC]);
    });

    test('moves the saved password and drops it from the old URI', () async {
      await repo.save(
        workRecord(
          method: ContainerUnlockMethod.rememberPassword,
          pendingPassword: 'hunter2',
        ),
      );
      final moved = await repo.relocate(oldUri: oldUri, newUri: newUri);

      expect(moved.unlockMethod, ContainerUnlockMethod.rememberPassword);
      expect(await repo.getPassword(newUri), 'hunter2');
      expect(await repo.getPassword(oldUri), isNull);
      expect(secureStorage.data.containsKey(ContainerRepository.keystoreKey(oldUri)), isFalse);
      expect(await freshRepo().getPassword(newUri), 'hunter2');
    });

    test('the in-memory record never holds the password it re-saved', () async {
      await repo.save(
        workRecord(
          method: ContainerUnlockMethod.rememberPassword,
          pendingPassword: 'hunter2',
        ),
      );
      final moved = await repo.relocate(oldUri: oldUri, newUri: newUri);
      expect(moved.pendingPassword, isNull);
      expect((await repo.loadAll())[newUri]!.pendingPassword, isNull);
    });

    test('moves a pattern hash', () async {
      await repo.save(
        workRecord(method: ContainerUnlockMethod.pattern, pendingPatternHash: 'pattern-hash', pendingPassword: 'pw'),
      );
      await repo.relocate(oldUri: oldUri, newUri: newUri);
      expect(await repo.getPatternHash(newUri), 'pattern-hash');
      expect(await repo.getPatternHash(oldUri), isNull);
      expect(await repo.getPassword(newUri), 'pw');
    });

    test('moves a PIN hash', () async {
      await repo.save(
        workRecord(method: ContainerUnlockMethod.pin, pendingPinHash: 'pin-hash', pendingPassword: 'pw'),
      );
      await repo.relocate(oldUri: oldUri, newUri: newUri);
      expect(await repo.getPinHash(newUri), 'pin-hash');
      expect(await repo.getPinHash(oldUri), isNull);
    });

    test('a biometric vault stays on the biometric method, with its saved password', () async {
      await repo.save(
        workRecord(method: ContainerUnlockMethod.biometrics, pendingPassword: 'pw'),
      );
      final moved = await repo.relocate(oldUri: oldUri, newUri: newUri);
      // Re-arming the sentinel key is the caller's job (BiometricEnrollmentGuard); the record only carries state.
      expect(moved.unlockMethod, ContainerUnlockMethod.biometrics);
      expect(await repo.getPassword(newUri), 'pw');
    });

    test('copies the remembered PIM and the device-only bookmarks, then forgets the old ones', () async {
      await repo.save(workRecord());
      secureStorage.data[pimStorageKey(oldUri)] = '485';
      secureStorage.data[ContainerRepository.marksKey(oldUri)] = '{"bookmarks":["/a"]}';

      await repo.relocate(oldUri: oldUri, newUri: newUri);

      expect(await repo.getPim(newUri), '485');
      expect(secureStorage.data[ContainerRepository.marksKey(newUri)], '{"bookmarks":["/a"]}');
      expect(secureStorage.data.containsKey(pimStorageKey(oldUri)), isFalse);
      expect(secureStorage.data.containsKey(ContainerRepository.marksKey(oldUri)), isFalse);
    });

    test('leaves nothing behind that is keyed by the old URI', () async {
      await repo.save(
        workRecord(method: ContainerUnlockMethod.rememberPassword, pendingPassword: 'pw'),
      );
      secureStorage.data[pimStorageKey(oldUri)] = '10';
      await repo.relocate(oldUri: oldUri, newUri: newUri);

      final leftovers = secureStorage.data.keys.where((k) => k.contains(oldUri) || k.contains(base64Url.encode(utf8.encode(oldUri))));
      expect(leftovers, isEmpty);
    });

    test('clears the old cached derived key, the biometric key and the open options', () async {
      final forgotten = <String>[];
      repo.clearVaultOpenPreferences = (uri) async => forgotten.add(uri);
      await repo.save(workRecord(method: ContainerUnlockMethod.biometrics, pendingPassword: 'pw'));

      await repo.relocate(oldUri: oldUri, newUri: newUri);

      expect(cryptoApi.clearedPaths, contains(derivedKeyPathForUri(oldUri)));
      expect(cryptoApi.deletedBiometricIds, contains(vaultBiometricKeyId(oldUri)));
      expect(cryptoApi.deletedBiometricIds, isNot(contains(vaultBiometricKeyId(newUri))));
      expect(forgotten, [oldUri]);
    });

    test('works for a very long SAF tree URI that gets a truncated storage key', () async {
      const longOld = '${sharedPrefix}CryptomatorVaultA_WithAVeryLongNameThatExceedsLimits';
      await repo.save(
        ContainerRecord(
          uri: longOld,
          label: 'Long',
          containerFormat: 'cryptomator',
          unlockMethod: ContainerUnlockMethod.rememberPassword,
          pendingPassword: 'pw-long',
        ),
      );
      await repo.save(
        ContainerRecord(
          uri: uriB,
          label: 'Neighbour',
          containerFormat: 'cryptomator',
          unlockMethod: ContainerUnlockMethod.rememberPassword,
          pendingPassword: 'pw-neighbour',
        ),
      );
      await repo.relocate(oldUri: longOld, newUri: newUri);

      expect(await repo.getPassword(newUri), 'pw-long');
      expect(await repo.getPassword(uriB), 'pw-neighbour');
    });

    test('rejects a vault that is not registered', () async {
      await expectLater(
        repo.relocate(oldUri: oldUri, newUri: newUri),
        throwsA(isA<StateError>()),
      );
    });

    test('rejects a destination that is already registered, leaving both vaults untouched', () async {
      await repo.save(workRecord(method: ContainerUnlockMethod.rememberPassword, pendingPassword: 'pw'));
      await repo.save(
        const ContainerRecord(uri: newUri, label: 'Other', unlockMethod: ContainerUnlockMethod.rememberPassword, pendingPassword: 'other-pw'),
      );
      await expectLater(
        repo.relocate(oldUri: oldUri, newUri: newUri),
        throwsA(isA<StateError>()),
      );
      expect(await repo.getPassword(oldUri), 'pw');
      expect(await repo.getPassword(newUri), 'other-pw');
      expect((await repo.loadAll()).keys, containsAll([oldUri, newUri]));
    });

    test('rejects moving a vault onto itself', () async {
      await repo.save(workRecord());
      await expectLater(
        repo.relocate(oldUri: oldUri, newUri: oldUri),
        throwsA(isA<ArgumentError>()),
      );
      expect((await repo.loadAll()).keys.toList(), [oldUri]);
    });

    test('if saving the new registration fails, it is rolled back and the old one is untouched', () async {
      final failing = _FailingWriteStorage(failOnKey: pimStorageKey(newUri));
      final failingRepo = ContainerRepository.withCryptoApi(cryptoApi, failing);
      await failingRepo.save(
        workRecord(method: ContainerUnlockMethod.rememberPassword, pendingPassword: 'pw'),
      );
      failing.data[pimStorageKey(oldUri)] = '485';

      await expectLater(
        failingRepo.relocate(oldUri: oldUri, newUri: newUri),
        throwsA(isA<StateError>()),
      );

      final all = await failingRepo.loadAll();
      expect(all.keys.toList(), [oldUri]);
      expect(await failingRepo.getPassword(oldUri), 'pw');
      expect(failing.data[pimStorageKey(oldUri)], '485');
      expect(failing.data.keys.where((k) => k.contains(newUri)), isEmpty);
      expect(await failingRepo.getPassword(newUri), isNull);
    });
  });
  group('setAutoCloseScreenLockOnly', () {
    test('switches an Immediately container to Screen Lock Only, persists it and changes nothing else', () async {
      await repo.save(
        ContainerRecord(
          uri: shortUri,
          label: 'My vault',
          containerFormat: 'veracrypt',
          unlockMethod: ContainerUnlockMethod.password,
          autoCloseImmediately: true,
          documentProvider: true,
        ),
      );

      final updated = await repo.setAutoCloseScreenLockOnly(shortUri);

      expect(updated, isNotNull);
      expect(updated!.autoCloseScreenLockOnly, isTrue);
      expect(updated.autoCloseImmediately, isFalse);
      expect(updated.autoCloseNever, isFalse);
      expect(updated.autoCloseMins, 0);
      expect(updated.documentProvider, isTrue);
      expect(updated.label, 'My vault');

      final reloaded = await ContainerRepository.withCryptoApi(
        cryptoApi,
        secureStorage,
      ).loadAll();
      final saved = reloaded[shortUri]!;
      expect(saved.autoCloseScreenLockOnly, isTrue);
      expect(saved.autoCloseImmediately, isFalse);
      expect(saved.documentProvider, isTrue);
    });

    test('leaves an unknown container alone and says so', () async {
      expect(await repo.setAutoCloseScreenLockOnly(shortUri), isNull);
    });
  });

}

class _FailingWriteStorage extends _MemorySecureStorage {
  _FailingWriteStorage({required this.failOnKey});
  final String failOnKey;

  @override
  Future<void> write({required String key, required String? value}) async {
    if (key == failOnKey) throw StateError('simulated secure storage failure');
    await super.write(key: key, value: value);
  }
}
