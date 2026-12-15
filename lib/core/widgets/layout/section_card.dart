import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/widgets/wizard/wizard_window_style.dart';

/// Bold, primary-tinted label introducing a [SectionCard] group.
///
/// This is the "settings section" header style used across App Settings,
/// About, File Manager Settings, and the unlock / create-container flows —
/// distinct from [SectionLabel]'s small uppercase style, which is used for
/// form-field groupings instead.
class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final textTheme = context.typography;
    // Desktop: a quieter heading, aligned with the edge of the group below.
    if (PlatformFeatures.isDesktop) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(2, 20, 2, 8),
        child: Text(
          title,
          style: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: cs.primary,
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 6),
      child: Text(
        title,
        style: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: cs.primary,
          letterSpacing: -0.1,
        ),
      ),
    );
  }
}

/// Groups related rows (switches, list tiles, option pickers) into a single
/// `surfaceContainerHigh` card whose corners pinch together between rows and
/// round out fully at the top/bottom edge.
///
/// This is the shared "settings section" look — previously duplicated
/// verbatim as a private `_buildSectionGroup` in several screens. Pair with
/// [SectionHeader] above it.
class SectionCard extends StatelessWidget {
  final List<Widget> children;
  const SectionCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    // In a creation wizard's desktop window the rows sit directly on the
    // window surface (no card behind them), 8px apart.
    if (WizardWindowStyle.isActive(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            ListTileTheme(tileColor: Colors.transparent, child: children[i]),
          ],
        ],
      );
    }
    final cs = context.colors;

    // Desktop: one outlined group, rows told apart by hairlines. The pinched
    // Material You cards are a touch idiom; this is how a desktop settings
    // page groups rows.
    if (PlatformFeatures.isDesktop) {
      final outline = cs.outlineVariant.withValues(alpha: 0.6);
      return Material(
        color: cs.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTileTheme(
          tileColor: Colors.transparent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: outline),
                children[i],
              ],
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(children.length, (index) {
        final isFirst = index == 0;
        final isLast = index == children.length - 1;
        final isOnly = children.length == 1;

        BorderRadius radius;
        if (isOnly) {
          radius = BorderRadius.circular(AppRadius.lg);
        } else if (isFirst) {
          radius = const BorderRadius.vertical(
            top: Radius.circular(AppRadius.lg),
            bottom: Radius.circular(4),
          );
        } else if (isLast) {
          radius = const BorderRadius.vertical(
            top: Radius.circular(4),
            bottom: Radius.circular(AppRadius.lg),
          );
        } else {
          radius = BorderRadius.circular(4);
        }

        // A faint hairline keeps grouped cards distinct against a dialog
        // background in light mode without needing shadows.
        final hairline = Theme.of(context).brightness == Brightness.light
            ? BorderSide(color: cs.outlineVariant.withValues(alpha: 0.4))
            : BorderSide.none;

        return Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : 2.0),
          child: Material(
            color: cs.surfaceContainerHigh,
            shape: RoundedRectangleBorder(borderRadius: radius, side: hairline),
            clipBehavior: Clip.antiAlias,
            child: ListTileTheme(
              tileColor: Colors.transparent,
              child: children[index],
            ),
          ),
        );
      }),
    );
  }
}
