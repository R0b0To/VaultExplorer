import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';

/// How the person resolved a container that is set to "Immediately" and is, or
/// is about to be, exposed to other apps.
enum ExposureLockChoice {
  /// Switch the container to "Screen Lock Only": it stays available to other
  /// apps until the screen turns off.
  useScreenLockOnly,

  /// Leave it on "Immediately": it locks as soon as the app is left, so other
  /// apps cannot use it. Their choice.
  keepImmediately,
}

/// Asked when "Immediately" and exposing a container to other apps meet, from
/// either side (turning exposure on for an "Immediately" container, or picking
/// "Immediately" for an exposed one).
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
