import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/utils/image_dimensions.dart';

/// The leading bytes of a WebP: `RIFF`, a size, `WEBP`, a first chunk
/// ([fourcc], its size) and, for `VP8X`, the flags byte and canvas size.
Uint8List _webpHeader(String fourcc, {int flags = 0, int length = 30}) {
  final b = Uint8List(length);
  b.setRange(0, 4, 'RIFF'.codeUnits);
  b.setRange(8, 12, 'WEBP'.codeUnits);
  b.setRange(12, 16, fourcc.codeUnits);
  b[16] = 10;
  if (length > 20) b[20] = flags;
  return b;
}

void main() {
  group('isAnimatedWebp', () {
    test('an extended WebP with the animation flag is animated', () {
      expect(isAnimatedWebp(_webpHeader('VP8X', flags: 0x02)), isTrue);
    });

    test('the animation flag among the others (ICC, alpha, EXIF, XMP) still counts', () {
      expect(isAnimatedWebp(_webpHeader('VP8X', flags: 0x20 | 0x10 | 0x08 | 0x04 | 0x02)), isTrue);
    });

    test('an extended WebP without the animation flag is a still', () {
      expect(isAnimatedWebp(_webpHeader('VP8X', flags: 0x10)), isFalse);
      expect(isAnimatedWebp(_webpHeader('VP8X', flags: 0x20 | 0x10 | 0x08 | 0x04)), isFalse);
      expect(isAnimatedWebp(_webpHeader('VP8X')), isFalse);
    });

    test('a plain lossy or lossless WebP is a still, whatever sits at the flags offset', () {
      // In a VP8L file byte 20 is bitstream data; real files have 0x2f there,
      // which has the 0x02 bit set.
      expect(isAnimatedWebp(_webpHeader('VP8L', flags: 0x2f)), isFalse);
      expect(isAnimatedWebp(_webpHeader('VP8 ', flags: 0xf0 | 0x02)), isFalse);
    });

    test('21 bytes are enough, 20 are not', () {
      expect(isAnimatedWebp(_webpHeader('VP8X', flags: 0x02, length: 21)), isTrue);
      expect(isAnimatedWebp(_webpHeader('VP8X', flags: 0x02, length: 20)), isFalse);
    });

    test('anything that is not a WebP is not animated', () {
      expect(isAnimatedWebp(Uint8List(0)), isFalse);
      expect(isAnimatedWebp(Uint8List.fromList('GIF89a'.codeUnits)), isFalse);
      final notRiff = _webpHeader('VP8X', flags: 0x02)..setRange(0, 4, 'RIFX'.codeUnits);
      expect(isAnimatedWebp(notRiff), isFalse);
      final notWebp = _webpHeader('VP8X', flags: 0x02)..setRange(8, 12, 'WAVE'.codeUnits);
      expect(isAnimatedWebp(notWebp), isFalse);
    });
  });
}
