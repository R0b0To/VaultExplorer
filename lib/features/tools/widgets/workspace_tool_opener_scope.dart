import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/tabs/models/workspace_tab.dart';

/// Exposes desktop workspace tool-tab opening actions to descendant toolbeds
/// such as [DashboardToolsMenuButton] without tying dashboard widgets directly
/// to shell implementations.
class WorkspaceToolOpenerScope extends InheritedWidget {
  final void Function(ToolType toolType, {Map<String, dynamic>? args})
  onOpenToolTab;
  final VoidCallback? onOpenToolsCatalog;

  const WorkspaceToolOpenerScope({
    super.key,
    required this.onOpenToolTab,
    this.onOpenToolsCatalog,
    required super.child,
  });

  static WorkspaceToolOpenerScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WorkspaceToolOpenerScope>();

  @override
  bool updateShouldNotify(WorkspaceToolOpenerScope oldWidget) =>
      onOpenToolTab != oldWidget.onOpenToolTab ||
      onOpenToolsCatalog != oldWidget.onOpenToolsCatalog;
}
