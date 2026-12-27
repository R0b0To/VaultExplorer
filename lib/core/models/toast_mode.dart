import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

/// Which pop-up messages (the short toasts at the edge of the screen) the app
/// shows. See `AppToastPolicy` for how a message's tone is matched against it.
enum ToastMode {
  /// Confirmations, warnings and errors (default).
  all,

  /// Warnings and errors only. Routine confirmations ("Copied", "Saved") stay
  /// hidden.
  problemsOnly,

  /// No pop-up messages at all, errors included. They are still written to the
  /// debug log when that is on.
  off;

  String toJson() => name;

  /// Unknown or missing values fall back to [all].
  static ToastMode fromJson(Object? value) => switch (value) {
    'problemsOnly' => ToastMode.problemsOnly,
    'off' => ToastMode.off,
    _ => ToastMode.all,
  };

  String getLocalizedLabel(AppLocalizations l10n) => switch (this) {
    ToastMode.all => l10n.toastModeAll,
    ToastMode.problemsOnly => l10n.toastModeProblems,
    ToastMode.off => l10n.offLabel,
  };

  String getLocalizedDescription(AppLocalizations l10n) => switch (this) {
    ToastMode.all => l10n.toastModeAllDesc,
    ToastMode.problemsOnly => l10n.toastModeProblemsDesc,
    ToastMode.off => l10n.toastModeOffDesc,
  };
}
