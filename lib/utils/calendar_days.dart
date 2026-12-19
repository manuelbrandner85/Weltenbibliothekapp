// Calendar-day helpers for runs of days ("Serien").
//
// Duration.inDays counts 24-hour blocks, so 23:00 -> 08:00 next morning is
// "0 days", and a day with a daylight-saving switch has only 23 hours. These
// helpers compare dates on the calendar instead.

/// The calendar day of [t] (local date, time dropped).
DateTime calendarDay(DateTime t) => DateTime(t.year, t.month, t.day);

/// Calendar days from [from] to [to] (negative if [to] is earlier).
/// Uses UTC dates so a daylight-saving switch does not change the result.
int calendarDaysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;

/// Days in a row up to [today]. A run whose last day is yesterday still
/// counts (today is not over yet); an older last day means the run is over.
int runOfDays(Iterable<DateTime> days, DateTime today) {
  final distinct = <int>{
    for (final d in days) calendarDaysBetween(d, today),
  }..removeWhere((n) => n < 0);
  if (distinct.isEmpty) return 0;
  var start = distinct.contains(0) ? 0 : 1;
  if (!distinct.contains(start)) return 0;
  var run = 0;
  while (distinct.contains(start + run)) {
    run++;
  }
  return run;
}

/// Result of [advanceStreak].
class StreakStep {
  const StreakStep({
    required this.days,
    required this.changed,
    required this.freezes,
  });

  /// Days in a row after this activity.
  final int days;

  /// False if the activity was on a day that already counted.
  final bool changed;

  /// Freezes left after this activity.
  final int freezes;
}

/// Next streak value when someone finishes a lesson or practice [today].
/// [lastDay] is the day of the last counted activity (null = never).
/// One missed day is bridged by a freeze, if there is one left.
StreakStep advanceStreak({
  required int current,
  required DateTime? lastDay,
  required DateTime today,
  required int freezes,
}) {
  if (lastDay == null) {
    return StreakStep(days: 1, changed: true, freezes: freezes);
  }
  final gap = calendarDaysBetween(lastDay, today);
  if (gap <= 0) {
    // Already counted today (or a clock that went back).
    return StreakStep(
        days: current < 1 ? 1 : current,
        changed: current < 1,
        freezes: freezes);
  }
  if (gap == 1) {
    return StreakStep(days: current + 1, changed: true, freezes: freezes);
  }
  if (gap == 2 && freezes > 0) {
    return StreakStep(days: current + 1, changed: true, freezes: freezes - 1);
  }
  return StreakStep(days: 1, changed: true, freezes: freezes);
}

/// A stored run of [days] as it stands [today]: still running if the last
/// counted day was today or yesterday (or the day before, with a freeze
/// left), otherwise over.
int liveStreak({
  required int days,
  required DateTime? lastDay,
  required DateTime today,
  required int freezes,
}) {
  if (lastDay == null || days <= 0) return 0;
  final gap = calendarDaysBetween(lastDay, today);
  if (gap <= 1) return days;
  if (gap == 2 && freezes > 0) return days;
  return 0;
}
