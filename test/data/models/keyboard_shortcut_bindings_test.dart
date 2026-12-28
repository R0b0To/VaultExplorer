import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/utils/keyboard_shortcuts.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/data/models/file_item_action.dart';
import 'package:vaultexplorer/data/models/keyboard_shortcut_bindings.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';

void main() {
  tearDown(() {
    appShortcutsNotifier.value = const KeyboardShortcutBindings();
    PlatformFeatures.debugIsDesktopOverride = null;
  });

  group('KeyBinding', () {
    test('serializes and parses round-trip for modifiers and plain keys', () {
      const bindings = [
        KeyBinding(keyId: 0x00000000063, primary: true),
        KeyBinding(keyId: 0x0000000006e, primary: true, shift: true),
        KeyBinding(keyId: 0x00100000009, ctrl: true, shift: true),
        KeyBinding(keyId: 0x00100000302, alt: true),
        KeyBinding(keyId: 0x00100000801),
      ];
      for (final b in bindings) {
        final parsed = KeyBinding.tryParse(b.serialize());
        expect(parsed, b);
      }
    });

    test('rejects malformed strings and modifier-only keys', () {
      expect(KeyBinding.tryParse(''), isNull);
      expect(KeyBinding.tryParse('primary+nothex'), isNull);
      expect(KeyBinding.tryParse('super+0x61'), isNull);
      expect(
        KeyBinding.tryParse('0x${LogicalKeyboardKey.controlLeft.keyId.toRadixString(16)}'),
        isNull,
      );
      expect(KeyBinding.isModifierKey(LogicalKeyboardKey.shiftLeft), isTrue);
      expect(KeyBinding.isModifierKey(LogicalKeyboardKey.keyA), isFalse);
    });

    test('formats keycaps and labels per platform', () {
      final ctrlShiftN = KeyBinding.of(
        LogicalKeyboardKey.keyN,
        primary: true,
        shift: true,
      );
      expect(ctrlShiftN.keycaps(isMac: false), ['Ctrl', 'Shift', 'N']);
      expect(ctrlShiftN.format(isMac: false), 'Ctrl+Shift+N');
      expect(ctrlShiftN.keycaps(isMac: true), ['⇧', '⌘', 'N']);
      expect(ctrlShiftN.format(isMac: true), '⇧⌘N');

      final ctrlTab = KeyBinding.of(LogicalKeyboardKey.tab, ctrl: true);
      expect(ctrlTab.format(isMac: true), 'Ctrl+Tab');
      expect(ctrlTab.format(isMac: false), 'Ctrl+Tab');

      final altLeft = KeyBinding.of(LogicalKeyboardKey.arrowLeft, alt: true);
      expect(altLeft.format(isMac: false), 'Alt+←');
      expect(altLeft.format(isMac: true), '⌥←');
    });

    test('distinguishes primary vs ctrl on macOS for conflicts', () {
      final primaryTab = KeyBinding.of(LogicalKeyboardKey.tab, primary: true);
      final ctrlTab = KeyBinding.of(LogicalKeyboardKey.tab, ctrl: true);
      expect(primaryTab.conflictsWith(ctrlTab, isMac: false), isTrue);
      expect(primaryTab.conflictsWith(ctrlTab, isMac: true), isFalse);
    });
  });

  group('KeyboardShortcutBindings', () {
    test('defaults include secondary alternate bindings', () {
      const bindings = KeyboardShortcutBindings();
      expect(
        bindings.activeBindingsOf(ShortcutAction.browserUp),
        containsAll([
          KeyBinding.of(LogicalKeyboardKey.arrowUp, alt: true),
          KeyBinding.of(LogicalKeyboardKey.backspace),
        ]),
      );
      expect(
        bindings.displayAlternatesOf(ShortcutAction.browserUp, isMac: false),
        ['Backspace'],
      );
      expect(
        bindings.displayAlternatesOf(ShortcutAction.pdfZoomIn, isMac: false),
        isEmpty,
      );
    });

    test('rebinding drops default alternates and rebinding to default clears override', () {
      final custom = KeyBinding.of(LogicalKeyboardKey.keyU, alt: true);
      final rebound = const KeyboardShortcutBindings().withBinding(
        ShortcutAction.browserUp,
        custom,
      );
      expect(rebound.isCustomized(ShortcutAction.browserUp), isTrue);
      expect(rebound.activeBindingsOf(ShortcutAction.browserUp), [custom]);
      expect(
        rebound.displayAlternatesOf(ShortcutAction.browserUp, isMac: false),
        isEmpty,
      );

      final backToDefault = rebound.withBinding(
        ShortcutAction.browserUp,
        ShortcutAction.browserUp.defaultBinding,
      );
      expect(backToDefault.hasCustomizations, isFalse);
      expect(backToDefault.toJson(), isEmpty);
    });

    test('unbinding persists empty string and clears tooltip label', () {
      final unbound = const KeyboardShortcutBindings().withBinding(
        ShortcutAction.browserCopy,
        null,
      );
      expect(unbound.primaryOf(ShortcutAction.browserCopy), isNull);
      expect(unbound.activeBindingsOf(ShortcutAction.browserCopy), isEmpty);
      expect(unbound.tooltipLabel(ShortcutAction.browserCopy, isMac: false), isNull);
      expect(unbound.toJson(), {'browser.copy': ''});

      final restored = KeyboardShortcutBindings.fromJson(unbound.toJson());
      expect(restored, unbound);
      expect(restored.primaryOf(ShortcutAction.browserCopy), isNull);

      PlatformFeatures.debugIsDesktopOverride = true;
      expect(
        withActionShortcut(
          'Copy',
          ShortcutAction.browserCopy,
          bindings: restored,
          isMac: false,
        ),
        'Copy',
      );
      expect(
        FileItemAction.copy.shortcutIn(restored, isMac: false),
        isNull,
      );
    });

    test('conflict detection respects overlapping scopes', () {
      const bindings = KeyboardShortcutBindings();
      // Same group conflict (browser.copy vs browser.paste).
      final sameGroup = bindings.conflictsFor(
        ShortcutAction.browserPaste,
        KeyBinding.of(LogicalKeyboardKey.keyC, primary: true),
        isMac: false,
        isDesktop: true,
      );
      expect(sameGroup.map((c) => c.action), [ShortcutAction.browserCopy]);

      // App + FileManager overlap (tab.new vs browser.copy).
      final crossScope = bindings.conflictsFor(
        ShortcutAction.browserCopy,
        KeyBinding.of(LogicalKeyboardKey.keyT, primary: true),
        isMac: false,
        isDesktop: true,
      );
      expect(crossScope.map((c) => c.action), [ShortcutAction.tabNew]);

      // Separate modal routes do NOT conflict (editor.save vs browser.copy).
      final separate = bindings.conflictsFor(
        ShortcutAction.editorSave,
        KeyBinding.of(LogicalKeyboardKey.keyC, primary: true),
        isMac: false,
        isDesktop: true,
      );
      expect(separate, isEmpty);

      // Default alternate conflict detection (browser.editPath has Alt+D / F4).
      final altConflict = bindings.conflictsFor(
        ShortcutAction.browserRefresh,
        KeyBinding.of(LogicalKeyboardKey.f4),
        isMac: false,
        isDesktop: true,
      );
      expect(altConflict.single.action, ShortcutAction.browserEditPath);
      expect(altConflict.single.isAlternate, isTrue);
    });

    test('replaceConflicts rebinds target and unbinds conflicting actions', () {
      final target = KeyBinding.of(LogicalKeyboardKey.keyC, primary: true);
      final updated = const KeyboardShortcutBindings().replaceConflicts(
        ShortcutAction.browserPaste,
        target,
        [ShortcutAction.browserCopy],
      );
      expect(updated.primaryOf(ShortcutAction.browserPaste), target);
      expect(updated.primaryOf(ShortcutAction.browserCopy), isNull);
      expect(
        updated.allConflicts(isMac: false, isDesktop: true),
        isEmpty,
      );
    });

    test('fromJson ignores unknown ids and invalid bindings safely', () {
      final restored = KeyboardShortcutBindings.fromJson({
        'nonexistent.action': '0x61',
        'browser.copy': 'not-a-binding',
        'browser.paste': 123,
        'browser.refresh': 'primary+0x${LogicalKeyboardKey.keyR.keyId.toRadixString(16)}',
      });
      expect(restored.customizationCount, 1);
      expect(
        restored.primaryOf(ShortcutAction.browserRefresh),
        KeyBinding.of(LogicalKeyboardKey.keyR, primary: true),
      );
    });

    test('default shortcuts have no conflicts on desktop or macOS', () {
      const bindings = KeyboardShortcutBindings();
      expect(
        bindings.allConflicts(isMac: false, isDesktop: true),
        isEmpty,
      );
      expect(
        bindings.allConflicts(isMac: true, isDesktop: true),
        isEmpty,
      );
    });

    test('AppSettings preserves keyboardShortcuts in configurationToJson only', () {
      final custom = const KeyboardShortcutBindings().withBinding(
        ShortcutAction.appShowShortcuts,
        KeyBinding.of(LogicalKeyboardKey.f2),
      );
      final settings = AppSettings(keyboardShortcuts: custom);
      expect(settings.configurationToJson(), contains('keyboardShortcuts'));
      expect(settings.interfaceToJson(), isNot(contains('keyboardShortcuts')));

      final restored = AppSettings.fromJson(settings.toJson());
      expect(restored.keyboardShortcuts, custom);
    });
  });
}
