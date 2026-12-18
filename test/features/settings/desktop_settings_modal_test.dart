import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/features/settings/app_settings_screen.dart';
import 'package:vaultexplorer/features/settings/search/settings_search_index.dart';
import 'package:vaultexplorer/features/settings/search/settings_search_matcher.dart';
import 'package:vaultexplorer/features/settings/widgets/desktop_settings_modal.dart';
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

class _RouteObserverSpy extends NavigatorObserver {
  final List<Route<dynamic>> pushed = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushed.add(route);
  }
}

void main() {
  Widget buildApp({
    required ProviderContainer container,
    required TargetPlatform platform,
    required NavigatorObserver observer,
  }) {
    return UncontrolledProviderScope(
      container: container,
      child: Consumer(
        builder: (context, ref, _) {
          final mode = ref.watch(
            appSettingsControllerProvider.select((s) => s.settings.themeMode),
          );
          return MaterialApp(
            theme: ThemeData(platform: platform, brightness: Brightness.light),
            darkTheme: ThemeData(
              platform: platform,
              brightness: Brightness.dark,
            ),
            themeMode: mode,
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            navigatorObservers: [observer],
            home: Builder(
              builder: (homeContext) => CallbackShortcuts(
                bindings: <ShortcutActivator, VoidCallback>{
                  SingleActivator(
                    LogicalKeyboardKey.comma,
                    control: platform != TargetPlatform.macOS,
                    meta: platform == TargetPlatform.macOS,
                  ): () => showDesktopSettingsModal(homeContext),
                },
                child: Focus(
                  autofocus: true,
                  child: Scaffold(
                    body: Column(
                      children: [
                        Text('theme:${mode.name}'),
                        ElevatedButton(
                          onPressed: () =>
                              showDesktopSettingsModal(homeContext),
                          child: const Text('Open Settings'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  testWidgets(
    'desktop opens modal with blur, size bounds, close/Escape dismissal, and reactive theme updates',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer(
        overrides: [
          appSettingsControllerProvider.overrideWith(
            _FakeAppSettingsController.new,
          ),
        ],
      );
      addTearDown(container.dispose);

      final observer = _RouteObserverSpy();
      await tester.pumpWidget(
        buildApp(
          container: container,
          platform: TargetPlatform.windows,
          observer: observer,
        ),
      );
      await tester.pumpAndSettle();

      // Trigger via Ctrl+, shortcut.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.comma);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(isDesktopSettingsModalOpen, isTrue);
      expect(find.byType(BackdropFilter), findsOneWidget);
      final backdrop = tester.widget<BackdropFilter>(
        find.byType(BackdropFilter),
      );
      expect(backdrop.filter, ImageFilter.blur(sigmaX: 8, sigmaY: 8));
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.byType(AppSettingsScreen), findsOneWidget);

      // Verify modal card respects 700..950 x 500..700 bounds.
      final modalMaterial = find.ancestor(
        of: find.byType(AppSettingsScreen),
        matching: find.byType(Material),
      );
      final cardSize = tester.getSize(modalMaterial.first);
      expect(cardSize.width, inInclusiveRange(700.0, 950.0));
      expect(cardSize.height, inInclusiveRange(500.0, 700.0));

      // Switch to Appearance section and change ThemeMode inside the modal.
      await tester.tap(find.text('Appearance & Interface').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('System Default').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark Theme').last);
      await tester.pumpAndSettle();

      // Underlying home Scaffold reacts immediately beneath the modal!
      expect(find.text('theme:dark'), findsOneWidget);

      // Escape dismisses the modal cleanly.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(isDesktopSettingsModalOpen, isFalse);
      expect(find.byType(AppSettingsScreen), findsNothing);

      // Re-open via button and dismiss via top-right close IconButton.
      await tester.tap(find.text('Open Settings'));
      await tester.pumpAndSettle();
      expect(isDesktopSettingsModalOpen, isTrue);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(isDesktopSettingsModalOpen, isFalse);
    },
  );

  testWidgets(
    'a small desktop window opens the modal over the whole window and follows a resize',
    (tester) async {
      tester.view.physicalSize = const Size(520, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer(
        overrides: [
          appSettingsControllerProvider.overrideWith(
            _FakeAppSettingsController.new,
          ),
        ],
      );
      addTearDown(container.dispose);

      final observer = _RouteObserverSpy();
      await tester.pumpWidget(
        buildApp(
          container: container,
          platform: TargetPlatform.windows,
          observer: observer,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Settings'));
      await tester.pumpAndSettle();

      // Still a modal, not a pushed page, and it fills the window.
      expect(isDesktopSettingsModalOpen, isTrue);
      Finder card() => find
          .ancestor(
            of: find.byType(AppSettingsScreen),
            matching: find.byType(Material),
          )
          .first;
      // (Windows draws its own 32 px caption row above the modal.)
      final captionInset = PlatformFeatures.isWindows ? 32.0 : 0.0;
      expect(tester.getSize(card()), Size(520, 800 - captionInset));

      // The categories are one list; a category opens inside the card, and
      // Escape steps back out of it before it closes the modal.
      await tester.tap(find.text('Security & Privacy').first);
      await tester.pumpAndSettle();
      expect(find.byType(SecuritySettingsScreen), findsOneWidget);
      expect(isDesktopSettingsModalOpen, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(SecuritySettingsScreen), findsNothing);
      expect(isDesktopSettingsModalOpen, isTrue);

      // Growing the window turns it into the floating card.
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();
      expect(tester.getSize(card()), const Size(950, 700));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(isDesktopSettingsModalOpen, isFalse);
    },
  );

  testWidgets('mobile and narrow screens push full-screen AppSettingsScreen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [
        appSettingsControllerProvider.overrideWith(
          _FakeAppSettingsController.new,
        ),
      ],
    );
    addTearDown(container.dispose);

    final observer = _RouteObserverSpy();
    await tester.pumpWidget(
      buildApp(
        container: container,
        platform: TargetPlatform.android,
        observer: observer,
      ),
    );
    await tester.pumpAndSettle();
    observer.pushed.clear();

    await tester.tap(find.text('Open Settings'));
    await tester.pumpAndSettle();

    expect(isDesktopSettingsModalOpen, isFalse);
    expect(observer.pushed.last, isA<MaterialPageRoute<void>>());
    expect(find.byType(AppSettingsScreen), findsOneWidget);
  });

  testWidgets(
    'desktop Security settings exposes Block Screenshots toggle and applies capture protection',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      PlatformFeatures.debugIsDesktopOverride = true;
      addTearDown(() => PlatformFeatures.debugIsDesktopOverride = null);

      const channel = MethodChannel('com.aeidolon.vaultexplorer/engine');
      final recordedCalls = <(String, bool?)>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        if (call.method == 'setSecureScreen') {
          final args = call.arguments as Map<Object?, Object?>?;
          recordedCalls.add((call.method, args?['enabled'] as bool?));
        }
        return true;
      });
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        );
      });

      final container = ProviderContainer(
        overrides: [
          appSettingsControllerProvider.overrideWith(
            _FakeAppSettingsController.new,
          ),
        ],
      );
      addTearDown(container.dispose);

      final observer = _RouteObserverSpy();
      await tester.pumpWidget(
        buildApp(
          container: container,
          platform: TargetPlatform.windows,
          observer: observer,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Settings'));
      await tester.pumpAndSettle();
      expect(isDesktopSettingsModalOpen, isTrue);

      final securityScrollable = find.descendant(
        of: find.byType(SecuritySettingsScreen),
        matching: find.byType(Scrollable),
      );

      if (PlatformFeatures.isWindows) {
        await tester.scrollUntilVisible(
          find.text('Block Screenshots'),
          200,
          scrollable: securityScrollable.first,
        );
        await tester.pumpAndSettle();

        expect(find.text('Block Screenshots'), findsOneWidget);
        expect(
          find.text('Prevent screenshots and screen recordings'),
          findsOneWidget,
        );
        expect(
          container.read(appSettingsControllerProvider).settings.blockScreenshots,
          isTrue,
        );

        await tester.tap(find.text('Block Screenshots'));
        await tester.pumpAndSettle();

        expect(
          container.read(appSettingsControllerProvider).settings.blockScreenshots,
          isFalse,
        );
        expect(recordedCalls, [('setSecureScreen', false)]);

        recordedCalls.clear();
        await tester.tap(find.text('Block Screenshots'));
        await tester.pumpAndSettle();

        expect(
          container.read(appSettingsControllerProvider).settings.blockScreenshots,
          isTrue,
        );
        expect(recordedCalls, [('setSecureScreen', true)]);
      } else {
        expect(find.text('Block Screenshots'), findsNothing);
      }

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(isDesktopSettingsModalOpen, isFalse);
    },
  );

  test(
    'settings search index exposes security.block_screenshots on Windows desktop with desktop subtitle',
    () {
      final l10n = AppLocalizationsEn();
      addTearDown(() => PlatformFeatures.debugIsDesktopOverride = null);

      PlatformFeatures.debugIsDesktopOverride = true;
      final desktopIndex = resolveSettingsSearchIndex(l10n, androidSdkInt: 34);
      final desktopMatches = desktopIndex.where(
        (e) => e.id == 'security.block_screenshots',
      );
      if (PlatformFeatures.isWindows) {
        expect(desktopMatches, hasLength(1));
        final entry = desktopMatches.single;
        expect(
          entry.entry.details.map((d) => d(l10n)),
          contains('Prevent screenshots and screen recordings'),
        );
        final hideResults = searchSettingsIndex('hide', desktopIndex);
        expect(
          hideResults.map((e) => e.id),
          contains('security.block_screenshots'),
        );
      } else {
        expect(desktopMatches, isEmpty);
      }

      PlatformFeatures.debugIsDesktopOverride = false;
      final mobileIndex = resolveSettingsSearchIndex(l10n, androidSdkInt: 34);
      final mobileEntry = mobileIndex.singleWhere(
        (e) => e.id == 'security.block_screenshots',
      );
      expect(
        mobileEntry.entry.details.map((d) => d(l10n)),
        contains('Prevent screenshots and hide recent apps preview'),
      );
    },
  );
}
