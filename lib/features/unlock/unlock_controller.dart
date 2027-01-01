import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/api/dropped_vault_selection.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/core/api/vault_lifecycle_api.dart' show CliVaultConflict;
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/biometric_auth_utils.dart';
import 'package:vaultexplorer/core/utils/validation_utils.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/core/models/container_format.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/app_secure_storage.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/biometric_enrollment_guard.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/features/lock/widgets/pattern_lock_view.dart';
import 'package:vaultexplorer/features/lock/widgets/pin_lock_view.dart';
import 'package:vaultexplorer/features/unlock/typed_password.dart';
import 'package:vaultexplorer/data/services/unlock_lockout_throttle.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

part 'unlock_controller.g.dart';

const _kUnlockKeep = Object();

@immutable
class UnlockParams {
  final String? initialUri;
  final String? initialName;
  final String? prefillPassword;
  final bool documentProvider;
  final DesktopMountTarget mountTarget;
  final List<String> autoMountFolders;
  final List<String> mountedUris;
  /// Carriers to pre-select (uri + picker display name), e.g. when the
  /// composite-create wizard's "already have one?" shortcut opens the unlock
  /// screen. The user can still add/remove carriers there, same as after
  /// picking one from the normal unlock screen.
  final List<KeyfileRef>? initialCompositeCarriers;

  const UnlockParams({
    this.initialUri,
    this.initialName,
    this.prefillPassword,
    this.documentProvider = false,
    this.mountTarget = DesktopMountTarget.inherit,
    this.autoMountFolders = const [],
    this.mountedUris = const [],
    this.initialCompositeCarriers,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnlockParams &&
          other.initialUri == initialUri &&
          other.initialName == initialName &&
          other.prefillPassword == prefillPassword &&
          other.documentProvider == documentProvider &&
          other.mountTarget == mountTarget &&
          listEquals(other.autoMountFolders, autoMountFolders) &&
          listEquals(other.mountedUris, mountedUris) &&
          listEquals(other.initialCompositeCarriers, initialCompositeCarriers);

  @override
  int get hashCode => Object.hash(
    initialUri,
    initialName,
    prefillPassword,
    documentProvider,
    mountTarget,
    Object.hashAll(autoMountFolders),
    Object.hashAll(mountedUris),
    initialCompositeCarriers == null
        ? null
        : Object.hashAll(initialCompositeCarriers!),
  );
}

class UnlockState {
  final String? selectedUri;
  final String? selectedName;
  final String containerFormat;
  final bool loading;
  final bool checkingContainer;
  final bool remember;
  final bool readOnly;
  final bool documentProvider;
  final DesktopMountMode mountLocationMode;
  final String? mountDriveLetter;
  final String? mountFolder;
  final bool useBackupHeader;
  final bool hasAllStorageAccess;
  final String? error;
  final CliVaultConflict? cliConflict;
  final int cipherId;
  final int hashId;

  /// Set once vaultLifecycleApiProvider's detectsAsPlainDiskImage() comes
  /// back true for selectedUri -- see UnlockController._checkPlainDiskImage.
  /// Only ever meaningful for a raw disk-image container (picked via
  /// pickContainer(), never the folder-vault pickers): the unlock button
  /// itself was never gated on the password being non-empty, so this
  /// doesn't change what unlock() can submit, just how honestly the
  /// password field represents what it actually needs.
  final bool isPlainDiskImage;

  final bool protectHiddenVolume;
  final int hiddenCipherId;
  final int hiddenHashId;

  final List<KeyfileRef> keyfiles;
  final bool pickingKeyfiles;
  final List<KeyfileRef> hiddenKeyfiles;
  final bool pickingHiddenKeyfiles;

  final int? activeVolId;
  final UnlockProgress? progress;

  final ContainerUnlockMethod unlockMethod;
  final bool showPasswordFallback;
  final bool patternError;
  final int patternResetKey;
  final String? storedPatternHash;
  final bool pinError;
  final int pinResetKey;
  final String? storedPinHash;
  final bool loadingAuth;
  final bool containerMissing;
  final bool isAuthenticating;

  /// Bumped whenever the controller determines biometric auth should
  /// auto-fire (mirrors `LockGateController.navigateTick`'s pattern for
  /// notifier-can't-own-BuildContext one-shot effects). The widget's
  /// `ref.listen` calls `tryBiometric(context.l10n)` in response --
  /// `tryBiometric` itself needs a real `AppLocalizations` for its error
  /// strings, which only the widget layer can provide.
  final int biometricAutoTriggerTick;
  final List<String> compositeCarrierUris;

  /// Display names for [compositeCarrierUris], keyed by URI. Purely cosmetic:
  /// URIs without an entry fall back to a name derived from the URI itself.
  final Map<String, String> compositeCarrierNames;

  /// Per-carrier analysis (keyed by URI), filled in asynchronously after a
  /// carrier is added. A URI with no entry yet is still being analyzed.
  final Map<String, CarrierBudget> compositeCarrierProfiles;

  final ({MountedContainer container, ContainerRecord? record})? mountedSuccess;

  bool get isLuks => ContainerFormat.isLuksWire(containerFormat);
  bool get isCryptomator => ContainerFormat.isCryptomatorWire(containerFormat);
  bool get isGocryptfs => ContainerFormat.isGocryptfsWire(containerFormat);
  bool get isCryfs => ContainerFormat.isCryfsWire(containerFormat);
  bool get isBitlocker => ContainerFormat.isBitlockerWire(containerFormat);
  bool get isFolderVault => ContainerFormat.isFolderVaultWire(containerFormat);
  bool get isComposite =>
      compositeCarrierUris.isNotEmpty ||
      (selectedUri?.startsWith('composite:') ?? false) ||
      containerFormat == 'composite';
  bool get isVeraCrypt =>
      !isLuks &&
      !isFolderVault &&
      !isBitlocker &&
      !isComposite &&
      !isPlainDiskImage &&
      containerFormat != 'plain';
  bool get hasAdvancedSettings => (isVeraCrypt || isComposite) && !isPlainDiskImage && containerFormat != 'plain';
  int get compositeCarrierCount => compositeCarrierUris.length;

  /// [compositeCarrierUris] paired with their display names, in selection order.
  List<KeyfileRef> get compositeCarriers => [
    for (final u in compositeCarrierUris)
      (uri: u, displayName: compositeCarrierNames[u] ?? _fallbackCarrierName(u)),
  ];

  /// Current OS mount location selection used for this unlock attempt (and
  /// stored on the new [ContainerRecord] when remembering a newly added vault).
  DesktopMountTarget get effectiveMountTarget => DesktopMountTarget(
    mode: mountLocationMode,
    driveLetter: mountDriveLetter,
    folder: mountFolder,
  );

  const UnlockState({
    this.selectedUri,
    this.selectedName,
    this.containerFormat = 'container',
    this.loading = false,
    this.checkingContainer = false,
    this.remember = false,
    this.readOnly = false,
    this.documentProvider = false,
    this.mountLocationMode = DesktopMountMode.inherit,
    this.mountDriveLetter,
    this.mountFolder,
    this.useBackupHeader = false,
    this.hasAllStorageAccess = false,
    this.error,
    this.cliConflict,
    this.cipherId = 255,
    this.hashId = 255,
    this.isPlainDiskImage = false,
    this.protectHiddenVolume = false,
    this.hiddenCipherId = 255,
    this.hiddenHashId = 255,
    this.keyfiles = const [],
    this.pickingKeyfiles = false,
    this.hiddenKeyfiles = const [],
    this.pickingHiddenKeyfiles = false,
    this.activeVolId,
    this.progress,
    this.unlockMethod = ContainerUnlockMethod.password,
    this.showPasswordFallback = false,
    this.patternError = false,
    this.patternResetKey = 0,
    this.storedPatternHash,
    this.pinError = false,
    this.pinResetKey = 0,
    this.storedPinHash,
    this.loadingAuth = true,
    this.containerMissing = false,
    this.isAuthenticating = false,
    this.biometricAutoTriggerTick = 0,
    this.compositeCarrierUris = const [],
    this.compositeCarrierNames = const {},
    this.compositeCarrierProfiles = const {},
    this.mountedSuccess,
  });

  UnlockState _copy({
    String? selectedUri,
    bool clearSelectedUri = false,
    String? selectedName,
    bool clearSelectedName = false,
    String? containerFormat,
    bool? loading,
    bool? checkingContainer,
    bool? remember,
    bool? readOnly,
    bool? documentProvider,
    DesktopMountMode? mountLocationMode,
    Object? mountDriveLetter = _kUnlockKeep,
    Object? mountFolder = _kUnlockKeep,
    bool? useBackupHeader,
    bool? hasAllStorageAccess,
    String? error,
    bool clearError = false,
    CliVaultConflict? cliConflict,
    bool clearCliConflict = false,
    int? cipherId,
    int? hashId,
    bool? isPlainDiskImage,
    bool? protectHiddenVolume,
    int? hiddenCipherId,
    int? hiddenHashId,
    List<KeyfileRef>? keyfiles,
    bool? pickingKeyfiles,
    List<KeyfileRef>? hiddenKeyfiles,
    bool? pickingHiddenKeyfiles,
    int? activeVolId,
    bool clearActiveVolId = false,
    UnlockProgress? progress,
    bool clearProgress = false,
    ContainerUnlockMethod? unlockMethod,
    bool? showPasswordFallback,
    bool? patternError,
    int? patternResetKey,
    String? storedPatternHash,
    bool? pinError,
    int? pinResetKey,
    String? storedPinHash,
    bool? loadingAuth,
    bool? containerMissing,
    bool? isAuthenticating,
    int? biometricAutoTriggerTick,
    List<String>? compositeCarrierUris,
    Map<String, String>? compositeCarrierNames,
    Map<String, CarrierBudget>? compositeCarrierProfiles,
    bool clearCompositeCarrierUris = false,
    ({MountedContainer container, ContainerRecord? record})? mountedSuccess,
  }) => UnlockState(
    selectedUri: clearSelectedUri ? null : (selectedUri ?? this.selectedUri),
    selectedName: clearSelectedName
        ? null
        : (selectedName ?? this.selectedName),
    containerFormat: containerFormat ?? this.containerFormat,
    loading: loading ?? this.loading,
    checkingContainer: checkingContainer ?? this.checkingContainer,
    remember: remember ?? this.remember,
    readOnly: readOnly ?? this.readOnly,
    documentProvider: documentProvider ?? this.documentProvider,
    mountLocationMode: mountLocationMode ?? this.mountLocationMode,
    mountDriveLetter: mountDriveLetter == _kUnlockKeep
        ? this.mountDriveLetter
        : DesktopMountPreferences.normalizeDriveLetter(
            mountDriveLetter as String?,
          ),
    mountFolder: mountFolder == _kUnlockKeep
        ? this.mountFolder
        : DesktopMountPreferences.normalizeFolder(mountFolder as String?),
    useBackupHeader: useBackupHeader ?? this.useBackupHeader,
    hasAllStorageAccess: hasAllStorageAccess ?? this.hasAllStorageAccess,
    error: clearError ? null : (error ?? this.error),
    cliConflict: (clearError || clearCliConflict) ? null : (cliConflict ?? this.cliConflict),
    cipherId: cipherId ?? this.cipherId,
    hashId: hashId ?? this.hashId,
    isPlainDiskImage: isPlainDiskImage ?? this.isPlainDiskImage,
    protectHiddenVolume: protectHiddenVolume ?? this.protectHiddenVolume,
    hiddenCipherId: hiddenCipherId ?? this.hiddenCipherId,
    hiddenHashId: hiddenHashId ?? this.hiddenHashId,
    keyfiles: keyfiles ?? this.keyfiles,
    pickingKeyfiles: pickingKeyfiles ?? this.pickingKeyfiles,
    hiddenKeyfiles: hiddenKeyfiles ?? this.hiddenKeyfiles,
    pickingHiddenKeyfiles: pickingHiddenKeyfiles ?? this.pickingHiddenKeyfiles,
    activeVolId: clearActiveVolId ? null : (activeVolId ?? this.activeVolId),
    progress: clearProgress ? null : (progress ?? this.progress),
    unlockMethod: unlockMethod ?? this.unlockMethod,
    showPasswordFallback: showPasswordFallback ?? this.showPasswordFallback,
    patternError: patternError ?? this.patternError,
    patternResetKey: patternResetKey ?? this.patternResetKey,
    storedPatternHash: storedPatternHash ?? this.storedPatternHash,
    pinError: pinError ?? this.pinError,
    pinResetKey: pinResetKey ?? this.pinResetKey,
    storedPinHash: storedPinHash ?? this.storedPinHash,
    loadingAuth: loadingAuth ?? this.loadingAuth,
    containerMissing: containerMissing ?? this.containerMissing,
    isAuthenticating: isAuthenticating ?? this.isAuthenticating,
    biometricAutoTriggerTick:
        biometricAutoTriggerTick ?? this.biometricAutoTriggerTick,
    compositeCarrierUris: clearCompositeCarrierUris
        ? const []
        : (compositeCarrierUris ?? this.compositeCarrierUris),
    compositeCarrierNames: clearCompositeCarrierUris
        ? const {}
        : (compositeCarrierNames ?? this.compositeCarrierNames),
    compositeCarrierProfiles: clearCompositeCarrierUris
        ? const {}
        : (compositeCarrierProfiles ?? this.compositeCarrierProfiles),
    mountedSuccess: mountedSuccess ?? this.mountedSuccess,
  );
}

/// Default display name for an ad-hoc composite selection (no saved record).
String _autoCompositeName(List<KeyfileRef> carriers) => carriers.length == 1
    ? 'Composite Carrier (${carriers.first.displayName})'
    : 'Composite Container (${carriers.length} files)';

/// Best-effort readable file name from a SAF/content URI, for carriers whose
/// picker-provided name isn't available.
String _fallbackCarrierName(String uri) {
  var tail = uri.contains('/') ? uri.substring(uri.lastIndexOf('/') + 1) : uri;
  try {
    tail = Uri.decodeComponent(tail);
  } catch (_) {
    // Malformed escape sequence: keep the raw tail.
  }
  final slash = tail.lastIndexOf('/');
  if (slash >= 0) {
    tail = tail.substring(slash + 1);
  } else {
    final colon = tail.lastIndexOf(':');
    if (colon >= 0) tail = tail.substring(colon + 1);
  }
  return tail.isEmpty ? uri : tail;
}

/// Placeholder profile for a carrier that couldn't be analyzed at all.
CarrierBudget _unknownCarrierBudget(String uri) => (
  fileIndex: 0,
  inputIndex: 0,
  path: uri,
  detectedFormat: 'unknown',
  fileSize: 0,
  payloadOffset: 0,
  allocatableBytes: 0,
  tier: CarrierTier.low,
);

@riverpod
class UnlockController extends _$UnlockController {
  late final void Function(int) _onUnlockStarted;
  late final void Function(UnlockProgress) _onUnlockProgress;
  int? _trackedActiveVolId;
  final Set<String> _profilingCarrierUris = <String>{};

  /// Set by [_unlockAttempt] when it ended because the credentials were
  /// refused (as opposed to an I/O error, a cancel or a success), which is
  /// the only outcome [unlock] retries.
  bool _authFailedLastAttempt = false;

  @override
  UnlockState build(UnlockParams params) {
    final initialUri = params.initialUri;
    final initialCarriers = params.initialCompositeCarriers ?? const [];
    final isComposite = initialCarriers.isNotEmpty || (initialUri?.startsWith('composite:') ?? false);
    final initial = UnlockState(
      selectedUri: initialUri ?? (initialCarriers.isNotEmpty ? 'composite:${initialCarriers.first.uri}' : null),
      selectedName: params.initialName ?? (initialCarriers.isNotEmpty ? _autoCompositeName(initialCarriers) : null),
      containerFormat: isComposite ? 'composite' : 'container',
      compositeCarrierUris: [for (final c in initialCarriers) c.uri],
      compositeCarrierNames: {for (final c in initialCarriers) c.uri: c.displayName},
      remember: initialUri != null,
      documentProvider: params.documentProvider,
      mountLocationMode: params.mountTarget.mode,
      mountDriveLetter: params.mountTarget.driveLetter,
      mountFolder: params.mountTarget.folder,
      loadingAuth: true,
    );

    final lifecycle = ref.read(vaultLifecycleApiProvider);
    final events = ref.read(vaultEngineEventsProvider);

    _onUnlockStarted = (volId) {
      _trackedActiveVolId = volId;
      if (ref.mounted) state = state._copy(activeVolId: volId);
    };
    _onUnlockProgress = (progress) {
      if (ref.mounted && progress.volId == state.activeVolId) {
        state = state._copy(
          progress: progress,
          containerFormat:
              (progress.containerFormat.isNotEmpty &&
                  progress.containerFormat != 'unknown')
              ? progress.containerFormat
              : state.containerFormat,
        );
      }
    };

    events.addUnlockStartedListener(_onUnlockStarted);
    events.addUnlockProgressListener(_onUnlockProgress);

    ref.onDispose(() {
      if (_trackedActiveVolId != null) {
        lifecycle.cancelUnlock(_trackedActiveVolId!);
      }
      events.removeUnlockStartedListener(_onUnlockStarted);
      events.removeUnlockProgressListener(_onUnlockProgress);
    });

    Future.microtask(() => _init(params));
    return initial;
  }

   Future<void> _init(UnlockParams params) async {
    final lifecycle = ref.read(vaultLifecycleApiProvider);
    final hasAccess = await lifecycle.hasAllFilesAccess();
    state = state._copy(hasAllStorageAccess: hasAccess);

    if (params.initialUri != null) {
      if (!params.initialUri!.startsWith('composite:')) {
        lifecycle.warmContainer(params.initialUri!);
        unawaited(_probeContainerFormat(params.initialUri!));
      }
      await _initUnlockMethod(params.initialUri!);
    } else {
      state = state._copy(loadingAuth: false);
      // Carriers handed in via [UnlockParams.initialCompositeCarriers] have no
      // profile yet; analyze them so the carrier list shows real status.
      unawaited(_profilePendingCarriers());
    }
  }

  /// Asks the engine what kind of container [uri] is, by reading its header.
  ///
  /// That only means something for a single container file. A folder vault
  /// (Cryptomator, gocryptfs, CryFS) has no header, and the engine answers
  /// "veracrypt" for anything it cannot recognise, so adopting its answer
  /// would turn a folder vault into a VeraCrypt one: wrong icon, wrong
  /// dialog, and the credentials get tried as a VeraCrypt volume.
  ///
  /// The folder check has to run again after the await. Opening a saved vault
  /// starts this probe and [_initUnlockMethod] side by side, and
  /// [_initUnlockMethod] is what learns the saved format. The first probe of a
  /// session is slow (it loads the native library), so it can land after the
  /// saved format is already in place.
  Future<void> _probeContainerFormat(String uri) async {
    if (state.isFolderVault) return;
    if (ref.mounted && state.selectedUri == uri) {
      state = state._copy(checkingContainer: true);
    }
    try {
      final format = await ref
          .read(vaultLifecycleApiProvider)
          .probeContainerFormat(uri);
      if (ref.mounted && state.selectedUri == uri && !state.isFolderVault) {
        final isPlain = format == 'plain';
        final resolvedFormat = format != 'unknown' ? format : state.containerFormat;
        state = state._copy(
          containerFormat: resolvedFormat,
          isPlainDiskImage: isPlain,
        );
      }
    } catch (e) {
      VeLog.w('UnlockController', 'Container format probe failed', e);
    } finally {
      if (ref.mounted && state.selectedUri == uri) {
        state = state._copy(checkingContainer: false);
      }
    }
  }

  Future<void> _initUnlockMethod(String uri) async {
    try {
      final records = await ref.read(containerRepositoryProvider).loadAll();
      final record = records[uri];
      if (record == null) {
        if (ref.mounted) state = state._copy(loadingAuth: false);
        return;
      }

      final keyfileList =
          (record.unlockMethod == ContainerUnlockMethod.rememberPassword &&
              record.keyfiles.isNotEmpty)
          ? record.keyfiles
                .map((k) => (uri: k['uri']!, displayName: k['name']!))
                .toList()
          : <KeyfileRef>[];

      final isComposite = record.isCompositeSource || record.compositeCarriers.isNotEmpty;
      final carrierUris = isComposite
          ? record.compositeCarriers
              .map((c) => c['uri'] ?? '')
              .where((u) => u.isNotEmpty)
              .toList()
          : const <String>[];

      bool exists = true;
      if (isComposite) {
        if (carrierUris.isEmpty) {
          exists = false;
        } else {
          for (final cUri in carrierUris) {
            try {
              final cExists = await ref.read(vaultLifecycleApiProvider).documentExists(cUri);
              if (!cExists) {
                exists = false;
                break;
              }
            } catch (e) {
              VeLog.w('UnlockController', 'Composite carrier existence check failed, assuming present', e);
            }
          }
        }
      } else {
        try {
          exists = await ref.read(vaultLifecycleApiProvider).documentExists(uri);
        } catch (e) {
          VeLog.w('UnlockController', 'Container existence check failed, assuming present', e);
          exists = true;
        }
      }

      if (!exists) {
        if (ref.mounted) {
          state = state._copy(
            containerMissing: true,
            loadingAuth: false,
            compositeCarrierUris: carrierUris,
            containerFormat: isComposite ? 'composite' : record.containerFormat,
          );
        }
        return;
      }

      String? patternHash;
      String? pinHash;
      if (record.unlockMethod == ContainerUnlockMethod.pattern) {
        patternHash = await ref
            .read(containerRepositoryProvider)
            .getPatternHash(uri);
      }
      if (record.unlockMethod == ContainerUnlockMethod.pin) {
        pinHash = await ref.read(containerRepositoryProvider).getPinHash(uri);
      }

      if (!ref.mounted) return;
      state = state._copy(
        containerFormat: isComposite ? 'composite' : record.containerFormat,
        compositeCarrierUris: carrierUris,
        keyfiles: keyfileList,
        unlockMethod: record.unlockMethod,
        cipherId: record.cipherId,
        hashId: record.hashId,
        readOnly: record.alwaysOpenReadOnly,
        documentProvider: record.documentProvider,
        mountLocationMode: record.mountLocationMode,
        mountDriveLetter: record.mountDriveLetter,
        mountFolder: record.mountFolder,
        storedPatternHash: patternHash,
        storedPinHash: pinHash,
        loadingAuth: false,
      );

      if (record.unlockMethod == ContainerUnlockMethod.biometrics) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        if (ref.mounted) {
          state = state._copy(
            biometricAutoTriggerTick: state.biometricAutoTriggerTick + 1,
          );
        }
      }
    } catch (e) {
      VeLog.e('UnlockController', '_initUnlockMethod failed with error', e);
      if (ref.mounted) state = state._copy(loadingAuth: false);
    }
  }

  Future<void> checkStoragePermission() async {
    final hasAccess = await ref
        .read(vaultLifecycleApiProvider)
        .hasAllFilesAccess();
    if (ref.mounted) state = state._copy(hasAllStorageAccess: hasAccess);
  }

  Future<void> requestStoragePermission() async {
    await ref.read(vaultLifecycleApiProvider).requestAllFilesAccess();
    await checkStoragePermission();
  }

   void setSelectedVaultKind(String kind) {
    state = state._copy(
      containerFormat: kind,
      clearSelectedUri: true,
      clearSelectedName: true,
      clearCompositeCarrierUris: true,
      isPlainDiskImage: false,
      keyfiles: const [],
      hiddenKeyfiles: const [],
      cipherId: 255,
      hashId: 255,
      hiddenCipherId: 255,
      hiddenHashId: 255,
      protectHiddenVolume: false,
      clearError: true,
    );
  }

  void setReadOnly(bool val) => state = state._copy(
    readOnly: val,
    protectHiddenVolume: val ? false : state.protectHiddenVolume,
  );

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

  void setUseBackupHeader(bool val) => state = state._copy(useBackupHeader: val);

  void setRemember(bool val) => state = state._copy(remember: val);

  void setProtectHiddenVolume(bool val) =>
      state = state._copy(protectHiddenVolume: val);

  void setCipherId(int id) => state = state._copy(cipherId: id);

  void setHashId(int id) => state = state._copy(hashId: id);

  void setHiddenCipherId(int id) => state = state._copy(hiddenCipherId: id);

  void setHiddenHashId(int id) => state = state._copy(hiddenHashId: id);

  void setShowPasswordFallback(bool show) =>
      state = state._copy(showPasswordFallback: show);

 void clearSelection() {
    state = state._copy(
      clearSelectedUri: true,
      clearSelectedName: true,
      clearCompositeCarrierUris: true,
      containerFormat: state.isFolderVault ? 'directory_vault' : 'container',
      isPlainDiskImage: false,
      keyfiles: const [],
      hiddenKeyfiles: const [],
      cipherId: 255,
      hashId: 255,
      hiddenCipherId: 255,
      hiddenHashId: 255,
      protectHiddenVolume: false,
      clearError: true,
    );
  }

  /// Adds more carrier files to the current composite selection.
  ///
  /// Each call opens the system picker once, so carriers that live in
  /// different folders or on different storage volumes (internal storage,
  /// SD card, USB OTG...) can be added one pick at a time. Files already in
  /// the selection are skipped (merged by URI).
  Future<void> addCompositeCarriers() async {
    final lifecycle = ref.read(vaultLifecycleApiProvider);
    final picked = await lifecycle.pickCryptoFiles(needsWrite: true);
    if (picked.isEmpty || !ref.mounted) return;

    final existing = state.compositeCarriers;
    final seen = existing.map((c) => c.uri).toSet();
    final added = [
      for (final p in picked)
        if (seen.add(p.uri)) p,
    ];
    if (added.isEmpty) return;
    _applyCompositeCarriers([...existing, ...added]);
  }

  /// Removes one carrier from the composite selection. Removing the last one
  /// clears the selection entirely.
  void removeCompositeCarrier(String uri) {
    final remaining =
        state.compositeCarriers.where((c) => c.uri != uri).toList();
    if (remaining.length == state.compositeCarrierUris.length) return;
    if (remaining.isEmpty) {
      clearSelection();
      return;
    }
    _applyCompositeCarriers(remaining);
  }

  /// Replaces the whole composite selection.
  void setCompositeCarriers(
    List<KeyfileRef> carriers, {
    String? name,
    Map<String, CarrierBudget> knownProfiles = const {},
  }) {
    if (carriers.isEmpty) return;
    final carrierUris = carriers.map((c) => c.uri).toList();
    state = state._copy(
      selectedUri: 'composite:${carrierUris.first}',
      selectedName: name ?? _autoCompositeName(carriers),
      compositeCarrierUris: carrierUris,
      compositeCarrierNames: {for (final c in carriers) c.uri: c.displayName},
      compositeCarrierProfiles: {
        for (final e in knownProfiles.entries)
          if (carrierUris.contains(e.key)) e.key: e.value,
      },
      containerFormat: 'composite',
      clearError: true,
      isPlainDiskImage: false,
    );
    unawaited(_profilePendingCarriers());
  }

  /// Applies an edited carrier list (add/remove) while keeping the session's
  /// identity stable: the selection URI and display name are only regenerated
  /// if they were the auto-generated ones for the previous carrier set, so a
  /// saved container's label/URI (matched by picking one of its carriers) is
  /// never overwritten by an edit.
  void _applyCompositeCarriers(List<KeyfileRef> carriers) {
    if (carriers.isEmpty) return;
    final previous = state.compositeCarriers;
    final previousAutoUri =
        previous.isEmpty ? null : 'composite:${previous.first.uri}';
    final previousAutoName =
        previous.isEmpty ? null : _autoCompositeName(previous);
    final keep = carriers.map((c) => c.uri).toSet();

    state = state._copy(
      selectedUri:
          (state.selectedUri == null || state.selectedUri == previousAutoUri)
              ? 'composite:${carriers.first.uri}'
              : state.selectedUri,
      selectedName: (state.selectedName == null ||
              state.selectedName == previousAutoName ||
              (params.initialCompositeCarriers != null &&
                  state.selectedName == params.initialName))
          ? _autoCompositeName(carriers)
          : state.selectedName,
      compositeCarrierUris: carriers.map((c) => c.uri).toList(),
      compositeCarrierNames: {for (final c in carriers) c.uri: c.displayName},
      compositeCarrierProfiles: {
        for (final e in state.compositeCarrierProfiles.entries)
          if (keep.contains(e.key)) e.key: e.value,
      },
      containerFormat: 'composite',
      clearError: true,
      isPlainDiskImage: false,
    );
    unawaited(_profilePendingCarriers());
  }

  /// Analyzes every selected carrier that has no profile yet, one at a time
  /// so a single unreadable file can't mark the others as unrecognized.
  Future<void> _profilePendingCarriers() async {
    final pending = state.compositeCarrierUris
        .where((u) =>
            !state.compositeCarrierProfiles.containsKey(u) &&
            _profilingCarrierUris.add(u))
        .toList();
    if (pending.isEmpty) return;

    final api = ref.read(vaultCompositeApiProvider);
    for (final uri in pending) {
      final profile = await api.profileCarriers(carrierUris: [uri]);
      _profilingCarrierUris.remove(uri);
      if (!ref.mounted) return;
      // The user may have removed this carrier while it was being analyzed.
      if (!state.compositeCarrierUris.contains(uri)) continue;
      state = state._copy(
        compositeCarrierProfiles: {
          ...state.compositeCarrierProfiles,
          uri: (profile != null && profile.carriers.isNotEmpty)
              ? profile.carriers.first
              : _unknownCarrierBudget(uri),
        },
      );
    }
  }

  Future<void> pickFile(AppLocalizations l10n) async {
    final lifecycle = ref.read(vaultLifecycleApiProvider);
    try {
      if (state.isFolderVault) {
        final result = await lifecycle.pickCryptomatorVault();
        if (result == null) return;
        _selectFolderVault(
          uri: result.uri,
          displayName: result.displayName,
          format: result.format,
          l10n: l10n,
        );
        return;
      }

      // requestSplitFolderAccess: if the user picks a split part (.001 /
      // .part1) native re-opens the picker as a folder picker so the other
      // parts become reachable -- see pickCryptoFiles's doc comment.
      //
      // allowMultiple: false -- one document at a time. A composite set is
      // still reachable: a lone carrier is detected below and the rest are
      // added with addCompositeCarriers().
      final picked = await lifecycle.pickCryptoFiles(
        requestSplitFolderAccess: true,
        allowMultiple: false,
      );
      if (picked.isEmpty) return;
      await _selectPickedFiles(picked, l10n);
    } catch (e) {
      if (ref.mounted) {
        state = state._copy(
          checkingContainer: false,
          error: l10n.filePickerFailed(e.toString()),
        );
      }
    }
  }

  /// Re-adds a vault from app storage with no picker and no list (see
  /// [recoverAppStorageVaults]): selects [uri], tries [password] on it and
  /// reports whether it unlocked. A vault that opens is saved to the vault
  /// list and [UnlockState.mountedSuccess] is set, exactly as after an unlock
  /// from the normal sheet; one that does not leaves nothing behind.
  ///
  /// [folderFormat] is the folder-vault wire format when [uri] is a
  /// directory, null for a container file. Password only: a vault that also
  /// needs a PIM or keyfiles is not opened this way.
  Future<bool> tryAppStorageVault({
    required String uri,
    required String name,
    required String? folderFormat,
    required String password,
    required AppLocalizations l10n,
  }) async {
    if (params.mountedUris.contains(uri)) return false;
    // One controller serves a whole search, and [UnlockState.mountedSuccess]
    // keeps the last success: only a change from here counts as this vault.
    final before = state.mountedSuccess;
    state = state._copy(
      selectedUri: uri,
      selectedName: name,
      containerFormat: folderFormat ?? 'container',
      clearCompositeCarrierUris: true,
      clearError: true,
      remember: true,
      readOnly: false,
      isPlainDiskImage: false,
      keyfiles: const [],
    );
    if (folderFormat == null) {
      await _probeContainerFormat(uri);
      if (!ref.mounted) return false;
      // A raw disk image has no password, so it would "open" with whatever was
      // typed: never adopt one on a guess.
      if (state.isPlainDiskImage) return false;
    }
    await unlock(passwordText: password, l10n: l10n);
    final after = state.mountedSuccess;
    return ref.mounted && after != null && after != before;
  }

  /// Desktop: container files or a vault folder dragged onto the dashboard.
  /// Selects them exactly as [pickFile] would have, so everything after the
  /// selection (composite detection, format probe, "already mounted", "no
  /// vault found") behaves the same however the vault was chosen.
  Future<void> selectDropped(List<String> paths, AppLocalizations l10n) async {
    try {
      final probed =
          await ref.read(vaultLifecycleApiProvider).probeDroppedPaths(paths);
      if (!ref.mounted) return;
      switch (planDroppedSelection(probed)) {
        case DroppedFiles(:final files):
          await _selectPickedFiles(files, l10n);
        case DroppedFolder(:final uri, :final displayName, :final format):
          // A folder that is no vault still switches the sheet to folder
          // mode, so the person can pick the right folder from there.
          if (format == null) setSelectedVaultKind('directory_vault');
          _selectFolderVault(
            uri: uri,
            displayName: displayName,
            format: format,
            l10n: l10n,
          );
        case DroppedUnsupported():
          state = state._copy(error: l10n.dropVaultUnsupported);
      }
    } catch (e) {
      if (ref.mounted) {
        state = state._copy(
          checkingContainer: false,
          error: l10n.filePickerFailed(e.toString()),
        );
      }
    }
  }

  /// Selects a folder vault (picked or dropped). [format] is the detected
  /// folder-vault format, `null` when the folder is not a vault.
  void _selectFolderVault({
    required String uri,
    required String displayName,
    required String? format,
    required AppLocalizations l10n,
  }) {
    if (params.mountedUris.contains(uri)) {
      state = state._copy(
        error: l10n.containerAlreadyMounted,
        clearSelectedUri: true,
        clearSelectedName: true,
      );
      return;
    }
    if (format == null) {
      state = state._copy(
        error: l10n.noVaultFolderFormatDetected,
        clearSelectedUri: true,
        clearSelectedName: true,
      );
      return;
    }
    state = state._copy(
      selectedUri: uri,
      selectedName: displayName,
      containerFormat: format,
      clearCompositeCarrierUris: true,
      clearError: true,
      isPlainDiskImage: false, // folder vaults always need a password
    );
  }

  /// Selects what a file picker or a drop produced: several files are the
  /// carriers of one composite container, a single file is probed.
  Future<void> _selectPickedFiles(
    List<KeyfileRef> picked,
    AppLocalizations l10n,
  ) async {
    final lifecycle = ref.read(vaultLifecycleApiProvider);
    if (picked.length > 1) {
      // Multi-selection: user picked multiple carrier files directly!
      setCompositeCarriers(picked);
      return;
    }

    final single = picked.first;
    if (params.mountedUris.contains(single.uri)) {
      state = state._copy(
        error: l10n.containerAlreadyMounted,
        clearSelectedUri: true,
        clearSelectedName: true,
      );
      return;
    }

    // Publish the selected file before probing it. Carrier profiling below
    // can need to read from a remote SAF provider, and otherwise the page
    // stays looking unchanged for the full download/check.
    state = state._copy(
      selectedUri: single.uri,
      selectedName: single.displayName,
      containerFormat: 'container',
      clearCompositeCarrierUris: true,
      clearError: true,
      checkingContainer: true,
      isPlainDiskImage: false,
    );

    try {
      // Check if this carrier belongs to a known composite container record
      final records = await ref.read(containerRepositoryProvider).loadAll();
      if (!ref.mounted) return;
      ContainerRecord? matchedCompositeRecord;
      for (final r in records.values) {
        if (r.isCompositeSource &&
            r.compositeCarriers.any((c) => c['uri'] == single.uri)) {
          matchedCompositeRecord = r;
          break;
        }
      }

      if (matchedCompositeRecord != null) {
        final carriers = matchedCompositeRecord.compositeCarriers
            .map((c) => (
                  uri: c['uri'] ?? '',
                  displayName: c['name'] ?? '',
                ))
            .where((c) => c.uri.isNotEmpty)
            .toList();
        setCompositeCarriers(carriers, name: matchedCompositeRecord.label);
        state = state._copy(
          selectedUri: matchedCompositeRecord.uri,
          selectedName: matchedCompositeRecord.label,
        );
        await _initUnlockMethod(matchedCompositeRecord.uri);
        return;
      }

      // Check if this single file is an unremembered composite carrier
      final compositeApi = ref.read(vaultCompositeApiProvider);
      final profile =
          await compositeApi.profileCarriers(carrierUris: [single.uri]);
      if (!ref.mounted) return;
      final carrierBudget =
          (profile != null && profile.carriers.isNotEmpty)
              ? profile.carriers.first
              : null;

      if (carrierBudget != null &&
          carrierBudget.detectedFormat == 'composite_carrier') {
        setCompositeCarriers(
          [single],
          knownProfiles: {single.uri: carrierBudget},
        );
        return;
      }

      state = state._copy(
        selectedUri: single.uri,
        selectedName: single.displayName,
        containerFormat: 'container',
        clearCompositeCarrierUris: true,
        clearError: true,
        isPlainDiskImage:
            false, // re-checked below; don't carry over a stale true
      );
      lifecycle.warmContainer(single.uri);
      await _probeContainerFormat(single.uri);
    } finally {
      if (ref.mounted) state = state._copy(checkingContainer: false);
    }
  }

  Future<void> relocateContainer(AppLocalizations l10n) async {
    final oldUri = params.initialUri;
    if (oldUri == null) return;
    final lifecycle = ref.read(vaultLifecycleApiProvider);
    try {
      String newUri;
      String newDisplayName;
      String detectedFormat = state.containerFormat;
      List<KeyfileRef> pickedCompositeCarriers = const [];

      if (state.isComposite) {
        final picked = await lifecycle.pickCryptoFiles(needsWrite: true);
        if (picked.isEmpty || !ref.mounted) return;
        pickedCompositeCarriers = picked;
        final newCarrierUris = picked.map((c) => c.uri).toList();
        newUri = 'composite:${newCarrierUris.first}';
        newDisplayName = 'Composite Container (${picked.length} files)';
        detectedFormat = 'composite';
      } else if (state.isFolderVault) {
        final picked = await lifecycle.pickCryptomatorVault();
        if (picked == null || !ref.mounted) return;
        final format = picked.format;
        if (format == null) {
          state = state._copy(error: l10n.noVaultFolderFormatDetected);
          return;
        }
        detectedFormat = format;
        newUri = picked.uri;
        newDisplayName = picked.displayName;
      } else {
        final picked = await lifecycle.pickContainer();
        if (picked == null || !ref.mounted) return;
        newUri = picked.uri;
        newDisplayName = picked.displayName;
      }

      state = state._copy(loadingAuth: true);
      final repo = ref.read(containerRepositoryProvider);
      final records = await repo.loadAll();
      final existing = records[oldUri];
      if (existing == null) {
        if (ref.mounted) {
          state = state._copy(
            loadingAuth: false,
            error: l10n.savedContainerSettingsNotFound,
          );
        }
        return;
      }

      final savedPassword = await repo.getPassword(oldUri);
      final savedPim = await repo.getPim(oldUri);
      final savedPatternHash = await repo.getPatternHash(oldUri);
      final savedPinHash = await repo.getPinHash(oldUri);
      await repo.remove(oldUri);

      final migrated = ContainerRecord(
        uri: newUri,
        label: existing.label,
        rememberPassword: existing.rememberPassword,
        unlockMethod: existing.unlockMethod,
        autoCloseMins: existing.autoCloseMins,
        autoCloseNever: existing.autoCloseNever,
        autoCloseImmediately: existing.autoCloseImmediately,
        autoCloseScreenLockOnly: existing.autoCloseScreenLockOnly,
        documentProvider: existing.documentProvider,
        documentProviderFolders: existing.documentProviderFolders,
        thumbnailCacheMode: existing.thumbnailCacheMode,
        thumbnailQuality: existing.thumbnailQuality,
        galleryMetadataCacheMode: existing.galleryMetadataCacheMode,
        musicIndexCacheMode: existing.musicIndexCacheMode,
        alwaysOpenReadOnly: existing.alwaysOpenReadOnly,
        mountLocationMode: existing.mountLocationMode,
        mountDriveLetter: existing.mountDriveLetter,
        mountFolder: existing.mountFolder,
        cacheDerivedKey: existing.cacheDerivedKey,
        vaultDeleteAfterImportMode: existing.vaultDeleteAfterImportMode,
        pendingPassword: savedPassword,
        pendingPatternHash: savedPatternHash,
        pendingPinHash: savedPinHash,
        cipherId: existing.cipherId,
        hashId: existing.hashId,
        containerFormat: detectedFormat,
        keyfiles: existing.keyfiles,
        compositeCarriers: state.isComposite
            ? pickedCompositeCarriers
                .map((c) => {'uri': c.uri, 'name': c.displayName})
                .toList()
            : existing.compositeCarriers,
      );

      await repo.save(migrated);
      // The PIM is keyed by URI like the password, so it has to move too.
      if (savedPim != null) await repo.setPim(migrated.uri, int.tryParse(savedPim));
      if (!ref.mounted) return;
      state = state._copy(
        selectedUri: migrated.uri,
        selectedName: newDisplayName,
        unlockMethod: migrated.unlockMethod,
        cipherId: migrated.cipherId,
        hashId: migrated.hashId,
        containerFormat: migrated.containerFormat,
        storedPatternHash: savedPatternHash,
        storedPinHash: savedPinHash,
        containerMissing: false,
        compositeCarrierUris: state.isComposite
            ? pickedCompositeCarriers.map((c) => c.uri).toList()
            : state.compositeCarrierUris,
        loadingAuth: false,
        isPlainDiskImage:
            false, // re-checked below; don't carry over a stale true
      );
     unawaited(_probeContainerFormat(migrated.uri));

      if (state.unlockMethod == ContainerUnlockMethod.biometrics) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        if (ref.mounted) {
          state = state._copy(
            biometricAutoTriggerTick: state.biometricAutoTriggerTick + 1,
          );
        }
      }
    } catch (e) {
      if (ref.mounted) {
        state = state._copy(
          loadingAuth: false,
          error: l10n.couldNotUpdateContainerLocation(e.toString()),
        );
      }
    }
  }

  Future<void> pickKeyfiles() async {
    state = state._copy(pickingKeyfiles: true);
    try {
      final picked = await ref.read(vaultLifecycleApiProvider).pickKeyfiles();
      if (!ref.mounted) return;
      if (picked.isNotEmpty) {
        final newKeyfiles = mergeKeyfilesByUri(state.keyfiles, picked);
        state = state._copy(keyfiles: newKeyfiles, pickingKeyfiles: false);
      } else {
        state = state._copy(pickingKeyfiles: false);
      }
    } catch (_) {
      if (ref.mounted) state = state._copy(pickingKeyfiles: false);
    }
  }

  void removeKeyfile(KeyfileRef k) {
    state = state._copy(keyfiles: removeKeyfileByValue(state.keyfiles, k));
  }

  Future<void> pickHiddenKeyfiles() async {
    state = state._copy(pickingHiddenKeyfiles: true);
    try {
      final picked = await ref.read(vaultLifecycleApiProvider).pickKeyfiles();
      if (!ref.mounted) return;
      if (picked.isNotEmpty) {
        final newKeyfiles = mergeKeyfilesByUri(state.hiddenKeyfiles, picked);
        state = state._copy(
          hiddenKeyfiles: newKeyfiles,
          pickingHiddenKeyfiles: false,
        );
      } else {
        state = state._copy(pickingHiddenKeyfiles: false);
      }
    } catch (_) {
      if (ref.mounted) state = state._copy(pickingHiddenKeyfiles: false);
    }
  }

  void removeHiddenKeyfile(KeyfileRef k) {
    state = state._copy(hiddenKeyfiles: removeKeyfileByValue(state.hiddenKeyfiles, k));
  }

  Future<void> cancelUnlock() async {
    if (_trackedActiveVolId != null) {
      await ref
          .read(vaultLifecycleApiProvider)
          .cancelUnlock(_trackedActiveVolId!);
    }
    _trackedActiveVolId = null;
    state = state._copy(
      loading: false,
      clearActiveVolId: true,
      clearProgress: true,
    );
  }

  /// Swallows a stale-cached-key auth failure so the caller can fall back
  /// to real credentials, matching the pre-Riverpod
  /// `_unlockSwallowingStaleAuthFail`. Any other PlatformException
  /// (wrong password, corrupt container, etc.) still propagates.
  Future<T?> _unlockSwallowingStaleAuthFail<T>(
    Future<T?> Function() attempt,
  ) async {
    try {
      return await attempt();
    } on PlatformException catch (e) {
      if (e.code == 'AUTH_FAIL') return null;
      rethrow;
    }
  }

  /// Whether biometric unlock may still be used for [uri]: false after the
  /// device's biometrics changed (the vault has then just been put back on a
  /// manual password) or when that could not be determined. Either way the
  /// password UI is shown and the saved credentials are not touched.
  Future<bool> _biometricsAllowed(String uri, AppLocalizations l10n) async {
    BiometricGuardResult check;
    try {
      check = await ref.read(biometricEnrollmentGuardProvider).checkVault(uri);
    } catch (e) {
      VeLog.e('UnlockController', 'Biometric enrollment check failed', e);
      check = BiometricGuardResult.unavailable;
    }
    if (!ref.mounted) return false;
    switch (check) {
      case BiometricGuardResult.ok:
        return true;
      case BiometricGuardResult.reverted:
        state = state._copy(
          unlockMethod: ContainerUnlockMethod.password,
          showPasswordFallback: true,
          error: l10n.biometricsChangedFallbackMessage,
        );
        return false;
      case BiometricGuardResult.unavailable:
        state = state._copy(
          error: l10n.biometricNotAvailable,
          showPasswordFallback: true,
        );
        return false;
    }
  }

  Future<void> tryBiometric(AppLocalizations l10n) async {
    if (params.initialUri == null) return;
    if (state.isAuthenticating) return;
    try {
      state = state._copy(isAuthenticating: true);
      if (!await _biometricsAllowed(params.initialUri!, l10n)) return;
      final localAuth = LocalAuthentication();
      final canCheck = await localAuth.canCheckBiometrics;
      final isSupported = await localAuth.isDeviceSupported();
      if (!canCheck || !isSupported) {
        if (ref.mounted) {
          state = state._copy(
            error: l10n.biometricNotAvailable,
            showPasswordFallback: true,
          );
        }
        return;
      }

      final ok = await localAuth.authenticate(
        localizedReason:
            l10n.authenticateToUnlockPrompt(l10n.biometricSubjectContainer),
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      // Checked again after the prompt: saved credentials are only released
      // while the biometrics are still the ones this vault was set up with.
      if (ok &&
          ref.mounted &&
          await _biometricsAllowed(params.initialUri!, l10n)) {
        final uri = params.initialUri!;
        await _cachedKeyThenSavedCredentials(
          uri: uri,
          l10n: l10n,
          noSavedCredentialsMessage: l10n.initSecureCredsBiometricMessage,
        );
      }
    } on LocalAuthException catch (e) {
      final desc = e.description?.toLowerCase() ?? '';
      if (isBiometricCancellation(e.code.name, e.description)) return;
      if (e.code.name.toLowerCase().contains('progress') ||
          desc.contains('progress')) {
        return;
      }
      if (ref.mounted) {
        state = state._copy(
          error: l10n.biometricErrorWithCode(e.code.name),
          showPasswordFallback: true,
        );
      }
    } on PlatformException catch (e) {
      if (isBiometricCancellation(e.code, e.message)) return;
      if (e.code == 'auth_in_progress' ||
          e.code == 'AuthenticationInProgress' ||
          (e.message?.contains('Authentication in progress') ?? false)) {
        return;
      }
      if (ref.mounted) {
        state = state._copy(
          error: l10n.biometricErrorWithCode(e.message ?? ''),
          showPasswordFallback: true,
        );
      }
    } finally {
      if (ref.mounted) state = state._copy(isAuthenticating: false);
    }
  }

  Future<void> onPatternComplete(
    List<int> pattern,
    AppLocalizations l10n,
  ) async {
    final uri = params.initialUri;
    if (uri == null) return;
    if (state.storedPatternHash == null) {
      state = state._copy(
        error: l10n.noPatternConfiguredMessage,
        showPasswordFallback: true,
      );
      return;
    }
    final lockout = await PatternUnlockThrottle.currentLockout(uri);
    if (lockout != null) {
      state = state._copy(
        error: l10n.tooManyFailedAttempts(lockout.inSeconds),
        patternError: true,
      );
      Future.delayed(const Duration(milliseconds: 800), () {
        if (ref.mounted) {
          state = state._copy(
            patternError: false,
            patternResetKey: state.patternResetKey + 1,
          );
        }
      });
      return;
    }

    final cryptoApi = ref.read(vaultCryptoApiProvider);
    final ok = await verifyPattern(
      cryptoApi,
      pattern,
      state.storedPatternHash!,
    );
    if (ok) {
      await PatternUnlockThrottle.clear(uri);
      if (!ref.mounted) return;
      await _cachedKeyThenSavedCredentials(
        uri: uri,
        l10n: l10n,
        noSavedCredentialsMessage: l10n.initSecureCredsPatternMessage,
      );
    } else {
      final newLockout = await PatternUnlockThrottle.recordFailure(uri);
      state = newLockout != null
          ? state._copy(
              patternError: true,
              error: l10n.lockedAfterFailedAttempts(newLockout.inSeconds),
            )
          : state._copy(patternError: true);
      Future.delayed(const Duration(milliseconds: 800), () {
        if (ref.mounted) {
          state = state._copy(
            patternError: false,
            patternResetKey: state.patternResetKey + 1,
          );
        }
      });
    }
  }

  Future<void> onPinComplete(String pin, AppLocalizations l10n) async {
    final uri = params.initialUri;
    if (uri == null) return;
    if (state.storedPinHash == null) {
      state = state._copy(
        error: l10n.noPinConfiguredMessage,
        showPasswordFallback: true,
      );
      return;
    }
    final lockout = await PinUnlockThrottle.currentLockout(uri);
    if (lockout != null) {
      state = state._copy(
        error: l10n.tooManyFailedAttempts(lockout.inSeconds),
        pinError: true,
      );
      Future.delayed(const Duration(milliseconds: 800), () {
        if (ref.mounted) {
          state = state._copy(
            pinError: false,
            pinResetKey: state.pinResetKey + 1,
          );
        }
      });
      return;
    }

    final cryptoApi = ref.read(vaultCryptoApiProvider);
    final ok = await verifyPin(cryptoApi, pin, state.storedPinHash!);
    if (ok) {
      await PinUnlockThrottle.clear(uri);
      if (!ref.mounted) return;
      await _cachedKeyThenSavedCredentials(
        uri: uri,
        l10n: l10n,
        noSavedCredentialsMessage: l10n.initSecureCredsPinMessage,
      );
    } else {
      final newLockout = await PinUnlockThrottle.recordFailure(uri);
      state = newLockout != null
          ? state._copy(
              pinError: true,
              error: l10n.lockedAfterFailedAttempts(newLockout.inSeconds),
            )
          : state._copy(pinError: true);
      Future.delayed(const Duration(milliseconds: 800), () {
        if (ref.mounted) {
          state = state._copy(
            pinError: false,
            pinResetKey: state.pinResetKey + 1,
          );
        }
      });
    }
  }

  /// Shared by [tryBiometric] and [onPatternComplete]/[onPinComplete]'s
  /// auth-success branch: check for a cached derived key first, unlock with
  /// it if present, otherwise fall back to the saved password + PIM +
  /// keyfiles, otherwise show [noSavedCredentialsMessage]. One helper for
  /// every custom-unlock method so a credential can't be replayed by one
  /// method and forgotten by another.
  Future<void> _cachedKeyThenSavedCredentials({
    required String uri,
    required AppLocalizations l10n,
    required String noSavedCredentialsMessage,
  }) async {
    final records = await ref.read(containerRepositoryProvider).loadAll();
    final record = records[uri];

    final appSettings = await ref
        .read(appSettingsServiceProvider)
        .loadSettings();
    final shouldCacheGoingForward =
        (record?.cacheDerivedKey ?? false) ||
        appSettings.defaultDerivedKeyCacheEnabled;
    final shouldPreloadCachedKey = record?.cacheDerivedKey ?? false;

    final cachedKey = shouldPreloadCachedKey
        ? await ref.read(vaultCryptoApiProvider).loadDerivedKey(uri)
        : null;

    if (!ref.mounted) return;

    if (cachedKey != null && cachedKey.isNotEmpty) {
      await unlock(
        l10n: l10n,
        preservedKey: cachedKey,
        shouldCacheDerivedKeyOverride: shouldCacheGoingForward,
      );
      return;
    }

    final repo = ref.read(containerRepositoryProvider);
    final pw = await repo.getPassword(uri);
    // The PIM is part of the credential set: without it a PIM-protected
    // volume derives the wrong header key and the unlock fails, even though
    // password and keyfiles are right. (A cached derived key skips the
    // derivation, which is why only that path used to work.)
    final savedPim = await repo.getPim(uri);
    final savedKeyfiles = record?.keyfiles ?? [];
    final savedKeyfilePaths = savedKeyfiles.map((k) => k['uri']!).toList();
    if (!ref.mounted) return;
    if (pw != null || savedKeyfilePaths.isNotEmpty) {
      await unlock(
        l10n: l10n,
        shouldCacheDerivedKeyOverride: shouldCacheGoingForward,
        passwordOverride: pw ?? '',
        pimText: savedPim,
        keyfilePathsOverride: savedKeyfilePaths,
      );
    } else {
      state = state._copy(
        error: noSavedCredentialsMessage,
        showPasswordFallback: true,
      );
    }
  }

  String? _localizedUnlockAuthError(PlatformException e, AppLocalizations l10n) {
    if (e.code != 'AUTH_FAIL') return null;
    final reason = e.details?.toString() ?? e.message ?? '';
    switch (reason) {
      case 'INCORRECT_HIDDEN_VOLUME_CREDENTIALS':
        return l10n.hiddenVolumePasswordsDoNotMatch;
      case 'INCORRECT_PASSWORD_OR_INVALID_CONTAINER':
        return l10n.incorrectPasswordOrInvalidContainer;
      case 'INCORRECT_PASSWORD':
        return l10n.incorrectPassword;
      case 'COMPOSITE_CARRIERS_INCOMPLETE':
        // Password was correct, but the carrier files supplied for this
        // unlock don't add up to the full volume recorded in the header --
        // i.e. one or more of the original carrier files weren't selected.
        return l10n.compositeIncorrectCredentialsOrCarrierMismatchError;
      default:
        return null;
    }
  }

  Future<void> _restoreSavedPasswordIfMissing(
    String uri,
    String password,
  ) async {
    if (params.initialUri == null || password.isEmpty) return;
    try {
      final repo = ref.read(containerRepositoryProvider);
      final record = (await repo.loadAll())[uri];
      if (record == null ||
          record.unlockMethod == ContainerUnlockMethod.password) {
        return;
      }
      final saved = await repo.getPassword(uri);
      if (saved != null && saved.isNotEmpty) return;
      await repo.save(record.copyWith(pendingPassword: password));
      VeLog.i(
        'UnlockController',
        'Restored missing saved password for ${VeLog.censorUri(uri)} after manual unlock',
      );
    } catch (e) {
      VeLog.w('UnlockController', '_restoreSavedPasswordIfMissing failed', e);
    }
  }


  /// Counterpart of [_restoreSavedPasswordIfMissing] for the PIM. A manual
  /// unlock proves [pim] (the PIM that actually derived the key, 0 when none
  /// was needed or a cached key was used), so a custom-unlock vault that has
  /// no PIM saved gets it back and pattern/PIN/biometric unlock works again.
  Future<void> _restoreSavedPimIfMissing(String uri, int pim) async {
    if (params.initialUri == null || pim <= 0) return;
    try {
      final repo = ref.read(containerRepositoryProvider);
      final record = (await repo.loadAll())[uri];
      if (record == null ||
          record.unlockMethod == ContainerUnlockMethod.password) {
        return;
      }
      if (await repo.getPim(uri) != null) return;
      await repo.setPim(uri, pim);
      VeLog.i(
        'UnlockController',
        'Restored missing saved PIM for ${VeLog.censorUri(uri)} after manual unlock',
      );
    } catch (e) {
      VeLog.w('UnlockController', '_restoreSavedPimIfMissing failed', e);
    }
  }

  /// Counterpart of [_restoreSavedPasswordIfMissing] for keyfiles: a manual
  /// unlock proves [keyfiles] (the ones the user picked), so a custom-unlock
  /// vault that has none saved gets them back and pattern/PIN/biometric unlock
  /// can replay them.
  Future<void> _restoreSavedKeyfilesIfMissing(
    String uri,
    List<Map<String, String>> keyfiles,
  ) async {
    if (params.initialUri == null || keyfiles.isEmpty) return;
    try {
      final repo = ref.read(containerRepositoryProvider);
      final record = (await repo.loadAll())[uri];
      if (record == null ||
          record.unlockMethod == ContainerUnlockMethod.password ||
          record.keyfiles.isNotEmpty) {
        return;
      }
      await repo.save(record.copyWith(keyfiles: keyfiles));
      VeLog.i(
        'UnlockController',
        'Restored missing saved keyfiles for ${VeLog.censorUri(uri)} after manual unlock',
      );
    } catch (e) {
      VeLog.w('UnlockController', '_restoreSavedKeyfilesIfMissing failed', e);
    }
  }

  static bool _sameKeyfileUris(
    List<Map<String, String>> a,
    List<Map<String, String>> b,
  ) {
    final ua = a.map((k) => k['uri']).toSet();
    final ub = b.map((k) => k['uri']).toSet();
    return ua.length == ub.length && ua.containsAll(ub);
  }

  Future<ContainerRecord> _keepExistingRecordOnReAdd(
    ContainerRecord existing,
    String password, {
    int pim = 0,
    List<Map<String, String>> keyfiles = const [],
  }) async {
    if (existing.unlockMethod == ContainerUnlockMethod.password ||
        (password.isEmpty && pim <= 0 && keyfiles.isEmpty)) {
      return existing;
    }
    try {
      final repo = ref.read(containerRepositoryProvider);
      final savePassword =
          password.isNotEmpty &&
          await repo.getPassword(existing.uri) != password;
      final saveKeyfiles =
          keyfiles.isNotEmpty && !_sameKeyfileUris(existing.keyfiles, keyfiles);
      if (savePassword || saveKeyfiles) {
        await repo.save(
          existing.copyWith(
            pendingPassword: savePassword ? password : null,
            keyfiles: saveKeyfiles ? keyfiles : null,
          ),
        );
      }
      if (pim > 0 && await repo.getPim(existing.uri) != '$pim') {
        await repo.setPim(existing.uri, pim);
      }
    } catch (e) {
      VeLog.w('UnlockController', '_keepExistingRecordOnReAdd failed', e);
    }
    return existing;
  }

  /// Unlocks with the password exactly as typed.
  ///
  /// Whitespace is part of a password, so it is sent untouched (see
  /// typed_password.dart). Builds before this stripped it, so somebody used to
  /// a stray trailing space would now be refused; a refused attempt whose typed
  /// password has surrounding whitespace is therefore repeated once without it.
  Future<void> unlock({
    String? passwordText,
    String? pimText,
    String? hiddenPasswordText,
    String? hiddenPimText,
    String? passwordOverride,
    Uint8List? preservedKey,
    bool? shouldCacheDerivedKeyOverride,
    List<String>? keyfilePathsOverride,
    required AppLocalizations l10n,
    bool passwordPrefilled = false,
  }) async {
    final retried = await unlockWithWhitespaceFallback(
      typed: passwordText,
      // A saved password or a cached key is replayed exactly as stored.
      retryAllowed: passwordOverride == null && preservedKey == null,
      attempt: (password) {
        _authFailedLastAttempt = false;
        return _unlockAttempt(
          passwordText: password,
          pimText: pimText,
          hiddenPasswordText: hiddenPasswordText,
          hiddenPimText: hiddenPimText,
          passwordOverride: passwordOverride,
          preservedKey: preservedKey,
          shouldCacheDerivedKeyOverride: shouldCacheDerivedKeyOverride,
          keyfilePathsOverride: keyfilePathsOverride,
          l10n: l10n,
          passwordPrefilled: passwordPrefilled,
        );
      },
      wasRefused: () => _authFailedLastAttempt,
      stillActive: () => ref.mounted,
      onRetry: () => VeLog.i(
        'UnlockController',
        'Typed password was refused as typed; retrying without surrounding whitespace',
      ),
    );
    if (retried && ref.mounted && state.mountedSuccess != null) {
      VeLog.i(
        'UnlockController',
        'Unlocked only after removing whitespace around the typed password',
      );
    }
  }

  /// Asks `vaultexplorer-cli` to lock the conflicting vault session. Returns true when the lock
  /// succeeded so the caller can immediately retry unlocking.
  Future<bool> lockCliConflict({required bool force}) async {
    final conflict = state.cliConflict;
    if (conflict == null || state.loading) return false;
    state = state._copy(loading: true);
    final result = await ref.read(vaultLifecycleApiProvider).lockCliVault(
      name: conflict.name,
      containerPath: conflict.path,
      force: force,
    );
    if (!ref.mounted) return false;
    if (result.ok) {
      state = state._copy(loading: false, clearError: true);
      return true;
    }
    state = state._copy(
      loading: false,
      error: result.message,
      cliConflict: result.code == 'BUSY' ? conflict.withNeedsForce(true) : conflict,
    );
    return false;
  }

  Future<void> _unlockAttempt({
    String? passwordText,
    String? pimText,
    String? hiddenPasswordText,
    String? hiddenPimText,
    String? passwordOverride,
    Uint8List? preservedKey,
    bool? shouldCacheDerivedKeyOverride,
    List<String>? keyfilePathsOverride,
    required AppLocalizations l10n,
    bool passwordPrefilled = false,
  }) async {
    final uri = state.selectedUri;
    if (uri == null) return;

    var effectivePassword = passwordOverride ?? passwordText ?? '';
    final effectiveKeyfiles =
        keyfilePathsOverride ?? state.keyfiles.map((k) => k.uri).toList();
    // Keyfiles the user picked for this unlock, as opposed to ones replayed
    // from saved credentials (those are already on the record).
    final typedKeyfiles = keyfilePathsOverride == null
        ? [
            for (final k in state.keyfiles)
              {'uri': k.uri, 'name': k.displayName},
          ]
        : const <Map<String, String>>[];

    state = state._copy(
      loading: true,
      clearError: true,
      clearActiveVolId: true,
      clearProgress: true,
    );
    final lifecycle = ref.read(vaultLifecycleApiProvider);
    final crypto = ref.read(vaultCryptoApiProvider);

    try {
      if (state.isComposite) {
        final carrierUris = state.compositeCarrierUris.isNotEmpty
            ? state.compositeCarrierUris
            : (uri.startsWith('composite:') ? [uri.substring(10)] : <String>[]);
        if (carrierUris.isEmpty) {
          if (ref.mounted) {
            state = state._copy(
              loading: false,
              error: l10n.compositeNoCarrierFilesFoundError,
            );
          }
          return;
        }

        final pim = clampPim(
          pimText != null && pimText.isNotEmpty ? int.tryParse(pimText) ?? 0 : 0,
        );
        final name = state.selectedName ?? 'Composite Container (${carrierUris.length} files)';

        final compositeApi = ref.read(vaultCompositeApiProvider);
        final result = await compositeApi.unlockCompositeContainer(
          carrierUris: carrierUris,
          password: effectivePassword,
          pim: pim,
          cipherId: state.cipherId,
          hashId: state.hashId,
          keyfilePaths: effectiveKeyfiles,
          readOnly: state.readOnly,
          displayName: name,
          documentProvider: state.documentProvider,
          mountTarget: state.effectiveMountTarget,
          autoMountFolders: params.autoMountFolders,
        );

        if (result == null) {
          _authFailedLastAttempt = true;
          if (ref.mounted) {
            state = state._copy(
              loading: false,
              error: l10n.compositeIncorrectCredentialsOrCarrierMismatchError,
            );
          }
          return;
        }

        await ref.read(appSecureStorageProvider).write(
          key: 'temp_pw_$uri',
          value: effectivePassword,
        );
        await ref.read(containerRepositoryProvider).setTempPim(uri, pim);
        await ref
            .read(containerRepositoryProvider)
            .setTempKeyfiles(uri, typedKeyfiles);
        await _restoreSavedPasswordIfMissing(uri, effectivePassword);
        await _restoreSavedPimIfMissing(uri, pim);
        await _restoreSavedKeyfilesIfMissing(uri, typedKeyfiles);
        final mountedContainer = MountedContainer(
          uri: uri,
          displayName: name,
          volId: result.volId,
          rootFiles: result.files,
          mountedAt: DateTime.now(),
          totalSpace: 0,
          freeSpace: 0,
          readOnly: state.readOnly,
          containerFormat: result.containerFormat,
        );

        final repo = ref.read(containerRepositoryProvider);
        final records = await repo.loadAll();
        ContainerRecord? savedRecord = records[uri];

        if (params.initialUri == null && state.remember && savedRecord != null) {
          savedRecord = await _keepExistingRecordOnReAdd(
            savedRecord,
            effectivePassword,
            pim: pim,
            keyfiles: typedKeyfiles,
          );
        } else if (params.initialUri == null && state.remember) {
          savedRecord = ContainerRecord(
            uri: uri,
            label: name,
            rememberPassword: false,
            unlockMethod: ContainerUnlockMethod.password,
            autoCloseMins: 0,
            documentProvider: state.documentProvider,
            mountLocationMode: state.mountLocationMode,
            mountDriveLetter: state.mountDriveLetter,
            mountFolder: state.mountFolder,
            documentProviderFolders: const [],
            cacheDerivedKey: false,
            cipherId: result.matchedCipherId,
            hashId: result.matchedHashId,
            containerFormat: result.containerFormat,
            keyfiles: state.keyfiles
                .map((k) => {'uri': k.uri, 'name': k.displayName})
                .toList(),
            compositeCarriers: carrierUris
                .map((u) => {
                      'uri': u,
                      'name':
                          state.compositeCarrierNames[u] ?? _fallbackCarrierName(u),
                    })
                .toList(),
          );
          await repo.save(savedRecord);
        }

        if (ref.mounted) {
          state = state._copy(
            loading: false,
            mountedSuccess: (container: mountedContainer, record: savedRecord),
          );
        }
        return;
      }

      final isFolder = state.isFolderVault;
      final isCryfs = state.isCryfs;
      final isGocryptfs = state.isGocryptfs;
      final isCryptomator = state.isCryptomator;

      if (isFolder) {
        final name = state.selectedName ?? 'Vault';
        ({
          int volId,
          List<String> files,
          int matchedCipherId,
          int matchedHashId,
          String containerFormat,
        })?
        result;
        if (isCryptomator) {
          result = await lifecycle.unlockCryptomatorVault(
            uri,
            effectivePassword,
            displayName: name,
            documentProvider: state.documentProvider,
            mountTarget: state.effectiveMountTarget,
            autoMountFolders: params.autoMountFolders,
            readOnly: state.readOnly,
          );
        } else if (isGocryptfs) {
          result = await lifecycle.unlockGocryptfsVault(
            uri,
            effectivePassword,
            displayName: name,
            documentProvider: state.documentProvider,
            mountTarget: state.effectiveMountTarget,
            autoMountFolders: params.autoMountFolders,
            readOnly: state.readOnly,
          );
        } else {
          // CryFS: the only folder-vault format that supports derived-key
          // caching, mirroring the pre-migration branch exactly.
          final records = await ref.read(containerRepositoryProvider).loadAll();
          final cryfsRecord = records[uri];
          final appSettings = await ref
              .read(appSettingsServiceProvider)
              .loadSettings();
          final isKnownRecord = cryfsRecord != null;
          final shouldCacheDerivedKey =
              shouldCacheDerivedKeyOverride ??
              ((isKnownRecord || state.remember) &&
                  ((cryfsRecord?.cacheDerivedKey ?? false) ||
                      appSettings.defaultDerivedKeyCacheEnabled));
          final shouldPreloadCachedKey =
              preservedKey == null &&
              state.unlockMethod == ContainerUnlockMethod.rememberPassword &&
              passwordPrefilled &&
              (cryfsRecord?.cacheDerivedKey ?? false);
          final resolvedPreservedKey =
              preservedKey ??
              (shouldPreloadCachedKey
                  ? await crypto.loadDerivedKey(uri)
                  : null);

          result = resolvedPreservedKey == null
              ? await lifecycle.unlockCryfsVault(
                  uri,
                  effectivePassword,
                  displayName: name,
                  documentProvider: state.documentProvider,
                  mountTarget: state.effectiveMountTarget,
                  autoMountFolders: params.autoMountFolders,
                  readOnly: state.readOnly,
                  cacheDerivedKey: shouldCacheDerivedKey,
                )
              : await _unlockSwallowingStaleAuthFail(
                  () => lifecycle.unlockCryfsVault(
                    uri,
                    effectivePassword,
                    displayName: name,
                    documentProvider: state.documentProvider,
                    mountTarget: state.effectiveMountTarget,
                    autoMountFolders: params.autoMountFolders,
                    readOnly: state.readOnly,
                    preservedKey: resolvedPreservedKey,
                    cacheDerivedKey: shouldCacheDerivedKey,
                  ),
                );

          if (result == null && resolvedPreservedKey != null) {
            // Cached key was stale/invalid -- purge it and silently retry
            // with the real saved password before surfacing an error.
            await crypto.clearDerivedKey(uri);
            if (effectivePassword.isEmpty) {
              effectivePassword =
                  await ref.read(containerRepositoryProvider).getPassword(uri) ??
                  '';
            }
            if (effectivePassword.isNotEmpty) {
              result = await lifecycle.unlockCryfsVault(
                uri,
                effectivePassword,
                displayName: name,
                documentProvider: state.documentProvider,
                mountTarget: state.effectiveMountTarget,
                autoMountFolders: params.autoMountFolders,
                readOnly: state.readOnly,
                cacheDerivedKey: shouldCacheDerivedKey,
              );
            }
          }
        }

        if (result == null) {
          _authFailedLastAttempt = true;
          if (ref.mounted) {
            state = state._copy(
              loading: false,
              error: l10n.incorrectPasswordOrInvalidVault,
            );
          }
          return;
        }

        await ref.read(appSecureStorageProvider).write(
          key: 'temp_pw_$uri',
          value: effectivePassword,
        );
        await _restoreSavedPasswordIfMissing(uri, effectivePassword);
        final mountedContainer = MountedContainer(
          uri: uri,
          displayName: name,
          volId: result.volId,
          rootFiles: result.files,
          mountedAt: DateTime.now(),
          totalSpace: 0,
          freeSpace: 0,
          readOnly: state.readOnly,
          containerFormat: result.containerFormat,
        );

        final repo = ref.read(containerRepositoryProvider);
        final records = await repo.loadAll();
        ContainerRecord? record = records[uri];

        if (params.initialUri == null && state.remember && record != null) {
          record = await _keepExistingRecordOnReAdd(record, effectivePassword);
        } else if (params.initialUri == null && state.remember) {
          final appSettings = await ref
              .read(appSettingsServiceProvider)
              .loadSettings();
          final shouldCacheDerivedKey =
              shouldCacheDerivedKeyOverride ??
              (appSettings.defaultDerivedKeyCacheEnabled);
          record = ContainerRecord(
            uri: uri,
            label: name,
            rememberPassword: false,
            unlockMethod: ContainerUnlockMethod.password,
            autoCloseMins: 0,
            documentProvider: state.documentProvider,
            mountLocationMode: state.mountLocationMode,
            mountDriveLetter: state.mountDriveLetter,
            mountFolder: state.mountFolder,
            documentProviderFolders: const [],
            cacheDerivedKey: isCryfs && shouldCacheDerivedKey,
            cipherId: state.cipherId,
            hashId: state.hashId,
            containerFormat: result.containerFormat,
            keyfiles: const [],
          );
          await repo.save(record);
        }

        if (ref.mounted) {
          state = state._copy(
            loading: false,
            mountedSuccess: (container: mountedContainer, record: record),
          );
        }
        return;
      }

      final pim = clampPim(
        pimText != null && pimText.isNotEmpty ? int.tryParse(pimText) ?? 0 : 0,
      );
      final hiddenPim = clampPim(
        hiddenPimText != null && hiddenPimText.isNotEmpty
            ? int.tryParse(hiddenPimText) ?? 0
            : 0,
      );
      final hiddenKeyfiles = state.hiddenKeyfiles.map((k) => k.uri).toList();
      final name = state.selectedName ?? 'Container';

      final records = await ref.read(containerRepositoryProvider).loadAll();
      final record = records[uri];
      final appSettings = await ref
          .read(appSettingsServiceProvider)
          .loadSettings();
      final isKnownRecord = record != null;
      final shouldCacheDerivedKey =
          shouldCacheDerivedKeyOverride ??
          ((isKnownRecord || state.remember) &&
              ((record?.cacheDerivedKey ?? false) ||
                  appSettings.defaultDerivedKeyCacheEnabled));
      final shouldPreloadCachedKey =
          preservedKey == null &&
          state.unlockMethod == ContainerUnlockMethod.rememberPassword &&
          passwordPrefilled &&
          (record?.cacheDerivedKey ?? false);
      final resolvedPreservedKey =
          preservedKey ??
          (shouldPreloadCachedKey ? await crypto.loadDerivedKey(uri) : null);

      var result = resolvedPreservedKey == null
          ? await lifecycle.unlockContainer(
              uri,
              effectivePassword,
              pim,
              displayName: name,
              documentProvider: state.documentProvider,
              mountTarget: state.effectiveMountTarget,
              autoMountFolders: params.autoMountFolders,
              cipherId: state.cipherId,
              hashId: state.hashId,
              preservedKey: resolvedPreservedKey,
              cacheDerivedKey: shouldCacheDerivedKey,
              keyfilePaths: effectiveKeyfiles,
              readOnly: state.readOnly,
              useBackupHeader: state.useBackupHeader,
              protectHiddenVolume: state.protectHiddenVolume,
              hiddenVolumePassword: hiddenPasswordText,
              hiddenVolumePim: hiddenPim,
              hiddenVolumeCipherId: state.hiddenCipherId,
              hiddenVolumeHashId: state.hiddenHashId,
              hiddenVolumeKeyfilePaths: hiddenKeyfiles,
            )
          : await _unlockSwallowingStaleAuthFail(
              () => lifecycle.unlockContainer(
                uri,
                effectivePassword,
                pim,
                displayName: name,
                documentProvider: state.documentProvider,
                mountTarget: state.effectiveMountTarget,
                autoMountFolders: params.autoMountFolders,
                cipherId: state.cipherId,
                hashId: state.hashId,
                preservedKey: resolvedPreservedKey,
                cacheDerivedKey: shouldCacheDerivedKey,
                keyfilePaths: effectiveKeyfiles,
                readOnly: state.readOnly,
                useBackupHeader: state.useBackupHeader,
                protectHiddenVolume: state.protectHiddenVolume,
                hiddenVolumePassword: hiddenPasswordText,
                hiddenVolumePim: hiddenPim,
                hiddenVolumeCipherId: state.hiddenCipherId,
                hiddenVolumeHashId: state.hiddenHashId,
                hiddenVolumeKeyfilePaths: hiddenKeyfiles,
              ),
            );

      // The PIM that actually derived the key, as opposed to one that was
      // merely passed along: a cached-key unlock never used it.
      var credentialsPim = resolvedPreservedKey == null ? pim : 0;

      if (result == null && resolvedPreservedKey != null) {
        // Cached key was stale/invalid -- purge it and silently retry with
        // the real credentials before surfacing anything to the UI.
        await crypto.clearDerivedKey(uri);
        var retryPim = pim;
        var retryKeyfiles = effectiveKeyfiles;
        if (effectivePassword.isEmpty) {
          // A cached-key unlock (pattern / PIN / biometrics) carries no
          // credentials of its own, so replay everything that was saved with
          // the password -- PIM and keyfiles included.
          final repo = ref.read(containerRepositoryProvider);
          effectivePassword = await repo.getPassword(uri) ?? '';
          if (retryPim == 0) {
            retryPim = clampPim(int.tryParse(await repo.getPim(uri) ?? '') ?? 0);
          }
          if (retryKeyfiles.isEmpty) {
            retryKeyfiles = (record?.keyfiles ?? const <Map<String, String>>[])
                .map((k) => k['uri']!)
                .toList();
          }
        }
        if (effectivePassword.isNotEmpty || retryKeyfiles.isNotEmpty) {
          result = await lifecycle.unlockContainer(
            uri,
            effectivePassword,
            retryPim,
            displayName: name,
            documentProvider: state.documentProvider,
            mountTarget: state.effectiveMountTarget,
            autoMountFolders: params.autoMountFolders,
            cipherId: state.cipherId,
            hashId: state.hashId,
            preservedKey: null,
            cacheDerivedKey: shouldCacheDerivedKey,
            keyfilePaths: retryKeyfiles,
            readOnly: state.readOnly,
            useBackupHeader: state.useBackupHeader,
            protectHiddenVolume: state.protectHiddenVolume,
            hiddenVolumePassword: hiddenPasswordText,
            hiddenVolumePim: hiddenPim,
            hiddenVolumeCipherId: state.hiddenCipherId,
            hiddenVolumeHashId: state.hiddenHashId,
            hiddenVolumeKeyfilePaths: hiddenKeyfiles,
          );
          credentialsPim = retryPim;
        }
      }

      if (result == null) {
        _authFailedLastAttempt = true;
        if (ref.mounted) {
          state = state._copy(
            loading: false,
            error: l10n.incorrectCredentialsOrInvalidContainer,
          );
        }
        return;
      }

      await ref.read(appSecureStorageProvider).write(
        key: 'temp_pw_$uri',
        value: effectivePassword,
      );
      // Like the PIM: only keyfiles that actually derived the key count, not
      // ones carried along while a cached key did the unlocking.
      final credentialsKeyfiles = resolvedPreservedKey == null
          ? typedKeyfiles
          : const <Map<String, String>>[];
      await ref
          .read(containerRepositoryProvider)
          .setTempPim(uri, credentialsPim);
      await ref
          .read(containerRepositoryProvider)
          .setTempKeyfiles(uri, credentialsKeyfiles);
      await _restoreSavedPasswordIfMissing(uri, effectivePassword);
      await _restoreSavedPimIfMissing(uri, credentialsPim);
      await _restoreSavedKeyfilesIfMissing(uri, credentialsKeyfiles);
      final mountedContainer = MountedContainer(
        uri: uri,
        displayName: name,
        volId: result.volId,
        rootFiles: result.files,
        mountedAt: DateTime.now(),
        totalSpace: 0,
        freeSpace: 0,
        // Native may have mounted read-only even though read-write was
        // requested (the storage provider refused write access).
        readOnly: state.readOnly || result.readOnly,
        containerFormat: result.containerFormat,
      );

      ContainerRecord? savedRecord = record;
      if (params.initialUri == null && state.remember && savedRecord != null) {
        savedRecord = await _keepExistingRecordOnReAdd(
          savedRecord,
          effectivePassword,
          pim: credentialsPim,
          keyfiles: credentialsKeyfiles,
        );
      } else if (params.initialUri == null && state.remember) {
        savedRecord = ContainerRecord(
          uri: uri,
          label: name,
          rememberPassword: false,
          unlockMethod: ContainerUnlockMethod.password,
          autoCloseMins: 0,
          documentProvider: state.documentProvider,
          mountLocationMode: state.mountLocationMode,
          mountDriveLetter: state.mountDriveLetter,
          mountFolder: state.mountFolder,
          documentProviderFolders: const [],
          cacheDerivedKey: shouldCacheDerivedKey,
          cipherId: state.cipherId,
          hashId: state.hashId,
          containerFormat: result.containerFormat,
          keyfiles: state.keyfiles
              .map((k) => {'uri': k.uri, 'name': k.displayName})
              .toList(),
        );
        await ref.read(containerRepositoryProvider).save(savedRecord);
      }

      if (ref.mounted) {
        state = state._copy(
          loading: false,
          mountedSuccess: (container: mountedContainer, record: savedRecord),
        );
      }
    } on PlatformException catch (e) {
      if (ref.mounted && e.code != 'CANCELLED') {
        if (e.code == 'VAULT_BUSY_CLI') {
          state = state._copy(
            loading: false,
            error: e.message ?? 'This vault is open in vaultexplorer-cli.',
            cliConflict: CliVaultConflict.fromDetails(e.details),
          );
          return;
        }
        final authError = _localizedUnlockAuthError(e, l10n);
        if (authError != null) _authFailedLastAttempt = true;
        state = state._copy(loading: false, error: authError ?? e.message ?? '$e', clearCliConflict: true);
      }
    } catch (e) {
      if (ref.mounted) {
        state = state._copy(loading: false, error: '$e');
      }
    }
  }
}
