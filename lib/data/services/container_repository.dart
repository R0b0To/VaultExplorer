import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:vaultexplorer/core/utils/sha256.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/api/vault_crypto_api.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';
import 'package:vaultexplorer/core/models/container_format.dart';
import 'package:vaultexplorer/core/models/thumbnail_quality.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/models/thumbnail_cache_mode.dart';
import 'package:vaultexplorer/data/models/thumbnail_settings.dart';
import 'package:vaultexplorer/data/models/vault_delete_after_import_mode.dart';
import 'package:vaultexplorer/data/services/app_secure_storage.dart';
import 'package:vaultexplorer/data/services/private_record_file.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

part 'container_repository.g.dart';

const _kLogTag = 'ContainerRepository';

void _logSwallowed(String method, Object error) {
  VeLog.w(_kLogTag, '$method swallowed error: $error', error);
}

@immutable
class DocumentProviderFolder {
  final String path;
  final bool autoMount;
  const DocumentProviderFolder({required this.path, this.autoMount = false});
  String get name =>
      path.contains('/') ? path.substring(path.lastIndexOf('/') + 1) : path;
  DocumentProviderFolder copyWith({bool? autoMount}) => DocumentProviderFolder(
    path: path,
    autoMount: autoMount ?? this.autoMount,
  );
  Map<String, dynamic> toJson() => {'path': path, 'autoMount': autoMount};
  factory DocumentProviderFolder.fromJson(Map<String, dynamic> j) =>
      DocumentProviderFolder(
        path: j['path'] as String? ?? '',
        autoMount: j['autoMount'] as bool? ?? false,
      );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DocumentProviderFolder &&
          other.path == path &&
          other.autoMount == autoMount;
  @override
  int get hashCode => Object.hash(path, autoMount);
}

enum ContainerUnlockMethod {
  password,
  rememberPassword,
  biometrics,
  pattern,
  pin;

  String get label => switch (this) {
    ContainerUnlockMethod.password => 'Manual Password',
    ContainerUnlockMethod.rememberPassword => 'Remember Password',
    ContainerUnlockMethod.biometrics => 'Biometric Unlock',
    ContainerUnlockMethod.pattern => 'Pattern Unlock',
    ContainerUnlockMethod.pin => 'PIN Unlock',
  };
  String get subtitle => switch (this) {
    ContainerUnlockMethod.password => 'Type the password every time',
    ContainerUnlockMethod.rememberPassword =>
      'Stored securely in Android Keystore',
    ContainerUnlockMethod.biometrics => 'Use fingerprint or face to unlock',
    ContainerUnlockMethod.pattern => 'Draw a pattern to unlock',
    ContainerUnlockMethod.pin => 'Enter a PIN to unlock',
  };
  String getLocalizedLabel(AppLocalizations l10n) => switch (this) {
    ContainerUnlockMethod.password => l10n.unlockMethodManualPassword,
    ContainerUnlockMethod.rememberPassword => l10n.unlockMethodRememberPassword,
    ContainerUnlockMethod.biometrics => l10n.unlockMethodBiometrics,
    ContainerUnlockMethod.pattern => l10n.unlockMethodPattern,
    ContainerUnlockMethod.pin => l10n.unlockMethodPin,
  };
  String getLocalizedSubtitle(AppLocalizations l10n) => switch (this) {
    ContainerUnlockMethod.password => l10n.unlockMethodSubtitlePassword,
    ContainerUnlockMethod.rememberPassword =>
      l10n.unlockMethodSubtitleRememberPassword,
    ContainerUnlockMethod.biometrics => l10n.unlockMethodSubtitleBiometrics,
    ContainerUnlockMethod.pattern => l10n.unlockMethodSubtitlePattern,
    ContainerUnlockMethod.pin => l10n.unlockMethodSubtitlePin,
  };
  IconData get icon => switch (this) {
    ContainerUnlockMethod.password => Icons.key_rounded,
    ContainerUnlockMethod.rememberPassword => Icons.lock_open_rounded,
    ContainerUnlockMethod.biometrics => Icons.fingerprint,
    ContainerUnlockMethod.pattern => Icons.pattern,
    ContainerUnlockMethod.pin => Icons.dialpad_rounded,
  };
  String toJson() => name;
  static ContainerUnlockMethod fromJson(String? value) => switch (value) {
    'password' => ContainerUnlockMethod.password,
    'rememberPassword' => ContainerUnlockMethod.rememberPassword,
    'biometrics' => ContainerUnlockMethod.biometrics,
    'pattern' => ContainerUnlockMethod.pattern,
    'pin' => ContainerUnlockMethod.pin,
    _ => ContainerUnlockMethod.password,
  };
}

@Riverpod(keepAlive: true)
ContainerRepository containerRepository(Ref ref) {
  final cryptoApi = ref.watch(vaultCryptoApiProvider);
  return ContainerRepository.withCryptoApi(
    cryptoApi,
    null,
    // The desktop vault list is kept in a private, encrypted, non-roaming file instead of the Documents folder
    // (which cloud-sync clients such as OneDrive Known Folder Move copy elsewhere). Android keeps its app-private
    // file.
    (Platform.isWindows || Platform.isLinux)
        ? PrivateRecordFile('containers_v2', cryptoApi: cryptoApi)
        : null,
  )
    // Read lazily: only needed when a vault is removed, and it keeps this provider
    // independent of the lifecycle API's own dependencies.
    ..clearVaultOpenPreferences = (uri) =>
        ref.read(vaultLifecycleApiProvider).clearVaultOpenPreferences(uri);
}

/// The string the platform layer uses to key a container's cached derived key.
///
/// It is the record's URI, except for USB drives: their record URI is the
/// synthetic `usb:<deviceName>` while the unlock flow stores, loads and clears
/// the cached key under the bare device name.
String derivedKeyPathForUri(String uri) =>
    uri.startsWith('usb:') ? uri.substring('usb:'.length) : uri;

/// Id of the biometric sentinel key that guards [uri]'s biometric unlock (see
/// `VaultCryptoApi.createBiometricKey`). Keyed by the record URI itself, so
/// every unlock flow addresses the same key.
String vaultBiometricKeyId(String uri) => 'vault:$uri';

/// Secure-storage key under which a container's saved PIM is kept. The config
/// flow writes it; [ContainerRepository.getPim] reads it.
String pimStorageKey(String uri) => 'pim_$uri';

/// Secure-storage key for the PIM of the volume's *current* manual unlock,
/// next to `temp_pw_<uri>`. Lets the config screen offer the credentials that
/// just worked; cleared when the container locks.
String tempPimStorageKey(String uri) => 'temp_pim_$uri';

/// Same idea for the keyfiles typed/picked for the current manual unlock
/// (JSON list of `{uri, name}`), so the config screen can offer them when the
/// user switches the vault to a remembered-credentials unlock method.
String tempKeyfilesStorageKey(String uri) => 'temp_kf_$uri';

class ContainerRepository {
  ContainerRepository._(
    this._clearDerivedKey,
    this._deleteBiometricKey, [
    AppSecureStorage? secure,
    PrivateRecordFile? records,
  ]) : _secure = secure ?? AppSecureStorage.instance,
       _records = records;
  ContainerRepository.withCryptoApi(
    VaultCryptoApi cryptoApi, [
    AppSecureStorage? secure,
    PrivateRecordFile? records,
  ]) : this._(
         cryptoApi.clearDerivedKey,
         cryptoApi.deleteBiometricKey,
         secure,
         records,
       );

  final Future<bool> Function(String filePath, {bool removeExpiry})
  _clearDerivedKey;
  final Future<bool> Function(String id) _deleteBiometricKey;

  /// Tells the platform layer to forget per-vault open options it keeps itself (today: the Cryptomator
  /// key-file backup switch) once a vault is removed. Best effort; unset in tests and non-Android contexts.
  Future<void> Function(String uri)? clearVaultOpenPreferences;
  final AppSecureStorage _secure;

  /// Where the record list is kept on desktop (private, encrypted, non-roaming). Null: the plain
  /// `containers_v2.json` in the app documents folder (Android, where that folder is app-private).
  final PrivateRecordFile? _records;
  Map<String, ContainerRecord>? _cache;

  /// Set when the saved list exists but could not be read safely. The in-memory list is then empty and must not be
  /// saved over the real one; the next load tries again.
  bool _storeLocked = false;

  static Future<File> get _dataFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/containers_v2.json');
  }

  Future<String?> _readStoredText() async {
    final records = _records;
    if (records != null) return records.read();
    final file = await _dataFile;
    if (!await file.exists()) return null;
    return file.readAsString();
  }

  Future<void> _writeStoredText(String text) async {
    final records = _records;
    if (records != null) {
      await records.write(text);
      return;
    }
    await (await _dataFile).writeAsString(text);
  }

  Future<Map<String, ContainerRecord>> loadAll() async {
    await _ensureLoaded();
    return Map.unmodifiable(_cache!);
  }

  Future<List<String>> loadOrder() async {
    await _ensureLoaded();
    return _cache?.keys.toList() ?? [];
  }

  Future<void> save(ContainerRecord record) async {
    await _ensureLoaded();
    _cache![record.uri] = record;
    final needsPassword = record.unlockMethod != ContainerUnlockMethod.password;
    final pwKey = _keystoreKey(record.uri);
    final legacyPwKey = _legacyKeystoreKey(record.uri);
    if (needsPassword && record.pendingPassword != null) {
      await _writeKeyWithLegacyCleanup(
        record.uri,
        pwKey,
        legacyPwKey,
        _legacyKeystoreKey,
        record.pendingPassword!,
      );
    } else if (!needsPassword) {
      // Diagnostic for the "saved password vanished after creating another
      // vault" report: say when a save wipes an existing saved password, and
      // whether the Keystore key had to be truncated (two long URIs sharing
      // their first 135 chars would then share one key).
      try {
        if (await _secure.containsKey(key: pwKey) ||
            (legacyPwKey != pwKey &&
                await _secure.containsKey(key: legacyPwKey))) {
          VeLog.i(
            _kLogTag,
            'save: dropping saved password for ${VeLog.censorUri(record.uri)} '
            '(method=${record.unlockMethod.name})',
          );
        }
      } catch (e) {
        _logSwallowed('save/droppedPasswordDiagnostic', e);
      }
      await _deleteKeyWithLegacyCleanup(
        record.uri,
        pwKey,
        legacyPwKey,
        _legacyKeystoreKey,
      );
    }
    final patternKey = _patternHashKey(record.uri);
    final legacyPatternKey = _legacyPatternHashKey(record.uri);
    if (record.unlockMethod == ContainerUnlockMethod.pattern &&
        record.pendingPatternHash != null) {
      await _writeKeyWithLegacyCleanup(
        record.uri,
        patternKey,
        legacyPatternKey,
        _legacyPatternHashKey,
        record.pendingPatternHash!,
      );
    } else if (record.unlockMethod != ContainerUnlockMethod.pattern) {
      await _deleteKeyWithLegacyCleanup(
        record.uri,
        patternKey,
        legacyPatternKey,
        _legacyPatternHashKey,
      );
    }
    final pinKey = _pinHashKey(record.uri);
    final legacyPinKey = _legacyPinHashKey(record.uri);
    if (record.unlockMethod == ContainerUnlockMethod.pin &&
        record.pendingPinHash != null) {
      await _writeKeyWithLegacyCleanup(
        record.uri,
        pinKey,
        legacyPinKey,
        _legacyPinHashKey,
        record.pendingPinHash!,
      );
    } else if (record.unlockMethod != ContainerUnlockMethod.pin) {
      await _deleteKeyWithLegacyCleanup(
        record.uri,
        pinKey,
        legacyPinKey,
        _legacyPinHashKey,
      );
    }

    // Bookmarks and pins are not part of the record any more: they live with
    // the vault (see VaultMarksStore).

    // documentProviderFolders names paths *inside* the vault; keyfiles names
    // external files used to unlock it. Both go to Keystore-backed storage
    // instead of the clear-text containers file.
    final docFoldersKey = _docFoldersKey(record.uri);
    final legacyDocFoldersKey = _legacyDocFoldersKey(record.uri);
    if (record.documentProviderFolders.isNotEmpty) {
      await _writeKeyWithLegacyCleanup(
        record.uri,
        docFoldersKey,
        legacyDocFoldersKey,
        _legacyDocFoldersKey,
        jsonEncode(
          record.documentProviderFolders.map((f) => f.toJson()).toList(),
        ),
      );
    } else {
      await _deleteKeyWithLegacyCleanup(
        record.uri,
        docFoldersKey,
        legacyDocFoldersKey,
        _legacyDocFoldersKey,
      );
    }

    final keyfilesKey = _keyfilesKey(record.uri);
    final legacyKeyfilesKey = _legacyKeyfilesKey(record.uri);
    if (record.keyfiles.isNotEmpty) {
      await _writeKeyWithLegacyCleanup(
        record.uri,
        keyfilesKey,
        legacyKeyfilesKey,
        _legacyKeyfilesKey,
        jsonEncode(record.keyfiles),
      );
    } else {
      await _deleteKeyWithLegacyCleanup(
        record.uri,
        keyfilesKey,
        legacyKeyfilesKey,
        _legacyKeyfilesKey,
      );
    }

    final compositeCarriersKey = _compositeCarriersKey(record.uri);
    final legacyCompositeCarriersKey = _legacyCompositeCarriersKey(record.uri);
    if (record.compositeCarriers.isNotEmpty) {
      await _writeKeyWithLegacyCleanup(
        record.uri,
        compositeCarriersKey,
        legacyCompositeCarriersKey,
        _legacyCompositeCarriersKey,
        jsonEncode(record.compositeCarriers),
      );
    } else {
      await _deleteKeyWithLegacyCleanup(
        record.uri,
        compositeCarriersKey,
        legacyCompositeCarriersKey,
        _legacyCompositeCarriersKey,
      );
    }

    await _persist();
  }

  Future<void> saveOrder(List<String> orderedUris) async {
    await _ensureLoaded();
    if (_cache == null) return;
    final newCache = <String, ContainerRecord>{};
    for (final uri in orderedUris) {
      if (_cache!.containsKey(uri)) {
        newCache[uri] = _cache![uri]!;
      }
    }
    for (final entry in _cache!.entries) {
      if (!newCache.containsKey(entry.key)) {
        newCache[entry.key] = entry.value;
      }
    }
    _cache = newCache;
    await _persist();
  }

  Future<void> remove(String uri) async {
    await _ensureLoaded();
    _cache!.remove(uri);
    await _deleteKeyWithLegacyCleanup(
      uri,
      _keystoreKey(uri),
      _legacyKeystoreKey(uri),
      _legacyKeystoreKey,
    );
    await _deleteKeyWithLegacyCleanup(
      uri,
      _patternHashKey(uri),
      _legacyPatternHashKey(uri),
      _legacyPatternHashKey,
    );
    await _deleteKeyWithLegacyCleanup(
      uri,
      _pinHashKey(uri),
      _legacyPinHashKey(uri),
      _legacyPinHashKey,
    );
    // Device-only bookmarks/pins of a read-only vault (VaultMarksStore).
    await _secure.delete(key: marksKey(uri));
    await _deleteKeyWithLegacyCleanup(
      uri,
      _docFoldersKey(uri),
      _legacyDocFoldersKey(uri),
      _legacyDocFoldersKey,
    );
    await _deleteKeyWithLegacyCleanup(
      uri,
      _keyfilesKey(uri),
      _legacyKeyfilesKey(uri),
      _legacyKeyfilesKey,
    );
    await _deleteKeyWithLegacyCleanup(
      uri,
      _compositeCarriersKey(uri),
      _legacyCompositeCarriersKey(uri),
      _legacyCompositeCarriersKey,
    );
    try {
      await _secure.delete(key: pimStorageKey(uri));
      await _secure.delete(key: tempPimStorageKey(uri));
      await _secure.delete(key: tempKeyfilesStorageKey(uri));
    } catch (e) {
      _logSwallowed('remove/deletePim', e);
    }
    try {
      await _clearDerivedKey(derivedKeyPathForUri(uri), removeExpiry: true);
    } catch (e) {
      _logSwallowed('remove/clearDerivedKey', e);
    }
    try {
      await _deleteBiometricKey(vaultBiometricKeyId(uri));
    } catch (e) {
      _logSwallowed('remove/deleteBiometricKey', e);
    }
    try {
      await clearVaultOpenPreferences?.call(uri);
    } catch (e) {
      _logSwallowed('remove/clearVaultOpenPreferences', e);
    }
    await _persist();
  }

  /// Turns biometric unlock off for [uri] and puts the vault back on a manual
  /// password. Used when the device's biometrics changed (see
  /// `BiometricEnrollmentGuard`): biometric unlock is only a prompt in front
  /// of the credentials saved for this vault, so once a new fingerprint or
  /// face could pass that prompt those credentials must stop being reachable
  /// by it.
  ///
  /// Everything that existed only to serve the biometric method goes with it
  /// -- the saved password (dropped by [save] for a manual-password record),
  /// the saved PIM and keyfile list, the cached derived key and its expiry,
  /// and the biometric sentinel key -- the same state as choosing "Manual
  /// Password" in the vault's settings. Returns the updated record, or the
  /// record unchanged (null when unknown) if it was not using biometrics.
  Future<ContainerRecord?> revertBiometricsToPassword(String uri) async {
    await _ensureLoaded();
    final record = _cache![uri];
    if (record == null ||
        record.unlockMethod != ContainerUnlockMethod.biometrics) {
      return record;
    }
    final reverted = record.copyWith(
      unlockMethod: ContainerUnlockMethod.password,
      rememberPassword: false,
      cacheDerivedKey: false,
      keyfiles: const [],
    );
    await save(reverted);
    try {
      await _secure.delete(key: pimStorageKey(uri));
    } catch (e) {
      _logSwallowed('revertBiometrics/deletePim', e);
    }
    try {
      await _clearDerivedKey(derivedKeyPathForUri(uri), removeExpiry: true);
    } catch (e) {
      _logSwallowed('revertBiometrics/clearDerivedKey', e);
    }
    try {
      await _deleteBiometricKey(vaultBiometricKeyId(uri));
    } catch (e) {
      _logSwallowed('revertBiometrics/deleteBiometricKey', e);
    }
    return _cache![uri];
  }

  /// Re-registers the vault at [oldUri] as [newUri] after its files were moved
  /// (see `VaultRelocationService`): the same record, in the same place in the
  /// list, with everything that was kept under the old URI re-saved under the
  /// new one -- the saved password, pattern/PIN hash, keyfiles, document-provider
  /// folders, remembered PIM and the device-only bookmarks. Then the old URI's
  /// state is removed, which also drops its cached derived key (and expiry) and
  /// biometric key; both are re-created the next time the vault is unlocked, so
  /// nothing stale is left behind keyed by a location that no longer holds the vault.
  ///
  /// Biometric unlock is *not* re-armed here: its sentinel key must be checked
  /// before it is trusted again (see `BiometricEnrollmentGuard`), which is the
  /// caller's job. The record keeps its unlock method, so the caller can do that
  /// check after this returns, and fall back with [revertBiometricsToPassword].
  ///
  /// If saving the new record fails part-way it is removed again and the error
  /// rethrown, leaving the old registration untouched. Returns the stored record
  /// (without the transient secrets that [save] accepts).
  Future<ContainerRecord> relocate({
    required String oldUri,
    required String newUri,
  }) async {
    await _ensureLoaded();
    final old = _cache![oldUri];
    if (old == null) throw StateError('No vault is registered at $oldUri');
    if (oldUri == newUri) {
      throw ArgumentError.value(newUri, 'newUri', 'must differ from oldUri');
    }
    if (_cache!.containsKey(newUri)) {
      throw StateError('A vault is already registered at $newUri');
    }

    final method = old.unlockMethod;
    final password = method == ContainerUnlockMethod.password
        ? null
        : await getPassword(oldUri);
    final patternHash = method == ContainerUnlockMethod.pattern
        ? await getPatternHash(oldUri)
        : null;
    final pinHash = method == ContainerUnlockMethod.pin
        ? await getPinHash(oldUri)
        : null;

    try {
      await save(
        old.copyWith(
          uri: newUri,
          pendingPassword: password,
          pendingPatternHash: patternHash,
          pendingPinHash: pinHash,
        ),
      );
      // `save` keeps the record it was given; keep only the non-secret part in memory.
      _cache![newUri] = _cache![newUri]!.copyWith();
      await _copySecureEntry(pimStorageKey(oldUri), pimStorageKey(newUri));
      await _copySecureEntry(marksKey(oldUri), marksKey(newUri));
    } catch (e) {
      _logSwallowed('relocate/saveNew', e);
      try {
        await remove(newUri);
      } catch (cleanup) {
        _logSwallowed('relocate/rollback', cleanup);
      }
      rethrow;
    }

    // Put the new record where the old one was, so the vault keeps its place in the list.
    final rebuilt = <String, ContainerRecord>{};
    for (final entry in _cache!.entries) {
      if (entry.key == newUri) continue;
      rebuilt[entry.key] = entry.value;
      if (entry.key == oldUri) rebuilt[newUri] = _cache![newUri]!;
    }
    _cache = rebuilt;

    await remove(oldUri);
    return _cache![newUri]!;
  }

  /// Copies one secure-storage entry to another key when it exists. A missing entry is not an error.
  Future<void> _copySecureEntry(String fromKey, String toKey) async {
    final value = await _secure.read(key: fromKey);
    if (value != null) await _secure.write(key: toKey, value: value);
  }

  /// Switches derived-key caching off for every record whose cached key was
  /// keyed by one of [keyPaths] (see [derivedKeyPathForUri]). Used after the
  /// platform layer purged keys whose lifetime ran out, so the vault stops
  /// caching instead of quietly caching a fresh key on the next unlock.
  ///
  /// Returns how many records changed.
  Future<int> disableDerivedKeyCachingFor(Iterable<String> keyPaths) async {
    await _ensureLoaded();
    final wanted = keyPaths.toSet();
    var changed = 0;
    for (final record in _cache!.values.toList()) {
      if (!record.cacheDerivedKey) continue;
      if (!wanted.contains(derivedKeyPathForUri(record.uri))) continue;
      _cache![record.uri] = record.copyWith(cacheDerivedKey: false);
      changed++;
    }
    if (changed > 0) await _persist();
    return changed;
  }

  /// How many saved vaults carry their own thumbnail settings instead of
  /// following the app-wide default (see
  /// [ContainerRecord.followsGlobalThumbnails]).
  Future<int> countThumbnailOverrides() async {
    await _ensureLoaded();
    return _cache!.values.where((r) => !r.followsGlobalThumbnails).length;
  }

  /// How many saved vaults currently follow the app-wide thumbnail default,
  /// i.e. how many are affected when that default changes.
  Future<int> countFollowingGlobalThumbnails() async {
    await _ensureLoaded();
    return _cache!.values.where((r) => r.followsGlobalThumbnails).length;
  }

  /// Makes every vault follow the app-wide thumbnail default again by
  /// clearing its own thumbnail settings. Returns how many vaults changed.
  ///
  /// Touches nothing but the two thumbnail fields (the records held in
  /// [_cache] never carry secrets, so a [ContainerRecord.copyWith] round
  /// trip here is safe -- same pattern as [disableDerivedKeyCachingFor]).
  Future<int> resetThumbnailOverrides() async {
    await _ensureLoaded();
    var changed = 0;
    for (final record in _cache!.values.toList()) {
      if (record.followsGlobalThumbnails) continue;
      _cache![record.uri] = record.copyWith(
        thumbnailCacheMode: null,
        thumbnailQuality: null,
      );
      changed++;
    }
    if (changed > 0) await _persist();
    return changed;
  }

  /// Switches the container's explicit auto-lock choice to "Screen Lock Only"
  /// -- the closest choice that keeps an exposed container available to other
  /// apps until the screen turns off -- and returns the updated record, or
  /// null for an unknown container. Nothing else about the record changes.
  Future<ContainerRecord?> setAutoCloseScreenLockOnly(String uri) async {
    await _ensureLoaded();
    final existing = _cache![uri];
    if (existing == null) return null;
    final updated = existing.copyWith(
      autoCloseMins: 0,
      autoCloseNever: false,
      autoCloseImmediately: false,
      autoCloseScreenLockOnly: true,
    );
    _cache![uri] = updated;
    await _persist();
    return updated;
  }

  Future<void> setFolderExposed(
    String uri,
    String path, {
    required bool exposed,
    bool autoMount = false,
  }) async {
    await _ensureLoaded();
    final existing = _cache![uri];
    if (existing == null) return;
    final folders = existing.documentProviderFolders
        .where((f) => f.path != path)
        .toList();
    if (exposed) {
      folders.add(DocumentProviderFolder(path: path, autoMount: autoMount));
    }
    _cache![uri] = existing.copyWith(documentProviderFolders: folders);
    await _persistDocumentProviderFolders(uri, folders);
    await _persist();
  }

  Future<void> setFolderAutoMount(
    String uri,
    String path,
    bool autoMount,
  ) async {
    await _ensureLoaded();
    final existing = _cache![uri];
    if (existing == null) return;
    final folders = existing.documentProviderFolders
        .map((f) => f.path == path ? f.copyWith(autoMount: autoMount) : f)
        .toList();
    _cache![uri] = existing.copyWith(documentProviderFolders: folders);
    await _persistDocumentProviderFolders(uri, folders);
    await _persist();
  }

  Future<void> _persistDocumentProviderFolders(
    String uri,
    List<DocumentProviderFolder> folders,
  ) async {
    final key = _docFoldersKey(uri);
    final legacyKey = _legacyDocFoldersKey(uri);
    if (folders.isNotEmpty) {
      await _writeKeyWithLegacyCleanup(
        uri,
        key,
        legacyKey,
        _legacyDocFoldersKey,
        jsonEncode(folders.map((f) => f.toJson()).toList()),
      );
    } else {
      await _deleteKeyWithLegacyCleanup(
        uri,
        key,
        legacyKey,
        _legacyDocFoldersKey,
      );
    }
  }

  Future<String?> getPassword(String uri) => _readWithLegacyFallback(
    uri,
    _keystoreKey(uri),
    _legacyKeystoreKey(uri),
    _legacyKeystoreKey,
  );

  Future<String?> getPatternHash(String uri) => _readWithLegacyFallback(
    uri,
    _patternHashKey(uri),
    _legacyPatternHashKey(uri),
    _legacyPatternHashKey,
  );

  Future<String?> getPinHash(String uri) => _readWithLegacyFallback(
    uri,
    _pinHashKey(uri),
    _legacyPinHashKey(uri),
    _legacyPinHashKey,
  );

  /// The saved VeraCrypt PIM for [uri], or null when none was saved (PIM 0 /
  /// default iterations). Written by the container config flow under
  /// [pimStorageKey]; the unlock flows that replay saved credentials
  /// (pattern, PIN, biometrics) need it because a PIM changes the header key
  /// derivation -- password + keyfiles alone derive the wrong key.
  Future<String?> getPim(String uri) async {
    try {
      final pim = (await _secure.read(key: pimStorageKey(uri)))?.trim();
      return (pim == null || pim.isEmpty) ? null : pim;
    } catch (e) {
      _logSwallowed('getPim', e);
      return null;
    }
  }

  /// Saves [pim] as [uri]'s remembered PIM, or clears it when [pim] is null or
  /// 0 (default iterations, nothing to remember). Best-effort, like [getPim].
  Future<void> setPim(String uri, int? pim) =>
      _writeOrDeletePim(pimStorageKey(uri), pim, 'setPim');

  /// Same for the temporary PIM of the current manual unlock.
  Future<void> setTempPim(String uri, int? pim) =>
      _writeOrDeletePim(tempPimStorageKey(uri), pim, 'setTempPim');

  Future<void> _writeOrDeletePim(String key, int? pim, String method) async {
    try {
      if (pim != null && pim > 0) {
        await _secure.write(key: key, value: '$pim');
      } else {
        await _secure.delete(key: key);
      }
    } catch (e) {
      _logSwallowed(method, e);
    }
  }

  /// Keyfiles of the current manual unlock, or empty when none were kept.
  /// Entries are `{uri, name}` maps, the same shape as [ContainerRecord.keyfiles].
  Future<List<Map<String, String>>> getTempKeyfiles(String uri) async {
    try {
      final raw = await _secure.read(key: tempKeyfilesStorageKey(uri));
      if (raw == null || raw.isEmpty) return const [];
      return [
        for (final item in jsonDecode(raw) as List<dynamic>)
          if (item is Map && item['uri'] is String)
            {
              'uri': item['uri'] as String,
              'name': (item['name'] as String?) ?? '',
            },
      ];
    } catch (e) {
      _logSwallowed('getTempKeyfiles', e);
      return const [];
    }
  }

  /// Keeps [keyfiles] next to `temp_pw_<uri>` until the container locks, or
  /// clears them when the list is empty. Best-effort, like [setTempPim].
  Future<void> setTempKeyfiles(
    String uri,
    List<Map<String, String>> keyfiles,
  ) async {
    try {
      if (keyfiles.isEmpty) {
        await _secure.delete(key: tempKeyfilesStorageKey(uri));
      } else {
        await _secure.write(
          key: tempKeyfilesStorageKey(uri),
          value: jsonEncode(keyfiles),
        );
      }
    } catch (e) {
      _logSwallowed('setTempKeyfiles', e);
    }
  }

  void invalidate() => _cache = null;

  bool _sharesLegacyKey(
    String uri,
    String legacyKey,
    String Function(String) legacyKeyExtractor, [
    Iterable<String>? otherUris,
  ]) {
    final others =
        otherUris ??
        (_cache?.keys.where((u) => u != uri) ?? const Iterable<String>.empty());
    return others.any((u) => legacyKeyExtractor(u) == legacyKey);
  }

  bool _shouldDeleteLegacyKey(
    String uri,
    String legacyKey,
    String Function(String) legacyKeyExtractor, [
    Iterable<String>? otherUris,
  ]) {
    return !_sharesLegacyKey(uri, legacyKey, legacyKeyExtractor, otherUris);
  }

  Future<void> _deleteKeyWithLegacyCleanup(
    String uri,
    String key,
    String legacyKey,
    String Function(String) legacyKeyExtractor,
  ) async {
    await _secure.delete(key: key);
    if (legacyKey != key &&
        _shouldDeleteLegacyKey(uri, legacyKey, legacyKeyExtractor)) {
      await _secure.delete(key: legacyKey);
    }
  }

  Future<void> _writeKeyWithLegacyCleanup(
    String uri,
    String key,
    String legacyKey,
    String Function(String) legacyKeyExtractor,
    String value,
  ) async {
    await _secure.write(key: key, value: value);
    if (legacyKey != key &&
        _shouldDeleteLegacyKey(uri, legacyKey, legacyKeyExtractor)) {
      await _secure.delete(key: legacyKey);
    }
  }

  Future<String?> _readWithLegacyFallback(
    String uri,
    String key,
    String legacyKey,
    String Function(String) legacyKeyExtractor,
  ) async {
    final value = await _secure.read(key: key);
    if (value != null) return value;

    if (key != legacyKey) {
      final legacyValue = await _secure.read(key: legacyKey);
      if (legacyValue != null) {
        await _secure.write(key: key, value: legacyValue);
        await _ensureLoaded();
        if (_shouldDeleteLegacyKey(uri, legacyKey, legacyKeyExtractor)) {
          await _secure.delete(key: legacyKey);
        }
        return legacyValue;
      }
    }
    return null;
  }

  Future<void> _migrateLegacySecureKey(
    String uri,
    String key,
    String legacyKey,
    String Function(String) legacyKeyExtractor,
    String value,
    Iterable<String> otherUris,
  ) async {
    try {
      await _secure.write(key: key, value: value);
      if (_shouldDeleteLegacyKey(
        uri,
        legacyKey,
        legacyKeyExtractor,
        otherUris,
      )) {
        await _secure.delete(key: legacyKey);
      }
    } catch (e) {
      _logSwallowed('_migrateLegacySecureKey', e);
    }
  }

  static String _scopedKey(String prefix, String uri, int legacyLimit) {
    final encoded = base64Url.encode(utf8.encode(uri));
    if (encoded.length <= legacyLimit) {
      return '$prefix$encoded';
    }
    final hash = sha256Hex(utf8.encode(uri));
    final head = encoded.substring(0, math.min(50, encoded.length));
    return '$prefix${head}_$hash';
  }

  static String _legacyScopedKey(String prefix, String uri, int legacyLimit) {
    final encoded = base64Url.encode(utf8.encode(uri));
    final trimmed = encoded.length > legacyLimit
        ? encoded.substring(0, legacyLimit)
        : encoded;
    return '$prefix$trimmed';
  }

  static String _keystoreKey(String uri) => _scopedKey('vc2_pw_', uri, 180);
  static String _legacyKeystoreKey(String uri) =>
      _legacyScopedKey('vc2_pw_', uri, 180);

  static String _patternHashKey(String uri) =>
      _scopedKey('vc2_pattern_', uri, 170);
  static String _legacyPatternHashKey(String uri) =>
      _legacyScopedKey('vc2_pattern_', uri, 170);

  static String _pinHashKey(String uri) =>
      _scopedKey('vc2_pin_hash_', uri, 170);
  static String _legacyPinHashKey(String uri) =>
      _legacyScopedKey('vc2_pin_hash_', uri, 170);

  /// Where a *read-only* vault's bookmarks and pins are kept on this device.
  /// Writable vaults keep theirs inside the vault. Not read at startup (it is
  /// not one of the prefixes `_hydrate` asks for), so a locked vault's marks
  /// are never decrypted or held in memory.
  static String marksKey(String uri) => _scopedKey('vc2_marks_', uri, 170);

  static String _docFoldersKey(String uri) =>
      _scopedKey('vc2_docfolders_', uri, 170);
  static String _legacyDocFoldersKey(String uri) =>
      _legacyScopedKey('vc2_docfolders_', uri, 170);

  static String _keyfilesKey(String uri) =>
      _scopedKey('vc2_keyfiles_', uri, 170);
  static String _legacyKeyfilesKey(String uri) =>
      _legacyScopedKey('vc2_keyfiles_', uri, 170);

  static String _compositeCarriersKey(String uri) =>
      _scopedKey('vc2_composite_carriers_', uri, 170);
  static String _legacyCompositeCarriersKey(String uri) =>
      _legacyScopedKey('vc2_composite_carriers_', uri, 170);

  @visibleForTesting
  static String keystoreKey(String uri) => _keystoreKey(uri);
  @visibleForTesting
  static String legacyKeystoreKey(String uri) => _legacyKeystoreKey(uri);

  @visibleForTesting
  static String patternHashKey(String uri) => _patternHashKey(uri);
  @visibleForTesting
  static String legacyPatternHashKey(String uri) => _legacyPatternHashKey(uri);

  @visibleForTesting
  static String pinHashKey(String uri) => _pinHashKey(uri);
  @visibleForTesting
  static String legacyPinHashKey(String uri) => _legacyPinHashKey(uri);

  @visibleForTesting
  static String docFoldersKey(String uri) => _docFoldersKey(uri);
  @visibleForTesting
  static String legacyDocFoldersKey(String uri) => _legacyDocFoldersKey(uri);

  @visibleForTesting
  static String keyfilesKey(String uri) => _keyfilesKey(uri);
  @visibleForTesting
  static String legacyKeyfilesKey(String uri) => _legacyKeyfilesKey(uri);

  @visibleForTesting
  static String compositeCarriersKey(String uri) => _compositeCarriersKey(uri);
  @visibleForTesting
  static String legacyCompositeCarriersKey(String uri) =>
      _legacyCompositeCarriersKey(uri);

  /// The hydrate currently running, if any. _hydrate() installs an empty
  /// `_cache` before it has read anything, so without this a second caller
  /// arriving mid-hydrate (the file browser's init fires two overlapping
  /// loadAll() calls) saw `_cache != null`, skipped the wait, and got back an
  /// empty or partly filled map; callers that didn't skip it hydrated a
  /// second time in parallel.
  Future<void>? _hydrateInFlight;

  Future<void> _ensureLoaded() async {
    final inFlight = _hydrateInFlight;
    if (inFlight != null) return inFlight;
    if (_cache == null || _storeLocked) {
      await (_hydrateInFlight = _hydrate().whenComplete(() {
        _hydrateInFlight = null;
      }));
    }
  }

  Future<void> _hydrate() async {
    _cache = {};
    _storeLocked = false;
    try {
      final String? stored;
      try {
        stored = await _readStoredText();
      } on PrivateRecordUnavailable catch (e) {
        // The saved list is there but its key could not be fetched (a locked or slow key store). Do not carry on
        // with an empty list that the next save would write over it: refuse saves and retry on the next load.
        _storeLocked = true;
        VeLog.w(_kLogTag, '_hydrate: saved vault list is not readable right now', e);
        return;
      }
      if (stored == null) return;
      final list = jsonDecode(stored) as List<dynamic>;

      // Fetch all secure encrypted preferences. Isolated so that transient Keystore
      // delays or errors on cold start do not wipe out valid container records from disk.
      Map<String, String> secureData = const {};
      try {
        // Only the per-container metadata keys below are needed here. Asking
        // for just those means the remembered-password (`vc2_pw_`) and
        // pattern/PIN-hash entries are never decrypted or handed to Dart on
        // cold start.
        secureData = await _secure.readAllWithPrefixes(const [
          'vc2_docfolders_',
          'vc2_keyfiles_',
          'vc2_composite_carriers_',
        ]);
      } catch (e) {
        VeLog.w(
          _kLogTag,
          '_hydrate: Failed to read secure storage, proceeding with plain container records',
          e,
        );
      }

      final allUris = list
          .map((item) => (item as Map)['uri'] as String? ?? '')
          .where((u) => u.isNotEmpty)
          .toList();
      final migrations = <Future<void>>[];

      for (final item in list) {
        final rawRecord = ContainerRecord.fromJson(
          item as Map<String, dynamic>,
        );

        final otherUris = allUris.where((u) => u != rawRecord.uri);

        String? readSecureWithFallback(
          String key,
          String legacyKey,
          String Function(String) legacyExtractor,
        ) {
          final val = secureData[key];
          if (val != null) return val;
          if (key != legacyKey) {
            final legacyVal = secureData[legacyKey];
            if (legacyVal != null) {
              migrations.add(
                _migrateLegacySecureKey(
                  rawRecord.uri,
                  key,
                  legacyKey,
                  legacyExtractor,
                  legacyVal,
                  otherUris,
                ),
              );
              return legacyVal;
            }
          }
          return null;
        }

        // Read the encrypted paths back from Keystore
        final docFoldersJson = readSecureWithFallback(
          _docFoldersKey(rawRecord.uri),
          _legacyDocFoldersKey(rawRecord.uri),
          _legacyDocFoldersKey,
        );
        final keyfilesJson = readSecureWithFallback(
          _keyfilesKey(rawRecord.uri),
          _legacyKeyfilesKey(rawRecord.uri),
          _legacyKeyfilesKey,
        );
        final compositeCarriersJson = readSecureWithFallback(
          _compositeCarriersKey(rawRecord.uri),
          _legacyCompositeCarriersKey(rawRecord.uri),
          _legacyCompositeCarriersKey,
        );

        final docFolders = docFoldersJson != null
            ? (jsonDecode(docFoldersJson) as List<dynamic>)
                  .map(
                    (e) => DocumentProviderFolder.fromJson(
                      Map<String, dynamic>.from(e as Map),
                    ),
                  )
                  .toList()
            : <DocumentProviderFolder>[];
        final keyfiles = keyfilesJson != null
            ? (jsonDecode(keyfilesJson) as List<dynamic>)
                  .map((e) => Map<String, String>.from(e as Map))
                  .toList()
            : <Map<String, String>>[];
        final compositeCarriers = compositeCarriersJson != null
            ? (jsonDecode(compositeCarriersJson) as List<dynamic>)
                  .map((e) => Map<String, String>.from(e as Map))
                  .toList()
            : <Map<String, String>>[];

        final secureRecord = rawRecord.copyWith(
          documentProviderFolders: docFolders,
          keyfiles: keyfiles,
          compositeCarriers: compositeCarriers,
        );

        _cache![secureRecord.uri] = secureRecord;
      }

      if (migrations.isNotEmpty) {
        try {
          await Future.wait(migrations);
        } catch (e) {
          _logSwallowed('_hydrate/migrations', e);
        }
      }
    } catch (e) {
      VeLog.e(_kLogTag, '_hydrate: Failed to read container data file', e);
      _cache = {};
    }
  }

  Future<void> _persist() async {
    // Session-only mode: nothing that identifies a vault reaches the disk; the list lives in memory until exit.
    if (_records != null && SessionOnlyMode.enabled) return;
    if (_storeLocked) {
      VeLog.w(_kLogTag, '_persist: skipped, the saved vault list could not be opened');
      return;
    }
    try {
      // .toJson() inherently excludes the secure paths so they are never written to the clear-text file.
      final list = _cache!.values.map((r) => r.toJson()).toList();
      await _writeStoredText(jsonEncode(list));
    } on PrivateRecordUnavailable catch (e) {
      _storeLocked = true;
      VeLog.w(_kLogTag, '_persist: saved vault list is not writable right now', e);
    } catch (e) {
      _logSwallowed('_persist', e);
    }
  }
}

class ContainerRecord {
  final String uri;
  final String label;
  final bool rememberPassword;
  final ContainerUnlockMethod unlockMethod;
  final int autoCloseMins;
  // Distinct from "autoCloseMins == 0", which just means "no per-container
  // inactivity timer configured" and is also the default for every
  // never-touched container -- see the "never autolock" bug writeup this
  // field fixes. This flag is only ever true when the user has explicitly
  // picked "Never" in the per-container Auto-Lock Duration picker, and it's
  // what exempts this container from the app-wide lock-all sweep
  // (VaultDashboardScreen._lockAllMountedContainers) triggered by
  // SessionLockController / "Lock containers on screen lock". Records
  // written before this field existed have no key for it in the JSON file
  // and deserialize to false, so upgrading never silently exempts an
  // existing container from that security feature.
  final bool autoCloseNever;
  // The other explicit extreme alongside autoCloseNever: true only when the
  // user has explicitly picked "Immediately" in the per-container Auto-Lock
  // Duration picker. Stored separately rather than folded into autoCloseMins
  // because 0 there already means "App Default" (or "Never", disambiguated
  // by autoCloseNever above) -- "Immediately" needs a third state that isn't
  // spelled with autoCloseMins alone. Mutually exclusive with autoCloseNever
  // by construction (the picker only ever sets one at a time). Like
  // autoCloseNever, this also exempts the container from the app-wide
  // lock-all sweep (VaultDashboardScreen._lockAllMountedContainers) -- but
  // unlike an explicit duration or "Never", it isn't handled by that sweep's
  // timing or by the per-container inactivity timer (scheduleAutoClose):
  // a 0-minute foreground idle timer would re-lock the container almost
  // instantly after every tap, since the timer re-arms on every interaction
  // app-wide. Instead this is enforced directly by SessionLockController on
  // real screen-off/backgrounding events -- see handleScreenOff and
  // handleAppLifecycleState's use of lockImmediateOverrideContainers.
  // Records written before this field existed have no key for it in the
  // JSON file and deserialize to false, same reasoning as autoCloseNever.
  final bool autoCloseImmediately;
  // A third explicit extreme, alongside autoCloseNever and
  // autoCloseImmediately: true only when the user has explicitly picked
  // "Screen Lock Only" in the per-container Auto-Lock Duration picker.
  // Like autoCloseImmediately, this locks with no delay -- but only in
  // response to a genuine screen-off/device-lock signal, deliberately NOT
  // in response to plain app backgrounding (switching to another app while
  // the screen stays on), which autoCloseImmediately treats the same as a
  // screen-off. Mutually exclusive with autoCloseNever and
  // autoCloseImmediately by construction (the picker only ever sets one at
  // a time). Also exempts the container from the app-wide lock-all sweep,
  // same as the other two -- but is enforced through its own dedicated
  // path, never the per-container inactivity timer (which a 0-minute
  // foreground idle timer can't safely stand in for -- see
  // autoCloseImmediately's comment) and never the app-lifecycle-resumed
  // path that autoCloseImmediately also hooks into (that's exactly the
  // "plain backgrounding" case this flag is meant to ignore). See
  // SessionLockController.handleScreenOff's use of
  // lockScreenLockOnlyContainers. Records written before this field
  // existed have no key for it in the JSON file and deserialize to false,
  // same reasoning as autoCloseNever.
  final bool autoCloseScreenLockOnly;
  final bool documentProvider;
  final List<DocumentProviderFolder> documentProviderFolders;
  final ThumbnailCacheMode? thumbnailCacheMode;
  final ThumbnailQuality? thumbnailQuality;
  final ThumbnailCacheMode? galleryMetadataCacheMode;
  final ThumbnailCacheMode? musicIndexCacheMode;
  final bool cacheDerivedKey;
  final VaultDeleteAfterImportMode vaultDeleteAfterImportMode;

  /// Persistent default used to initialize the read-only choice on each
  /// unlock. The unlock screen's current read-only toggle is session-only.
  final bool alwaysOpenReadOnly;

  /// Per-vault desktop OS mount strategy (`inherit`, `automatic`, `driveLetter`,
  /// or `folder`). Unused on Android.
  final DesktopMountMode mountLocationMode;

  /// Preferred Windows drive letter (`D`..`Z`) when [mountLocationMode] is
  /// [DesktopMountMode.driveLetter] (preserved across mode switches).
  final String? mountDriveLetter;

  /// Chosen parent directory when [mountLocationMode] is [DesktopMountMode.folder]
  /// (preserved across mode switches).
  final String? mountFolder;
  final String? pendingPassword;
  final String? pendingPatternHash;
  final String? pendingPinHash;
  final int cipherId;
  final int hashId;
  final String containerFormat;
  final List<Map<String, String>> keyfiles;
  // The carrier files making up a composite/distributed container -- see
  // isCompositeSource. Deliberately excluded from the cleartext JSON file
  // and Keystore-encrypted instead, same as `keyfiles`: this list is the
  // one thing that actually reveals which otherwise-unrelated files are
  // secretly linked together, which is exactly the metadata a distributed
  // hidden volume is meant to avoid ever writing down in the clear.
  final List<Map<String, String>> compositeCarriers;

  const ContainerRecord({
    required this.uri,
    required this.label,
    this.rememberPassword = false,
    this.unlockMethod = ContainerUnlockMethod.password,
    this.autoCloseMins = 0,
    this.autoCloseNever = false,
    this.autoCloseImmediately = false,
    this.autoCloseScreenLockOnly = false,
    this.documentProvider = false,
    this.documentProviderFolders = const [],
    this.thumbnailCacheMode,
    this.thumbnailQuality,
    this.galleryMetadataCacheMode,
    this.musicIndexCacheMode,
    this.alwaysOpenReadOnly = false,
    this.mountLocationMode = DesktopMountMode.inherit,
    this.mountDriveLetter,
    this.mountFolder,
    this.cacheDerivedKey = false,
    this.vaultDeleteAfterImportMode = VaultDeleteAfterImportMode.inherit,
    this.pendingPassword,
    this.pendingPatternHash,
    this.pendingPinHash,
    this.cipherId = 255,
    this.hashId = 255,
    this.containerFormat = 'veracrypt',
    this.keyfiles = const [],
    this.compositeCarriers = const [],
  });

  bool get isUsbSource => uri.startsWith('usb:');
  bool get isCompositeSource => uri.startsWith('composite:');

  /// Effective per-vault mount preference passed to the desktop engine.
  DesktopMountTarget get desktopMountTarget => DesktopMountTarget(
    mode: mountLocationMode,
    driveLetter: DesktopMountPreferences.normalizeDriveLetter(mountDriveLetter),
    folder: DesktopMountPreferences.normalizeFolder(mountFolder),
  );

  /// Whether this container should be skipped by the app-wide lock-all
  /// sweep (VaultDashboardScreen._lockAllMountedContainers, triggered by
  /// SessionLockController on the global auto-lock timeout or screen lock).
  /// True when the user explicitly configured this specific container to
  /// "Never" (autoCloseNever), "Immediately" (autoCloseImmediately),
  /// "Screen Lock Only" (autoCloseScreenLockOnly), or an explicit duration
  /// (autoCloseMins > 0). Only false when the container follows "App
  /// Default" (autoCloseMins == 0 && !autoCloseNever && !autoCloseImmediately
  /// && !autoCloseScreenLockOnly), which is also the default for every
  /// container that's never had this setting touched.
  bool get isExemptFromGlobalLock =>
      autoCloseNever ||
      autoCloseImmediately ||
      autoCloseScreenLockOnly ||
      autoCloseMins > 0;

  /// True when this vault has no thumbnail settings of its own and so
  /// follows the app-wide default. A record stores that as both thumbnail
  /// fields being null -- the same shape every record written before the
  /// "use global default" option already had if the settings were never
  /// touched.
  bool get followsGlobalThumbnails =>
      thumbnailCacheMode == null && thumbnailQuality == null;

  /// True when this vault follows the app-wide gallery metadata index choice.
  bool get followsGlobalGalleryMetadata => galleryMetadataCacheMode == null;

  /// True when this vault follows the app-wide music-index storage choice.
  bool get followsGlobalMusicIndex => musicIndexCacheMode == null;

  /// This vault's own thumbnail settings, or null when it follows the
  /// app-wide default. [global] only fills in a half that an older record
  /// never stored (a record can predate [thumbnailQuality]), so such a vault
  /// keeps the behaviour it always had: its own mode, the default quality.
  ThumbnailSettings? ownThumbnailSettings({required ThumbnailSettings global}) {
    if (followsGlobalThumbnails) return null;
    return ThumbnailSettings(
      cacheMode: thumbnailCacheMode ?? global.cacheMode,
      quality: thumbnailQuality ?? global.quality,
    );
  }

  ContainerRecord copyWith({
    String? uri,
    String? label,
    bool? rememberPassword,
    ContainerUnlockMethod? unlockMethod,
    int? autoCloseMins,
    bool? autoCloseNever,
    bool? autoCloseImmediately,
    bool? autoCloseScreenLockOnly,
    bool? documentProvider,
    List<DocumentProviderFolder>? documentProviderFolders,
    Object? thumbnailCacheMode = _keep,
    Object? thumbnailQuality = _keep,
    Object? galleryMetadataCacheMode = _keep,
    Object? musicIndexCacheMode = _keep,
    bool? cacheDerivedKey,
    VaultDeleteAfterImportMode? vaultDeleteAfterImportMode,
    bool? alwaysOpenReadOnly,
    DesktopMountMode? mountLocationMode,
    Object? mountDriveLetter = _keep,
    Object? mountFolder = _keep,
    String? pendingPassword,
    String? pendingPatternHash,
    String? pendingPinHash,
    int? cipherId,
    int? hashId,
    String? containerFormat,
    List<Map<String, String>>? keyfiles,
    List<Map<String, String>>? compositeCarriers,
  }) {
    return ContainerRecord(
      uri: uri ?? this.uri,
      label: label ?? this.label,
      rememberPassword: rememberPassword ?? this.rememberPassword,
      unlockMethod: unlockMethod ?? this.unlockMethod,
      autoCloseMins: autoCloseMins ?? this.autoCloseMins,
      autoCloseNever: autoCloseNever ?? this.autoCloseNever,
      autoCloseImmediately: autoCloseImmediately ?? this.autoCloseImmediately,
      autoCloseScreenLockOnly:
          autoCloseScreenLockOnly ?? this.autoCloseScreenLockOnly,
      documentProvider: documentProvider ?? this.documentProvider,
      documentProviderFolders:
          documentProviderFolders ?? this.documentProviderFolders,
      thumbnailCacheMode: thumbnailCacheMode == _keep
          ? this.thumbnailCacheMode
          : thumbnailCacheMode as ThumbnailCacheMode?,
      thumbnailQuality: thumbnailQuality == _keep
          ? this.thumbnailQuality
          : thumbnailQuality as ThumbnailQuality?,
      galleryMetadataCacheMode: galleryMetadataCacheMode == _keep
          ? this.galleryMetadataCacheMode
          : galleryMetadataCacheMode as ThumbnailCacheMode?,
      musicIndexCacheMode: musicIndexCacheMode == _keep
          ? this.musicIndexCacheMode
          : musicIndexCacheMode as ThumbnailCacheMode?,
      cacheDerivedKey: cacheDerivedKey ?? this.cacheDerivedKey,
      vaultDeleteAfterImportMode:
          vaultDeleteAfterImportMode ?? this.vaultDeleteAfterImportMode,
      alwaysOpenReadOnly: alwaysOpenReadOnly ?? this.alwaysOpenReadOnly,
      mountLocationMode: mountLocationMode ?? this.mountLocationMode,
      mountDriveLetter: mountDriveLetter == _keep
          ? this.mountDriveLetter
          : DesktopMountPreferences.normalizeDriveLetter(
              mountDriveLetter as String?,
            ),
      mountFolder: mountFolder == _keep
          ? this.mountFolder
          : DesktopMountPreferences.normalizeFolder(mountFolder as String?),
      pendingPassword: pendingPassword,
      pendingPatternHash: pendingPatternHash,
      pendingPinHash: pendingPinHash,
      cipherId: cipherId ?? this.cipherId,
      hashId: hashId ?? this.hashId,
      containerFormat: containerFormat ?? this.containerFormat,
      keyfiles: keyfiles ?? this.keyfiles,
      compositeCarriers: compositeCarriers ?? this.compositeCarriers,
    );
  }

  Map<String, dynamic> toJson() => {
    'uri': uri,
    'label': label,
    'rememberPassword': rememberPassword,
    'unlockMethod': unlockMethod.toJson(),
    'autoCloseMins': autoCloseMins,
    'autoCloseNever': autoCloseNever,
    'autoCloseImmediately': autoCloseImmediately,
    'autoCloseScreenLockOnly': autoCloseScreenLockOnly,
    'documentProvider': documentProvider,
    if (thumbnailCacheMode != null)
      'thumbnailCacheMode': thumbnailCacheMode!.toJson(),
    if (thumbnailQuality != null)
      'thumbnailQuality': thumbnailQuality!.toJson(),
    if (galleryMetadataCacheMode != null)
      'galleryMetadataCacheMode': galleryMetadataCacheMode!.toJson(),
    if (musicIndexCacheMode != null)
      'musicIndexCacheMode': musicIndexCacheMode!.toJson(),
    'cacheDerivedKey': cacheDerivedKey,
    'vaultDeleteAfterImportMode': vaultDeleteAfterImportMode.toJson(),
    'alwaysOpenReadOnly': alwaysOpenReadOnly,
    if (mountLocationMode != DesktopMountMode.inherit)
      'mountLocationMode': mountLocationMode.storageName,
    'mountDriveLetter': ?DesktopMountPreferences.normalizeDriveLetter(
      mountDriveLetter,
    ),
    'mountFolder': ?DesktopMountPreferences.normalizeFolder(mountFolder),
    'cipherId': cipherId,
    'hashId': hashId,
    'containerFormat': containerFormat,

    // EXCLUDED FOR SECURITY: `documentProviderFolders`, `keyfiles`, and
    // `compositeCarriers` all name paths on disk (inside the vault,
    // external keyfiles, or -- for
    // compositeCarriers -- the carrier files a distributed container is
    // secretly split across) and are Keystore-encrypted instead of being
    // serialized into this clear-text file.
  };

  factory ContainerRecord.fromJson(Map<String, dynamic> j) {
    final method = ContainerUnlockMethod.fromJson(j['unlockMethod'] as String?);
    return ContainerRecord(
      uri: j['uri'] as String,
      label: j['label'] as String? ?? '',
      rememberPassword: method != ContainerUnlockMethod.password,
      unlockMethod: method,
      autoCloseMins: j['autoCloseMins'] as int? ?? 0,
      // Absent (pre-upgrade records) -> false, i.e. not exempt. See the
      // field doc comment above for why this default matters.
      autoCloseNever: j['autoCloseNever'] as bool? ?? false,
      autoCloseImmediately: j['autoCloseImmediately'] as bool? ?? false,
      autoCloseScreenLockOnly: j['autoCloseScreenLockOnly'] as bool? ?? false,
      documentProvider: j['documentProvider'] as bool? ?? false,
      // Populated from secure storage in _hydrate(), not from this file.
      documentProviderFolders: const [],
      thumbnailCacheMode: j.containsKey('thumbnailCacheMode')
          ? ThumbnailCacheMode.fromJson(j['thumbnailCacheMode'] as String?)
          : null,
      thumbnailQuality: j.containsKey('thumbnailQuality')
          ? ThumbnailQuality.fromJson(j['thumbnailQuality'])
          : null,
      galleryMetadataCacheMode: j.containsKey('galleryMetadataCacheMode')
          ? ThumbnailCacheMode.fromJson(
              j['galleryMetadataCacheMode'] as String?,
            )
          : null,
      musicIndexCacheMode: j.containsKey('musicIndexCacheMode')
          ? ThumbnailCacheMode.fromJson(j['musicIndexCacheMode'] as String?)
          : null,
      cacheDerivedKey: j['cacheDerivedKey'] as bool? ?? false,
      vaultDeleteAfterImportMode: VaultDeleteAfterImportMode.fromJson(
        j['vaultDeleteAfterImportMode'] as String?,
      ),
      // Before this setting existed, the unlock screen's read-only toggle
      // was persisted under `readOnly`. Preserve that preference as the new
      // default when upgrading an existing record.
      alwaysOpenReadOnly:
          j['alwaysOpenReadOnly'] as bool? ?? j['readOnly'] as bool? ?? false,
      mountLocationMode: DesktopMountMode.fromStorageName(
        j['mountLocationMode'] as String?,
      ),
      mountDriveLetter: DesktopMountPreferences.normalizeDriveLetter(
        j['mountDriveLetter'] as String?,
      ),
      mountFolder: DesktopMountPreferences.normalizeFolder(
        j['mountFolder'] as String?,
      ),
      cipherId: j['cipherId'] as int? ?? 255,
      hashId: j['hashId'] as int? ?? 255,
      containerFormat: j['containerFormat'] as String? ?? 'veracrypt',
      // Populated from secure storage in _hydrate(), not from this file.
      keyfiles: const [],
      compositeCarriers: const [],
    );
  }
}

extension ContainerRecordFormatX on ContainerRecord {
  ContainerFormat get format => ContainerFormat.fromWire(containerFormat);
}

const _keep = Object();
