import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';

/// An [AppSettingsController] that never touches storage or platform channels.
///
/// It starts from [initial] and applies [updateSettings] to its own state, which
/// is what the real controller does once its save has gone through. The
/// view-state fields the settings screens branch on (Android version, storage
/// access, ...) are carried over from [initial] so an update does not reset them.
class FakeAppSettingsController extends AppSettingsController {
  FakeAppSettingsController(this._initial);

  final AppSettingsViewState _initial;

  @override
  AppSettingsViewState build() => _initial;

  @override
  Future<void> load() async {}

  @override
  Future<void> updateSettings(AppSettings Function(AppSettings) updater) async {
    final current = state;
    state = AppSettingsViewState(
      settings: updater(current.settings),
      loading: false,
      androidSdkInt: current.androidSdkInt,
      hasAllStorageAccess: current.hasAllStorageAccess,
      disguiseMode: current.disguiseMode,
      biometricAvailable: current.biometricAvailable,
      shareTargetEnabled: current.shareTargetEnabled,
      usbAttachPromptEnabled: current.usbAttachPromptEnabled,
    );
  }
}

/// Pumps [screen] inside a [MaterialApp] with the app's localizations, using
/// [container] for providers, on a desktop-sized, tall surface.
///
/// Use this when a screen needs more overrides than the settings controller:
/// build the [ProviderContainer] in the test (overriding
/// `appSettingsControllerProvider` with a [FakeAppSettingsController]) and pass
/// it in. The surface is tall so that every row of a long settings page is
/// built without scrolling.
Future<void> pumpSettingsScreenIn(
  WidgetTester tester,
  Widget screen,
  ProviderContainer container, {
  Size size = const Size(1280, 3000),
}) async {
  PlatformFeatures.debugIsDesktopOverride = true;
  addTearDown(() => PlatformFeatures.debugIsDesktopOverride = null);

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Pumps [screen] with only the settings controller faked, starting from
/// [initial] (default settings when omitted). Returns the [ProviderContainer]
/// so a test can read the settings back after interacting with the screen.
Future<ProviderContainer> pumpSettingsScreen(
  WidgetTester tester,
  Widget screen, {
  AppSettingsViewState? initial,
  Size size = const Size(1280, 3000),
}) async {
  final start =
      initial ?? AppSettingsViewState(settings: AppSettings(), loading: false);
  final container = ProviderContainer(
    overrides: [
      appSettingsControllerProvider.overrideWith(
        () => FakeAppSettingsController(start),
      ),
    ],
  );
  addTearDown(container.dispose);
  await pumpSettingsScreenIn(tester, screen, container, size: size);
  return container;
}

/// Opens the desktop picker row labelled [rowLabel] and chooses the menu entry
/// whose text is [optionLabel]. [itemType] is the `PopupMenuItem<T>` that the
/// row's `OptionPickerTile<T>` builds, e.g. `PopupMenuItem<ThemeMode>`.
///
/// Needs the desktop layout, which [pumpSettingsScreenIn] sets up.
Future<void> chooseFromPicker(
  WidgetTester tester, {
  required String rowLabel,
  required Type itemType,
  required String optionLabel,
}) async {
  await tester.tap(find.widgetWithText(ListTile, rowLabel));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(itemType, optionLabel));
  await tester.pumpAndSettle();
}
