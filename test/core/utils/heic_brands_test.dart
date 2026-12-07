import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_images.dart' show looksLikeAvif;
import 'package:vaultexplorer/core/utils/heic_brands.dart';

const _fixtures = 'android/app/src/main/cpp/imaging/test/fixtures';

Uint8List fixture(String name) => File('$_fixtures/$name').readAsBytesSync();

/// An `ftyp` box: size, 'ftyp', [major], a zero minor version, the [compatible] brands.
Uint8List _ftyp(String major, List<String> compatible, {int? size}) {
  final b = BytesBuilder();
  final total = 16 + compatible.length * 4;
  final s = size ?? total;
  b.add([(s >> 24) & 0xFF, (s >> 16) & 0xFF, (s >> 8) & 0xFF, s & 0xFF]);
  b.add('ftyp'.codeUnits);
  b.add(major.codeUnits);
  b.add([0, 0, 0, 0]);
  for (final c in compatible) {
    b.add(c.codeUnits);
  }
  return b.toBytes();
}

void main() {
  group('looksLikeHeic', () {
    test('every real HEIC fixture, whatever it holds (grid, alpha, rotated, 10-bit, ...)', () {
      final names = Directory(_fixtures).listSync().map((e) => e.uri.pathSegments.last).where((n) => n.startsWith('heic_') && n.endsWith('.heic')).toList();
      expect(names.length, greaterThan(20));
      for (final name in names) {
        expect(looksLikeHeic(fixture(name)), isTrue, reason: name);
        expect(looksLikeAvif(fixture(name)), isFalse, reason: '$name must not be taken for an AVIF');
      }
    });

    test('AVIF files are not HEIC, even though they share the container and the mif1 brand', () {
      for (final name in ['avif_opaque.avif', 'avif_still_alpha.avif', 'avif_lossy.avif', 'avif_10bit.avif', 'avif_anim.avif']) {
        expect(looksLikeHeic(fixture(name)), isFalse, reason: name);
        expect(looksLikeAvif(fixture(name)), isTrue, reason: name);
      }
    });

    test('video and audio in the same container are not pictures', () {
      for (final name in ['h264.mp4', 'av1.mp4', 'hevc.mp4', 'audio_only.m4a']) {
        expect(looksLikeHeic(fixture(name)), isFalse, reason: name);
      }
    });

    test('the HEVC brands, as major or compatible brand', () {
      for (final brand in ['heic', 'heix', 'hevc', 'hevx', 'heim', 'heis']) {
        expect(looksLikeHeic(_ftyp(brand, [])), isTrue, reason: 'major $brand');
        expect(looksLikeHeic(_ftyp('isom', [brand])), isTrue, reason: 'compatible $brand');
      }
    });

    test('the generic still-picture brands count unless an AVIF brand is also listed', () {
      expect(looksLikeHeic(_ftyp('mif1', ['mif1'])), isTrue);
      expect(looksLikeHeic(_ftyp('msf1', [])), isTrue);
      expect(looksLikeHeic(_ftyp('mif1', ['avif'])), isFalse);
      expect(looksLikeHeic(_ftyp('heic', ['mif1', 'avis'])), isFalse, reason: 'AVIF wins whatever else is listed');
    });

    test('other ISO base media brands are not HEIC', () {
      for (final brand in ['isom', 'mp42', 'M4A ', 'qt  ', '3gp4']) {
        expect(looksLikeHeic(_ftyp(brand, [brand])), isFalse, reason: brand);
      }
    });

    test('anything that is not an ftyp box is not HEIC', () {
      expect(looksLikeHeic(Uint8List(0)), isFalse);
      expect(looksLikeHeic(Uint8List(15)), isFalse);
      expect(looksLikeHeic(Uint8List.fromList(List.generate(64, (i) => i * 7 & 0xFF))), isFalse);
      final png = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, ...List.filled(32, 0)]);
      expect(looksLikeHeic(png), isFalse);
      final notFtyp = _ftyp('heic', [])..setRange(4, 8, 'moov'.codeUnits);
      expect(looksLikeHeic(notFtyp), isFalse);
    });

    test('a nonsense box size looks at a bounded stretch instead of reading past the data', () {
      expect(looksLikeHeic(_ftyp('heic', ['mif1'], size: 0)), isTrue);
      expect(looksLikeHeic(_ftyp('heic', ['mif1'], size: 1)), isTrue);
      expect(looksLikeHeic(_ftyp('heic', ['mif1'], size: 0x7FFFFFFF)), isTrue);
      // The brand sits beyond a declared size that ends first: not seen.
      final cut = _ftyp('isom', ['isom', 'heic'], size: 20);
      expect(looksLikeHeic(cut), isFalse);
    });

    test('a truncated file that still has its ftyp is recognised from the first bytes alone', () {
      final whole = fixture('heic_grid.heic');
      expect(looksLikeHeic(Uint8List.sublistView(whole, 0, 40)), isTrue);
    });
  });

  group('hasHeicExtension', () {
    test('matches heic and heif in any case, and nothing else', () {
      for (final n in ['IMG_0001.HEIC', 'a.heic', 'photo.heif', 'x.HeIf', 'dir.heic/name.heic']) {
        expect(hasHeicExtension(n), isTrue, reason: n);
      }
      for (final n in ['a.heic.png', 'a.avif', 'heic', 'a.heics', 'a.jpg', '']) {
        expect(hasHeicExtension(n), isFalse, reason: n);
      }
    });
  });
}
