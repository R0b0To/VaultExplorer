import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/browser/viewer/viewer_keep_awake.dart';

bool _should({
  ViewerKeepAwakeContent content = ViewerKeepAwakeContent.other,
  bool isPlaying = false,
  bool slideshowRunning = false,
  bool whilePlayingEnabled = true,
  bool imagesEnabled = true,
  bool imageIdle = false,
}) => shouldKeepViewerScreenOn(
  content: content,
  isPlaying: isPlaying,
  slideshowRunning: slideshowRunning,
  whilePlayingEnabled: whilePlayingEnabled,
  imagesEnabled: imagesEnabled,
  imageIdle: imageIdle,
);

/// A [ViewerKeepAwake] whose window flag is a list of every value it was set
/// to, so a test can read exactly what reached the window.
class _Harness {
  _Harness() {
    keepAwake = ViewerKeepAwake(
      apply: (enabled) async {
        calls.add(enabled);
        return true;
      },
    );
  }

  final calls = <bool>[];
  late final ViewerKeepAwake keepAwake;

  void show({
    ViewerKeepAwakeContent content = ViewerKeepAwakeContent.other,
    bool isPlaying = false,
    bool slideshowRunning = false,
    bool whilePlayingEnabled = true,
    bool imagesEnabled = true,
  }) => keepAwake.update(
    content: content,
    isPlaying: isPlaying,
    slideshowRunning: slideshowRunning,
    whilePlayingEnabled: whilePlayingEnabled,
    imagesEnabled: imagesEnabled,
  );
}

void main() {
  group('shouldKeepViewerScreenOn', () {
    test('playback holds the screen only while it plays', () {
      const playback = ViewerKeepAwakeContent.playback;
      expect(_should(content: playback, isPlaying: true), isTrue);
      expect(_should(content: playback, isPlaying: false), isFalse);
    });

    test('playback needs its own setting, whatever the image one says', () {
      const playback = ViewerKeepAwakeContent.playback;
      expect(
        _should(
          content: playback,
          isPlaying: true,
          whilePlayingEnabled: false,
          imagesEnabled: true,
        ),
        isFalse,
      );
    });

    test('playback ignores the image idle timeout', () {
      expect(
        _should(
          content: ViewerKeepAwakeContent.playback,
          isPlaying: true,
          imageIdle: true,
        ),
        isTrue,
      );
    });

    test('an image holds the screen only when the image setting is on', () {
      const image = ViewerKeepAwakeContent.image;
      expect(_should(content: image, imagesEnabled: true), isTrue);
      expect(_should(content: image, imagesEnabled: false), isFalse);
    });

    test('an image needs its own setting, whatever the playback one says', () {
      expect(
        _should(
          content: ViewerKeepAwakeContent.image,
          imagesEnabled: false,
          whilePlayingEnabled: true,
        ),
        isFalse,
      );
    });

    test('an image lets go once it has been idle', () {
      expect(
        _should(content: ViewerKeepAwakeContent.image, imageIdle: true),
        isFalse,
      );
    });

    test('a running slideshow holds the screen even when idle', () {
      expect(
        _should(
          content: ViewerKeepAwakeContent.image,
          slideshowRunning: true,
          imageIdle: true,
        ),
        isTrue,
      );
    });

    test('a running slideshow still needs the image setting', () {
      expect(
        _should(
          content: ViewerKeepAwakeContent.image,
          slideshowRunning: true,
          imagesEnabled: false,
        ),
        isFalse,
      );
    });

    test('anything else never holds the screen', () {
      expect(
        _should(
          content: ViewerKeepAwakeContent.other,
          isPlaying: true,
          slideshowRunning: true,
        ),
        isFalse,
      );
    });
  });

  group('ViewerKeepAwake: playback', () {
    test('holds while playing and lets go on pause', () {
      final h = _Harness();
      h.show(content: ViewerKeepAwakeContent.playback, isPlaying: true);
      expect(h.calls, [true]);
      expect(h.keepAwake.isHeld, isTrue);

      h.show(content: ViewerKeepAwakeContent.playback, isPlaying: false);
      expect(h.calls, [true, false]);
      expect(h.keepAwake.isHeld, isFalse);
    });

    test('only touches the window when the answer changes', () {
      final h = _Harness();
      for (var i = 0; i < 50; i++) {
        h.show(content: ViewerKeepAwakeContent.playback, isPlaying: true);
      }
      expect(h.calls, [true]);
      for (var i = 0; i < 50; i++) {
        h.show(content: ViewerKeepAwakeContent.playback, isPlaying: false);
      }
      expect(h.calls, [true, false]);
    });

    test('never holds when the playback setting is off', () {
      final h = _Harness();
      h.show(
        content: ViewerKeepAwakeContent.playback,
        isPlaying: true,
        whilePlayingEnabled: false,
      );
      expect(h.calls, isEmpty);
      expect(h.keepAwake.isHeld, isFalse);
    });

    test('turning the setting off mid-playback lets go at once', () {
      final h = _Harness();
      h.show(content: ViewerKeepAwakeContent.playback, isPlaying: true);
      h.show(
        content: ViewerKeepAwakeContent.playback,
        isPlaying: true,
        whilePlayingEnabled: false,
      );
      expect(h.calls, [true, false]);
    });

    test('a touch does nothing while a video plays', () {
      final h = _Harness();
      h.show(content: ViewerKeepAwakeContent.playback, isPlaying: true);
      h.keepAwake.noteActivity();
      expect(h.calls, [true]);
    });

    test('playback is not cut off by the image idle timeout', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.playback, isPlaying: true);
        async.elapse(kViewerImageKeepAwakeIdle * 3);
        expect(h.calls, [true]);
        expect(h.keepAwake.isHeld, isTrue);
      });
    });
  });

  group('ViewerKeepAwake: images', () {
    test('hold the screen only when the image setting is on', () {
      final off = _Harness();
      off.show(content: ViewerKeepAwakeContent.image, imagesEnabled: false);
      expect(off.calls, isEmpty);

      final on = _Harness();
      on.show(content: ViewerKeepAwakeContent.image, imagesEnabled: true);
      expect(on.calls, [true]);
    });

    test('let go after the idle time and take the screen back on a touch', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image);
        expect(h.calls, [true]);

        async.elapse(kViewerImageKeepAwakeIdle - const Duration(seconds: 1));
        expect(h.calls, [true], reason: 'still inside the idle window');

        async.elapse(const Duration(seconds: 1));
        expect(h.calls, [true, false]);
        expect(h.keepAwake.isHeld, isFalse);

        h.keepAwake.noteActivity();
        expect(h.calls, [true, false, true]);
        expect(h.keepAwake.isHeld, isTrue);
      });
    });

    test('a touch restarts the idle countdown', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image);

        async.elapse(const Duration(minutes: 4));
        h.keepAwake.noteActivity();

        async.elapse(const Duration(minutes: 4));
        expect(h.calls, [true], reason: '8 minutes in, 4 since the touch');

        async.elapse(const Duration(minutes: 1));
        expect(h.calls, [true, false], reason: '5 minutes since the touch');
      });
    });

    test('keep the screen on for as long as someone keeps touching', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image);
        for (var i = 0; i < 20; i++) {
          async.elapse(const Duration(minutes: 3));
          h.keepAwake.noteActivity();
        }
        expect(h.calls, [true]);
      });
    });

    test('a running slideshow is never timed out', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image, slideshowRunning: true);
        async.elapse(const Duration(hours: 2));
        expect(h.calls, [true]);
        expect(h.keepAwake.isHeld, isTrue);
      });
    });

    test('a slideshow that stops starts the idle countdown', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image, slideshowRunning: true);
        async.elapse(const Duration(hours: 1));

        h.show(content: ViewerKeepAwakeContent.image, slideshowRunning: false);
        expect(h.calls, [true]);

        async.elapse(kViewerImageKeepAwakeIdle);
        expect(h.calls, [true, false]);
      });
    });

    test('turning the image setting off while one is open lets go at once', () {
      final h = _Harness();
      h.show(content: ViewerKeepAwakeContent.image);
      h.show(content: ViewerKeepAwakeContent.image, imagesEnabled: false);
      expect(h.calls, [true, false]);
    });

    test('an idle timeout does not carry over to the next kind of content', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image);
        async.elapse(kViewerImageKeepAwakeIdle);
        expect(h.calls, [true, false]);

        h.show(content: ViewerKeepAwakeContent.playback, isPlaying: true);
        expect(h.calls, [true, false, true]);

        // Back on an image: the person moved on, so it is held again and
        // counts its own idle time from here.
        h.show(content: ViewerKeepAwakeContent.image);
        expect(h.keepAwake.isHeld, isTrue);
        async.elapse(kViewerImageKeepAwakeIdle);
        expect(h.keepAwake.isHeld, isFalse);
      });
    });

    test('content that is neither image nor playback never holds it', () {
      final h = _Harness();
      h.show(content: ViewerKeepAwakeContent.other);
      h.keepAwake.noteActivity();
      expect(h.calls, isEmpty);
    });
  });

  group('ViewerKeepAwake: editors taking over the flag', () {
    test('nothing is applied while suspended, even when the idle time runs out',
        () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image);
        h.keepAwake.suspend();

        async.elapse(kViewerImageKeepAwakeIdle * 2);
        expect(h.calls, [true]);
        expect(h.keepAwake.isHeld, isTrue);
      });
    });

    test('resume sets the flag again, because the editor cleared it', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image);
        h.keepAwake.suspend();
        async.elapse(kViewerImageKeepAwakeIdle * 2);

        h.keepAwake.resume();
        expect(h.calls, [true, true]);
        expect(h.keepAwake.isHeld, isTrue);

        // Coming back counts as a touch: a fresh idle countdown starts.
        async.elapse(kViewerImageKeepAwakeIdle - const Duration(seconds: 1));
        expect(h.keepAwake.isHeld, isTrue);
        async.elapse(const Duration(seconds: 1));
        expect(h.keepAwake.isHeld, isFalse);
      });
    });

    test('a change made while suspended is applied on resume', () {
      final h = _Harness();
      h.show(content: ViewerKeepAwakeContent.image);
      h.keepAwake.suspend();
      h.show(content: ViewerKeepAwakeContent.image, imagesEnabled: false);
      expect(h.calls, [true]);

      h.keepAwake.resume();
      expect(h.calls, [true, false]);
      expect(h.keepAwake.isHeld, isFalse);
    });

    test('touches are ignored while suspended', () {
      final h = _Harness();
      h.show(content: ViewerKeepAwakeContent.image);
      h.keepAwake.suspend();
      h.keepAwake.noteActivity();
      expect(h.calls, [true]);
    });

    test('resume without a suspend does nothing', () {
      final h = _Harness();
      h.show(content: ViewerKeepAwakeContent.image);
      h.keepAwake.resume();
      expect(h.calls, [true]);
    });
  });

  group('ViewerKeepAwake: closing', () {
    test('dispose lets the screen go if it was held', () {
      final h = _Harness();
      h.show(content: ViewerKeepAwakeContent.playback, isPlaying: true);
      h.keepAwake.dispose();
      expect(h.calls, [true, false]);
      expect(h.keepAwake.isHeld, isFalse);
    });

    test('dispose leaves the window alone if nothing was held', () {
      final h = _Harness();
      h.show(content: ViewerKeepAwakeContent.playback, isPlaying: false);
      h.keepAwake.dispose();
      expect(h.calls, isEmpty);
    });

    test('dispose cancels the idle countdown', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image);
        h.keepAwake.dispose();
        expect(h.calls, [true, false]);

        async.elapse(kViewerImageKeepAwakeIdle * 2);
        expect(h.calls, [true, false], reason: 'no second release');
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('nothing is applied after dispose', () {
      final h = _Harness();
      h.keepAwake.dispose();
      h.show(content: ViewerKeepAwakeContent.playback, isPlaying: true);
      h.keepAwake.noteActivity();
      h.keepAwake.resume();
      expect(h.calls, isEmpty);
      expect(h.keepAwake.isHeld, isFalse);
    });

    test('dispose can be called twice', () {
      final h = _Harness();
      h.show(content: ViewerKeepAwakeContent.playback, isPlaying: true);
      h.keepAwake.dispose();
      h.keepAwake.dispose();
      expect(h.calls, [true, false]);
    });
  });

  test('the idle time is a few minutes, not seconds or hours', () {
    expect(
      kViewerImageKeepAwakeIdle,
      greaterThanOrEqualTo(const Duration(minutes: 1)),
    );
    expect(
      kViewerImageKeepAwakeIdle,
      lessThanOrEqualTo(const Duration(minutes: 15)),
    );
  });
}
