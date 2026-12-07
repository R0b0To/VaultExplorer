import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/browser/viewer/zoom_scroll_handoff.dart';

void main() {
  const viewport = Size(400, 800);

  double tx(Matrix4 m) => m.storage[12];
  double ty(Matrix4 m) => m.storage[13];

  group('zoomMatrix / zoomMatrixScale', () {
    test('round-trips the scale and keeps the translation', () {
      final m = zoomMatrix(5, 6, 2.5);
      expect(zoomMatrixScale(m), closeTo(2.5, 1e-9));
      expect(tx(m), closeTo(5, 1e-9));
      expect(ty(m), closeTo(6, 1e-9));
    });

    test('the identity is 1x', () {
      expect(zoomMatrixScale(Matrix4.identity()), closeTo(1.0, 1e-9));
    });
  });

  group('settleZoomTransform', () {
    test('leaves the identity alone', () {
      final result = settleZoomTransform(
        Matrix4.identity(),
        viewport,
        chainPan: true,
      );
      expect(result.changed, isFalse);
      expect(result.scrollDelta, 0.0);
      expect(result.matrix.isIdentity(), isTrue);
    });

    test('resets anything at or below 1x to the identity', () {
      final result = settleZoomTransform(
        zoomMatrix(10, 10, 0.9),
        viewport,
        chainPan: true,
      );
      expect(result.changed, isTrue);
      expect(result.scrollDelta, 0.0);
      expect(result.matrix.isIdentity(), isTrue);
    });

    test('leaves a zoomed window that is inside the viewport untouched', () {
      final input = zoomMatrix(-100, -300, 2);
      final result = settleZoomTransform(input, viewport, chainPan: true);
      expect(result.changed, isFalse);
      expect(result.scrollDelta, 0.0);
      expect(identical(result.matrix, input), isTrue);
    });

    test('a drag past the top clamps the window and scrolls the list back', () {
      // Window dragged 100px past the top at 2x: 100 screen px is 50 list px.
      final result = settleZoomTransform(
        zoomMatrix(0, 100, 2),
        viewport,
        chainPan: true,
      );
      expect(result.changed, isTrue);
      expect(ty(result.matrix), closeTo(0, 1e-9));
      expect(tx(result.matrix), closeTo(0, 1e-9));
      expect(zoomMatrixScale(result.matrix), closeTo(2, 1e-9));
      expect(result.scrollDelta, closeTo(-50, 1e-9));
    });

    test('a drag past the bottom clamps the window and scrolls the list on', () {
      // At 2x the lowest valid ty is 800 - 1600 = -800; -900 is 100px past it.
      final result = settleZoomTransform(
        zoomMatrix(0, -900, 2),
        viewport,
        chainPan: true,
      );
      expect(result.changed, isTrue);
      expect(ty(result.matrix), closeTo(-800, 1e-9));
      expect(result.scrollDelta, closeTo(50, 1e-9));
    });

    test('the hand-off is divided by the zoom', () {
      final result = settleZoomTransform(
        zoomMatrix(0, 90, 3),
        viewport,
        chainPan: true,
      );
      expect(result.scrollDelta, closeTo(-30, 1e-9));
    });

    test('without chainPan the window is clamped but the list is not moved', () {
      final result = settleZoomTransform(
        zoomMatrix(0, 100, 2),
        viewport,
        chainPan: false,
      );
      expect(result.changed, isTrue);
      expect(ty(result.matrix), closeTo(0, 1e-9));
      expect(result.scrollDelta, 0.0);
    });

    test('horizontal overflow is clamped and never handed to the list', () {
      // At 3x: tx must be in [400 - 1200, 0] = [-800, 0]; 50 is past it.
      final result = settleZoomTransform(
        zoomMatrix(50, -100, 3),
        viewport,
        chainPan: true,
      );
      expect(result.changed, isTrue);
      expect(tx(result.matrix), closeTo(0, 1e-9));
      expect(ty(result.matrix), closeTo(-100, 1e-9));
      expect(result.scrollDelta, 0.0);
    });

    test('an empty viewport changes nothing', () {
      final input = zoomMatrix(0, 100, 2);
      final result = settleZoomTransform(input, Size.zero, chainPan: true);
      expect(result.changed, isFalse);
      expect(result.scrollDelta, 0.0);
      expect(identical(result.matrix, input), isTrue);
    });
  });

  group('scrollListBy', () {
    Future<ScrollController> pumpList(WidgetTester tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(),
            // 10 items of 100 in a 300 high list: scrolls from 0 to 700.
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                height: 300,
                child: ListView.builder(
                  controller: controller,
                  itemCount: 10,
                  itemExtent: 100,
                  itemBuilder: (_, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
      );
      return controller;
    }

    testWidgets('moves the offset by the delta', (tester) async {
      final controller = await pumpList(tester);
      scrollListBy(controller, 250);
      expect(controller.offset, 250);
      scrollListBy(controller, -50);
      expect(controller.offset, 200);
    });

    testWidgets('stops at both ends of the list', (tester) async {
      final controller = await pumpList(tester);
      scrollListBy(controller, 5000);
      expect(controller.offset, 700);
      scrollListBy(controller, -9000);
      expect(controller.offset, 0);
    });

    testWidgets('a zero delta leaves the list where it is', (tester) async {
      final controller = await pumpList(tester);
      scrollListBy(controller, 120);
      scrollListBy(controller, 0);
      expect(controller.offset, 120);
    });

    test('does nothing for a controller that is not attached to a list', () {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      expect(() => scrollListBy(controller, 40), returnsNormally);
    });
  });
}
