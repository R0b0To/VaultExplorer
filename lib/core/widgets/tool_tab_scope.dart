import 'package:material_ui/material_ui.dart';

/// Marks a tool widget that is hosted directly inside a workspace tab rather
/// than pushed onto a route [Navigator].
///
/// Embedded tools omit route-level back buttons and redundant outer chrome,
/// and close their tab via [onCloseTab] instead of calling [Navigator.pop].
class ToolTabScope extends InheritedWidget {
  final VoidCallback onCloseTab;

  const ToolTabScope({
    super.key,
    required this.onCloseTab,
    required super.child,
  });

  static ToolTabScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ToolTabScope>();

  @override
  bool updateShouldNotify(ToolTabScope oldWidget) => false;
}
