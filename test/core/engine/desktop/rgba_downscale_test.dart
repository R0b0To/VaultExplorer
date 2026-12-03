import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vaultexplorer/core/engine/desktop/rgba_downscale.dart';

Uint8List _flat(int w, int h, List<int> rgba) => Uint8List.fromList([for (var i = 0; i < w * h; i++) ...rgba]);

void main() {
  group('fitInside', () {
    test('the longest side is exactly the target, the other keeps the ratio', () {
      expect(fitInside(4000, 3000, 360), (360, 270));
      expect(fitInside(3000, 4000, 360), (270, 360));
      expect(fitInside(1000, 1000, 100), (100, 100));
    });

    test('a picture that fits is never enlarged', () {
      expect(fitInside(24, 16, 180), (24, 16));
      expect(fitInside(180, 90, 180), (180, 90));
    });

    test('a very thin picture keeps at least one pixel', () {
      expect(fitInside(1, 1000, 100), (1, 100));
      expect(fitInside(1000, 1, 100), (100, 1));
    });
  });

  group('downscaleRgbaToPremultiplied', () {
    test('a flat opaque colour stays exactly that colour at any scale', () {
      final src = _flat(37, 23, [200, 100, 50, 255]);
      final r = downscaleRgbaToPremultiplied(src, 37, 23, 10);
      expect((r.width, r.height), (10, 6));
      expect(r.rgba, hasLength(10 * 6 * 4));
      for (var i = 0; i < r.rgba.length; i += 4) {
        expect(r.rgba.sublist(i, i + 4), [200, 100, 50, 255]);
      }
    });

    test('a picture that fits is only premultiplied', () {
      final src = Uint8List.fromList([10, 20, 30, 255, 100, 100, 100, 0, 255, 255, 255, 128]);
      final r = downscaleRgbaToPremultiplied(src, 3, 1, 180);
      expect((r.width, r.height), (3, 1));
      expect(r.rgba, [10, 20, 30, 255, 0, 0, 0, 0, 128, 128, 128, 128]);
    });

    test('a transparent pixel\'s colour does not bleed into its neighbours', () {
      // Left half opaque red, right half fully transparent blue, squeezed to 2 x 1.
      final row = <int>[
        for (var x = 0; x < 8; x++) ...(x < 4 ? [255, 0, 0, 255] : [0, 0, 255, 0]),
      ];
      final src = Uint8List.fromList([...row, ...row]);
      final r = downscaleRgbaToPremultiplied(src, 8, 2, 2);
      expect((r.width, r.height), (2, 1));
      expect(r.rgba, [255, 0, 0, 255, 0, 0, 0, 0]);
    });

    test('colours average inside a block, with alpha as the weight', () {
      // One block of 2 x 1: opaque black and opaque white average to mid grey.
      final src = Uint8List.fromList([0, 0, 0, 255, 255, 255, 255, 255]);
      final r = downscaleRgbaToPremultiplied(src, 2, 1, 1);
      expect((r.width, r.height), (1, 1));
      expect(r.rgba, [128, 128, 128, 255]);
    });

    test('every source pixel counts: an odd size splits into whole blocks', () {
      // A 7 x 5 picture with a single bright pixel in the last corner must still show up when squeezed to 3 x 2.
      final src = _flat(7, 5, [0, 0, 0, 255]);
      final last = (4 * 7 + 6) * 4;
      src[last] = 255;
      src[last + 1] = 255;
      src[last + 2] = 255;
      final r = downscaleRgbaToPremultiplied(src, 7, 5, 3);
      expect((r.width, r.height), (3, 2));
      final lastOut = (1 * 3 + 2) * 4;
      expect(r.rgba[lastOut], greaterThan(0));
      expect(r.rgba.sublist(0, 4), [0, 0, 0, 255], reason: 'the far corner is untouched');
    });

    test('too few bytes is an error, not a crash in the middle of a loop', () {
      expect(() => downscaleRgbaToPremultiplied(Uint8List(15), 2, 2, 1), throwsArgumentError);
      expect(() => downscaleRgbaToPremultiplied(Uint8List(16), 0, 2, 1), throwsArgumentError);
    });
  });
}
