import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/features/tabs/models/workspace_tab.dart';
import 'package:vaultexplorer/features/tools/tools_screen.dart';
import 'package:vaultexplorer/features/tools/widgets/hash_verifier_sheet.dart';

class _RouteObserverSpy extends NavigatorObserver {
  final List<Route<dynamic>> pushed = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushed.add(route);
  }
}

void main() {
  Widget wrapApp({
    required TargetPlatform platform,
    required _RouteObserverSpy observer,
    void Function(ToolType toolType, {Map<String, dynamic>? args})?
    onOpenToolTab,
    VisualDensity? visualDensity,
  }) {
    return ProviderScope(
      child: MaterialApp(
        theme: ThemeData(platform: platform, visualDensity: visualDensity),
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        navigatorObservers: [observer],
        home: ToolsScreen(
          mountedContainers: ValueNotifier(const <MountedContainer>[]),
          localStorageContainer: ValueNotifier<MountedContainer?>(null),
          onOpenToolTab: onOpenToolTab,
        ),
      ),
    );
  }

  void expectSubtitleLessCardCentered(
    WidgetTester tester, {
    required String title,
    required IconData icon,
  }) {
    final titleFinder = find.text(title);
    expect(titleFinder, findsOneWidget);
    final cardFinder = find
        .ancestor(of: titleFinder, matching: find.byType(Material))
        .first;
    final iconFinder = find.descendant(
      of: cardFinder,
      matching: find.byIcon(icon),
    );
    expect(iconFinder, findsOneWidget);

    final cardRect = tester.getRect(cardFinder);
    final titleRect = tester.getRect(titleFinder);
    final iconRect = tester.getRect(iconFinder);

    expect(cardRect.height, greaterThanOrEqualTo(68.0));
    expect(
      iconRect.center.dy,
      closeTo(cardRect.center.dy, 0.5),
      reason: 'Icon for "$title" should be vertically centered in its card',
    );
    expect(
      titleRect.center.dy,
      closeTo(cardRect.center.dy, 0.5),
      reason: 'Title for "$title" should be vertically centered in its card',
    );
  }

  testWidgets('desktop opens tools in workspace tabs instead of Navigator.push', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final observer = _RouteObserverSpy();
    final opened = <ToolType>[];

    await tester.pumpWidget(
      wrapApp(
        platform: TargetPlatform.windows,
        observer: observer,
        onOpenToolTab: (type, {args}) => opened.add(type),
      ),
    );
    await tester.pumpAndSettle();
    observer.pushed.clear();

    await tester.tap(find.text('File Checksum & Hash Verifier'));
    await tester.pump();
    await tester.tap(find.text('Storage Analyzer'));
    await tester.pump();
    await tester.tap(find.text('Vault Sync'));
    await tester.pump();

    expect(opened, [
      ToolType.hashVerifier,
      ToolType.storageAnalyzer,
      ToolType.vaultSync,
    ]);
    expect(observer.pushed, isEmpty);
  });

  testWidgets('mobile retains Navigator.push route navigation for tools', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final observer = _RouteObserverSpy();
    final openedTabs = <ToolType>[];

    await tester.pumpWidget(
      wrapApp(
        platform: TargetPlatform.android,
        observer: observer,
        onOpenToolTab: (type, {args}) => openedTabs.add(type),
      ),
    );
    await tester.pumpAndSettle();
    observer.pushed.clear();

    await tester.tap(find.text('File Checksum & Hash Verifier'));
    await tester.pumpAndSettle();

    expect(openedTabs, isEmpty);
    expect(observer.pushed, hasLength(1));
    expect(find.byType(HashVerifierSheet), findsOneWidget);
  });

  testWidgets(
    'desktop grid vertically centers subtitle-less tool cards (including beside taller sibling cards)',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        wrapApp(
          platform: TargetPlatform.windows,
          visualDensity: VisualDensity.compact,
          observer: _RouteObserverSpy(),
        ),
      );
      await tester.pumpAndSettle();

      // Uniform subtitle-less row (minHeight: 68)
      expectSubtitleLessCardCentered(
        tester,
        title: 'File Checksum & Hash Verifier',
        icon: Icons.verified_rounded,
      );
      expectSubtitleLessCardCentered(
        tester,
        title: 'Storage Analyzer',
        icon: Icons.pie_chart_rounded,
      );
      // Mixed row where Split/Join and Composite Container have subtitles and
      // stretch Check & Repair via IntrinsicHeight.
      expectSubtitleLessCardCentered(
        tester,
        title: 'Check & Repair',
        icon: Icons.build_rounded,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'landscape orientation vertically centers subtitle-less tool cards',
    (tester) async {
      tester.view.physicalSize = const Size(900, 420);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        wrapApp(
          platform: TargetPlatform.android,
          observer: _RouteObserverSpy(),
        ),
      );
      await tester.pumpAndSettle();

      expectSubtitleLessCardCentered(
        tester,
        title: 'File Checksum & Hash Verifier',
        icon: Icons.verified_rounded,
      );
      expectSubtitleLessCardCentered(
        tester,
        title: 'Check & Repair',
        icon: Icons.build_rounded,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
