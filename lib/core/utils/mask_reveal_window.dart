/// What the "Hide vault after leaving" picker (Mask Mode) offers, in minutes.
/// Zero is "Immediately": the vault view goes back to the decoy the moment the
/// app is left, which is how Mask Mode has always behaved.
const List<int> kMaskHideAfterOptionsMins = [0, 1, 5, 10, 30, 60];

/// A stored value that is not one of the picker's choices (a hand-edited or
/// imported settings file) falls back to "Immediately", the safe end.
int normalizeMaskHideAfterMins(Object? raw) =>
    raw is int && kMaskHideAfterOptionsMins.contains(raw) ? raw : 0;

/// How long a vault view revealed from Mask Mode may stay in front after the
/// app has been left, and whether it still may when the person comes back.
///
/// The time is counted from the moment the app was left, not from the reveal:
/// every return starts a new count, so switching back and forth never loses
/// the view mid-task. Nothing is persisted. If the process dies the app comes
/// back disguised, which is the safe way for this to fail.
///
/// Pure and clock-free on purpose (callers pass `now`), so the rules can be
/// unit-tested without a widget tree; the shell owns the one instance.
class MaskRevealWindow {
  DateTime? _leftAt;

  /// True between [leave] and the matching [returnAt] or [end].
  bool get isAway => _leftAt != null;

  /// The app left the front at [now]. Only the first departure of an absence
  /// counts: `hidden` and `paused` both report the same one.
  void leave(DateTime now) => _leftAt ??= now;

  /// Whether the view may stay in front at [now], given the person is away.
  /// False when nobody is away, when [hideAfterMins] is zero, and when the
  /// clock went backwards (a changed clock must not stretch the window).
  /// Pure: nothing is cleared.
  bool allowsStay(DateTime now, {required int hideAfterMins}) {
    final leftAt = _leftAt;
    if (leftAt == null || hideAfterMins <= 0) return false;
    final away = now.difference(leftAt);
    return !away.isNegative && away < Duration(minutes: hideAfterMins);
  }

  /// The person is back at [now]. Returns whether the view stays; the absence
  /// is over either way.
  bool returnAt(DateTime now, {required int hideAfterMins}) {
    final stay = allowsStay(now, hideAfterMins: hideAfterMins);
    _leftAt = null;
    return stay;
  }

  /// Ends the window early: the screen turned off, or the vault was hidden on
  /// purpose. Whatever comes next sees nobody away and so does not stay.
  void end() => _leftAt = null;
}
