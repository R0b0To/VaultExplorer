import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/core/api/vault_lifecycle_api.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/core/widgets/inputs/auto_lock_duration_options.dart'
    show
        kImmediateAutoLockDuration,
        kInheritAutoLockDuration,
        kScreenLockOnlyAutoLockDuration;
import 'package:vaultexplorer/data/models/container_format.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/thumbnail_cache_mode.dart';
import 'package:vaultexplorer/data/models/thumbnail_quality.dart';
import 'package:vaultexplorer/data/models/thumbnail_settings.dart';
import 'package:vaultexplorer/data/models/vault_delete_after_import_mode.dart';
import 'package:vaultexplorer/data/services/app_secure_storage.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/biometric_enrollment_guard.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/data/services/file_manager_toolbar_service.dart';
import 'package:vaultexplorer/data/services/thumbnail_cache_service.dart';

part 'container_config_controller.g.dart';

/// [ContainerConfigState.derivedKeyLifetimeDays] value meaning "no expiry":
/// the cached key stays until caching is switched off.
const int kNoDerivedKeyExpiry = 0;

/// Picker-only sentinel meaning "leave the expiry that is already stored
/// alone". Never stored in state; see [ContainerConfigController.setDerivedKeyLifetimeDays].
const int kKeepDerivedKeyExpiry = -1;

/// Lifetimes offered for a cached derived key, in days.
const List<int> kDerivedKeyLifetimePresetDays = [1, 7, 30, 90];

@immutable
class ContainerConfigParams {
  final String uri;
  final String currentLabel;
  final String containerFormat;

  const ContainerConfigParams({
    required this.uri,
    required this.currentLabel,
    required this.containerFormat,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContainerConfigParams &&
          other.uri == uri &&
          other.currentLabel == currentLabel &&
          other.containerFormat == containerFormat;

  @override
  int get hashCode => Object.hash(uri, currentLabel, containerFormat);
}

const _kConfigKeep = Object();

class ContainerConfigState {
  final String label;
  final ContainerUnlockMethod unlockMethod;
  final int autoCloseMins;
  final bool documentProvider;
  final DesktopMountMode mountLocationMode;
  final String? mountDriveLetter;
  final String? mountFolder;
  final OsMountStatus? osMountStatus;
  final bool loadingOsMountStatus;
  final bool alwaysOpenReadOnly;

  /// Cryptomator only: keep `.bkup` copies of the key files on a read-write unlock. Lives in Kotlin, not in
  /// the [ContainerRecord] (see [VaultLifecycleApi.getCryptomatorKeyFileBackup]); ignored for other formats.
  final bool backupKeyFiles;

  /// Cryptomator only: what the vault folder looks like without a password (drives the upgrade row). Not part
  /// of [isModified]; nothing here is saved.
  final CryptomatorVaultFormat cryptomatorFormat;

  /// This vault's own thumbnail settings -- what the vault uses when
  /// [useGlobalThumbnails] is off. Prefilled with the app-wide default while
  /// the vault follows it, so turning the switch off changes nothing until
  /// the person picks something.
  final ThumbnailCacheMode? thumbnailCacheMode;
  final ThumbnailQuality? thumbnailQuality;
  final ThumbnailCacheMode? galleryMetadataCacheMode;
  final ThumbnailCacheMode? musicIndexCacheMode;

  /// True while the vault has no thumbnail settings of its own and follows
  /// the app-wide default ("Use global default"). Saved as both thumbnail
  /// fields being null on the [ContainerRecord].
  final bool useGlobalThumbnails;
  final bool useGlobalGalleryMetadata;
  final bool useGlobalMusicIndex;
  final bool cacheDerivedKey;
  final VaultDeleteAfterImportMode vaultDeleteAfterImportMode;
  final DeleteAfterImportMode globalDeleteAfterImportMode;

  /// The expiry currently stored for this container's cached key, loaded from
  /// the platform layer. Null means none.
  final DateTime? derivedKeyExpiresAt;

  /// A lifetime picked in this session, applied when saving: [kNoDerivedKeyExpiry]
  /// for none, or a number of days counted from the moment of saving. Null means
  /// the picker was not touched and [derivedKeyExpiresAt] stays as it is -- the
  /// expiry is an absolute date and is only overwritten by an explicit choice.
  final int? derivedKeyLifetimeDays;
  final int cipherId;
  final int hashId;
  final List<KeyfileRef> keyfiles;
  final bool pickingKeyfiles;
  final String? patternHash;
  final String? pinHash;
  final bool biometricAvailable;
  final bool settingsLocked;
  final bool changePassword;
  final bool saving;
  final bool loadingPassword;
  final bool clearingCache;
  final String? tempPassword;
  final String? tempPim;
  // Keyfiles of the current manual unlock (see tempKeyfilesStorageKey). Kept
  // apart from [keyfiles] because the password method clears that list.
  final List<KeyfileRef> tempKeyfiles;
  final bool isMounted;

  // Baseline initial state for change detection
  final String initialLabel;
  final ContainerUnlockMethod initialUnlockMethod;
  final int initialAutoCloseMins;
  final bool initialDocumentProvider;
  final DesktopMountMode initialMountLocationMode;
  final String? initialMountDriveLetter;
  final String? initialMountFolder;
  final bool initialAlwaysOpenReadOnly;
  final int initialCipherId;
  final int initialHashId;
  final ThumbnailCacheMode? initialThumbnailCacheMode;
  final ThumbnailQuality? initialThumbnailQuality;
  final bool initialUseGlobalThumbnails;
  final ThumbnailCacheMode? initialGalleryMetadataCacheMode;
  final bool initialUseGlobalGalleryMetadata;
  final ThumbnailCacheMode? initialMusicIndexCacheMode;
  final bool initialUseGlobalMusicIndex;
  final bool? initialCacheDerivedKey;
  final VaultDeleteAfterImportMode initialVaultDeleteAfterImportMode;
  final String? initialPatternHash;
  final String? initialPinHash;
  final List<KeyfileRef> initialKeyfiles;
  final bool initialBackupKeyFiles;

  const ContainerConfigState({
    required this.label,
    required this.unlockMethod,
    required this.autoCloseMins,
    required this.documentProvider,
    this.mountLocationMode = DesktopMountMode.inherit,
    this.mountDriveLetter,
    this.mountFolder,
    this.osMountStatus,
    this.loadingOsMountStatus = false,
    this.alwaysOpenReadOnly = false,
    this.backupKeyFiles = true,
    this.cryptomatorFormat = CryptomatorVaultFormat.unknown,
    this.thumbnailCacheMode,
    this.thumbnailQuality,
    this.useGlobalThumbnails = true,
    this.galleryMetadataCacheMode,
    this.useGlobalGalleryMetadata = true,
    this.musicIndexCacheMode,
    this.useGlobalMusicIndex = true,
    required this.cacheDerivedKey,
    this.vaultDeleteAfterImportMode = VaultDeleteAfterImportMode.inherit,
    this.globalDeleteAfterImportMode = DeleteAfterImportMode.ask,
    this.derivedKeyExpiresAt,
    this.derivedKeyLifetimeDays,
    this.cipherId = 255,
    this.hashId = 255,
    this.keyfiles = const [],
    this.pickingKeyfiles = false,
    this.patternHash,
    this.pinHash,
    this.biometricAvailable = false,
    required this.settingsLocked,
    this.changePassword = false,
    this.saving = false,
    this.loadingPassword = true,
    this.clearingCache = false,
    this.tempPassword,
    this.tempPim,
    this.tempKeyfiles = const [],
    this.isMounted = false,
    required this.initialLabel,
    required this.initialUnlockMethod,
    required this.initialAutoCloseMins,
    required this.initialDocumentProvider,
    this.initialMountLocationMode = DesktopMountMode.inherit,
    this.initialMountDriveLetter,
    this.initialMountFolder,
    this.initialAlwaysOpenReadOnly = false,
    required this.initialCipherId,
    required this.initialHashId,
    this.initialThumbnailCacheMode,
    this.initialThumbnailQuality,
    this.initialUseGlobalThumbnails = true,
    this.initialGalleryMetadataCacheMode,
    this.initialUseGlobalGalleryMetadata = true,
    this.initialMusicIndexCacheMode,
    this.initialUseGlobalMusicIndex = true,
    this.initialCacheDerivedKey,
    this.initialVaultDeleteAfterImportMode = VaultDeleteAfterImportMode.inherit,
    this.initialPatternHash,
    this.initialPinHash,
    this.initialKeyfiles = const [],
    this.initialBackupKeyFiles = true,
  });

  bool get wasPasswordless =>
      initialUnlockMethod == ContainerUnlockMethod.password;

  DesktopMountTarget get mountTarget => DesktopMountTarget(
    mode: mountLocationMode,
    driveLetter: mountDriveLetter,
    folder: mountFolder,
  );

  /// The expiry the cached key will have once this is saved: the stored one if
  /// the lifetime was not touched, none for [kNoDerivedKeyExpiry], otherwise
  /// [derivedKeyLifetimeDays] days from [now] (the moment of saving).
  DateTime? effectiveDerivedKeyExpiry([DateTime? now]) {
    final days = derivedKeyLifetimeDays;
    if (days == null) return derivedKeyExpiresAt;
    if (days == kNoDerivedKeyExpiry) return null;
    return (now ?? DateTime.now()).add(Duration(days: days));
  }

  bool get unlockMethodNeedsPassword =>
      unlockMethod != ContainerUnlockMethod.password;

  bool get needsPatternSetup =>
      unlockMethod == ContainerUnlockMethod.pattern && patternHash == null;

  bool get needsPinSetup =>
      unlockMethod == ContainerUnlockMethod.pin && pinHash == null;

  bool isModified(
    String currentPasswordText,
    String currentLabelText, [
    String? currentPimText,
  ]) {
    if (currentLabelText.trim() != initialLabel) return true;
    if (currentPimText != null && currentPimText.trim() != (tempPim ?? '')) {
      return true;
    }
    if (unlockMethod != initialUnlockMethod) return true;
    if (autoCloseMins != initialAutoCloseMins) return true;
    if (documentProvider != initialDocumentProvider) return true;
    if (mountLocationMode != initialMountLocationMode) return true;
    if (mountLocationMode == DesktopMountMode.driveLetter &&
        (mountDriveLetter ?? kDefaultMountDriveLetter) !=
            (initialMountDriveLetter ?? kDefaultMountDriveLetter)) {
      return true;
    }
    if (mountLocationMode == DesktopMountMode.folder &&
        DesktopMountPreferences.normalizeFolder(mountFolder) !=
            DesktopMountPreferences.normalizeFolder(initialMountFolder)) {
      return true;
    }
    if (alwaysOpenReadOnly != initialAlwaysOpenReadOnly) return true;
    if (backupKeyFiles != initialBackupKeyFiles) return true;
    if (useGlobalThumbnails != initialUseGlobalThumbnails) return true;
    // While following the global default the vault's own values are not
    // stored, so editing them (or not) is not a change.
    if (!useGlobalThumbnails) {
      if (thumbnailCacheMode != initialThumbnailCacheMode) return true;
      if (thumbnailQuality != initialThumbnailQuality) return true;
    }
    if (useGlobalGalleryMetadata != initialUseGlobalGalleryMetadata) {
      return true;
    }
    if (!useGlobalGalleryMetadata &&
        galleryMetadataCacheMode != initialGalleryMetadataCacheMode) {
      return true;
    }
    if (useGlobalMusicIndex != initialUseGlobalMusicIndex) return true;
    if (!useGlobalMusicIndex &&
        musicIndexCacheMode != initialMusicIndexCacheMode) {
      return true;
    }
    if (cacheDerivedKey != initialCacheDerivedKey) return true;
    if (vaultDeleteAfterImportMode != initialVaultDeleteAfterImportMode) {
      return true;
    }
    if (cacheDerivedKey && derivedKeyLifetimeDays != null) return true;
    if (cipherId != initialCipherId) return true;
    if (hashId != initialHashId) return true;
    if (changePassword) return true;
    if (patternHash != initialPatternHash) return true;
    if (pinHash != initialPinHash) return true;

    final initialKeyfilesCount =
        (initialUnlockMethod != ContainerUnlockMethod.password)
        ? initialKeyfiles.length
        : 0;
    final currentKeyfilesCount =
        (unlockMethod != ContainerUnlockMethod.password) ? keyfiles.length : 0;
    if (currentKeyfilesCount != initialKeyfilesCount) return true;

    if (unlockMethod != ContainerUnlockMethod.password &&
        initialKeyfilesCount > 0) {
      final initialUris = initialKeyfiles.map((k) => k.uri).toSet();
      final currentUris = keyfiles.map((k) => k.uri).toSet();
      if (initialUris.difference(currentUris).isNotEmpty ||
          currentUris.difference(initialUris).isNotEmpty) {
        return true;
      }
    }
    return false;
  }

  bool canSave(String currentPasswordText) {
    if (needsPatternSetup || needsPinSetup) return false;
    if (unlockMethodNeedsPassword && (wasPasswordless || changePassword)) {
      if (currentPasswordText.isEmpty && !cacheDerivedKey && keyfiles.isEmpty) {
        return false;
      }
    }
    return true;
  }

  ContainerConfigState _copy({
    String? label,
    ContainerUnlockMethod? unlockMethod,
    int? autoCloseMins,
    bool? documentProvider,
    DesktopMountMode? mountLocationMode,
    Object? mountDriveLetter = _kConfigKeep,
    Object? mountFolder = _kConfigKeep,
    Object? osMountStatus = _kConfigKeep,
    bool? loadingOsMountStatus,
    bool? alwaysOpenReadOnly,
    bool? backupKeyFiles,
    CryptomatorVaultFormat? cryptomatorFormat,
    ThumbnailCacheMode? thumbnailCacheMode,
    ThumbnailQuality? thumbnailQuality,
    bool? useGlobalThumbnails,
    ThumbnailCacheMode? galleryMetadataCacheMode,
    bool? useGlobalGalleryMetadata,
    ThumbnailCacheMode? musicIndexCacheMode,
    bool? useGlobalMusicIndex,
    bool? cacheDerivedKey,
    VaultDeleteAfterImportMode? vaultDeleteAfterImportMode,
    DeleteAfterImportMode? globalDeleteAfterImportMode,
    DateTime? derivedKeyExpiresAt,
    int? derivedKeyLifetimeDays,
    bool clearDerivedKeyLifetimeDays = false,
    int? cipherId,
    int? hashId,
    List<KeyfileRef>? keyfiles,
    bool? pickingKeyfiles,
    String? patternHash,
    bool clearPatternHash = false,
    String? pinHash,
    bool clearPinHash = false,
    bool? biometricAvailable,
    bool? settingsLocked,
    bool? changePassword,
    bool? saving,
    bool? loadingPassword,
    bool? clearingCache,
    String? tempPassword,
    String? tempPim,
    List<KeyfileRef>? tempKeyfiles,
    bool? isMounted,
    ThumbnailCacheMode? initialThumbnailCacheMode,
    ThumbnailQuality? initialThumbnailQuality,
    bool? initialUseGlobalThumbnails,
    ThumbnailCacheMode? initialGalleryMetadataCacheMode,
    bool? initialUseGlobalGalleryMetadata,
    ThumbnailCacheMode? initialMusicIndexCacheMode,
    bool? initialUseGlobalMusicIndex,
    bool? initialAlwaysOpenReadOnly,
    bool? initialBackupKeyFiles,
    bool? initialCacheDerivedKey,
    VaultDeleteAfterImportMode? initialVaultDeleteAfterImportMode,
    String? initialPatternHash,
    String? initialPinHash,
  }) => ContainerConfigState(
    label: label ?? this.label,
    unlockMethod: unlockMethod ?? this.unlockMethod,
    autoCloseMins: autoCloseMins ?? this.autoCloseMins,
    documentProvider: documentProvider ?? this.documentProvider,
    mountLocationMode: mountLocationMode ?? this.mountLocationMode,
    mountDriveLetter: mountDriveLetter == _kConfigKeep
        ? this.mountDriveLetter
        : DesktopMountPreferences.normalizeDriveLetter(
            mountDriveLetter as String?,
          ),
    mountFolder: mountFolder == _kConfigKeep
        ? this.mountFolder
        : DesktopMountPreferences.normalizeFolder(mountFolder as String?),
    osMountStatus: osMountStatus == _kConfigKeep
        ? this.osMountStatus
        : osMountStatus as OsMountStatus?,
    loadingOsMountStatus:
        loadingOsMountStatus ?? this.loadingOsMountStatus,
    alwaysOpenReadOnly: alwaysOpenReadOnly ?? this.alwaysOpenReadOnly,
    backupKeyFiles: backupKeyFiles ?? this.backupKeyFiles,
    cryptomatorFormat: cryptomatorFormat ?? this.cryptomatorFormat,
    thumbnailCacheMode: thumbnailCacheMode ?? this.thumbnailCacheMode,
    thumbnailQuality: thumbnailQuality ?? this.thumbnailQuality,
    useGlobalThumbnails: useGlobalThumbnails ?? this.useGlobalThumbnails,
    galleryMetadataCacheMode:
        galleryMetadataCacheMode ?? this.galleryMetadataCacheMode,
    useGlobalGalleryMetadata:
        useGlobalGalleryMetadata ?? this.useGlobalGalleryMetadata,
    musicIndexCacheMode: musicIndexCacheMode ?? this.musicIndexCacheMode,
    useGlobalMusicIndex: useGlobalMusicIndex ?? this.useGlobalMusicIndex,
    cacheDerivedKey: cacheDerivedKey ?? this.cacheDerivedKey,
    vaultDeleteAfterImportMode:
        vaultDeleteAfterImportMode ?? this.vaultDeleteAfterImportMode,
    globalDeleteAfterImportMode:
        globalDeleteAfterImportMode ?? this.globalDeleteAfterImportMode,
    derivedKeyExpiresAt: derivedKeyExpiresAt ?? this.derivedKeyExpiresAt,
    derivedKeyLifetimeDays: clearDerivedKeyLifetimeDays
        ? null
        : (derivedKeyLifetimeDays ?? this.derivedKeyLifetimeDays),
    cipherId: cipherId ?? this.cipherId,
    hashId: hashId ?? this.hashId,
    keyfiles: keyfiles ?? this.keyfiles,
    pickingKeyfiles: pickingKeyfiles ?? this.pickingKeyfiles,
    patternHash: clearPatternHash ? null : (patternHash ?? this.patternHash),
    pinHash: clearPinHash ? null : (pinHash ?? this.pinHash),
    biometricAvailable: biometricAvailable ?? this.biometricAvailable,
    settingsLocked: settingsLocked ?? this.settingsLocked,
    changePassword: changePassword ?? this.changePassword,
    saving: saving ?? this.saving,
    loadingPassword: loadingPassword ?? this.loadingPassword,
    clearingCache: clearingCache ?? this.clearingCache,
    tempPassword: tempPassword ?? this.tempPassword,
    tempPim: tempPim ?? this.tempPim,
    tempKeyfiles: tempKeyfiles ?? this.tempKeyfiles,
    isMounted: isMounted ?? this.isMounted,
    initialLabel: initialLabel,
    initialUnlockMethod: initialUnlockMethod,
    initialAutoCloseMins: initialAutoCloseMins,
    initialDocumentProvider: initialDocumentProvider,
    initialAlwaysOpenReadOnly:
        initialAlwaysOpenReadOnly ?? this.initialAlwaysOpenReadOnly,
    initialCipherId: initialCipherId,
    initialHashId: initialHashId,
    initialThumbnailCacheMode:
        initialThumbnailCacheMode ?? this.initialThumbnailCacheMode,
    initialThumbnailQuality:
        initialThumbnailQuality ?? this.initialThumbnailQuality,
    initialUseGlobalThumbnails:
        initialUseGlobalThumbnails ?? this.initialUseGlobalThumbnails,
    initialGalleryMetadataCacheMode:
        initialGalleryMetadataCacheMode ?? this.initialGalleryMetadataCacheMode,
    initialUseGlobalGalleryMetadata:
        initialUseGlobalGalleryMetadata ?? this.initialUseGlobalGalleryMetadata,
    initialMusicIndexCacheMode:
        initialMusicIndexCacheMode ?? this.initialMusicIndexCacheMode,
    initialUseGlobalMusicIndex:
        initialUseGlobalMusicIndex ?? this.initialUseGlobalMusicIndex,
    initialCacheDerivedKey:
        initialCacheDerivedKey ?? this.initialCacheDerivedKey,
    initialVaultDeleteAfterImportMode:
        initialVaultDeleteAfterImportMode ??
        this.initialVaultDeleteAfterImportMode,
    initialPatternHash: initialPatternHash ?? this.initialPatternHash,
    initialPinHash: initialPinHash ?? this.initialPinHash,
    initialKeyfiles: initialKeyfiles,
    initialBackupKeyFiles: initialBackupKeyFiles ?? this.initialBackupKeyFiles,
  );
}

@riverpod
class ContainerConfigController extends _$ContainerConfigController {
  @override
  ContainerConfigState build(ContainerConfigParams params) {
    final initialLabel = params.currentLabel;
    final state = ContainerConfigState(
      label: initialLabel,
      unlockMethod: ContainerUnlockMethod.password,
      autoCloseMins: kInheritAutoLockDuration,
      documentProvider: false,
      alwaysOpenReadOnly: false,
      cacheDerivedKey: false,
      settingsLocked: false,
      isMounted: false,
      initialLabel: initialLabel,
      initialCacheDerivedKey: false,
      initialUnlockMethod: ContainerUnlockMethod.password,
      initialAutoCloseMins: kInheritAutoLockDuration,
      initialDocumentProvider: false,
      initialAlwaysOpenReadOnly: false,
      initialCipherId: 255,
      initialHashId: 255,
    );
    return state;
  }

  void initializeFromRecord({
    required ContainerRecord? rec,
    required AppSettings? appSettings,
    required MountedContainer? mountedContainer,
  }) {
    final initialKeyfiles =
        (rec != null &&
            rec.unlockMethod != ContainerUnlockMethod.password &&
            rec.keyfiles.isNotEmpty)
        ? rec.keyfiles
              .map((k) => (uri: k['uri']!, displayName: k['name']!))
              .toList()
        : <KeyfileRef>[];

    final initialLabel = (rec?.label.isNotEmpty == true)
        ? rec!.label
        : state.initialLabel;
    final initialUnlockMethod =
        rec?.unlockMethod ?? ContainerUnlockMethod.password;
    final initialAutoCloseMins = _resolveInitialAutoCloseMins(rec);
    final initialDocumentProvider =
        rec?.documentProvider ?? appSettings?.defaultDocumentProvider ?? false;
    final initialMountLocationMode =
        rec?.mountLocationMode ?? DesktopMountMode.inherit;
    final initialMountDriveLetter = DesktopMountPreferences.normalizeDriveLetter(
      rec?.mountDriveLetter,
    );
    final initialMountFolder = DesktopMountPreferences.normalizeFolder(
      rec?.mountFolder,
    );
    final initialCipherId = rec?.cipherId ?? 255;
    final initialHashId = rec?.hashId ?? 255;
    final initialCacheDerivedKey = rec?.cacheDerivedKey;

    final recentlyUnlocked =
        mountedContainer != null &&
        DateTime.now().difference(mountedContainer.mountedAt) <
            const Duration(seconds: 30);
    final settingsLocked = rec != null && !recentlyUnlocked;

    state = ContainerConfigState(
      label: initialLabel,
      unlockMethod: initialUnlockMethod,
      autoCloseMins: initialAutoCloseMins,
      documentProvider: initialDocumentProvider,
      mountLocationMode: initialMountLocationMode,
      mountDriveLetter: initialMountDriveLetter,
      mountFolder: initialMountFolder,
      alwaysOpenReadOnly: rec?.alwaysOpenReadOnly ?? false,
      thumbnailCacheMode: rec?.thumbnailCacheMode,
      thumbnailQuality: rec?.thumbnailQuality,
      galleryMetadataCacheMode: rec?.galleryMetadataCacheMode,
      useGlobalGalleryMetadata: rec?.followsGlobalGalleryMetadata ?? true,
      musicIndexCacheMode: rec?.musicIndexCacheMode,
      useGlobalMusicIndex: rec?.followsGlobalMusicIndex ?? true,
      // A vault that is being added, or one that was never given settings of
      // its own, follows the app-wide default.
      useGlobalThumbnails: rec?.followsGlobalThumbnails ?? true,
      cacheDerivedKey:
          rec?.cacheDerivedKey ??
          appSettings?.defaultDerivedKeyCacheEnabled ??
          false,
      vaultDeleteAfterImportMode:
          rec?.vaultDeleteAfterImportMode ?? VaultDeleteAfterImportMode.inherit,
      globalDeleteAfterImportMode:
          appSettings?.deleteAfterImportMode ?? DeleteAfterImportMode.ask,
      cipherId: initialCipherId,
      hashId: initialHashId,
      keyfiles: List.unmodifiable(initialKeyfiles),
      settingsLocked: settingsLocked,
      loadingPassword: true,
      isMounted: mountedContainer != null,
      initialLabel: initialLabel,
      initialUnlockMethod: initialUnlockMethod,
      initialAutoCloseMins: initialAutoCloseMins,
      initialDocumentProvider: initialDocumentProvider,
      initialMountLocationMode: initialMountLocationMode,
      initialMountDriveLetter: initialMountDriveLetter,
      initialMountFolder: initialMountFolder,
      initialAlwaysOpenReadOnly: rec?.alwaysOpenReadOnly ?? false,
      initialCipherId: initialCipherId,
      initialHashId: initialHashId,
      initialThumbnailCacheMode: rec?.thumbnailCacheMode,
      initialThumbnailQuality: rec?.thumbnailQuality,
      initialUseGlobalThumbnails: rec?.followsGlobalThumbnails ?? true,
      initialGalleryMetadataCacheMode: rec?.galleryMetadataCacheMode,
      initialUseGlobalGalleryMetadata:
          rec?.followsGlobalGalleryMetadata ?? true,
      initialMusicIndexCacheMode: rec?.musicIndexCacheMode,
      initialUseGlobalMusicIndex: rec?.followsGlobalMusicIndex ?? true,
      initialCacheDerivedKey: initialCacheDerivedKey,
      initialVaultDeleteAfterImportMode:
          rec?.vaultDeleteAfterImportMode ?? VaultDeleteAfterImportMode.inherit,
      initialKeyfiles: List.unmodifiable(initialKeyfiles),
    );

    unawaited(_initAsync(rec, appSettings));
    if (PlatformFeatures.isDesktop) unawaited(refreshOsMountStatus());
  }

  /// Maps a record's four persisted auto-close fields onto the single
  /// UI-level int the picker in [ContainerConfigState.autoCloseMins] works
  /// with: an explicit duration (>0), [kImmediateAutoLockDuration] for an
  /// explicit "Immediately" (`autoCloseImmediately`),
  /// [kScreenLockOnlyAutoLockDuration] for an explicit "Screen Lock Only"
  /// (`autoCloseScreenLockOnly`), 0 for an explicit "Never"
  /// (`autoCloseNever`), or [kInheritAutoLockDuration] ("App Default") for
  /// a brand-new container or one that predates these flags and was just
  /// left at its default.
  static int _resolveInitialAutoCloseMins(ContainerRecord? rec) {
    if (rec == null) return kInheritAutoLockDuration;
    if (rec.autoCloseImmediately) return kImmediateAutoLockDuration;
    if (rec.autoCloseScreenLockOnly) return kScreenLockOnlyAutoLockDuration;
    if (rec.autoCloseNever) return 0;
    if (rec.autoCloseMins > 0) return rec.autoCloseMins;
    return kInheritAutoLockDuration;
  }

  Future<void> _initAsync(
    ContainerRecord? rec,
    AppSettings? appSettings,
  ) async {
    String? tempPw;
    String? tempPim;
    var tempKeyfiles = <KeyfileRef>[];
    try {
      tempPw = await ref
          .read(appSecureStorageProvider)
          .read(key: 'temp_pw_${params.uri}');
      tempPim = await ref
          .read(appSecureStorageProvider)
          .read(key: tempPimStorageKey(params.uri));
      tempPim ??= await ref
          .read(appSecureStorageProvider)
          .read(key: pimStorageKey(params.uri));
      tempKeyfiles =
          (await ref
                  .read(containerRepositoryProvider)
                  .getTempKeyfiles(params.uri))
              .map((k) => (uri: k['uri']!, displayName: k['name']!))
              .toList();
    } catch (e) {
      VeLog.w('ContainerConfigController', 'Temp credentials read failed', e);
    }
    if (!ref.mounted) return;

    bool biometricAvailable = false;
    try {
      final localAuth = LocalAuthentication();
      biometricAvailable =
          await localAuth.canCheckBiometrics &&
          await localAuth.isDeviceSupported();
    } catch (e) {
      VeLog.w(
        'ContainerConfigController',
        'Biometric availability check failed',
        e,
      );
    }
    if (!ref.mounted) return;

    ThumbnailCacheMode? thumbMode = state.thumbnailCacheMode;
    ThumbnailQuality? thumbQuality = state.thumbnailQuality;
    var galleryMetadataMode = state.galleryMetadataCacheMode;
    var musicIndexMode = state.musicIndexCacheMode;
    bool derivedKey = state.cacheDerivedKey;
    var globalDeleteAfterImportMode = state.globalDeleteAfterImportMode;

    DateTime? derivedKeyExpiresAt;
    try {
      derivedKeyExpiresAt = await ref
          .read(vaultCryptoApiProvider)
          .getDerivedKeyExpiry(derivedKeyPathForUri(params.uri));
    } catch (e) {
      VeLog.w('ContainerConfigController', 'Derived key expiry read failed', e);
    }
    if (!ref.mounted) return;

    try {
      final toolbarConfig = await ref
          .read(fileManagerToolbarServiceProvider)
          .load();
      thumbMode ??= toolbarConfig.defaultThumbnailCacheMode;
      thumbQuality ??= toolbarConfig.defaultThumbnailQuality;
      galleryMetadataMode ??= toolbarConfig.defaultGalleryMetadataCacheMode;
      musicIndexMode ??= toolbarConfig.defaultMusicIndexCacheMode;
    } catch (e) {
      VeLog.w('ContainerConfigController', 'Toolbar config load failed', e);
      thumbMode ??= ThumbnailSettings.defaults.cacheMode;
      thumbQuality ??= ThumbnailSettings.defaults.quality;
      galleryMetadataMode ??= ThumbnailCacheMode.inContainer;
      musicIndexMode ??= ThumbnailCacheMode.inContainer;
    }
    if (!ref.mounted) return;

    try {
      final settings =
          appSettings ??
          await ref.read(appSettingsServiceProvider).loadSettings();
      globalDeleteAfterImportMode = settings.deleteAfterImportMode;
      if (appSettings == null && rec == null) {
        derivedKey = settings.defaultDerivedKeyCacheEnabled;
      }
    } catch (e) {
      VeLog.w('ContainerConfigController', 'Settings load failed', e);
    }
    if (!ref.mounted) return;

    // Cryptomator only. Unreadable counts as the default (on), like the API call itself.
    bool backupKeyFiles = true;
    final isCryptomator = ContainerFormat.isCryptomatorWire(
      params.containerFormat,
    );
    if (isCryptomator) {
      backupKeyFiles = await ref
          .read(vaultLifecycleApiProvider)
          .getCryptomatorKeyFileBackup(params.uri);
    }
    if (!ref.mounted) return;

    String? patternHash;
    String? pinHash;
    if (state.unlockMethod == ContainerUnlockMethod.pattern) {
      patternHash = await ref
          .read(containerRepositoryProvider)
          .getPatternHash(params.uri);
    }
    if (!ref.mounted) return;
    if (state.unlockMethod == ContainerUnlockMethod.pin) {
      pinHash = await ref
          .read(containerRepositoryProvider)
          .getPinHash(params.uri);
    }

    if (!ref.mounted) return;
    // A vault that is already on a remembered-credentials method but has no
    // keyfiles saved (e.g. they were never stored) gets the ones that just
    // unlocked it, so saving the settings completes the credential set.
    final seedKeyfiles =
        state.unlockMethod != ContainerUnlockMethod.password &&
        state.keyfiles.isEmpty &&
        tempKeyfiles.isNotEmpty;
    state = state._copy(
      tempPassword: tempPw,
      tempPim: tempPim,
      tempKeyfiles: tempKeyfiles,
      keyfiles: seedKeyfiles ? List.unmodifiable(tempKeyfiles) : null,
      biometricAvailable: biometricAvailable,
      thumbnailCacheMode: thumbMode,
      thumbnailQuality: thumbQuality,
      galleryMetadataCacheMode: galleryMetadataMode,
      musicIndexCacheMode: musicIndexMode,
      cacheDerivedKey: derivedKey,
      derivedKeyExpiresAt: derivedKeyExpiresAt,
      initialThumbnailCacheMode: thumbMode,
      initialThumbnailQuality: thumbQuality,
      initialGalleryMetadataCacheMode: galleryMetadataMode,
      initialMusicIndexCacheMode: musicIndexMode,
      initialCacheDerivedKey: state.initialCacheDerivedKey ?? derivedKey,
      backupKeyFiles: isCryptomator ? backupKeyFiles : null,
      initialBackupKeyFiles: isCryptomator ? backupKeyFiles : null,
      globalDeleteAfterImportMode: globalDeleteAfterImportMode,
      patternHash: patternHash,
      initialPatternHash: patternHash,
      pinHash: pinHash,
      initialPinHash: pinHash,
      loadingPassword: false,
    );
    // After the sheet is usable: the probe reads vault files (possibly through SAF), so it must not delay it.
    if (isCryptomator) unawaited(refreshCryptomatorFormat());
  }

  /// Queries desktop OS mount support and active mount path for this vault.
  Future<void> refreshOsMountStatus() async {
    if (!PlatformFeatures.isDesktop) return;
    if (ref.mounted) state = state._copy(loadingOsMountStatus: true);
    final status = await ref
        .read(vaultLifecycleApiProvider)
        .getOsMountStatus(params.uri);
    if (!ref.mounted) return;
    state = state._copy(
      osMountStatus: status,
      loadingOsMountStatus: false,
    );
  }

  /// Reveals the vault's active OS mount point in the system file manager.
  Future<bool> revealOsMountPoint() =>
      ref.read(vaultLifecycleApiProvider).revealOsMountPoint(params.uri);

  void setLabel(String label) => state = state._copy(label: label);

  void setUnlockMethod(ContainerUnlockMethod method) {
    // Switching a manual-password vault to a remembered-credentials method:
    // offer the keyfiles that were used for the current manual unlock, the
    // same way the password and PIM are pre-filled.
    final fromPassword = state.unlockMethod == ContainerUnlockMethod.password;
    final keyfiles = method == ContainerUnlockMethod.password
        ? const <KeyfileRef>[]
        : (fromPassword && state.keyfiles.isEmpty
              ? state.tempKeyfiles
              : state.keyfiles);
    state = state._copy(unlockMethod: method, keyfiles: keyfiles);
  }

  void setAutoCloseMins(int mins) => state = state._copy(autoCloseMins: mins);

  void setDocumentProvider(bool val) =>
      state = state._copy(documentProvider: val);

  void setMountTarget(DesktopMountTarget target) {
    final normalized = target.normalized();
    state = state._copy(
      mountLocationMode: normalized.mode,
      mountDriveLetter: normalized.driveLetter,
      mountFolder: normalized.folder,
    );
  }

  void setAlwaysOpenReadOnly(bool val) =>
      state = state._copy(alwaysOpenReadOnly: val);

  void setBackupKeyFiles(bool val) => state = state._copy(backupKeyFiles: val);

  /// (Re-)reads the Cryptomator vault's format from its files, for the upgrade row. Cheap, read-only and
  /// safe on an unlocked vault. Never throws; no-op for other formats.
  Future<void> refreshCryptomatorFormat() async {
    if (!ContainerFormat.isCryptomatorWire(params.containerFormat)) return;
    final format = await ref
        .read(vaultLifecycleApiProvider)
        .probeCryptomatorVault(params.uri);
    if (!ref.mounted) return;
    state = state._copy(cryptomatorFormat: format);
  }

  void setThumbnailCacheMode(ThumbnailCacheMode mode) =>
      state = state._copy(thumbnailCacheMode: mode);

  void setThumbnailQuality(ThumbnailQuality quality) =>
      state = state._copy(thumbnailQuality: quality);

  void setGalleryMetadataCacheMode(ThumbnailCacheMode mode) =>
      state = state._copy(galleryMetadataCacheMode: mode);

  void setUseGlobalGalleryMetadata(bool value) =>
      state = state._copy(useGlobalGalleryMetadata: value);

  void setMusicIndexCacheMode(ThumbnailCacheMode mode) =>
      state = state._copy(musicIndexCacheMode: mode);

  void setUseGlobalMusicIndex(bool value) =>
      state = state._copy(useGlobalMusicIndex: value);

  /// Turning this off keeps the values already in the state (the app-wide
  /// default's, filled in on load), so the vault's effective settings do not
  /// change until the person picks something.
  void setUseGlobalThumbnails(bool value) =>
      state = state._copy(useGlobalThumbnails: value);

  void setCacheDerivedKey(bool val) =>
      state = state._copy(cacheDerivedKey: val);

  void setVaultDeleteAfterImportMode(VaultDeleteAfterImportMode mode) =>
      state = state._copy(vaultDeleteAfterImportMode: mode);

  /// Picks how long the cached derived key may live: [kNoDerivedKeyExpiry],
  /// a number of days from saving, or [kKeepDerivedKeyExpiry] to go back to
  /// the expiry already stored. Choosing "none" when none is stored is a no-op
  /// choice and is not tracked as a pending change.
  void setDerivedKeyLifetimeDays(int days) {
    final isNoOp =
        days == kKeepDerivedKeyExpiry ||
        (days == kNoDerivedKeyExpiry && state.derivedKeyExpiresAt == null);
    state = isNoOp
        ? state._copy(clearDerivedKeyLifetimeDays: true)
        : state._copy(derivedKeyLifetimeDays: days);
  }

  void setCipherId(int cipherId) => state = state._copy(cipherId: cipherId);

  void setHashId(int hashId) => state = state._copy(hashId: hashId);

  void setChangePassword(bool val) => state = state._copy(changePassword: val);

  void setPatternHash(String? hash) => state = state._copy(patternHash: hash);

  void setPinHash(String? hash) => state = state._copy(pinHash: hash);

  void unlockSettings({
    String? verifiedPassword,
    List<KeyfileRef>? verifiedKeyfiles,
    int? verifiedCipherId,
    int? verifiedHashId,
  }) {
    state = state._copy(
      settingsLocked: false,
      keyfiles: verifiedKeyfiles ?? state.keyfiles,
      cipherId: verifiedCipherId ?? state.cipherId,
      hashId: verifiedHashId ?? state.hashId,
    );
  }

  Future<void> pickKeyfiles() async {
    state = state._copy(pickingKeyfiles: true);
    try {
      final picked = await ref.read(vaultLifecycleApiProvider).pickKeyfiles();
      if (!ref.mounted) return;
      if (picked.isNotEmpty) {
        final existingUris = state.keyfiles.map((k) => k.uri).toSet();
        final newKeyfiles = List<KeyfileRef>.from(state.keyfiles);
        for (final k in picked) {
          if (existingUris.add(k.uri)) newKeyfiles.add(k);
        }
        state = state._copy(keyfiles: newKeyfiles, pickingKeyfiles: false);
      } else {
        state = state._copy(pickingKeyfiles: false);
      }
    } catch (_) {
      if (ref.mounted) state = state._copy(pickingKeyfiles: false);
    }
  }

  void removeKeyfile(KeyfileRef refItem) {
    final newKeyfiles = state.keyfiles.where((k) => k != refItem).toList();
    state = state._copy(keyfiles: newKeyfiles);
  }

  void setKeyfiles(List<KeyfileRef> items) {
    state = state._copy(keyfiles: List.unmodifiable(items));
  }

  Future<({bool appCacheCleared, bool containerCacheCleared, bool isLocked})>
  clearThumbnailCache() async {
    state = state._copy(clearingCache: true);
    bool appCacheCleared = false;
    bool containerCacheCleared = false;
    bool isLocked = false;
    try {
      final thumbnailCache = ref.read(thumbnailCacheServiceProvider);
      await thumbnailCache.clearAppCacheForUri(params.uri);
      appCacheCleared = true;
      await thumbnailCache.clearInContainerCacheForUri(params.uri);
      containerCacheCleared = true;
    } on PlatformException catch (e) {
      if (e.code == 'NOT_MOUNTED') isLocked = true;
    } catch (e) {
      VeLog.e('ContainerConfigController', 'Thumbnail cache clear failed', e);
    } finally {
      if (ref.mounted) state = state._copy(clearingCache: false);
    }
    return (
      appCacheCleared: appCacheCleared,
      containerCacheCleared: containerCacheCleared,
      isLocked: isLocked,
    );
  }

  /// Hands the derived-key lifetime choice to the platform layer, which owns
  /// the cached key and enforces the expiry -- the expiry is not part of the
  /// container record.
  ///
  /// Switching caching off in this save also removes whatever key is still
  /// cached, along with any expiry, so nothing lingers in the Keystore for a
  /// vault that no longer uses it.
  Future<void> _applyDerivedKeyLifetime() async {
    final keyPath = derivedKeyPathForUri(params.uri);
    try {
      final crypto = ref.read(vaultCryptoApiProvider);
      if (!state.cacheDerivedKey) {
        if (state.initialCacheDerivedKey == true) {
          await crypto.clearDerivedKey(keyPath, removeExpiry: true);
        }
      } else if (state.derivedKeyLifetimeDays != null) {
        await crypto.setDerivedKeyExpiry(
          keyPath,
          state.effectiveDerivedKeyExpiry(),
        );
      }
    } catch (e) {
      VeLog.e(
        'ContainerConfigController',
        'Applying derived key lifetime failed for uri=${VeLog.censorUri(params.uri)}',
        e,
      );
    }
  }

  Future<ContainerRecord?> saveContainer({
    required String passwordText,
    String? pimText,
    required String labelText,
    required ContainerRecord? existingRecord,
  }) async {
    state = state._copy(saving: true);

    // Biometric unlock is only a prompt in front of the saved credentials, so
    // choosing it first sets up the sentinel key that lets the app notice a
    // later fingerprint/face enrollment (see BiometricEnrollmentGuard). Done
    // before anything is written, and if Android refuses (no biometric
    // enrolled, no secure lock screen) nothing is saved.
    final wasBiometrics =
        existingRecord?.unlockMethod == ContainerUnlockMethod.biometrics;
    final isBiometrics = state.unlockMethod == ContainerUnlockMethod.biometrics;
    final guard = ref.read(biometricEnrollmentGuardProvider);
    if (isBiometrics &&
        !wasBiometrics &&
        !await guard.enableVault(params.uri)) {
      if (ref.mounted) state = state._copy(saving: false);
      return null;
    }

    final label = labelText.trim().isEmpty
        ? params.currentLabel
        : labelText.trim();
    final needsPassword = state.unlockMethodNeedsPassword;
    final shouldSavePassword =
        needsPassword && (state.wasPasswordless || state.changePassword);

    if (shouldSavePassword && pimText != null) {
      final trimmedPim = pimText.trim();
      if (trimmedPim.isNotEmpty && trimmedPim != '0') {
        await ref
            .read(appSecureStorageProvider)
            .write(key: pimStorageKey(params.uri), value: trimmedPim);
      } else {
        await ref
            .read(appSecureStorageProvider)
            .delete(key: pimStorageKey(params.uri));
      }
    } else if (!needsPassword) {
      await ref
          .read(appSecureStorageProvider)
          .delete(key: pimStorageKey(params.uri));
    }

    final record = ContainerRecord(
      uri: params.uri,
      label: label,
      rememberPassword: needsPassword,
      unlockMethod: state.unlockMethod,
      // state.autoCloseMins is the picker's UI-level value: 0 = "Never"
      // (explicit exemption), kImmediateAutoLockDuration = "Immediately",
      // kScreenLockOnlyAutoLockDuration = "Screen Lock Only" (both explicit,
      // but enforced differently -- see autoCloseImmediately/
      // autoCloseScreenLockOnly on ContainerRecord), a positive number = an
      // explicit duration, and kInheritAutoLockDuration (or anything else
      // non-positive) = "App Default" / not configured -- stored as
      // autoCloseMins: 0 with autoCloseNever: false, autoCloseImmediately:
      // false, and autoCloseScreenLockOnly: false, same as a never-touched
      // container.
      autoCloseMins: state.autoCloseMins > 0 ? state.autoCloseMins : 0,
      autoCloseNever: state.autoCloseMins == 0,
      autoCloseImmediately: state.autoCloseMins == kImmediateAutoLockDuration,
      autoCloseScreenLockOnly:
          state.autoCloseMins == kScreenLockOnlyAutoLockDuration,
      documentProvider: state.documentProvider,
      alwaysOpenReadOnly: state.alwaysOpenReadOnly,
      mountLocationMode: state.mountLocationMode,
      mountDriveLetter: state.mountDriveLetter,
      mountFolder: state.mountFolder,
      documentProviderFolders:
          existingRecord?.documentProviderFolders ?? const [],
      // Null on both means "follow the app-wide default": nothing is
      // snapshotted, so later changes to the default reach this vault.
      thumbnailCacheMode: state.useGlobalThumbnails
          ? null
          : (state.thumbnailCacheMode ?? ThumbnailSettings.defaults.cacheMode),
      thumbnailQuality: state.useGlobalThumbnails
          ? null
          : (state.thumbnailQuality ?? ThumbnailSettings.defaults.quality),
      galleryMetadataCacheMode: state.useGlobalGalleryMetadata
          ? null
          : (state.galleryMetadataCacheMode ?? ThumbnailCacheMode.inContainer),
      musicIndexCacheMode: state.useGlobalMusicIndex
          ? null
          : (state.musicIndexCacheMode ?? ThumbnailCacheMode.inContainer),
      cacheDerivedKey: state.cacheDerivedKey,
      vaultDeleteAfterImportMode: state.vaultDeleteAfterImportMode,
      pendingPassword: shouldSavePassword ? passwordText : null,
      pendingPatternHash: state.unlockMethod == ContainerUnlockMethod.pattern
          ? state.patternHash
          : null,
      pendingPinHash: state.unlockMethod == ContainerUnlockMethod.pin
          ? state.pinHash
          : null,
      cipherId: state.cipherId,
      hashId: state.hashId,
      containerFormat: params.containerFormat,
      keyfiles: needsPassword
          ? state.keyfiles
                .map((k) => {'uri': k.uri, 'name': k.displayName})
                .toList()
          : const [],
      compositeCarriers: existingRecord?.compositeCarriers ?? const [],
    );

    await ref.read(containerRepositoryProvider).save(record);
    if (wasBiometrics && !isBiometrics) await guard.forgetVault(params.uri);
    await _applyDerivedKeyLifetime();
    // Cryptomator only, and only when the switch actually moved. Kotlin owns the value (it applies at the
    // next unlock, whichever caller does it), so it is not part of the record above.
    final backupChanged =
        ContainerFormat.isCryptomatorWire(params.containerFormat) &&
        state.backupKeyFiles != state.initialBackupKeyFiles;
    if (backupChanged) {
      final saved = await ref
          .read(vaultLifecycleApiProvider)
          .setCryptomatorKeyFileBackup(params.uri, state.backupKeyFiles);
      if (saved && ref.mounted) {
        state = state._copy(initialBackupKeyFiles: state.backupKeyFiles);
      }
    }
    if (!ref.mounted) return record;
    if (!state.isMounted && !state.cacheDerivedKey) {
      try {
        await ref.read(vaultLifecycleApiProvider).lockContainer(params.uri);
      } catch (e) {
        VeLog.e(
          'ContainerConfigController',
          'Post-save lock failed for uri=${VeLog.censorUri(params.uri)}',
          e,
        );
      }
    }
    if (ref.mounted) state = state._copy(saving: false);
    return record;
  }
}
