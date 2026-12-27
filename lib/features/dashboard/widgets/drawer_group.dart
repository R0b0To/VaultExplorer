import 'package:material_ui/material_ui.dart';

/// A run of related rows of the side menu (vaults, storage locations,
/// category shortcuts). Flat, like the navigation pane of a file manager: no
/// panel, no rounded corners, just a hairline that separates it from the
/// group above.
///
/// The rows keep their ink effects: they draw on the menu's own surface.
class DrawerGroup extends StatelessWidget {
  const DrawerGroup({super.key, required this.children, this.divider = true});

  final List<Widget> children;

  /// Whether a hairline is drawn above the group. The first group of the menu
  /// leaves it out, since there is nothing above it to separate it from.
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (divider)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Divider(
              height: 1,
              thickness: 1,
              color: cs.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    );
  }
}
