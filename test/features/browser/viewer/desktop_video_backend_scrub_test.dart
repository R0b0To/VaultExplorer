import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_native_thumbnails.dart';
import 'package:vaultexplorer/features/browser/viewer/desktop_video_backend.dart';

NativeImageThumb _thumb(int tag) => NativeImageThumb(
      bytes: Uint8List.fromList([tag]),
      isPng: false,
      sourceWidth: 1920,
      sourceHeight: 1080,
      width: 200,
      height: 112,
      hasAlpha: false,
      isBlank: false,
    );

/// The desktop backend's scrub preview is what makes the seekbar show a frame while it is dragged: the viewer hides
/// the preview altogether when [DesktopVideoBackend.startScrubPreview] answers false, which is what it did for every
/// video before the engine was wired in. No player is started here: the scrub path never touches libmpv.
void main() {
  late List<Duration> asked;
  late List<int> sizes;
  late NativeImageOutcome Function() answer;

  DesktopVideoBackend backend() {
    final b = DesktopVideoBackend(
      volId: 7,
      filePath: '/clips/holiday.mp4',
      scrubFrameSource: (position, {required maxSize, required quality}) async {
        asked.add(position);
        sizes.add(maxSize);
        return answer();
      },
    );
    addTearDown(b.dispose);
    return b;
  }

  setUp(() {
    asked = [];
    sizes = [];
    // Called after the request has been recorded, so this is the number of the call being answered (0 = the probe).
    answer = () => _thumb(asked.length - 1);
  });

  test('offers a preview when the engine can make a picture of the video', () async {
    expect(await backend().startScrubPreview(), isTrue);
  });

  test('offers no preview (so the viewer hides it) when the engine cannot decode the video', () async {
    answer = () => const NativeImageUnsupported();

    expect(await backend().startScrubPreview(), isFalse);
  });

  test('hands out the frame nearest a position at the size asked for', () async {
    final b = backend();
    await b.startScrubPreview();

    final frame = await b.getScrubPreviewFrame(const Duration(seconds: 42), maxSize: 1280, quality: 70);

    expect(frame, Uint8List.fromList([1])); // 0 was the probe
    expect(asked.last, const Duration(seconds: 42));
    expect(sizes.last, 1280);
  });

  test('hands out nothing before a session is opened or after it is ended', () async {
    final b = backend();
    expect(await b.getScrubPreviewFrame(const Duration(seconds: 1)), isNull);

    await b.startScrubPreview();
    await b.endScrubPreview();

    expect(await b.getScrubPreviewFrame(const Duration(seconds: 1)), isNull);
    expect(asked, hasLength(1), reason: 'only the probe reached the engine');
  });

  test('a disposed backend offers no preview and hands out nothing', () async {
    final b = backend();
    await b.startScrubPreview();

    await b.dispose();

    expect(await b.startScrubPreview(), isFalse);
    expect(await b.getScrubPreviewFrame(const Duration(seconds: 1)), isNull);
    await b.endScrubPreview(); // must not throw
  });
}
