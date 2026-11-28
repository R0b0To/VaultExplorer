import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/widgets/layout/section_columns.dart';

/// The scrolling body of a settings hub (Security, Storage, File handling,
/// Appearance, Advanced).
///
/// Pushed as a page of its own (phone, small window) it is the familiar single
/// centred column. Embedded in the wide layout's detail pane it is left-aligned
/// under the page title, and once the pane is wide enough for two readable
/// columns the sections are dealt out side by side (see [SectionColumns])
/// instead of leaving a 680 px strip on the left and the rest of the window
/// empty.
///
/// [children] is the same flat list of [SectionHeader] / [SectionCard] rows the
/// hubs always built, so a hub only swaps its `Align > ConstrainedBox >
/// ListView` wrapper for this widget.
class SettingsPageBody extends StatelessWidget {
  const SettingsPageBody({
    super.key,
    required this.embedded,
    required this.children,
  });

  /// True when shown in the wide layout's detail pane.
  final bool embedded;
  final List<Widget> children;

  /// Widest a pushed hub page grows (centred).
  static const double pushedMaxWidth = 800;

  /// Widest the single column grows in the detail pane.
  static const double singleColumnMaxWidth = 680;

  /// Narrowest a column may be before the pane falls back to one column.
  static const double minColumnWidth = 400;

  /// Space between the two columns.
  static const double columnGap = 24;

  /// Widest the two columns grow together; past it the pane keeps its empty
  /// right-hand margin rather than stretching rows across the window.
  static const double maxContentWidth = 1240;

  static const EdgeInsets _pushedPadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 12,
  );
  static const EdgeInsets _embeddedPadding = EdgeInsets.symmetric(
    horizontal: 24,
    vertical: 12,
  );

  /// How many columns a detail pane [paneWidth] wide gets: two once each
  /// column can be at least [minColumnWidth] wide, otherwise one.
  static int columnsFor(double paneWidth) {
    final available = paneWidth - _embeddedPadding.horizontal;
    return available >= minColumnWidth * 2 + columnGap ? 2 : 1;
  }

  @override
  Widget build(BuildContext context) {
    if (!embedded) {
      return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: pushedMaxWidth),
          child: ListView(padding: _pushedPadding, children: children),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = columnsFor(constraints.maxWidth);
        if (columns == 1) {
          return Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: singleColumnMaxWidth),
              child: ListView(padding: _embeddedPadding, children: children),
            ),
          );
        }
        return Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxContentWidth + _embeddedPadding.horizontal,
            ),
            child: ListView(
              padding: _embeddedPadding,
              children: [
                SectionColumns(
                  columns: columns,
                  columnGap: columnGap,
                  children: children,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
