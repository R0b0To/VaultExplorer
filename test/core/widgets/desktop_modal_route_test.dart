import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/platform_features.dart';
import 'package:vaultexplorer/core/widgets/desktop_window_frame.dart';
import 'package:vaultexplorer/core/widgets/desktop_window_title_bar.dart';

void main() {
  setUp(() {
    PlatformFeatures.debugIsWindowsOverride = true;
  });

  tearDown(() {
    PlatformFeatures.debugIsWindowsOverride = null;
  });

  void useDesktopWindow(WidgetTester tester) {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> openCard(WidgetTester tester, BuildContext context) async {
    unawaited(
      showDesktopModal<void>(
        context,
        builder: (_, _) => const Center(
          child: SizedBox(
            width: 240,
            height: 240,
            child: Material(child: Text('card')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the caption row stays clickable and unblurred under the modal', (
    tester,
  ) async {
    useDesktopWindow(tester);
    var captionTaps = 0;
    late BuildContext homeContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            homeContext = context;
            return Column(
              children: [
                SizedBox(
                  height: kDesktopTitleBarHeight,
                  child: TextButton(
                    onPressed: () => captionTaps++,
                    child: const Text('caption'),
                  ),
                ),
                const Expanded(child: SizedBox.expand()),
              ],
            );
          },
        ),
      ),
    );

    await openCard(tester, homeContext);
    expect(find.text('card'), findsOneWidget);

    // The blur starts right under the caption row, not at the window's top.
    expect(
      tester.getTopLeft(find.byType(BackdropFilter)).dy,
      kDesktopTitleBarHeight,
    );

    // A press in the caption row reaches what is drawn there, and does not
    // dismiss the modal.
    await tester.tap(find.text('caption'));
    await tester.pumpAndSettle();
    expect(captionTaps, 1);
    expect(find.text('card'), findsOneWidget);

    // The barrier below the row still dismisses it.
    await tester.tapAt(const Offset(40, 400));
    await tester.pumpAndSettle();
    expect(find.text('card'), findsNothing);
  });

  testWidgets('tabs in the caption row stop taking presses under the modal', (
    tester,
  ) async {
    useDesktopWindow(tester);
    var tabTaps = 0;
    late BuildContext homeContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            homeContext = context;
            return Column(
              children: [
                DesktopWindowTitleBar(
                  height: kDesktopTitleBarHeight,
                  tabs: TextButton(
                    onPressed: () => tabTaps++,
                    child: const Text('tab'),
                  ),
                ),
                const Expanded(child: SizedBox.expand()),
              ],
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('tab'));
    expect(tabTaps, 1);

    await openCard(tester, homeContext);
    await tester.tap(find.text('tab'), warnIfMissed: false);
    // An ignored tab lets the press fall through to the title bar's drag
    // region, whose DoubleTapGestureRecognizer leaves a kDoubleTapMinTime
    // timer pending until kDoubleTapTimeout elapses.
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
    expect(tabTaps, 1);
    expect(find.text('card'), findsOneWidget);

    // The window buttons belong to the window, so they stay live.
    expect(find.byTooltip('Close'), findsOneWidget);
    await tester.tap(find.byTooltip('Minimize'));
    await tester.pumpAndSettle();
    expect(find.text('card'), findsOneWidget);
  });

  test('a modal floats as a card only while the window has room around it', () {
    expect(desktopModalFillsWindow(const Size(1280, 800), 0), isFalse);
    expect(desktopModalFillsWindow(const Size(808, 800), 0), isFalse);
    expect(desktopModalFillsWindow(const Size(807, 800), 0), isTrue);
    expect(desktopModalFillsWindow(const Size(1280, 560), 0), isFalse);
    expect(desktopModalFillsWindow(const Size(1280, 559), 0), isTrue);
    // The caption row's height is not available to the modal.
    expect(desktopModalFillsWindow(const Size(1280, 591), 32), isTrue);
    expect(desktopModalFillsWindow(const Size(1280, 592), 32), isFalse);
  });

  testWidgets('the card fills the window under the caption row when small', (
    tester,
  ) async {
    useDesktopWindow(tester);
    tester.view.physicalSize = const Size(600, 700);
    late BuildContext homeContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            homeContext = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    unawaited(
      showDesktopModal<void>(
        homeContext,
        builder: (_, inset) => DesktopModalCard(
          captionInset: inset,
          maxWidth: 950,
          maxHeight: 700,
          child: const Text('card'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final card = find.ancestor(
      of: find.text('card'),
      matching: find.byType(Material),
    );
    expect(tester.getTopLeft(card.first), const Offset(0, kDesktopTitleBarHeight));
    expect(
      tester.getSize(card.first),
      const Size(600, 700 - kDesktopTitleBarHeight),
    );

    // Growing the window turns it back into a floating card.
    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();
    expect(tester.getSize(card.first), const Size(950, 700));
  });
}
