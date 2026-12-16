import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/responsive.dart';

/// Frames the content that sits beside the docked sidebar.
///
/// The content only has the width beside the sidebar. Telling it so keeps
/// every width-based decision inside (dual pane, grid columns, two-column
/// pages) honest instead of counting the sidebar's room as its own. The
/// sidebar already consumed the left system inset. This is its own widget so
/// that depending on the full `MediaQuery` (keyboard, insets) rebuilds only
/// this thin frame, never the whole shell.
class DockedContentFrame extends StatelessWidget {
  const DockedContentFrame({
    super.key,
    required this.consumedWidth,
    required this.child,
    this.present = true,
  });

  final double consumedWidth;
  final Widget child;

  /// Whether the sidebar is showing. A hidden sidebar consumes no width and no
  /// inset, and [DockedSidebarScope.of] reports false, but the frame stays in
  /// the tree so the content keeps its state while the sidebar comes and goes.
  final bool present;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return MediaQuery(
      data: mq.copyWith(
        size: Size(mq.size.width - consumedWidth, mq.size.height),
        // The sidebar consumed the left inset; with it hidden the content
        // reaches the window edge and needs the inset itself.
        padding: present ? mq.padding.copyWith(left: 0) : mq.padding,
        viewPadding: present
            ? mq.viewPadding.copyWith(left: 0)
            : mq.viewPadding,
      ),
      child: DockedSidebarScope(present: present, child: child),
    );
  }
}
