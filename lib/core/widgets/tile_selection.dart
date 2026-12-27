import 'package:material_ui/material_ui.dart';

abstract final class TileSelectionStyle {
  static Color selectedBackground(ColorScheme cs) =>
      cs.primaryContainer.withValues(alpha: 0.3);
  static const contentPadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 4,
  );
  /// Name weight is deliberately the same selected or not: a heavier weight
  /// widens the glyphs, so selecting a row would visibly shift/reflow its name.
  static const FontWeight titleWeight = FontWeight.normal;
  static Color leadingIconColor(
    ColorScheme cs, {
    required bool selected,
    required Color unselectedColor,
  }) => selected ? cs.primary : unselectedColor;
}

class TileSelectionIndicator extends StatelessWidget {
  final bool selected;
  const TileSelectionIndicator({super.key, required this.selected});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Icon(
      selected
          ? Icons.check_circle_rounded
          : Icons.radio_button_unchecked_rounded,
      size: 20,
      color: selected ? cs.primary : cs.outline,
    );
  }
}
