/// Decides when a rule's daily scheduled run is due, on platforms where the app itself starts it (desktop; Android
/// schedules the run natively instead).
///
/// A schedule is a time of day in minutes after local midnight. A run is due from that time until [grace] later, and
/// is reported once per day: the caller polls (every few seconds is plenty), so a tick that lands a little late, or a
/// computer that wakes from sleep shortly after the time, still starts it, while one that wakes hours later does not
/// replay a run the user was not around for.
class ScheduledRunTracker {
  ScheduledRunTracker({this.grace = const Duration(minutes: 15)});

  /// How long after its time a run may still be started.
  final Duration grace;

  final Map<String, DateTime> _lastRun = {};

  /// The ids of the [schedules] (rule id -> minutes after local midnight) of [scope] (one vault) that are due at
  /// [now]. Each is returned once for its day: it is not returned again until the next day's time comes round.
  List<String> takeDue({
    required String scope,
    required DateTime now,
    required Map<String, int> schedules,
  }) {
    final due = <String>[];
    schedules.forEach((ruleId, minutes) {
      final slot = latestSlot(now, minutes);
      if (now.difference(slot) > grace) return;
      final key = '$scope\u0000$ruleId';
      final last = _lastRun[key];
      if (last != null && !last.isBefore(slot)) return;
      _lastRun[key] = now;
      due.add(ruleId);
    });
    return due;
  }

  /// The most recent moment at or before [now] that is [minutes] after local midnight: today's, or yesterday's if
  /// today's has not come yet. Built from local calendar fields, so a day with a daylight-saving change still lands
  /// on the wall-clock time.
  static DateTime latestSlot(DateTime now, int minutes) {
    final m = minutes.clamp(0, 1439);
    final today = DateTime(now.year, now.month, now.day, m ~/ 60, m % 60);
    return now.isBefore(today)
        ? DateTime(now.year, now.month, now.day - 1, m ~/ 60, m % 60)
        : today;
  }
}
