// Database of the astral journal. The journal itself and "Mein Tagebuch" share
// the same open connection, so neither of them closes it.

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart'
    if (dart.library.html) '../stubs/sqflite_stub.dart';

Future<Database> oeffneAstralTagebuch() async => openDatabase(
      p.join(await getDatabasesPath(), 'astral_journal.db'),
      version: 1,
      onCreate: (db, version) => db.execute('''
          CREATE TABLE astral_entries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date_iso TEXT NOT NULL,
            duration_min INTEGER,
            quality INTEGER,
            description TEXT,
            technique TEXT,
            vividness REAL,
            control REAL,
            tags TEXT
          )
        '''),
    );
