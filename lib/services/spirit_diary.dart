// Everything the user has saved in the Spirit tools as one list with notes.

import 'dart:convert';
import 'dart:io' if (dart.library.html) '../stubs/dart_io_stub.dart';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/iching_kingwen_64.dart';
import '../utils/saved_entries.dart';
import 'astral_tagebuch.dart';
import 'neumond_wuensche.dart';
import 'raunacht_tagebuch.dart';
import 'spirit_store.dart';
import 'spirit_tagebuch_quellen.dart';
import 'storage_service.dart';

typedef _Add = void Function(String id, Object? when, String tool, String text,
    Future<void> Function() delete);

class SpiritDiaryEntry {
  const SpiritDiaryEntry({
    required this.id,
    required this.when,
    required this.tool,
    required this.text,
    required this.delete,
    this.note = '',
    this.noteId,
    this.canDelete = true,
    this.werkzeug,
    this.nurHier = false,
  });

  final String id;
  final DateTime when;

  /// Name of the tool as shown to the user.
  final String tool;
  final String text;
  final String note;
  final String? noteId;
  final Future<void> Function() delete;

  /// False for entries that belong to the own journal of a tool: they are
  /// shown here, but stay and are deleted in that tool.
  final bool canDelete;

  /// Title of the Spirit tool the entry comes from, if known.
  final String? werkzeug;

  /// The entry is kept on this phone only; a note to it stays here as well.
  final bool nurHier;

  bool matches(String query) {
    final all = '$tool $text $note'.toLowerCase();
    return query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .every((word) => all.contains(word));
  }
}

/// The diary and the names of the parts that could not be read.
class SpiritDiaryLoad {
  const SpiritDiaryLoad(this.entries, this.missing);
  final List<SpiritDiaryEntry> entries;
  final List<String> missing;
}

/// Tool names with their number of entries, most entries first, for the
/// filter chips.
List<MapEntry<String, int>> spiritDiaryTools(Iterable<SpiritDiaryEntry> all) {
  final count = <String, int>{};
  for (final e in all) {
    count[e.tool] = (count[e.tool] ?? 0) + 1;
  }
  return count.entries.toList()
    ..sort((a, b) => b.value != a.value
        ? b.value.compareTo(a.value)
        : a.key.compareTo(b.key));
}

/// Entries of [tool] (all with null) that match [query], newest first.
List<SpiritDiaryEntry> spiritDiaryFilter(
    Iterable<SpiritDiaryEntry> all, {String? tool, String query = ''}) {
  final q = query.trim();
  return [
    for (final e in all)
      if ((tool == null || e.tool == tool) && (q.isEmpty || e.matches(q))) e,
  ]..sort((a, b) => b.when.compareTo(a.when));
}

/// True if a tool wrote the journal entry with [text] at [when] into the
/// diary as well (see SpiritTagebuch): then it is shown only once.
bool isCopyInDiary(
    String text, DateTime when, Iterable<SpiritDiaryEntry> own) {
  final first = text.split('\n').first.trim();
  if (first.length < 3) return false;
  return own.any((e) =>
      e.when.difference(when).abs() < const Duration(minutes: 5) &&
      e.text.contains(first));
}

class SpiritDiary {
  const SpiritDiary._();

  /// Tool code of diary notes in `spirit_readings`.
  static const noteTool = 'note';
  static SpiritStore get _notes => SpiritStore.of('spirit_readings');

  static const _readingNames = {
    'affirmation': 'Affirmationen',
    'akasha': 'Akasha-Chronik',
    'bind_rune': 'Binderune',
    'biorhythm': 'Biorhythmus',
    'birth_chart': 'Geburtshoroskop',
    'human_design': 'Human Design',
    'runes': 'Runen',
    'geometry': 'Heilige Geometrie',
    'shamanic_journey': 'Schamanische Reise',
    'tarot': 'Tarot',
    'transformation': 'Transformation',
  };

  static const _worlds = {
    'lower_world': 'Untere Welt',
    'upper_world': 'Obere Welt',
    'middle_world': 'Mittlere Welt',
  };

  static const _chakras = [
    'Wurzelchakra',
    'Sakralchakra',
    'Solarplexus',
    'Herzchakra',
    'Halschakra',
    'Stirnchakra',
    'Kronenchakra',
  ];

  /// Saves [note] for an entry, or an own entry if [ref] is null.
  static Future<void> saveNote({
    String? noteId,
    String? ref,
    String? tool,
    String? result,
    required String note,
    bool onlyHere = false,
  }) async {
    if (noteId != null && note.isEmpty && ref != null) {
      return _notes.delete(noteId);
    }
    final row = {
      'tool': noteTool,
      'summary': tool,
      'result': {'ref': ref, 'result': result, 'note': note},
    };
    if (noteId != null && onlyHere) {
      // An older note may already sit in the account: remove that copy and
      // keep the note on this phone only.
      await _notes.delete(noteId);
      await _notes.insert(row, onlyHere: true);
    } else if (noteId != null) {
      await _notes.update(noteId, row);
    } else {
      // Notes to entries that never leave the phone are not uploaded either.
      await _notes.insert(row, onlyHere: onlyHere);
    }
  }

  static String _join(Iterable<Object?> parts) => parts
      .map((p) => '${p ?? ''}'.trim())
      .where((p) => p.isNotEmpty)
      .join('\n');

  static String _day(Object? iso) {
    final d = DateTime.tryParse('$iso');
    return d == null ? '' : '${d.day}.${d.month}.${d.year}';
  }

  /// Text of a saved reading: the summary and what was written about it.
  @visibleForTesting
  static String readingText(Map<String, dynamic> row) {
    final result = row['result'] as Map? ?? const {};
    return _join([
      row['summary'],
      if ('${result['question'] ?? ''}'.trim().isNotEmpty)
        'Frage: ${result['question']}',
      result['text'],
      if (result['affirmations'] is List)
        (result['affirmations'] as List).join('\n'),
      result['ai_reading'],
      if (result['narration'] is List)
        (result['narration'] as List).join('\n')
      else
        result['narration'],
    ]);
  }

  static Future<List<SpiritDiaryEntry>> load() async =>
      (await loadAll()).entries;

  /// Everything, also from the own journals of the tools. A part that cannot
  /// be read is named in [SpiritDiaryLoad.missing]; the rest is still there.
  static Future<SpiritDiaryLoad> loadAll() async {
    final missing = <String>[];
    const tables = [
      'spirit_readings',
      'dream_journal_v2',
      'body_scan_results',
      'shamanic_journeys',
      'soul_contracts',
      'natal_charts',
      'human_design_charts',
      'moon_journal',
      'ancestors',
      'ancestor_patterns',
    ];
    Future<List<Map<String, dynamic>>> rows(String t) async {
      try {
        return await SpiritStore.of(t).rows();
      } catch (e) {
        debugPrint('Tagebuch $t: $e');
        missing.add(t);
        return const [];
      }
    }

    final data = Map.fromIterables(
      tables,
      await Future.wait([for (final t in tables) rows(t)]),
    );
    final notes = <String, Map<String, dynamic>>{};
    for (final r in data['spirit_readings']!) {
      final ref = (r['result'] as Map?)?['ref'];
      if (r['tool'] == noteTool && ref != null) notes['$ref'] = r;
    }
    final out = <SpiritDiaryEntry>[];

    void add(String id, Object? when, String tool, String text,
        Future<void> Function() delete,
        {bool canDelete = true, String? werkzeug, bool nurHier = false}) {
      final date = when is DateTime ? when : DateTime.tryParse('$when');
      if (date == null) return;
      final note = notes[id];
      out.add(SpiritDiaryEntry(
        id: id,
        when: date.toLocal(),
        tool: tool,
        text: text,
        note: '${(note?['result'] as Map?)?['note'] ?? ''}',
        noteId: note?['id'] as String?,
        canDelete: canDelete,
        werkzeug: werkzeug,
        nurHier: nurHier,
        delete: () async {
          if (canDelete) await delete();
          if (note != null) await _notes.delete(note['id'] as String);
        },
      ));
    }

    void table(String name, String tool,
        String Function(Map<String, dynamic> r) text) {
      final store = SpiritStore.of(name);
      for (final r in data[name]!) {
        final id = r['id'] as String;
        add(id, r[store.timeColumn], tool, text(r), () => store.delete(id),
            nurHier: SpiritStore.nurHier(r));
      }
    }

    for (final r in data['spirit_readings']!) {
      final id = r['id'] as String;
      final result = r['result'] as Map? ?? const {};
      if (r['tool'] != noteTool) {
        add(id, r['created_at'], _readingNames[r['tool']] ?? 'Spirit',
            readingText(r), () => _notes.delete(id));
      } else if (result['ref'] == null) {
        out.add(SpiritDiaryEntry(
          id: id,
          when: (DateTime.tryParse('${r['created_at']}') ?? DateTime.now())
              .toLocal(),
          tool: '${r['summary'] ?? 'Eigener Eintrag'}',
          text: '${result['result'] ?? ''}',
          note: '${result['note'] ?? ''}',
          noteId: id,
          delete: () => _notes.delete(id),
        ));
      }
    }
    table('dream_journal_v2', 'Traum',
        (r) => _join([r['title'], r['description']]));
    table('body_scan_results', 'Körper-Check', (r) {
      final n = r['primary_blocked_chakra'];
      return _join([
        if (n is int && n >= 1 && n <= 7) 'Am stärksten: ${_chakras[n - 1]}',
        r['notes'],
      ]);
    });
    table(
        'shamanic_journeys',
        'Schamanische Reise',
        (r) => _join([
              _worlds[r['world']],
              r['intention'],
              r['experience'],
              r['message'],
              r['integration'],
            ]));
    table(
        'soul_contracts',
        'Seelenvertrag',
        (r) => _join([
              '${r['full_name']}, ${_day(r['birth_date'])}',
              'Lebensweg ${r['life_path']}, Bestimmung ${r['destiny']}, '
                  'Herzenswunsch ${r['soul_urge']}',
              r['notes'],
            ]));
    table('natal_charts', 'Geburtshoroskop',
        (r) => '${r['label']}, ${_day(r['birth_date'])}');
    table(
        'human_design_charts',
        'Human Design',
        (r) => '${r['label']}, ${_day(r['birth_date'])}, '
            'Profil ${r['profile'] ?? ''}');
    table('moon_journal', 'Mond-Tagebuch', (r) => '${r['content'] ?? ''}');
    table(
        'ancestors',
        'Ahnen',
        (r) => _join([
              [r['name'], r['relation']]
                  .where((x) => '${x ?? ''}'.trim().isNotEmpty)
                  .join(', '),
              r['story'],
              r['gifts'],
              r['healing_needed'],
              r['intention'],
            ]));
    table('ancestor_patterns', 'Ahnenmuster',
        (r) => _join([r['title'], r['description'], r['healing_intention']]));

    // Tools that keep their own list on the device.
    try {
      final storage = StorageService();
      for (final t in storage.getAllTarotReadings()) {
        add(
            t.id,
            t.timestamp.toIso8601String(),
            t.spreadType == 'single' ? 'Tageskarte' : 'Tarot',
            t.cardName,
            () => storage.deleteTarotReading(t.id));
      }
    } catch (e) {
      debugPrint('Tagebuch Tarot: $e');
      missing.add('Tarot');
    }
    for (final (name, read) in [
      ('I Ging', () => _iching(add)),
      // Lists in the preferences of this phone are never uploaded.
      (
        'Handy-Listen',
        () => _deviceLists((id, when, tool, text, delete) =>
            add(id, when, tool, text, delete, nurHier: true))
      ),
      ('Astralreisen', () => _astral(add)),
    ]) {
      try {
        await read();
      } catch (e) {
        debugPrint('Tagebuch $name: $e');
        missing.add(name);
      }
    }

    // The own journals of the tools: only read, they stay where they are.
    final more = await weitereTagebuecher();
    final own = [
      for (final e in out)
        if (e.noteId == e.id) e,
    ];
    for (final f in more.eintraege) {
      if (isCopyInDiary(f.text, f.wann, own)) continue;
      add(f.id, f.wann, f.tool, f.text, () async {},
          canDelete: false, werkzeug: f.werkzeug, nurHier: f.nurHier);
    }
    missing.addAll(more.fehlend);
    out.sort((a, b) => b.when.compareTo(a.when));
    return SpiritDiaryLoad(out, missing);
  }

  /// The journals of [_deviceLists] alone.
  @visibleForTesting
  static Future<List<SpiritDiaryEntry>> deviceEntries() async {
    final out = <SpiritDiaryEntry>[];
    await _deviceLists((id, when, tool, text, delete) {
      final date = DateTime.tryParse('$when');
      if (date == null) return;
      out.add(SpiritDiaryEntry(
          id: id, when: date, tool: tool, text: text, delete: delete));
    });
    return out;
  }

  /// Journals in the preferences of this phone. One that cannot be read does
  /// not hide the others.
  static Future<void> _deviceLists(_Add add) async {
    final prefs = await SharedPreferences.getInstance();
    for (final read in [
      _mantras,
      _photos,
      _chakraScans,
      _raunaechte,
      _wuensche,
    ]) {
      try {
        await read(prefs, add);
      } catch (e) {
        debugPrint('Tagebuch: $e');
      }
    }
  }

  static Future<void> _mantras(SharedPreferences prefs, _Add add) async {
    const key = 'mantra_journal_v1';
    for (final e in savedEntries(prefs, key, (m) => m)) {
      add(
        'mantra_${e['ts']}',
        e['ts'],
        'Mantra',
        _join([
          e['mantra'],
          if (e['feeling'] != null) 'Stimmung: ${e['feeling']} von 10',
          e['note'],
        ]),
        () => _remove(key, 'ts', {e['ts']}),
      );
    }
  }

  static Future<void> _photos(SharedPreferences prefs, _Add add) async {
    const key = 'photo_progress_v1';
    for (final e in savedEntries(prefs, key, (m) => m)) {
      String line(String name, Object? value) =>
          '${value ?? ''}'.trim().isEmpty ? '' : '$name: $value';
      final text = _join([
        line('Körper', e['body']),
        line('Geist', e['mind']),
        line('Seele', e['soul']),
      ]);
      add(
        'foto_${e['date']}',
        e['date'],
        'Foto-Chronik',
        text.isEmpty ? 'Neues Foto' : text,
        () async {
          // The entry is the only way to the photo, so the photo goes first.
          final photo = File('${e['path']}');
          if (await photo.exists()) await photo.delete();
          await _remove(key, 'date', {e['date']});
        },
      );
    }
  }

  static Future<void> _chakraScans(SharedPreferences prefs, _Add add) async {
    const key = 'chakra_scans_v1';
    final scans = savedEntries(prefs, key, (m) => m);
    for (var i = 0; i < scans.length; i++) {
      final scan = scans[i];
      final at = DateTime.tryParse('${scan['ts']}');
      final scores = scan['scores'];
      if (at == null || scores is! Map || scores.isEmpty) continue;
      // Older versions saved one scan several times in a row.
      final same = {scan['ts']};
      while (i + 1 < scans.length &&
          mapEquals(scans[i + 1]['scores'] as Map?, scores) &&
          (DateTime.tryParse('${scans[i + 1]['ts']}')?.difference(at).abs() ??
                  const Duration(days: 1)) <
              const Duration(hours: 1)) {
        same.add(scans[++i]['ts']);
      }
      add(
        'chakra_${scan['ts']}',
        scan['ts'],
        'Chakra-Scan',
        [
          for (final s in scores.entries)
            '${s.key}: ${((s.value as num) * 100).round()} von 100',
        ].join('\n'),
        () => _remove(key, 'ts', same),
      );
    }
  }

  static Future<void> _raunaechte(SharedPreferences prefs, _Add add) async {
    for (final year in await RaunachtTagebuch.jahre()) {
      for (final pair in await RaunachtTagebuch.saison(year)) {
        final night = pair.$1;
        final entry = pair.$2;
        String line(String name, String value) =>
            value.trim().isEmpty ? '' : '$name: ${value.trim()}';
        add(
          'raunacht_${year}_${night.id}',
          // The season begins in December and ends in January.
          DateTime(night.monat == 12 ? year : year + 1, night.monat, night.tag),
          'Raunacht',
          _join([
            night.name,
            line('Traum', entry.traum),
            line('Wichtig', entry.wichtig),
          ]),
          () => RaunachtTagebuch.schreibe(year, night, const RaunachtEintrag()),
        );
      }
    }
  }

  static Future<void> _wuensche(SharedPreferences prefs, _Add add) async {
    for (final w in await NeumondWuensche.alle()) {
      add(
        'wunsch_${w.id}',
        w.am,
        'Neumond-Wünsche',
        _join([
          w.text,
          if (w.stand != WunschStand.offen) w.stand.titel,
          if (w.gedanke.isNotEmpty) 'Rückblick: ${w.gedanke}',
        ]),
        () => NeumondWuensche.loesche(w.id),
      );
    }
  }

  /// Takes the entries out of the list [key] whose [field] is in [values].
  static Future<void> _remove(
      String key, String field, Set<Object?> values) async {
    final prefs = await SharedPreferences.getInstance();
    bool hit(Object? item) {
      try {
        final map = item is String ? jsonDecode(item) : item;
        return map is Map && values.contains(map[field]);
      } catch (_) {
        return false;
      }
    }

    final stored = prefs.get(key);
    if (stored is String) {
      await prefs.setString(
          key,
          jsonEncode([
            for (final x in jsonDecode(stored) as List)
              if (!hit(x)) x,
          ]));
    } else if (stored is List) {
      await prefs.setStringList(key, [
        for (final x in prefs.getStringList(key) ?? const <String>[])
          if (!hit(x)) x,
      ]);
    }
  }

  static Future<void> _astral(_Add add) async {
    try {
      final db = await oeffneAstralTagebuch();
      for (final e in await db.query('astral_entries')) {
        add(
          'astral_${e['id']}',
          e['date_iso'],
          'Astralreise',
          _join([
            e['description'],
            if ('${e['technique'] ?? ''}'.isNotEmpty) 'Weg: ${e['technique']}',
            '${e['tags'] ?? ''}'.split(',').join(', '),
          ]),
          () => db
              .delete('astral_entries', where: 'id = ?', whereArgs: [e['id']]),
        );
      }
    } catch (e) {
      debugPrint('Astralreise-Tagebuch: $e');
    }
  }

  static Future<void> _iching(_Add add) async {
    const key = 'iching_journal_v1';
    final prefs = await SharedPreferences.getInstance();
    List<dynamic> read() {
      try {
        return jsonDecode(prefs.getString(key) ?? '[]') as List;
      } catch (e) {
        debugPrint('I Ging: $e');
        return const [];
      }
    }

    // Title of the sign, for example "3 Die Anfangsschwierigkeit".
    String name(Object? n) => n is int && n >= 1 && n <= 64
        ? '$n ${ichingKingWen64[n - 1].subtitle.split(' · ').first}'
        : '';

    for (final e in read().whereType<Map>()) {
      final stamp = '${e['timestamp']}';
      add(
        'iching_$stamp',
        stamp,
        'I Ging',
        _join([
          if ('${e['question'] ?? ''}'.isNotEmpty) 'Frage: ${e['question']}',
          'Zeichen ${name(e['primaryHex'])}',
          if (e['changingHex'] != null)
            'wandelt sich zu ${name(e['changingHex'])}',
        ]),
        () => prefs.setString(
            key,
            jsonEncode([
              for (final x in read())
                if ((x as Map)['timestamp'] != e['timestamp']) x,
            ])),
      );
    }
  }
}
