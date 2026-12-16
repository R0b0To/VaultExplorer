import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/responsive.dart';
import 'package:vaultexplorer/core/widgets/layout/docked_content_frame.dart';
import 'package:vaultexplorer/core/widgets/layout/resizable_split_pane.dart';

void main() {
  group('ResizableSplitPane.firstReveal', () {
    const firstKey = ValueKey('first');
    const secondKey = ValueKey('second');

    Future<AnimationController> pumpPane(WidgetTester tester) async {
      final reveal = AnimationController(vsync: tester, value: 1);
      addTearDown(reveal.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 400,
              child: ResizableSplitPane(
                axis: Axis.horizontal,
                initialFraction: 0.3,
                minFirstExtent: 100,
                minSecondExtent: 100,
                dividerExtent: 8,
                firstReveal: reveal,
                first: const SizedBox.expand(key: firstKey),
                second: const SizedBox.expand(key: secondKey),
              ),
            ),
          ),
        ),
      );
      return reveal;
    }

    testWidgets('slides the first child out and gives its room to the second', (
      tester,
    ) async {
      final reveal = await pumpPane(tester);
      // Fully shown: 30% of the 792 px that are not divider, then the divider.
      const first = 792 * 0.3;
      expect(tester.getSize(find.byKey(firstKey)).width, closeTo(first, 0.01));
      expect(
        tester.getSize(find.byKey(secondKey)).width,
        closeTo(800 - first - 8, 0.01),
      );

      // Half way: the first child keeps its width but only half of it shows,
      // pinned to the second child's edge, and the second one grows.
      reveal.value = 0.5;
      await tester.pump();
      expect(tester.getSize(find.byKey(firstKey)).width, closeTo(first, 0.01));
      expect(
        tester.getTopRight(find.byKey(firstKey)).dx,
        closeTo(first * 0.5, 0.01),
      );
      expect(
        tester.getSize(find.byKey(secondKey)).width,
        closeTo(800 - first * 0.5 - 4, 0.01),
      );

      // Hidden: the second child has the whole width.
      reveal.value = 0;
      await tester.pump();
      expect(tester.getSize(find.byKey(secondKey)).width, closeTo(800, 0.01));
    });

    testWidgets('keeps the first child mounted while it is hidden', (
      tester,
    ) async {
      final reveal = await pumpPane(tester);
      reveal.value = 0;
      await tester.pump();
      expect(find.byKey(firstKey), findsNothing);
      expect(find.byKey(firstKey, skipOffstage: false), findsOneWidget);
    });
  });

  group('DockedContentFrame', () {
    testWidgets('a hidden sidebar takes no width and the scope says so', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      Size? beside;
      bool? present;
      Widget frame({required bool shown}) => MaterialApp(
        home: DockedContentFrame(
          consumedWidth: shown ? 300 : 0,
          present: shown,
          child: Builder(
            builder: (context) {
              beside = MediaQuery.sizeOf(context);
              present = DockedSidebarScope.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      await tester.pumpWidget(frame(shown: true));
      expect(beside, const Size(700, 600));
      expect(present, isTrue);

      await tester.pumpWidget(frame(shown: false));
      expect(beside, const Size(1000, 600));
      expect(present, isFalse);
    });
  });
}
