import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/browser/viewer/pip/floating_video_player.dart';

void main() {
  group('floatingPlayerSquish', () {
    // A 100-high window whose lowest allowed top is 500.
    double squish(double dragCenterY) => floatingPlayerSquish(
      dragCenterY: dragCenterY,
      height: 100,
      maxTop: 500,
    );

    test('is zero while the window can still follow the finger', () {
      expect(squish(300), 0);
      // Top exactly on the lowest resting spot: nothing yet.
      expect(squish(550), 0);
    });

    test('grows as the finger pushes past the bottom edge', () {
      // 20 px past the edge of a 100 px window.
      expect(squish(570), closeTo(0.2, 1e-9));
      expect(squish(585), closeTo(0.35, 1e-9));
    });

    test('is capped', () {
      expect(squish(2000), 0.7);
    });

    test('ignores a window with no height', () {
      expect(
        floatingPlayerSquish(dragCenterY: 900, height: 0, maxTop: 500),
        0,
      );
    });
  });

  group('floatingPlayerShouldClose', () {
    test('closes when squashed far enough, however slowly it is let go', () {
      expect(floatingPlayerShouldClose(squish: 0.35, velocityY: 0), isTrue);
      expect(floatingPlayerShouldClose(squish: 0.7, velocityY: 0), isTrue);
    });

    test('springs back when only squashed a little', () {
      expect(floatingPlayerShouldClose(squish: 0.2, velocityY: 0), isFalse);
      expect(floatingPlayerShouldClose(squish: 0.2, velocityY: 300), isFalse);
    });

    test('closes on a flick down with a little squash', () {
      expect(floatingPlayerShouldClose(squish: 0.1, velocityY: 1500), isTrue);
    });

    test('a flick down that never reached the edge does not close', () {
      expect(floatingPlayerShouldClose(squish: 0, velocityY: 3000), isFalse);
      expect(floatingPlayerShouldClose(squish: 0.05, velocityY: 3000), isFalse);
    });

    test('pulling back up cancels, even when squashed', () {
      expect(floatingPlayerShouldClose(squish: 0.6, velocityY: -800), isFalse);
    });
  });
}
