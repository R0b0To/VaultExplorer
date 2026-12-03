// AVIF decoding through the real engine library: the dart:ffi bindings (ve_native.dart), the worker op of the media pool
// and DesktopNativeThumbnails. The fixtures are the lossless ones of imaging/test/fixtures (made by libavif's encoder
// from the pixel formula in avifExpected below), so the decoded RGBA must equal it exactly.
//
// Skipped when the desktop engine library has not been built (scripts/build_desktop_engine.sh; the test finds it the
// way the app does, or through VE_ENGINE_LIBRARY) or was built without AVIF (-DVE_WITH_AVIF=OFF).
import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_native_thumbnails.dart';
import 'package:vaultexplorer/core/engine/desktop/ve_native.dart';

const _fixtures = 'android/app/src/main/cpp/imaging/test/fixtures';

Uint8List fixture(String name) => File('$_fixtures/$name').readAsBytesSync();

/// The pixel formula of imaging/test/fixtures/make_avif_fixtures.sh (opaque frames of the animation).
Uint8List avifExpected(int w, int h, int f, {bool alpha = false}) {
  final out = Uint8List(w * h * 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = (y * w + x) * 4;
      out[i] = (x * 10 + f * 50) % 256;
      out[i + 1] = (y * 15 + f * 20) % 256;
      out[i + 2] = ((x + y) * 7 + f * 90) % 256;
      out[i + 3] = alpha ? 255 - x * 5 - y * 2 : 255;
    }
  }
  return out;
}

void main() {
  final libraryPath = VeNative.resolveExistingLibraryPath();
  final VeNative? native = libraryPath == null ? null : VeNative.open(libraryPath);
  final hasAvif = native != null && native.avifAvailable;
  final skip = libraryPath == null
      ? 'the desktop engine library is not built (scripts/build_desktop_engine.sh)'
      : (hasAvif ? null : 'this engine library was built without AVIF');

  group('VeNative AVIF calls', skip: skip, () {
    test('open, frames in any order, close', () {
      final (rc, handle, info) = native!.avifOpen(fixture('avif_anim.avif'));
      expect(rc, veOk);
      expect(handle, greaterThan(0));
      expect(info, [16, 16, 3, 300]);
      for (final f in [0, 1, 2, 1, 0, 2]) {
        final (frc, bytes, ms) = native.avifFrame(handle, f);
        expect(frc, veOk);
        expect(ms, 100);
        expect(bytes, avifExpected(16, 16, f), reason: 'frame $f');
      }
      expect(native.avifFrame(handle, 3).$1, veErrInvalidArg);
      expect(native.avifFrame(handle, -1).$1, veErrInvalidArg);
      expect(native.avifClose(handle), veOk);
      expect(native.avifFrame(handle, 0).$1, veErrInvalidArg, reason: 'closed');
      expect(native.avifClose(handle), veOk, reason: 'closing twice is harmless');
    });

    test('a still picture with real alpha is exact', () {
      final result = native!.avifDecode(fixture('avif_still_alpha.avif'));
      expect(result.rc, veOk);
      expect([result.width, result.height, result.frameCount], [24, 16, 1]);
      expect(result.frames.single.rgba, avifExpected(24, 16, 0, alpha: true));
    });

    test('avifDecode: every frame, or just one', () {
      final all = native!.avifDecode(fixture('avif_anim.avif'));
      expect(all.rc, veOk);
      expect(all.frameCount, 3);
      expect(all.totalDurationMs, 300);
      for (var f = 0; f < 3; f++) {
        expect(all.frames[f].rgba, avifExpected(16, 16, f));
        expect(all.frames[f].durationMs, 100);
      }
      final one = native.avifDecode(fixture('avif_anim.avif'), frameIndex: 2);
      expect(one.rc, veOk);
      expect(one.frames, hasLength(1));
      expect(one.frames.single.rgba, avifExpected(16, 16, 2));
      expect(native.avifDecode(fixture('avif_anim.avif'), frameIndex: 3).rc, veErrInvalidArg);
    });

    test('an animation whose frames together are over the budget is refused before decoding', () {
      // 3 frames of 16 x 16 x 4 = 3072 bytes.
      expect(native!.avifDecode(fixture('avif_anim.avif'), maxTotalBytes: 3071).rc, veErrTooLarge);
      expect(native.avifDecode(fixture('avif_anim.avif'), maxTotalBytes: 3072).rc, veOk);
      expect(native.avifDecode(fixture('avif_anim.avif'), frameIndex: 0, maxTotalBytes: 10).rc, veOk,
          reason: 'one frame is not the whole animation');
    });

    test('lossy and 10-bit files decode to the right size', () {
      for (final name in ['avif_lossy.avif', 'avif_10bit.avif']) {
        final r = native!.avifDecode(fixture(name));
        expect(r.rc, veOk, reason: name);
        expect([r.width, r.height], [24, 16], reason: name);
        expect(r.frames.single.rgba.length, 24 * 16 * 4, reason: name);
      }
    });

    test('what is not an AVIF is refused, never a crash', () {
      expect(native!.avifOpen(Uint8List.fromList(List<int>.generate(3000, (i) => (i * 29 + 3) & 0xFF))).$1, veErrFailed);
      expect(native.avifOpen(Uint8List(0)).$1, veErrInvalidArg);
      final full = fixture('avif_anim.avif');
      expect(native.avifOpen(Uint8List.sublistView(full, 0, full.length ~/ 2)).$1, veErrFailed);
      expect(native.avifDecode(Uint8List.fromList('not a picture'.codeUnits)).rc, veErrFailed);
    });

    test('no more than 16 handles at once', () {
      final bytes = fixture('avif_anim.avif');
      final handles = <int>[];
      for (var i = 0; i < 16; i++) {
        final (rc, h, _) = native!.avifOpen(bytes);
        expect(rc, veOk);
        handles.add(h);
      }
      expect(native!.avifOpen(bytes).$1, veErrBusy);
      handles.forEach(native.avifClose);
      final (rc, h, _) = native.avifOpen(bytes);
      expect(rc, veOk);
      native.avifClose(h);
    });
  });

  group('the media pool (DesktopNativeThumbnails)', skip: skip, () {
    late DesktopNativeThumbnails thumbs;
    setUp(() => thumbs = DesktopNativeThumbnails.withOwnPool(libraryPath: libraryPath));
    tearDown(() => thumbs.dispose());

    test('avifInfo answers [width, height, frames, duration]', () async {
      expect(await thumbs.avifInfo(fixture('avif_anim.avif')), [16, 16, 3, 300]);
      expect(await thumbs.avifInfo(fixture('avif_still_alpha.avif')), hasLength(4));
    });

    test('avifDecode answers every frame, or one, exactly', () async {
      final all = await thumbs.avifDecode(fixture('avif_anim.avif'));
      expect(all, isNotNull);
      expect([all!.width, all.height, all.frameCount, all.totalDurationMs], [16, 16, 3, 300]);
      expect(all.frames.map((f) => f.rgba), [for (var f = 0; f < 3; f++) avifExpected(16, 16, f)]);
      final one = await thumbs.avifDecode(fixture('avif_anim.avif'), frameIndex: 1);
      expect(one!.frames.single.rgba, avifExpected(16, 16, 1));
    });

    test('avifThumbnail decodes and scales on the worker; the answer is premultiplied RGBA', () async {
      // A picture that already fits is only premultiplied: exact.
      final whole = await thumbs.avifThumbnail(fixture('avif_still_alpha.avif'), targetSize: 180);
      expect(whole, isNotNull);
      expect([whole!.sourceWidth, whole.sourceHeight, whole.width, whole.height], [24, 16, 24, 16]);
      final straight = avifExpected(24, 16, 0, alpha: true);
      final expected = Uint8List(straight.length);
      for (var i = 0; i < straight.length; i += 4) {
        final a = straight[i + 3];
        for (var c = 0; c < 3; c++) {
          expected[i + c] = (straight[i + c] * a + 127) ~/ 255;
        }
        expected[i + 3] = a;
      }
      expect(whole.rgba, expected);

      // A smaller target scales it (longest side exactly the target); the source size is still the picture's own.
      final small = await thumbs.avifThumbnail(fixture('avif_still_alpha.avif'), targetSize: 8);
      expect([small!.sourceWidth, small.sourceHeight, small.width, small.height], [24, 16, 8, 5]);
      expect(small.rgba, hasLength(8 * 5 * 4));

      // An animation gives its first frame.
      final anim = await thumbs.avifThumbnail(fixture('avif_anim.avif'), targetSize: 180);
      expect([anim!.width, anim.height], [16, 16]);
      expect(anim.rgba, avifExpected(16, 16, 0));
    });

    test('avifThumbnail of anything that is not an AVIF is null', () async {
      expect(await thumbs.avifThumbnail(Uint8List.fromList('not a picture'.codeUnits), targetSize: 180), isNull);
    });

    test('anything that cannot be decoded is null', () async {
      expect(await thumbs.avifInfo(Uint8List.fromList('not a picture'.codeUnits)), isNull);
      expect(await thumbs.avifDecode(Uint8List.fromList('not a picture'.codeUnits)), isNull);
      expect(await thumbs.avifDecode(fixture('avif_anim.avif'), frameIndex: 9), isNull);
    });

    test('many decodes at once all come back exact', () async {
      final bytes = fixture('avif_anim.avif');
      final results = await Future.wait([for (var i = 0; i < 24; i++) thumbs.avifDecode(bytes, frameIndex: i % 3)]);
      for (var i = 0; i < results.length; i++) {
        expect(results[i]!.frames.single.rgba, avifExpected(16, 16, i % 3), reason: 'request $i');
      }
    });
  });
}
