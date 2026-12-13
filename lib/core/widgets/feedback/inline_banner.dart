import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area.dart';
import 'package:vaultexplorer/core/theme/skin/skin_area_scope.dart';

enum AppBannerTone { info, success, warning, error }

/// A text button under an [InlineBanner]'s message.
class InlineBannerAction {
  final String label;
  final VoidCallback onPressed;

  const InlineBannerAction(this.label, this.onPressed);
}

class InlineBanner extends StatelessWidget {
  final String message;
  final AppBannerTone tone;
  final IconData? icon;
  final Widget? trailing;

  /// Quick actions shown under the message.
  final List<InlineBannerAction> actions;

  /// Shows a close button that calls this. Null: the banner can't be closed.
  final VoidCallback? onDismiss;
  final String? dismissTooltip;

  const InlineBanner(
    this.message, {
    super.key,
    this.tone = AppBannerTone.info,
    this.icon,
    this.trailing,
    this.actions = const [],
    this.onDismiss,
    this.dismissTooltip,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final semantic = context.semanticColors;
    final textTheme = context.typography;
    final (Color bg, Color fg, IconData defaultIcon) = switch (tone) {
      AppBannerTone.info => (
          SkinAreaScope.colorOf(
            context,
            SkinToken.statusInfo,
            fallback: cs.secondaryContainer,
          ),
          SkinAreaScope.colorOf(
            context,
            SkinToken.statusOnInfo,
            fallback: cs.onSecondaryContainer,
          ),
          Icons.info_outline_rounded
        ),
      AppBannerTone.success => (
          semantic.successContainer,
          semantic.onSuccessContainer,
          Icons.check_circle_outline_rounded
        ),
      AppBannerTone.warning => (
          semantic.warningContainer,
          semantic.onWarningContainer,
          Icons.warning_amber_rounded
        ),
      AppBannerTone.error => (
          SkinAreaScope.colorOf(
            context,
            SkinToken.statusDangerContainer,
            fallback: cs.errorContainer,
          ),
          SkinAreaScope.colorOf(
            context,
            SkinToken.statusOnDangerContainer,
            fallback: cs.onErrorContainer,
          ),
          Icons.error_outline_rounded
        ),
    };

    final header = Row(
      mainAxisSize: MainAxisSize.max, // Allows the row to fill the container width
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded( // Takes up all remaining space between icon and trailing
          child: Text(
            message,
            textAlign: TextAlign.center, // Centers the text evenly across the space
            style: textTheme.bodySmall?.copyWith(
              color: fg,
              height: 1.3,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
        if (onDismiss != null) ...[
          const SizedBox(width: 4),
          IconButton(
            onPressed: onDismiss,
            tooltip: dismissTooltip,
            icon: Icon(Icons.close_rounded, size: 18, color: fg),
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints.tightFor(
              width: 32,
              height: 32,
            ),
          ),
        ],
      ],
    );

    return Align(
      alignment: Alignment.center,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        // Without actions the banner is just the header row, as it always was.
        // A Column here would report a vertical overflow whenever a long
        // message wraps inside a parent of bounded height, which a Row never
        // does; only a banner that really stacks actions under the message
        // needs one.
        child: actions.isEmpty
            ? header
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 4,
                    children: [
                      for (final action in actions)
                        TextButton(
                          onPressed: action.onPressed,
                          style: TextButton.styleFrom(
                            foregroundColor: fg,
                            visualDensity: VisualDensity.compact,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: Text(
                            action.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class InlineErrorBanner extends StatelessWidget {
  final String message;
  const InlineErrorBanner(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return InlineBanner(
      message,
      tone: AppBannerTone.error,
    );
  }
}