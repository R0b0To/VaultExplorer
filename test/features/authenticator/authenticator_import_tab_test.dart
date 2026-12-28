import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/features/authenticator/authenticator_settings_screen.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/features/settings/widgets/desktop_settings_modal.dart';
import 'package:vaultexplorer/features/tabs/models/workspace_tab.dart';
import 'package:vaultexplorer/features/tabs/widgets/workspace_tool_opener_scope.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations_en.dart';

class _FakeAppSettingsController extends AppSettingsController {
  @override
  AppSettingsViewState build() =>
      AppSettingsViewState(settings: AppSettings(), loading: false);

  @override
  Future<void> load() async {}

  @override
  Future<void> updateSettings(AppSettings Function(AppSettings) updater) async {
    state = AppSettingsViewState(
      settings: updater(state.settings),
      loading: false,
    );
  }
}

void main() {
  testWidgets(
    'AuthenticatorSettingsScreen opens password interchange as a workspace tab on desktop',
    (tester) async {
      PlatformFeatures.debugIsDesktopOverride = true;
      addTearDown(() => PlatformFeatures.debugIsDesktopOverride = null);

      final opened = <ToolType>[];
      final container = ProviderContainer(
        overrides: [
          appSettingsControllerProvider.overrideWith(
            _FakeAppSettingsController.new,
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: ThemeData(platform: TargetPlatform.windows),
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: WorkspaceToolOpenerScope(
              onOpenToolTab: (toolType, {args}) => opened.add(toolType),
              child: const AuthenticatorSettingsScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      await tester.scrollUntilVisible(
        find.text(l10n.toolPasswordInterchangeTitle),
        200,
      );
      await tester.tap(find.text(l10n.toolPasswordInterchangeTitle));
      await tester.pumpAndSettle();

      expect(opened, [ToolType.passwordInterchange]);
    },
  );

  testWidgets(
    'showDesktopSettingsModal closes the modal before forwarding onOpenToolTab',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      PlatformFeatures.debugIsDesktopOverride = true;
      addTearDown(() => PlatformFeatures.debugIsDesktopOverride = null);

      final opened = <(ToolType, bool)>[];
      final container = ProviderContainer(
        overrides: [
          appSettingsControllerProvider.overrideWith(
            _FakeAppSettingsController.new,
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: ThemeData(platform: TargetPlatform.windows),
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => showDesktopSettingsModal(
                    context,
                    onOpenToolTab: (toolType, {args}) =>
                        opened.add((toolType, isDesktopSettingsModalOpen)),
                  ),
                  child: const Text('Open Settings'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Settings'));
      await tester.pumpAndSettle();
      expect(isDesktopSettingsModalOpen, isTrue);

      final l10n = AppLocalizationsEn();
      await tester.enterText(
        find.byType(TextField).first,
        l10n.authenticatorSettingsTitle,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.authenticatorSettingsTitle).last);
      await tester.pumpAndSettle();
      final authSettings = find.byType(AuthenticatorSettingsScreen);
      expect(authSettings, findsOneWidget);
      final importTile = find.descendant(
        of: authSettings,
        matching: find.text(l10n.toolPasswordInterchangeTitle),
      );
      await tester.scrollUntilVisible(
        importTile,
        200,
        scrollable: find.descendant(
          of: authSettings,
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(importTile);
      await tester.pumpAndSettle();

      expect(isDesktopSettingsModalOpen, isFalse);
      expect(opened, [(ToolType.passwordInterchange, false)]);
    },
  );
}
