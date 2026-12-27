import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/services/session_lock_hooks.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/services/app_secure_storage.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/container_auto_lock_policy.dart' show appWideAutoLockTimeout, isAppWideAutoLockImmediate;

export 'package:vaultexplorer/core/services/session_lock_hooks.dart' show ExternalHandoff;

part 'session_lock_controller.g.dart';

const _kLogTag = 'SessionLockController';
const _kPausedAtStorageKey = 'session_lock_paused_at_v1';

/// How long the person may spend in a chooser before an unanswered
/// [ExternalHandoff.chooser] lapses.
const Duration kExternalHandoffChooserGrace = Duration(minutes: 3);

/// From a launch known to be under way (a direct launch, or an app just picked
/// in a chooser) to this app actually being left. Generous for a slow cold
/// start of the other app.
const Duration kExternalHandoffLaunchGrace = Duration(seconds: 60);

/// When the app is left with a chooser still unanswered: how long to wait for
/// the report of the picked app before concluding the person went home
/// without choosing one. The report is sent by the system the moment an app is
/// picked, so it normally precedes or accompanies the departure; this covers
/// the other order.
const Duration kExternalHandoffPickWait = Duration(seconds: 3);

/// How long the person may be away in an app this one handed a file to and
/// still come back to what is set to "Immediately" unlocked.
const Duration kExternalHandoffReturnGrace = Duration(minutes: 5);

@Riverpod(keepAlive: true)
SessionLockController sessionLockController(Ref ref) {
  final secureStorage = ref.read(appSecureStorageProvider);
  final controller = SessionLockController(
    readPausedAt: () async {
      final raw = await secureStorage.read(key: _kPausedAtStorageKey);
      final milliseconds = int.tryParse(raw ?? '');
      if (milliseconds == null) return null;
      return DateTime.fromMillisecondsSinceEpoch(milliseconds);
    },
    writePausedAt: (pausedAt) => secureStorage.write(
      key: _kPausedAtStorageKey,
      value: pausedAt?.millisecondsSinceEpoch.toString(),
    ),
  );
  ref.onDispose(controller.dispose);
  return controller;
}

bool _defaultLocksOnLeave() => PlatformFeatures.isAndroid;

/// Arms and fires two independent auto-lock timers, plus two direct actions:
///
/// - **App lock** ([performAppLock]) re-shows `LockGateScreen` via
///   [_enforceAppLock]. Cheap to reverse -- mounted containers are left
///   alone, so re-entry is just a password/PIN/pattern/biometric check.
///   Gated by [AppSettings.masterLockActive] (a password, PIN or pattern must
///   actually be set) plus its own timing settings, [AppSettings.appLockAfterMins]
///   (inactivity) and [AppSettings.lockAppOnScreenLock] (screen-off).
///   [AppSettings.appLockScreenLockOnly] switches this from an inactivity
///   timer to reacting only to a genuine screen-off signal (ignoring plain
///   backgrounding, and independent of [AppSettings.lockAppOnScreenLock]) --
///   see [handleScreenOff]/[handleAppLifecycleState]'s use of it.
/// - **Vault lock** ([performVaultLock]) unmounts every open container via
///   [_lockAllMountedContainers]. Expensive to reverse -- the user has to
///   re-decrypt. Gated by its own [AppSettings.autoLockMins] (inactivity)
///   and [AppSettings.lockContainersOnScreenLock] (screen-off).
///   [AppSettings.autoLockScreenLockOnly] switches this from an inactivity
///   timer to reacting only to a genuine screen-off signal -- see
///   [handleScreenOff]/[handleAppLifecycleState]'s use of it. The inactivity
///   timer is a Dart timer that runs while the app is in front; when the app
///   is left on Android a native deadline of the same length takes over
///   ([_armBackgroundTimedLock]), so a vault that is not being used locks after
///   [AppSettings.autoLockMins] whether or not the person ever comes back.
/// - **Immediate overrides** ([_lockImmediateOverrides]) unmounts only the
///   containers explicitly configured to "Immediately"
///   (`ContainerRecord.autoCloseImmediately`), on every real screen-off or
///   backgrounding event, regardless of either toggle above -- a stronger,
///   per-container choice that isn't gated by the app-wide vault-lock
///   settings any more than an explicit per-container duration is.
///   On Android the lock happens the moment the app is *left*
///   ([_lockOnLeave]), not only when it is next entered: "only open while
///   I am in the app" is what the option promises, and anything another
///   app could still read in between -- a document provider -- would
///   defeat it. A deliberate hand-off ([markExternalHandoff]) holds that
///   back until the person is back. The app-wide "Immediately" (a zero
///   timer, which is also the out-of-the-box default) does the same for
///   the containers that follow it ([isAppWideAutoLockImmediate]): the app
///   is a sandbox, so when it is not being used it keeps nothing open.
/// - **Screen-lock-only overrides** ([_lockScreenLockOnlyOverrides])
///   unmounts only the containers explicitly configured to "Screen Lock
///   Only" (`ContainerRecord.autoCloseScreenLockOnly`), but ONLY on a
///   genuine screen-off signal ([handleScreenOff]) -- deliberately never on
///   mere backgrounding ([handleAppLifecycleState]'s resumed branch), which
///   is exactly the case this mode exists to ignore.
///
/// The two timers are independent on purpose: a container can keep running
/// while the app still asks for the master password again, or the app gate
/// can stay open while containers unmount on their own shorter timeout.
class SessionLockController implements SessionLockHooks {
  AppSettings Function()? _settings;
  Future<void> Function()? _lockAllMountedContainers;
  Future<void> Function()? _lockImmediateOverrideContainers;
  Future<void> Function()? _lockScreenLockOnlyContainers;
  void Function()? _enforceAppLock;

  /// Asked before the app gate is armed: true means "the person deliberately
  /// kept the vault in front, do not lock the app now". Only Mask Mode's
  /// "Hide vault after leaving" window answers true (see `MainShell`).
  bool Function()? _holdAppLock;
  DateTime Function() _now;
  final Future<DateTime?> Function()? _readPausedAt;
  final Future<void> Function(DateTime? pausedAt)? _writePausedAt;

  Timer? _vaultLockTimer;
  Timer? _appLockTimer;
  DateTime? _pausedAt;

  /// When the app gate was last passed ([notifyAppUnlocked]). A background
  /// period that began before this has already been answered for by the gate
  /// -- see the resumed branch of [handleAppLifecycleState].
  DateTime? _appUnlockedAt;
  bool _isAppLocked = false;
  bool _appLockedOnScreenOff = false;
  bool _vaultLockedOnScreenOff = false;
   bool _isMediaPlaying = false;
  bool _ignoreBackgroundUntilResume = false;
  int _suppressLockDepth = 0;

  /// Whether leaving the app locks "Immediately" containers on the spot (see
  /// [_lockOnLeave]). Android only by default; see [configure].
  bool Function() _locksOnLeave = _defaultLocksOnLeave;

  /// Arms, natively, a lock for the containers that follow the app-wide timeout
  /// in minutes, to fire that long after the app was left; see
  /// [_armBackgroundTimedLock]. Set by [configure].
  Future<void> Function(Duration after)? _armBackgroundTimedLockCallback;

  /// Cancels what [_armBackgroundTimedLockCallback] armed. Set by [configure].
  Future<void> Function()? _cancelBackgroundTimedLockCallback;

  /// The deadline may be armed: this departure armed it, or this is the first
  /// time the app is in front since the engine started, and an earlier engine
  /// (Light mode releases the UI while the app is away) could have left one
  /// behind.
  bool _backgroundTimedLockMayBeArmed = true;

  /// The current departure already armed (or declined to arm) the deadline.
  bool _backgroundTimedLockHandled = false;

  /// The lock-on-leave step has already run (or been deliberately skipped)
  /// for the background period in progress: `hidden` and `paused` both
  /// arrive for one departure. Reset when the app comes back.
  bool _leaveLockHandled = false;

  /// When a hand-off was last announced ([markExternalHandoff] or the app
  /// being picked) and not yet used up by a departure or cleared.
  DateTime? _externalHandoffMarkedAt;

  /// The announced hand-off is a chooser nobody has picked from yet.
  bool _externalHandoffAwaitingPick = false;

  /// The app was left while a chooser was still unanswered; the lock waits for
  /// the pick report (see [kExternalHandoffPickWait]).
  bool _departedAwaitingPick = false;

  /// The current absence is a hand-off: coming back within
  /// [kExternalHandoffReturnGrace] does not lock what is set to "Immediately".
  bool _awayOnHandoff = false;
  Timer? _pickWaitTimer;
  int _vaultAutoLockPauseDepth = 0;

  /// When the last [pauseVaultAutoLock] hold was released while the app was
  /// in the background (e.g. a recording stopped from its notification).
  /// The vault was in use right up to that moment, so the timed vault lock
  /// measures its "time away" from here instead of from when the app was
  /// backgrounded -- see the resumed branch of [handleAppLifecycleState].
  DateTime? _vaultAutoLockReleasedAt;

  bool get isAppLocked => _isAppLocked;
  bool get isMediaPlaying => _isMediaPlaying;
  bool get isLockSuppressed => _suppressLockDepth > 0;
  bool get isVaultAutoLockPaused => _vaultAutoLockPauseDepth > 0;

  /// Holds off every *automatic* vault lock while a recording (video or
  /// audio) is in progress, so nothing unmounts the vault under it and forces
  /// the recording to stop. While at least one hold is active:
  ///
  /// - the inactivity timer is cancelled and not re-armed;
  /// - [performVaultLock] does nothing, which covers the "away for longer
  ///   than [AppSettings.autoLockMins]" check on return from the background,
  ///   "Immediately" (`autoLockMins == 0`) and screen-off locking;
  /// - the per-container "Immediately" and "Screen Lock Only" overrides
  ///   ([_lockImmediateOverrides], [_lockScreenLockOnlyOverrides]) do nothing.
  ///
  /// A trigger skipped this way is dropped, not replayed once the recording
  /// ends: the inactivity timer starts fresh and any later trigger applies as
  /// usual. Not affected: the app-lock gate (it leaves mounted containers,
  /// and so the recording, alone) and explicit user actions such as tapping
  /// Lock, which still stop and save the recording through
  /// `ActiveRecordingRegistry`.
  ///
  /// Calls nest: automatic locking resumes only once every hold has been
  /// released.
  void pauseVaultAutoLock() {
    _vaultAutoLockPauseDepth++;
    if (_vaultAutoLockPauseDepth == 1) {
      VeLog.d(_kLogTag, 'pauseVaultAutoLock: cancelling vault inactivity timer');
      _vaultLockTimer?.cancel();
      _vaultLockTimer = null;
    }
  }

  void resumeVaultAutoLock() {
    if (_vaultAutoLockPauseDepth == 0) return;
    _vaultAutoLockPauseDepth--;
    if (_vaultAutoLockPauseDepth == 0) {
      // Released while the app is backgrounded: the idle clock starts now, not
      // when the app left the foreground (which was during the recording).
      if (_pausedAt != null) _vaultAutoLockReleasedAt = _now();
      VeLog.d(_kLogTag, 'resumeVaultAutoLock: rearming vault inactivity timer');
      _scheduleVaultLockTimer();
    }
  }

  /// Temporarily suppresses auto-lock for modal operations like the system file picker.
  void suppressLock() {
    _suppressLockDepth++;
    VeLog.d(_kLogTag, 'suppressLock: depth=$_suppressLockDepth');
  }

  void unsuppressLock() {
    if (_suppressLockDepth > 0) {
      _suppressLockDepth--;
      VeLog.d(_kLogTag, 'unsuppressLock: depth=$_suppressLockDepth');
    }
    if (_suppressLockDepth == 0) {
      _pausedAt = null;
      _persistPausedAt(null);
    }
  }

  /// Runs an asynchronous operation (e.g. system file picker) while suppressing auto-lock.
  @override
  Future<T> withLockSuppression<T>(Future<T> Function() action) async {
    suppressLock();
    try {
      return await action();
    } finally {
      unsuppressLock();
    }
  }

  /// Declares that the app is about to hand a file from an unlocked vault to
  /// another app that will read it while this one is in the background (open
  /// with, share, install).
  ///
  /// A container set to "Immediately" is locked the moment the app is left
  /// ([_lockOnLeave]), which would pull the file out from under the other
  /// app. After this call the next departure is let through instead. The
  /// container stays open if the person is back within
  /// [kExternalHandoffReturnGrace]; it is locked if they return later, or
  /// when the screen turns off.
  ///
  /// With [viaChooser] the system chooser is about to be shown and no app is
  /// known yet: the hold is only taken for real once the pick is reported
  /// ([confirmExternalHandoffPick]). Going home from the chooser without
  /// picking therefore locks (a moment after leaving, see
  /// [kExternalHandoffPickWait]) instead of being waved through.
  ///
  /// The mark is used up by the departure it excused. It is dropped if the app
  /// returns first (a chooser that was cancelled), if the launch did not start
  /// ([clearExternalHandoff]), or once the grace for its kind has passed
  /// ([kExternalHandoffChooserGrace], [kExternalHandoffLaunchGrace]).
  void markExternalHandoff({bool viaChooser = false}) {
    _externalHandoffMarkedAt = _now();
    _externalHandoffAwaitingPick = viaChooser;
    VeLog.d(
      _kLogTag,
      'markExternalHandoff: viaChooser=$viaChooser, next departure will not lock on leave',
    );
  }

  /// The system chooser reported the app the person picked: a launch is under
  /// way now. Turns an unanswered chooser mark into a firm one, or, if the app
  /// was already left in the meantime, lets the pending lock-on-leave stand
  /// down.
  @override
  void confirmExternalHandoffPick() {
    if (_departedAwaitingPick) {
      _departedAwaitingPick = false;
      _pickWaitTimer?.cancel();
      _pickWaitTimer = null;
      _awayOnHandoff = true;
      VeLog.i(_kLogTag, 'confirmExternalHandoffPick: app picked after leaving, lock-on-leave skipped');
      return;
    }
    if (_externalHandoffMarkedAt != null && _externalHandoffAwaitingPick) {
      _externalHandoffAwaitingPick = false;
      _externalHandoffMarkedAt = _now();
      VeLog.d(_kLogTag, 'confirmExternalHandoffPick: app picked, launch under way');
    }
  }

  /// Withdraws a [markExternalHandoff] whose launch did not start another
  /// app, so the person's next ordinary departure still locks on leave.
  void clearExternalHandoff() {
    final had = _externalHandoffMarkedAt != null;
    _externalHandoffMarkedAt = null;
    _externalHandoffAwaitingPick = false;
    if (had) VeLog.d(_kLogTag, 'clearExternalHandoff: launch did not start, mark dropped');
  }

  /// The single callback `VaultFileIoApi` reports its launches to.
  @override
  void reportExternalHandoff(ExternalHandoff event) {
    switch (event) {
      case ExternalHandoff.direct:
        markExternalHandoff();
      case ExternalHandoff.chooser:
        markExternalHandoff(viaChooser: true);
      case ExternalHandoff.withdrawn:
        clearExternalHandoff();
    }
  }

  /// Suppresses inactivity timers while media is actively playing -- in the
  /// foreground, or in the background (background playback keeps going with
  /// the app minimized or the screen off). See also the resumed branch of
  /// [handleAppLifecycleState], which treats playback that is still running
  /// on return as activity rather than as time spent away.
  void setMediaPlaying(bool isPlaying) {
    if (_isMediaPlaying == isPlaying) return;
    _isMediaPlaying = isPlaying;
    VeLog.d(_kLogTag, 'setMediaPlaying: isPlaying=$isPlaying');
    if (isPlaying) {
      _cancelTimers();
    } else {
      scheduleAutoLock();
    }
  }

  SessionLockController({
    DateTime Function()? now,
    this._readPausedAt,
    this._writePausedAt,
  }) : _now = now ?? DateTime.now;

  void configure({
    required AppSettings Function() settings,
    required Future<void> Function() lockAllMountedContainers,
    required void Function() enforceAppLock,
    bool Function()? holdAppLock,
    Future<void> Function()? lockImmediateOverrideContainers,
    Future<void> Function()? lockScreenLockOnlyContainers,
    DateTime Function()? now,
    bool Function()? locksOnLeave,
    Future<void> Function(Duration after)? armBackgroundTimedLock,
    Future<void> Function()? cancelBackgroundTimedLock,
  }) {
    _settings = settings;
    if (locksOnLeave != null) _locksOnLeave = locksOnLeave;
    if (armBackgroundTimedLock != null) {
      _armBackgroundTimedLockCallback = armBackgroundTimedLock;
    }
    if (cancelBackgroundTimedLock != null) {
      _cancelBackgroundTimedLockCallback = cancelBackgroundTimedLock;
    }
    _lockAllMountedContainers = lockAllMountedContainers;
    _lockImmediateOverrideContainers = lockImmediateOverrideContainers;
    _lockScreenLockOnlyContainers = lockScreenLockOnlyContainers;
    _enforceAppLock = enforceAppLock;
    _holdAppLock = holdAppLock;
    if (now != null) _now = now;
  }

  void dispose() {
    _cancelTimers();
    _pickWaitTimer?.cancel();
    _pickWaitTimer = null;
  }

  void _cancelTimers() {
    _vaultLockTimer?.cancel();
    _vaultLockTimer = null;
    _appLockTimer?.cancel();
    _appLockTimer = null;
  }

  bool _hasMasterLock(AppSettings settings) => settings.masterLockActive;

  /// Locks any mounted container explicitly configured to "Immediately"
  /// (`ContainerRecord.autoCloseImmediately`), regardless of
  /// [AppSettings.lockContainersOnScreenLock] or [AppSettings.autoLockMins]
  /// -- like an explicit per-container duration, this is a stronger choice
  /// than the app-wide default and isn't gated by it. Deliberately separate
  /// from [performVaultLock]/[_lockAllMountedContainers] (the app-wide
  /// sweep already skips these containers -- see
  /// [ContainerRecord.isExemptFromGlobalLock]) and from the per-container
  /// inactivity timer (`VaultDashboardController.scheduleAutoClose`, which
  /// also skips them): a 0-minute foreground idle timer would re-lock the
  /// container almost instantly after every tap, since that timer re-arms
  /// on every interaction app-wide. Only called from real
  /// backgrounding/screen-off signals below, never from foreground activity.
  void _lockImmediateOverrides() {
    if (_lockImmediateOverrideContainers == null) return;
    if (isVaultAutoLockPaused) {
      VeLog.d(_kLogTag, '_lockImmediateOverrides: recording active, skipping');
      return;
    }
    VeLog.i(_kLogTag, '_lockImmediateOverrides: locking any Immediately-configured containers');
    unawaited(_lockImmediateOverrideContainers!.call());
  }

  /// The app was just left (`hidden`/`paused`): locks what is set to
  /// "Immediately" right away instead of waiting for the person to come back
  /// (see [_lockOnLeaveNow]).
  ///
  /// Only where [_locksOnLeave] says so (Android): a desktop window being
  /// minimised is not the app being left in this sense.
  ///
  /// Skipped, like every other automatic lock, while a recording holds the
  /// vault ([isVaultAutoLockPaused], inside [_lockImmediateOverrides] and
  /// [performVaultLock]) or lock is suppressed for a picker (the caller never
  /// gets here then). Also skipped for a departure that [markExternalHandoff]
  /// announced; the resumed branch of [handleAppLifecycleState] then locks
  /// only a return later than [kExternalHandoffReturnGrace].
  void _lockOnLeave() {
    if (_leaveLockHandled) return;
    _leaveLockHandled = true;
    if (!_locksOnLeave()) return;

    // Consumed by this departure whatever happens next.
    final markedAt = _externalHandoffMarkedAt;
    final awaitingPick = _externalHandoffAwaitingPick;
    _externalHandoffMarkedAt = null;
    _externalHandoffAwaitingPick = false;

    if (markedAt != null) {
      final grace = awaitingPick ? kExternalHandoffChooserGrace : kExternalHandoffLaunchGrace;
      if (_now().difference(markedAt) <= grace) {
        if (!awaitingPick) {
          _awayOnHandoff = true;
          VeLog.i(
            _kLogTag,
            '_lockOnLeave: hand-off to another app in progress, not locking on leave',
          );
          return;
        }
        // The chooser is still open as far as we know: the person either
        // picked an app (the system's report is on its way) or went home
        // without picking. Wait a moment for the report before deciding.
        _departedAwaitingPick = true;
        _pickWaitTimer?.cancel();
        _pickWaitTimer = Timer(kExternalHandoffPickWait, _onPickWaitOver);
        VeLog.i(_kLogTag, '_lockOnLeave: left with a chooser unanswered, waiting for the pick report');
        return;
      }
    }
    _lockOnLeaveNow();
  }

  /// The two things that lock when the app is left: the containers with their
  /// own "Immediately", and -- when the app-wide lock is "Immediately" (a zero
  /// timer, also the default) -- every container that follows it. The app-wide
  /// sweep skips containers with a choice of their own, so nothing is locked
  /// twice.
  void _lockOnLeaveNow() {
    _lockImmediateOverrides();
    final settings = _settings?.call();
    if (settings != null && isAppWideAutoLockImmediate(settings)) {
      unawaited(performVaultLock());
    }
  }

  /// The app was just left: for the containers that follow an app-wide timeout
  /// in minutes, arms a native lock to fire that long from now.
  ///
  /// The app-wide timeout is an inactivity timer in the foreground, a Dart
  /// timer that is cancelled the moment the app goes to the background, so on
  /// its own it only ever acts when the person comes back or the screen turns
  /// off. A vault that is no longer in use would stay open for as long as the
  /// phone sat there with the screen on. The native deadline closes that gap:
  /// the keep-alive service locks the vault when it passes, with or without a
  /// Flutter engine, and holds off while a transfer, a playback or a recording
  /// is using it. It is cancelled when the person is back
  /// ([_cancelBackgroundTimedLock]).
  ///
  /// Armed for every departure that gets this far, hand-offs included: unlike
  /// "Immediately", a timeout is a bound on how long the vault may sit unused,
  /// and a file opened elsewhere does not change that. Android only, like
  /// [_lockOnLeave], since the alarm is native.
  void _armBackgroundTimedLock() {
    if (_backgroundTimedLockHandled) return;
    _backgroundTimedLockHandled = true;
    final arm = _armBackgroundTimedLockCallback;
    final settings = _settings?.call();
    if (arm == null || settings == null || !_locksOnLeave()) return;
    final timeout = appWideAutoLockTimeout(settings);
    if (timeout == null) return;
    _backgroundTimedLockMayBeArmed = true;
    VeLog.i(_kLogTag, '_armBackgroundTimedLock: native lock in ${timeout.inMinutes}m unless the app is back first');
    unawaited(arm(timeout));
  }

  /// The app is in front again: whatever [_armBackgroundTimedLock] armed is no
  /// longer wanted. Also runs on the first return after the engine started, as
  /// an earlier engine may have armed something that outlived it.
  void _cancelBackgroundTimedLock() {
    _backgroundTimedLockHandled = false;
    if (!_backgroundTimedLockMayBeArmed) return;
    _backgroundTimedLockMayBeArmed = false;
    final cancel = _cancelBackgroundTimedLockCallback;
    if (cancel == null) return;
    VeLog.d(_kLogTag, '_cancelBackgroundTimedLock: app is back, cancelling the native lock');
    unawaited(cancel());
  }

  /// No app was reported picked within [kExternalHandoffPickWait] of leaving
  /// with a chooser open: nothing was handed off, so lock now.
  void _onPickWaitOver() {
    _pickWaitTimer = null;
    if (!_departedAwaitingPick) return;
    _departedAwaitingPick = false;
    if (_pausedAt == null || _ignoreBackgroundUntilResume || isLockSuppressed) return;
    VeLog.i(_kLogTag, '_onPickWaitOver: no app was picked, locking what is set to Immediately');
    _lockOnLeaveNow();
  }

  /// Locks any mounted container explicitly configured to "Screen Lock
  /// Only" (`ContainerRecord.autoCloseScreenLockOnly`), regardless of
  /// [AppSettings.lockContainersOnScreenLock] -- same reasoning as
  /// [_lockImmediateOverrides]: a stronger, per-container choice that isn't
  /// gated by the app-wide toggle. Unlike [_lockImmediateOverrides],
  /// deliberately only ever called from [handleScreenOff] below, never from
  /// [handleAppLifecycleState]'s resumed-after-backgrounding branch -- a
  /// container in this mode must NOT lock just because the app was
  /// backgrounded (switching to another app while the screen stayed on);
  /// only a genuine screen-off signal should trigger it. Also deliberately
  /// separate from the per-container inactivity timer
  /// (`VaultDashboardController.scheduleAutoClose`), for the same reason
  /// [_lockImmediateOverrides] is: there's no inactivity duration in this
  /// mode at all, foreground or otherwise.
  void _lockScreenLockOnlyOverrides() {
    if (_lockScreenLockOnlyContainers == null) return;
    if (isVaultAutoLockPaused) {
      VeLog.d(_kLogTag, '_lockScreenLockOnlyOverrides: recording active, skipping');
      return;
    }
    VeLog.i(_kLogTag, '_lockScreenLockOnlyOverrides: locking any Screen-Lock-Only containers');
    unawaited(_lockScreenLockOnlyContainers!.call());
  }

  /// Re-arms both inactivity timers from current settings, measured from
  /// now. Called on every user interaction (pointer-down on the dashboard)
  /// and after data loads, so idle time resets on real activity.
 void scheduleAutoLock() {
    if (_isMediaPlaying) return;
    _scheduleVaultLockTimer();
    _scheduleAppLockTimer();
  }

  void _scheduleVaultLockTimer() {
    if (_settings == null || _isMediaPlaying || isVaultAutoLockPaused) return;
    _vaultLockTimer?.cancel();
    final settings = _settings!();
    final mins = settings.autoLockMins;

    if (!settings.lockContainersOnScreenLock || settings.autoLockScreenLockOnly || mins <= 0) {
      VeLog.d(
        _kLogTag,
        '_scheduleVaultLockTimer: skipped '
        '(lockContainersOnScreenLock=${settings.lockContainersOnScreenLock}, '
        'autoLockScreenLockOnly=${settings.autoLockScreenLockOnly}, autoLockMins=$mins)',
      );
      return;
    }

    VeLog.d(_kLogTag, '_scheduleVaultLockTimer: arming timer for ${mins}m');
    _vaultLockTimer = Timer(
      Duration(minutes: mins),
      () {
        VeLog.i(_kLogTag, '_scheduleVaultLockTimer: timer fired after ${mins}m -> performVaultLock');
        performVaultLock();
      },
    );
  }

  void _scheduleAppLockTimer() {
    if (_settings == null || _isMediaPlaying) return;
    _appLockTimer?.cancel();
    final settings = _settings!();
    final hasMasterLock = _hasMasterLock(settings);
    final mins = settings.appLockAfterMins;

    if (!hasMasterLock || settings.appLockScreenLockOnly || mins <= 0) {
      VeLog.d(
        _kLogTag,
        '_scheduleAppLockTimer: skipped '
        '(hasMasterLock=$hasMasterLock, '
        'appLockScreenLockOnly=${settings.appLockScreenLockOnly}, appLockAfterMins=$mins)',
      );
      return;
    }

    VeLog.d(_kLogTag, '_scheduleAppLockTimer: arming timer for ${mins}m');
    _appLockTimer = Timer(
      Duration(minutes: mins),
      () {
        VeLog.i(_kLogTag, '_scheduleAppLockTimer: timer fired after ${mins}m -> performAppLock');
        performAppLock();
      },
    );
  }

  /// Unmounts every open container. Independent of [performAppLock] -- does
  /// not touch `LockGateScreen`. Does nothing while a recording holds
  /// [pauseVaultAutoLock]; every automatic trigger (inactivity timer, return
  /// from the background, screen-off) funnels through here.
  Future<void> performVaultLock() async {
    if (_settings == null) return;
    if (isVaultAutoLockPaused) {
      VeLog.i(_kLogTag, 'performVaultLock: recording active, skipping vault lock');
      return;
    }
    VeLog.i(_kLogTag, 'performVaultLock: invoking lockAllMountedContainers()');
    await _lockAllMountedContainers?.call();
  }

  /// Re-shows `LockGateScreen`, if a master password is actually configured.
  /// Independent of [performVaultLock] -- does not touch mounted containers.
 /// Called when the user successfully authenticates and dismisses the lock gate.
  /// Called when the user successfully authenticates and enters the dashboard.
  void notifyAppUnlocked({bool preserveBackgroundState = false}) {
    VeLog.i(_kLogTag, 'notifyAppUnlocked: app gate unlocked, resetting lock state');
    _isAppLocked = false;
    _appUnlockedAt = _now();
    if (!preserveBackgroundState) {
      _pausedAt = null;
      _persistPausedAt(null);
    }
    _appLockedOnScreenOff = false;
    scheduleAutoLock();
  }

  /// Clears elapsed background state when the Activity is intentionally
  /// closed to switch between normal and decoy identities. That transition
  /// is not user absence and must not trigger auto-lock in the next identity.
  Future<void> prepareForModeSwitchExit() async {
    _pausedAt = null;
    _ignoreBackgroundUntilResume = true;
    try {
      await _writePausedAt?.call(null);
    } catch (e) {
      VeLog.w(_kLogTag, 'Failed to clear background timestamp for mode switch', e);
    }
  }

  /// Retains a background event received while a mode-specific screen is
  /// still loading its settings and lock callbacks.
  void recordBackgroundedAt(DateTime pausedAt) {
    _pausedAt ??= pausedAt;
    _persistPausedAt(_pausedAt);
  }

  /// Applies a background interval saved by a previous Flutter engine. This
  /// covers app/task recreation, where an in-memory lifecycle timestamp is
  /// lost but native vault sessions can still be mounted.
  Future<void> resumeFromPersistedBackgroundState({
    bool evaluateAppLock = true,
  }) async {
    if (_settings == null) return;
    if (_pausedAt == null && _readPausedAt != null) {
      try {
        final restored = await _readPausedAt.call();
        // A new pause may have arrived while storage was being read. Keep it.
        _pausedAt ??= restored;
      } catch (e) {
        VeLog.w(_kLogTag, 'Failed to restore background timestamp', e);
      }
    }
    if (_pausedAt == null) return;
    handleAppLifecycleState(
      AppLifecycleState.resumed,
      evaluateAppLock: evaluateAppLock,
    );
  }

  void _persistPausedAt(DateTime? pausedAt) {
    final write = _writePausedAt;
    if (write == null) return;
    unawaited(
      write(pausedAt).catchError((Object error) {
        VeLog.w(_kLogTag, 'Failed to persist background timestamp', error);
      }),
    );
  }

  /// [ignoreHold] skips the [configure] `holdAppLock` question: the screen
  /// turning off always locks, whatever the person asked to keep in front.
  void performAppLock({bool ignoreHold = false}) {
    if (_settings == null) return;
    final settings = _settings!();
    final hasMasterLock = _hasMasterLock(settings);
    VeLog.i(
      _kLogTag,
      'performAppLock: called (hasMasterLock=$hasMasterLock, isAppLocked=$_isAppLocked)',
    );
    if (hasMasterLock) {
      if (_isAppLocked) {
        VeLog.d(_kLogTag, 'performAppLock: app gate is already armed/locked, skipping duplicate');
        return;
      }
      if (!ignoreHold && (_holdAppLock?.call() ?? false)) {
        // Nothing is armed, so the next trigger asks again. The inactivity
        // countdown, if one is configured, starts over from now.
        VeLog.i(
          _kLogTag,
          'performAppLock: held open by the caller, not locking',
        );
        _scheduleAppLockTimer();
        return;
      }
      _isAppLocked = true;
      _cancelTimers();
      _pausedAt = null;
      VeLog.i(_kLogTag, 'performAppLock: invoking enforceAppLock()');
      _enforceAppLock?.call();
    }
  }

  /// Fires both locks right now, each still independently gated by its own
  /// settings. Kept as a single entry point for callers that want to
  /// evaluate "lock everything that's due" in one call.
  Future<void> performAutoLock() async {
    performAppLock();
    await performVaultLock();
  }

  void handleAppLifecycleState(AppLifecycleState state, {bool evaluateAppLock = true}) {
    if (_settings == null) return;
    VeLog.d(
      _kLogTag,
      'handleAppLifecycleState: $state (pausedAt=$_pausedAt, isAppLocked=$_isAppLocked, isLockSuppressed=$isLockSuppressed)',
    );

    // Only count actual backgrounding (hidden or paused).
    // 'inactive' occurs during transient foreground overlays like the system biometric
    // prompt, permission dialogs, or notification shade, where the app has NOT left the screen.
    if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) {
      if (_ignoreBackgroundUntilResume) {
        VeLog.d(_kLogTag, 'handleAppLifecycleState: ignoring background during identity switch');
        return;
      }
      if (isLockSuppressed) {
        VeLog.d(_kLogTag, 'handleAppLifecycleState: hidden/paused while lock suppressed, ignoring');
        return;
      }
      if (_pausedAt == null) {
        _pausedAt = _now();
        _persistPausedAt(_pausedAt);
      }
      _cancelTimers();
      _lockOnLeave();
      _armBackgroundTimedLock();
    } else if (state == AppLifecycleState.resumed) {
      _ignoreBackgroundUntilResume = false;
      // Back in front: a new departure is a new decision, and an unused
      // hand-off mark (a cancelled chooser) must not excuse it.
      _leaveLockHandled = false;
      _cancelBackgroundTimedLock();
      _externalHandoffMarkedAt = null;
      _externalHandoffAwaitingPick = false;
      _departedAwaitingPick = false;
      _pickWaitTimer?.cancel();
      _pickWaitTimer = null;
      final wasOnHandoff = _awayOnHandoff;
      _awayOnHandoff = false;
      if (isLockSuppressed) {
        VeLog.d(_kLogTag, 'handleAppLifecycleState: resumed while lock suppressed, ignoring');
        _pausedAt = null;
        _persistPausedAt(null);
        return;
      }
      final pausedAt = _pausedAt;
      if (pausedAt == null && _readPausedAt != null) {
        unawaited(resumeFromPersistedBackgroundState(evaluateAppLock: evaluateAppLock));
        return;
      }
      final vaultHoldReleasedAt = _vaultAutoLockReleasedAt;
      if (pausedAt != null) _cancelTimers();
      _pausedAt = null;
      _vaultAutoLockReleasedAt = null;
      _persistPausedAt(null);
      final lockedAppOnScreenOff = _appLockedOnScreenOff;
      final lockedVaultOnScreenOff = _vaultLockedOnScreenOff;
      _appLockedOnScreenOff = false;
      _vaultLockedOnScreenOff = false;

      if (pausedAt == null) {
        VeLog.d(_kLogTag, 'handleAppLifecycleState: resumed with no prior background state, ignoring');
        return;
      }

      final awayDuration = _now().difference(pausedAt);
      // A quick return from an app a file was opened in carries on where the
      // person was, instead of locking what is set to "Immediately".
      final keepForHandoff =
          wasOnHandoff && awayDuration <= kExternalHandoffReturnGrace;

      // A genuine background period just ended -- independent of
      // lockContainersOnScreenLock, see _lockImmediateOverrides.
      if (!keepForHandoff) _lockImmediateOverrides();

      // How long the *vault* has been idle. Normally the same as
      // awayDuration, but if a pauseVaultAutoLock hold (a recording) ended
      // while the app was still in the background, the vault was in use until
      // then, so idle time only counts from that moment. The app-lock gate
      // keeps using the real awayDuration. (A hold that is still active here
      // needs no special case: performVaultLock skips while it is held.)
      final vaultIdleSince =
          (vaultHoldReleasedAt != null && vaultHoldReleasedAt.isAfter(pausedAt))
              ? vaultHoldReleasedAt
              : pausedAt;
      final vaultAwayDuration = _now().difference(vaultIdleSince);
      final settings = _settings!();
      final hasMasterLock = _hasMasterLock(settings);

      // The app gate is what answers for time spent away. If it was passed
      // after this background period began, the person has unlocked since
      // leaving and is plainly back: counting the same absence again would
      // lock the app right after they unlocked it. That happens with the
      // lock set to "Immediately" and following the screen lock: the gate is
      // shown while the screen turns off, the shell it replaces never sees
      // the matching resume, and so the background period it recorded is
      // still pending when the next shell comes up. A resume that reaches
      // that shell first -- the window regaining focus when the biometric
      // prompt closes does it -- would then lock again straight away.
      final unlockedAt = _appUnlockedAt;
      final gateAnsweredForAbsence =
          unlockedAt != null && pausedAt.isBefore(unlockedAt);
      final evaluateAppLockNow = evaluateAppLock && !gateAnsweredForAbsence;
      if (gateAnsweredForAbsence) {
        VeLog.d(
          _kLogTag,
          'handleAppLifecycleState: app gate was passed at $unlockedAt, after '
          'this background period began ($pausedAt); not locking the app again',
        );
      }

      VeLog.i(
        _kLogTag,
        'handleAppLifecycleState: resumed after awayDuration=$awayDuration '
        '(hasMasterLock=$hasMasterLock, isAppLocked=$_isAppLocked, '
        'appLockAfterMins=${settings.appLockAfterMins}, autoLockMins=${settings.autoLockMins})',
      );

      if (!evaluateAppLockNow) {
        _scheduleAppLockTimer();
      } else if (hasMasterLock && !_isAppLocked && !lockedAppOnScreenOff) {
        if (settings.appLockScreenLockOnly) {
          // This mode ignores mere backgrounding entirely -- only a genuine
          // screen-off signal (handleScreenOff) should re-show the lock
          // gate. If the screen actually turned off during this background
          // period, handleScreenOff already handled it independently, and
          // lockedAppOnScreenOff above would be true in that case anyway.
          VeLog.d(
            _kLogTag,
            'handleAppLifecycleState: appLockScreenLockOnly is set, ignoring mere backgrounding',
          );
        } else {
          final shouldLock = settings.appLockAfterMins == 0 ||
              (settings.appLockAfterMins > 0 &&
                  awayDuration >= Duration(minutes: settings.appLockAfterMins));
          if (shouldLock) {
            VeLog.i(_kLogTag, 'handleAppLifecycleState: away timeout reached -> performAppLock');
            performAppLock();
          } else {
            _scheduleAppLockTimer();
          }
        }
      } else if (!_isAppLocked) {
        _scheduleAppLockTimer();
      }

      if (_isMediaPlaying && settings.autoLockMins > 0) {
        // Media kept playing from the unlocked vault the whole time the app
        // was in the background (background playback). That is the vault
        // being used, not sitting idle, so the time away must not count
        // towards a *timed* inactivity lock -- otherwise returning to the
        // app after a long listen would lock the vault and cut the playback
        // off. Same rule foreground playback already gets (see
        // setMediaPlaying); the timers re-arm normally once playback stops.
        // Deliberately not applied to autoLockMins == 0 ("Immediately"),
        // which locks on return (see keepForHandoff for the one case that
        // does not), nor to a
        // genuine screen-off lock, per-container "Immediately", or the
        // app-lock gate: those are separate paths and unaffected.
        VeLog.d(
          _kLogTag,
          'handleAppLifecycleState: media still playing on resume, '
          'not counting awayDuration=$awayDuration towards vault lock',
        );
      } else if (settings.lockContainersOnScreenLock &&
          !lockedVaultOnScreenOff) {
        if (settings.autoLockScreenLockOnly) {
          // This mode ignores mere backgrounding entirely -- only a genuine
          // screen-off signal (handleScreenOff) should lock the vault. If
          // the screen actually turned off during this background period,
          // handleScreenOff already handled it independently, and
          // lockedVaultOnScreenOff above would be true in that case anyway.
          VeLog.d(
            _kLogTag,
            'handleAppLifecycleState: autoLockScreenLockOnly is set, ignoring mere backgrounding',
          );
        } else {
          final shouldLockVault =
              (settings.autoLockMins == 0 && !keepForHandoff) ||
              (settings.autoLockMins > 0 &&
                  vaultAwayDuration >= Duration(minutes: settings.autoLockMins));
          if (shouldLockVault) {
            VeLog.i(_kLogTag, 'handleAppLifecycleState: away >= autoLockMins -> performVaultLock');
            performVaultLock();
          } else {
            _scheduleVaultLockTimer();
          }
        }
      } else {
        _scheduleVaultLockTimer();
      }
    }
  }

   void handleScreenOff() {
    // The screen turning off ends a hand-off's grace, whatever else happens.
    _awayOnHandoff = false;
    if (_settings == null || isLockSuppressed) return;
    final settings = _settings!();
    final hasMasterLock = _hasMasterLock(settings);
    VeLog.d(
      _kLogTag,
      'handleScreenOff: received (hasMasterLock=$hasMasterLock, '
      'lockAppOnScreenLock=${settings.lockAppOnScreenLock}, appLockAfterMins=${settings.appLockAfterMins}, '
      'lockContainersOnScreenLock=${settings.lockContainersOnScreenLock}, autoLockMins=${settings.autoLockMins})',
    );

    // Independent of both toggles above -- see _lockImmediateOverrides and
    // _lockScreenLockOnlyOverrides.
    _lockImmediateOverrides();
    _lockScreenLockOnlyOverrides();

     // appLockScreenLockOnly implies screen-off locking, so it applies
     // regardless of lockAppOnScreenLock -- see AppSettings.appLockScreenLockOnly.
     if (hasMasterLock && (settings.appLockScreenLockOnly || settings.lockAppOnScreenLock)) {
      if (settings.appLockScreenLockOnly || settings.appLockAfterMins <= 0) {
        // "Screen Lock Only" or "Immediately" is selected -- lock the app
        // gate as soon as the screen goes off.
        VeLog.i(
          _kLogTag,
          'handleScreenOff: appLockScreenLockOnly=${settings.appLockScreenLockOnly}, '
          'appLockAfterMins=${settings.appLockAfterMins} -> performAppLock immediately',
        );
        _appLockedOnScreenOff = true;
        performAppLock(ignoreHold: true);
      } else {
        // A real timeout is configured: don't lock on the spot, (re)arm the
        // countdown from now so the app stays unlocked until the screen has
        // been off for the configured duration, same as the inactivity timer.
        VeLog.i(
          _kLogTag,
          'handleScreenOff: appLockAfterMins=${settings.appLockAfterMins} -> arming app-lock countdown instead of locking immediately',
        );
        _scheduleAppLockTimer();
      }
    }

    if (settings.lockContainersOnScreenLock) {
      if (settings.autoLockScreenLockOnly || settings.autoLockMins <= 0) {
        VeLog.i(
          _kLogTag,
          'handleScreenOff: autoLockScreenLockOnly=${settings.autoLockScreenLockOnly}, '
          'autoLockMins=${settings.autoLockMins} -> performVaultLock immediately',
        );
        // Only record the screen-off lock as done if it will actually
        // happen: while a recording holds the vault open it is skipped, and
        // the flag would otherwise make the next resume skip its own check.
        if (!isVaultAutoLockPaused) _vaultLockedOnScreenOff = true;
        performVaultLock();
      } else {
        VeLog.i(
          _kLogTag,
          'handleScreenOff: autoLockMins=${settings.autoLockMins} -> arming vault-lock countdown instead of locking immediately',
        );
        _scheduleVaultLockTimer();
      }
    }
  }
}
