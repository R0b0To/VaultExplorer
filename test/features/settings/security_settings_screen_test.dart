import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/private_record_file.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/features/settings/app_settings_screen.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations_en.dart';

import '../../helpers/settings_screen_harness.dart';

/// Characterization tests for the parts of [SecuritySettingsScreen] that only
/// read and write [AppSettings]: the Auto-Lock Containers switch and timeout,
/// and the desktop "Don't save vault list" switch. Switching Auto-Lock
/// Containers off and on again must give back the timeout the person had.
///
/// Master Lock (password, PIN, pattern, biometrics), Block Screenshots and the
/// Android-only rows need platform channels, dialogs or a different platform
/// layout, so they are not covered here. Block Screenshots has its own test in
/// desktop_settings_modal_test.dart.
void main() {
  final l10n = AppLocalizationsEn();

  // "Don't save vault list" also flips a process-wide flag.
  late bool sessionOnlyMode;

  setUp(() => sessionOnlyMode = SessionOnlyMode.enabled);
  tearDown(() => SessionOnlyMode.enabled = sessionOnlyMode);

  AppSettings settingsOf(ProviderContainer container) =>
      container.read(appSettingsControllerProvider).settings;

  Future<ProviderContainer> pump(WidgetTester tester, {AppSettings? settings}) {
    return pumpSettingsScreen(
      tester,
      const SecuritySettingsScreen(),
      initial: AppSettingsViewState(
        settings: settings ?? AppSettings(),
        loading: false,
      ),
    );
  }

  /// The timeout picker row's current value, as the text shown on that row.
  Finder timeoutValue(String label) => find.descendant(
    of: find.widgetWithText(ListTile, l10n.autoLockTimeoutLabel),
    matching: find.text(label),
  );

  testWidgets('shows the desktop rows and leaves the Android-only one out', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text(l10n.masterLockTitle), findsOneWidget);
    expect(find.text(l10n.autoLockContainersTitle), findsOneWidget);
    expect(find.text(l10n.sessionOnlyVaultsTitle), findsOneWidget);
    expect(find.text(l10n.closeToTrayTitle), findsOneWidget);
    // Two-factor authentication is offered on every platform.
    expect(find.text(l10n.authenticatorEnableTitle), findsOneWidget);

    expect(find.text(l10n.cacheDerivedKeysTitle), findsNothing);
    // Needs a master credential to exist.
    expect(find.text(l10n.unlockCredentialsLabel), findsNothing);
  });

  group('Auto-Lock Containers', () {
    testWidgets('is on by default, locking immediately', (tester) async {
      final container = await pump(tester);

      expect(settingsOf(container).lockContainersOnScreenLock, isTrue);
      expect(settingsOf(container).autoLockMins, 0);
      expect(timeoutValue(l10n.immediately), findsOneWidget);
    });

    testWidgets('turning it off hides the picker and keeps the choice', (
      tester,
    ) async {
      final container = await pump(
        tester,
        settings: AppSettings(autoLockMins: 15, autoLockScreenLockOnly: true),
      );
      expect(find.text(l10n.autoLockTimeoutLabel), findsOneWidget);

      await tester.tap(find.text(l10n.autoLockContainersTitle));
      await tester.pumpAndSettle();

      final settings = settingsOf(container);
      expect(settings.lockContainersOnScreenLock, isFalse);
      expect(settings.autoLockMins, 15);
      expect(settings.autoLockScreenLockOnly, isTrue);
      expect(find.text(l10n.autoLockTimeoutLabel), findsNothing);
    });

    testWidgets('turning it back on restores the timeout it had', (
      tester,
    ) async {
      final container = await pump(
        tester,
        settings: AppSettings(autoLockMins: 15),
      );

      await tester.tap(find.text(l10n.autoLockContainersTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.autoLockContainersTitle));
      await tester.pumpAndSettle();

      expect(settingsOf(container).lockContainersOnScreenLock, isTrue);
      expect(settingsOf(container).autoLockMins, 15);
      expect(timeoutValue(l10n.nMinutes(15)), findsOneWidget);
    });

    testWidgets('turning it back on restores "screen lock only"', (
      tester,
    ) async {
      final container = await pump(
        tester,
        settings: AppSettings(autoLockScreenLockOnly: true),
      );

      await tester.tap(find.text(l10n.autoLockContainersTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.autoLockContainersTitle));
      await tester.pumpAndSettle();

      expect(settingsOf(container).autoLockScreenLockOnly, isTrue);
      expect(
        timeoutValue(l10n.screenLockOnlyAutoLockOption),
        findsOneWidget,
      );
    });

    testWidgets('turning it on with no timeout set locks immediately', (
      tester,
    ) async {
      // The same as a fresh install, and what the picker then shows.
      final container = await pump(
        tester,
        settings: AppSettings(lockContainersOnScreenLock: false),
      );

      await tester.tap(find.text(l10n.autoLockContainersTitle));
      await tester.pumpAndSettle();

      expect(settingsOf(container).lockContainersOnScreenLock, isTrue);
      expect(settingsOf(container).autoLockMins, 0);
      expect(timeoutValue(l10n.immediately), findsOneWidget);
    });

    testWidgets('turning it on keeps a timeout that is already set', (
      tester,
    ) async {
      final container = await pump(
        tester,
        settings: AppSettings(
          lockContainersOnScreenLock: false,
          autoLockMins: 15,
        ),
      );
      expect(find.text(l10n.autoLockTimeoutLabel), findsNothing);

      await tester.tap(find.text(l10n.autoLockContainersTitle));
      await tester.pumpAndSettle();

      expect(settingsOf(container).lockContainersOnScreenLock, isTrue);
      expect(settingsOf(container).autoLockMins, 15);
      expect(timeoutValue(l10n.nMinutes(15)), findsOneWidget);
    });

    testWidgets('choosing a duration writes the minutes', (tester) async {
      final container = await pump(tester);

      await chooseFromPicker(
        tester,
        rowLabel: l10n.autoLockTimeoutLabel,
        itemType: PopupMenuItem<int>,
        optionLabel: l10n.nMinutes(10),
      );
      expect(settingsOf(container).autoLockMins, 10);
      expect(settingsOf(container).autoLockScreenLockOnly, isFalse);

      await chooseFromPicker(
        tester,
        rowLabel: l10n.autoLockTimeoutLabel,
        itemType: PopupMenuItem<int>,
        optionLabel: l10n.nHours(1),
      );
      expect(settingsOf(container).autoLockMins, 60);
    });

    testWidgets('choosing a duration replaces "screen lock only"', (
      tester,
    ) async {
      final container = await pump(
        tester,
        settings: AppSettings(autoLockScreenLockOnly: true),
      );
      expect(
        timeoutValue(l10n.screenLockOnlyAutoLockOption),
        findsOneWidget,
      );

      await chooseFromPicker(
        tester,
        rowLabel: l10n.autoLockTimeoutLabel,
        itemType: PopupMenuItem<int>,
        optionLabel: l10n.nMinutes(5),
      );

      expect(settingsOf(container).autoLockMins, 5);
      expect(settingsOf(container).autoLockScreenLockOnly, isFalse);
    });
  });

  testWidgets("Don't save vault list writes the setting and the live flag", (
    tester,
  ) async {
    final container = await pump(tester);
    expect(settingsOf(container).sessionOnlyVaults, isFalse);

    await tester.tap(find.text(l10n.sessionOnlyVaultsTitle));
    await tester.pumpAndSettle();
    expect(settingsOf(container).sessionOnlyVaults, isTrue);
    expect(SessionOnlyMode.enabled, isTrue);

    await tester.tap(find.text(l10n.sessionOnlyVaultsTitle));
    await tester.pumpAndSettle();
    expect(settingsOf(container).sessionOnlyVaults, isFalse);
    expect(SessionOnlyMode.enabled, isFalse);
  });

  testWidgets('the PIN scramble and pattern trace switches start off', (
    tester,
  ) async {
    final container = await pump(tester);
    expect(settingsOf(container).scramblePinPad, isFalse);
    expect(settingsOf(container).hidePatternTrace, isFalse);

    await tester.tap(find.text(l10n.scramblePinPadTitle));
    await tester.tap(find.text(l10n.hidePatternTraceTitle));
    await tester.pumpAndSettle();

    expect(settingsOf(container).scramblePinPad, isTrue);
    expect(settingsOf(container).hidePatternTrace, isTrue);
  });
}
