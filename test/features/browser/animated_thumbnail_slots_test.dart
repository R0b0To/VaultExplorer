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

    bool videoAsk(Object o, [double distance = 0]) =>
        AnimatedThumbnailSlots.tryAcquire(
          AnimatedThumbnailKind.video,
          o,
          distance: distance,
        );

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
      AnimatedThumbnailSlots.releaseGifBytes(
        AnimatedThumbnailSlots.gifByteBudget,
      );
    });

    test('a lone video tile starts on its second look', () {
      final tile = owner();
      expect(videoAsk(tile), isFalse);
      expect(videoAsk(tile), isTrue);
    });

    test('the video tile nearest the middle gets the slot, not the first', () {
      final far = owner();
      final near = owner();
      expect(videoAsk(far, 400), isFalse); // registers
      expect(videoAsk(near, 20), isFalse); // registers
      expect(videoAsk(far, 400), isFalse); // near is closer
      expect(videoAsk(near, 20), isTrue);
      expect(videoAsk(far, 400), isFalse); // the slot is taken
      expect(AnimatedThumbnailSlots.hasWaiting, isTrue);

      AnimatedThumbnailSlots.release(AnimatedThumbnailKind.video);
      expect(videoAsk(far, 400), isTrue);
    });

    test('only one video preview plays at a time', () {
      final first = owner();
      final second = owner();
      videoAsk(first);
      videoAsk(second);
      expect(videoAsk(first), isTrue);
      expect(videoAsk(second), isFalse);
    });

    test('GIFs start at once and are capped at maxGifs', () {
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
    });

    test('GIFs do not use up the video slot', () {
      for (var i = 0; i < AnimatedThumbnailSlots.maxGifs; i++) {
        AnimatedThumbnailSlots.tryAcquire(AnimatedThumbnailKind.gif, owner());
      }
      final tile = owner();
      videoAsk(tile);
      expect(videoAsk(tile), isTrue);
    });

    test('GIF bytes are reserved against a shared budget and given back', () {
      const budget = AnimatedThumbnailSlots.gifByteBudget;
      expect(AnimatedThumbnailSlots.reserveGifBytes(budget - 10), isTrue);
      expect(AnimatedThumbnailSlots.reserveGifBytes(11), isFalse);
      expect(AnimatedThumbnailSlots.reserveGifBytes(10), isTrue);
      AnimatedThumbnailSlots.releaseGifBytes(budget - 10);
      expect(AnimatedThumbnailSlots.reserveGifBytes(budget - 10), isTrue);
      AnimatedThumbnailSlots.releaseGifBytes(budget);
      // Releasing more than was reserved never goes negative.
      AnimatedThumbnailSlots.releaseGifBytes(budget);
      expect(AnimatedThumbnailSlots.reserveGifBytes(budget), isTrue);
    });

    test('a tile that stops waiting no longer counts as waiting', () {
      final holder = owner();
      final waiter = owner();
      videoAsk(holder);
      videoAsk(holder); // takes the slot
      videoAsk(waiter);
      expect(AnimatedThumbnailSlots.hasWaiting, isTrue);
      AnimatedThumbnailSlots.forget(waiter);
      expect(AnimatedThumbnailSlots.hasWaiting, isFalse);
    });
  });
}
