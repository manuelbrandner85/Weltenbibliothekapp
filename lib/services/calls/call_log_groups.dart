// The call log as a phone shows it: days (Heute, Gestern, Montag,
// 14. Dezember), calls of the same kind with the same people in a row
// merged into one line with a count, and which missed calls are still open
// (nobody talked to the person afterwards).

import 'call_api.dart';

/// One line of the list: one call or several alike in a row.
class CallLogRow {
  final List<CallLogEntry> entries;
  const CallLogRow(this.entries);

  CallLogEntry get first => entries.first;
  int get count => entries.length;
  List<String> get ids => entries.map((e) => e.id).toList();
}

/// One day of the list.
class CallLogDay {
  final String label;
  final List<CallLogRow> rows;
  const CallLogDay(this.label, this.rows);
}

const _weekdays = [
  'Montag',
  'Dienstag',
  'Mittwoch',
  'Donnerstag',
  'Freitag',
  'Samstag',
  'Sonntag',
];
const _months = [
  'Januar',
  'Februar',
  'März',
  'April',
  'Mai',
  'Juni',
  'Juli',
  'August',
  'September',
  'Oktober',
  'November',
  'Dezember',
];

/// "Heute", "Gestern", the weekday within the last week, else the date.
String callDayLabel(DateTime day, DateTime now) {
  final d = DateTime(day.year, day.month, day.day);
  final today = DateTime(now.year, now.month, now.day);
  final diff = today.difference(d).inDays;
  if (diff == 0) return 'Heute';
  if (diff == 1) return 'Gestern';
  if (diff > 1 && diff < 7) return _weekdays[d.weekday - 1];
  final base = '${d.day}. ${_months[d.month - 1]}';
  return d.year == now.year ? base : '$base ${d.year}';
}

/// The same people, regardless of order.
String peopleKey(CallLogEntry e) {
  final ids = e.others.map((m) => m.id).toList()..sort();
  return ids.join(',');
}

bool _alike(CallLogEntry a, CallLogEntry b) =>
    peopleKey(a) == peopleKey(b) &&
    a.outgoing == b.outgoing &&
    a.missed == b.missed &&
    a.unanswered == b.unanswered &&
    a.video == b.video;

/// Newest first, by day, alike calls in a row merged.
List<CallLogDay> groupCallLog(List<CallLogEntry> list, DateTime now) {
  final sorted = [...list]..sort((a, b) => b.when.compareTo(a.when));
  final days = <CallLogDay>[];
  String? label;
  var rows = <CallLogRow>[];
  for (final e in sorted) {
    final l = callDayLabel(e.when, now);
    if (l != label) {
      if (label != null) days.add(CallLogDay(label, rows));
      label = l;
      rows = <CallLogRow>[];
    }
    if (rows.isNotEmpty && _alike(rows.last.first, e)) {
      rows[rows.length - 1] = CallLogRow([...rows.last.entries, e]);
    } else {
      rows.add(CallLogRow([e]));
    }
  }
  if (label != null) days.add(CallLogDay(label, rows));
  return days;
}

/// A missed call is open until a later call with the same people was
/// answered or made by me.
bool missedIsOpen(CallLogEntry missed, List<CallLogEntry> all) {
  if (!missed.missed) return false;
  final key = peopleKey(missed);
  return !all.any((e) =>
      e.when.isAfter(missed.when) &&
      peopleKey(e) == key &&
      (e.outgoing || (!e.missed && e.seconds > 0)));
}

/// How many missed calls are still open.
int openMissedCount(List<CallLogEntry> all) =>
    all.where((e) => missedIsOpen(e, all)).length;

/// "Mira", "Mira und Jonas", "Mira, Jonas und 2 weitere".
String callTitle(CallLogEntry e) {
  final names = e.others.map((m) => m.name).toList();
  if (names.isEmpty) return 'Anruf';
  if (names.length <= 2) return names.join(' und ');
  return '${names.take(2).join(', ')} und ${names.length - 2} weitere';
}

/// What the list shows.
enum CallLogFilter {
  all('Alle'),
  missed('Verpasst'),
  incoming('Eingehend'),
  outgoing('Ausgehend'),
  video('Video');

  const CallLogFilter(this.label);
  final String label;

  bool fits(CallLogEntry e) => switch (this) {
        CallLogFilter.all => true,
        CallLogFilter.missed => e.missed,
        CallLogFilter.incoming => !e.outgoing && !e.missed,
        CallLogFilter.outgoing => e.outgoing,
        CallLogFilter.video => e.video,
      };
}

/// The calls that fit the filter and whose people match [search].
List<CallLogEntry> filterCallLog(
    List<CallLogEntry> all, CallLogFilter filter, String search) {
  final q = search.trim().toLowerCase();
  return [
    for (final e in all)
      if (filter.fits(e) &&
          (q.isEmpty || e.others.any((m) => m.name.toLowerCase().contains(q))))
        e
  ];
}

/// Calls, talking time and missed calls together.
class CallSums {
  CallSums(Iterable<CallLogEntry> calls)
      : count = calls.length,
        seconds = calls.fold(0, (n, e) => n + e.seconds),
        missed = calls.where((e) => e.missed).length;
  final int count;
  final int seconds;
  final int missed;
}

/// The calls of the last seven days.
List<CallLogEntry> lastWeek(List<CallLogEntry> all, DateTime now) {
  final from = now.subtract(const Duration(days: 7));
  return all.where((e) => e.when.isAfter(from)).toList();
}

/// "0 Min.", "42 Min.", "3 Std. 5 Min.".
String talkTime(int seconds) {
  if (seconds > 0 && seconds < 60) return '1 Min.';
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  if (h == 0) return '$m Min.';
  return m == 0 ? '$h Std.' : '$h Std. $m Min.';
}

/// Whom I call with most, without the ones in [without].
List<CallMember> frequentPeople(List<CallLogEntry> all,
    {Set<String> without = const {}, int max = 8}) {
  final count = <String, int>{};
  final who = <String, CallMember>{};
  for (final e in all) {
    if (e.others.length != 1) continue;
    final m = e.others.first;
    if (m.id.isEmpty || without.contains(m.id)) continue;
    count[m.id] = (count[m.id] ?? 0) + 1;
    who.putIfAbsent(m.id, () => m);
  }
  final ids = who.keys.toList()
    ..sort((a, b) => count[b]!.compareTo(count[a]!));
  return [for (final id in ids.take(max)) who[id]!];
}

/// Every call with exactly the people of [e], newest first.
List<CallLogEntry> callsWithSame(List<CallLogEntry> all, CallLogEntry e) =>
    all.where((x) => peopleKey(x) == peopleKey(e)).toList()
      ..sort((a, b) => b.when.compareTo(a.when));
