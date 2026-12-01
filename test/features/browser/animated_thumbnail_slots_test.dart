import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/browser/widgets/animated_thumbnail_overlay.dart';

void main() {
  group('AnimatedThumbnailSlots', () {
    final owners = <Object>[];

    Object owner() {
      final o = Object();
      owners.add(o);
      return o;
    }

    tearDown(() {
      for (final kind in AnimatedThumbnailKind.values) {
        // Drain whatever a test left held.
        for (var i = 0; i < 64; i++) {
          AnimatedThumbnailSlots.release(kind);
        }
      }
      for (final o in owners) {
        AnimatedThumbnailSlots.forget(o);
      }
      owners.clear();
    });

    test('only one video preview plays at a time', () {
      final first = owner();
      final second = owner();
      expect(
        AnimatedThumbnailSlots.tryAcquire(AnimatedThumbnailKind.video, first),
        isTrue,
      );
      expect(
        AnimatedThumbnailSlots.tryAcquire(AnimatedThumbnailKind.video, second),
        isFalse,
      );
      expect(AnimatedThumbnailSlots.hasWaiting, isTrue);

      AnimatedThumbnailSlots.release(AnimatedThumbnailKind.video);
      expect(
        AnimatedThumbnailSlots.tryAcquire(AnimatedThumbnailKind.video, second),
        isTrue,
      );
      expect(AnimatedThumbnailSlots.hasWaiting, isFalse);
    });

    test('GIFs are capped at maxGifs and videos do not use their slots', () {
      for (var i = 0; i < AnimatedThumbnailSlots.maxGifs; i++) {
        expect(
          AnimatedThumbnailSlots.tryAcquire(AnimatedThumbnailKind.gif, owner()),
          isTrue,
        );
      }
      expect(
        AnimatedThumbnailSlots.tryAcquire(AnimatedThumbnailKind.gif, owner()),
        isFalse,
      );
      expect(
        AnimatedThumbnailSlots.tryAcquire(
          AnimatedThumbnailKind.video,
          owner(),
        ),
        isTrue,
      );
    });

    test('a tile that stops waiting no longer counts as waiting', () {
      final holder = owner();
      final waiter = owner();
      AnimatedThumbnailSlots.tryAcquire(AnimatedThumbnailKind.video, holder);
      AnimatedThumbnailSlots.tryAcquire(AnimatedThumbnailKind.video, waiter);
      expect(AnimatedThumbnailSlots.hasWaiting, isTrue);
      AnimatedThumbnailSlots.forget(waiter);
      expect(AnimatedThumbnailSlots.hasWaiting, isFalse);
    });
  });
}
