import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:vaultexplorer/core/models/keyboard_shortcut_bindings.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';

/// Registered by `main()` so `core/` and other features can open the keyboard
/// shortcut map without importing `features/settings/keyboard_shortcuts_screen.dart`.
Future<void> Function(BuildContext context, {ShortcutGroup? initialGroup})?
    keyboardShortcutsModalLauncher;

/// Opens the keyboard shortcut map through [keyboardShortcutsModalLauncher].
Future<void> openKeyboardShortcutsModal(
  BuildContext context, {
  ShortcutGroup? initialGroup,
}) async {
  final launcher = keyboardShortcutsModalLauncher;
  if (launcher == null) return;
  await launcher(context, initialGroup: initialGroup);
}

/// [keys] as the platform writes them. They are given with Ctrl for the
/// primary modifier; on macOS that reads as the Command key, as the key
/// handlers already take either.
String shortcutKeys(String keys) {
  final isMac = !kIsWeb && Platform.isMacOS;
  return isMac ? keys.replaceAll('Ctrl+', '⌘') : keys;
}

/// [label] with its keyboard shortcut after it, as in "Copy (Ctrl+C)", for a
/// tooltip on a desktop. Elsewhere there is no keyboard to point at, so
/// [label] comes back as it is.
String withShortcut(String label, String keys) =>
    PlatformFeatures.isDesktop ? '$label (${shortcutKeys(keys)})' : label;

/// [label] followed by the live key binding for [action] on desktop, or
/// [label] alone when [action] is unbound or there is no desktop keyboard.
String withActionShortcut(
  String label,
  ShortcutAction action, {
  KeyboardShortcutBindings? bindings,
  required bool isMac,
}) {
  if (!PlatformFeatures.isDesktop) return label;
  final tip = (bindings ?? appShortcutsNotifier.value).tooltipLabel(
    action,
    isMac: isMac,
  );
  return tip == null ? label : '$label ($tip)';
}

const List<LogicalKeyboardKey> _digitKeys = [
  LogicalKeyboardKey.digit1,
  LogicalKeyboardKey.digit2,
  LogicalKeyboardKey.digit3,
  LogicalKeyboardKey.digit4,
  LogicalKeyboardKey.digit5,
  LogicalKeyboardKey.digit6,
  LogicalKeyboardKey.digit7,
  LogicalKeyboardKey.digit8,
  LogicalKeyboardKey.digit9,
];

/// The 1 to 9 on [key], or null for any other key. With the primary modifier
/// these jump to a tab by position, as in a browser.
int? tabNumberOfKey(LogicalKeyboardKey key) {
  final index = _digitKeys.indexOf(key);
  return index < 0 ? null : index + 1;
}

/// The position of the tab that Ctrl+[number] opens among [tabCount] tabs, or
/// null when there is no such tab. As in a browser, 9 is always the last tab
/// rather than the ninth.
int? tabIndexForNumber(int number, int tabCount) {
  if (tabCount <= 0 || number < 1 || number > 9) return null;
  if (number == 9) return tabCount - 1;
  return number <= tabCount ? number - 1 : null;
}
