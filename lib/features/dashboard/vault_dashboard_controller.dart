import 'dart:async';
import 'dart:convert';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/filesystem/filesystem_type.dart';
import 'package:vaultexplorer/core/filesystem/volume_filesystem_registry.dart';
import 'package:vaultexplorer/data/providers/container_record_updates_provider.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/services/disguise_mode_api.dart';
import 'package:vaultexplorer/core/utils/natural_sort.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/models/container_sort_mode.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/vault_list_item.dart';
import 'package:vaultexplorer/data/services/app_secure_storage.dart';
import 'package:vaultexplorer/data/services/device_capability_service.dart';
import 'package:vaultexplorer/data/services/file_operation_service.dart';
import 'package:vaultexplorer/features/dashboard/auto_lock_coverage.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/container_auto_lock_policy.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_transfer_service.dart';
import 'package:vaultexplorer/data/services/cross_container_clipboard.dart';
import 'package:vaultexplorer/data/services/file_manager_toolbar_service.dart';
import 'package:vaultexplorer/core/services/full_res_image_cache.dart';
import 'package:vaultexplorer/data/services/media_aspect_ratio_cache.dart';
import 'package:vaultexplorer/data/services/media_index/media_index_service.dart';
import 'package:vaultexplorer/data/services/secure_screen_policy.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/data/services/thumbnail_cache_service.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/features/sync/services/sync_providers.dart';

part 'vault_dashboard_controller.g.dart';

const _kLogTag = 'VaultDashboardController';

/// A lock the policy asks for (app-wide timer, background, screen off) can be
/// refused for a moment while a file transfer finishes the write it is in the
/// middle of. The lock is then asked again a few times, rather than leaving the
/// vault open until the next event.
const int _kPolicyLockRetries = 3;
const Duration _kPolicyLockRetryDelay = Duration(seconds: 10);
const _kAutoCloseStartedAtPrefix = 'container_auto_close_started_at_v1_';

class VaultDashboardViewState {
  final List<MountedContainer> mounted;
  final Map<String, ContainerRecord> records;
  final List<String> recordsOrder;
  final AppSettings appSettings;
  final bool isLoading;
  final bool actionInFlight;

  // Undo removal state
  final ContainerRecord? recentlyDeletedRecord;
  final String? recentlyDeletedUri;
  final int? recentlyDeletedIndex;
  final bool showUndoBar;
  final Set<String> animatingOutUris;
  final Set<String> animatingInUris;

  const VaultDashboardViewState({
    this.mounted = const [],
    this.records = const {},
    this.recordsOrder = const [],
    required this.appSettings,
    this.isLoading = true,
    this.actionInFlight = false,
    this.recentlyDeletedRecord,
    this.recentlyDeletedUri,
    this.recentlyDeletedIndex,
    this.showUndoBar = false,
    this.animatingOutUris = const {},
    this.animatingInUris = const {},
  });

  VaultDashboardViewState _copy({
    List<MountedContainer>? mounted,
    Map<String, ContainerRecord>? records,
    List<String>? recordsOrder,
    AppSettings? appSettings,
    bool? isLoading,
    bool? actionInFlight,
    ContainerRecord? recentlyDeletedRecord,
    bool clearRecentlyDeleted = false,
    String? recentlyDeletedUri,
    int? recentlyDeletedIndex,
    bool? showUndoBar,
    Set<String>? animatingOutUris,
    Set<String>? animatingInUris,
  }) => VaultDashboardViewState(
    mounted: mounted ?? this.mounted,
    records: records ?? this.records,
    recordsOrder: recordsOrder ?? this.recordsOrder,
    appSettings: appSettings ?? this.appSettings,
    isLoading: isLoading ?? this.isLoading,
    actionInFlight: actionInFlight ?? this.actionInFlight,
    recentlyDeletedRecord: clearRecentlyDeleted
        ? null
        : (recentlyDeletedRecord ?? this.recentlyDeletedRecord),
    recentlyDeletedUri: clearRecentlyDeleted
        ? null
        : (recentlyDeletedUri ?? this.recentlyDeletedUri),
    recentlyDeletedIndex: clearRecentlyDeleted
        ? null
        : (recentlyDeletedIndex ?? this.recentlyDeletedIndex),
    showUndoBar: showUndoBar ?? this.showUndoBar,
    animatingOutUris: animatingOutUris ?? this.animatingOutUris,
    animatingInUris: animatingInUris ?? this.animatingInUris,
  );
}

@Riverpod(keepAlive: true)
class VaultDashboardController extends _$VaultDashboardController {
  final Map<int, Timer> _autoCloseTimers = {};
  final Map<int, DateTime> _autoCloseScheduledAt = {};
  final Map<int, String> _autoCloseContainerUris = {};
  final Map<int, int> _autoClosePauseDepth = {};
  int _autoCloseActivityPauseDepth = 0;
  // volIds whose record was already checked for a leftover timer/native alarm
  // while configured for no timed lock (Never / App Default / Immediately /
  // Screen Lock Only). See reconcileActiveSessions.
  final Set<int> _autoCloseOffSwept = {};
  Timer? _undoTimer;
  Future<void>? _loadAllFuture;

  bool acquireLockGuard(int volId) {
    // Use the same batch/lock state as the file-operation service and the
    // per-container lock button. A separate controller-local set used to
    // miss active transfers and let auto/global locks interrupt them.
    return ref.read(vaultEngineEventsProvider).acquireLockGuard(volId);
  }

  void releaseLockGuard(int volId) {
    ref.read(vaultEngineEventsProvider).releaseLockGuard(volId);
  }

  late final void Function(int) _onUsbDetachedListener;
  late final void Function(int) _onHiddenVolProtectionListener;
  late final void Function(int) _onVaultForceLockedListener;
  late final void Function(MountedContainer) _onVaultAutomationUnlockedListener;

  @override
  VaultDashboardViewState build() {
    final state = VaultDashboardViewState(appSettings: AppSettings());

    final events = ref.read(vaultEngineEventsProvider);
    _onUsbDetachedListener = (volId) => onUsbContainerDetached(volId);
    _onHiddenVolProtectionListener = (volId) =>
        onHiddenVolumeProtectionTriggered(volId);
    _onVaultForceLockedListener = (volId) => onVaultForceLocked(volId);
    _onVaultAutomationUnlockedListener = (container) =>
        onVaultAutomationUnlocked(container);

    events.addUsbContainerDetachedListener(_onUsbDetachedListener);
    events.addHiddenVolumeProtectionTriggeredListener(
      _onHiddenVolProtectionListener,
    );
    events.addVaultForceLockedListener(_onVaultForceLockedListener);
    events.addVaultAutomationUnlockedListener(
      _onVaultAutomationUnlockedListener,
    );

    // If vaultCryptoApiProvider updates (e.g. native decoy-to-vault mode switch
    // completes), containerRepositoryProvider is recreated. Listen and reload.
    ref.listen(containerRepositoryProvider, (previous, next) {
      if (previous != null) {
        VeLog.i(_kLogTag, 'containerRepository instance changed; reloading records');
        loadAll();
      }
    });

    // A record changed outside the dashboard (the file browser switching a
    // container's auto-lock while exposing a folder): the lock logic reads this
    // snapshot, so take the new record in now rather than at the next reload.
    ref.listen(containerRecordUpdatesProvider, (previous, next) {
      // `this.state`: build() declares a local `state` that shadows it here.
      if (next != null && this.state.records.containsKey(next.uri)) {
        unawaited(updateContainerRecord(next.uri, next));
      }
    });

    // The dashboard keeps its own snapshot of AppSettings (loaded in loadAll).
    // Mirror later changes from the live settings controller so options like
    // the vault sort order apply immediately instead of after an app restart.
    // `this.state` is required: build() declares a local `state` that would
    // otherwise shadow the notifier's state inside this closure.
    ref.listen(appSettingsControllerProvider, (previous, next) {
      if (!identical(previous?.settings, next.settings)) {
        final headlessInputsChanged = previous != null &&
            (previous.settings.lockContainersOnScreenLock !=
                    next.settings.lockContainersOnScreenLock ||
                previous.settings.autoLockScreenLockOnly !=
                    next.settings.autoLockScreenLockOnly ||
                previous.settings.autoLockMins != next.settings.autoLockMins ||
                previous.settings.lightModeEnabled !=
                    next.settings.lightModeEnabled ||
                previous.settings.lightModeDelayMins !=
                    next.settings.lightModeDelayMins);
        final memoryProfileChanged = previous != null &&
            previous.settings.memoryProfile != next.settings.memoryProfile;
        this.state = this.state._copy(appSettings: next.settings);
        // Native's "may the UI be released" verdict and its delay depend on
        // these settings; without a re-sync they would go stale until the
        // next mount.
        if (headlessInputsChanged) _syncSecureScreen();
        // "Memory usage": resize the caches right away (also covers a settings
        // import); startup applies it in runDeferredStartupWork.
        if (memoryProfileChanged) {
          DeviceCapabilityService.setProfile(next.settings.memoryProfile);
        }
      }
    });

    ref.onDispose(() {
      for (final t in _autoCloseTimers.values) {
        t.cancel();
      }
      _autoCloseTimers.clear();
      _autoCloseScheduledAt.clear();
      _autoCloseContainerUris.clear();
      _autoCloseOffSwept.clear();
      _undoTimer?.cancel();

      events.removeUsbContainerDetachedListener(_onUsbDetachedListener);
      events.removeHiddenVolumeProtectionTriggeredListener(
        _onHiddenVolProtectionListener,
      );
      events.removeVaultForceLockedListener(_onVaultForceLockedListener);
      events.removeVaultAutomationUnlockedListener(
        _onVaultAutomationUnlockedListener,
      );
    });

    Future.microtask(loadAll);
    return state;
  }

  Future<void> loadAll() {
    return _loadAllFuture ??= _performLoadAll().whenComplete(() {
      _loadAllFuture = null;
    });
  }

  Future<void> _performLoadAll() async {
    // Ensure isLoading is true while loading is in progress, even if called
    // repeatedly or after a previous load has finished.
    if (!state.isLoading) {
      state = state._copy(isLoading: true);
    }

    try {
      // Resolve dependencies before the first await. The initial load is
      // scheduled from build(), so a short-lived ProviderContainer (notably
      // a unit test) can dispose this notifier before the settings read
      // finishes; touching ref after that would throw.
      final appSettingsService = ref.read(appSettingsServiceProvider);
      final containerRepository = ref.read(containerRepositoryProvider);

      // Independent secure-storage reads, so they overlap instead of the
      // second waiting on the first.
      final (settings, records) = await (
        appSettingsService.loadSettings(),
        containerRepository.loadAll(),
      ).wait;
      if (!ref.mounted) return;
      final savedOrder = await containerRepository.loadOrder();
      if (!ref.mounted) return;

      final orderList = <String>[];
      final baseOrder = savedOrder.isNotEmpty ? savedOrder : state.recordsOrder;

      for (final uri in baseOrder) {
        if (records.containsKey(uri) || state.mounted.any((c) => c.uri == uri)) {
          if (!orderList.contains(uri)) {
            orderList.add(uri);
          }
        }
      }
      for (final uri in records.keys) {
        if (!orderList.contains(uri)) orderList.add(uri);
      }
      for (final c in state.mounted) {
        if (!orderList.contains(c.uri)) orderList.add(c.uri);
      }

      state = state._copy(
        appSettings: settings,
        records: Map.unmodifiable(records),
        recordsOrder: List.unmodifiable(orderList),
      );

      try {
        await reconcileActiveSessions();
      } catch (e) {
        VeLog.e(_kLogTag, 'reconcileActiveSessions failed during _performLoadAll', e);
      }
    } catch (e) {
      VeLog.e(_kLogTag, 'Failed to perform loadAll', e);
    } finally {
      if (ref.mounted) {
        state = state._copy(isLoading: false);
        _syncSecureScreen();
        ref.read(sessionLockControllerProvider).scheduleAutoLock();
      }
    }
  }

  Future<void> reconcileActiveSessions() async {
    final automation = ref.read(vaultAutomationApiProvider);
    final sessions = await automation.getActiveContainerSessions();
    if (!ref.mounted) return;

    final liveVolIds = sessions.map((s) => s.volId).toSet();
    for (final stale in List<MountedContainer>.from(state.mounted)) {
      if (!liveVolIds.contains(stale.volId)) {
        onContainerLocked(stale.volId);
      }
    }
    for (final session in sessions) {
      final record = state.records[session.uri];
      final timeoutMins = record?.autoCloseMins ?? 0;
      DateTime? scheduledAt;
      if (_isAutoClosePaused(session.volId)) {
        _autoCloseContainerUris[session.volId] = session.uri;
        _persistAutoCloseStartedAt(session.uri, null);
        unawaited(
          ref.read(vaultLifecycleApiProvider).scheduleContainerAutoClose(
                vaultUri: session.uri,
                deadlineMillis: null,
              ),
        );
      } else if (timeoutMins > 0) {
        scheduledAt = _autoCloseScheduledAt[session.volId] ??
            await _readAutoCloseStartedAt(session.uri);
        if (!ref.mounted) return;
      } else {
        // The record no longer asks for a timed lock (user switched the vault
        // to Never / App Default / Immediately / Screen Lock Only while it was
        // mounted, or did so in an earlier process). A Dart timer, persisted
        // start time and native alarm armed under the old setting would
        // otherwise survive and still lock the vault. Swept once per session
        // plus whenever a live timer is found, so repeated loadAll() calls
        // stay free.
        final hasLeftover = _autoCloseTimers.containsKey(session.volId) ||
            _autoCloseScheduledAt.containsKey(session.volId);
        // Not a leftover when it is the native deadline armed on leaving the
        // app for a container that follows the app-wide timeout.
        if (!_backgroundLockArmed.containsKey(session.volId) &&
            (hasLeftover || _autoCloseOffSwept.add(session.volId))) {
          _autoCloseContainerUris[session.volId] = session.uri;
          cancelAutoClose(session.volId);
        }
      }

      final timeout = Duration(minutes: timeoutMins);
      final expired = !_isAutoClosePaused(session.volId) &&
          scheduledAt != null &&
          DateTime.now().difference(scheduledAt) >= timeout;
      if (expired) {
        _autoCloseContainerUris[session.volId] = session.uri;
        _autoCloseScheduledAt[session.volId] = scheduledAt;
        final locked = await _lockExpiredRestoredSession(session);
        if (!ref.mounted) return;
        if (locked) continue;
      }

      onContainerMounted(
        session,
        record: record,
        autoCloseStartedAt: scheduledAt,
        retryExpiredAutoClose: expired,
      );
    }
  }

  String _autoCloseStartedAtKey(String uri) =>
      '$_kAutoCloseStartedAtPrefix$uri';

  Future<DateTime?> _readAutoCloseStartedAt(String uri) async {
    try {
      final raw = await ref
          .read(appSecureStorageProvider)
          .read(key: _autoCloseStartedAtKey(uri));
      final milliseconds = int.tryParse(raw ?? '');
      return milliseconds == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(milliseconds);
    } catch (e) {
      VeLog.w(_kLogTag, 'Could not restore per-container auto-close time', e);
      return null;
    }
  }

  void _persistAutoCloseStartedAt(String uri, DateTime? startedAt) {
    final storage = ref.read(appSecureStorageProvider);
    final key = _autoCloseStartedAtKey(uri);
    final write = startedAt == null
        ? storage.delete(key: key)
        : storage.write(
            key: key,
            value: startedAt.millisecondsSinceEpoch.toString(),
          );
    unawaited(
      write.catchError((Object error) {
        VeLog.w(_kLogTag, 'Could not persist per-container auto-close time', error);
      }),
    );
  }

  Future<bool> _lockExpiredRestoredSession(MountedContainer container) async {
    if (_isAutoClosePaused(container.volId)) return false;
    if (ref.read(sessionLockControllerProvider).isMediaPlaying) return false;
    if (!acquireLockGuard(container.volId)) return false;
    try {
      final locked = await ref
          .read(vaultLifecycleApiProvider)
          .lockContainer(container.uri);
      if (locked && ref.mounted) {
        onContainerLocked(container.volId);
        return true;
      }
    } catch (e) {
      VeLog.e(
        _kLogTag,
        'Restored auto-close lock failed for volId=${container.volId}',
        e,
      );
    } finally {
      releaseLockGuard(container.volId);
    }
    return false;
  }

  Future<void> handleRefresh() async {
    await loadAll();
    await refreshAllContainerSpace();
    await checkAutoCloseTimeouts();
  }

  /// Re-reads total/free space for every unlocked vault.
  ///
  /// The numbers on Home are a snapshot, so anything that changes them while
  /// Home is not on screen (deleting or adding files from a vault's tab) has
  /// to be picked up again when Home comes back.
  Future<void> refreshAllContainerSpace() => Future.wait(
    List<MountedContainer>.from(
      state.mounted,
    ).map((c) => refreshContainerSpace(c.volId)),
  );

  void _syncSecureScreen() {
    final secureScreenPolicy = ref.read(secureScreenPolicyProvider);
    final blockScreenshots = state.appSettings.blockScreenshots;
    unawaited(
      disguiseModeApi.getMode().then((mode) {
        if (mode == DisguiseMode.decoy) {
          return secureScreenPolicy.disableForDecoy();
        }
        return secureScreenPolicy.apply(
          preference: blockScreenshots,
        );
      }),
    );
    unawaited(
      ref
          .read(vaultLifecycleApiProvider)
          .syncBackgroundService(
            enabled: state.appSettings.keepVaultsRunningInBackground,
            lockOnAppBackgroundUris: state.mounted
                .where(
                  (container) => locksWhenAppIsLeft(
                    state.records[container.uri],
                    state.appSettings,
                  ),
                )
                .map((container) => container.uri)
                .toList(growable: false),
            allowHeadlessUi: allowsHeadlessUi(),
            lockOnScreenOffUris: lockOnScreenOffUris(),
            headlessReleaseDelayMs: _headlessReleaseDelayMs(),
          ),
    );
  }

  /// The user's Light-mode delay for native (HeadlessUiPolicy.kt): 0 when the
  /// mode is off, otherwise the chosen minutes, kept inside the supported range.
  int _headlessReleaseDelayMs() {
    final settings = state.appSettings;
    if (!settings.lightModeEnabled) return 0;
    final mins = settings.lightModeDelayMins
        .clamp(kMinLightModeDelayMins, kMaxLightModeDelayMins)
        .toInt();
    return mins * Duration.millisecondsPerMinute;
  }

  /// Whether native may release the Flutter UI while these vaults stay
  /// mounted (HeadlessUiPolicy.kt). Destroying the engine also destroys
  /// everything that only this engine drives, so with vaults mounted the answer
  /// is true only if every one of them will still be locked per its policy by
  /// something native keeps running: see [lockedWithoutEngine] for the exact
  /// rules (in short: everything except the app-wide *timed* inactivity lock).
  /// With nothing mounted there is no lock to preserve, so the answer is true.
  ///
  /// Public because Settings reads it live for the Light mode status line.
  bool allowsHeadlessUi() => state.mounted.every(
    (container) =>
        lockedWithoutEngine(state.records[container.uri], state.appSettings),
  );

  /// The mounted containers Dart would lock immediately on a genuine
  /// screen-off ([locksImmediatelyOnScreenOff]). Native locks exactly these if
  /// the screen turns off while no UI exists.
  List<String> lockOnScreenOffUris() => [
    for (final container in state.mounted)
      if (locksImmediatelyOnScreenOff(
        state.records[container.uri],
        state.appSettings,
      ))
        container.uri,
  ];

  void scheduleAutoClose(MountedContainer container) {
    if (_isAutoClosePaused(container.volId)) return;
    _scheduleAutoCloseAt(container, DateTime.now());
  }

  bool _isAutoClosePaused(int volId) =>
      _autoCloseActivityPauseDepth > 0 ||
      _autoClosePauseDepth.containsKey(volId);

  void _clearAutoCloseDeadlineForActivity(MountedContainer container) {
    _autoCloseTimers.remove(container.volId)?.cancel();
    _autoCloseScheduledAt.remove(container.volId);
    _autoCloseContainerUris[container.volId] = container.uri;
    _persistAutoCloseStartedAt(container.uri, null);
    unawaited(
      ref.read(vaultLifecycleApiProvider).scheduleContainerAutoClose(
            vaultUri: container.uri,
            deadlineMillis: null,
          ),
    );
  }

  /// Pauses all per-container inactivity timers while Quick Capture records
  /// to a scratchpad without a single destination vault.
  void pauseAutoCloseTimersForActivity() {
    _autoCloseActivityPauseDepth++;
    if (_autoCloseActivityPauseDepth > 1) return;

    for (final container in state.mounted) {
      _clearAutoCloseDeadlineForActivity(container);
    }
  }

  void resumeAutoCloseTimersAfterActivity() {
    if (_autoCloseActivityPauseDepth == 0) return;
    _autoCloseActivityPauseDepth--;
    if (_autoCloseActivityPauseDepth > 0) return;

    for (final container in state.mounted) {
      if (!_autoClosePauseDepth.containsKey(container.volId)) {
        scheduleAutoClose(container);
      }
    }
  }

  /// Pauses this container's inactivity close timer during video recording.
  /// The timeout starts fresh when the last recording releases the hold.
  void pauseAutoCloseForActivity(int volId) {
    final depth = _autoClosePauseDepth.update(
      volId,
      (current) => current + 1,
      ifAbsent: () => 1,
    );
    if (depth > 1) return;

    MountedContainer? mountedContainer;
    for (final container in state.mounted) {
      if (container.volId == volId) {
        mountedContainer = container;
        break;
      }
    }
    if (mountedContainer != null) {
      _clearAutoCloseDeadlineForActivity(mountedContainer);
    } else {
      _autoCloseTimers.remove(volId)?.cancel();
      _autoCloseScheduledAt.remove(volId);
      final uri = _autoCloseContainerUris[volId];
      if (uri != null) {
        _persistAutoCloseStartedAt(uri, null);
        unawaited(
          ref.read(vaultLifecycleApiProvider).scheduleContainerAutoClose(
                vaultUri: uri,
                deadlineMillis: null,
              ),
        );
      }
    }
  }

  void resumeAutoCloseAfterActivity(int volId) {
    final depth = _autoClosePauseDepth[volId];
    if (depth == null) return;
    if (depth > 1) {
      _autoClosePauseDepth[volId] = depth - 1;
      return;
    }
    _autoClosePauseDepth.remove(volId);

    for (final container in state.mounted) {
      if (container.volId == volId) {
        scheduleAutoClose(container);
        return;
      }
    }
    cancelAutoClose(volId);
  }

  void _scheduleAutoCloseAt(
    MountedContainer container,
    DateTime startedAt, {
    bool retryExpired = false,
  }) {
    if (_isAutoClosePaused(container.volId)) return;
    _autoCloseContainerUris[container.volId] = container.uri;
    final record = state.records[container.uri];
    final mins = record?.autoCloseMins ?? 0;
    if (mins <= 0) {
      // A container that follows the app-wide timeout has no timer of its own,
      // but while the app is in the background it carries the native deadline
      // armed when the app was left; it is withdrawn when the app is back, not
      // by an unrelated reschedule.
      if (_backgroundLockArmed.containsKey(container.volId)) return;
      cancelAutoClose(container.volId);
      return;
    }
    _autoCloseScheduledAt[container.volId] = startedAt;
    _persistAutoCloseStartedAt(container.uri, startedAt);
    final deadline = startedAt.add(Duration(minutes: mins));
    unawaited(
      ref.read(vaultLifecycleApiProvider).scheduleContainerAutoClose(
            vaultUri: container.uri,
            deadlineMillis: deadline.millisecondsSinceEpoch,
          ),
    );
    final remaining = Duration(minutes: mins) - DateTime.now().difference(startedAt);
    if (remaining <= Duration.zero && retryExpired) {
      _armAutoCloseRetry(container);
    } else {
      _armAutoCloseTimer(
        container,
        remaining.isNegative ? Duration.zero : remaining,
      );
    }
  }

  void _armAutoCloseRetry(MountedContainer container) {
    if (_isAutoClosePaused(container.volId)) return;
    _autoCloseTimers[container.volId]?.cancel();
    _autoCloseTimers[container.volId] = Timer(
      const Duration(seconds: 30),
      () => _performAutoCloseLock(container),
    );
  }

  void _armAutoCloseTimer(MountedContainer container, Duration duration) {
    if (_isAutoClosePaused(container.volId)) return;
    _autoCloseTimers[container.volId]?.cancel();
    _autoCloseTimers[container.volId] = Timer(
      duration,
      () => _performAutoCloseLock(container),
    );
  }

  Future<void> _performAutoCloseLock(MountedContainer container) async {
    if (!ref.mounted) return;
    if (_isAutoClosePaused(container.volId)) return;
    // The timer was armed under an earlier setting. If the vault has since
    // been switched to a mode with no timed lock, this must not lock it.
    final currentMins = state.records[container.uri]?.autoCloseMins ?? 0;
    if (currentMins <= 0) {
      VeLog.i(
        _kLogTag,
        '_performAutoCloseLock: volId=${container.volId} no longer has a timed auto-close, cancelling instead of locking',
      );
      cancelAutoClose(container.volId);
      return;
    }
    if (ref.read(sessionLockControllerProvider).isMediaPlaying) {
      VeLog.d(_kLogTag, '_performAutoCloseLock: media is playing, postponing auto-close');
      _armAutoCloseRetry(container);
      return;
    }
    if (!acquireLockGuard(container.volId)) {
      if (ref.mounted) {
        _armAutoCloseRetry(container);
      }
      return;
    }
    try {
      final locked = await ref
          .read(vaultLifecycleApiProvider)
          .lockContainer(container.uri);
      if (locked && ref.mounted) onContainerLocked(container.volId);
      if (!locked && ref.mounted) _armAutoCloseRetry(container);
    } catch (e) {
      VeLog.e(_kLogTag, 'Auto-close lock failed for volId=${container.volId}', e);
      if (ref.mounted) _armAutoCloseRetry(container);
    } finally {
      releaseLockGuard(container.volId);
    }
  }

  void cancelAutoClose(int volId) {
    _backgroundLockArmed.remove(volId);
    _autoCloseTimers[volId]?.cancel();
    _autoCloseTimers.remove(volId);
    _autoCloseScheduledAt.remove(volId);
    final uri = _autoCloseContainerUris.remove(volId);
    if (uri != null) {
      _persistAutoCloseStartedAt(uri, null);
      unawaited(
        ref.read(vaultLifecycleApiProvider).scheduleContainerAutoClose(
              vaultUri: uri,
              deadlineMillis: null,
            ),
      );
    }
  }

  // ---- Native lock for the app-wide timeout, while the app is in the background

  static const String _kBackgroundLockUrisKey = 'background_timed_lock_uris_v1';

  /// The containers that carry the native deadline armed by
  /// [armBackgroundLockDeadlines], by volume id.
  final Map<int, String> _backgroundLockArmed = {};

  /// Arming and cancelling run one after the other: leaving and coming straight
  /// back must not let the cancel overtake the arm and strand a deadline.
  Future<void> _backgroundLockChain = Future<void>.value();

  /// The app was left under an app-wide timeout of [after]: arms a native lock
  /// that long from now for every mounted container that follows that timeout
  /// (see `SessionLockController._armBackgroundTimedLock`). Containers with a
  /// choice of their own keep it: a duration is already a native alarm,
  /// "Immediately" and "Screen Lock Only" are handled elsewhere, and "Never"
  /// means never.
  Future<void> armBackgroundLockDeadlines(Duration after) =>
      _enqueueBackgroundLock(() => _armBackgroundLockDeadlines(after));

  /// The app is back in front: withdraws what [armBackgroundLockDeadlines]
  /// armed, including what an earlier engine armed and persisted (Light mode
  /// releases the UI while the app is away and starts a new one on return).
  Future<void> cancelBackgroundLockDeadlines() =>
      _enqueueBackgroundLock(_cancelBackgroundLockDeadlines);

  Future<void> _enqueueBackgroundLock(Future<void> Function() operation) {
    final next = _backgroundLockChain.then((_) => operation()).catchError((
      Object error,
    ) {
      VeLog.w(_kLogTag, 'Background timed lock bookkeeping failed', error);
    });
    _backgroundLockChain = next;
    return next;
  }

  Future<void> _armBackgroundLockDeadlines(Duration after) async {
    if (!ref.mounted) return;
    final deadlineMillis = DateTime.now().add(after).millisecondsSinceEpoch;
    final api = ref.read(vaultLifecycleApiProvider);
    final uris = <String>{..._backgroundLockArmed.values};
    for (final container in state.mounted) {
      final record = state.records[container.uri];
      if (record?.isExemptFromGlobalLock ?? false) continue;
      _backgroundLockArmed[container.volId] = container.uri;
      _autoCloseContainerUris[container.volId] = container.uri;
      uris.add(container.uri);
      await api.scheduleContainerAutoClose(
        vaultUri: container.uri,
        deadlineMillis: deadlineMillis,
      );
    }
    if (uris.isEmpty) return;
    try {
      await ref
          .read(appSecureStorageProvider)
          .write(key: _kBackgroundLockUrisKey, value: jsonEncode(uris.toList()));
    } catch (e) {
      VeLog.w(_kLogTag, 'Could not persist the background lock list', e);
    }
  }

  Future<void> _cancelBackgroundLockDeadlines() async {
    if (!ref.mounted) return;
    final storage = ref.read(appSecureStorageProvider);
    final uris = <String>{..._backgroundLockArmed.values};
    try {
      final raw = await storage.read(key: _kBackgroundLockUrisKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) uris.addAll(decoded.whereType<String>());
      }
    } catch (e) {
      VeLog.w(_kLogTag, 'Could not read the background lock list', e);
    }
    _backgroundLockArmed.clear();
    if (uris.isEmpty) return;
    final api = ref.read(vaultLifecycleApiProvider);
    for (final uri in uris) {
      // A container that has since been given a timer of its own owns the
      // alarm under that uri.
      if ((state.records[uri]?.autoCloseMins ?? 0) > 0) continue;
      await api.scheduleContainerAutoClose(vaultUri: uri, deadlineMillis: null);
    }
    try {
      await storage.delete(key: _kBackgroundLockUrisKey);
    } catch (e) {
      VeLog.w(_kLogTag, 'Could not clear the background lock list', e);
    }
  }

  void resetAllAutoCloseTimers() {
    for (final container in state.mounted) {
      final record = state.records[container.uri];
      if ((record?.autoCloseMins ?? 0) > 0) {
        scheduleAutoClose(container);
      }
    }
  }

  Future<void> checkAutoCloseTimeouts() async {
    for (final container in List<MountedContainer>.from(state.mounted)) {
      if (_isAutoClosePaused(container.volId)) continue;
      final record = state.records[container.uri];
      final mins = record?.autoCloseMins ?? 0;
      if (mins <= 0) continue;

      var scheduledAt = _autoCloseScheduledAt[container.volId];
      if (scheduledAt == null) {
        scheduledAt = await _readAutoCloseStartedAt(container.uri);
        if (!ref.mounted) return;
        if (scheduledAt == null) {
          scheduleAutoClose(container);
          continue;
        }
        _autoCloseContainerUris[container.volId] = container.uri;
        _autoCloseScheduledAt[container.volId] = scheduledAt;
      }

      final elapsed = DateTime.now().difference(scheduledAt);
      final timeout = Duration(minutes: mins);
      if (elapsed >= timeout) {
        VeLog.i(
          _kLogTag,
          'checkAutoCloseTimeouts: volId=${container.volId} timeout reached '
          '(elapsed=${elapsed.inSeconds}s >= timeout=${timeout.inSeconds}s), locking',
        );
        await _performAutoCloseLock(container);
      } else {
        final remaining = timeout - elapsed;
        VeLog.d(
          _kLogTag,
          'checkAutoCloseTimeouts: volId=${container.volId} has ${remaining.inSeconds}s remaining, rescheduling',
        );
        _armAutoCloseTimer(container, remaining);
      }
    }
  }

  void onUserActivityForContainer(int volId) {
    final idx = state.mounted.indexWhere((c) => c.volId == volId);
    if (idx == -1) return;
    final container = state.mounted[idx];
    final record = state.records[container.uri];
    if ((record?.autoCloseMins ?? 0) > 0) {
      scheduleAutoClose(container);
    }
    ref.read(sessionLockControllerProvider).scheduleAutoLock();
  }

  /// Applies the global app-wide vault-lock policy to active sessions. This
  /// lives on the shared controller so both normal and decoy surfaces enforce
  /// the same configured behavior.
  Future<void> lockAllMountedContainersForAutoLock() async {
    final snapshot = state;
    final mounted = List<MountedContainer>.from(snapshot.mounted);
    VeLog.i(
      _kLogTag,
      'lockAllMountedContainersForAutoLock: locking ${mounted.length} container(s): '
      '${mounted.map((c) => c.volId).toList()}',
    );

    final targets = <MountedContainer>[];
    for (final container in mounted) {
      if (snapshot.records[container.uri]?.isExemptFromGlobalLock == true) {
        VeLog.d(
          _kLogTag,
          'lockAllMountedContainersForAutoLock: volId=${container.volId} exempt, skipping',
        );
        continue;
      }
      targets.add(container);
    }
    await _lockContainersForPolicy(targets);
  }

  /// Locks each of [targets], and asks again (a few times, [_kPolicyLockRetryDelay]
  /// apart) for the ones that could not be locked yet: a refusal, an error, or a
  /// vault whose lock is in the hands of something else at that moment. A vault
  /// is only left mounted by a problem that lasts.
  ///
  /// A retry only goes to the very mount the sweep set out to lock (same volume
  /// id and URI, since ids are recycled). One that was locked, or locked and
  /// opened again, in the meantime is left alone. The pause that running
  /// activities put on the timed auto-close is not consulted, as in the first
  /// pass: a background or screen-off lock does not wait for a transfer, it
  /// waits for the transfer to reach a safe point.
  Future<void> _lockContainersForPolicy(Iterable<MountedContainer> targets) async {
    final lifecycle = ref.read(vaultLifecycleApiProvider);
    var pending = List<MountedContainer>.from(targets);
    for (var round = 0; pending.isNotEmpty && round <= _kPolicyLockRetries; round++) {
      if (round > 0) {
        await Future<void>.delayed(_kPolicyLockRetryDelay);
        if (!ref.mounted) return;
        final current = state.mounted;
        pending = pending
            .where((c) => current.any((m) => m.volId == c.volId && m.uri == c.uri))
            .toList();
      }
      final refused = <MountedContainer>[];
      for (final container in pending) {
        if (!acquireLockGuard(container.volId)) {
          refused.add(container);
          continue;
        }
        try {
          final locked = await lifecycle.lockContainer(container.uri);
          if (locked) {
            if (ref.mounted) onContainerLocked(container.volId);
          } else {
            refused.add(container);
          }
        } catch (e) {
          // One vault that cannot be locked must not leave the others open.
          VeLog.e(_kLogTag, 'Policy lock failed for volId=${container.volId}', e);
          refused.add(container);
        } finally {
          releaseLockGuard(container.volId);
        }
      }
      pending = refused;
    }
    if (pending.isNotEmpty) {
      // Locking quiesces transfers and syncs first, so what is left here is a
      // failure that lasted (a write still in flight, a USB flush the device
      // refused). It is retried at the next trigger (screen-off, return) and
      // can be retried or forced from the vault's own card; say so in the log
      // rather than leaving a vault mounted without a trace.
      VeLog.w(
        _kLogTag,
        'Policy lock gave up after $_kPolicyLockRetries retries; still mounted: '
        '${pending.map((c) => c.volId).join(', ')}',
      );
    }
  }

  /// Applies per-container "Immediately" overrides after a real background
  /// event or screen-off signal.
  Future<void> lockImmediatelyConfiguredContainers() async {
    final snapshot = state;
    final targets = List<MountedContainer>.from(snapshot.mounted).where(
      (container) => snapshot.records[container.uri]?.autoCloseImmediately == true,
    );
    await _lockContainersForPolicy(targets);
  }

  /// Applies per-container "Screen Lock Only" overrides on a genuine
  /// screen-off event, never on ordinary backgrounding.
  Future<void> lockScreenLockOnlyConfiguredContainers() async {
    final snapshot = state;
    final targets = List<MountedContainer>.from(snapshot.mounted).where(
      (container) => snapshot.records[container.uri]?.autoCloseScreenLockOnly == true,
    );
    await _lockContainersForPolicy(targets);
  }

  void onContainerMounted(
    MountedContainer container, {
    ContainerRecord? record,
    DateTime? autoCloseStartedAt,
    bool retryExpiredAutoClose = false,
  }) {
    if (_isAutoClosePaused(container.volId)) {
      _clearAutoCloseDeadlineForActivity(container);
    }
    if (state.mounted.any((c) => c.uri == container.uri)) {
      if (autoCloseStartedAt != null) {
        _scheduleAutoCloseAt(
          container,
          autoCloseStartedAt,
          retryExpired: retryExpiredAutoClose,
        );
      }
      return;
    }

    // Native volume ids are recycled. Clear any prior filesystem answer
    // before this container is exposed to the browser, otherwise a newly
    // mounted exFAT volume can briefly inherit the previous ext/NTFS type
    // and incorrectly show the symbolic-link action.
    VolumeFilesystemRegistry.forget(container.volId);

    final newMounted = List<MountedContainer>.from(state.mounted)
      ..add(container);
    final newRecords = Map<String, ContainerRecord>.from(state.records);
    if (record != null && !newRecords.containsKey(container.uri)) {
      newRecords[container.uri] = record;
    }

    final newOrder = List<String>.from(state.recordsOrder);
    if (!newOrder.contains(container.uri)) newOrder.add(container.uri);

    state = state._copy(
      mounted: List.unmodifiable(newMounted),
      records: Map.unmodifiable(newRecords),
      recordsOrder: List.unmodifiable(newOrder),
    );

    _syncSecureScreen();
    if (autoCloseStartedAt == null) {
      scheduleAutoClose(container);
    } else {
      _scheduleAutoCloseAt(
        container,
        autoCloseStartedAt,
        retryExpired: retryExpiredAutoClose,
      );
    }
    refreshContainerSpace(container.volId);
    unawaited(_recordVolumeFilesystem(container));
    if (record != null) {
      ref.read(containerRepositoryProvider).saveOrder(newOrder);
    }
    // Auto-sync on unlock: returns at once, the sync runs in the background.
    unawaited(ref.read(syncCoordinatorServiceProvider).onVaultUnlocked(container));
  }

  void onVaultForceLocked(int volId) {
    VeLog.i(_kLogTag, 'onVaultForceLocked: received native force-lock event for volId=$volId');
    if (!state.mounted.any((c) => c.volId == volId)) {
      VeLog.d(_kLogTag, 'onVaultForceLocked: volId=$volId not mounted, ignoring');
      return;
    }
    onContainerLocked(volId);
  }

  void onVaultAutomationUnlocked(MountedContainer container) {
    onContainerMounted(container, record: state.records[container.uri]);
  }

  void onUsbContainerDetached(int volId) {
    if (!state.mounted.any((c) => c.volId == volId)) return;
    onContainerLocked(volId);
  }

  Future<void> onHiddenVolumeProtectionTriggered(int volId) async {
    final idx = state.mounted.indexWhere((c) => c.volId == volId);
    if (idx == -1) return;
    final container = state.mounted[idx];
    var locked = false;
    if (acquireLockGuard(volId)) {
      try {
        locked = await ref.read(vaultLifecycleApiProvider).lockContainer(container.uri);
      } catch (e) {
        VeLog.e(_kLogTag, 'Hidden-volume-protection lock failed for volId=$volId', e);
      } finally {
        releaseLockGuard(volId);
      }
    }
    if (locked) onContainerLocked(volId);
  }

  void onUsbContainerReconnected(
    MountedContainer container,
    ContainerRecord migratedRecord,
    String oldUri,
  ) {
    if (state.mounted.any((c) => c.uri == container.uri)) return;

    final newMounted = List<MountedContainer>.from(state.mounted)
      ..add(container);
    final newRecords = Map<String, ContainerRecord>.from(state.records);
    final newOrder = List<String>.from(state.recordsOrder);

    final oldIndex = newOrder.indexOf(oldUri);
    newRecords.remove(oldUri);
    newOrder.remove(oldUri);
    newRecords[container.uri] = migratedRecord;

    if (oldIndex != -1 && oldIndex <= newOrder.length) {
      newOrder.insert(oldIndex, container.uri);
    } else {
      newOrder.add(container.uri);
    }

    state = state._copy(
      mounted: List.unmodifiable(newMounted),
      records: Map.unmodifiable(newRecords),
      recordsOrder: List.unmodifiable(newOrder),
    );

    _syncSecureScreen();
    scheduleAutoClose(container);
    unawaited(_recordVolumeFilesystem(container));
    ref.read(containerRepositoryProvider).saveOrder(newOrder);
    unawaited(ref.read(syncCoordinatorServiceProvider).onVaultUnlocked(container));
  }

  void onContainerLocked(int volId) {
    VeLog.i(
      _kLogTag,
      'onContainerLocked: volId=$volId, currently mounted=${state.mounted.map((c) => c.volId).toList()}',
    );
    cancelAutoClose(volId);
    _autoCloseOffSwept.remove(volId);
    final idx = state.mounted.indexWhere((c) => c.volId == volId);
    if (idx != -1) {
      final container = state.mounted[idx];
      unawaited(
        ref
            .read(appSecureStorageProvider)
            .delete(key: 'temp_pw_${container.uri}')
            .catchError((_) {}),
      );
      unawaited(
        ref
            .read(appSecureStorageProvider)
            .delete(key: tempPimStorageKey(container.uri))
            .catchError((_) {}),
      );
      unawaited(
        ref
            .read(appSecureStorageProvider)
            .delete(key: tempKeyfilesStorageKey(container.uri))
            .catchError((_) {}),
      );
      unawaited(
        ref
            .read(thumbnailCacheServiceProvider)
            .clearAppCache(container)
            .catchError((_) {}),
      );
      MediaAspectRatioCache.clearForUri(container.uri);
      MediaIndexService.forgetForUri(container.uri);
    }
    final clip = ref.read(crossContainerClipboardProvider);
    if (clip.hasItems &&
        (clip.sourceVolId == volId || clip.items.any((i) => i.volId == volId))) {
      ref.read(crossContainerClipboardProvider.notifier).clear();
    }
    unawaited(DesktopTransferService.instance.onVolumeLocked(volId));
    ref.read(fileOperationServiceProvider).clearForVolume(volId);
    FullResImageCache.clear();
    ref.read(vaultEngineEventsProvider).notifyContainerLocked(volId);

    VolumeFilesystemRegistry.forget(volId);
    final newMounted = state.mounted.where((c) => c.volId != volId).toList();
    state = state._copy(mounted: List.unmodifiable(newMounted));
    VeLog.i(
      _kLogTag,
      'onContainerLocked: volId=$volId removed, remaining mounted='
      '${newMounted.map((c) => c.volId).toList()}',
    );
    _syncSecureScreen();
  }

  /// Records which concrete filesystem (FAT/exFAT/NTFS/ext) a freshly
  /// mounted disk-image volume has, so name rules and copy collision checks
  /// can use the real answer instead of the conservative one. Local
  /// storage and the encrypted folder-vault formats have no inner
  /// filesystem to report and are skipped. Any failure leaves the volume
  /// unrecorded, which every consumer treats as "unknown".
  Future<void> _recordVolumeFilesystem(MountedContainer container) async {
    final format = container.format;
    if (container.volId < 0 ||
        format.isCryfs ||
        format.isCryptomator ||
        format.isGocryptfs) {
      return;
    }
    try {
      final info = await ref
          .read(vaultFileIoApiProvider)
          .getVaultInfo(container.uri);
      if (!ref.mounted) return;
      if (!state.mounted.any(
        (c) => c.volId == container.volId && c.uri == container.uri,
      )) {
        return;
      }
      final label = info?['fileSystem'];
      final FilesystemType? type =
          filesystemTypeFromLabel(label is String ? label : null);
      VolumeFilesystemRegistry.record(container.volId, type);
      // The registry is intentionally process-wide, but it is not itself a
      // Riverpod provider. Publish a state revision so menus that depend on
      // supportsVaultSymbolicLinks rebuild after the asynchronous filesystem
      // probe completes (and so exFAT/FAT volumes stay hidden).
      state = state._copy(mounted: List.unmodifiable(state.mounted));
    } catch (e) {
      VeLog.w(
        _kLogTag,
        'Filesystem detection failed for volId=${container.volId}',
        e,
      );
    }
  }

  Future<void> refreshContainerSpace(int volId) async {
    final idx = state.mounted.indexWhere((c) => c.volId == volId);
    if (idx == -1) return;
    final container = state.mounted[idx];
    try {
      final space = await ref
          .read(vaultFileIoApiProvider)
          .getSpaceInfo(container);
      if (space != null &&
          space.length > 1 &&
          space[0] >= 0 &&
          space[1] >= 0 &&
          ref.mounted) {
        final currentIdx = state.mounted.indexWhere((c) => c.volId == volId);
        if (currentIdx != -1) {
          final current = state.mounted[currentIdx];
          if (current.totalSpace == space[0] && current.freeSpace == space[1]) {
            return;
          }
          final newMounted = List<MountedContainer>.from(state.mounted);
          newMounted[currentIdx] = container.copyWith(
            totalSpace: space[0],
            freeSpace: space[1],
          );
          state = state._copy(mounted: List.unmodifiable(newMounted));
        }
      }
    } catch (e) {
      VeLog.w(_kLogTag, 'Free-space refresh failed for volId=$volId', e);
    }
  }

  void handleSwipeToRemove(String uri, ContainerRecord record) {
    final originalIndex = state.recordsOrder.indexOf(uri);
    final animatingOut = Set<String>.from(state.animatingOutUris)..add(uri);

    state = state._copy(
      animatingOutUris: animatingOut,
      recentlyDeletedRecord: record,
      recentlyDeletedUri: uri,
      recentlyDeletedIndex: originalIndex,
      showUndoBar: true,
    );

    _undoTimer?.cancel();
    _undoTimer = Timer(const Duration(seconds: 5), dismissUndo);

    Future.delayed(const Duration(milliseconds: 300), () async {
      await ref.read(containerRepositoryProvider).remove(uri);
      await ref.read(fileManagerToolbarServiceProvider).forgetMusicModeHint(uri);
      if (!ref.mounted) return;

      final newOut = Set<String>.from(state.animatingOutUris)..remove(uri);
      final newRecords = Map<String, ContainerRecord>.from(state.records)
        ..remove(uri);
      final newOrder = List<String>.from(state.recordsOrder)..remove(uri);

      state = state._copy(
        animatingOutUris: newOut,
        records: Map.unmodifiable(newRecords),
        recordsOrder: List.unmodifiable(newOrder),
      );
      await ref.read(containerRepositoryProvider).saveOrder(newOrder);
    });
  }

  /// Removes a vault from the list straight away, with no undo bar. For a vault whose files were just
  /// deleted (app storage): there is nothing left to bring back, so an undo would only restore a dead entry.
  Future<void> removeVaultNow(String uri) async {
    await ref.read(containerRepositoryProvider).remove(uri);
    await ref.read(fileManagerToolbarServiceProvider).forgetMusicModeHint(uri);
    if (!ref.mounted) return;

    final newRecords = Map<String, ContainerRecord>.from(state.records)..remove(uri);
    final newOrder = List<String>.from(state.recordsOrder)..remove(uri);
    state = state._copy(
      records: Map.unmodifiable(newRecords),
      recordsOrder: List.unmodifiable(newOrder),
    );
    await ref.read(containerRepositoryProvider).saveOrder(newOrder);
  }

  /// A vault's files moved (see `VaultRelocationService`): its registration now lives under
  /// [newRecord]`.uri`. Swaps it in at the same place in the list. The repository has already been updated.
  void replaceVaultUri(String oldUri, ContainerRecord newRecord) {
    final newRecords = Map<String, ContainerRecord>.from(state.records)
      ..remove(oldUri)
      ..[newRecord.uri] = newRecord;
    final newOrder = [
      for (final u in state.recordsOrder) u == oldUri ? newRecord.uri : u,
    ];
    state = state._copy(
      records: Map.unmodifiable(newRecords),
      recordsOrder: List.unmodifiable(newOrder),
    );
    _syncSecureScreen();
  }

  void dismissUndo() {
    _undoTimer?.cancel();
    state = state._copy(showUndoBar: false);
    Future.delayed(const Duration(milliseconds: 300), () {
      if (ref.mounted) {
        state = state._copy(clearRecentlyDeleted: true);
      }
    });
  }

  Future<void> handleUndo() async {
    final record = state.recentlyDeletedRecord;
    final uri = state.recentlyDeletedUri;
    final index = state.recentlyDeletedIndex;
    if (record == null || uri == null) return;

    _undoTimer?.cancel();
    state = state._copy(showUndoBar: false);
    await ref.read(containerRepositoryProvider).save(record);
    if (!ref.mounted) return;

    final newRecords = Map<String, ContainerRecord>.from(state.records)
      ..[uri] = record;
    final newIn = Set<String>.from(state.animatingInUris)..add(uri);
    final newOrder = List<String>.from(state.recordsOrder);

    if (index != null && index >= 0 && index <= newOrder.length) {
      newOrder.insert(index, uri);
    } else {
      newOrder.add(uri);
    }

    state = state._copy(
      records: Map.unmodifiable(newRecords),
      animatingInUris: newIn,
      recordsOrder: List.unmodifiable(newOrder),
    );
    await ref.read(containerRepositoryProvider).saveOrder(newOrder);

    Future.delayed(const Duration(milliseconds: 300), () {
      if (ref.mounted) {
        final clearedIn = Set<String>.from(state.animatingInUris)..remove(uri);
        state = state._copy(
          animatingInUris: clearedIn,
          clearRecentlyDeleted: true,
        );
      }
    });
  }

  Future<void> handleReorder(int oldIndex, int newIndex) async {
    if (state.appSettings.containerSortMode != ContainerSortMode.manual) return;
    final items = getDisplayItems();
    if (oldIndex < 0 ||
        oldIndex >= items.length ||
        newIndex < 0 ||
        newIndex >= items.length) {
      return;
    }
    final movedItem = items.removeAt(oldIndex);
    items.insert(newIndex, movedItem);

    final newOrder = items.map((item) => item.uri).toList();
    state = state._copy(recordsOrder: List.unmodifiable(newOrder));
    await ref.read(containerRepositoryProvider).saveOrder(newOrder);
  }

  void setActionInFlight(bool inFlight) =>
      state = state._copy(actionInFlight: inFlight);

  Future<void> updateContainerRecord(String uri, ContainerRecord record) async {
    final newRecords = Map<String, ContainerRecord>.from(state.records)
      ..[uri] = record;
    state = state._copy(records: Map.unmodifiable(newRecords));
    _syncSecureScreen();

    final idx = state.mounted.indexWhere((m) => m.uri == uri);
    if (idx != -1) {
      final oldContainer = state.mounted[idx];
      final newName = record.label.isNotEmpty
          ? record.label
          : record.uri.split('/').last;
      final newContainer = oldContainer.copyWith(displayName: newName);

      final newMounted = List<MountedContainer>.from(state.mounted)
        ..[idx] = newContainer;
      state = state._copy(mounted: List.unmodifiable(newMounted));

      await ref
          .read(vaultLifecycleApiProvider)
          .updateContainerSettings(
            uri,
            newName,
            record.documentProvider,
            mountTarget: record.desktopMountTarget,
          );
      scheduleAutoClose(newContainer);
    }
  }

  DateTime _dateAddedProxy(String uri) {
    final idx = state.recordsOrder.indexOf(uri);
    if (idx != -1) return DateTime.fromMillisecondsSinceEpoch(idx * 1000);
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  List<VaultListItem> getDisplayItems() {
    final byUri = <String, VaultListItem>{
      for (final c in state.mounted)
        c.uri: MountedVaultItem(c, sortDate: _dateAddedProxy(c.uri)),
      for (final entry in state.records.entries)
        if (!state.mounted.any((m) => m.uri == entry.key))
          entry.key: LockedVaultItem(
            entry.value,
            sortDate: _dateAddedProxy(entry.key),
          ),
    };

    final ordered = <VaultListItem>[
      for (final uri in state.recordsOrder)
        if (byUri[uri] != null) byUri[uri]!,
    ];
    for (final entry in byUri.entries) {
      if (!state.recordsOrder.contains(entry.key)) ordered.add(entry.value);
    }
    return _applySortMode(ordered);
  }

  List<VaultListItem> _applySortMode(List<VaultListItem> items) {
    final sorted = List<VaultListItem>.from(items);
    switch (state.appSettings.containerSortMode) {
      case ContainerSortMode.manual:
        return items;
      case ContainerSortMode.unlockStatus:
        sorted.sort((a, b) {
          if (a.isMounted == b.isMounted) return 0;
          return a.isMounted ? -1 : 1;
        });
        return sorted;
      case ContainerSortMode.nameAZ:
        sorted.sort(
          (a, b) => naturalCompare(a.name.toLowerCase(), b.name.toLowerCase()),
        );
        return sorted;
      case ContainerSortMode.nameZA:
        sorted.sort(
          (a, b) => naturalCompare(b.name.toLowerCase(), a.name.toLowerCase()),
        );
        return sorted;
      case ContainerSortMode.newest:
        sorted.sort((a, b) => b.sortDate.compareTo(a.sortDate));
        return sorted;
      case ContainerSortMode.oldest:
        sorted.sort((a, b) => a.sortDate.compareTo(b.sortDate));
        return sorted;
    }
  }
}