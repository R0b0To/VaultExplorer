import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/container_auto_lock_policy.dart';

/// Whether the app-wide vault lock fires *immediately* on a genuine screen-off,
/// exactly as `SessionLockController.handleScreenOff` decides: the lock is on and
/// is either "Screen Lock Only" or has a zero timer. (With a timer it arms a
/// countdown on the live engine instead, which is the one thing native cannot
/// replace.)
bool appWideLockIsImmediateOnScreenOff(AppSettings settings) =>
    settings.lockContainersOnScreenLock &&
    (settings.autoLockScreenLockOnly || settings.autoLockMins <= 0);

/// Whether Dart locks this container on a genuine screen-off *immediately*:
/// the same three sets `handleScreenOff` unmounts (containers set to
/// "Immediately", containers set to "Screen Lock Only", and every container
/// that follows an app-wide policy that is immediate). A container with no
/// known record follows the app-wide policy, as `performVaultLock` treats it.
///
/// Native locks exactly these when the screen turns off while no UI exists
/// (ScreenOffLockPolicy.kt), so the list is pushed with every
/// `syncBackgroundService`.
bool locksImmediatelyOnScreenOff(ContainerRecord? record, AppSettings settings) {
  if (record?.autoCloseImmediately == true) return true;
  if (record?.autoCloseScreenLockOnly == true) return true;
  return appWideLockIsImmediateOnScreenOff(settings) &&
      record?.isExemptFromGlobalLock != true;
}

/// Whether this container will still be locked according to its policy if the
/// Flutter engine is released (Light mode), because something still does it
/// once the engine is gone:
///  - "Never": nothing to do.
///  - a per-container timer: a native alarm (`scheduleContainerAutoClose`).
///  - "Immediately" (its own, or the app-wide zero timer the container
///    follows): locked by Dart the moment the app is left (the engine is
///    only released after Light mode's delay, one minute at the very least),
///    on screen-off by the keep-alive service's receiver, and on swipe-away
///    by the service itself. A lock Dart could not complete then (a transfer
///    in the way) is retried a few times while the engine lives, and the
///    lock-on-return check still runs when the UI is next started.
///  - "Screen Lock Only", or an immediate app-wide policy: the keep-alive
///    service's own screen-off receiver (see [locksImmediatelyOnScreenOff]).
///  - an app-wide lock that is off.
///  - the app-wide *timed* lock: its inactivity timer is a Dart timer that dies
///    with the engine, but a native deadline is armed for the containers that
///    follow it the moment the app is left, which is before Light mode can
///    release anything (`SessionLockController._armBackgroundTimedLock`).
///
/// A container with no known record is conservatively not covered.
bool lockedWithoutEngine(ContainerRecord? record, AppSettings settings) {
  if (record == null) return false;
  if (record.autoCloseNever ||
      record.autoCloseMins > 0 ||
      record.autoCloseImmediately ||
      record.autoCloseScreenLockOnly) {
    return true;
  }
  // Follows the app-wide policy: off, immediate, or timed. Every shape has
  // something that does not need the engine.
  return !settings.lockContainersOnScreenLock ||
      appWideLockIsImmediateOnScreenOff(settings) ||
      appWideAutoLockTimeout(settings) != null;
}
