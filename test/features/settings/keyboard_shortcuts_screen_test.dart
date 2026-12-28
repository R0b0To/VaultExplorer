import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/data/models/keyboard_shortcut_bindings.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/features/settings/keyboard_shortcuts_screen.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations_en.dart';

import '../../helpers/settings_screen_harness.dart';

void main() {
  final l10n = AppLocalizationsEn();

  tearDown(() {
    appShortcutsNotifier.value = const KeyboardShortcutBindings();
  });

  testWidgets('lists groups, filters by chip and search query', (tester) async {
    await pumpSettingsScreen(
      tester,
      const KeyboardShortcutsScreen(),
      size: const Size(1000, 900),
    );

    expect(find.text(l10n.keyboardShortcutsGroupApp), findsWidgets);
    expect(find.text(l10n.keyboardShortcutsGroupFileBrowser), findsWidgets);
    expect(find.text(l10n.shortcutBrowserCopy), findsOneWidget);

    // Filter to Media Viewer only via chip.
    await tester.tap(find.widgetWithText(FilterChip, l10n.keyboardShortcutsGroupMediaViewer));
    await tester.pumpAndSettle();
    expect(find.text(l10n.shortcutMediaPlayPause), findsOneWidget);
    expect(find.text(l10n.shortcutBrowserCopy), findsNothing);

    // Every trailing pill stays visible and clickable without horizontal scrolling.
    for (final chipLabel in [
      l10n.keyboardShortcutsGroupComicReader,
      l10n.keyboardShortcutsGroupImageEditor,
      l10n.keyboardShortcutsGroupAuthenticator,
    ]) {
      final chip = find.widgetWithText(FilterChip, chipLabel);
      expect(chip, findsOneWidget);
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }

    // Clear chip back to All and search for "Refresh".
    await tester.tap(find.widgetWithText(FilterChip, l10n.keyboardShortcutsFilterAll));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'refresh');
    await tester.pumpAndSettle();
    expect(find.text(l10n.shortcutBrowserRefresh), findsNWidgets(2));
    expect(find.text(l10n.keyboardShortcutsGroupFileBrowser), findsWidgets);
    expect(find.text(l10n.keyboardShortcutsGroupAuthenticator), findsWidgets);
    expect(find.text(l10n.shortcutMediaPlayPause), findsNothing);
  });

  testWidgets('rebinds an action, resolves conflicts, clears, and resets', (
    tester,
  ) async {
    final container = await pumpSettingsScreen(
      tester,
      const KeyboardShortcutsScreen(initialGroup: ShortcutGroup.fileBrowser),
      size: const Size(1000, 900),
    );

    // Open rebind dialog for Refresh and press F6 (no conflict).
    await tester.tap(find.text(l10n.shortcutBrowserRefresh));
    await tester.pumpAndSettle();
    expect(find.text(l10n.keyboardShortcutsRebindPrompt), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.f6);
    await tester.pumpAndSettle();

    expect(
      container
          .read(appSettingsControllerProvider)
          .settings
          .keyboardShortcuts
          .primaryOf(ShortcutAction.browserRefresh),
      KeyBinding.of(LogicalKeyboardKey.f6),
    );
    expect(
      appShortcutsNotifier.value.primaryOf(ShortcutAction.browserRefresh),
      KeyBinding.of(LogicalKeyboardKey.f6),
    );

    // Open rebind dialog for Search and press F6 -> conflict prompt.
    await tester.tap(find.text(l10n.shortcutBrowserSearch));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.f6);
    await tester.pumpAndSettle();
    expect(find.text(l10n.keyboardShortcutsReplaceButton), findsOneWidget);

    await tester.tap(find.text(l10n.keyboardShortcutsReplaceButton));
    await tester.pumpAndSettle();

    final afterReplace = container
        .read(appSettingsControllerProvider)
        .settings
        .keyboardShortcuts;
    expect(
      afterReplace.primaryOf(ShortcutAction.browserSearch),
      KeyBinding.of(LogicalKeyboardKey.f6),
    );
    expect(afterReplace.primaryOf(ShortcutAction.browserRefresh), isNull);

    // Reset all through confirmation dialog.
    await tester.tap(find.text(l10n.keyboardShortcutsResetAll));
    await tester.pumpAndSettle();
    expect(find.text(l10n.keyboardShortcutsResetAllTitle), findsOneWidget);
    await tester.tap(
      find.widgetWithText(FilledButton, l10n.keyboardShortcutsResetAll),
    );
    await tester.pumpAndSettle();

    expect(
      container
          .read(appSettingsControllerProvider)
          .settings
          .keyboardShortcuts
          .hasCustomizations,
      isFalse,
    );
  });

  testWidgets('Escape cancels the rebind dialog and Clear unbinds', (
    tester,
  ) async {
    final container = await pumpSettingsScreen(
      tester,
      const KeyboardShortcutsScreen(initialGroup: ShortcutGroup.fileBrowser),
      size: const Size(1000, 900),
    );

    await tester.tap(find.text(l10n.shortcutBrowserCopy));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(
      container
          .read(appSettingsControllerProvider)
          .settings
          .keyboardShortcuts
          .hasCustomizations,
      isFalse,
    );

    await tester.tap(find.text(l10n.shortcutBrowserCopy));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.keyboardShortcutsClearButton));
    await tester.pumpAndSettle();

    expect(
      container
          .read(appSettingsControllerProvider)
          .settings
          .keyboardShortcuts
          .primaryOf(ShortcutAction.browserCopy),
      isNull,
    );
    expect(find.text(l10n.keyboardShortcutsUnboundLabel), findsOneWidget);
  });

  testWidgets('shows conflict banner when loaded with duplicate bindings', (
    tester,
  ) async {
    final dup = const KeyboardShortcutBindings()
        .withBinding(
          ShortcutAction.browserPaste,
          KeyBinding.of(LogicalKeyboardKey.keyC, primary: true),
        );
    await pumpSettingsScreen(
      tester,
      const KeyboardShortcutsScreen(initialGroup: ShortcutGroup.fileBrowser),
      initial: AppSettingsViewState(
        settings: AppSettings(keyboardShortcuts: dup),
        loading: false,
      ),
      size: const Size(1000, 900),
    );

    expect(
      find.text(l10n.keyboardShortcutsConflictBanner(2)),
      findsOneWidget,
    );
  });
}
