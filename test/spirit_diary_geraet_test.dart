import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/services/raunacht_tagebuch.dart';
import 'package:weltenbibliothek/services/spirit_diary.dart';

String _scan(String ts, double root) => jsonEncode({
      'ts': ts,
      'scores': {'Wurzelchakra': root, 'Herzchakra': 0.5},
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({
        'mantra_journal_v1': jsonEncode([
          {
            'ts': '2026-12-01T08:00:00.000',
            'mantra': 'Om',
            'feeling': 7,
            'note': 'Ganz ruhig',
          },
          {'ts': '2026-12-02T08:00:00.000', 'mantra': 'So Ham', 'feeling': 5},
        ]),
        'photo_progress_v1': jsonEncode([
          {
            'path': '/gibt/es/nicht.jpg',
            'date': '2026-12-03T09:00:00.000',
            'body': 'wach',
            'mind': '',
            'soul': 'froh',
          },
        ]),
        'chakra_scans_v1': [
          _scan('2026-12-05T10:20:00.000', 0.8),
          _scan('2026-12-05T10:00:00.000', 0.8),
          _scan('2026-12-04T10:00:00.000', 0.2),
        ],
        'raunacht_2025_12-25': jsonEncode({'traum': 'Ein Fluss'}),
        'raunacht_2025_1-2': jsonEncode({'wichtig': 'Schnee'}),
      }));

  Future<List<SpiritDiaryEntry>> of(String tool) async => [
        for (final e in await SpiritDiary.deviceEntries())
          if (e.tool == tool) e,
      ];

  test('the lists of the phone are part of the diary', () async {
    final mantras = await of('Mantra');
    expect(mantras.first.text, 'Om\nStimmung: 7 von 10\nGanz ruhig');
    expect(mantras, hasLength(2));
    expect((await of('Foto-Chronik')).single.text, 'Körper: wach\nSeele: froh');

    // One scan that was stored twice appears once.
    final scans = await of('Chakra-Scan');
    expect(scans, hasLength(2));
    expect(
        scans.first.text, 'Wurzelchakra: 80 von 100\nHerzchakra: 50 von 100');

    final nights = await of('Raunacht');
    expect([for (final n in nights) n.when],
        unorderedEquals([DateTime(2025, 12, 25), DateTime(2026, 1, 2)]));
    expect(nights.map((n) => n.text).join(), contains('Traum: Ein Fluss'));
  });

  test('deleting takes away only this entry', () async {
    await (await of('Mantra')).first.delete();
    expect((await of('Mantra')).single.text, startsWith('So Ham'));

    await (await of('Foto-Chronik')).single.delete();
    expect(await of('Foto-Chronik'), isEmpty);

    await (await of('Chakra-Scan')).first.delete();
    expect((await of('Chakra-Scan')).single.when, DateTime(2026, 12, 4, 10));

    final january = (await of('Raunacht')).firstWhere((n) => n.when.month == 1);
    await january.delete();
    expect((await of('Raunacht')).single.when.month, 12);
    expect(await RaunachtTagebuch.jahre(), [2025]);
  });

  test('a damaged list does not hide the others', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mantra_journal_v1', '{kaputt');
    expect(await of('Mantra'), isEmpty);
    expect(await of('Chakra-Scan'), hasLength(2));
  });
}
