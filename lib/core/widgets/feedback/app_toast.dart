import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';
import 'package:vaultexplorer/core/widgets/feedback/inline_banner.dart'
    show AppBannerTone;
import 'package:vaultexplorer/data/models/toast_mode.dart';

/// The person's "Pop-up messages" choice, readable anywhere without a
/// provider (the same pattern as `appPredictiveBackNotifier`). Settings,
/// app start and imported settings keep it current, so a change applies to the
/// very next message with no restart.
final ValueNotifier<ToastMode> appToastModeNotifier = ValueNotifier<ToastMode>(
  ToastMode.all,
);

/// When a toast is shown and for how long. Pure, so it can be tested without a
/// widget tree.
abstract final class AppToastPolicy {
  /// Whether a message of [tone] is shown under [mode].
  ///
  /// Info and success are routine confirmations; warning and error are
  /// problems.
  static bool allows(ToastMode mode, AppBannerTone tone) => switch (mode) {
    ToastMode.all => true,
    ToastMode.problemsOnly =>
      tone == AppBannerTone.warning || tone == AppBannerTone.error,
    ToastMode.off => false,
  };

  /// How long a toast stays: a short base per tone (problems linger a little
  /// longer than confirmations), plus reading time for long messages. A toast
  /// with a button stays long enough to reach it.
  static Duration durationFor(
    String message,
    AppBannerTone tone, {
    bool hasAction = false,
  }) {
    final base = switch (tone) {
      AppBannerTone.info || AppBannerTone.success => 2200,
      AppBannerTone.warning => 3500,
      AppBannerTone.error => 4500,
    };
    final extra = math.max(0, message.length - 24) * 45;
    var ms = base + extra;
    if (hasAction) ms = math.max(ms, 6000);
    return Duration(milliseconds: math.min(math.max(ms, 2000), 9000));
  }
}

class _ToastColors {
  const _ToastColors({
    required this.background,
    required this.foreground,
    required this.accent,
    required this.defaultIcon,
    required this.actionColor,
  });

  final Color background;
  final Color foreground;

  /// The icon's color. Differs from [foreground] only for the success check.
  final Color accent;
  final IconData? defaultIcon;
  final Color actionColor;
}

/// One look for every toast. Info and success sit on the quiet inverse
/// surface (success adds a green check); warning and error use their tonal
/// container so a problem stands out without shouting.
_ToastColors _toastColors(BuildContext context, AppBannerTone tone) {
  final cs = context.colors;
  final semantic = context.semanticColors;
  switch (tone) {
    case AppBannerTone.info:
    case AppBannerTone.success:
      final background = SkinAreaScope.colorOf(
        context,
        SkinToken.floatingToast,
        fallback: cs.inverseSurface,
      );
      final foreground = SkinAreaScope.colorOf(
        context,
        SkinToken.floatingOnToast,
        fallback: cs.onInverseSurface,
      );
      final success = tone == AppBannerTone.success;
      // The inverse surface is dark in a light theme and light in a dark one,
      // so the green has to come from the opposite palette to stay legible.
      final onDark =
          ThemeData.estimateBrightnessForColor(background) == Brightness.dark;
      final green = (onDark ? AppSemanticColors.dark : AppSemanticColors.light)
          .success;
      return _ToastColors(
        background: background,
        foreground: foreground,
        accent: success ? green : foreground,
        defaultIcon: success ? Icons.check_circle_rounded : null,
        actionColor: cs.inversePrimary,
      );
    case AppBannerTone.warning:
      return _ToastColors(
        background: semantic.warningContainer,
        foreground: semantic.onWarningContainer,
        accent: semantic.onWarningContainer,
        defaultIcon: Icons.warning_amber_rounded,
        actionColor: semantic.onWarningContainer,
      );
    case AppBannerTone.error:
      final foreground = SkinAreaScope.colorOf(
        context,
        SkinToken.statusOnDangerContainer,
        fallback: cs.onErrorContainer,
      );
      return _ToastColors(
        background: SkinAreaScope.colorOf(
          context,
          SkinToken.statusDangerContainer,
          fallback: cs.errorContainer,
        ),
        foreground: foreground,
        accent: foreground,
        defaultIcon: Icons.error_outline_rounded,
        actionColor: foreground,
      );
  }
}

/// The only way a toast is drawn: `showAppSnackBar` puts it at the screen's
/// edge and the editors' `EditorToast` puts it near the top, but both build
/// this widget, so the look cannot drift between them.
///
/// It sizes itself to its message (no stretched bar) and has no icon unless the
/// tone carries one, which keeps a plain "Copied" small.
class ToastPill extends StatelessWidget {
  const ToastPill(
    this.message, {
    super.key,
    this.tone = AppBannerTone.info,
    this.icon,
    this.actionLabel,
    this.actionColor,
    this.onAction,
    this.onClose,
  });

  final String message;
  final AppBannerTone tone;

  /// Replaces the tone's own icon.
  final IconData? icon;

  /// A button after the message, run by [onAction].
  final String? actionLabel;
  final Color? actionColor;
  final VoidCallback? onAction;

  /// When set, a close button is shown (for a mouse; touch swipes away).
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final colors = _toastColors(context, tone);
    final leading = icon ?? colors.defaultIcon;
    final hasTrailing = actionLabel != null || onClose != null;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          leading == null ? 16 : 14,
          10,
          hasTrailing ? 6 : 16,
          10,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              Icon(leading, size: AppIconSize.standard, color: colors.accent),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                message,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.foreground,
                  fontSize: 14,
                  height: 1.3,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (actionLabel != null) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  foregroundColor: actionColor ?? colors.actionColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(actionLabel!),
              ),
            ],
            if (onClose != null)
              IconButton(
                onPressed: onClose,
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                iconSize: AppIconSize.small,
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints.tightFor(
                  width: 28,
                  height: 28,
                ),
                color: colors.foreground.withValues(alpha: 0.75),
                icon: const Icon(Icons.close_rounded),
              ),
          ],
        ),
      ),
    );
  }
}
