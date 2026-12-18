import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/models/container_format.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/widgets/container_format_icon.dart';
import 'package:vaultexplorer/core/widgets/wizard/wizard_window_style.dart';

/// One tappable card in a row of mutually-exclusive choices.
///
/// Dynamically scales icon and padding down in landscape/compact height screens.
///
/// A card that is at least [inlineMinWidth] wide lays out in one line (icon,
/// title, check mark), about 56 px tall; a narrower one stacks them. Stacked
/// cards on a tablet, where each is hundreds of pixels wide, were far taller
/// than their label needed and pushed the rest of the form off the screen.
class WizardSelectionCard extends StatelessWidget {
  /// Narrowest a card can be and still use the one-line layout.
  static const double inlineMinWidth = 170;

  final IconData? icon;
  final ContainerFormat? format;
  final String title;
  final String? subtitle;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  const WizardSelectionCard({
    super.key,
    this.icon,
    this.format,
    required this.title,
    this.subtitle,
    required this.selected,
    this.enabled = true,
    this.onTap,
  }) : assert(icon != null || format != null, 'Either icon or format must be provided');

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final textTheme = context.typography;
    final isShortScreen = MediaQuery.sizeOf(context).height < 520;
    final inWindow = WizardWindowStyle.isActive(context);
    final cardRadius = BorderRadius.circular(inWindow ? kWizardWindowRadius : AppRadius.lg);

    return LayoutBuilder(
      builder: (context, constraints) {
        final inline = constraints.maxWidth >= inlineMinWidth;
        return _buildCard(
          context,
          cs,
          textTheme,
          isShortScreen: isShortScreen,
          inWindow: inWindow,
          cardRadius: cardRadius,
          inline: inline,
        );
      },
    );
  }

  Widget _buildCard(
    BuildContext context,
    ColorScheme cs,
    TextTheme textTheme, {
    required bool isShortScreen,
    required bool inWindow,
    required BorderRadius cardRadius,
    required bool inline,
  }) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: cardRadius,
          child: AnimatedContainer(
            duration: AppMotion.short2,
            curve: AppMotion.standard,
            padding: inline
                ? const EdgeInsets.symmetric(vertical: 10, horizontal: 12)
                : EdgeInsets.symmetric(
                    vertical: isShortScreen ? 6 : 8,
                    horizontal: 8,
                  ),
            decoration: BoxDecoration(
              color: selected
                  ? cs.primaryContainer.withValues(alpha: inWindow ? 0.25 : 0.35)
                  : (inWindow ? Colors.transparent : cs.surfaceContainerHigh),
              borderRadius: cardRadius,
              border: inWindow
                  ? Border.all(
                      color: selected ? cs.primary : wizardWindowOutline(cs),
                      width: selected ? 1.5 : 1,
                    )
                  : null,
            ),
            child: inline
                ? _buildInlineContent(cs, textTheme, inWindow)
                : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: isShortScreen ? 36 : 48,
                  height: isShortScreen ? 36 : 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? cs.primaryContainer
                        : cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(inWindow ? kWizardWindowRadius : (isShortScreen ? 12 : 16)),
                  ),
                  child: format != null
                      ? ContainerFormatIcon(
                          format: format!,
                          color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
                          size: isShortScreen ? 18 : 24,
                        )
                      : Icon(
                          icon,
                          size: isShortScreen ? 18 : AppIconSize.action,
                          color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
                        ),
                ),
                SizedBox(height: isShortScreen ? 4 : 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: isShortScreen ? 12 : null,
                    color: selected ? cs.primary : cs.onSurface,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontSize: isShortScreen ? 11 : null,
                      height: 1.2,
                    ),
                  ),
                ],
                SizedBox(height: isShortScreen ? 3 : 6),
                Icon(
                  selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                  size: isShortScreen ? 14 : 16,
                  color: selected
                      ? cs.primary
                      : cs.outlineVariant.withValues(alpha: 0.6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The one-line layout: icon, title (and subtitle) and the check mark.
  Widget _buildInlineContent(ColorScheme cs, TextTheme textTheme, bool inWindow) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? cs.primaryContainer : cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(inWindow ? kWizardWindowRadius : 12),
          ),
          child: format != null
              ? ContainerFormatIcon(
                  format: format!,
                  color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
                  size: 20,
                )
              : Icon(
                  icon,
                  size: 20,
                  color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
                ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: selected ? cs.primary : cs.onSurface,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.2,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Icon(
          selected ? Icons.check_circle_rounded : Icons.circle_outlined,
          size: 18,
          color: selected ? cs.primary : cs.outlineVariant.withValues(alpha: 0.6),
        ),
      ],
    );
  }
}
