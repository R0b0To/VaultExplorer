import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/browser/widgets/settle_touch_page_controller.dart';

void main() {
  group('SettleTouchPageController', () {
    /// Flings the pager from the first page to the second, then drags the
    /// second page's list upwards while the pager is still settling. Returns
    /// how far that list scrolled.
    Future<double> scrollListWhileSettling(
      WidgetTester tester,
      PageController pager,
    ) async {
      final list = ScrollController();
      addTearDown(list.dispose);
      addTearDown(pager.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PageView(
              controller: pager,
              children: [
                const SizedBox.expand(),
                ListView.builder(
                  controller: list,
                  itemCount: 200,
                  itemExtent: 50,
                  itemBuilder: (context, index) => Text('Item $index'),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1500);
      // The first frame only starts the settle; the second one moves it.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Precondition: the swipe is over, but the pager has not come to rest.
      expect(pager.position.isScrollingNotifier.value, isTrue);
      expect(pager.page, allOf(greaterThan(0.5), lessThan(1.0)));

      await tester.drag(
        find.byType(ListView),
        const Offset(0, -300),
        warnIfMissed: false,
      );
      final scrolled = list.offset;

      await tester.pumpAndSettle();
      return scrolled;
    }

    testWidgets('a vertical drag during the settle scrolls the page', (
      tester,
    ) async {
      final pager = SettleTouchPageController();

      final scrolled = await scrollListWhileSettling(tester, pager);

      expect(scrolled, greaterThan(100));
      // The touch did not cost the swipe: the pager still ends on the new page.
      expect(pager.page, closeTo(1.0, 0.001));
    });

    testWidgets('a stock PageController ignores that drag', (tester) async {
      // Documents the framework behaviour this controller exists to work
      // around. If this starts failing, Flutter no longer mutes a settling
      // pager's pages and the controller is not needed any more.
      final pager = PageController();

      final scrolled = await scrollListWhileSettling(tester, pager);

      expect(scrolled, 0.0);
    });

    testWidgets('a pager attached later starts where startPage says', (
      tester,
    ) async {
      // The shell's pager is rebuilt when the window is resized across a
      // layout breakpoint. It has to open on the tab that is in front by then,
      // not on the page the controller was created with.
      var inFront = 0;
      final pager = SettleTouchPageController(
        keepPage: false,
        startPage: () => inFront,
      );
      addTearDown(pager.dispose);

      Widget host(Key key) => MaterialApp(
        home: Scaffold(
          body: PageView(
            key: key,
            controller: pager,
            children: const [Text('zero'), Text('one'), Text('two')],
          ),
        ),
      );

      await tester.pumpWidget(host(const ValueKey('first pager')));
      expect(pager.page, 0.0);

      inFront = 2;
      // A different key makes this a new PageView, as a rebuilt tree would.
      await tester.pumpWidget(host(const ValueKey('rebuilt pager')));
      await tester.pump();

      expect(pager.positions, hasLength(1));
      expect(pager.page, 2.0);
      expect(find.text('two'), findsOneWidget);
    });
  });
}
