// Carries the entries of the former moon journal over to the moon calendar.

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart'
    if (dart.library.html) '../stubs/sqflite_stub.dart';

import 'moon_calculator.dart';
import 'spirit_store.dart';

const _done = 'moon_journal_db_migrated';

/// Runs until it worked once. The old database stays, and the entries remain
/// on the device.
Future<void> migrateMoonJournal() =>
    _running ??= _migrate().whenComplete(() => _running = null);

Future<void>? _running;

Future<void> _migrate() async {
  if (kIsWeb) return;
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(_done) == true) return;
  try {
    final db =
        await openDatabase(p.join(await getDatabasesPath(), 'moon_journal.db'));
    try {
      final table = await db.query('sqlite_master',
          where: 'name = ?', whereArgs: ['moon_entries']);
      if (table.isNotEmpty) {
        await copyMoonEntries(
            await db.query('moon_entries'), SpiritStore.of('moon_journal'));
      }
    } finally {
      await db.close();
    }
    await prefs.setBool(_done, true);
  } catch (e) {
    debugPrint('Mondtagebuch: $e');
  }
}

/// Adds the old [entries] that [store] does not have yet.
Future<void> copyMoonEntries(
    List<Map<String, Object?>> entries, SpiritStore store) async {
  final there = {for (final r in await store.rows()) r['created_at']};
  for (final e in entries) {
    final date = '${e['date_iso']}';
    if (date.length < 10 || there.contains(date)) continue;
    final mood = '${e['mood'] ?? ''}'.trim();
    await store.insert({
      'created_at': date,
      'entry_date': date.substring(0, 10),
      'moon_phase': moonPhaseLabels.entries
          .where((l) => l.value == e['moon_phase_name'])
          .firstOrNull
          ?.key,
      'content': [
        '${e['note']}',
        if (mood.isNotEmpty) 'Stimmung: $mood',
      ].join('\n'),
      'ritual_completed': false,
    }, onlyHere: true);
  }
}
