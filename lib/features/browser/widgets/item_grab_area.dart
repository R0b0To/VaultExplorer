import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Marks the part of a list row that grabs the item: its icon and its name.
///
/// In the details table the rest of the row (the empty stretch after the
/// name, and the date and size columns) is not part of the item's grab area:
/// a mouse press there starts a marquee selection instead of dragging the
/// item, as in a desktop file manager. A plain click there still selects or
/// opens the row as before.
class ItemGrabMetadata {
  const ItemGrabMetadata();
}

class ItemGrabArea extends StatelessWidget {
  const ItemGrabArea({super.key, required this.child, this.enabled = true});

  final Widget child;

  /// Rows that do not use the marquee-from-gaps behaviour leave this off and
  /// are drawn exactly as before.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return MetaData(
      metaData: const ItemGrabMetadata(),
      behavior: HitTestBehavior.translucent,
      child: child,
    );
  }
}

/// Whether [result] (a hit test through a row) went through an
/// [ItemGrabArea].
bool hitPathHasItemGrabArea(HitTestResult result) {
  for (final entry in result.path) {
    final target = entry.target;
    if (target is RenderMetaData && target.metaData is ItemGrabMetadata) {
      return true;
    }
  }
  return false;
}

/// Whether a press at [globalPosition] lands on the grab area of the row that
/// owns [context]. True when that cannot be told (not laid out yet), so a
/// press never loses its drag by accident.
bool pressIsOnItemGrabArea(BuildContext context, Offset globalPosition) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.attached || !box.hasSize) return true;
  final result = BoxHitTestResult();
  box.hitTest(result, position: box.globalToLocal(globalPosition));
  return hitPathHasItemGrabArea(result);
}
