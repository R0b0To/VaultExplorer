// File: lib/core/widgets/layout/tool_page.dart
//
// Shared building blocks for the desktop layout of the tool pages (Split &
// Join, Keyfile & Passphrase Generator, ...). A tool page is a centred column
// of limited width: a header row with the tool's icon + title and its mode
// switcher, then panels laid out in one or two panes, then one primary action.

import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/widgets/tool_tab_scope.dart';

/// Scrolling, centred page for a tool.
///
/// Inside a workspace tab ([ToolTabScope]) the page draws its own header with
/// the tool's [icon] and [title], because the tab has no app bar. Anywhere
/// else (a pushed route) the app bar already carries the title, so the header
/// only holds [trailing].
class ToolPage extends StatelessWidget {
  const ToolPage({
    super.key,
    required this.icon,
    required this.title,
    required this.children,
    this.trailing,
    this.maxWidth = 1040,
    this.showHeader = true,
  });

  final IconData icon;
  final String title;

  /// Whether the page draws its own header. A tool whose app bar is showing
  /// (it has a back button there, say) passes false so the title isn't drawn
  /// twice.
  final bool showHeader;

  /// The tool's mode switcher, right-aligned in the header.
  final Widget? trailing;
  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final inTab = ToolTabScope.maybeOf(context) != null;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showHeader && (inTab || trailing != null)) ...[
                ToolPageHeader(
                  icon: icon,
                  title: inTab ? title : null,
                  trailing: trailing,
                ),
                const SizedBox(height: 24),
              ],
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// The row at the top of a tool page: icon tile, [title] and [trailing].
/// With no [title] only [trailing] is drawn, pushed to the end.
class ToolPageHeader extends StatelessWidget {
  const ToolPageHeader({
    super.key,
    required this.icon,
    this.title,
    this.trailing,
  });

  final IconData icon;
  final String? title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final text = context.typography;
    return Row(
      children: [
        if (title != null) ...[
          DecoratedBox(
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Icon(icon, size: 22, color: cs.onPrimaryContainer),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
          ),
        ] else
          const Spacer(),
        if (trailing != null) ...[const SizedBox(width: 16), trailing!],
      ],
    );
  }
}

/// One option of a [ToolModeSwitcher].
class ToolModeItem<T> {
  const ToolModeItem({
    required this.value,
    required this.icon,
    required this.label,
  });

  final T value;
  final IconData icon;
  final String label;
}

/// Pill-shaped switcher between a tool's modes (Split / Join, Passphrase /
/// Keyfile, ...). With [expand] it fills the width it is given and shares it
/// between the options, for use at the top of a panel.
class ToolModeSwitcher<T> extends StatelessWidget {
  const ToolModeSwitcher({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.expand = false,
  });

  final List<ToolModeItem<T>> items;
  final T selected;

  /// Null disables the switcher (while an operation is running).
  final ValueChanged<T>? onChanged;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final text = context.typography;

    Widget segment(ToolModeItem<T> item) {
      final isSelected = item.value == selected;
      final enabled = onChanged != null;
      final fg = isSelected
          ? cs.onPrimaryContainer
          : cs.onSurfaceVariant.withValues(alpha: enabled ? 1 : 0.5);
      final content = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icon, size: 18, color: fg),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelLarge?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
      final radius = BorderRadius.circular(AppRadius.full);
      final button = Material(
        color: isSelected ? cs.primaryContainer : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: (!enabled || isSelected) ? null : () => onChanged!(item.value),
          child: content,
        ),
      );
      return expand ? Expanded(child: button) : button;
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          children: [for (final item in items) segment(item)],
        ),
      ),
    );
  }
}

/// A rounded panel with an optional header (icon, title, trailing actions).
class ToolPanel extends StatelessWidget {
  const ToolPanel({
    super.key,
    required this.children,
    this.icon,
    this.title,
    this.trailing,
    this.padding = const EdgeInsets.all(20),
    this.flush = false,
  });

  final List<Widget> children;
  final IconData? icon;
  final String? title;
  final Widget? trailing;
  final EdgeInsets padding;

  /// Draws [children] edge to edge (rows that bring their own padding, such
  /// as list tiles); only the header keeps [padding].
  final bool flush;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final text = context.typography;
    final hasHeader = title != null || trailing != null;
    // A Material, not a DecoratedBox: tiles and rows inside the panel paint
    // their hover and ripple on the nearest Material, and a coloured box in
    // between would cover them.
    return Material(
      color: cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.4)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasHeader)
            Padding(
              padding: flush
                  ? const EdgeInsets.fromLTRB(20, 18, 20, 8)
                  : EdgeInsets.only(
                      left: padding.left,
                      top: padding.top,
                      right: padding.right,
                      bottom: 16,
                    ),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20, color: cs.primary),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(
                      title ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                ],
              ),
            ),
          if (flush)
            Padding(
              padding: EdgeInsets.only(top: hasHeader ? 0 : 8, bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            )
          else
            Padding(
              padding: EdgeInsets.only(
                left: padding.left,
                right: padding.right,
                bottom: padding.bottom,
                top: hasHeader ? 0 : padding.top,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
        ],
      ),
    );
  }
}

/// Lays [start] and [end] side by side when there is room for both, and
/// stacks them otherwise.
class ToolTwoPane extends StatelessWidget {
  const ToolTwoPane({
    super.key,
    required this.start,
    required this.end,
    this.startFlex = 5,
    this.endFlex = 6,
    this.breakpoint = 820,
    this.gap = 20,
  });

  final Widget start;
  final Widget end;
  final int startFlex;
  final int endFlex;

  /// Narrowest width that still gets two panes.
  final double breakpoint;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= breakpoint) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: startFlex, child: start),
              SizedBox(width: gap),
              Expanded(flex: endFlex, child: end),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [start, SizedBox(height: gap), end],
        );
      },
    );
  }
}

/// A file / folder picker as one large tile: tonal icon, label, the picked
/// name (or [emptyLabel]) and a button. The whole tile is clickable.
class ToolPickerTile extends StatelessWidget {
  const ToolPickerTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.emptyLabel,
    this.actionLabel,
    this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String label;

  /// The picked file or folder name, or null when nothing is picked yet.
  final String? value;
  final String emptyLabel;

  /// Text of the button on the tile; null for a tile that has none (and, with
  /// a null [onTap], is read-only).
  final String? actionLabel;

  /// An extra control before the button (a QR scan icon, say).
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final text = context.typography;
    final picked = value != null && value!.isNotEmpty;
    final radius = BorderRadius.circular(AppRadius.lg);
    return Material(
      color: picked
          ? cs.primaryContainer.withValues(alpha: 0.28)
          : cs.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: picked
              ? cs.primary.withValues(alpha: 0.45)
              : cs.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: picked ? cs.primary : cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Icon(
                    picked ? Icons.check_rounded : icon,
                    size: 22,
                    color: picked ? cs.onPrimary : cs.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      picked ? value! : emptyLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyLarge?.copyWith(
                        fontWeight: picked ? FontWeight.w700 : FontWeight.w500,
                        color: picked
                            ? cs.onSurface
                            : cs.onSurfaceVariant.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              if (actionLabel != null) ...[
                const SizedBox(width: 12),
                FilledButton.tonal(
                  onPressed: onTap,
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: Text(actionLabel!, maxLines: 1, softWrap: false),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The page's primary action, right-aligned, with room on its left for
/// progress or an error message ([status]).
class ToolActionBar extends StatelessWidget {
  const ToolActionBar({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.busy = false,
    this.status,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool busy;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: status ?? const SizedBox.shrink()),
        const SizedBox(width: 20),
        FilledButton.icon(
          onPressed: busy ? null : onPressed,
          style: FilledButton.styleFrom(
            minimumSize: const Size(176, 48),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            shape: const StadiumBorder(),
          ),
          icon: busy
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: cs.onSurface.withValues(alpha: 0.38),
                  ),
                )
              : Icon(icon, size: 20),
          label: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

/// A setting row: [label] (and optional [caption]) on the left, [control] on
/// the right.
class ToolSettingRow extends StatelessWidget {
  const ToolSettingRow({
    super.key,
    required this.label,
    required this.control,
    this.caption,
    this.onTap,
  });

  final String label;
  final String? caption;
  final Widget control;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final text = context.typography;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyMedium,
                  ),
                  if (caption != null)
                    Text(
                      caption!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            control,
          ],
        ),
      ),
    );
  }
}

/// A [ToolSettingRow] with a switch; the whole row toggles it.
class ToolSwitchRow extends StatelessWidget {
  const ToolSwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.caption,
  });

  final String label;
  final String? caption;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return ToolSettingRow(
      label: label,
      caption: caption,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      control: Switch(value: value, onChanged: onChanged),
    );
  }
}

/// A dropdown drawn as a rounded field, for a [ToolSettingRow] control.
class ToolDropdown<T> extends StatelessWidget {
  const ToolDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.width = 180,
  });

  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final double width;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: DropdownButton<T>(
        value: value,
        items: items,
        onChanged: onChanged,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    );
  }
}

/// Progress and error text for the left of a [ToolActionBar]. Draws nothing
/// when there is nothing to report.
class ToolStatusBlock extends StatelessWidget {
  const ToolStatusBlock({
    super.key,
    this.note,
    this.showProgress = false,
    this.progress,
    this.progressLabel,
    this.error,
  });

  /// A line of context above the bar (a batch counter, a phase name).
  final String? note;

  /// Whether to draw the progress bar at all.
  final bool showProgress;

  /// 0..1, or null for an indeterminate bar.
  final double? progress;
  final String? progressLabel;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final text = context.typography;
    final rows = <Widget>[
      if (note != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            note!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.labelMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
      if (showProgress) ...[
        LinearProgressIndicator(
          value: progress,
          minHeight: 6,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        if (progressLabel != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              progressLabel!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.labelMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
      ],
      if (error != null)
        Padding(
          padding: EdgeInsets.only(top: showProgress || note != null ? 8 : 0),
          child: _ToolErrorText(error!),
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

class _ToolErrorText extends StatelessWidget {
  const _ToolErrorText(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.errorContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline_rounded, size: 18, color: cs.onErrorContainer),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: cs.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
