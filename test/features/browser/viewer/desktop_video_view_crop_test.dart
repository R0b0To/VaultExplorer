import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/browser/viewer/desktop_video_view.dart';

/// media_kit's Windows software renderer clamps a texture's width to 1920 and its height to 1080 independently, so a
/// portrait video taller than 1080 gets a 16:9 texture with the picture letterboxed inside it. The view must show
/// only the picture's part of the texture, or the picture is squashed when the texture is stretched into the video's
/// own (portrait) box.
void main() {
  Size fraction(Size? texture, Size video) =>
      DesktopVideoView.textureContentFraction(texture: texture, video: video);

  Matcher sizeCloseTo(double w, double h) => predicate<Size>(
    (s) => (s.width - w).abs() < 1e-3 && (s.height - h).abs() < 1e-3,
    'is about $w x $h',
  );

  test('shows the whole texture when it has the video\'s shape', () {
    expect(fraction(const Size(1920, 1080), const Size(1920, 1080)), const Size(1, 1));
    expect(fraction(const Size(2160, 4096), const Size(2160, 4096)), const Size(1, 1));
  });

  test('a 4K video clamped to 1920x1080 is still the same shape', () {
    expect(fraction(const Size(1920, 1080), const Size(3840, 2160)), const Size(1, 1));
  });

  test('2160x4096 portrait video in a 1920x1080 texture: only the middle ~30% of the width is the picture', () {
    // 1080 * (2160 / 4096) = 569.5 px of the 1920 px width.
    expect(fraction(const Size(1920, 1080), const Size(2160, 4096)), sizeCloseTo(569.53 / 1920, 1));
  });

  test('1080x1920 portrait video gets a 1080x1080 texture: the picture is the middle 56% of the width', () {
    expect(fraction(const Size(1080, 1080), const Size(1080, 1920)), sizeCloseTo(0.5625, 1));
  });

  test('a video wider than its texture is cut at the top and bottom instead', () {
    // 21:9 video in a 16:9 texture.
    expect(fraction(const Size(1920, 1080), const Size(2560, 1080)), sizeCloseTo(1, (16 / 9) / (2560 / 1080)));
  });

  test('ignores a texture that is only off by pixel rounding', () {
    expect(fraction(const Size(570, 1080), const Size(2160, 4096)), const Size(1, 1));
  });

  test('shows the whole texture while either size is not known', () {
    expect(fraction(null, const Size(2160, 4096)), const Size(1, 1));
    expect(fraction(Size.zero, const Size(2160, 4096)), const Size(1, 1));
    expect(fraction(const Size(1, 1), Size.zero), const Size(1, 1));
    expect(fraction(const Size(1920, 1080), Size.zero), const Size(1, 1));
  });
}
