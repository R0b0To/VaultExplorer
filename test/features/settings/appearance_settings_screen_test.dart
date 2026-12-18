import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/app/vault_explorer_app.dart';
import 'package:vaultexplorer/core/theme/music_player_look_preferences.dart';
import 'package:vaultexplorer/core/theme/predictive_back_preference.dart';
import 'package:vaultexplorer/core/widgets/feedback/app_toast.dart';
import 'package:vaultexplorer/data/models/container_sort_mode.dart';
import 'package:vaultexplorer/data/models/toast_mode.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/features/settings/app_settings_screen.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations_en.dart';

import '../../helpers/settings_screen_harness.dart';

/// Characterization tests for [AppearanceSettingsScreen]: every control writes
/// the right [AppSettings] field, the ones that apply live also update their
/// process-wide notifier, and the rows that depend on the Android version are
/// shown or hidden accordingly.
void main() {
  final l10n = AppLocalizationsEn();

  // The screen mirrors several settings into process-wide notifiers, so put
  // them back after each test.
  late ThemeMode themeMode;
  late bool dynamicColor;
  late Locale? locale;
  late bool predictiveBack;
  late ToastMode toastMode;
  late bool waveform;
  late bool ambient;

  setUp(() {
    themeMode = appThemeModeNotifier.value;
    dynamicColor = appUseDynamicColorNotifier.value;
    locale = appLocaleNotifier.value;
    predictiveBack = appPredictiveBackNotifier.value;
    toastMode = appToastModeNotifier.value;
    waveform = appWaveformTimelineNotifier.value;
    ambient = appAmbientBackgroundNotifier.value;
  });

  tearDown(() {
    appThemeModeNotifier.value = themeMode;
    appUseDynamicColorNotifier.value = dynamicColor;
    appLocaleNotifier.value = locale;
    appPredictiveBackNotifier.value = predictiveBack;
    appToastModeNotifier.value = toastMode;
    appWaveformTimelineNotifier.value = waveform;
    appAmbientBackgroundNotifier.value = ambient;
  });

  AppSettings settingsOf(ProviderContainer container) =>
      container.read(appSettingsControllerProvider).settings;

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    AppSettings? settings,
    int androidSdkInt = 34,
  }) {
    return pumpSettingsScreen(
      tester,
      const AppearanceSettingsScreen(),
      initial: AppSettingsViewState(
        settings: settings ?? AppSettings(),
        loading: false,
        androidSdkInt: androidSdkInt,
      ),
    );
  }

  testWidgets('shows the rows that every Android version has', (tester) async {
    await pump(tester);

    expect(find.text(l10n.appThemeLabel), findsOneWidget);
    expect(find.text(l10n.languageLabel), findsOneWidget);
    expect(find.text(l10n.skinAppSkin), findsOneWidget);
    expect(find.text(l10n.sortContainersByLabel), findsOneWidget);
    expect(find.text(l10n.showStorageLocationsTitle), findsOneWidget);
    expect(find.text(l10n.toastModeLabel), findsOneWidget);
    expect(find.text(l10n.useWaveformTimelineTitle), findsOneWidget);
    expect(find.text(l10n.useAmbientBackgroundTitle), findsOneWidget);
  });

  group('switches', () {
    void switchRow({
      required String name,
      required String title,
      required bool Function(AppSettings) read,
      required bool startsOn,
      ValueNotifier<bool>? liveMirror,
    }) {
      testWidgets('$name flips the setting'
          '${liveMirror == null ? '' : ' and its live notifier'}', (
        tester,
      ) async {
        final container = await pump(tester);
        expect(read(settingsOf(container)), startsOn);

        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
        expect(read(settingsOf(container)), !startsOn);
        if (liveMirror != null) expect(liveMirror.value, !startsOn);

        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
        expect(read(settingsOf(container)), startsOn);
        if (liveMirror != null) expect(liveMirror.value, startsOn);
      });
    }

    switchRow(
      name: 'Use Material You',
      title: l10n.useMaterialYouTitle,
      read: (s) => s.useDynamicColor,
      startsOn: false,
      liveMirror: appUseDynamicColorNotifier,
    );
    switchRow(
      name: 'Show storage locations in the sidebar',
      title: l10n.showStorageLocationsTitle,
      read: (s) => s.showStorageLocationsInDrawer,
      startsOn: true,
    );
    switchRow(
      name: 'Predictive back animations',
      title: l10n.predictiveBackAnimationsLabel,
      read: (s) => s.predictiveBackAnimations,
      startsOn: true,
      liveMirror: appPredictiveBackNotifier,
    );
    switchRow(
      name: 'Waveform timeline',
      title: l10n.useWaveformTimelineTitle,
      read: (s) => s.useWaveformTimeline,
      startsOn: true,
      liveMirror: appWaveformTimelineNotifier,
    );
    switchRow(
      name: 'Ambient background',
      title: l10n.useAmbientBackgroundTitle,
      read: (s) => s.useAmbientBackground,
      startsOn: true,
      liveMirror: appAmbientBackgroundNotifier,
    );
  });

  group('option pickers', () {
    testWidgets('App Theme writes the theme mode and its live notifier', (
      tester,
    ) async {
      final container = await pump(tester);
      expect(settingsOf(container).themeMode, ThemeMode.system);

      await chooseFromPicker(
        tester,
        rowLabel: l10n.appThemeLabel,
        itemType: PopupMenuItem<ThemeMode>,
        optionLabel: l10n.darkTheme,
      );
      expect(settingsOf(container).themeMode, ThemeMode.dark);
      expect(appThemeModeNotifier.value, ThemeMode.dark);

      await chooseFromPicker(
        tester,
        rowLabel: l10n.appThemeLabel,
        itemType: PopupMenuItem<ThemeMode>,
        optionLabel: l10n.lightTheme,
      );
      expect(settingsOf(container).themeMode, ThemeMode.light);
      expect(appThemeModeNotifier.value, ThemeMode.light);
    });

    testWidgets('Language writes the language code and the live locale', (
      tester,
    ) async {
      final container = await pump(tester);
      expect(settingsOf(container).languageCode, isNull);

      await chooseFromPicker(
        tester,
        rowLabel: l10n.languageLabel,
        itemType: PopupMenuItem<String>,
        optionLabel: 'Deutsch',
      );
      expect(settingsOf(container).languageCode, 'de');
      expect(appLocaleNotifier.value, const Locale('de'));
    });

    testWidgets('choosing System Default clears the language again', (
      tester,
    ) async {
      final container = await pump(
        tester,
        settings: AppSettings(languageCode: 'de'),
      );
      appLocaleNotifier.value = const Locale('de');

      await chooseFromPicker(
        tester,
        rowLabel: l10n.languageLabel,
        itemType: PopupMenuItem<String>,
        optionLabel: l10n.systemDefault,
      );
      expect(settingsOf(container).languageCode, isNull);
      expect(appLocaleNotifier.value, isNull);
    });

    testWidgets('Pop-up messages writes the toast mode and its live notifier', (
      tester,
    ) async {
      final container = await pump(tester);
      expect(settingsOf(container).toastMode, ToastMode.all);

      await chooseFromPicker(
        tester,
        rowLabel: l10n.toastModeLabel,
        itemType: PopupMenuItem<ToastMode>,
        optionLabel: ToastMode.problemsOnly.getLocalizedLabel(l10n),
      );
      expect(settingsOf(container).toastMode, ToastMode.problemsOnly);
      expect(appToastModeNotifier.value, ToastMode.problemsOnly);
    });

    testWidgets('Sort Containers By writes the sort mode', (tester) async {
      final container = await pump(tester);
      expect(settingsOf(container).containerSortMode, ContainerSortMode.manual);

      await chooseFromPicker(
        tester,
        rowLabel: l10n.sortContainersByLabel,
        itemType: PopupMenuItem<ContainerSortMode>,
        optionLabel: ContainerSortMode.newest.getLocalizedLabel(l10n),
      );
      expect(settingsOf(container).containerSortMode, ContainerSortMode.newest);
    });
  });

  group('Android version gating', () {
    // (SDK level, Material You shown, predictive back shown). Material You
    // needs Android 12 (31) and predictive back Android 14 (34).
    for (final (sdk, hasMaterialYou, hasPredictiveBack) in [
      (30, false, false),
      (31, true, false),
      (33, true, false),
      (34, true, true),
    ]) {
      testWidgets(
        'SDK $sdk: Material You ${hasMaterialYou ? 'shown' : 'hidden'}, '
        'predictive back ${hasPredictiveBack ? 'shown' : 'hidden'}',
        (tester) async {
          await pump(tester, androidSdkInt: sdk);

          expect(
            find.text(l10n.useMaterialYouTitle),
            hasMaterialYou ? findsOneWidget : findsNothing,
          );
          expect(
            find.text(l10n.predictiveBackAnimationsLabel),
            hasPredictiveBack ? findsOneWidget : findsNothing,
          );
        },
      );
    }
  });
}
