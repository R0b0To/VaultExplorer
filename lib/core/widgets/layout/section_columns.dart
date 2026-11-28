import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/widgets/layout/section_card.dart';

/// Lays a settings-style list out in side-by-side columns.
///
/// Settings pages are written as one flat list: a [SectionHeader], the
/// [SectionCard] under it, a spacer, the next header, and so on. On a phone
/// that is one column. In a wide desktop pane the same list reads better as
/// two columns of sections, so this groups the flat list back into its
/// sections and deals them out to the columns.
///
/// Every section stays in one piece (a header is never separated from its
/// card) and keeps its children in their original order, so the widget tree
/// order inside a section is the same as in the single column. A section goes
/// to whichever column is shortest so far, which fills the columns evenly
/// instead of leaving the left one long and the right one short.
///
/// Anything before the first [SectionHeader] (a banner, a notice) is not part
/// of a section and spans the full width above the columns.
///
/// With one column this is a plain stretched [Column], so a caller can use it
/// unconditionally.
class SectionColumns extends StatelessWidget {
  const SectionColumns({
    super.key,
    required this.children,
    required this.columns,
    this.columnGap = 24,
  }) : assert(columns >= 1);

  final List<Widget> children;
  final int columns;
  final double columnGap;

  /// Splits [children] into the widgets before the first [SectionHeader] and
  /// the sections that follow, each starting with its header.
  static ({List<Widget> lead, List<List<Widget>> sections}) splitSections(
    List<Widget> children,
  ) {
    final lead = <Widget>[];
    final sections = <List<Widget>>[];
    for (final child in children) {
      if (child is SectionHeader) {
        sections.add(<Widget>[child]);
      } else if (sections.isEmpty) {
        lead.add(child);
      } else {
        sections.last.add(child);
      }
    }
    return (lead: lead, sections: sections);
  }

  /// A rough height for [section], in rows: enough to tell a section with
  /// one switch from one with eight, which is all the balancing needs.
  static double weightOf(List<Widget> section) {
    var weight = 0.0;
    for (final widget in section) {
      if (widget is SectionHeader) {
        weight += 1.2;
      } else if (widget is SectionCard) {
        weight += math.max(1, widget.children.length);
      } else {
        weight += 1;
      }
    }
    return weight;
  }

  @override
  Widget build(BuildContext context) {
    if (columns <= 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }

    final split = splitSections(children);
    final stacks = List.generate(columns, (_) => <Widget>[]);
    final heights = List<double>.filled(columns, 0);
    for (final section in split.sections) {
      var target = 0;
      for (var i = 1; i < columns; i++) {
        if (heights[i] < heights[target]) target = i;
      }
      stacks[target].addAll(section);
      heights[target] += weightOf(section);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...split.lead,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < columns; i++) ...[
              if (i > 0) SizedBox(width: columnGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: stacks[i],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
