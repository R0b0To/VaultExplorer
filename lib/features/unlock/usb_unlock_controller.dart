import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/biometric_auth_utils.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/utils/validation_utils.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/models/container_format.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/usb_device_info.dart';
import 'package:vaultexplorer/data/services/app_secure_storage.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/biometric_enrollment_guard.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/features/lock/widgets/pattern_lock_view.dart';
import 'package:vaultexplorer/features/lock/widgets/pin_lock_view.dart';
import 'package:vaultexplorer/features/unlock/typed_password.dart';
import 'package:vaultexplorer/features/unlock/unlock_lockout_throttle.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

part 'usb_unlock_controller.g.dart';

const _kUsbUnlockKeep = Object();

@immutable
class UsbUnlockParams {
  final ContainerRecord? existingRecord;
  final String? prefillPassword;
  final bool documentProvider;
  final DesktopMountTarget mountTarget;
  final List<String> autoMountFolders;
  final List<String> mountedUris;

  const UsbUnlockParams({
    this.existingRecord,
    this.prefillPassword,
    this.documentProvider = false,
    this.mountTarget = DesktopMountTarget.inherit,
    this.autoMountFolders = const [],
    this.mountedUris = const [],
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UsbUnlockParams &&
          other.existingRecord == existingRecord &&
          other.prefillPassword == prefillPassword &&
          other.documentProvider == documentProvider &&
          other.mountTarget == mountTarget &&
          listEquals(other.autoMountFolders, autoMountFolders) &&
          listEquals(other.mountedUris, mountedUris);

  @override
  int get hashCode => Object.hash(
    existingRecord,
    prefillPassword,
    documentProvider,
    mountTarget,
    Object.hashAll(autoMountFolders),
    Object.hashAll(mountedUris),
  );
}

class UsbUnlockState {
  final List<UsbDeviceInfo> devices;
  final UsbDeviceInfo? selected;
  final bool loadingDevices;
  final bool requestingPermission;
  final bool loading;
  final bool readOnly;
  final bool documentProvider;
  final DesktopMountMode mountLocationMode;
  final String? mountDriveLetter;
  final String? mountFolder;
  final bool useBackupHeader;
  final bool remember;
  final String? error;
  final int cipherId;
  final int hashId;
  final String containerFormat;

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
  final bool reconnectTargetMissing;
  final bool isAuthenticating;

  /// Bumped when the controller determines biometric auth should
  /// auto-fire. Mirrors [UnlockState.biometricAutoTriggerTick] -- see that
  /// field's doc for why the widget, not the controller, calls
  /// `tryBiometric` in response.
  final int biometricAutoTriggerTick;

  final ({MountedContainer container, ContainerRecord? record, String? oldUri})?
  mountedSuccess;

  bool get isLuks => ContainerFormat.isLuksWire(containerFormat);
  bool get isBitlocker => ContainerFormat.isBitlockerWire(containerFormat);
  bool get isVeraCrypt => !isLuks && !isBitlocker;
  bool get hasAdvancedSettings => isVeraCrypt || isLuks;

  DesktopMountTarget get effectiveMountTarget => DesktopMountTarget(
    mode: mountLocationMode,
    driveLetter: mountDriveLetter,
    folder: mountFolder,
  );

  const UsbUnlockState({
    this.devices = const [],
    this.selected,
    this.loadingDevices = true,
    this.requestingPermission = false,
    this.loading = false,
    this.readOnly = false,
    this.documentProvider = false,
    this.mountLocationMode = DesktopMountMode.inherit,
    this.mountDriveLetter,
    this.mountFolder,
    this.useBackupHeader = false,
    this.remember = false,
    this.error,
    this.cipherId = 255,
    this.hashId = 255,
    this.containerFormat = 'veracrypt',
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
    this.reconnectTargetMissing = false,
    this.isAuthenticating = false,
    this.biometricAutoTriggerTick = 0,
    this.mountedSuccess,
  });

  UsbUnlockState _copy({
    List<UsbDeviceInfo>? devices,
    UsbDeviceInfo? selected,
    bool clearSelected = false,
    bool? loadingDevices,
    bool? requestingPermission,
    bool? loading,
    bool? readOnly,
    bool? documentProvider,
    DesktopMountMode? mountLocationMode,
    Object? mountDriveLetter = _kUsbUnlockKeep,
    Object? mountFolder = _kUsbUnlockKeep,
    bool? useBackupHeader,
    bool? remember,
    String? error,
    bool clearError = false,
    int? cipherId,
    int? hashId,
    String? containerFormat,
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
    bool? reconnectTargetMissing,
    bool? isAuthenticating,
    int? biometricAutoTriggerTick,
    ({MountedContainer container, ContainerRecord? record, String? oldUri})?
    mountedSuccess,
  }) => UsbUnlockState(
    devices: devices ?? this.devices,
    selected: clearSelected ? null : (selected ?? this.selected),
    loadingDevices: loadingDevices ?? this.loadingDevices,
    requestingPermission: requestingPermission ?? this.requestingPermission,
    loading: loading ?? this.loading,
    readOnly: readOnly ?? this.readOnly,
    documentProvider: documentProvider ?? this.documentProvider,
    mountLocationMode: mountLocationMode ?? this.mountLocationMode,
    mountDriveLetter: mountDriveLetter == _kUsbUnlockKeep
        ? this.mountDriveLetter
        : DesktopMountPreferences.normalizeDriveLetter(
            mountDriveLetter as String?,
          ),
    mountFolder: mountFolder == _kUsbUnlockKeep
        ? this.mountFolder
        : DesktopMountPreferences.normalizeFolder(mountFolder as String?),
    useBackupHeader: useBackupHeader ?? this.useBackupHeader,
    remember: remember ?? this.remember,
    error: clearError ? null : (error ?? this.error),
    cipherId: cipherId ?? this.cipherId,
    hashId: hashId ?? this.hashId,
    containerFormat: containerFormat ?? this.containerFormat,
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
    reconnectTargetMissing:
        reconnectTargetMissing ?? this.reconnectTargetMissing,
    isAuthenticating: isAuthenticating ?? this.isAuthenticating,
    biometricAutoTriggerTick:
        biometricAutoTriggerTick ?? this.biometricAutoTriggerTick,
    mountedSuccess: mountedSuccess ?? this.mountedSuccess,
  );
}

@riverpod
class UsbUnlockController extends _$UsbUnlockController {
  late final void Function(int) _onUnlockStarted;
  late final void Function(UnlockProgress) _onUnlockProgress;
  int? _trackedActiveVolId;

  /// Set by [_unlockAttempt] when it ended because the credentials were
  /// refused, which is the only outcome [unlock] retries.
  bool _authFailedLastAttempt = false;

  @override
  UsbUnlockState build(UsbUnlockParams params) {
    final record = params.existingRecord;
    final initial = UsbUnlockState(
      cipherId: record?.cipherId ?? 255,
      hashId: record?.hashId ?? 255,
      containerFormat: record?.containerFormat ?? 'veracrypt',
      remember: record != null,
      documentProvider: record?.documentProvider ?? params.documentProvider,
      mountLocationMode: record?.mountLocationMode ?? params.mountTarget.mode,
      mountDriveLetter: record?.mountDriveLetter ?? params.mountTarget.driveLetter,
      mountFolder: record?.mountFolder ?? params.mountTarget.folder,
      loadingDevices: true,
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

    Future.microtask(() async {
      await loadDevices();
      await _initAuth(params);
    });

    return initial;
  }

  Future<void> loadDevices() async {
    state = state._copy(loadingDevices: true, clearError: true);
    try {
      final devices = await ref
          .read(vaultLifecycleApiProvider)
          .listUsbDevices();
      if (!ref.mounted) return;

      UsbDeviceInfo? matchedSelected;
      bool targetMissing = false;

      final expected = _expectedDeviceName;
      if (expected != null) {
        final matches = devices.where((d) => d.deviceName == expected);
        matchedSelected = matches.isEmpty ? null : matches.first;
        targetMissing = matches.isEmpty;
      } else if (devices.length == 1) {
        final d = devices.first;
        final isMounted = params.mountedUris.contains('usb:${d.deviceName}');
        matchedSelected = isMounted ? null : d;
      }

        final isDisconnected = matchedSelected == null;
      state = state._copy(
        devices: devices,
        selected: matchedSelected,
        clearSelected: isDisconnected,
        reconnectTargetMissing: targetMissing,
        loadingDevices: false,
        keyfiles: isDisconnected && params.existingRecord == null ? const [] : state.keyfiles,
        hiddenKeyfiles: isDisconnected && params.existingRecord == null ? const [] : state.hiddenKeyfiles,
        cipherId: isDisconnected && params.existingRecord == null ? 255 : state.cipherId,
        hashId: isDisconnected && params.existingRecord == null ? 255 : state.hashId,
        hiddenCipherId: isDisconnected && params.existingRecord == null ? 255 : state.hiddenCipherId,
        hiddenHashId: isDisconnected && params.existingRecord == null ? 255 : state.hiddenHashId,
        protectHiddenVolume: isDisconnected && params.existingRecord == null ? false : state.protectHiddenVolume,
      );
    } catch (e) {
      if (ref.mounted) {
        state = state._copy(loadingDevices: false, error: '$e');
      }
    }
  }

  String? get _expectedDeviceName {
    final uri = params.existingRecord?.uri;
    if (uri == null || !uri.startsWith('usb:')) return null;
    return uri.substring(4);
  }

  Future<void> _initAuth(UsbUnlockParams params) async {
    final record = params.existingRecord;
    if (record == null) {
      state = state._copy(loadingAuth: false);
      return;
    }

    try {
      final keyfiles =
          (record.unlockMethod == ContainerUnlockMethod.rememberPassword &&
              record.keyfiles.isNotEmpty)
          ? record.keyfiles
                .map((k) => (uri: k['uri']!, displayName: k['name']!))
                .toList()
          : <KeyfileRef>[];

      String? patternHash;
      String? pinHash;
      if (record.unlockMethod == ContainerUnlockMethod.pattern) {
        patternHash = await ref
            .read(containerRepositoryProvider)
            .getPatternHash(record.uri);
      }
      if (record.unlockMethod == ContainerUnlockMethod.pin) {
        pinHash = await ref
            .read(containerRepositoryProvider)
            .getPinHash(record.uri);
      }

      if (!ref.mounted) return;
      state = state._copy(
        unlockMethod: record.unlockMethod,
        readOnly: record.alwaysOpenReadOnly,
        documentProvider: record.documentProvider,
        mountLocationMode: record.mountLocationMode,
        mountDriveLetter: record.mountDriveLetter,
        mountFolder: record.mountFolder,
        keyfiles: keyfiles,
        storedPatternHash: patternHash,
        storedPinHash: pinHash,
        loadingAuth: false,
      );

      if (record.unlockMethod == ContainerUnlockMethod.biometrics &&
          state.selected != null &&
          !state.reconnectTargetMissing) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        if (ref.mounted) {
          state = state._copy(
            biometricAutoTriggerTick: state.biometricAutoTriggerTick + 1,
          );
        }
      }
    } catch (e) {
      VeLog.e('UsbUnlockController', '_initAuth failed', e);
      if (ref.mounted) state = state._copy(loadingAuth: false);
    }
  }

void selectDevice(UsbDeviceInfo device) {
    if (state.selected?.deviceName == device.deviceName) return;
    state = state._copy(
      selected: device,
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

  void setUseBackupHeader(bool val) => state = state._copy(useBackupHeader: val);

  void setReadOnly(bool val) => state = state._copy(readOnly: val);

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

  void setRemember(bool val) => state = state._copy(remember: val);

  void setProtectHiddenVolume(bool val) =>
      state = state._copy(protectHiddenVolume: val);

  void setCipherId(int id) => state = state._copy(cipherId: id);

  void setHashId(int id) => state = state._copy(hashId: id);

  void setHiddenCipherId(int id) => state = state._copy(hiddenCipherId: id);

  void setHiddenHashId(int id) => state = state._copy(hiddenHashId: id);

  void setShowPasswordFallback(bool show) =>
      state = state._copy(showPasswordFallback: show);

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

  Future<T?> _unlockSwallowingStaleAuthFail<T>(
    Future<T> Function() attempt,
  ) async {
    try {
      return await attempt();
    } on PlatformException catch (e) {
      if (e.code == 'AUTH_FAIL') return null;
      rethrow;
    }
  }

  /// Whether biometric unlock may still be used for this drive's record:
  /// false after the device's biometrics changed (the record has then just been
  /// put back on a manual password) or when that could not be determined.
  /// Either way the password UI is shown and the saved credentials are not
  /// touched.
  Future<bool> _biometricsAllowed(String uri, AppLocalizations l10n) async {
    BiometricGuardResult check;
    try {
      check = await ref.read(biometricEnrollmentGuardProvider).checkVault(uri);
    } catch (e) {
      VeLog.e('UsbUnlockController', 'Biometric enrollment check failed', e);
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
    if (params.existingRecord == null) return;
    if (state.selected == null) {
      state = state._copy(error: l10n.selectUsbDriveFirst);
      return;
    }
    if (state.isAuthenticating) return;
    try {
      state = state._copy(isAuthenticating: true);
      if (!await _biometricsAllowed(params.existingRecord!.uri, l10n)) return;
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
            l10n.authenticateToUnlockPrompt(l10n.biometricSubjectUsbDrive),
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      // Checked again after the prompt: saved credentials are only released
      // while the biometrics are still the ones this drive was set up with.
      if (ok &&
          ref.mounted &&
          await _biometricsAllowed(params.existingRecord!.uri, l10n)) {
        await _cachedKeyThenSavedCredentials(l10n: l10n);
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
    } catch (e) {
      VeLog.e('UsbUnlockController', 'Biometric authentication failed unexpectedly', e);
    } finally {
      if (ref.mounted) state = state._copy(isAuthenticating: false);
    }
  }

  Future<void> onPatternComplete(
    List<int> pattern,
    AppLocalizations l10n,
  ) async {
    if (params.existingRecord == null) return;
    final uri = params.existingRecord!.uri;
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
      await _cachedKeyThenSavedCredentials(l10n: l10n);
    } else {
      final newLockout = await PatternUnlockThrottle.recordFailure(uri);
      state = newLockout != null
          ? state._copy(
              patternError: true,
              error: l10n.patternLockedForSeconds(newLockout.inSeconds),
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
    if (params.existingRecord == null) return;
    final uri = params.existingRecord!.uri;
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
      await _cachedKeyThenSavedCredentials(l10n: l10n);
    } else {
      final newLockout = await PinUnlockThrottle.recordFailure(uri);
      state = newLockout != null
          ? state._copy(
              pinError: true,
              error: l10n.pinLockedForSeconds(newLockout.inSeconds),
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

  /// Shared by [onPatternComplete]/[onPinComplete]'s auth-success branch --
  /// same three-step cached-key/saved-credentials/error sequence as
  /// [tryBiometric], and identical in shape to
  /// [UnlockController._cachedKeyThenSavedCredentials]. USB uses one
  /// shared "no saved credentials" message for every auth method (unlike
  /// local's three distinct strings), matching the original
  /// `UnlockBiometricSource` asymmetry.
  Future<void> _cachedKeyThenSavedCredentials({
    required AppLocalizations l10n,
  }) async {
    final record = params.existingRecord!;
    final deviceName = _expectedDeviceName;

    final appSettings = await ref
        .read(appSettingsServiceProvider)
        .loadSettings();
    final shouldCacheGoingForward =
        record.cacheDerivedKey || appSettings.defaultDerivedKeyCacheEnabled;
    final shouldPreloadCachedKey = record.cacheDerivedKey;

    final cachedKey = shouldPreloadCachedKey && deviceName != null
        ? await ref.read(vaultCryptoApiProvider).loadDerivedKey(deviceName)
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
    final pw = await repo.getPassword(record.uri);
    // The PIM is part of the saved credential set: without it a PIM-protected
    // volume derives the wrong header key (a cached derived key skips the
    // derivation, which is why only that path used to work).
    final savedPim = await repo.getPim(record.uri);
    final savedKeyfilePaths = record.keyfiles.map((k) => k['uri']!).toList();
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
        error: l10n.usbNoSavedCredentialsMessage,
        showPasswordFallback: true,
      );
    }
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
    AppLocalizations? l10n,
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

  Future<void> _unlockAttempt({
    String? passwordText,
    String? pimText,
    String? hiddenPasswordText,
    String? hiddenPimText,
    String? passwordOverride,
    Uint8List? preservedKey,
    bool? shouldCacheDerivedKeyOverride,
    List<String>? keyfilePathsOverride,
    AppLocalizations? l10n,
    bool passwordPrefilled = false,
  }) async {
    final device = state.selected;
    if (device == null) return;

    final newUri = 'usb:${device.deviceName}';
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
      // Android asks the system for USB permission. Desktop has no such dialog: the disk either opens or the unlock
      // reports why not (root / the disk group / an elevated process), which says more than "permission required".
      if (!device.hasPermission && PlatformFeatures.usbHost) {
        state = state._copy(requestingPermission: true);
        final granted = await lifecycle.requestUsbPermission(device.deviceName);
        state = state._copy(requestingPermission: false);
        if (!granted) {
          state = state._copy(loading: false, error: l10n?.usbPermissionRequiredError ?? 'USB permission required');
          return;
        }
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
      final displayName = params.existingRecord?.label ?? device.productName;

      final isReconnect = params.existingRecord != null;
      final appSettings = await ref
          .read(appSettingsServiceProvider)
          .loadSettings();
      final shouldCacheDerivedKey =
          shouldCacheDerivedKeyOverride ??
          ((isReconnect || state.remember) &&
              ((params.existingRecord?.cacheDerivedKey ?? false) ||
                  appSettings.defaultDerivedKeyCacheEnabled));
      final shouldPreloadCachedKey =
          preservedKey == null &&
          state.unlockMethod == ContainerUnlockMethod.rememberPassword &&
          passwordPrefilled &&
          (params.existingRecord?.cacheDerivedKey ?? false);
      final resolvedPreservedKey =
          preservedKey ??
          (shouldPreloadCachedKey
              ? await crypto.loadDerivedKey(device.deviceName)
              : null);

      var result = resolvedPreservedKey == null
          ? await lifecycle.unlockUsbContainer(
              device.deviceName,
              effectivePassword,
              pim,
              displayName: displayName,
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
              () => lifecycle.unlockUsbContainer(
                device.deviceName,
                effectivePassword,
                pim,
                displayName: displayName,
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
        await crypto.clearDerivedKey(device.deviceName);
        var retryPim = pim;
        var retryKeyfiles = effectiveKeyfiles;
        final existing = params.existingRecord;
        if (effectivePassword.isEmpty && existing != null) {
          // A cached-key unlock (pattern / PIN / biometrics) carries no
          // credentials of its own, so replay everything that was saved with
          // the password -- PIM and keyfiles included.
          final repo = ref.read(containerRepositoryProvider);
          effectivePassword = await repo.getPassword(existing.uri) ?? '';
          if (retryPim == 0) {
            retryPim = clampPim(int.tryParse(await repo.getPim(existing.uri) ?? '') ?? 0);
          }
          if (retryKeyfiles.isEmpty) {
            retryKeyfiles = existing.keyfiles.map((k) => k['uri']!).toList();
          }
        }
        if (effectivePassword.isNotEmpty || retryKeyfiles.isNotEmpty) {
          result = await lifecycle.unlockUsbContainer(
            device.deviceName,
            effectivePassword,
            retryPim,
            displayName: displayName,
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
          state = state._copy(loading: false, error: l10n?.incorrectCredentialsError ?? 'Incorrect credentials');
        }
        return;
      }

      await ref.read(appSecureStorageProvider).write(
        key: 'temp_pw_$newUri',
        value: effectivePassword,
      );
      await ref
          .read(containerRepositoryProvider)
          .setTempPim(newUri, credentialsPim);
      await ref
          .read(containerRepositoryProvider)
          .setTempKeyfiles(
            newUri,
            resolvedPreservedKey == null
                ? typedKeyfiles
                : const <Map<String, String>>[],
          );
      final tempContainer = MountedContainer(
        uri: newUri,
        displayName: displayName,
        volId: result.volId,
        rootFiles: result.files,
        mountedAt: DateTime.now(),
        totalSpace: 0,
        freeSpace: 0,
        readOnly: state.readOnly,
        containerFormat: result.containerFormat,
      );

      final space = await ref
          .read(vaultFileIoApiProvider)
          .getSpaceInfo(tempContainer);
      final total = (space != null && space.isNotEmpty) ? space[0] : 0;
      final free = (space != null && space.length > 1) ? space[1] : 0;
      final finalContainer = tempContainer.copyWith(
        totalSpace: total,
        freeSpace: free,
      );

      ContainerRecord? savedRecord = params.existingRecord;
      if (params.existingRecord == null && state.remember) {
        savedRecord = ContainerRecord(
          uri: newUri,
          label: displayName,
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
          mountedSuccess: (
            container: finalContainer,
            record: savedRecord,
            oldUri: params.existingRecord?.uri != newUri
                ? params.existingRecord?.uri
                : null,
          ),
        );
      }
    } on PlatformException catch (e) {
      if (e.code == 'AUTH_FAIL') _authFailedLastAttempt = true;
      if (ref.mounted && e.code != 'CANCELLED') {
        state = state._copy(loading: false, error: e.message ?? '$e');
      }
    } catch (e) {
      if (ref.mounted) {
        state = state._copy(loading: false, error: '$e');
      }
    }
  }
}
