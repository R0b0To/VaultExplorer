import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Carried in the render tree by [MarqueeExclusionArea].
class MarqueeExclusionMetadata {
  const MarqueeExclusionMetadata();
}

/// Marks a part of a list that sits inside the selection container but is not
/// part of the items, such as the column header of the details table.
///
/// A mouse press that lands on blank space inside the selection container
/// starts a marquee selection, and letting go of it without moving clears the
/// selection. That is right for the empty stretch of a row or the blank space
/// under the last row, but not for the header: dragging a column divider would
/// sweep a marquee over the rows below it, and clicking a label to sort would
/// drop the selection. A press that goes through this widget starts neither.
class MarqueeExclusionArea extends StatelessWidget {
  const MarqueeExclusionArea({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MetaData(
      metaData: const MarqueeExclusionMetadata(),
      behavior: HitTestBehavior.translucent,
      child: child,
    );
  }
}

/// Whether [result] (a hit test through the selection container) went through
/// a [MarqueeExclusionArea].
bool hitPathHasMarqueeExclusion(HitTestResult result) {
  for (final entry in result.path) {
    final target = entry.target;
    if (target is RenderMetaData && target.metaData is MarqueeExclusionMetadata) {
      return true;
    }
  }
  return false;
}
