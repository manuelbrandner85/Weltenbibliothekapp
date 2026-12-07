// Read-only look at the sessions the meditation timer saves.

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart'
    if (dart.library.html) '../stubs/sqflite_stub.dart';

class MeditationStats {
  const MeditationStats({required this.minutes, required this.daysInARow});

  final int minutes;
  final int daysInARow;
}

/// Days in a row up to today. A day that is not over yet does not break it.
int daysInARow(Iterable<DateTime> sessions, DateTime now) {
  final days = {for (final s in sessions) DateTime(s.year, s.month, s.day)};
  DateTime ago(int n) => DateTime(now.year, now.month, now.day - n);
  var n = days.contains(ago(0)) ? 0 : 1;
  var count = 0;
  while (days.contains(ago(n))) {
    n++;
    count++;
  }
  return count;
}

/// Null if there is no session yet, or no database (web).
Future<MeditationStats?> loadMeditationStats([DateTime? now]) async {
  if (kIsWeb) return null;
  Database? db;
  try {
    // Own read-only connection: never creates the file and leaves the
    // connection of the meditation screen alone.
    db = await openDatabase(
      p.join(await getDatabasesPath(), 'meditation.db'),
      readOnly: true,
      singleInstance: false,
    );
    final rows = await db.query(
      'meditation_sessions',
      columns: ['duration_min', 'completed_at'],
    );
    if (rows.isEmpty) return null;
    final dates = [
      for (final r in rows) DateTime.tryParse('${r['completed_at']}'),
    ];
    return MeditationStats(
      minutes: rows.fold(
          0, (sum, r) => sum + ((r['duration_min'] as num?)?.toInt() ?? 0)),
      daysInARow:
          daysInARow(dates.whereType<DateTime>(), now ?? DateTime.now()),
    );
  } catch (_) {
    return null;
  } finally {
    await db?.close();
  }
}
