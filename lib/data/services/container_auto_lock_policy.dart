import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';

/// Whether the app-wide vault lock is set to "Immediately": locking is on, it
/// is not "Screen Lock Only", and the timeout is zero. That is also what a
/// fresh install has, so it describes every container that follows the app
/// default unless the person changed it.
bool isAppWideAutoLockImmediate(AppSettings settings) =>
    settings.lockContainersOnScreenLock &&
    !settings.autoLockScreenLockOnly &&
    settings.autoLockMins == 0;

/// The app-wide timeout when it is a duration in minutes, or `null`: the vault
/// lock is on, it is not "Screen Lock Only", and the timeout is above zero.
/// This is the policy that locks "after N minutes of not being used", for the
/// containers that follow it.
Duration? appWideAutoLockTimeout(AppSettings settings) {
  if (!settings.lockContainersOnScreenLock ||
      settings.autoLockScreenLockOnly ||
      settings.autoLockMins <= 0) {
    return null;
  }
  return Duration(minutes: settings.autoLockMins);
}

/// Whether the container is locked the moment the app is left (Android): its
/// own "Immediately", or no choice of its own while the app-wide lock is
/// "Immediately". Any other explicit choice (never, screen lock only, a
/// duration) is not.
///
/// This is the one definition of "locks when the app is left". The session
/// lock acts on it, the native background list is built from it, and the
/// exposure check asks it, because a container that locks on leaving can never
/// be used by another app: other apps only reach an exposed container while
/// this one is in the background.
bool locksWhenAppIsLeft(ContainerRecord? record, AppSettings settings) {
  if (record?.autoCloseImmediately == true) return true;
  if (record?.isExemptFromGlobalLock ?? false) return false;
  return isAppWideAutoLockImmediate(settings);
}
