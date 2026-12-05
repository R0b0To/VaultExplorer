import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/browser/viewer/viewer_keep_awake.dart';

/// The idle time most tests run with.
const _idle = Duration(minutes: 5);

bool _should({
  ViewerKeepAwakeContent content = ViewerKeepAwakeContent.other,
  bool isPlaying = false,
  bool slideshowRunning = false,
  bool whilePlayingEnabled = true,
  bool imagesEnabled = true,
  bool imageIdleReached = false,
}) => shouldKeepViewerScreenOn(
  content: content,
  isPlaying: isPlaying,
  slideshowRunning: slideshowRunning,
  whilePlayingEnabled: whilePlayingEnabled,
  imagesEnabled: imagesEnabled,
  imageIdleReached: imageIdleReached,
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
    Duration? imageIdle = _idle,
  }) => keepAwake.update(
    content: content,
    isPlaying: isPlaying,
    slideshowRunning: slideshowRunning,
    whilePlayingEnabled: whilePlayingEnabled,
    imagesEnabled: imagesEnabled,
    imageIdle: imageIdle,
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
          imageIdleReached: true,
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
        _should(content: ViewerKeepAwakeContent.image, imageIdleReached: true),
        isFalse,
      );
    });

    test('a running slideshow holds the screen even when idle', () {
      expect(
        _should(
          content: ViewerKeepAwakeContent.image,
          slideshowRunning: true,
          imageIdleReached: true,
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

  group('viewerImageIdleFromMinutes', () {
    test('turns minutes into a duration', () {
      expect(viewerImageIdleFromMinutes(1), const Duration(minutes: 1));
      expect(viewerImageIdleFromMinutes(5), const Duration(minutes: 5));
      expect(viewerImageIdleFromMinutes(60), const Duration(hours: 1));
    });

    test('zero means never', () {
      expect(viewerImageIdleFromMinutes(0), isNull);
    });

    test('a negative value is treated as never rather than as a negative time',
        () {
      expect(viewerImageIdleFromMinutes(-1), isNull);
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
        async.elapse(_idle * 3);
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

        async.elapse(_idle - const Duration(seconds: 1));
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

        async.elapse(_idle);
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
        async.elapse(_idle);
        expect(h.calls, [true, false]);

        h.show(content: ViewerKeepAwakeContent.playback, isPlaying: true);
        expect(h.calls, [true, false, true]);

        // Back on an image: the person moved on, so it is held again and
        // counts its own idle time from here.
        h.show(content: ViewerKeepAwakeContent.image);
        expect(h.keepAwake.isHeld, isTrue);
        async.elapse(_idle);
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

  group('ViewerKeepAwake: idle time setting', () {
    test('a shorter time lets go sooner', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(
          content: ViewerKeepAwakeContent.image,
          imageIdle: const Duration(minutes: 1),
        );
        async.elapse(const Duration(seconds: 59));
        expect(h.calls, [true]);
        async.elapse(const Duration(seconds: 1));
        expect(h.calls, [true, false]);
      });
    });

    test('a longer time holds on for longer', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(
          content: ViewerKeepAwakeContent.image,
          imageIdle: const Duration(hours: 1),
        );
        async.elapse(const Duration(minutes: 59));
        expect(h.calls, [true]);
        async.elapse(const Duration(minutes: 1));
        expect(h.calls, [true, false]);
      });
    });

    test('never keeps the screen on for as long as the image is open', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image, imageIdle: null);
        expect(h.calls, [true]);
        expect(async.pendingTimers, isEmpty, reason: 'no countdown to run');

        async.elapse(const Duration(days: 1));
        expect(h.calls, [true]);
        expect(h.keepAwake.isHeld, isTrue);
      });
    });

    test('never still needs the image setting', () {
      final h = _Harness();
      h.show(
        content: ViewerKeepAwakeContent.image,
        imageIdle: null,
        imagesEnabled: false,
      );
      expect(h.calls, isEmpty);
    });

    test('never ends when the image is left', () {
      final h = _Harness();
      h.show(content: ViewerKeepAwakeContent.image, imageIdle: null);
      h.show(content: ViewerKeepAwakeContent.playback, isPlaying: false);
      expect(h.calls, [true, false]);
    });

    test('changing the time mid-countdown starts the count over', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image);
        async.elapse(const Duration(minutes: 4));

        h.show(
          content: ViewerKeepAwakeContent.image,
          imageIdle: const Duration(minutes: 10),
        );
        async.elapse(const Duration(minutes: 9));
        expect(h.calls, [true], reason: '9 of the new 10 minutes');

        async.elapse(const Duration(minutes: 1));
        expect(h.calls, [true, false]);
      });
    });

    test('switching to never while counting down cancels the countdown', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image);
        async.elapse(const Duration(minutes: 4));

        h.show(content: ViewerKeepAwakeContent.image, imageIdle: null);
        expect(async.pendingTimers, isEmpty);

        async.elapse(const Duration(hours: 1));
        expect(h.calls, [true]);
      });
    });

    test('switching from never to a time starts the countdown', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image, imageIdle: null);
        async.elapse(const Duration(hours: 1));

        h.show(content: ViewerKeepAwakeContent.image);
        expect(h.calls, [true]);

        async.elapse(_idle);
        expect(h.calls, [true, false]);
      });
    });

    test('changing the time after the screen was let go takes it back', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image);
        async.elapse(_idle);
        expect(h.calls, [true, false]);

        // The person is in settings, so this is not an idle viewer.
        h.show(
          content: ViewerKeepAwakeContent.image,
          imageIdle: const Duration(minutes: 10),
        );
        expect(h.calls, [true, false, true]);

        async.elapse(const Duration(minutes: 10));
        expect(h.calls, [true, false, true, false]);
      });
    });

    test('repeating the same time does not disturb the countdown', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image);
        async.elapse(const Duration(minutes: 4));

        for (var i = 0; i < 10; i++) {
          h.show(content: ViewerKeepAwakeContent.image);
        }
        async.elapse(const Duration(minutes: 1));
        expect(h.calls, [true, false], reason: '5 minutes since the start');
      });
    });
  });

  group('ViewerKeepAwake: editors taking over the flag', () {
    test('nothing is applied while suspended, even when the idle time runs out',
        () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image);
        h.keepAwake.suspend();

        async.elapse(_idle * 2);
        expect(h.calls, [true]);
        expect(h.keepAwake.isHeld, isTrue);
      });
    });

    test('resume sets the flag again, because the editor cleared it', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image);
        h.keepAwake.suspend();
        async.elapse(_idle * 2);

        h.keepAwake.resume();
        expect(h.calls, [true, true]);
        expect(h.keepAwake.isHeld, isTrue);

        // Coming back counts as a touch: a fresh idle countdown starts.
        async.elapse(_idle - const Duration(seconds: 1));
        expect(h.keepAwake.isHeld, isTrue);
        async.elapse(const Duration(seconds: 1));
        expect(h.keepAwake.isHeld, isFalse);
      });
    });

    test('resume with never sets the flag again and runs no countdown', () {
      fakeAsync((async) {
        final h = _Harness();
        h.show(content: ViewerKeepAwakeContent.image, imageIdle: null);
        h.keepAwake.suspend();
        h.keepAwake.resume();
        expect(h.calls, [true, true]);
        expect(async.pendingTimers, isEmpty);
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

    test('dispose lets go of an image held with no time limit', () {
      final h = _Harness();
      h.show(content: ViewerKeepAwakeContent.image, imageIdle: null);
      h.keepAwake.dispose();
      expect(h.calls, [true, false]);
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

        async.elapse(_idle * 2);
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
}
