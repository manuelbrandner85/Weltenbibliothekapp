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
