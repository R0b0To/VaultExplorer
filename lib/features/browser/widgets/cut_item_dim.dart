import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/data/services/cross_container_clipboard.dart';

/// The key an item is looked up by in [cutItemKeysProvider]: its volume and
/// its full path inside that volume.
String cutItemKey(int volId, String path) => '$volId|$path';

/// The items that are cut right now (staged for a move), as [cutItemKey]s.
///
/// Worked out once per clipboard change, so each tile only asks whether its
/// own key is in the set. Checking the clipboard's item list tile by tile
/// would be quadratic for a big cut in a big folder. Empty for a copy and for
/// the archive staging the clipboard is also used for: only a cut dims.
final cutItemKeysProvider = Provider<Set<String>>((ref) {
  final clip = ref.watch(crossContainerClipboardProvider);
  if (!clip.isCutOperation || clip.items.isEmpty) return const <String>{};
  final keys = <String>{};
  for (final item in clip.items) {
    final volId = item.volId ?? clip.sourceVolId;
    if (volId != null) keys.add(cutItemKey(volId, item.path));
  }
  return keys;
});

/// Draws [child] faded while the item at [volId]/[path] is cut, the way a
/// desktop file manager shows what a paste will move.
///
/// The child is always under the same [AnimatedOpacity], so an item being cut
/// or pasted never re-parents it (file tiles own stateful thumbnail
/// subtrees); at full opacity it paints no extra layer.
class CutItemDim extends ConsumerWidget {
  const CutItemDim({
    super.key,
    required this.volId,
    required this.path,
    required this.child,
  });

  /// The volume the item is on. Null (not known) never dims.
  final int? volId;

  /// The item's full path inside its volume.
  final String path;

  final Widget child;

  /// How much of a cut item is still visible.
  static const double cutOpacity = 0.5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = volId;
    final isCut = ref.watch(
      cutItemKeysProvider.select(
        (keys) => id != null && keys.contains(cutItemKey(id, path)),
      ),
    );
    return AnimatedOpacity(
      opacity: isCut ? cutOpacity : 1.0,
      duration: const Duration(milliseconds: 150),
      child: child,
    );
  }
}
