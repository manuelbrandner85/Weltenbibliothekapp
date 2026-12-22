import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/lektion_bilder.dart';
import 'package:weltenbibliothek/data/vorhang/vorhang_gedanken.dart';
import 'package:weltenbibliothek/data/ursprung_gedanken.dart';
import 'package:weltenbibliothek/data/ursprung_uebungen.dart';
import 'package:weltenbibliothek/screens/shared/abschluss_pruefung_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/tools/breathmaster_screen.dart';
import 'package:weltenbibliothek/services/branch_boss_test_service.dart';
import 'package:weltenbibliothek/services/lektion_fragen.dart';
import 'package:weltenbibliothek/services/manifestation_service.dart';
import 'package:weltenbibliothek/widgets/lektion/lektion_quellen.dart';
import 'package:weltenbibliothek/widgets/ursprung/merkaba_herkunft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';

const _migrationen = [
  'supabase/migrations/20261213_v157_lektionen_vorhang_1.sql',
  'supabase/migrations/20261213_v158_lektionen_vorhang_2.sql',
  'supabase/migrations/20261213_v159_lektionen_ursprung.sql',
];

/// All JSON blocks between the dollar quotes of the migrations.
List<Map<String, dynamic>> _bloecke() {
  final muster = RegExp(r'\$([a-z]+)\$(\{.*?\})\$\1\$', dotAll: true);
  return [
    for (final pfad in _migrationen)
      for (final m in muster.allMatches(File(pfad).readAsStringSync()))
        jsonDecode(m.group(2)!) as Map<String, dynamic>,
  ];
}

Future<void> _klein(WidgetTester tester, Widget kind) async {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: const TextScaler.linear(1.3)),
      child: child!,
    ),
    home: kind,
  ));
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  group('Fragen', () {
    const antworten = ['A', 'B', 'C', 'D'];

    test('liest alle drei Schreibweisen der Lösung', () {
      for (final feld in ['correct_index', 'answer_index', 'correct']) {
        final f = leseFragen([
          {'question': 'Was?', 'options': antworten, feld: 2}
        ]);
        expect(f.single.loesung, 'C', reason: feld);
      }
    });

    test('lässt Fragen ohne gültige Lösung weg', () {
      final f = leseFragen([
        {'question': 'Was?', 'options': antworten},
        {'question': 'Was?', 'options': antworten, 'correct_index': 4},
        {'question': '', 'options': antworten, 'correct_index': 1},
      ]);
      expect(f, isEmpty);
    });

    test('mischt die Antworten und behält die Lösung', () {
      final f = leseFragen([
        {'q': 'Was?', 'options': antworten, 'correct': 1}
      ]).single;
      final plaetze = <int>{};
      for (var i = 0; i < 60; i++) {
        final g = f.gemischt(Random(i));
        expect(g.loesung, 'B');
        expect(g.antworten.toSet(), antworten.toSet());
        plaetze.add(g.richtig);
      }
      expect(plaetze, {0, 1, 2, 3});
    });
  });

  test('Quellen: nur sichere Adressen', () {
    final q = leseQuellen([
      {'title': 'Gut', 'url': 'https://example.org/a'},
      {'title': 'Schlecht', 'url': 'javascript:alert(1)'},
    ]);
    expect(q.single.titel, 'Gut');
  });

  group('Inhalte der Migrationen', () {
    final bloecke = _bloecke();
    final lektionen = [
      for (final b in bloecke)
        if (b.containsKey('theory')) b,
    ];
    final pruefungen = [
      for (final b in bloecke)
        if (b.containsKey('questions') && !b.containsKey('theory')) b,
    ];

    test('64 Lektionen und 12 Abschlüsse', () {
      expect(lektionen, hasLength(64));
      expect({for (final l in lektionen) l['code']}, hasLength(64));
      expect(pruefungen, hasLength(12));
    });

    test('jede Lektion hat Quellen und lösbare Fragen', () {
      for (final l in lektionen) {
        final fragen = l['questions'] as List;
        expect(leseFragen(fragen), hasLength(fragen.length),
            reason: '${l['code']}');
        expect(fragen.length, greaterThanOrEqualTo(5), reason: '${l['code']}');
        expect(leseQuellen(l['sources']), isNotEmpty, reason: '${l['code']}');
      }
      for (final p in pruefungen) {
        expect(leseFragen(p['questions']), hasLength(10));
      }
    });

    test('keine Gedankenstriche und keine kaputten Zeichen', () {
      for (final b in bloecke) {
        final text = jsonEncode(b);
        expect(text.contains(' – ') || text.contains('—'), isFalse,
            reason: '${b['code'] ?? b['branch']}');
        expect(RegExp('Ã|â€|�').hasMatch(text), isFalse);
      }
    });
  });

  test('Bilder der Lektionen liegen vor und nennen ihre Herkunft', () {
    expect(lektionBilder, isNotEmpty);
    final dateien = <String>{};
    lektionBilder.forEach((code, b) {
      final f = File('pages_extra/${b.datei}');
      expect(f.existsSync(), isTrue, reason: b.datei);
      expect(f.lengthSync(), lessThanOrEqualTo(250 * 1024), reason: code);
      expect(b.text, isNotEmpty);
      expect(b.herkunft, contains(','), reason: code);
      expect(Uri.parse(b.url).scheme, 'https');
      expect(dateien.add(b.datei), isTrue, reason: 'doppelt: ${b.datei}');
    });
  });

  test('Gedanken und Aufgaben für Vorhang schützen', () {
    expect(vorhangGedanken.length, greaterThanOrEqualTo(60));
    expect(vorhangUebungen.length, greaterThanOrEqualTo(30));
    expect({for (final g in vorhangGedanken) g.title},
        hasLength(vorhangGedanken.length));
    expect(vorhangUebungen.toSet(), hasLength(vorhangUebungen.length));
    final verboten = RegExp('Verberge|Abhängigkeit|Framing|getriggert|–|—');
    for (final t in [
      for (final g in vorhangGedanken) '${g.title} ${g.body}',
      ...vorhangUebungen,
    ]) {
      expect(verboten.hasMatch(t), isFalse, reason: t);
    }
  });

  test('v161: jede Übung ist kurz und hat höchstens eine lange Fassung', () {
    final sql = File('supabase/migrations/20261213_v161_vorhang_uebungen.sql')
        .readAsStringSync();
    final bloecke = [
      for (final m
          in RegExp(r'\$lek\$(.*?)\$lek\$', dotAll: true).allMatches(sql))
        jsonDecode(m.group(1)!) as Map,
    ];
    expect(bloecke, hasLength(34));
    expect({for (final b in bloecke) b['code']}, hasLength(34));
    for (final b in bloecke) {
      final teile = (b['kurz'] as String).split('\n\nWer mag: ');
      expect(teile.length, lessThanOrEqualTo(2), reason: '${b['code']}');
      expect(teile.first.length, lessThan(340), reason: '${b['code']}');
      expect(RegExp('Wörter Text|2.000').hasMatch(teile.first), isFalse);
    }
  });

  test('Gedanken und Aufgaben für Ursprung', () {
    expect(ursprungGedanken.length, greaterThanOrEqualTo(60));
    expect(ursprungUebungen.length, greaterThanOrEqualTo(40));
    expect({for (final g in ursprungGedanken) g.title},
        hasLength(ursprungGedanken.length));
    expect(ursprungUebungen.toSet(), hasLength(ursprungUebungen.length));
    final verboten = RegExp('heilt|Heilung|augenblicklich|Patterning|Click-Out'
        '|Coherent|–|—');
    for (final g in ursprungGedanken) {
      expect(verboten.hasMatch('${g.title} ${g.body}'), isFalse,
          reason: g.title);
      if (g.quelle != null) {
        expect(Uri.parse(g.quelle!).scheme, 'https', reason: g.title);
      }
    }
    for (final u in ursprungUebungen) {
      expect(verboten.hasMatch(u), isFalse, reason: u);
    }
  });

  test('Rückblick: gespeicherte Ziele werden gelesen', () {
    ManifestationGoal ziel(String status) => ManifestationGoal.ausMuster({
          'id': '1',
          'user_id': 'u',
          'goal_text': 'Laufen',
          'present_tense': 'Ich laufe.',
          'target_date': '2027-01-01',
          'status': status,
          'created_at': '2026-11-01T10:00:00Z',
        });
    expect(ziel('active').reviewedAt, isNull);
    expect(ziel('manifested').manifested, isTrue);
    expect(ziel('modified').manifested, isFalse);
    expect(ziel('modified').reviewedAt, isNotNull);
    expect(ziel('active').ausSchritten, isTrue);
  });

  group('360 px mit großer Schrift', () {
    testWidgets('Abschlussprüfung', (tester) async {
      BossAttemptResult? gespeichert;
      final fragen = leseFragen([
        for (var i = 0; i < 10; i++)
          {
            'q': 'Frage $i: Welche der folgenden Aussagen trifft hier zu?',
            'options': [
              'Richtig $i, das ist eine ziemlich lange Antwort mit Nebensatz',
              'Falsch a',
              'Falsch b',
              'Falsch c',
            ],
            'correct': 0,
            'explanation': 'Weil es so in der Lektion steht.',
          }
      ]);
      await _klein(
        tester,
        AbschlussPruefungScreen(
          world: WBWorld.ursprung,
          titel: 'Das Weltall',
          zufall: Random(1),
          speichern: (r) async => gespeichert = r,
          test: BossTest(
            id: '1',
            branch: 'kosmologie_und_astrophysik',
            title: 'Abschluss',
            description: null,
            questions: fragen,
            passPct: 80,
            xpReward: 300,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      for (var i = 0; i < 10; i++) {
        final antwort = find.textContaining('Richtig $i,');
        await tester.ensureVisible(antwort);
        await tester.tap(antwort);
        await tester.pump();
      }
      await tester.ensureVisible(find.text('Abgeben'));
      await tester.tap(find.text('Abgeben'));
      await tester.pump();
      expect(gespeichert?.passed, isTrue);
      expect(gespeichert?.correctCount, 10);
      expect(find.text('Bestanden'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Atemmeister', (tester) async {
      await _klein(tester, const BreathmasterScreen());
      await tester.scrollUntilVisible(find.text('Gleichmäßig atmen'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('Gleichmäßig atmen'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Merkaba', (tester) async {
      await _klein(
        tester,
        const Scaffold(body: SingleChildScrollView(child: MerkabaHerkunft())),
      );
      expect(find.text('Woher der Name kommt'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
