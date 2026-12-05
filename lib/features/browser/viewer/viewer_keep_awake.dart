import 'dart:async';

/// Turns the saved "stop after this long without a touch" setting (minutes)
/// into a [Duration]. 0 or less means never: null, so the countdown never runs.
Duration? viewerImageIdleFromMinutes(int minutes) =>
    minutes <= 0 ? null : Duration(minutes: minutes);

/// What the viewer is showing, as far as keeping the screen on is concerned.
enum ViewerKeepAwakeContent {
  /// A video or an audio file: it holds the screen while it plays.
  playback,

  /// A still image, whether alone, in the carousel or in a slideshow.
  image,

  /// Anything else the viewer can end up on. It never holds the screen.
  other,
}

/// Whether the viewer should hold the screen on in the given state. Pure, so
/// the rules can be tested without a widget.
///
/// - Playback holds the screen only while it actually plays, and only when
///   [whilePlayingEnabled] is on. Pausing, ending or leaving releases it.
/// - An image holds the screen only when [imagesEnabled] is on, and then for as
///   long as a slideshow is [slideshowRunning] (it advances with nobody
///   touching, like a video that plays), otherwise until [imageIdleReached]
///   says nobody has touched the viewer for the idle time that was set.
bool shouldKeepViewerScreenOn({
  required ViewerKeepAwakeContent content,
  required bool isPlaying,
  required bool slideshowRunning,
  required bool whilePlayingEnabled,
  required bool imagesEnabled,
  required bool imageIdleReached,
}) => switch (content) {
  ViewerKeepAwakeContent.playback => whilePlayingEnabled && isPlaying,
  ViewerKeepAwakeContent.image =>
    imagesEnabled && (slideshowRunning || !imageIdleReached),
  ViewerKeepAwakeContent.other => false,
};

/// Owns the media viewer's "keep the screen on" state: turns what the viewer
/// reports ([update], [noteActivity]) into calls to [apply] (the window's
/// keep-screen-on flag), and only when the answer changes.
///
/// The flag is one shared switch on the window, which the editors opened from
/// the viewer also set and clear. They take it over for as long as they are
/// open: [suspend] before opening one, [resume] when it closes, and the viewer
/// puts the flag back the way it needs it.
class ViewerKeepAwake {
  ViewerKeepAwake({required Future<bool> Function(bool enabled) apply})
    : _apply = apply;

  final Future<bool> Function(bool enabled) _apply;

  ViewerKeepAwakeContent _content = ViewerKeepAwakeContent.other;
  bool _isPlaying = false;
  bool _slideshowRunning = false;
  bool _whilePlayingEnabled = false;
  bool _imagesEnabled = false;

  /// How long an image keeps the screen on without a touch; null is never.
  Duration? _imageIdle;

  bool _held = false;
  bool _imageIdleReached = false;
  bool _suspended = false;
  bool _disposed = false;
  Timer? _idleTimer;

  /// Whether the flag is currently on, as far as this object knows.
  bool get isHeld => _held;

  /// Reports what the viewer is showing and what the settings say, and applies
  /// the result. Cheap enough to call on every player tick.
  ///
  /// [imageIdle] is how long an image keeps the screen on without a touch
  /// (null: never, it stays on for as long as the image is open). After that
  /// the device's own screen timeout takes over again, and with it a lock that
  /// waits for the screen to turn off; the next touch starts the count over.
  void update({
    required ViewerKeepAwakeContent content,
    required bool isPlaying,
    required bool slideshowRunning,
    required bool whilePlayingEnabled,
    required bool imagesEnabled,
    required Duration? imageIdle,
  }) {
    if (_disposed) return;
    // Moving between kinds of content (an image to a video, say) is the person
    // doing something, so an idle image timeout does not carry over. Neither
    // does one that was reached under a different idle time: changing the
    // setting starts the count over.
    if (content != _content || imageIdle != _imageIdle) {
      _imageIdleReached = false;
      if (imageIdle != _imageIdle) {
        _idleTimer?.cancel();
        _idleTimer = null;
      }
    }
    _imageIdle = imageIdle;
    _content = content;
    _isPlaying = isPlaying;
    _slideshowRunning = slideshowRunning;
    _whilePlayingEnabled = whilePlayingEnabled;
    _imagesEnabled = imagesEnabled;
    _evaluate();
  }

  /// A touch on the viewer: restarts the idle countdown, and takes the screen
  /// back if the countdown had already let it go.
  void noteActivity() {
    if (_disposed || _suspended) return;
    _imageIdleReached = false;
    _idleTimer?.cancel();
    _idleTimer = null;
    _evaluate();
  }

  /// Steps aside while a screen that manages the flag itself (an editor) is on
  /// top of the viewer: nothing is applied and the idle countdown stops.
  void suspend() {
    if (_disposed) return;
    _suspended = true;
    _idleTimer?.cancel();
    _idleTimer = null;
  }

  /// Takes the flag back after [suspend]. The editor cleared it when it
  /// closed, so it is set again whenever the viewer needs it; coming back
  /// counts as a touch.
  void resume() {
    if (_disposed || !_suspended) return;
    _suspended = false;
    _imageIdleReached = false;
    final wanted = _wanted();
    _held = wanted;
    unawaited(_apply(wanted));
    _syncIdleTimer(wanted);
  }

  /// Lets the screen go for good (the viewer is closing).
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _idleTimer?.cancel();
    _idleTimer = null;
    if (_held) {
      _held = false;
      unawaited(_apply(false));
    }
  }

  bool _wanted() => shouldKeepViewerScreenOn(
    content: _content,
    isPlaying: _isPlaying,
    slideshowRunning: _slideshowRunning,
    whilePlayingEnabled: _whilePlayingEnabled,
    imagesEnabled: _imagesEnabled,
    imageIdleReached: _imageIdleReached,
  );

  void _evaluate() {
    if (_suspended) return;
    final wanted = _wanted();
    _syncIdleTimer(wanted);
    if (wanted == _held) return;
    _held = wanted;
    unawaited(_apply(wanted));
  }

  /// The idle countdown only matters while a still image is the reason the
  /// screen is held and a limit is set; playback and a running slideshow are
  /// bounded by being paused or closed instead, and "never" has no countdown.
  void _syncIdleTimer(bool wanted) {
    final idle = _imageIdle;
    final needed =
        wanted &&
        idle != null &&
        _content == ViewerKeepAwakeContent.image &&
        !_slideshowRunning;
    if (!needed) {
      _idleTimer?.cancel();
      _idleTimer = null;
      return;
    }
    _idleTimer ??= Timer(idle, _onIdleReached);
  }

  void _onIdleReached() {
    _idleTimer = null;
    if (_disposed || _suspended) return;
    _imageIdleReached = true;
    _evaluate();
  }
}
