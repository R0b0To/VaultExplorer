import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';

/// One choice in an [OptionPickerTile]'s picker dialog.
class SelectOption<T> {
  final T value;
  final String label;
  final String? subtitle;

  const SelectOption({
    required this.value,
    required this.label,
    this.subtitle,
  });
}

/// A settings row that opens a radio-button picker dialog on tap — the
/// shared "choose one of several options" control used across settings,
/// unlock, and container-creation screens.
///
/// Previously duplicated as a private `_buildSelectTile` + `_SelectOption<T>`
/// pair in several screens; this is that pattern's single canonical home.
class OptionPickerTile<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<SelectOption<T>> options;
  final ValueChanged<T> onChanged;
  final String? subtitle;
  final IconData? prefixIcon;
  final bool enabled;
  final bool showDropdownArrow;

  const OptionPickerTile({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.subtitle,
    this.prefixIcon,
    this.enabled = true,
    this.showDropdownArrow = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final textTheme = context.typography;

    final currentOption = options.firstWhere(
      (opt) => opt.value == value,
      orElse: () => options.first,
    );

    // Desktop: the current choice sits at the right of the row and a click
    // opens the options right under it. A phone-style dialog for picking one of
    // a few values is one click and one window too many with a mouse.
    if (PlatformFeatures.isDesktop) {
      return ListTile(
        enabled: enabled,
        leading: prefixIcon != null
            ? Icon(prefixIcon, size: AppIconSize.standard, color: cs.primary)
            : null,
        title: Text(
          label,
          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: subtitle == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Text(
                  subtitle!,
                  style: textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.25,
                  ),
                ),
              ),
        trailing: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  currentOption.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.unfold_more_rounded,
                size: AppIconSize.small,
                color: cs.onSurfaceVariant,
              ),
            ],
          ),
        ),
        onTap: enabled ? () => _showMenu(context) : null,
      );
    }

    return ListTile(
      enabled: enabled,
      leading: prefixIcon != null
          ? Icon(prefixIcon, size: AppIconSize.standard, color: cs.primary)
          : null,
      title: Text(
        label,
        style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 1),
        child: Text(
          subtitle ?? currentOption.label,
          style: textTheme.bodySmall?.copyWith(
            color: cs.onSurfaceVariant,
            height: 1.25,
          ),
        ),
      ),
      onTap: enabled ? () => _showPicker(context) : null,
    );
  }

  /// Desktop: the options as a menu opening under the row, aligned to its
  /// right edge (where the current value is).
  Future<void> _showMenu(BuildContext context) async {
    final box = context.findRenderObject();
    final overlay = Overlay.maybeOf(context)?.context.findRenderObject();
    if (box is! RenderBox ||
        !box.attached ||
        overlay is! RenderBox ||
        options.isEmpty) {
      _showPicker(context);
      return;
    }
    final right = box.localToGlobal(
      Offset(box.size.width - 16, box.size.height - 4),
      ancestor: overlay,
    );
    final position = RelativeRect.fromRect(
      Rect.fromPoints(right, right),
      Offset.zero & overlay.size,
    );
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final picked = await showMenu<T>(
      context: context,
      position: position,
      constraints: const BoxConstraints(minWidth: 240, maxWidth: 400),
      items: <PopupMenuEntry<T>>[
        for (final opt in options)
          PopupMenuItem<T>(
            value: opt.value,
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: opt.value == value
                      ? Icon(
                          Icons.check_rounded,
                          size: AppIconSize.small,
                          color: cs.primary,
                        )
                      : null,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        opt.label,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: opt.value == value
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      if (opt.subtitle != null)
                        Text(
                          opt.subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    if (picked != null) onChanged(picked);
  }

  void _showPicker(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final dialogTheme = Theme.of(dialogContext);
        final cs = dialogTheme.colorScheme;
        final mediaQueryOrientation = MediaQuery.orientationOf(dialogContext);
        final mediaQuerySize = MediaQuery.sizeOf(dialogContext);
        final isLandscape = mediaQueryOrientation == Orientation.landscape;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sheet),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 440,
              maxHeight: isLandscape
                  ? mediaQuerySize.height * 0.85
                  : mediaQuerySize.height * 0.75,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      label,
                      style: dialogTheme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                  child: SingleChildScrollView(
                    child: RadioGroup<T>(
                      groupValue: value,
                      onChanged: (T? newValue) {
                        if (newValue != null) {
                          Navigator.of(dialogContext).pop();
                          onChanged(newValue);
                        }
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: options.map((opt) {
                          final isSelected = opt.value == value;
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            child: RadioListTile<T>(
                              activeColor: cs.primary,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 0,
                              ),
                              value: opt.value,
                              // groupValue and onChanged are removed from here
                              title: Text(
                                opt.label,
                                style: dialogTheme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: isSelected ? cs.primary : null,
                                ),
                              ),
                              subtitle: opt.subtitle != null
                                  ? Text(
                                      opt.subtitle!,
                                      style: dialogTheme.textTheme.bodySmall?.copyWith(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    )
                                  : null,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
