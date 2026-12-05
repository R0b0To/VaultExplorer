import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/core/widgets/layout/tool_page.dart';
import 'package:vaultexplorer/core/widgets/tool_tab_scope.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/features/browser/controllers/browser_tabs_provider.dart';
import 'package:vaultexplorer/features/browser/file_manager_environment.dart';
import 'package:vaultexplorer/features/browser/widgets/browser_item_drag.dart';
import 'package:vaultexplorer/features/browser/widgets/browser_tab_strip.dart';
import 'package:vaultexplorer/features/browser/widgets/file_item_actions_sheet.dart';
import 'package:vaultexplorer/features/settings/app_settings_controller.dart';
import 'package:vaultexplorer/features/tools/models/tool_models.dart';
import 'package:vaultexplorer/features/tools/widgets/hash_verifier_sheet.dart';
import 'package:vaultexplorer/features/tools/widgets/single_file_crypto_sheet.dart';

class _TestAppSettingsController extends AppSettingsController {
  @override
  AppSettingsViewState build() => AppSettingsViewState(
    settings: AppSettings(useBrowserTabs: true),
    loading: false,
  );

  @override
  Future<void> load() async {}
}

MountedContainer _container(int id, String name) => MountedContainer(
  uri: '/vault/$id',
  displayName: name,
  volId: id,
  rootFiles: const [],
  mountedAt: DateTime(2026),
  totalSpace: 1000,
  freeSpace: 500,
);

void main() {
  Widget wrapApp(ProviderContainer container, Widget child) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: ThemeData(platform: TargetPlatform.windows),
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
  }

  group('BrowserTabStrip with ToolWorkspaceTab', () {
    testWidgets(
      'displays tool icon and title, rejects file drops, and detaches to new window',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = ProviderContainer(
          overrides: [
            appSettingsControllerProvider.overrideWith(
              _TestAppSettingsController.new,
            ),
          ],
        );
        addTearDown(container.dispose);

        final c1 = _container(1, 'MainVault');
        final workspace = BrowserTabsConfig.create(initialContainer: c1);
        final tabsSub = container.listen(
          browserTabsProvider(workspace),
          (_, _) {},
        );
        addTearDown(tabsSub.close);
        final notifier = container.read(
          browserTabsProvider(workspace).notifier,
        );
        final folderId = container.read(browserTabsProvider(workspace)).activeTabId!;
        final toolId = notifier.openToolTab(ToolType.hashVerifier)!;
        // Switch back to folder so tool tab is a non-active drop target too.
        notifier.activate(folderId);

        TabWindowRequest? detachedRequest;
        FileManagerEnvironment.instance.attach(
          resolveContainer: (_) => c1,
          mountedContainers: () => [c1],
          primaryLocalContainer: () => c1,
          openWindow: (_, _) => false,
          openVaultsWindow: (_) => false,
          openTabWindow: (request) {
            detachedRequest = request;
            return OpenedTabWindow(viewId: 99, close: () {}, tabLeft: 12);
          },
        );
        addTearDown(FileManagerEnvironment.instance.detach);

        final dragDropped = <bool>[];

        await tester.pumpWidget(
          wrapApp(
            container,
            Column(
              children: [
                BrowserTabStrip(
                  workspaceConfig: workspace,
                  onNewTab: () {},
                  onDuplicate: (_) {},
                ),
                Expanded(
                  child: Draggable<BrowserItemDragData>(
                    data: BrowserItemDragData(
                      source: c1,
                      sourceDirectory: '',
                      entries: {
                        const RawEntry(
                          name: 'doc.txt',
                          isDir: false,
                          sizeBytes: 10,
                          modifiedSecs: 100,
                        ),
                      },
                      onDrop: (_, _, _, _) async => dragDropped.add(true),
                    ),
                    feedback: const SizedBox(width: 24, height: 24),
                    child: const SizedBox(
                      width: 120,
                      height: 40,
                      child: Text('Drag Source'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('MainVault'), findsOneWidget);
        expect(find.text('File Checksum & Hash Verifier'), findsOneWidget);
        expect(find.byIcon(Icons.verified_rounded), findsOneWidget);

        // Drag file item over the Tool tab and release: must NOT accept drop or switch tab.
        final dragStart = tester.getCenter(find.text('Drag Source'));
        final toolTabPos = tester.getCenter(
          find.text('File Checksum & Hash Verifier'),
        );
        final gesture = await tester.startGesture(dragStart);
        await tester.pump(const Duration(milliseconds: 50));
        await gesture.moveTo(toolTabPos);
        await tester.pump(const Duration(milliseconds: 600));
        await gesture.up();
        await tester.pumpAndSettle();

        expect(dragDropped, isEmpty);
        expect(
          container.read(browserTabsProvider(workspace)).activeTabId,
          folderId,
        );

        // Right-click tool tab -> Open in new window detaches it & removes from strip.
        final rightClick = await tester.startGesture(
          toolTabPos,
          kind: PointerDeviceKind.mouse,
          buttons: kSecondaryMouseButton,
        );
        await rightClick.up();
        await tester.pumpAndSettle();

        // Duplicate tab should be disabled for tool tabs.
        final dupItem = tester.widget<PopupMenuItem<dynamic>>(
          find.ancestor(
            of: find.text('Duplicate tab'),
            matching: find.byWidgetPredicate((w) => w is PopupMenuItem),
          ),
        );
        expect(dupItem.enabled, isFalse);

        await tester.tap(find.text('Open in new window'));
        await tester.pumpAndSettle();

        expect(detachedRequest, isNotNull);
        expect(detachedRequest!.tab, isA<ToolWorkspaceTab>());
        expect(
          (detachedRequest!.tab as ToolWorkspaceTab).toolType,
          ToolType.hashVerifier,
        );
        expect(
          container
              .read(browserTabsProvider(workspace))
              .tabs
              .any((t) => t.tabId == toolId),
          isFalse,
        );
      },
    );

    testWidgets('Ctrl+W closes active tool tab and focuses adjacent tab', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [
          appSettingsControllerProvider.overrideWith(
            _TestAppSettingsController.new,
          ),
        ],
      );
      addTearDown(container.dispose);
      final c1 = _container(1, 'MainVault');
      final workspace = BrowserTabsConfig.create(initialContainer: c1);
      final sub = container.listen(browserTabsProvider(workspace), (_, _) {});
      addTearDown(sub.close);
      final notifier = container.read(browserTabsProvider(workspace).notifier);
      final folderId = container.read(browserTabsProvider(workspace)).activeTabId!;
      notifier.openToolTab(ToolType.hashVerifier);

      await tester.pumpWidget(
        wrapApp(
          container,
          CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.keyW, control: true):
                  () {
                    final activeId = container
                        .read(browserTabsProvider(workspace))
                        .activeTabId;
                    if (activeId != null) notifier.closeTab(activeId);
                  },
            },
            child: Focus(
              autofocus: true,
              child: BrowserTabStrip(
                workspaceConfig: workspace,
                onNewTab: () {},
                onDuplicate: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('File Checksum & Hash Verifier'), findsOneWidget);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyW);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(find.text('File Checksum & Hash Verifier'), findsNothing);
      expect(
        container.read(browserTabsProvider(workspace)).activeTabId,
        folderId,
      );
    });
  });

  group('ToolTabScope and context menu actions', () {
    testWidgets(
      'ToolTabScope strips route back button while preserving tool actions',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          wrapApp(
            container,
            ToolTabScope(
              onCloseTab: () {},
              child: HashVerifierSheet(
                mountedContainers: ValueNotifier(const <MountedContainer>[]),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
        expect(find.byIcon(Icons.arrow_back), findsNothing);
        expect(find.text('Compute'), findsOneWidget);
        expect(find.text('Verify'), findsOneWidget);

        await tester.pumpWidget(
          wrapApp(
            container,
            ToolTabScope(
              onCloseTab: () {},
              child: const SingleFileCryptoSheet(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.arrow_back), findsNothing);
        // The wide layout shows "Encrypt" twice: in the mode switcher and as the
        // params panel title. The direction actions live in the switcher.
        final modeSwitcher = find.byType(ToolModeSwitcher<CryptoDirection>);
        expect(modeSwitcher, findsOneWidget);
        expect(
          find.descendant(of: modeSwitcher, matching: find.text('Encrypt')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: modeSwitcher, matching: find.text('Decrypt')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'FileItemActionsSheet shows Verify Hash on files and Analyze Directory on folders',
      (tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final c1 = _container(1, 'MainVault');
        var verifyTapped = 0;
        var analyzeTapped = 0;

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              key: UniqueKey(),
              theme: ThemeData(platform: TargetPlatform.android),
              localizationsDelegates: [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Builder(
                  builder: (ctx) => ElevatedButton(
                    onPressed: () => Navigator.of(ctx).push(
                      MaterialPageRoute<void>(
                        builder: (_) => Scaffold(
                          body: FileItemActionsSheet(
                            entry: const RawEntry(
                              name: 'report.pdf',
                              isDir: false,
                              sizeBytes: 512,
                              modifiedSecs: 100,
                            ),
                            container: c1,
                            currentDirPath: '',
                            isReadOnly: false,
                            isPinned: false,
                            isBookmark: false,
                            onRename: () {},
                            onDelete: () {},
                            onCopy: () {},
                            onCut: () {},
                            onTogglePin: () {},
                            onToggleBookmark: () {},
                            onInfo: () {},
                            onVerifyHash: () => verifyTapped++,
                          ),
                        ),
                      ),
                    ),
                    child: const Text('Open File Sheet'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open File Sheet'));
        await tester.pumpAndSettle();

        expect(find.text('Verify Hash'), findsOneWidget);
        expect(find.text('Analyze Directory'), findsNothing);
        await tester.tap(find.text('Verify Hash'));
        await tester.pumpAndSettle();
        expect(verifyTapped, 1);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              key: UniqueKey(),
              theme: ThemeData(platform: TargetPlatform.android),
              localizationsDelegates: [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Builder(
                  builder: (ctx) => ElevatedButton(
                    onPressed: () => Navigator.of(ctx).push(
                      MaterialPageRoute<void>(
                        builder: (_) => Scaffold(
                          body: FileItemActionsSheet(
                            entry: const RawEntry(
                              name: 'Photos',
                              isDir: true,
                              sizeBytes: 0,
                              modifiedSecs: 100,
                            ),
                            container: c1,
                            currentDirPath: '',
                            isReadOnly: false,
                            isPinned: false,
                            isBookmark: false,
                            onRename: () {},
                            onDelete: () {},
                            onCopy: () {},
                            onCut: () {},
                            onTogglePin: () {},
                            onToggleBookmark: () {},
                            onInfo: () {},
                            onAnalyzeDirectory: () => analyzeTapped++,
                          ),
                        ),
                      ),
                    ),
                    child: const Text('Open Dir Sheet'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open Dir Sheet'));
        await tester.pumpAndSettle();

        expect(find.text('Analyze Directory'), findsOneWidget);
        expect(find.text('Verify Hash'), findsNothing);
        await tester.tap(find.text('Analyze Directory'));
        await tester.pumpAndSettle();
        expect(analyzeTapped, 1);
      },
    );
  });
}
