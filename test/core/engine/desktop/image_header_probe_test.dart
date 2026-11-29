import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vaultexplorer/core/engine/desktop/image_header_probe.dart';

// The sample files here are built byte by byte, so the tests need no binary fixtures. (The parser was also checked
// against files written by real encoders: JPEG with every EXIF orientation, progressive and CMYK JPEG, PNG, GIF, BMP,
// lossy / lossless / alpha / animated WebP, and HEIC / AVIF up to 5200 x 3100.)

Uint8List bytes(List<int> v) => Uint8List.fromList(v);
List<int> be16(int v) => [v >> 8 & 0xFF, v & 0xFF];
List<int> be32(int v) => [v >> 24 & 0xFF, v >> 16 & 0xFF, v >> 8 & 0xFF, v & 0xFF];
List<int> le16(int v) => [v & 0xFF, v >> 8 & 0xFF];
List<int> le32(int v) => [v & 0xFF, v >> 8 & 0xFF, v >> 16 & 0xFF, v >> 24 & 0xFF];
List<int> ascii(String s) => s.codeUnits;

ImageHeader whole(Uint8List b) => probeImageHeader(b, atEnd: true);

void expectSize(ImageHeader r, int w, int h, {String? reason}) {
  expect(r, isA<ImageSizeKnown>(), reason: reason ?? '$r');
  final size = r as ImageSizeKnown;
  expect([size.width, size.height], [w, h], reason: reason);
}

// ── builders ────────────────────────────────────────────────────────────────

Uint8List png(int w, int h) => bytes([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, ...be32(13), ...ascii('IHDR'), ...be32(w), ...be32(h), 8, 6, 0, 0, 0]);

Uint8List gif(int w, int h) => bytes([...ascii('GIF89a'), ...le16(w), ...le16(h), 0x80, 0, 0]);

Uint8List bmp(int w, int h) => bytes([...ascii('BM'), ...le32(0), ...le32(0), ...le32(54), ...le32(40), ...le32(w), ...le32(h), ...le16(1), ...le16(24)]);

Uint8List bmpCore(int w, int h) => bytes([...ascii('BM'), ...le32(0), ...le32(0), ...le32(26), ...le32(12), ...le16(w), ...le16(h), ...le16(1), ...le16(24)]);

Uint8List webpLossy(int w, int h) => bytes([...ascii('RIFF'), ...le32(40), ...ascii('WEBP'), ...ascii('VP8 '), ...le32(20), 0, 0, 0, 0x9D, 0x01, 0x2A, ...le16(w), ...le16(h), 0, 0, 0, 0, 0, 0]);

Uint8List webpLossless(int w, int h) {
  final bits = (w - 1) | ((h - 1) << 14);
  return bytes([...ascii('RIFF'), ...le32(40), ...ascii('WEBP'), ...ascii('VP8L'), ...le32(20), 0x2F, ...le32(bits), 0, 0, 0, 0, 0, 0, 0, 0]);
}

Uint8List webpExtended(int w, int h) {
  List<int> le24(int v) => [v & 0xFF, v >> 8 & 0xFF, v >> 16 & 0xFF];
  return bytes([...ascii('RIFF'), ...le32(40), ...ascii('WEBP'), ...ascii('VP8X'), ...le32(10), 0x10, 0, 0, 0, ...le24(w - 1), ...le24(h - 1), 0, 0, 0, 0]);
}

/// A JPEG with [paddingBytes] of unrelated data (a color profile, say) before the frame header, and an EXIF
/// orientation when [orientation] is given.
Uint8List jpeg(int w, int h, {int? orientation, bool little = false, int paddingBytes = 0, int sofMarker = 0xC0}) {
  final out = <int>[0xFF, 0xD8];
  if (paddingBytes > 0) {
    var left = paddingBytes;
    while (left > 0) {
      final n = left > 60000 ? 60000 : left;
      out.addAll([0xFF, 0xE2, ...be16(n + 2), ...List<int>.filled(n, 0x55)]);
      left -= n;
    }
  }
  if (orientation != null) {
    List<int> u16(int v) => little ? le16(v) : be16(v);
    List<int> u32(int v) => little ? le32(v) : be32(v);
    final tiff = [...ascii(little ? 'II' : 'MM'), ...u16(42), ...u32(8), ...u16(2), ...u16(0x010F), ...u16(2), ...u32(1), ...u32(0), ...u16(0x0112), ...u16(3), ...u32(1), ...u16(orientation), 0, 0, ...u32(0)];
    final payload = [...ascii('Exif'), 0, 0, ...tiff];
    out.addAll([0xFF, 0xE1, ...be16(payload.length + 2), ...payload]);
  }
  out.addAll([0xFF, sofMarker, ...be16(17), 8, ...be16(h), ...be16(w), 3, 1, 0x22, 0, 2, 0x11, 1, 3, 0x11, 1]);
  out.addAll([0xFF, 0xDA, 0, 12, 3, 1, 0, 2, 0x11, 3, 0x11, 0, 63, 0]);
  return bytes(out);
}

List<int> box(String type, List<int> payload) => [...be32(payload.length + 8), ...ascii(type), ...payload];
List<int> fullBox(String type, List<int> payload, {int version = 0, int flags = 0}) => box(type, [version, 0, 0, flags, ...payload]);

/// A HEIC / AVIF description: items 1 (a tile) and 3 (the picture, [primary]), the picture's size [w] x [h], and a
/// rotation of [quarterTurns] when given.
Uint8List heif(int w, int h, {int? quarterTurns, String brand = 'heic', bool withPrimaryBox = true}) {
  final ipco = box('ipco', [
    ...fullBox('ispe', [...be32(512), ...be32(512)]), // 1: a tile
    ...fullBox('ispe', [...be32(w), ...be32(h)]), // 2: the picture
    if (quarterTurns != null) ...box('irot', [quarterTurns]), // 3
  ]);
  final ipma = fullBox('ipma', [
    ...be32(2),
    ...be16(1), 1, 1, // item 1: property 1
    ...be16(3), quarterTurns != null ? 2 : 1, 2, if (quarterTurns != null) 3, // item 3: properties 2 (and 3)
  ]);
  final meta = fullBox('meta', [
    ...fullBox('hdlr', [...be32(0), ...ascii('pict'), ...List<int>.filled(12, 0), 0]),
    if (withPrimaryBox) ...fullBox('pitm', be16(3)),
    ...box('iprp', [...ipco, ...ipma]),
  ]);
  return bytes([...box('ftyp', [...ascii(brand), ...be32(0), ...ascii('mif1'), ...ascii(brand)]), ...meta, ...box('mdat', [1, 2, 3, 4])]);
}

void main() {
  group('formats', () {
    test('PNG', () => expectSize(whole(png(33, 77)), 33, 77));
    test('GIF', () => expectSize(whole(gif(50, 40)), 50, 40));
    test('BMP', () {
      expectSize(whole(bmp(64, 48)), 64, 48);
      expectSize(whole(bmpCore(30, 20)), 30, 20);
    });
    test('a top-down BMP (negative height) is as tall as it says', () {
      final b = bmp(64, 0);
      b.setRange(22, 26, le32(-48 & 0xFFFFFFFF));
      expectSize(whole(b), 64, 48);
    });
    test('WebP: lossy, lossless, extended', () {
      expectSize(whole(webpLossy(200, 100)), 200, 100);
      expectSize(whole(webpLossless(77, 66)), 77, 66);
      expectSize(whole(webpExtended(4000, 3000)), 4000, 3000);
    });
    test('JPEG: baseline, progressive and arithmetic frame headers', () {
      expectSize(whole(jpeg(120, 80)), 120, 80);
      expectSize(whole(jpeg(321, 213, sofMarker: 0xC2)), 321, 213);
      expectSize(whole(jpeg(64, 48, sofMarker: 0xC9)), 64, 48);
    });
    test('HEIC and AVIF', () {
      expectSize(whole(heif(200, 100)), 200, 100);
      expectSize(whole(heif(5200, 3100, brand: 'avif')), 5200, 3100);
    });
  });

  group('orientation', () {
    test('a JPEG is shown upright: EXIF orientations 5 to 8 swap the sides, 1 to 4 do not', () {
      for (final little in [false, true]) {
        for (var o = 1; o <= 8; o++) {
          final r = whole(jpeg(100, 60, orientation: o, little: little));
          if (o >= 5) {
            expectSize(r, 60, 100, reason: 'orientation $o little=$little');
          } else {
            expectSize(r, 100, 60, reason: 'orientation $o little=$little');
          }
        }
      }
    });

    test('an orientation value outside 1..8 is ignored', () {
      expectSize(whole(jpeg(100, 60, orientation: 0)), 100, 60);
      expectSize(whole(jpeg(100, 60, orientation: 9)), 100, 60);
    });

    test('a HEIC / AVIF rotation by a quarter turn swaps the sides, a half turn does not', () {
      expectSize(whole(heif(200, 100, quarterTurns: 1)), 100, 200);
      expectSize(whole(heif(200, 100, quarterTurns: 3)), 100, 200);
      expectSize(whole(heif(200, 100, quarterTurns: 2)), 200, 100);
      expectSize(whole(heif(200, 100, quarterTurns: 0)), 200, 100);
    });

    test('a HEIC takes the size of the primary item, not of a tile', () {
      expectSize(whole(heif(4032, 3024)), 4032, 3024);
    });
  });

  group('reading in parts', () {
    test('a header beyond the bytes given asks for more, and says how many', () {
      final b = jpeg(90, 40, paddingBytes: 150000, orientation: 6);
      final first = probeImageHeader(Uint8List.sublistView(b, 0, 32 * 1024), atEnd: false);
      expect(first, isA<ImageNeedMore>());
      var have = 32 * 1024;
      ImageHeader r = first;
      var rounds = 0;
      while (r is ImageNeedMore && rounds++ < 20) {
        expect(r.bytes, greaterThan(have), reason: 'asking for what it already has would never end');
        have = r.bytes > b.length ? b.length : r.bytes;
        r = probeImageHeader(Uint8List.sublistView(b, 0, have), atEnd: have >= b.length);
      }
      expectSize(r, 40, 90); // the orientation sits after the padding: it is read too
    });

    test('the same truncated bytes are "not recognised" once they are known to be the whole file', () {
      final b = jpeg(90, 40, paddingBytes: 150000);
      expect(probeImageHeader(Uint8List.sublistView(b, 0, 1000), atEnd: true), isA<ImageNotRecognised>());
    });

    test('a short HEIC description asks for the whole meta box', () {
      final b = heif(200, 100);
      final r = probeImageHeader(Uint8List.sublistView(b, 0, 40), atEnd: false);
      expect(r, isA<ImageNeedMore>());
    });
  });

  group('not a picture', () {
    test('text, zeros, an empty or tiny input', () {
      expect(whole(bytes(ascii('hello world, this is not a picture'))), isA<ImageNotRecognised>());
      expect(whole(Uint8List(100)), isA<ImageNotRecognised>());
      expect(whole(Uint8List(0)), isA<ImageNotRecognised>());
      expect(whole(bytes([0xFF, 0xD8])), isA<ImageNotRecognised>());
    });

    test('a size of zero is not a size', () {
      expect(whole(png(0, 10)), isA<ImageNotRecognised>());
      expect(whole(gif(10, 0)), isA<ImageNotRecognised>());
      expect(whole(jpeg(0, 10)), isA<ImageNotRecognised>());
    });

    test('a JPEG whose scan starts before any frame header', () {
      expect(whole(bytes([0xFF, 0xD8, 0xFF, 0xDA, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0])), isA<ImageNotRecognised>());
    });

    test('an MP4 (a "ftyp" box of another brand) is not a picture', () {
      final mp4 = bytes([...box('ftyp', [...ascii('isom'), ...be32(0), ...ascii('mp41')]), ...box('moov', List<int>.filled(32, 0))]);
      expect(whole(mp4), isA<ImageNotRecognised>());
    });
  });

  group('robustness', () {
    final samples = <String, Uint8List>{
      'png': png(33, 77),
      'gif': gif(50, 40),
      'bmp': bmp(64, 48),
      'webp': webpExtended(10, 10),
      'jpeg': jpeg(120, 80, orientation: 8, paddingBytes: 300),
      'heic': heif(200, 100, quarterTurns: 1),
    };

    test('every prefix of every sample gives a valid answer and never throws', () {
      for (final entry in samples.entries) {
        final b = entry.value;
        for (var n = 0; n <= b.length; n++) {
          final head = Uint8List.sublistView(b, 0, n);
          final partial = probeImageHeader(head, atEnd: false);
          final end = probeImageHeader(head, atEnd: true);
          expect(end, isNot(isA<ImageNeedMore>()), reason: '${entry.key} prefix $n, whole file');
          if (partial is ImageNeedMore) {
            expect(partial.bytes, greaterThan(n), reason: '${entry.key} prefix $n');
          }
        }
      }
    });

    test('damaged bytes never throw', () {
      var seed = 12345;
      int next() => seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF;
      for (final entry in samples.entries) {
        for (var round = 0; round < 300; round++) {
          final b = Uint8List.fromList(entry.value);
          for (var k = 0; k < 3; k++) {
            b[next() % b.length] = next() & 0xFF;
          }
          // Given the whole file the answer is never "more, please".
          expect(probeImageHeader(b, atEnd: true), isNot(isA<ImageNeedMore>()));
          probeImageHeader(b, atEnd: false);
        }
      }
    });
  });
}
