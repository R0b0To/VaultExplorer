// Scaling a decoded picture down to thumbnail size, in plain Dart.
//
// Why this exists: the engine's thumbnailer (imaging/thumb.cpp) decodes JPEG / PNG / WebP and scales while it decodes,
// and Flutter's codecs cannot decode AVIF at all, so an AVIF reaches Dart as a full-size 8-bit RGBA frame (the AVIF
// decoder of ve_engine.h, avif_decode.cpp). A 12 MP photo is 48 MB of RGBA: that must neither cross an isolate
// boundary nor be walked on the UI isolate for a 360 px tile. The AVIF thumbnail op therefore decodes AND scales on a
// worker isolate (engine_worker_pool.dart) with this, and only the few hundred kilobytes of the result travel back.
import 'dart:math' as math;
import 'dart:typed_data';

/// A picture of [width] x [height] pixels as 8-bit RGBA with PREMULTIPLIED alpha (the layout dart:ui reads for
/// `PixelFormat.rgba8888`), rows of `width * 4` bytes.
typedef PremultipliedRgba = ({Uint8List rgba, int width, int height});

/// The size a [width] x [height] picture takes when it is fitted inside [target] x [target]: never enlarged, and the
/// longest side is exactly [target] (the same rule as `fitWithin` of the engine's thumbnailer).
(int, int) fitInside(int width, int height, int target) {
  if (target < 1) target = 1;
  final longest = math.max(width, height);
  if (longest <= target) return (width, height);
  final scale = target / longest;
  var w = math.max(1, (width * scale).round());
  var h = math.max(1, (height * scale).round());
  if (width >= height) {
    w = target;
  } else {
    h = target;
  }
  return (w, h);
}

/// Scales [src] (straight, i.e. not premultiplied, 8-bit RGBA, [srcWidth] x [srcHeight]) to fit inside
/// [targetSize] x [targetSize] and answers it premultiplied.
///
/// A box filter: the source is cut into as many whole blocks as the result has pixels and each result pixel is the
/// average of its block, so every source pixel counts exactly once and nothing is skipped (a plain nearest-neighbour
/// pick would alias badly at 10:1). Colours are averaged WITH their alpha as the weight, so a transparent pixel's
/// meaningless colour never bleeds into its neighbours. A picture that already fits is not scaled, only premultiplied.
///
/// [src] must hold at least `srcWidth * srcHeight * 4` bytes; anything else is an [ArgumentError].
PremultipliedRgba downscaleRgbaToPremultiplied(
  Uint8List src,
  int srcWidth,
  int srcHeight,
  int targetSize,
) {
  if (srcWidth <= 0 || srcHeight <= 0 || src.length < srcWidth * srcHeight * 4) {
    throw ArgumentError('a ${srcWidth}x$srcHeight picture needs ${srcWidth * srcHeight * 4} bytes, got ${src.length}');
  }
  final (outW, outH) = fitInside(srcWidth, srcHeight, targetSize);
  final out = Uint8List(outW * outH * 4);

  // Where each result column's block starts in the source; the last entry is srcWidth.
  final xStart = Int32List(outW + 1);
  for (var x = 0; x <= outW; x++) {
    xStart[x] = (x * srcWidth) ~/ outW;
  }

  for (var y = 0; y < outH; y++) {
    final y0 = (y * srcHeight) ~/ outH;
    final y1 = math.max(y0 + 1, ((y + 1) * srcHeight) ~/ outH);
    for (var x = 0; x < outW; x++) {
      final x0 = xStart[x];
      final x1 = math.max(x0 + 1, xStart[x + 1]);
      var r = 0, g = 0, b = 0, a = 0;
      for (var sy = y0; sy < y1; sy++) {
        var i = (sy * srcWidth + x0) * 4;
        for (var sx = x0; sx < x1; sx++, i += 4) {
          final alpha = src[i + 3];
          if (alpha == 0) continue;
          r += src[i] * alpha;
          g += src[i + 1] * alpha;
          b += src[i + 2] * alpha;
          a += alpha;
        }
      }
      final count = (y1 - y0) * (x1 - x0);
      // r, g, b are sums of colour * alpha (0..255 * 0..255); / 255 premultiplies, / count averages. Rounded.
      final colourDivisor = 255 * count;
      final o = (y * outW + x) * 4;
      out[o] = (r + (colourDivisor >> 1)) ~/ colourDivisor;
      out[o + 1] = (g + (colourDivisor >> 1)) ~/ colourDivisor;
      out[o + 2] = (b + (colourDivisor >> 1)) ~/ colourDivisor;
      out[o + 3] = (a + (count >> 1)) ~/ count;
    }
  }
  return (rgba: out, width: outW, height: outH);
}
