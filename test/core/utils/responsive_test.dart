import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/utils/responsive.dart';
import 'package:vaultexplorer/core/widgets/layout/adaptive_page_route.dart';
import 'package:vaultexplorer/core/widgets/layout/adaptive_route_frame.dart';
import 'package:vaultexplorer/core/widgets/sheets/adaptive_sheet.dart';

/// Pumps a [MaterialApp] in a window of [size] logical pixels and returns the
/// [ScreenInfo] seen from inside it.
Future<ScreenInfo> _screenInfoFor(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  late ScreenInfo info;
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) {
          info = context.screen;
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return info;
}

void main() {
  group('AppBreakpoints.useDockedSidebarFor', () {
    test('phones and portrait tablets keep the modal drawer', () {
      expect(AppBreakpoints.useDockedSidebarFor(const Size(411, 891)), isFalse);
      // A landscape phone is wide enough but far too short.
      expect(AppBreakpoints.useDockedSidebarFor(const Size(891, 411)), isFalse);
      expect(
        AppBreakpoints.useDockedSidebarFor(const Size(800, 1280)),
        isFalse,
      );
    });

    test('tablet landscape and desktop windows dock the sidebar', () {
      expect(
        AppBreakpoints.useDockedSidebarFor(const Size(1280, 800)),
        isTrue,
      );
      expect(AppBreakpoints.useDockedSidebarFor(const Size(840, 480)), isTrue);
      expect(
        AppBreakpoints.useDockedSidebarFor(const Size(839, 800)),
        isFalse,
      );
      expect(
        AppBreakpoints.useDockedSidebarFor(const Size(1280, 479)),
        isFalse,
      );
    });
  });

  group('ScreenInfo.cardColumnsFor', () {
    test('never goes below one column', () {
      expect(ScreenInfo.cardColumnsFor(0), 1);
      expect(ScreenInfo.cardColumnsFor(-50), 1);
      expect(ScreenInfo.cardColumnsFor(double.nan), 1);
      expect(ScreenInfo.cardColumnsFor(200), 1);
    });

    test('adds a column for every full tile width that fits', () {
      expect(ScreenInfo.cardColumnsFor(339), 1);
      expect(ScreenInfo.cardColumnsFor(340), 1);
      expect(ScreenInfo.cardColumnsFor(680), 2);
      expect(ScreenInfo.cardColumnsFor(1020), 3);
    });

    test('is capped by maxColumns', () {
      expect(ScreenInfo.cardColumnsFor(5000), 3);
      expect(ScreenInfo.cardColumnsFor(5000, maxColumns: 4), 4);
    });
  });

  group('ScreenInfo layout decisions', () {
    testWidgets('a phone in portrait gets the compact layouts', (tester) async {
      final info = await _screenInfoFor(tester, const Size(411, 891));
      expect(info.useWideLayout, isFalse);
      expect(info.useLandscapeLayout, isFalse);
      expect(info.useDockedSidebar, isFalse);
      expect(info.maxGridColumns, 4);
      expect(info.maxMasonryColumns, 3);
    });

    testWidgets('a portrait tablet is a wide layout, not a phone', (
      tester,
    ) async {
      final info = await _screenInfoFor(tester, const Size(800, 1280));
      expect(info.isLandscape, isFalse);
      expect(info.useWideLayout, isTrue);
      expect(info.useLandscapeLayout, isTrue);
      expect(info.layoutOrientation, Orientation.landscape);
      expect(info.useDockedSidebar, isFalse);
      expect(info.maxGridColumns, 7);
    });

    testWidgets('a landscape phone is landscape but not docked', (
      tester,
    ) async {
      final info = await _screenInfoFor(tester, const Size(891, 411));
      expect(info.useLandscapeLayout, isTrue);
      expect(info.useDockedSidebar, isFalse);
      expect(info.maxGridColumns, 7);
    });

    testWidgets('a desktop window docks the sidebar and allows more columns', (
      tester,
    ) async {
      final info = await _screenInfoFor(tester, const Size(1280, 800));
      expect(info.useDockedSidebar, isTrue);
      expect(info.maxGridColumns, 10);
      expect(info.maxMasonryColumns, 9);
    });

    testWidgets('only a short landscape window is compact landscape', (
      tester,
    ) async {
      // A phone on its side: wide, but nowhere near enough height.
      expect(
        (await _screenInfoFor(tester, const Size(891, 411))).isCompactLandscape,
        isTrue,
      );
      // A landscape tablet (960 x 600 dp is a common 10 inch tablet) is wider
      // than tall too, but has the height for portrait-style chrome.
      expect(
        (await _screenInfoFor(tester, const Size(960, 600))).isCompactLandscape,
        isFalse,
      );
      expect(
        (await _screenInfoFor(tester, const Size(1280, 800))).isCompactLandscape,
        isFalse,
      );
      // Portrait is never compact landscape.
      expect(
        (await _screenInfoFor(tester, const Size(411, 891))).isCompactLandscape,
        isFalse,
      );
    });

    testWidgets('settings split into two panes only with room for both', (
      tester,
    ) async {
      expect(
        (await _screenInfoFor(tester, const Size(411, 891))).useSettingsTwoPane,
        isFalse,
      );
      // A 960 dp tablet beside a 288 dp docked sidebar leaves ~670 dp.
      expect(
        (await _screenInfoFor(tester, const Size(672, 600))).useSettingsTwoPane,
        isFalse,
      );
      expect(
        (await _screenInfoFor(tester, const Size(760, 600))).useSettingsTwoPane,
        isTrue,
      );
      expect(
        (await _screenInfoFor(tester, const Size(1280, 800))).useSettingsTwoPane,
        isTrue,
      );
    });
  });

  group('DockedSidebarScope', () {
    testWidgets('is only visible to descendants', (tester) async {
      bool? outside;
      bool? inside;
      await tester.pumpWidget(
        MaterialApp(
          home: Column(
            children: [
              Builder(
                builder: (context) {
                  outside = DockedSidebarScope.of(context);
                  return const SizedBox.shrink();
                },
              ),
              DockedSidebarScope(
                child: Builder(
                  builder: (context) {
                    inside = DockedSidebarScope.of(context);
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      );
      expect(outside, isFalse);
      expect(inside, isTrue);
    });
  });

  group('AdaptiveRouteFrame and the keyboard', () {
    testWidgets('keeps the panel in the room above the keyboard', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      const pageKey = ValueKey('page');
      Size? seen;
      double? seenKeyboard;
      Future<void> pumpPage() => tester.pumpWidget(
        MaterialApp(
          home: AdaptiveRouteFrame(
            child: Builder(
              builder: (context) {
                seen = MediaQuery.sizeOf(context);
                seenKeyboard = MediaQuery.viewInsetsOf(context).bottom;
                return const SizedBox.expand(key: pageKey);
              },
            ),
          ),
        ),
      );

      await pumpPage();
      expect(seen!.height, 752);

      // A 300 px keyboard: the panel shrinks to what is left above it (800 -
      // 300 - 2 x 24), sits wholly above the keyboard, and the page inside is
      // told that nothing more covers it.
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await pumpPage();
      await tester.pump();
      expect(seen!.height, 452);
      expect(seenKeyboard, 0);
      final rect = tester.getRect(find.byKey(pageKey));
      expect(rect.bottom, lessThanOrEqualTo(500));
    });
  });

  group('AdaptivePanelScope', () {
    testWidgets('is only visible to pages shown as a panel', (tester) async {
      bool? full;
      bool? panel;
      Future<void> pumpIn(Size window, void Function(bool) record) async {
        tester.view.physicalSize = window;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            home: AdaptiveRouteFrame(
              child: Builder(
                builder: (context) {
                  record(AdaptivePanelScope.of(context));
                  return const SizedBox.expand();
                },
              ),
            ),
          ),
        );
      }

      // Too small to be framed: the page stays full screen.
      await pumpIn(const Size(411, 891), (v) => full = v);
      // Large enough to be framed as a panel.
      await pumpIn(const Size(1280, 800), (v) => panel = v);
      expect(full, isFalse);
      expect(panel, isTrue);
    });
  });

  group('DockedSidebarToggle', () {
    testWidgets('offers nothing without a scope', (tester) async {
      // Windows too small to dock a sidebar, and routes pushed over the shell,
      // have no scope: their menu button keeps opening the modal drawer.
      VoidCallback? action = () {};
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              action = context.showSidebarAction;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(action, isNull);
    });

    testWidgets('offers nothing while the sidebar is showing', (tester) async {
      VoidCallback? action = () {};
      await tester.pumpWidget(
        MaterialApp(
          home: DockedSidebarToggle(
            collapsed: false,
            onToggle: () {},
            child: Builder(
              builder: (context) {
                action = context.showSidebarAction;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(action, isNull);
    });

    testWidgets('offers the toggle while the sidebar is hidden', (
      tester,
    ) async {
      var toggles = 0;
      VoidCallback? action;
      await tester.pumpWidget(
        MaterialApp(
          home: DockedSidebarToggle(
            collapsed: true,
            onToggle: () => toggles++,
            child: Builder(
              builder: (context) {
                action = context.showSidebarAction;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(action, isNotNull);
      action!();
      expect(toggles, 1);
    });

    testWidgets('rebuilds menu buttons when the sidebar is hidden or shown', (
      tester,
    ) async {
      final collapsed = ValueNotifier<bool>(false);
      addTearDown(collapsed.dispose);
      final seen = <bool>[];
      await tester.pumpWidget(
        MaterialApp(
          home: ValueListenableBuilder<bool>(
            valueListenable: collapsed,
            builder: (context, value, child) => DockedSidebarToggle(
              collapsed: value,
              onToggle: () {},
              child: child!,
            ),
            child: Builder(
              builder: (context) {
                seen.add(context.showSidebarAction != null);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(seen.last, isFalse);

      collapsed.value = true;
      await tester.pump();
      expect(seen.last, isTrue);

     collapsed.value = false;
      await tester.pump();
      expect(seen.last, isFalse);
    });

    testWidgets('defers to title bar when hostedInTitleBar is true', (
      tester,
    ) async {
      VoidCallback? action = () {};
      bool? titleBarMenu;
      await tester.pumpWidget(
        MaterialApp(
          home: DockedSidebarToggle(
            collapsed: true,
            hostedInTitleBar: true,
            onToggle: () {},
            child: Builder(
              builder: (context) {
                action = context.showSidebarAction;
                titleBarMenu = context.titleBarHostsSidebarMenu;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(action, isNull);
      expect(titleBarMenu, isTrue);
    });
  });

  group('AdaptiveRouteFrame', () {
    Future<Size> childSizeIn(WidgetTester tester, Size window) async {
      tester.view.physicalSize = window;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      late Size seen;
      await tester.pumpWidget(
        MaterialApp(
          home: AdaptiveRouteFrame(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // What the page inside believes the window to be.
                seen = MediaQuery.sizeOf(context);
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );
      return seen;
    }

    testWidgets('leaves a phone-sized window full screen', (tester) async {
      expect(
        await childSizeIn(tester, const Size(411, 891)),
        const Size(411, 891),
      );
    });

    testWidgets('leaves a small tablet window full screen', (tester) async {
      expect(
        await childSizeIn(tester, const Size(800, 1280)),
        const Size(800, 1280),
      );
    });

    testWidgets('frames a large window as a panel and sizes the page to it', (
      tester,
    ) async {
      // 880 wide at most; 800 - 2 * 24 margin = 752 tall.
      expect(
        await childSizeIn(tester, const Size(1280, 800)),
        const Size(880, 752),
      );
    });

    testWidgets('caps the panel on a very large window', (tester) async {
      expect(
        await childSizeIn(tester, const Size(2560, 1440)),
        const Size(880, 760),
      );
    });
  });

  group('dialogs instead of pages and sheets on large windows', () {
    Future<void> useWindow(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    testWidgets('prefersDialogs follows the window and the sidebar scope', (
      tester,
    ) async {
      bool? phone;
      bool? phoneLandscape;
      bool? tablet;
      bool? desktop;
      bool? beside;

      Widget probe(void Function(BuildContext) read) => MaterialApp(
        home: Builder(
          builder: (context) {
            read(context);
            return const SizedBox.shrink();
          },
        ),
      );

      await useWindow(tester, const Size(411, 891));
      await tester.pumpWidget(probe((c) => phone = c.prefersDialogs));
      // A phone held sideways is still a phone: 411 is its shorter side.
      await useWindow(tester, const Size(891, 411));
      await tester.pumpWidget(probe((c) => phoneLandscape = c.prefersDialogs));
      // A tablet gets dialogs whichever way it is held.
      await useWindow(tester, const Size(800, 1280));
      await tester.pumpWidget(probe((c) => tablet = c.prefersDialogs));
      await useWindow(tester, const Size(1280, 800));
      await tester.pumpWidget(probe((c) => desktop = c.prefersDialogs));
      // Inside the sidebar's content area the window may look narrow, but the
      // scope says a sidebar is docked.
      await useWindow(tester, const Size(700, 700));
      await tester.pumpWidget(
        MaterialApp(
          home: DockedSidebarScope(
            child: Builder(
              builder: (context) {
                beside = context.prefersDialogs;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(phone, isFalse);
      expect(phoneLandscape, isFalse);
      expect(tablet, isTrue);
      expect(desktop, isTrue);
      expect(beside, isTrue);
    });

    testWidgets('adaptivePageRoute: full-screen page on a phone', (
      tester,
    ) async {
      await useWindow(tester, const Size(411, 891));
      late Route<void> route;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              route = adaptivePageRoute<void>(
                context,
                builder: (_) => const SizedBox.shrink(),
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(route, isA<MaterialPageRoute<void>>());
    });

    testWidgets('adaptivePageRoute: a dialog on a portrait tablet', (
      tester,
    ) async {
      await useWindow(tester, const Size(800, 1280));
      late Route<void> route;
      late Route<void> dismissible;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              route = adaptivePageRoute<void>(
                context,
                builder: (_) => const SizedBox.shrink(),
              );
              dismissible = adaptivePageRoute<void>(
                context,
                dismissOnTapOutside: true,
                builder: (_) => const SizedBox.shrink(),
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(route, isA<DialogRoute<void>>());
      // Tapping the dimmed area closes the page only when it asked for that.
      expect((route as DialogRoute<void>).barrierDismissible, isFalse);
      expect((dismissible as DialogRoute<void>).barrierDismissible, isTrue);
    });

    testWidgets('adaptivePageRoute: a sized dialog panel on a large window', (
      tester,
    ) async {
      await useWindow(tester, const Size(1280, 800));
      late BuildContext appContext;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              appContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      Size? seen;
      final route = adaptivePageRoute<void>(
        appContext,
        builder: (context) {
          seen = MediaQuery.sizeOf(context);
          return const SizedBox.expand();
        },
      );
      expect(route, isA<DialogRoute<void>>());
      unawaited(Navigator.of(appContext).push(route));
      await tester.pumpAndSettle();
      expect(seen, const Size(520, 640));
    });

    testWidgets('showAdaptiveSheet: bottom sheet below, dialog on large', (
      tester,
    ) async {
      // A desktop OS always gets the dialog; this test is about the window.
      PlatformFeatures.debugIsDesktopOverride = false;
      addTearDown(() => PlatformFeatures.debugIsDesktopOverride = null);
      Future<void> open(Size window) async {
        await useWindow(tester, window);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showAdaptiveSheet<void>(
                    context: context,
                    builder: (_) => const SizedBox(
                      height: 120,
                      child: Center(child: Text('sheet body')),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
      }

      await open(const Size(411, 891));
      expect(find.text('sheet body'), findsOneWidget);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);

      // Replace the phone-sized app (and its open sheet) with a large one.
      await tester.pumpWidget(const SizedBox.shrink());
      await open(const Size(1280, 800));
      expect(find.text('sheet body'), findsOneWidget);
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('showAdaptiveSheet: the dialog leaves the room a drag handle '
        'would have given above the content', (tester) async {
      PlatformFeatures.debugIsDesktopOverride = true;
      addTearDown(() => PlatformFeatures.debugIsDesktopOverride = null);
      await useWindow(tester, const Size(1280, 800));

      Future<double> gapAbove({required bool handle}) async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showAdaptiveSheet<void>(
                    context: context,
                    showDragHandle: handle,
                    builder: (_) => const SizedBox(
                      key: Key('body'),
                      height: 120,
                      width: double.infinity,
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        final surface = tester.getRect(
          find.descendant(of: find.byType(Dialog), matching: find.byType(Material)).first,
        );
        return tester.getRect(find.byKey(const Key('body'))).top - surface.top;
      }

      expect(await gapAbove(handle: true), kAdaptiveSheetDialogTopGap);
      expect(await gapAbove(handle: false), 0);
    });

    testWidgets('showAdaptiveSheet: a desktop OS gets a dialog even in a small '
        'window, and the content sees the dialog size', (tester) async {
      PlatformFeatures.debugIsDesktopOverride = true;
      addTearDown(() => PlatformFeatures.debugIsDesktopOverride = null);
      await useWindow(tester, const Size(500, 700));

      Size? seen;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showAdaptiveSheet<void>(
                  context: context,
                  builder: (sheetContext) {
                    seen = MediaQuery.sizeOf(sheetContext);
                    return const SizedBox(
                      height: 120,
                      child: Center(child: Text('sheet body')),
                    );
                  },
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      // The content is told the dialog's size, not the window's.
      expect(seen!.width, lessThanOrEqualTo(452));
      expect(seen!.height, lessThanOrEqualTo(652));
    });

    testWidgets('AdaptiveDraggableSheet: draggable on a phone, a fixed panel '
        'in a dialog', (tester) async {
      Future<void> open(Size window, {required bool desktop}) async {
        PlatformFeatures.debugIsDesktopOverride = desktop;
        await useWindow(tester, window);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showAdaptiveSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => AdaptiveDraggableSheet(
                      initialChildSize: 0.6,
                      builder: (context, scrollController) => ListView(
                        controller: scrollController,
                        children: const [Text('first row')],
                      ),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
      }

      addTearDown(() => PlatformFeatures.debugIsDesktopOverride = null);

      await open(const Size(411, 891), desktop: false);
      expect(find.byType(DraggableScrollableSheet), findsOneWidget);
      expect(find.text('first row'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await open(const Size(1280, 800), desktop: true);
      expect(find.byType(DraggableScrollableSheet), findsNothing);
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('first row'), findsOneWidget);
    });
  });
}
