import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:vaultexplorer/core/api/channel_methods.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_mount_preferences.dart';
import 'package:vaultexplorer/core/locking/pre_lock_flush.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/models/light_mode_status.dart';
import 'package:vaultexplorer/core/models/usb_device_info.dart';
import 'package:vaultexplorer/core/locking/transfer_lock_barrier.dart';
import 'package:vaultexplorer/core/locking/active_recording_registry.dart';
import 'package:vaultexplorer/core/locking/sync_lock_barrier.dart';

import 'dropped_vault_selection.dart';
import 'vault_engine_events.dart';
import 'vault_engine_types.dart';

/// Details returned when a desktop unlock collides with a vault held open by `vaultexplorer-cli`.
class CliVaultConflict {
  const CliVaultConflict({
    required this.name,
    required this.path,
    required this.readOnly,
    required this.busy,
    this.mounts = const [],
    this.needsForce = false,
  });

  final String name;
  final String path;
  final bool readOnly;
  final bool busy;
  final List<String> mounts;

  /// True after a polite lock attempt returned `BUSY` because files are open on a CLI mount.
  final bool needsForce;

  CliVaultConflict withNeedsForce(bool value) => CliVaultConflict(
        name: name,
        path: path,
        readOnly: readOnly,
        busy: busy,
        mounts: mounts,
        needsForce: value,
      );

  static CliVaultConflict? fromDetails(Object? raw) {
    if (raw is! Map) return null;
    final name = raw['name'];
    final path = raw['path'];
    if (name is! String || path is! String) return null;
    final mounts = <String>[];
    final rawMounts = raw['mounts'];
    if (rawMounts is List) {
      for (final m in rawMounts) {
        if (m is Map && m['mountPoint'] is String) {
          mounts.add(m['mountPoint'] as String);
        }
      }
    }
    return CliVaultConflict(
      name: name,
      path: path,
      readOnly: raw['readOnly'] == true,
      busy: raw['busy'] == true,
      mounts: mounts,
    );
  }
}

/// Live desktop OS mount state for a vault (or capability probe when locked).
class OsMountStatus {
  const OsMountStatus({
    required this.supported,
    this.unsupportedReason,
    this.mountPoint,
    this.lastError,
  });

  final bool supported;
  final String? unsupportedReason;
  final String? mountPoint;
  final String? lastError;

  bool get isMounted => mountPoint != null && mountPoint!.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OsMountStatus &&
          other.supported == supported &&
          other.unsupportedReason == unsupportedReason &&
          other.mountPoint == mountPoint &&
          other.lastError == lastError;

  @override
  int get hashCode =>
      Object.hash(supported, unsupportedReason, mountPoint, lastError);
}

class VaultLifecycleApi {
  final MethodChannel _channel;
  final VaultEngineEvents _events;
  final ActiveRecordingRegistry? _activeRecordings;
  final SyncLockBarrier? _syncLockBarrier;
  final TransferLockBarrier? _transferLockBarrier;

  const VaultLifecycleApi(
    this._channel,
    this._events, [
    this._activeRecordings,
    this._syncLockBarrier,
    this._transferLockBarrier,
  ]);

  /// Returns the operation's success flag together with the SAF `content://`
  /// uri of the file the user picked in the native "Save As" dialog, so
  /// callers can offer to remember/pin the newly created container without
  /// making the user go find it again via a separate unlock+browse step.
  /// `uri` is only ever non-null when `success` is true.
  ///
  /// [userEntropy]: bytes collected from the user's touch movement by the
  /// wizard's "Add randomness" step (see `EntropyPool`). Native mixes them into
  /// the salts and master keys it generates (always on top of the OS random
  /// generator, never instead of it). Null or empty means "OS generator only".
  Future<({bool success, String? uri})> createContainer({
    required String displayName,
    required int sizeBytes,
    required String password,
    required int pim,
    required String fileSystem,
    int containerFormat = 0,
    required int cipherId,
    required int hashId,
    required List<String> keyfilePaths,
    bool quickFormat = false,
    bool createHiddenVolume = false,
    String? hiddenPassword,
    String? hiddenFileSystem,
    int? hiddenSizeBytes,
    List<String>? hiddenKeyfilePaths,
    int? hiddenPim,
    int? hiddenCipherId,
    int? hiddenHashId,
    Uint8List? userEntropy,
  }) async {
    try {
      final result = await _channel
          .invokeMapMethod<String, Object?>(ChannelMethods.createContainer, {
            'displayName': displayName,
            'sizeBytes': sizeBytes,
            'password': password,
            'pim': pim,
            'fileSystem': fileSystem,
            'containerFormat': containerFormat,
            'cipherId': cipherId,
            'hashId': hashId,
            'keyfilePaths': keyfilePaths,
            'quickFormat': quickFormat,
            'createHiddenVolume': createHiddenVolume,
            'hiddenPassword': hiddenPassword,
            'hiddenFileSystem': hiddenFileSystem,
            'hiddenSizeBytes': hiddenSizeBytes,
            'hiddenKeyfilePaths': hiddenKeyfilePaths ?? [],
            'hiddenPim': hiddenPim,
            'hiddenCipherId': hiddenCipherId,
            'hiddenHashId': hiddenHashId,
            'userEntropy': userEntropy,
          });
      final success = result?['success'] as bool? ?? false;
      return (
        success: success,
        uri: success ? (result?['uri'] as String?) : null,
      );
    } on PlatformException catch (e) {
      // Most native failures here are swallowed below (the caller only
      // needs a bool). INSUFFICIENT_SPACE is the one exception: it carries
      // neededBytes/availableBytes in `details` that only the UI can turn
      // into a useful message, so let it propagate instead of flattening
      // it to `false`.
      if (e.code == 'INSUFFICIENT_SPACE') rethrow;
      logSwallowed('createContainer', e);
      return (success: false, uri: null);
    } catch (e) {
      logSwallowed('createContainer', e);
      return (success: false, uri: null);
    }
  }

  /// Queries `DeviceCapabilityProfiler` (Kotlin, ADR-019) once for the
  /// device's LOW/MEDIUM/HIGH tier plus the raw signals it was computed
  /// from. Native caches its own answer for the process lifetime, so this
  /// is cheap to call more than once, but callers (currently just
  /// `runDeferredStartupWork()`) should still only need to call it once.
  ///
  /// Falls back to `tier: 'MEDIUM'` on any channel failure so a caller
  /// that feeds this straight into `resizeForDevice()`/`resize()` gets the
  /// same defaults those primitives already ship with, rather than a
  /// null/crash path.
  Future<({String tier, int cores, int memoryClassMb, bool isLowRamDevice})>
  getDeviceCapabilityProfile() async {
    try {
      final result = await _channel.invokeMapMethod<String, Object?>(
        ChannelMethods.getDeviceCapabilityProfile,
      );
      return (
        tier: result?['tier'] as String? ?? 'MEDIUM',
        cores: result?['cores'] as int? ?? 4,
        memoryClassMb: result?['memoryClassMb'] as int? ?? 128,
        isLowRamDevice: result?['isLowRamDevice'] as bool? ?? false,
      );
    } catch (e) {
      logSwallowed('getDeviceCapabilityProfile', e);
      return (
        tier: 'MEDIUM',
        cores: 4,
        memoryClassMb: 128,
        isLowRamDevice: false,
      );
    }
  }

  Future<bool> hasAllFilesAccess() async {
    try {
      final bool? result = await _channel.invokeMethod<bool>(
        ChannelMethods.hasAllFilesAccess,
      );
      return result ?? true;
    } catch (e) {
      return true;
    }
  }

  Future<bool> requestOverlayPermission() async {
    try {
      final bool? result = await _channel.invokeMethod<bool>(
        ChannelMethods.requestOverlayPermission,
      );
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Whether the app's battery usage is Unrestricted. Headless automation
  /// that starts the app from nothing needs this on Android 12+ so Android
  /// lets it start its foreground service. Returns true on error so a
  /// failed check never shows a warning that can't be resolved.
  Future<bool> hasUnrestrictedBattery() async {
    try {
      final bool? result = await _channel.invokeMethod<bool>(
        ChannelMethods.hasUnrestrictedBattery,
      );
      return result ?? true;
    } catch (e) {
      return true;
    }
  }

  /// Opens the app's system settings page (Battery > Unrestricted). Callers
  /// should re-check [hasUnrestrictedBattery] on resume.
  Future<bool> openBatterySettings() async {
    try {
      final bool? result = await _channel.invokeMethod<bool>(
        ChannelMethods.openBatterySettings,
      );
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Requests broad storage access, appropriate to the running Android
  /// version:
  /// - API 30+ (R): opens system Settings for the user to grant All Files
  ///   Access manually -- there's no synchronous callback for this, so the
  ///   returned bool only reflects whether the Settings screen was opened.
  ///   Callers should re-check [hasAllFilesAccess] on resume.
  /// - API 26-29 (O-Q): fires the standard runtime permission dialog and
  ///   waits for the user's answer, returning the actual grant result --
  ///   unless [openSettings] is true, in which case this opens Settings
  ///   instead (needed to *revoke* an already-granted permission, since
  ///   apps can't drop their own runtime grants programmatically).
  /// - Below API 26: no-op, returns true (nothing to request).
  Future<bool> requestAllFilesAccess({bool openSettings = false}) async {
    final sdkInt = await getAndroidSdkInt();
    if (sdkInt >= 30 || openSettings) {
      try {
        final bool? result = await _channel.invokeMethod<bool>(
          ChannelMethods.requestAllFilesAccess,
          {'openSettings': openSettings},
        );
        return result ?? false;
      } catch (e) {
        return false;
      }
    }
    if (sdkInt >= 26) {
      final resultFuture = _events.awaitStoragePermissionResult();
      try {
        await _channel.invokeMethod<bool>(ChannelMethods.requestAllFilesAccess);
      } catch (e) {
        return false;
      }
      try {
        return await resultFuture.timeout(const Duration(seconds: 60));
      } on TimeoutException {
        // The user backgrounded the app / dismissed the dialog without it
        // resolving -- don't hang forever.
        return false;
      }
    }
    return true;
  }

  /// Requests `POST_NOTIFICATIONS`, needed on API 33+ before the "keep
  /// vaults running in background" foreground service's ongoing
  /// notification can actually be shown -- see
  /// SystemPermissionHandlers.handleRequestNotificationPermission for why
  /// this is always safe to call, even when already granted or on a
  /// version where the permission doesn't apply. Below API 33 this is a
  /// no-op that returns true without touching the channel.
  Future<bool> requestNotificationPermission() async {
    final sdkInt = await getAndroidSdkInt();
    if (sdkInt < 33) return true;
    final resultFuture = _events.awaitNotificationPermissionResult();
    try {
      await _channel.invokeMethod<bool>(
        ChannelMethods.requestNotificationPermission,
      );
    } catch (e) {
      return false;
    }
    try {
      return await resultFuture.timeout(const Duration(seconds: 60));
    } on TimeoutException {
      // The user backgrounded the app / dismissed the dialog without it
      // resolving -- don't hang forever.
      return false;
    }
  }

  /// Live state of every device-level permission the Automation screen
  /// lists, in one call. Unknown/failed lookups fall back to "granted" so a
  /// broken check never shows a warning the person can't resolve (same
  /// policy as [hasUnrestrictedBattery]).
  Future<AutomationPermissionStatus> getAutomationPermissionStatus() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        ChannelMethods.getAutomationPermissionStatus,
      );
      bool read(String key) => result?[key] as bool? ?? true;
      return AutomationPermissionStatus(
        camera: read('camera'),
        microphone: read('microphone'),
        notifications: read('notifications'),
        overlay: read('overlay'),
        allFiles: read('allFiles'),
        battery: read('battery'),
      );
    } catch (e) {
      logSwallowed('getAutomationPermissionStatus', e);
      return const AutomationPermissionStatus();
    }
  }

  /// Shows the system prompt for exactly one runtime permission. Only
  /// [AutomationRuntimePermission.camera] and
  /// [AutomationRuntimePermission.microphone] go through here; notifications
  /// already have [requestNotificationPermission]. Returns the grant result;
  /// a denied result with no dialog shown (Android stops prompting after two
  /// denials) is indistinguishable from the person tapping "Deny", so
  /// callers fall back to [openAppSettings] on the next attempt.
  Future<bool> requestAutomationPermission(
    AutomationRuntimePermission permission,
  ) async {
    final resultFuture = _events.awaitAutomationPermissionResult();
    try {
      await _channel.invokeMethod<bool>(
        ChannelMethods.requestAutomationPermission,
        {'kind': permission.name},
      );
    } catch (e) {
      return false;
    }
    try {
      return await resultFuture.timeout(const Duration(seconds: 60));
    } on TimeoutException {
      return false;
    }
  }

  /// Opens the app's system "App info" page. Callers should re-check
  /// [getAutomationPermissionStatus] on resume.
  Future<bool> openAppSettings() async {
    try {
      final bool? result = await _channel.invokeMethod<bool>(
        ChannelMethods.openAppSettings,
      );
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // ── Android Share Sheet integration ─────────────────────────────────────
  // See ShareIntentHandlers.kt/IncomingShareBridge.kt and
  // lib/features/share_import/ for the Flutter-side flow these back. The
  // toggle itself lives here, alongside hasAllFilesAccess/
  // requestNotificationPermission -- an OS-level permission/component
  // setting, not file I/O. The rest of the share-import flow
  // (checkPendingShareRequest/cancelPendingShareRequest/prepareShareImport)
  // is in [VaultFileIoApi] instead, right next to [pickFilesForImport]
  // which it parallels.

  /// Whether the app currently appears in other apps' share sheets (the
  /// `ShareTargetAlias` component's live PackageManager-enabled state --
  /// there's no separate persisted copy of this, see
  /// `ShareIntentHandlers.handleSetShareTargetEnabled`'s doc comment for
  /// why). Defaults to `false` on any failure, matching the manifest's
  /// disabled-by-default alias.
  Future<bool> isShareTargetEnabled() async {
    try {
      final result = await _channel.invokeMethod<bool>(
        ChannelMethods.isShareTargetEnabled,
      );
      return result ?? false;
    } catch (e) {
      logSwallowed('isShareTargetEnabled', e);
      return false;
    }
  }

  /// Flips the opt-in Share Sheet toggle in Settings. Throws on failure so
  /// the settings screen can tell the person the toggle didn't actually
  /// take, rather than silently showing a switch position that doesn't
  /// match reality.
  Future<void> setShareTargetEnabled(bool enabled) async {
    await _channel.invokeMethod<void>(ChannelMethods.setShareTargetEnabled, {
      'enabled': enabled,
    });
  }

  /// Whether Android offers VaultExplorer as an app to open when a USB
  /// mass-storage device is connected. USB host access from inside the app
  /// remains available when this attach handler is disabled.
  Future<bool> isUsbAttachPromptEnabled() async {
    try {
      final result = await _channel.invokeMethod<bool>(
        ChannelMethods.isUsbAttachPromptEnabled,
      );
      return result ?? true;
    } catch (e) {
      logSwallowed('isUsbAttachPromptEnabled', e);
      return true;
    }
  }

  Future<void> setUsbAttachPromptEnabled(bool enabled) async {
    await _channel.invokeMethod<void>(
      ChannelMethods.setUsbAttachPromptEnabled,
      {'enabled': enabled},
    );
  }

  /// Android-only compatibility mode for devices whose AppFuse implementation
  /// drops 128 KB read replies with `ENOBUFS`. When enabled, external reads
  /// through the documents and share providers decrypt into an unlinked
  /// app-private file instead of streaming through AppFuse. Default: off.
  Future<bool> isExternalReadCompatEnabled() async {
    try {
      final result = await _channel.invokeMethod<bool>(
        ChannelMethods.isExternalReadCompatEnabled,
      );
      return result ?? false;
    } catch (e) {
      logSwallowed('isExternalReadCompatEnabled', e);
      return false;
    }
  }

  Future<void> setExternalReadCompatEnabled(bool enabled) async {
    await _channel.invokeMethod<void>(
      ChannelMethods.setExternalReadCompatEnabled,
      {'enabled': enabled},
    );
  }

  /// Current usage of compatibility mode's unlinked decrypted copy cache, or
  /// null if unavailable.
  Future<({int usedBytes, int budgetBytes, int count})?>
  getExternalReadCopyCacheInfo() async {
    try {
      final raw = await _channel.invokeMapMethod<String, Object?>(
        ChannelMethods.getExternalReadCopyCacheInfo,
      );
      if (raw == null) return null;
      return (
        usedBytes: (raw['usedBytes'] as num?)?.toInt() ?? 0,
        budgetBytes: (raw['budgetBytes'] as num?)?.toInt() ?? 0,
        count: (raw['count'] as num?)?.toInt() ?? 0,
      );
    } catch (e) {
      logSwallowed('getExternalReadCopyCacheInfo', e);
      return null;
    }
  }

  /// Truncates and closes all cached compatibility-mode copies immediately.
  /// Returns bytes freed, or null if clearing failed.
  Future<int?> clearExternalReadCopyCache() async {
    try {
      return await _channel.invokeMethod<int>(
            ChannelMethods.clearExternalReadCopyCache,
          ) ??
          0;
    } catch (e) {
      logSwallowed('clearExternalReadCopyCache', e);
      return null;
    }
  }

  /// Android API level (`Build.VERSION.SDK_INT`) of the running device.
  ///
  /// Used to hide settings that don't apply on older Android versions
  /// (e.g. Material You needs API 31+, the "fast storage access" /
  /// All Files Access toggle needs API 30+). Falls back to a high number
  /// on any channel failure so callers default to *showing* the option
  /// rather than hiding something that might actually be relevant.
  Future<int> getAndroidSdkInt() async {
    try {
      final int? result = await _channel.invokeMethod<int>(
        ChannelMethods.getAndroidSdkInt,
      );
      return result ?? 34;
    } catch (e) {
      logSwallowed('getAndroidSdkInt', e);
      return 34;
    }
  }

  Future<int?> getUsbDeviceCapacity(String deviceName) async {
    try {
      final result = await _channel.invokeMethod<int>(
        ChannelMethods.getUsbDeviceCapacity,
        {'deviceName': deviceName},
      );
      return result;
    } on PlatformException catch (e) {
      logSwallowed('getUsbDeviceCapacity', e);
      return null;
    }
  }

  Future<bool> createUsbContainer({
    required String deviceName,
    required int sizeBytes,
    required String password,
    required int pim,
    required String fileSystem,
    int containerFormat = 0,
    required int cipherId,
    required int hashId,
    required List<String> keyfilePaths,
    String partitionScheme = 'mbr',
    bool quickFormat = false,
    bool createHiddenVolume = false,
    String? hiddenPassword,
    String? hiddenFileSystem,
    int? hiddenSizeBytes,
    List<String>? hiddenKeyfilePaths,
    int? hiddenPim,
    int? hiddenCipherId,
    int? hiddenHashId,
    Uint8List? userEntropy,
  }) async {
    try {
      final success = await _channel
          .invokeMethod<bool>(ChannelMethods.createUsbContainer, {
            'deviceName': deviceName,
            'sizeBytes': sizeBytes,
            'password': password,
            'pim': pim,
            'fileSystem': fileSystem,
            'containerFormat': containerFormat,
            'cipherId': cipherId,
            'hashId': hashId,
            'keyfilePaths': keyfilePaths,
            'partitionScheme': partitionScheme,
            'quickFormat': quickFormat,
            'createHiddenVolume': createHiddenVolume,
            'hiddenPassword': hiddenPassword,
            'hiddenFileSystem': hiddenFileSystem,
            'hiddenSizeBytes': hiddenSizeBytes,
            'hiddenKeyfilePaths': hiddenKeyfilePaths ?? [],
            'hiddenPim': hiddenPim,
            'hiddenCipherId': hiddenCipherId,
            'hiddenHashId': hiddenHashId,
            'userEntropy': userEntropy,
          });
      return success ?? false;
    } catch (e) {
      logSwallowed('createUsbContainer', e);
      return false;
    }
  }

  Future<bool> changeContainerPassword({
    required String uri,
    required String oldPassword,
    required String newPassword,
    int oldPim = 0,
    int newPim = 0,
    int cipherId = 255,
    int hashId = 255,
    List<String>? oldKeyfilePaths,
    List<String>? newKeyfilePaths,
    int newHashId = 255,
  }) async {
    try {
      final success = await _channel
          .invokeMethod<bool>(ChannelMethods.changeContainerPassword, {
            'newHashId': newHashId,
            'uri': uri,
            'oldPassword': oldPassword,
            'newPassword': newPassword,
            'oldPim': oldPim,
            'newPim': newPim,
            'cipherId': cipherId,
            'hashId': hashId,
            'oldKeyfilePaths': oldKeyfilePaths ?? [],
            'newKeyfilePaths': newKeyfilePaths ?? [],
          });
      return success ?? false;
    } catch (e) {
      logSwallowed('changeContainerPassword', e);
      return false;
    }
  }

  /// Unlike [changeContainerPassword], failures are NOT swallowed to
  /// `false` -- a wrong [oldPassword] surfaces as a `PlatformException`
  /// with code `AUTH_FAIL` (message pre-formatted for display), matching
  /// the folder-vault change-password methods' error contract (see
  /// [changeCryptomatorVaultPassword]'s doc comment), since LUKS's native
  /// layer distinguishes wrong-password from other failures and that's
  /// worth surfacing rather than a generic message. No PIM/cipherId/
  /// hashId params: LUKS has neither concept.
  Future<bool> changeLuksContainerPassword({
    required String uri,
    required String oldPassword,
    required String newPassword,
    List<String>? oldKeyfilePaths,
    List<String>? newKeyfilePaths,
  }) async {
    final success = await _channel
        .invokeMethod<bool>(ChannelMethods.changeLuksContainerPassword, {
          'uri': uri,
          'oldPassword': oldPassword,
          'newPassword': newPassword,
          'oldKeyfilePaths': oldKeyfilePaths ?? [],
          'newKeyfilePaths': newKeyfilePaths ?? [],
        });
    return success ?? false;
  }

  Future<({String uri, String displayName})?> pickContainer() async {
    final raw = await _channel.invokeMethod<Map<Object?, Object?>>(
      ChannelMethods.pickContainer,
    );
    if (raw == null) return null;
    return (
      uri: raw['uri'] as String,
      displayName: raw['displayName'] as String,
    );
  }

  /// Opens a SAF file picker filtered to `.zip` files, for the decoy
  /// Archive Explorer screen's "Open archive…" action. Returns the real
  /// filesystem path (not a content:// URI) plus a display name, or null
  /// if the user cancelled.
  ///
  /// [path] can still be null even on a non-cancelled pick, if the chosen
  /// document couldn't be resolved to a raw path (see
  /// `VaultPickerHandlers.handlePickArchiveFile`) -- callers should treat
  /// that the same as a failed open.
  Future<({String? path, String displayName})?> pickArchiveFile() async {
    final raw = await _channel.invokeMethod<Map<Object?, Object?>>(
      ChannelMethods.pickArchiveFile,
    );
    if (raw == null) return null;
    return (
      path: raw['path'] as String?,
      displayName: raw['displayName'] as String,
    );
  }

  /// Opens a SAF folder picker (`ACTION_OPEN_DOCUMENT_TREE`) so the user
  /// can choose where an archive gets extracted to, instead of the
  /// default Download/Extracted location. Same raw-path contract as
  /// [pickArchiveFile], plus [treeUri]: the raw `path` is only a
  /// best-effort guess (native returns one even without "All files
  /// access" granted), so callers that *write* into this folder --
  /// [_SplitJoinOps.splitContainer]/[_SplitJoinOps.joinContainer] in
  /// particular -- pass [treeUri] along too, letting the native side fall
  /// back to a SAF write when the raw path isn't actually writable. See
  /// `SplitJoinHandlers.kt`'s `resolveDestFolder` doc comment.
  Future<({String? path, String displayName, String? treeUri})?>
  pickExtractFolder() async {
    final raw = await _channel.invokeMethod<Map<Object?, Object?>>(
      ChannelMethods.pickExtractFolder,
    );
    if (raw == null) return null;
    return (
      path: raw['path'] as String?,
      displayName: raw['displayName'] as String,
      treeUri: raw['treeUri'] as String?,
    );
  }

  Future<List<KeyfileRef>> pickKeyfiles() async {
    final raw = await _channel.invokeMethod<List<Object?>>(
      ChannelMethods.pickKeyfiles,
    );
    if (raw == null) return [];
    return raw
        .cast<Map<Object?, Object?>>()
        .map(
          (m) => (
            uri: m['uri'] as String,
            displayName: m['displayName'] as String,
          ),
        )
        .toList();
  }

  /// Multi-select `ACTION_OPEN_DOCUMENT` picker for the standalone
  /// encrypt/decrypt file tool's batch mode -- same native shape as
  /// [pickKeyfiles] (list of uri/displayName pairs), just a separate
  /// channel method so the two pickers' intents can diverge later (e.g.
  /// filtering decrypt's picker to a specific extension) without one
  /// affecting the other.
  ///
  /// The unlock sheet also uses this as its container picker (so composite
  /// containers can be multi-selected). Set [requestSplitFolderAccess] there:
  /// when exactly one document comes back and it looks like a split part
  /// (`.001`/`.part1`/...) that native can't reach the siblings of -- i.e. it
  /// isn't a raw local file and no folder grant already covers it -- the
  /// native side re-opens the system picker as a folder picker so the user
  /// can grant the parent folder, exactly like [pickContainer] does. Without
  /// that grant a split container can't be mounted, because a single-document
  /// pick never exposes the other parts. The extra prompt is invisible to
  /// Dart (this future still completes once, with the original pick), and is
  /// off by default so the crypto tool, hash verifier and composite builder
  /// never ask for a folder they have no use for.
  ///
  /// [allowMultiple] is true by default. Pass false for a plain single-document
  /// pick (the unlock sheet does: a composite set is then built by adding
  /// carriers one pick at a time, see `addCompositeCarriers`).
  ///
  /// Set [needsWrite] when what is picked will be mounted read-write (composite
  /// carriers). Native then asks the system picker for a write grant and, on
  /// devices whose OEM picker only hands out read access (HyperOS 3), uses the
  /// AOSP picker instead. [requestSplitFolderAccess] implies it. Leave it off
  /// for pure sources (crypto tool, hash verifier).
  Future<List<KeyfileRef>> pickCryptoFiles({
    bool requestSplitFolderAccess = false,
    bool allowMultiple = true,
    bool needsWrite = false,
  }) async {
    final args = <String, Object?>{
      if (requestSplitFolderAccess) 'requestSplitFolderAccess': true,
      if (!allowMultiple) 'allowMultiple': false,
      if (needsWrite) 'needsWrite': true,
    };
    final raw = await _channel.invokeMethod<List<Object?>>(
      ChannelMethods.pickCryptoFiles,
      args.isEmpty ? null : args,
    );
    if (raw == null) return [];
    return raw
        .cast<Map<Object?, Object?>>()
        .map(
          (m) => (
            uri: m['uri'] as String,
            displayName: m['displayName'] as String,
          ),
        )
        .toList();
  }

  /// Desktop drag-and-drop counterpart of [pickCryptoFiles] / [pickCryptomatorVault]: describes the
  /// dropped [paths] (see [DroppedPathInfo]). Paths that no longer exist are left out, and a failure
  /// yields an empty list.
  Future<List<DroppedPathInfo>> probeDroppedPaths(List<String> paths) async {
    try {
      final raw = await _channel.invokeMethod<List<Object?>>(
        ChannelMethods.probeDroppedPaths,
        {'paths': paths},
      );
      if (raw == null) return const [];
      return raw
          .cast<Map<Object?, Object?>>()
          .map(
            (m) => (
              uri: m['uri'] as String,
              displayName: m['displayName'] as String,
              isDirectory: m['isDirectory'] == true,
              format: m['format'] as String?,
            ),
          )
          .toList();
    } catch (e) {
      logSwallowed('probeDroppedPaths', e);
      return const [];
    }
  }

  Future<
    ({String uri, String displayName, bool looksLikeVault, String? format})?
  >
  pickCryptomatorVault() async {
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>(
        ChannelMethods.pickCryptomatorVault,
      );
      if (res == null) return null;
      return (
        uri: res['uri'] as String,
        displayName: res['displayName'] as String,
        looksLikeVault: res['looksLikeVault'] as bool? ?? false,
        format: res['format'] as String?,
      );
    } catch (e) {
      logSwallowed('pickCryptomatorVault', e);
      return null;
    }
  }

  Future<
    ({
      int volId,
      List<String> files,
      int matchedCipherId,
      int matchedHashId,
      String containerFormat,
    })?
  >
  unlockCryptomatorVault(
    String filePath,
    String password, {
    String? displayName,
    bool documentProvider = false,
    DesktopMountTarget? mountTarget,
    List<String> autoMountFolders = const [],
    bool readOnly = false,
  }) async {
    final raw = await _channel.invokeMethod<Map<Object?, Object?>>(
      ChannelMethods.unlockCryptomatorVault,
      {
        'filePath': filePath,
        'password': password,
        'displayName': displayName,
        'documentProvider': documentProvider,
        if (mountTarget != null && !mountTarget.isInherit)
          'mountTarget': mountTarget.toMap(),
        'autoMountFolders': autoMountFolders,
        'readOnly': readOnly,
      },
    );
    if (raw == null) return null;

    final files = (raw['files'] as List<Object?>).cast<String>();

    return (
      volId: raw['volId'] as int,
      files: files,
      matchedCipherId: raw['matchedCipherId'] as int? ?? 255,
      matchedHashId: raw['matchedHashId'] as int? ?? 255,
      containerFormat: raw['containerFormat'] as String? ?? 'cryptomator',
    );
  }

  /// [userEntropy]: see [createContainer].
  Future<bool> createCryptomatorVault(
    String folderUri,
    String password, {
    Uint8List? userEntropy,
  }) async {
    try {
      final success = await _channel.invokeMethod<bool>(
        ChannelMethods.createCryptomatorVault,
        {
          'filePath': folderUri,
          'password': password,
          'userEntropy': userEntropy,
        },
      );
      return success ?? false;
    } catch (e) {
      logSwallowed('createCryptomatorVault', e);
      return false;
    }
  }

  /// Rewraps a Cryptomator vault's masterkey under [newPassword]. Unlike
  /// [createCryptomatorVault], failures are deliberately NOT swallowed to
  /// `false` -- a wrong [oldPassword] surfaces as a `PlatformException`
  /// with code `AUTH_FAIL` (message pre-formatted for display), matching
  /// [unlockCryptomatorVault]'s error contract, so callers can show the
  /// specific reason rather than a generic failure message.
  Future<bool> changeCryptomatorVaultPassword(
    String folderUri,
    String oldPassword,
    String newPassword,
  ) async {
    final success = await _channel.invokeMethod<bool>(
      ChannelMethods.changeCryptomatorVaultPassword,
      {
        'filePath': folderUri,
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      },
    );
    return success ?? false;
  }

  /// Upgrades a Cryptomator format 7 vault to format 8 (what Cryptomator itself does when it offers to
  /// "migrate"). ONE WAY: Cryptomator older than 1.6 cannot open the result. The old key file is kept as
  /// `masterkey.cryptomator.<id>.bkup`. The vault must be locked. Like [changeCryptomatorVaultPassword],
  /// failures are not swallowed: a wrong [password] surfaces as a `PlatformException` with code `AUTH_FAIL`,
  /// `VAULT_UNLOCKED` if the vault is unlocked in this app (the native side refuses, whatever the UI showed),
  /// anything else (not a format 7 vault, already migrated, ...) as `INVALID_VAULT` with a display message.
  Future<bool> migrateCryptomatorVault(String folderUri, String password) async {
    final success = await _channel.invokeMethod<bool>(
      ChannelMethods.migrateCryptomatorVault,
      {'filePath': folderUri, 'password': password},
    );
    return success ?? false;
  }

  /// Password-free look at a Cryptomator vault folder's format, usable whether the vault is locked or not.
  /// Never throws: anything that goes wrong is [CryptomatorVaultFormat.unknown], which offers no upgrade.
  Future<CryptomatorVaultFormat> probeCryptomatorVault(String folderUri) async {
    try {
      final code = await _channel.invokeMethod<int>(
        ChannelMethods.probeCryptomatorVault,
        {'filePath': folderUri},
      );
      return CryptomatorVaultFormat.fromProbeCode(code);
    } catch (e) {
      logSwallowed('probeCryptomatorVault', e);
      return CryptomatorVaultFormat.unknown;
    }
  }

  /// Whether read-write unlocks of this Cryptomator vault keep `.bkup` copies of `masterkey.cryptomator` and
  /// `vault.cryptomator` next to the originals. The flag lives on the Kotlin side (it must also apply to
  /// automation unlocks, which never touch Dart). Defaults to true, including when the call fails.
  Future<bool> getCryptomatorKeyFileBackup(String uri) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        ChannelMethods.getCryptomatorKeyFileBackup,
        {'uri': uri},
      );
      return result ?? true;
    } catch (e) {
      logSwallowed('getCryptomatorKeyFileBackup', e);
      return true;
    }
  }

  /// Applies from the next unlock; an open session keeps the behavior it was opened with.
  Future<bool> setCryptomatorKeyFileBackup(String uri, bool enabled) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        ChannelMethods.setCryptomatorKeyFileBackup,
        {'uri': uri, 'enabled': enabled},
      );
      return result ?? false;
    } catch (e) {
      logSwallowed('setCryptomatorKeyFileBackup', e);
      return false;
    }
  }

  /// Best effort: asks the Kotlin side to forget per-vault open options (see
  /// [setCryptomatorKeyFileBackup]) once a vault has been removed from the app.
  Future<void> clearVaultOpenPreferences(String uri) async {
    try {
      await _channel.invokeMethod<bool>(
        ChannelMethods.clearVaultOpenPreferences,
        {'uri': uri},
      );
    } catch (e) {
      logSwallowed('clearVaultOpenPreferences', e);
    }
  }

  Future<
    ({String uri, String displayName, bool looksLikeVault, String? format})?
  >
  pickGocryptfsVault() async {
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>(
        ChannelMethods.pickGocryptfsVault,
      );
      if (res == null) return null;
      return (
        uri: res['uri'] as String,
        displayName: res['displayName'] as String,
        looksLikeVault: res['looksLikeVault'] as bool? ?? false,
        format: res['format'] as String?,
      );
    } catch (e) {
      logSwallowed('pickGocryptfsVault', e);
      return null;
    }
  }

  Future<
    ({
      int volId,
      List<String> files,
      int matchedCipherId,
      int matchedHashId,
      String containerFormat,
    })?
  >
  unlockGocryptfsVault(
    String filePath,
    String password, {
    String? displayName,
    bool documentProvider = false,
    DesktopMountTarget? mountTarget,
    List<String> autoMountFolders = const [],
    bool readOnly = false,
  }) async {
    final raw = await _channel.invokeMethod<Map<Object?, Object?>>(
      ChannelMethods.unlockGocryptfsVault,
      {
        'filePath': filePath,
        'password': password,
        'displayName': displayName,
        'documentProvider': documentProvider,
        if (mountTarget != null && !mountTarget.isInherit)
          'mountTarget': mountTarget.toMap(),
        'autoMountFolders': autoMountFolders,
        'readOnly': readOnly,
      },
    );
    if (raw == null) return null;

    final files = (raw['files'] as List<Object?>).cast<String>();

    return (
      volId: raw['volId'] as int,
      files: files,
      matchedCipherId: raw['matchedCipherId'] as int? ?? 255,
      matchedHashId: raw['matchedHashId'] as int? ?? 255,
      containerFormat: raw['containerFormat'] as String? ?? 'gocryptfs',
    );
  }

  /// [cipher]: 'aes-256-gcm' (default, GCMIV128) or 'xchacha20-poly1305'
  /// (gocryptfs v2.2+, XChaCha20Poly1305) -- selects the FeatureFlags this
  /// new vault's gocryptfs.conf is written with. Unrecognized values fall
  /// back to 'aes-256-gcm' on the native side.
  ///
  /// [userEntropy]: see [createContainer].
  Future<bool> createGocryptfsVault(
    String folderUri,
    String password, {
    String cipher = 'aes-256-gcm',
    Uint8List? userEntropy,
    // gocryptfs -deterministic-names: no gocryptfs.diriv files, so a folder
    // created offline on two devices is the same ciphertext on both -- the
    // right choice when the vault folder is synchronised.
    bool deterministicNames = false,
    // gocryptfs -longnamemax: 0 = default (255), otherwise 62..255.
    int longNameMax = 0,
  }) async {
    try {
      final success = await _channel.invokeMethod<bool>(
        ChannelMethods.createGocryptfsVault,
        {
          'filePath': folderUri,
          'password': password,
          'cipher': cipher,
          'userEntropy': userEntropy,
          'deterministicNames': deterministicNames,
          'longNameMax': longNameMax,
        },
      );
      return success ?? false;
    } catch (e) {
      logSwallowed('createGocryptfsVault', e);
      return false;
    }
  }

  /// Rewraps a gocryptfs vault's masterkey under [newPassword]. See
  /// [changeCryptomatorVaultPassword]'s doc comment for the error contract
  /// (errors propagate rather than collapsing to `false`).
  Future<bool> changeGocryptfsVaultPassword(
    String folderUri,
    String oldPassword,
    String newPassword,
  ) async {
    final success = await _channel.invokeMethod<bool>(
      ChannelMethods.changeGocryptfsVaultPassword,
      {
        'filePath': folderUri,
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      },
    );
    return success ?? false;
  }

  Future<
    ({String uri, String displayName, bool looksLikeVault, String? format})?
  >
  pickCryfsVault() async {
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>(
        ChannelMethods.pickCryfsVault,
      );
      if (res == null) return null;
      return (
        uri: res['uri'] as String,
        displayName: res['displayName'] as String,
        looksLikeVault: res['looksLikeVault'] as bool? ?? false,
        format: res['format'] as String?,
      );
    } catch (e) {
      logSwallowed('pickCryfsVault', e);
      return null;
    }
  }

  Future<
    ({
      int volId,
      List<String> files,
      int matchedCipherId,
      int matchedHashId,
      String containerFormat,
    })?
  >
  unlockCryfsVault(
    String filePath,
    String password, {
    String? displayName,
    bool documentProvider = false,
    DesktopMountTarget? mountTarget,
    List<String> autoMountFolders = const [],
    bool readOnly = false,
    Uint8List? preservedKey,
    bool cacheDerivedKey = false,

    /// Set only after the user agreed to turn off "single-client mode" -- a lock
    /// another device put on the vault. Without it, a read-write unlock of such
    /// a vault fails with a `SINGLE_CLIENT_MODE` [PlatformException] (read-only
    /// unlocks are allowed). Like official CryFS, agreeing removes the lock from
    /// the vault's config for every client.
    bool disableSingleClientMode = false,
  }) async {
    final raw = await _channel
        .invokeMethod<Map<Object?, Object?>>(ChannelMethods.unlockCryfsVault, {
          'filePath': filePath,
          'password': password,
          'displayName': displayName,
          'documentProvider': documentProvider,
          if (mountTarget != null && !mountTarget.isInherit)
            'mountTarget': mountTarget.toMap(),
          'autoMountFolders': autoMountFolders,
          'readOnly': readOnly,
          if (preservedKey != null) 'preservedKey': base64Encode(preservedKey),
          'cacheDerivedKey': cacheDerivedKey,
          if (disableSingleClientMode) 'disableSingleClientMode': true,
        });
    if (raw == null) return null;

    final files = (raw['files'] as List<Object?>).cast<String>();

    return (
      volId: raw['volId'] as int,
      files: files,
      matchedCipherId: raw['matchedCipherId'] as int? ?? 255,
      matchedHashId: raw['matchedHashId'] as int? ?? 255,
      containerFormat: raw['containerFormat'] as String? ?? 'cryfs',
    );
  }

  /// [cipher]: 'xchacha20-poly1305' (default for CryFS 1.0.x/0.11.x) or
  /// 'aes-256-gcm' (CryFS 0.10.x default, still supported). Unrecognized
  /// values fall back to 'xchacha20-poly1305' on the native side.
  ///
  /// [blockSize]: on-disk block size in bytes, mirroring CryFS CLI's
  /// `--blocksize` option. Defaults to 32768 (32 KiB), CryFS's own default.
  /// Non-positive values fall back to the default on the native side.
  ///
  /// [userEntropy]: see [createContainer].
  Future<bool> createCryfsVault(
    String folderUri,
    String password, {
    String cipher = 'xchacha20-poly1305',
    int blockSize = 32 * 1024,
    Uint8List? userEntropy,
  }) async {
    try {
      final success = await _channel
          .invokeMethod<bool>(ChannelMethods.createCryfsVault, {
            'filePath': folderUri,
            'password': password,
            'cipher': cipher,
            'blockSize': blockSize,
            'userEntropy': userEntropy,
          });
      return success ?? false;
    } catch (e) {
      logSwallowed('createCryfsVault', e);
      return false;
    }
  }

  /// Rewraps a CryFS vault's config under [newPassword]. See
  /// [changeCryptomatorVaultPassword]'s doc comment for the error contract
  /// (errors propagate rather than collapsing to `false`).
  Future<bool> changeCryfsVaultPassword(
    String folderUri,
    String oldPassword,
    String newPassword,
  ) async {
    final success = await _channel.invokeMethod<bool>(
      ChannelMethods.changeCryfsVaultPassword,
      {
        'filePath': folderUri,
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      },
    );
    return success ?? false;
  }

  /// Commits a buffered [VaultExplorerApi.writeFileChunk] sequence for
  /// [fileName]. Despite the old name this method used to have, it is not
  /// Cryptomator-specific: it commits for whichever container-backed
  /// engine is mounted (Cryptomator, gocryptfs, or CryFS) and is a
  /// documented no-op for VeraCrypt/LUKS/BitLocker, so it's safe to call
  /// unconditionally after any writeFileChunk() sequence completes.
  Future<bool> finishWrite(MountedContainer container, String fileName) async {
    try {
      final success = await _channel.invokeMethod<bool>(
        ChannelMethods.finishWrite,
        {'volId': container.volId, 'path': fileName},
      );
      return success ?? true;
    } catch (e) {
      logSwallowed('finishWrite', e);
      return false;
    }
  }

  Future<void> cancelUnlock(int volId) async {
    try {
      await _channel.invokeMethod(ChannelMethods.cancelUnlock, {
        'volId': volId,
      });
    } catch (e) {
      logSwallowed('cancelUnlock', e, expected: true);
    }
  }

  Future<String> probeContainerFormat(String filePath) async {
    try {
      final result = await _channel.invokeMethod<String>(
        ChannelMethods.probeContainerFormat,
        {'filePath': filePath},
      );
      return result ?? 'unknown';
    } catch (e) {
      logSwallowed('probeContainerFormat', e, expected: true);
      return 'unknown';
    }
  }

  Future<bool> detectsAsPlainDiskImage(String filePath) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        ChannelMethods.detectsAsPlainDiskImage,
        {'filePath': filePath},
      );
      return result ?? false;
    } catch (e) {
      logSwallowed('detectsAsPlainDiskImage', e, expected: true);
      return false;
    }
  }

  Future<
    ({
      int volId,
      List<String> files,
      int matchedCipherId,
      int matchedHashId,
      String containerFormat,
      bool readOnly,
    })?
  >
  unlockContainer(
    String filePath,
    String password,
    int pim, {
    String? displayName,
    bool documentProvider = false,
    DesktopMountTarget? mountTarget,
    List<String> autoMountFolders = const [],
    int? cipherId,
    int? hashId,
    Uint8List? preservedKey,
    bool cacheDerivedKey = false,
    List<String>? keyfilePaths,
    bool readOnly = false,
    bool protectHiddenVolume = false,
    String? hiddenVolumePassword,
    int hiddenVolumePim = 0,
    int? hiddenVolumeCipherId,
    int? hiddenVolumeHashId,
    List<String>? hiddenVolumeKeyfilePaths,
    bool useBackupHeader = false,
  }) async {
    final raw = await _channel.invokeMethod<Map<Object?, Object?>>(
      ChannelMethods.unlockContainer,
      {
        'filePath': filePath,
        ..._veraCryptUnlockArgs(
          password: password,
          pim: pim,
          displayName: displayName,
          documentProvider: documentProvider,
          mountTarget: mountTarget,
          autoMountFolders: autoMountFolders,
          cipherId: cipherId,
          hashId: hashId,
          preservedKey: preservedKey,
          cacheDerivedKey: cacheDerivedKey,
          keyfilePaths: keyfilePaths,
          readOnly: readOnly,
          protectHiddenVolume: protectHiddenVolume,
          hiddenVolumePassword: hiddenVolumePassword,
          hiddenVolumePim: hiddenVolumePim,
          hiddenVolumeCipherId: hiddenVolumeCipherId,
          hiddenVolumeHashId: hiddenVolumeHashId,
          hiddenVolumeKeyfilePaths: hiddenVolumeKeyfilePaths,
        ),
        'useBackupHeader': useBackupHeader,
      },
    );

    if (raw == null) return null;

    final volId = raw['volId'] as int;
    final files = (raw['files'] as List<Object?>).cast<String>();

    return (
      volId: volId,
      files: files,
      matchedCipherId: raw['matchedCipherId'] as int? ?? 255,
      matchedHashId: raw['matchedHashId'] as int? ?? 255,
      containerFormat: raw['containerFormat'] as String? ?? 'veracrypt',
      // The mode actually mounted. Native reports it because a storage
      // provider can refuse write access to a container that was requested
      // read-write; fall back to what was asked for when it says nothing.
      readOnly: raw['readOnly'] as bool? ?? readOnly,
    );
  }

  /// Mounts a split container directly from its first on-disk part
  /// (`<name>.001`/`<name>.part1`), without ever joining the sequence back
  /// into a single file first -- see `SplitContainerMountHandlers` (Kotlin)
  /// for how the parts get exposed as one seekable file under the hood.
  /// Args otherwise mirror [unlockContainer] (password/pim/hidden-volume/
  /// keyfiles all work the same way); [firstPartUri] replaces [filePath] as
  /// the source identifier since there's no single backing file. [partCount]
  /// in the result is purely informational (how many `.NNN`/`.partN` files
  /// were found and mounted), for UI that wants to show it.
  Future<
    ({
      int volId,
      List<String> files,
      int matchedCipherId,
      int matchedHashId,
      String containerFormat,
      int partCount,
    })?
  >
  unlockSplitContainer(
    String firstPartUri,
    String password,
    int pim, {
    String? displayName,
    bool documentProvider = false,
    DesktopMountTarget? mountTarget,
    List<String> autoMountFolders = const [],
    int? cipherId,
    int? hashId,
    Uint8List? preservedKey,
    bool cacheDerivedKey = false,
    List<String>? keyfilePaths,
    bool readOnly = false,
    bool protectHiddenVolume = false,
    String? hiddenVolumePassword,
    int hiddenVolumePim = 0,
    int? hiddenVolumeCipherId,
    int? hiddenVolumeHashId,
    List<String>? hiddenVolumeKeyfilePaths,
  }) async {
    final raw = await _channel.invokeMethod<Map<Object?, Object?>>(
      ChannelMethods.unlockSplitContainer,
      {
        'firstPartUri': firstPartUri,
        ..._veraCryptUnlockArgs(
          password: password,
          pim: pim,
          displayName: displayName,
          documentProvider: documentProvider,
          mountTarget: mountTarget,
          autoMountFolders: autoMountFolders,
          cipherId: cipherId,
          hashId: hashId,
          preservedKey: preservedKey,
          cacheDerivedKey: cacheDerivedKey,
          keyfilePaths: keyfilePaths,
          readOnly: readOnly,
          protectHiddenVolume: protectHiddenVolume,
          hiddenVolumePassword: hiddenVolumePassword,
          hiddenVolumePim: hiddenVolumePim,
          hiddenVolumeCipherId: hiddenVolumeCipherId,
          hiddenVolumeHashId: hiddenVolumeHashId,
          hiddenVolumeKeyfilePaths: hiddenVolumeKeyfilePaths,
        ),
      },
    );

    if (raw == null) return null;

    final volId = raw['volId'] as int;
    final files = (raw['files'] as List<Object?>).cast<String>();

    return (
      volId: volId,
      files: files,
      matchedCipherId: raw['matchedCipherId'] as int? ?? 255,
      matchedHashId: raw['matchedHashId'] as int? ?? 255,
      containerFormat: raw['containerFormat'] as String? ?? 'veracrypt',
      partCount: raw['partCount'] as int? ?? 1,
    );
  }

  Future<bool> documentExists(String filePath) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        ChannelMethods.documentExists,
        {'filePath': filePath},
      );
      return result ?? false;
    } catch (e) {
      logSwallowed('documentExists', e, expected: true);
      return true;
    }
  }

  void warmContainer(String filePath) {
    _channel
        .invokeMethod(ChannelMethods.warmContainer, {'filePath': filePath})
        .catchError((e) => logSwallowed('warmContainer', e, expected: true));
  }

  Future<List<UsbDeviceInfo>> listUsbDevices() async {
    final raw = await _channel.invokeMethod<List<Object?>>(
      ChannelMethods.listUsbDevices,
    );
    if (raw == null) return [];

    return raw
        .cast<Map<Object?, Object?>>()
        .map(
          (m) => UsbDeviceInfo(
            deviceName: m['deviceName'] as String,
            productName: m['productName'] as String,
            hasPermission: m['hasPermission'] as bool,
            // Desktop disks carry more (the Android host sends only the three above).
            detail: m['detail'] as String?,
            bus: m['bus'] as String? ?? '',
            inUse: m['inUse'] as bool? ?? false,
            isSystem: m['system'] as bool? ?? false,
            formats: [
              for (final f in (m['formats'] as List<Object?>? ?? const []))
                f.toString(),
            ],
          ),
        )
        .toList();
  }

  Future<bool> requestUsbPermission(String deviceName) async {
    try {
      final granted = await _channel.invokeMethod<bool>(
        ChannelMethods.requestUsbPermission,
        {'deviceName': deviceName},
      );
      return granted ?? false;
    } on PlatformException {
      return false;
    }
  }

  Future<
    ({
      int volId,
      List<String> files,
      int matchedCipherId,
      int matchedHashId,
      String containerFormat,
    })?
  >
  unlockUsbContainer(
    String deviceName,
    String password,
    int pim, {
    String? displayName,
    bool documentProvider = false,
    DesktopMountTarget? mountTarget,
    List<String> autoMountFolders = const [],
    int? cipherId,
    int? hashId,
    Uint8List? preservedKey,
    bool cacheDerivedKey = false,
    List<String>? keyfilePaths,
    bool readOnly = false,
    bool protectHiddenVolume = false,
    String? hiddenVolumePassword,
    int hiddenVolumePim = 0,
    int? hiddenVolumeCipherId,
    int? hiddenVolumeHashId,
    List<String>? hiddenVolumeKeyfilePaths,
    bool useBackupHeader = false,
  }) async {
    final raw = await _channel.invokeMethod<Map<Object?, Object?>>(
      ChannelMethods.unlockUsbContainer,
      {
        'deviceName': deviceName,
        ..._veraCryptUnlockArgs(
          password: password,
          pim: pim,
          displayName: displayName,
          documentProvider: documentProvider,
          mountTarget: mountTarget,
          autoMountFolders: autoMountFolders,
          cipherId: cipherId,
          hashId: hashId,
          preservedKey: preservedKey,
          cacheDerivedKey: cacheDerivedKey,
          keyfilePaths: keyfilePaths,
          readOnly: readOnly,
          protectHiddenVolume: protectHiddenVolume,
          hiddenVolumePassword: hiddenVolumePassword,
          hiddenVolumePim: hiddenVolumePim,
          hiddenVolumeCipherId: hiddenVolumeCipherId,
          hiddenVolumeHashId: hiddenVolumeHashId,
          hiddenVolumeKeyfilePaths: hiddenVolumeKeyfilePaths,
        ),
        'useBackupHeader': useBackupHeader,
      },
    );

    if (raw == null) return null;

    final volId = raw['volId'] as int;
    final files = (raw['files'] as List<Object?>).cast<String>();

    return (
      volId: volId,
      files: files,
      matchedCipherId: raw['matchedCipherId'] as int? ?? 255,
      matchedHashId: raw['matchedHashId'] as int? ?? 255,
      containerFormat: raw['containerFormat'] as String? ?? 'veracrypt',
    );
  }

  /// Locks the container at [filePath]. Resolves `false` when it could not be locked --
  /// including when a USB device refused the final flush, in which case the container
  /// stays open with its unwritten data pending and locking can simply be retried.
  /// [force] is the explicit "lock anyway" choice that discards that data.
  ///
  /// Never throws for a refused flush, so loops that lock several containers keep going.
  /// Use [lockContainerDetailed] where the person should be able to retry or force.
  Future<bool> lockContainer(String filePath, {bool force = false}) async =>
      (await lockContainerDetailed(filePath, force: force)) == LockResult.locked;

  /// Like [lockContainer], but tells a refused flush ([LockResult.flushRefused]) apart
  /// from every other failure so the UI can offer "Retry" and "Lock anyway".
  Future<LockResult> lockContainerDetailed(
    String filePath, {
    bool force = false,
  }) async {
    // If a video is currently being recorded into this container (whether
    // the camera screen is in the foreground or the recording is
    // continuing in the background via VaultCameraRecordingService),
    // finish and save it first. Otherwise the encoder gets torn down
    // mid-write the moment this locks/unmounts the container out from
    // under it -- see ActiveRecordingRegistry for why this is the one
    // place that check belongs, rather than in every individual caller.
    await _activeRecordings?.stopIfActive(filePath);
    // Same idea for auto-sync: cancel it and let it clean up its temp files
    // and commit its ledger while the container is still mounted. Never
    // throws and is bounded in time, so it can't block a lock.
    await _syncLockBarrier?.cancelAndWait(filePath);
    // A file transfer into or out of this vault: let it finish the file it is
    // on and start no other. If a write is still in flight afterwards, do NOT
    // unmount -- the container would be torn down in the middle of a protected
    // write. The transfer keeps its manifest and can be resumed after the next
    // unlock; the lock simply reports that it could not happen yet.
    final transfersQuiesced = await _transferLockBarrier?.quiesce(filePath);
    try {
      if (transfersQuiesced == false) return LockResult.failed;
      // Thumbnails and media index entries are buffered for a few seconds
      // before being written into the container. Write them out while it is
      // still mounted: the container-locked event that normally triggers the
      // cache cleanup fires after the unmount, when every write would fail.
      await PreLockFlush.run(filePath);
      try {
        final result = await _channel.invokeMethod<bool>(
          ChannelMethods.lockContainer,
          {'filePath': filePath, if (force) 'force': true},
        );
        return result == true ? LockResult.locked : LockResult.failed;
      } on PlatformException catch (e) {
        // Native reports a device that refused the final flush under its own code;
        // anything else keeps propagating exactly as before.
        if (e.code == 'LOCK_FLUSH_REFUSED') return LockResult.flushRefused;
        rethrow;
      }
    } finally {
      // The lock happened or was given up on: transfers may start again.
      _transferLockBarrier?.release(filePath);
    }
  }

  /// Starts or stops the "keep vaults running in background" foreground
  /// service. Native re-derives whether anything is actually unlocked
  /// itself, so it's safe (and cheap) to call this every time [enabled]
  /// or the set of mounted containers changes -- see
  /// BackgroundServiceHandlers.kt.
  ///
  /// [allowHeadlessUi] is Dart's verdict on whether native may release the
  /// Flutter UI while the vaults stay mounted (see HeadlessUiPolicy.kt): true
  /// only when no mounted vault depends on this engine to auto-lock
  /// (screen-off lock, inactivity timer, "screen lock only"). Omit it to keep
  /// native's last verdict.
  ///
  /// [headlessReleaseDelayMs] is the user's Light-mode delay in milliseconds:
  /// how long the app must stay in the background before native closes the
  /// Flutter UI. 0 turns Light mode off; omit it to keep native's last value.
  ///
  /// [lockOnScreenOffUris] are the containers Dart would lock immediately on a
  /// genuine screen-off; native locks them itself if that happens while no UI
  /// exists (ScreenOffLockPolicy.kt). Omit to keep native's last list.
  Future<void> syncBackgroundService({
    required bool enabled,
    List<String>? lockOnAppBackgroundUris,
    bool? allowHeadlessUi,
    int? headlessReleaseDelayMs,
    List<String>? lockOnScreenOffUris,
  }) async {
    try {
      final arguments = <String, Object?>{
        'enabled': enabled,
      };
      if (lockOnAppBackgroundUris != null) {
        arguments['lockOnAppBackgroundUris'] = lockOnAppBackgroundUris;
      }
      if (allowHeadlessUi != null) {
        arguments['allowHeadlessUi'] = allowHeadlessUi;
      }
      if (headlessReleaseDelayMs != null) {
        arguments['headlessReleaseDelayMs'] = headlessReleaseDelayMs;
      }
      if (lockOnScreenOffUris != null) {
        arguments['lockOnScreenOffUris'] = lockOnScreenOffUris;
      }
      await _channel.invokeMethod(ChannelMethods.syncBackgroundService, arguments);
    } catch (e) {
      logSwallowed('syncBackgroundService', e);
    }
  }

  /// What currently stops Light mode from closing the interface (Android only;
  /// anywhere else, or on failure, it reports "not enabled"). Native evaluates
  /// the same rules it applies when the app goes to the background, so this is
  /// "what would happen if you left the app now". See HeadlessUiPolicy.kt.
  Future<LightModeStatus> getLightModeStatus() async {
    try {
      final result = await _channel.invokeMapMethod<String, Object?>(
        ChannelMethods.getLightModeStatus,
      );
      return LightModeStatus.fromMap(result);
    } catch (e) {
      logSwallowed('getLightModeStatus', e);
      return const LightModeStatus(enabled: false);
    }
  }

  /// Keeps the native background service's timeout in sync with the Dart
  /// auto-close timer. The service can enforce the deadline after the app
  /// task (and its Dart isolate) has been removed from Recents.
  Future<void> scheduleContainerAutoClose({
    required String vaultUri,
    required int? deadlineMillis,
  }) async {
    try {
      await _channel.invokeMethod(ChannelMethods.scheduleContainerAutoClose, {
        'vaultUri': vaultUri,
        'deadlineMillis': deadlineMillis,
      });
    } catch (e) {
      logSwallowed('scheduleContainerAutoClose', e);
    }
  }

  /// Schedules or cancels this device's daily background sync for one rule.
  /// The native scheduler validates the vault's existing automation opt-in
  /// and never receives a password through this channel.
  Future<bool> scheduleVaultSync({
    required bool enabled,
    required String vaultUri,
    required String vaultDisplayName,
    required String ruleId,
    required String targetUri,
    required String targetSubPath,
    required String targetDisplayName,
    required int scheduledHour,
    required int scheduledMinute,
    bool removeTargetBinding = false,
  }) async {
    try {
      final result = await _channel
          .invokeMethod<bool>(ChannelMethods.scheduleVaultSync, {
            'enabled': enabled,
            'vaultUri': vaultUri,
            'vaultDisplayName': vaultDisplayName,
            'ruleId': ruleId,
            'targetUri': targetUri,
            'targetSubPath': targetSubPath,
            'targetDisplayName': targetDisplayName,
            'scheduledHour': scheduledHour,
            'scheduledMinute': scheduledMinute,
            'removeTargetBinding': removeTargetBinding,
          });
      return result ?? false;
    } catch (e) {
      logSwallowed('scheduleVaultSync', e);
      return false;
    }
  }

  Future<bool> canScheduleExactAlarms() async {
    try {
      return await _channel.invokeMethod<bool>(
            ChannelMethods.canScheduleExactAlarms,
          ) ??
          true;
    } catch (e) {
      logSwallowed('canScheduleExactAlarms', e);
      return false;
    }
  }

  Future<bool> requestExactAlarmAccess() async {
    try {
      return await _channel.invokeMethod<bool>(
            ChannelMethods.requestExactAlarmAccess,
          ) ??
          false;
    } catch (e) {
      logSwallowed('requestExactAlarmAccess', e);
      return false;
    }
  }

  /// Keeps Android-created notifications in sync with the language selected
  /// in the app. A null or empty code means use the device language.
  Future<void> setNotificationLocale(String? languageCode) async {
    try {
      await _channel.invokeMethod(ChannelMethods.setNotificationLocale, {
        'languageCode': languageCode,
      });
    } catch (e) {
      logSwallowed('setNotificationLocale', e);
    }
  }

  Future<void> updateBackgroundServiceProgress({
    required bool hasActive,
    String? title,
    String? text,
    int? progress,
    int max = 1000,
    bool indeterminate = false,
  }) async {
    try {
      await _channel
          .invokeMethod(ChannelMethods.updateBackgroundServiceProgress, {
            'hasActive': hasActive,
            'title': ?title,
            'text': ?text,
            'progress': ?progress,
            'max': max,
            'indeterminate': indeterminate,
          });
    } catch (e) {
      logSwallowed('updateBackgroundServiceProgress', e);
    }
  }

  Future<bool> updateContainerSettings(
    String filePath,
    String displayName,
    bool documentProvider, {
    DesktopMountTarget? mountTarget,
  }) async {
    final result = await _channel
        .invokeMethod<bool>(ChannelMethods.updateContainerSettings, {
          'filePath': filePath,
          'displayName': displayName,
          'documentProvider': documentProvider,
          if (mountTarget != null) 'mountTarget': mountTarget.toMap(),
        });
    return result ?? false;
  }

  /// Queries live OS mount status and support info on desktop (or returns null off desktop).
  Future<OsMountStatus?> getOsMountStatus(
    String filePath, {
    String path = '',
  }) async {
    if (!PlatformFeatures.isDesktop) return null;
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        ChannelMethods.getOsMountStatus,
        {'filePath': filePath, 'path': path},
      );
      if (raw == null) return null;
      return OsMountStatus(
        supported: raw['supported'] == true,
        unsupportedReason: raw['unsupportedReason'] as String?,
        mountPoint: raw['mountPoint'] as String?,
        lastError: raw['lastError'] as String?,
      );
    } catch (e) {
      logSwallowed('getOsMountStatus', e);
      return null;
    }
  }

  /// Opens the vault's active OS mount point in the system file manager on desktop.
  Future<bool> revealOsMountPoint(String filePath, {String path = ''}) async {
    if (!PlatformFeatures.isDesktop) return false;
    try {
      final result = await _channel.invokeMethod<bool>(
        ChannelMethods.revealOsMountPoint,
        {'filePath': filePath, 'path': path},
      );
      return result ?? false;
    } catch (e) {
      logSwallowed('revealOsMountPoint', e);
      return false;
    }
  }

  /// Asks the local `vaultexplorer-cli` background agent to lock [name] on desktop.
  Future<({bool ok, String code, String message})> lockCliVault({
    required String name,
    String? containerPath,
    bool force = false,
  }) async {
    if (!PlatformFeatures.isDesktop) {
      return (ok: false, code: 'UNSUPPORTED', message: 'Not supported on this platform');
    }
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        ChannelMethods.lockCliVault,
        {
          'name': name,
          if (containerPath != null && containerPath.isNotEmpty) 'containerPath': containerPath,
          'force': force,
        },
      );
      if (raw == null) {
        return (ok: false, code: 'ERROR', message: 'Could not reach vaultexplorer-cli');
      }
      return (
        ok: raw['ok'] == true,
        code: (raw['code'] as String?) ?? 'ERROR',
        message: (raw['message'] as String?) ?? 'Lock failed',
      );
    } catch (e) {
      logSwallowed('lockCliVault', e);
      return (ok: false, code: 'ERROR', message: '$e');
    }
  }

  /// Exposes [path] (relative to the container root) as its own SAF root.
  /// Requires the container to already be unlocked.
  Future<bool> mountContainerFolder(
    String filePath,
    String path, {
    String? displayName,
  }) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        ChannelMethods.mountContainerFolder,
        {'filePath': filePath, 'path': path, 'displayName': displayName},
      );
      return result ?? false;
    } catch (e) {
      logSwallowed('mountContainerFolder', e);
      return false;
    }
  }

  /// Removes the SAF root created by [mountContainerFolder]. The container
  /// itself stays unlocked.
  Future<bool> unmountContainerFolder(String filePath, String path) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        ChannelMethods.unmountContainerFolder,
        {'filePath': filePath, 'path': path},
      );
      return result ?? false;
    } catch (e) {
      logSwallowed('unmountContainerFolder', e);
      return false;
    }
  }

  /// Paths (relative to the container root) currently exposed as their own
  /// SAF root for this container's active session.
  Future<List<String>> getMountedContainerFolders(String filePath) async {
    try {
      final result = await _channel.invokeMethod<List<Object?>>(
        ChannelMethods.getMountedContainerFolders,
        {'filePath': filePath},
      );
      return (result ?? const []).cast<String>();
    } catch (e) {
      logSwallowed('getMountedContainerFolders', e);
      return const [];
    }
  }
}

/// Arguments common to the VeraCrypt-style unlock calls
/// ([VaultLifecycleApi.unlockContainer], `unlockSplitContainer` and
/// `unlockUsbContainer`). Each caller adds the key naming its source (and
/// `useBackupHeader` where it applies); defaults (255 = "try every
/// cipher/hash") and the hidden-volume block are the same for all of them.
Map<String, Object?> _veraCryptUnlockArgs({
  required String password,
  required int pim,
  required String? displayName,
  required bool documentProvider,
  required DesktopMountTarget? mountTarget,
  required List<String> autoMountFolders,
  required int? cipherId,
  required int? hashId,
  required Uint8List? preservedKey,
  required bool cacheDerivedKey,
  required List<String>? keyfilePaths,
  required bool readOnly,
  required bool protectHiddenVolume,
  required String? hiddenVolumePassword,
  required int hiddenVolumePim,
  required int? hiddenVolumeCipherId,
  required int? hiddenVolumeHashId,
  required List<String>? hiddenVolumeKeyfilePaths,
}) => {
  'password': password,
  'pim': pim,
  'displayName': displayName,
  'documentProvider': documentProvider,
  if (mountTarget != null && !mountTarget.isInherit)
    'mountTarget': mountTarget.toMap(),
  'autoMountFolders': autoMountFolders,
  'cipherId': cipherId ?? 255,
  'hashId': hashId ?? 255,
  if (preservedKey != null) 'preservedKey': base64Encode(preservedKey),
  'cacheDerivedKey': cacheDerivedKey,
  if (keyfilePaths != null && keyfilePaths.isNotEmpty)
    'keyfilePaths': keyfilePaths,
  'readOnly': readOnly,
  'protectHiddenVolume': protectHiddenVolume,
  if (protectHiddenVolume) ...{
    'hiddenVolumePassword': hiddenVolumePassword ?? '',
    'hiddenVolumePim': hiddenVolumePim,
    'hiddenVolumeCipherId': hiddenVolumeCipherId ?? 255,
    'hiddenVolumeHashId': hiddenVolumeHashId ?? 255,
    if (hiddenVolumeKeyfilePaths != null && hiddenVolumeKeyfilePaths.isNotEmpty)
      'hiddenVolumeKeyfilePaths': hiddenVolumeKeyfilePaths,
  },
};
