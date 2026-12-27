import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A launch of another app that will read from an unlocked vault while this
/// one is in the background, as reported to
/// [SessionLockHooks.reportExternalHandoff].
enum ExternalHandoff {
  /// Another app is being started directly (a remembered "open with" app, the
  /// package installer). The app is left within moments.
  direct,

  /// The system chooser is being shown. The person may look at it for a while,
  /// may pick an app (reported through
  /// [SessionLockHooks.confirmExternalHandoffPick]), or may back out or go
  /// home without picking one.
  chooser,

  /// The launch did not start anything; whatever was announced is void.
  withdrawn,
}

/// What the code below the session lock needs from it. `SessionLockController`
/// implements this and lives in `data/`, which `core/` cannot import.
abstract interface class SessionLockHooks {
  /// Runs [action] (a system file picker, say) with auto-lock held off.
  Future<T> withLockSuppression<T>(Future<T> Function() action);

  /// An app that will read from a vault is being launched.
  void reportExternalHandoff(ExternalHandoff event);

  /// The system chooser reported the app the person picked.
  void confirmExternalHandoffPick();
}

/// `appProviderOverrides()` supplies the real one. Null only where nothing
/// wired it, as in widget tests that do not involve the session lock.
final sessionLockHooksProvider = Provider<SessionLockHooks?>((ref) => null);
