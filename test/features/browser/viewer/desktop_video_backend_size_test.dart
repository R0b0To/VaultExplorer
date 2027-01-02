import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart' show VideoParams;
import 'package:vaultexplorer/features/browser/viewer/desktop_video_backend.dart';

/// [DesktopVideoBackend.displaySize] is what the viewer boxes the video with. mpv reports a video's size before the
/// container's rotation is applied, so a phone clip recorded upright (stored 1920x1080, `rotate` = 90) must come out
/// as 1080x1920 -- otherwise the upright picture is stretched into a landscape box and looks squashed.
void main() {
  Size? sizeOf({int? w, int? h, int? dw, int? dh, int? rotate}) =>
      DesktopVideoBackend.displaySize(VideoParams(w: w, h: h, dw: dw, dh: dh, rotate: rotate));

  test('leaves an unrotated landscape video alone', () {
    expect(sizeOf(dw: 1920, dh: 1080, rotate: 0), const Size(1920, 1080));
  });

  test('leaves a natively portrait video (no rotation metadata) alone', () {
    expect(sizeOf(dw: 1080, dh: 1920, rotate: 0), const Size(1080, 1920));
  });

  test('turns a landscape-stored clip with rotate 90 into portrait', () {
    expect(sizeOf(dw: 1920, dh: 1080, rotate: 90), const Size(1080, 1920));
  });

  test('turns a landscape-stored clip with rotate 270 into portrait', () {
    expect(sizeOf(dw: 1920, dh: 1080, rotate: 270), const Size(1080, 1920));
  });

  test('does not swap for a 180 degree rotation', () {
    expect(sizeOf(dw: 1920, dh: 1080, rotate: 180), const Size(1920, 1080));
  });

  test('treats a missing rotation as none', () {
    expect(sizeOf(dw: 1920, dh: 1080), const Size(1920, 1080));
  });

  test('falls back to w / h when the display size is not reported, still honouring rotation', () {
    expect(sizeOf(w: 1280, h: 720), const Size(1280, 720));
    expect(sizeOf(w: 1280, h: 720, rotate: 90), const Size(720, 1280));
  });

  test('prefers the display size (pixel aspect ratio applied) over the coded size', () {
    expect(sizeOf(w: 720, h: 576, dw: 1024, dh: 576, rotate: 90), const Size(576, 1024));
  });

  test('is null until a size is known', () {
    expect(sizeOf(), isNull);
    expect(sizeOf(dw: 0, dh: 0, rotate: 90), isNull);
  });

  test('uses explicit rotationDegrees override when p.rotate is zeroed by video-rotate=no', () {
    expect(
      DesktopVideoBackend.displaySize(
        VideoParams(dw: 1440, dh: 1080, rotate: 0),
        rotationDegrees: 90,
      ),
      const Size(1080, 1440),
    );
    expect(
      DesktopVideoBackend.displaySize(
        VideoParams(dw: 1920, dh: 1080, rotate: 0),
        rotationDegrees: 270,
      ),
      const Size(1080, 1920),
    );
    expect(
      DesktopVideoBackend.displaySize(
        VideoParams(dw: 1920, dh: 1080, rotate: 0),
        rotationDegrees: 180,
      ),
      const Size(1920, 1080),
    );
  });

  test('quarterTurnsForDegrees normalizes container rotations to 0..3', () {
    expect(DesktopVideoBackend.quarterTurnsForDegrees(0), 0);
    expect(DesktopVideoBackend.quarterTurnsForDegrees(90), 1);
    expect(DesktopVideoBackend.quarterTurnsForDegrees(180), 2);
    expect(DesktopVideoBackend.quarterTurnsForDegrees(270), 3);
    expect(DesktopVideoBackend.quarterTurnsForDegrees(-90), 3);
    expect(DesktopVideoBackend.quarterTurnsForDegrees(360), 0);
  });
}
