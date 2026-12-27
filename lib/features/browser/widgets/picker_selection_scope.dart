import 'package:material_ui/material_ui.dart';

/// Marks the file tiles below as being shown in a picker: every selectable
/// file carries a selection circle, ticked or not, and folders carry none
/// because they can only be opened.
class PickerSelectionScope extends InheritedWidget {
  const PickerSelectionScope({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PickerSelectionScope>() !=
      null;

  @override
  bool updateShouldNotify(PickerSelectionScope oldWidget) => false;
}
