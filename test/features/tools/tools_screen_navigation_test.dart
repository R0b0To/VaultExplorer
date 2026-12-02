import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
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
  }) {
    return ProviderScope(
      child: MaterialApp(
        theme: ThemeData(platform: platform),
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
}
