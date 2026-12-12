import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/providers/container_record_updates_provider.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/container_auto_lock_policy.dart';
import 'package:vaultexplorer/data/services/container_repository.dart';

/// How the person resolved a container that locks the moment the app is left
/// (its own "Immediately", or the app-wide one it follows) and is, or is about
/// to be, exposed to other apps.
enum ExposureLockChoice {
  /// Switch the container to "Screen Lock Only": it stays available to other
  /// apps until the screen turns off.
  useScreenLockOnly,

  /// Leave it as it is: it locks as soon as the app is left, so other apps
  /// cannot use it. Their choice.
  keepImmediately,
}

/// Asked when "Immediately" and exposing a container to other apps meet, from
/// either side (turning exposure on for a container that locks on leaving, or
/// picking "Immediately" for an exposed one).
///
/// Other apps can only use an exposed container while this app is in the
/// background, which is exactly when an "Immediately" container is already
/// locked (`SessionLockController._lockOnLeave`). Returns `null` when the
/// dialog is dismissed or cancelled; the caller then changes nothing.
Future<ExposureLockChoice?> showExposureLockConflictDialog(
  BuildContext context,
) {
  final l10n = context.l10n;
  return showDialog<ExposureLockChoice>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.exposureLockConflictTitle),
      content: Text(l10n.exposureLockConflictMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () =>
              Navigator.pop(dialogContext, ExposureLockChoice.keepImmediately),
          child: Text(l10n.exposureLockConflictKeepImmediately),
        ),
        TextButton(
          onPressed: () => Navigator.pop(
            dialogContext,
            ExposureLockChoice.useScreenLockOnly,
          ),
          child: Text(l10n.exposureLockConflictUseScreenLockOnly),
        ),
      ],
    ),
  );
}

/// Call before exposing (part of) the saved container [containerUri] to other
/// apps from somewhere that works on the saved record rather than on an edit
/// form (the file browser exposing a folder, or remembering one for
/// auto-mount). The container settings sheet works on its unsaved form and
/// asks [showExposureLockConflictDialog] itself.
///
/// Returns whether the exposure may go ahead: `true` when there is no
/// conflict, when the person kept things as they are, or after the container
/// was switched to "Screen Lock Only" (saved, and announced so the dashboard
/// takes it in at once); `false` when they cancelled. A conflict is a container
/// that locks the moment the app is left ([locksWhenAppIsLeft]): its own
/// "Immediately", or no choice of its own while the app-wide lock is
/// "Immediately" -- which is what a fresh install has.
Future<bool> resolveExposureLockConflict(
  BuildContext context,
  WidgetRef ref, {
  required String containerUri,
}) async {
  if (!PlatformFeatures.isAndroid) return true;
  final repository = ref.read(containerRepositoryProvider);
  final record = (await repository.loadAll())[containerUri];
  final settings = await ref.read(appSettingsServiceProvider).loadSettings();
  if (record == null || !locksWhenAppIsLeft(record, settings)) return true;
  if (!context.mounted) return false;

  final choice = await showExposureLockConflictDialog(context);
  if (choice == null) return false;
  if (choice == ExposureLockChoice.useScreenLockOnly) {
    final updated = await repository.setAutoCloseScreenLockOnly(containerUri);
    if (updated != null) {
      ref.read(containerRecordUpdatesProvider.notifier).publish(updated);
    }
  }
  return true;
}
