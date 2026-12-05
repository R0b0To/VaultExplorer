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

/// The leading bytes of a BMP: `BM`, the 14-byte file header, then a DIB
/// header of [dibSize] bytes. A 12-byte (BITMAPCOREHEADER) header keeps
/// unsigned 16-bit width/height; 40 bytes and up keep signed 32-bit ones.
Uint8List _bmpHeader(int width, int height, {int dibSize = 40, int? length}) {
  final b = Uint8List(length ?? 14 + dibSize);
  final d = ByteData.sublistView(b);
  b[0] = 0x42;
  b[1] = 0x4D;
  if (b.length >= 6) d.setUint32(2, b.length, Endian.little); // file size
  if (b.length >= 14) d.setUint32(10, 14 + dibSize, Endian.little); // data offset
  if (b.length >= 18) d.setUint32(14, dibSize, Endian.little);
  if (dibSize == 12) {
    if (b.length >= 22) {
      d.setUint16(18, width, Endian.little);
      d.setUint16(20, height, Endian.little);
    }
  } else {
    if (b.length >= 22) d.setInt32(18, width, Endian.little);
    if (b.length >= 26) d.setInt32(22, height, Endian.little);
  }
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
  group('extractImageDimensionsFromBytes: BMP', () {
    test('reads width and height from a BITMAPINFOHEADER', () {
      expect(extractImageDimensionsFromBytes(_bmpHeader(640, 480)), (640, 480));
    });

    test('a negative height (top-down rows) is the same size', () {
      expect(extractImageDimensionsFromBytes(_bmpHeader(640, -480)), (640, 480));
    });

    test('reads the longer V4 / V5 headers the same way', () {
      expect(
        extractImageDimensionsFromBytes(_bmpHeader(1920, 1080, dibSize: 108)),
        (1920, 1080),
      );
      expect(
        extractImageDimensionsFromBytes(_bmpHeader(1920, 1080, dibSize: 124)),
        (1920, 1080),
      );
    });

    test('reads the old 12-byte BITMAPCOREHEADER (unsigned 16-bit)', () {
      expect(
        extractImageDimensionsFromBytes(_bmpHeader(65535, 40000, dibSize: 12)),
        (65535, 40000),
      );
    });

    test('reports what the header declares, however large (RLE bombs)', () {
      // The point of parsing a BMP here: a tiny file may declare far more
      // pixels than the inline decode budget allows.
      final dims = extractImageDimensionsFromBytes(_bmpHeader(100000, 100000));
      expect(dims, (100000, 100000));
      expect(dims!.$1 * dims.$2, greaterThan(48 * 1000 * 1000));
    });

    test('a width or height of 0 is not a size', () {
      expect(extractImageDimensionsFromBytes(_bmpHeader(0, 480)), isNull);
      expect(extractImageDimensionsFromBytes(_bmpHeader(640, 0)), isNull);
    });

    test('a header cut short before the size fields gives null, not a throw', () {
      expect(extractImageDimensionsFromBytes(_bmpHeader(640, 480, length: 25)), isNull);
      expect(extractImageDimensionsFromBytes(_bmpHeader(640, 480, length: 21)), isNull);
      expect(extractImageDimensionsFromBytes(_bmpHeader(640, 480, length: 10)), isNull);
    });

    test('an unknown DIB header size is not guessed at', () {
      expect(
        extractImageDimensionsFromBytes(_bmpHeader(640, 480, dibSize: 16)),
        isNull,
      );
    });

    test('bytes 4-7 of a BMP are never mistaken for a HEIF "ftyp" box', () {
      // Those bytes are the top half of the file size and a reserved field,
      // so nothing stops them spelling "ftyp"; a BMP stays a BMP.
      final b = _bmpHeader(300, 200)..setRange(4, 8, 'ftyp'.codeUnits);
      expect(extractImageDimensionsFromBytes(b), (300, 200));
    });
  });
}
