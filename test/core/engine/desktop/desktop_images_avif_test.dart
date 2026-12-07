// The AVIF route of DesktopImages: the engine's thumbnailer does not read AVIF and Flutter's desktop codecs cannot, so
// an AVIF is decoded and scaled by the engine's own AVIF decoder (the 'avifThumbnail' worker op) and only encoded as
// PNG on this side. Here the worker is a fake; desktop_avif_test.dart runs the real op against the real library.
import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_images.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_native_thumbnails.dart';
import 'package:vaultexplorer/core/engine/desktop/ve_native.dart';

const _fixtures = 'android/app/src/main/cpp/imaging/test/fixtures';

Uint8List fixture(String name) => File('$_fixtures/$name').readAsBytesSync();

const _pngSignature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

/// A fake worker pool: records every call and answers like the real ops do.
class _FakePool {
  _FakePool({this.avif});

  /// The 'avifThumbnail' reply; null means the engine could not decode it.
  final List<Object?>? avif;
  final List<(String, List<Object?>)> calls = [];

  List<String> get ops => [for (final c in calls) c.$1];

  Future<Object?> call(String op, [List<Object?> args = const []]) async {
    calls.add((op, args));
    switch (op) {
      case 'avifThumbnail':
        return avif ?? [veErrFailed, 0, 0, 0, 0, null];
      default:
        // The engine's JPEG / PNG / WebP thumbnailer does not know an AVIF.
        return [veErrUnsupported, null, const <int>[]];
    }
  }
}

List<Object?> _avifReply({int sourceWidth = 4032, int sourceHeight = 3024, int width = 24, int height = 18}) => [
  veOk,
  sourceWidth,
  sourceHeight,
  width,
  height,
  Uint8List.fromList([for (var i = 0; i < width * height; i++) ...[(i * 7) & 0xFF, (i * 3) & 0xFF, 40, 255]]),
];

void main() {
  group('looksLikeAvif', () {
    test('real AVIF files: stills, with alpha, 10-bit and animated', () {
      for (final name in ['avif_opaque.avif', 'avif_still_alpha.avif', 'avif_lossy.avif', 'avif_10bit.avif', 'avif_anim.avif']) {
        expect(looksLikeAvif(fixture(name)), isTrue, reason: name);
      }
    });

    test('other ISO base media files are not AVIF', () {
      for (final name in ['h264.mp4', 'av1.mp4', 'hevc.mp4', 'audio_only.m4a']) {
        expect(looksLikeAvif(fixture(name)), isFalse, reason: name);
      }
    });

    test('a HEIC lists heic / mif1 and no avif brand', () {
      final heic = _ftyp('heic', ['mif1', 'heic']);
      expect(looksLikeAvif(heic), isFalse);
    });

    test('the avif brand counts as a compatible brand too, and an odd box size does not hide it', () {
      expect(looksLikeAvif(_ftyp('mif1', ['miaf', 'avif'])), isTrue);
      expect(looksLikeAvif(_ftyp('mif1', ['avif'], size: 0)), isTrue);
      expect(looksLikeAvif(_ftyp('avis', ['msf1'])), isTrue);
    });

    test('too short, or not a media file at all', () {
      expect(looksLikeAvif(Uint8List(0)), isFalse);
      expect(looksLikeAvif(Uint8List.fromList([0, 0, 0, 0x10, 0x66, 0x74, 0x79, 0x70, 0x61, 0x76, 0x69])), isFalse);
      expect(looksLikeAvif(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, ...List.filled(40, 0)])), isFalse);
    });
  });

  group('DesktopImages with an AVIF', () {
    late _FakePool pool;
    late List<String> wholeReads;
    late DesktopImages images;

    DesktopImages build(_FakePool p, Uint8List? file) => DesktopImages(
      readWhole: (vol, path, maxBytes) async {
        wholeReads.add(path);
        return file;
      },
      native: DesktopNativeThumbnails(call: p.call),
    );

    setUp(() => wholeReads = []);

    test('is decoded by the engine, scaled there, and answered as PNG with the source size', () async {
      pool = _FakePool(avif: _avifReply());
      images = build(pool, fixture('avif_opaque.avif'));

      final t = await images.thumbnail(1, '/p/photo.avif', targetSize: 360);

      expect(t, isNotNull);
      expect(t!.bytes.sublist(0, 8), _pngSignature);
      expect((t.width, t.height), (4032, 3024), reason: 'the SOURCE size, for the true aspect ratio');
      // The native thumbnailer is asked first (it answers "not mine"), then the AVIF op gets the file's bytes.
      expect(pool.ops, ['imageThumbnail', 'avifThumbnail']);
      expect(pool.calls.last.$2.last, 360);
      expect(wholeReads, ['/p/photo.avif']);
    });

    test('the AVIF is recognised by its content, not by its name', () async {
      pool = _FakePool(avif: _avifReply());
      images = build(pool, fixture('avif_still_alpha.avif'));
      final t = await images.thumbnail(1, '/p/renamed.jpg', targetSize: 180);
      expect(t, isNotNull);
      expect(pool.ops, contains('avifThumbnail'));
    });

    test('a picture the engine cannot decode is "no thumbnail"', () async {
      pool = _FakePool(); // avifThumbnail answers veErrFailed
      images = build(pool, fixture('avif_opaque.avif'));
      expect(await images.thumbnail(1, '/p/broken.avif', targetSize: 180), isNull);
    });

    test('an engine without a native pool has no AVIF thumbnails (as before), and does not throw', () async {
      images = DesktopImages(readWhole: (vol, path, maxBytes) async => fixture('avif_opaque.avif'));
      expect(await images.thumbnail(1, '/p/photo.avif', targetSize: 180), isNull);
    });

    test('a file that is not an AVIF never reaches the AVIF op', () async {
      pool = _FakePool(avif: _avifReply());
      images = build(pool, Uint8List.fromList(List<int>.generate(200, (i) => (i * 31 + 7) & 0xFF)));
      expect(await images.thumbnail(1, '/p/odd.bmp', targetSize: 180), isNull);
      expect(pool.ops, ['imageThumbnail']);
    });

    test('a host file is read from disk and goes the same way', () async {
      final dir = await Directory.systemTemp.createTemp('avif_thumb_test');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/pic.avif')..writeAsBytesSync(fixture('avif_opaque.avif'));
      pool = _FakePool(avif: _avifReply(sourceWidth: 24, sourceHeight: 16, width: 24, height: 16));
      images = build(pool, null);

      final t = await images.thumbnail(null, file.path, targetSize: 180, hostFile: true);

      expect(t, isNotNull);
      expect((t!.width, t.height), (24, 16));
      expect(pool.ops, ['imageThumbnailFile', 'avifThumbnail']);
      expect(wholeReads, isEmpty, reason: 'a host file is not a vault file');
    });

    test('thumbnailFromBytes (a comic cover, an archive entry) handles an AVIF too', () async {
      pool = _FakePool(avif: _avifReply());
      images = build(pool, null);
      final t = await images.thumbnailFromBytes(fixture('avif_opaque.avif'), targetSize: 180);
      expect(t, isNotNull);
      expect(t!.bytes.sublist(0, 8), _pngSignature);
      expect(pool.ops, ['imageThumbnailMem', 'avifThumbnail']);
    });
  });

  // A HEIC takes the same route: Flutter's desktop codecs cannot decode it either. The engine's 'avifThumbnail' op
  // opens it with its HEVC decoder (ve_avif_open picks the decoder from the brands) and answers the picture the way it
  // is shown, rotated as the file says.
  group('DesktopImages with a HEIC', () {
    late List<String> wholeReads;

    DesktopImages build(_FakePool p, Uint8List? file) => DesktopImages(
      readWhole: (vol, path, maxBytes) async {
        wholeReads.add(path);
        return file;
      },
      native: DesktopNativeThumbnails(call: p.call),
    );

    setUp(() => wholeReads = []);

    test('is decoded by the engine, scaled there, and answered as PNG with the source size', () async {
      final pool = _FakePool(avif: _avifReply(sourceWidth: 3024, sourceHeight: 4032, width: 18, height: 24));
      final images = build(pool, fixture('heic_grid_rot1.heic'));

      final t = await images.thumbnail(1, '/p/IMG_0001.HEIC', targetSize: 360);

      expect(t, isNotNull);
      expect(t!.bytes.sublist(0, 8), _pngSignature);
      expect((t.width, t.height), (3024, 4032), reason: 'the SOURCE size as shown (a portrait photo), for the true aspect ratio');
      expect(pool.ops, ['imageThumbnail', 'avifThumbnail']);
      expect(pool.calls.last.$2.last, 360);
      expect(wholeReads, ['/p/IMG_0001.HEIC']);
    });

    test('every kind of HEIC is recognised by its content, not by its name', () async {
      for (final name in ['heic_plain.heic', 'heic_grid.heic', 'heic_alpha.heic', 'heic_rot1.heic', 'heic_b10.heic']) {
        final pool = _FakePool(avif: _avifReply());
        final images = build(pool, fixture(name));
        final t = await images.thumbnail(1, '/p/renamed.jpg', targetSize: 180);
        expect(t, isNotNull, reason: name);
        expect(pool.ops, contains('avifThumbnail'), reason: name);
      }
    });

    test('a HEIC the engine cannot decode (built without FFmpeg, or damaged) is "no thumbnail"', () async {
      final pool = _FakePool(); // avifThumbnail answers veErrFailed
      final images = build(pool, fixture('heic_plain.heic'));
      expect(await images.thumbnail(1, '/p/broken.heic', targetSize: 180), isNull);
      expect(pool.ops, contains('avifThumbnail'));
    });

    test('an engine without a native pool has no HEIC thumbnails (as before), and does not throw', () async {
      final images = DesktopImages(readWhole: (vol, path, maxBytes) async => fixture('heic_plain.heic'));
      expect(await images.thumbnail(1, '/p/photo.heic', targetSize: 180), isNull);
    });

    test('a video in the same container never reaches the picture op', () async {
      final pool = _FakePool(avif: _avifReply());
      final images = build(pool, fixture('hevc.mp4'));
      await images.thumbnail(1, '/p/clip.mp4', targetSize: 180);
      expect(pool.ops, isNot(contains('avifThumbnail')));
    });

    test('thumbnailFromBytes (a comic cover, an archive entry) handles a HEIC too', () async {
      final pool = _FakePool(avif: _avifReply());
      final images = build(pool, null);
      final t = await images.thumbnailFromBytes(fixture('heic_plain.heic'), targetSize: 180);
      expect(t, isNotNull);
      expect(t!.bytes.sublist(0, 8), _pngSignature);
      expect(pool.ops, ['imageThumbnailMem', 'avifThumbnail']);
    });

    test('an AVIF and a HEIC each take the engine route, and nothing else does', () async {
      for (final name in ['avif_opaque.avif', 'heic_plain.heic']) {
        final pool = _FakePool(avif: _avifReply());
        final images = build(pool, fixture(name));
        expect(await images.thumbnail(1, '/p/$name', targetSize: 180), isNotNull, reason: name);
        expect(pool.ops.last, 'avifThumbnail', reason: name);
      }
    });
  });
}

/// A file starting with an `ftyp` box: [major] brand, then [compatible] ones. [size] overrides the box size.
Uint8List _ftyp(String major, List<String> compatible, {int? size}) {
  final body = [...major.codeUnits, 0, 0, 0, 0, for (final b in compatible) ...b.codeUnits];
  final boxSize = size ?? body.length + 8;
  return Uint8List.fromList([
    (boxSize >> 24) & 0xFF,
    (boxSize >> 16) & 0xFF,
    (boxSize >> 8) & 0xFF,
    boxSize & 0xFF,
    ...'ftyp'.codeUnits,
    ...body,
    ...List.filled(32, 0),
  ]);
}
