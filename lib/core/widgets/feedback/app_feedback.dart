import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/app_navigator_key.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/core/widgets/feedback/app_toast.dart';
import 'package:vaultexplorer/core/widgets/feedback/inline_banner.dart' show AppBannerTone;

/// The one way to tell the person something short ("Copied", "Saved",
/// "Could not open the file"). Every message in the app goes through here, so
/// they all look, time and dismiss the same way; `scripts/check_code_boundaries.py`
/// fails if a `SnackBar` is built anywhere else.
///
/// - The "Pop-up messages" setting decides whether it is shown at all (see
///   [AppToastPolicy.allows]): [tone] says whether it is a routine
///   confirmation (info, success) or a problem (warning, error).
/// - One at a time: a new message replaces the one showing.
/// - Never blocks the screen: only the pill itself takes touches, a tap or a
///   swipe dismisses it, and it stays above the bottom bar and the keyboard.
/// - Phones: centred at the bottom. Desktop: a compact card in the bottom-right
///   corner with a close button.
///
/// Use [showAppSnackBarOnScreen] from code that has no [BuildContext] of its
/// own, or whose context may be gone by the time the message is ready.
void showAppSnackBar(
  BuildContext context, {
  required String message,
  AppBannerTone tone = AppBannerTone.info,
  IconData? icon,
  SnackBarAction? action,
}) {
  final mode = appToastModeNotifier.value;
  if (!AppToastPolicy.allows(mode, tone)) {
    VeLog.i('Toast', 'Hidden by setting (${mode.name}, ${tone.name}): $message');
    return;
  }
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;

  final desktop = PlatformFeatures.isDesktop;

  void dismiss() => messenger.hideCurrentSnackBar();

  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        behavior: SnackBarBehavior.floating,
        padding: EdgeInsets.zero,
        // The pill's shadow is painted outside the bar's own box; the default
        // clip would cut it off.
        clipBehavior: Clip.none,
        margin: EdgeInsets.fromLTRB(16, 0, 16, desktop ? 16 : 12),
        duration: AppToastPolicy.durationFor(
          message,
          tone,
          hasAction: action != null,
        ),
        // Only the pill takes touches; the transparent area around it lets
        // them through to the page underneath.
        hitTestBehavior: HitTestBehavior.deferToChild,
        // Phones swipe down; a desktop toast also swipes sideways (touch
        // screens) and has a close button for the mouse.
        dismissDirection: desktop
            ? DismissDirection.horizontal
            : DismissDirection.down,
        content: Align(
          alignment: desktop ? Alignment.bottomRight : Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: desktop ? 440 : 560),
            child: GestureDetector(
              onTap: dismiss,
              child: ToastPill(
                message,
                tone: tone,
                icon: icon,
                actionLabel: action?.label,
                actionColor: action?.textColor,
                onAction: action == null
                    ? null
                    : () {
                        dismiss();
                        action.onPressed();
                      },
                onClose: desktop ? dismiss : null,
              ),
            ),
          ),
        ),
      ),
    );
}

/// [showAppSnackBar] on whatever screen is showing, for code with no
/// [BuildContext] of its own (a background recording, say) or that only has its
/// message ready after the screen it started on may have gone.
void showAppSnackBarOnScreen({
  required String message,
  AppBannerTone tone = AppBannerTone.info,
  IconData? icon,
  SnackBarAction? action,
}) {
  final context = appNavigatorKey.currentContext;
  if (context == null) return;
  showAppSnackBar(
    context,
    message: message,
    tone: tone,
    icon: icon,
    action: action,
  );
}

Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool isDestructive = false,
}) async {
  final cs = context.colors;
  final resolvedConfirmLabel = confirmLabel ?? context.l10n.confirm;
  final resolvedCancelLabel = cancelLabel ?? context.l10n.cancel;
  // Desktop: a compact dialog whose buttons look like buttons, with the keyboard
  // on the safe choice -- Cancel when the action destroys something, so a
  // stray Enter doesn't delete.
  if (PlatformFeatures.isDesktop) {
    final textTheme = context.typography;
    final desktopResult = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        titleTextStyle: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: cs.onSurface,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: cs.onSurfaceVariant,
        ),
        titlePadding: const EdgeInsets.fromLTRB(24, 22, 24, 8),
        contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
        actionsPadding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        title: Text(title),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Text(message),
        ),
        actions: [
          TextButton(
            autofocus: isDestructive,
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(resolvedCancelLabel),
          ),
          FilledButton(
            autofocus: !isDestructive,
            style: isDestructive
                ? FilledButton.styleFrom(
                    backgroundColor: cs.error,
                    foregroundColor: cs.onError,
                  )
                : null,
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(resolvedConfirmLabel),
          ),
        ],
      ),
    );
    return desktopResult ?? false;
  }
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(resolvedCancelLabel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(
            resolvedConfirmLabel,
            style: isDestructive ? TextStyle(color: cs.error) : null,
          ),
        ),
      ],
    ),
  );
  return result ?? false;
}