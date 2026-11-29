/// A recording's clock at one moment, as plain values.
///
/// This is what changes hands when a recording moves between the capture
/// screen and [BackgroundCaptureHost]: the screen exports it when it is
/// minimised and imports it again when the person comes back, so the timer
/// carries on from where it was instead of restarting.
class RecordingClockState {
  const RecordingClockState({
    required this.start,
    this.pausedBefore = Duration.zero,
    this.pausedSince,
  });

  /// Wall-clock time the recording began, or null when it has not.
  final DateTime? start;

  /// Total length of the pauses that have already ended.
  final Duration pausedBefore;

  /// When the pause in progress began, or null while not paused.
  final DateTime? pausedSince;

  bool get isPaused => pausedSince != null;

  /// How much has been recorded as of [now]: the time since the start minus
  /// every pause, the one in progress included. Never negative.
  Duration elapsedAt(DateTime now) {
    final begun = start;
    if (begun == null) return Duration.zero;
    final pausedNow = pausedSince == null
        ? Duration.zero
        : now.difference(pausedSince!);
    final elapsed = now.difference(begun) - pausedBefore - pausedNow;
    return elapsed.isNegative ? Duration.zero : elapsed;
  }
}

/// A pausable stopwatch that measures time actually recorded.
///
/// The camera screen keeps the same arithmetic inline in its mixin; this is
/// the headless counterpart used while the recording runs in the background,
/// built from (and convertible back to) a [RecordingClockState].
class RecordingClock {
  RecordingClock(this._state, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  /// Starts a clock at the current time.
  factory RecordingClock.started({DateTime Function()? now}) {
    final clockNow = now ?? DateTime.now;
    return RecordingClock(
      RecordingClockState(start: clockNow()),
      now: clockNow,
    );
  }

  RecordingClockState _state;
  final DateTime Function() _now;

  RecordingClockState get state => _state;

  bool get isPaused => _state.isPaused;

  Duration get elapsed => _state.elapsedAt(_now());

  void pause() {
    if (_state.isPaused) return;
    _state = RecordingClockState(
      start: _state.start,
      pausedBefore: _state.pausedBefore,
      pausedSince: _now(),
    );
  }

  void resume() {
    final since = _state.pausedSince;
    if (since == null) return;
    _state = RecordingClockState(
      start: _state.start,
      pausedBefore: _state.pausedBefore + _now().difference(since),
    );
  }
}
