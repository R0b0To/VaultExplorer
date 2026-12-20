import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/widgets/desktop_window_title_bar.dart';

/// The row of browser tabs at the top of a desktop window that keeps its
/// native title bar (Linux, macOS, or a Windows window with the system
/// caption): the sidebar toggle at the left, then the tabs. It looks like
/// [DesktopWindowTitleBar] without the caption buttons, so the sidebar and
/// the navigation row can sit under it the same way on every desktop.
class DesktopTabsRow extends StatelessWidget {
  const DesktopTabsRow({
    super.key,
    required this.leading,
    required this.leadingWidth,
    required this.tabs,
    this.height = kDesktopTitleBarHeight,
  });

  final Widget leading;
  final double leadingWidth;
  final Widget tabs;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: desktopTabStripColor(Theme.of(context).colorScheme),
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            SizedBox(width: leadingWidth, height: height, child: leading),
            Expanded(child: tabs),
          ],
        ),
      ),
    );
  }
}
