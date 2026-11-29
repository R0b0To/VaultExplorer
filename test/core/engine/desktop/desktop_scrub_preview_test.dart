import 'dart:async';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_native_thumbnails.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_scrub_preview.dart';

/// A picture whose only byte says which one it is, so a test can tell which request a frame came from.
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

class _Call {
  _Call(this.position, this.maxSize, this.quality);

  final Duration position;
  final int maxSize;
  final int quality;
}

/// A fake engine. Every call is recorded and answered with [answer] (a numbered picture unless told otherwise); a
/// test that needs to hold a call open puts a gate in [gates] under that call's number.
class _Engine {
  final List<_Call> calls = [];
  final Map<int, Completer<void>> gates = {};
  NativeImageOutcome Function(int n)? answer;
  Object? throwing;

  Future<NativeImageOutcome> source(Duration position, {required int maxSize, required int quality}) async {
    final n = calls.length;
    calls.add(_Call(position, maxSize, quality));
    final gate = gates[n];
    if (gate != null) await gate.future;
    final t = throwing;
    if (t != null) throw t;
    return answer?.call(n) ?? _thumb(n);
  }
}

void main() {
  late _Engine engine;
  late List<String> logs;
  late DesktopScrubPreview scrub;

  setUp(() {
    engine = _Engine();
    logs = [];
    scrub = DesktopScrubPreview(source: engine.source, log: logs.add);
  });

  group('start', () {
    test('probes the start of the video with a tiny picture and opens the session', () async {
      expect(scrub.isOpen, isFalse);

      expect(await scrub.start(), isTrue);

      expect(scrub.isOpen, isTrue);
      expect(engine.calls, hasLength(1));
      expect(engine.calls.single.position, Duration.zero);
      expect(engine.calls.single.maxSize, DesktopScrubPreview.probeSize);
      expect(engine.calls.single.quality, DesktopScrubPreview.probeQuality);
    });

    for (final entry in <String, NativeImageOutcome>{
      'unsupported (AV1, an unusual container, an engine without FFmpeg)': const NativeImageUnsupported(),
      'failed (no picture, corrupt)': const NativeImageFailed(),
      'refused (too large, out of memory)': const NativeImageRefused(outOfMemory: false),
    }.entries) {
      test('answers false when the engine says ${entry.key}, so the viewer shows no preview', () async {
        engine.answer = (_) => entry.value;

        expect(await scrub.start(), isFalse);

        expect(scrub.isOpen, isFalse);
        expect(await scrub.frame(const Duration(seconds: 5), maxSize: 200, quality: 55), isNull);
        expect(engine.calls, hasLength(1), reason: 'no frame is asked for in a session that did not open');
      });
    }

    test('answers false, and does not throw, when the engine call blows up', () async {
      engine.throwing = StateError('the pool is gone');

      expect(await scrub.start(), isFalse);

      expect(scrub.isOpen, isFalse);
      expect(logs.single, contains('the pool is gone'));
    });

    test('a failed start closes the session an earlier start had opened', () async {
      expect(await scrub.start(), isTrue);
      engine.answer = (_) => const NativeImageUnsupported();

      expect(await scrub.start(), isFalse);

      expect(scrub.isOpen, isFalse);
    });

    test('ending the session while the probe runs makes start answer false', () async {
      engine.gates[0] = Completer<void>();

      final started = scrub.start();
      scrub.end();
      engine.gates[0]!.complete();

      expect(await started, isFalse);
      expect(scrub.isOpen, isFalse);
    });

    test('a later start wins over one still probing', () async {
      engine.gates[0] = Completer<void>();

      final first = scrub.start(); // call 0, held open
      final second = scrub.start(); // call 1, answers at once
      expect(await second, isTrue);
      engine.gates[0]!.complete();

      expect(await first, isFalse, reason: 'it belongs to a session that was replaced');
      expect(scrub.isOpen, isTrue, reason: 'the late answer of the old start must not close the new session');
    });
  });

  group('frame', () {
    setUp(() async {
      await scrub.start(); // call 0 is the probe
    });

    test('asks for the position, size and quality given, and returns the JPEG', () async {
      final bytes = await scrub.frame(const Duration(minutes: 2, seconds: 3), maxSize: 1280, quality: 70);

      expect(bytes, Uint8List.fromList([1]));
      expect(engine.calls[1].position, const Duration(minutes: 2, seconds: 3));
      expect(engine.calls[1].maxSize, 1280);
      expect(engine.calls[1].quality, 70);
    });

    test('never passes a negative position on (the engine would read it as "pick a frame yourself")', () async {
      await scrub.frame(const Duration(milliseconds: -40), maxSize: 200, quality: 55);

      expect(engine.calls[1].position, Duration.zero);
    });

    test('answers null when no picture could be made, and the session stays usable', () async {
      engine.answer = (_) => const NativeImageFailed();
      expect(await scrub.frame(const Duration(seconds: 9), maxSize: 200, quality: 55), isNull);

      engine.answer = null;
      expect(scrub.isOpen, isTrue);
      expect(await scrub.frame(const Duration(seconds: 10), maxSize: 200, quality: 55), isNotNull);
    });

    test('answers null, and does not throw, when the engine call blows up', () async {
      engine.throwing = StateError('worker died');

      expect(await scrub.frame(const Duration(seconds: 9), maxSize: 200, quality: 55), isNull);

      expect(logs.single, contains('worker died'));
      expect(scrub.isOpen, isTrue, reason: 'one lost picture is not the end of the drag');
    });

    test('a newer request overtakes an older one that is still being made', () async {
      engine.gates[1] = Completer<void>();

      final older = scrub.frame(const Duration(seconds: 10), maxSize: 200, quality: 55); // call 1, held open
      final newer = scrub.frame(const Duration(seconds: 20), maxSize: 200, quality: 55); // call 2, answers at once
      expect(await newer, Uint8List.fromList([2]));
      engine.gates[1]!.complete();

      expect(await older, isNull, reason: 'the thumb has moved on; a stale picture must not replace the newer one');
    });

    test('a picture still being made when the session ends is dropped', () async {
      engine.gates[1] = Completer<void>();

      final pending = scrub.frame(const Duration(seconds: 10), maxSize: 200, quality: 55);
      scrub.end();
      engine.gates[1]!.complete();

      expect(await pending, isNull);
    });

    test('a picture from the session before a restart is dropped', () async {
      engine.gates[1] = Completer<void>();

      final pending = scrub.frame(const Duration(seconds: 10), maxSize: 200, quality: 55); // old session, held open
      expect(await scrub.start(), isTrue); // new session (call 2)
      engine.gates[1]!.complete();

      expect(await pending, isNull);
      expect(await scrub.frame(const Duration(seconds: 11), maxSize: 200, quality: 55), isNotNull);
    });
  });

  group('without a session', () {
    test('frame answers null without asking the engine, before start', () async {
      expect(await scrub.frame(const Duration(seconds: 5), maxSize: 200, quality: 55), isNull);

      expect(engine.calls, isEmpty);
    });

    test('frame answers null without asking the engine, after end', () async {
      await scrub.start();
      scrub.end();

      expect(scrub.isOpen, isFalse);
      expect(await scrub.frame(const Duration(seconds: 5), maxSize: 200, quality: 55), isNull);
      expect(engine.calls, hasLength(1), reason: 'only the probe');
    });

    test('end is safe to call when nothing is open, and twice', () {
      scrub.end();
      scrub.end();

      expect(scrub.isOpen, isFalse);
    });

    test('a session can be opened again after it ended', () async {
      await scrub.start();
      scrub.end();

      expect(await scrub.start(), isTrue);
      expect(await scrub.frame(const Duration(seconds: 5), maxSize: 200, quality: 55), isNotNull);
    });
  });
}
