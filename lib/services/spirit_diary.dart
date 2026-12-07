// Everything the user has saved in the Spirit tools as one list with notes.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/iching_kingwen_64.dart';
import 'spirit_store.dart';
import 'storage_service.dart';

class SpiritDiaryEntry {
  const SpiritDiaryEntry({
    required this.id,
    required this.when,
    required this.tool,
    required this.text,
    required this.delete,
    this.note = '',
    this.noteId,
  });

  final String id;
  final DateTime when;

  /// Name of the tool as shown to the user.
  final String tool;
  final String text;
  final String note;
  final String? noteId;
  final Future<void> Function() delete;

  bool matches(String query) {
    final all = '$tool $text $note'.toLowerCase();
    return query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .every((word) => all.contains(word));
  }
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
  }) async {
    if (noteId != null && note.isEmpty && ref != null) {
      return _notes.delete(noteId);
    }
    final row = {
      'tool': noteTool,
      'summary': tool,
      'result': {'ref': ref, 'result': result, 'note': note},
    };
    if (noteId != null) {
      await _notes.update(noteId, row);
    } else {
      await _notes.insert(row);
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

  static Future<List<SpiritDiaryEntry>> load() async {
    const tables = [
      'spirit_readings',
      'dream_journal_v2',
      'body_scan_results',
      'shamanic_journeys',
      'soul_contracts',
      'natal_charts',
      'human_design_charts',
      'moon_journal',
    ];
    final data = Map.fromIterables(
      tables,
      await Future.wait([for (final t in tables) SpiritStore.of(t).rows()]),
    );
    final notes = <String, Map<String, dynamic>>{};
    for (final r in data['spirit_readings']!) {
      final ref = (r['result'] as Map?)?['ref'];
      if (r['tool'] == noteTool && ref != null) notes['$ref'] = r;
    }
    final out = <SpiritDiaryEntry>[];

    void add(String id, Object? when, String tool, String text,
        Future<void> Function() delete) {
      final date = DateTime.tryParse('$when');
      if (date == null) return;
      final note = notes[id];
      out.add(SpiritDiaryEntry(
        id: id,
        when: date.toLocal(),
        tool: tool,
        text: text,
        note: '${(note?['result'] as Map?)?['note'] ?? ''}',
        noteId: note?['id'] as String?,
        delete: () async {
          await delete();
          if (note != null) await _notes.delete(note['id'] as String);
        },
      ));
    }

    void table(String name, String tool,
        String Function(Map<String, dynamic> r) text) {
      final store = SpiritStore.of(name);
      for (final r in data[name]!) {
        final id = r['id'] as String;
        add(id, r[store.timeColumn], tool, text(r), () => store.delete(id));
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

    // Tools that keep their own list on the device.
    final storage = StorageService();
    for (final t in storage.getAllTarotReadings()) {
      add(
          t.id,
          t.timestamp.toIso8601String(),
          t.spreadType == 'single' ? 'Tageskarte' : 'Tarot',
          t.cardName,
          () => storage.deleteTarotReading(t.id));
    }
    await _iching(add);
    return out..sort((a, b) => b.when.compareTo(a.when));
  }

  static Future<void> _iching(
      void Function(String id, Object? when, String tool, String text,
              Future<void> Function() delete)
          add) async {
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
