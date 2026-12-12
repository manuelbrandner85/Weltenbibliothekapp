import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/unseen.dart';
import 'package:weltenbibliothek/screens/vorhang/unseen/unseen_screen.dart'
    show proofText;
import 'package:weltenbibliothek/screens/wissen/lernkarten_screen.dart';
import 'package:weltenbibliothek/screens/wissen/wissen_screen.dart';
import 'package:weltenbibliothek/services/mentor_kontext.dart';
import 'package:weltenbibliothek/services/mentor_service.dart';
import 'package:weltenbibliothek/services/wissen_service.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';
import 'package:weltenbibliothek/widgets/beleg_staerke.dart';
import 'package:weltenbibliothek/widgets/wissen/mentor_begleiter.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

const _treffer = {
  'id': 5,
  'welt': 'vorhang',
  'titel': 'Hermetik',
  'ort': {'art': 'vorhang_modul', 'code': 'V-07'},
  'auszug': 'Wie oben, so unten.',
  'beleg': {'stufe': 'berichtet', 'grund': 'Nur überliefert.'},
};

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('Beleg-Stärke', () {
    test('reads levels and ignores unknown ones', () {
      final b = BelegInfo.fromJson({'stufe': 'Umstritten', 'grund': ' x '});
      expect(b!.stufe, BelegStufe.umstritten);
      expect(b.grund, 'x');
      expect(BelegInfo.fromJson({'stufe': 'vielleicht'}), isNull);
      expect(BelegInfo.fromJson(null), isNull);
    });

    test('speaks the same words as the "Übernatürliches" area', () {
      for (final p in Proof.values) {
        expect(proofText[p], BelegStaerke.text(belegAusProof(p)));
      }
    });

    testWidgets('shows word and reason', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: BelegStaerke(
              info: BelegInfo(BelegStufe.offen, 'Bis heute nicht geklärt.')),
        ),
      ));
      expect(find.text(kOffenText), findsOneWidget);
      expect(find.text('Bis heute nicht geklärt.'), findsOneWidget);
    });
  });

  group('WissenService', () {
    test('parses an answer with numbered passages', () async {
      final svc = WissenService(
        baseUrl: 'https://w.test',
        client: MockClient((r) async {
          expect(r.url.path, '/api/wissen/frage');
          expect(jsonDecode(r.body)['frage'], 'Was ist Hermetik?');
          return _json({
            'nichts': false,
            'saetze': [
              {
                'text': 'Eine alte Lehre.',
                'quellen': [1]
              },
            ],
            'fundstellen': [_treffer],
            'beleg': {'stufe': 'berichtet', 'grund': 'Überliefert.'},
          });
        }),
      );
      final a = await svc.frage('Was ist Hermetik?');
      expect(a.nichts, isFalse);
      expect(a.saetze.single.quellen, [1]);
      expect(a.fundstellen.single.ort.code, 'V-07');
      expect(a.fundstellen.single.herkunft, 'Vorhang · Lektion');
      expect(a.beleg!.stufe, BelegStufe.berichtet);
    });

    test('turns server errors into a readable German text', () async {
      final svc = WissenService(
        baseUrl: 'https://w.test',
        client: MockClient((_) async =>
            _json({'error': 'Die KI ist gerade ausgelastet.'}, 503)),
      );
      expect(
        () => svc.suche('Hermetik'),
        throwsA(isA<WissenFehler>()
            .having((e) => e.text, 'text', 'Die KI ist gerade ausgelastet.')),
      );
    });

    test('names the indexed source so the server reads the text itself',
        () async {
      Map<String, dynamic>? gesendet;
      final svc = WissenService(
        baseUrl: 'https://w.test',
        client: MockClient((r) async {
          gesendet = jsonDecode(r.body) as Map<String, dynamic>;
          return _json({
            'kernaussagen': [
              {
                'text': 'Kern.',
                'absaetze': [1]
              },
            ],
            'absaetze': ['A'],
          });
        }),
      );
      final z = await svc.zusammenfassung('T', 'Text',
          tabelle: 'vorhang_modules', id: 'V-07');
      expect(gesendet!['tabelle'], 'vorhang_modules');
      expect(gesendet!['id'], 'V-07');
      expect(z.kernaussagen.single.absaetze, [1]);
    });

    test('maps book categories to the worlds like the worker', () {
      expect(buchWelt('CIA'), 'materie');
      expect(buchWelt('alchemie'), 'vorhang');
      expect(buchWelt('mystik'), 'energie');
      expect(buchWelt(null), 'ursprung');
    });
  });

  group('Lernkarten', () {
    final start = DateTime(2026, 12, 12, 9);
    Lernkarte karte(int stufe) => Lernkarte(
          id: 'a',
          frage: 'F',
          antwort: 'A',
          titel: 'T',
          welt: 'vorhang',
          ort: const WissenOrt(art: 'vorhang_modul', code: 'V-01'),
          stufe: stufe,
          faellig: start,
        );

    test('known cards wait longer, unknown ones come back tomorrow', () {
      final a = Lernkarten.bewertet(karte(0), true, start);
      expect(a.stufe, 1);
      expect(a.faellig, DateTime(2026, 12, 15));
      final b = Lernkarten.bewertet(karte(3), false, start);
      expect(b.stufe, 0);
      expect(b.faellig, DateTime(2026, 12, 13));
      final c = Lernkarten.bewertet(
          karte(Lernkarten.abstaende.length - 1), true, start);
      expect(c.stufe, Lernkarten.abstaende.length - 1);
    });

    test('stores only on the phone, skips doubles, deletes', () async {
      SharedPreferences.setMockInitialValues({});
      const ort = WissenOrt(art: 'buch', id: 'b1');
      final n = await Lernkarten.hinzufuegen(
        const [
          Lernfrage('Wer?', 'Hermes', 1),
          Lernfrage('wer? ', 'doppelt', 2),
          Lernfrage('Was?', 'Lehre', 2),
        ],
        titel: 'Buch',
        welt: 'vorhang',
        ort: ort,
      );
      expect(n, 2);
      expect((await Lernkarten.faellige(welt: 'vorhang')).length, 2);
      expect(await Lernkarten.faellige(welt: 'materie'), isEmpty);
      final id = (await Lernkarten.alle()).first.id;
      await Lernkarten.bewerten(id, true);
      expect((await Lernkarten.faellige()).length, 1);
      await Lernkarten.alleLoeschen();
      expect(await Lernkarten.alle(), isEmpty);
    });

    testWidgets('review screen shows a due card and its answer',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.runAsync(() => Lernkarten.hinzufuegen(
            const [
              Lernfrage('Was meint Wie oben, so unten?', 'Ähnlichkeit', 1)
            ],
            titel: 'Hermetik',
            welt: 'vorhang',
            ort: const WissenOrt(art: 'vorhang_modul', code: 'V-07'),
          ));
      await tester.pumpWidget(const MaterialApp(home: LernkartenScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Was meint Wie oben, so unten?'), findsWidgets);
      await tester.tap(find.text('Antwort zeigen'));
      await tester.pumpAndSettle();
      expect(find.text('Ähnlichkeit'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('Verlauf und Mentor', () {
    test('remembers the last page per world', () async {
      SharedPreferences.setMockInitialValues({});
      await WissenVerlauf.merken('ursprung', 'Gateway',
          const WissenOrt(art: 'ursprung_modul', code: 'U-1'));
      final z = await WissenVerlauf.zuletzt('ursprung');
      expect(z!.titel, 'Gateway');
      expect(z.ort.code, 'U-1');
      expect(await WissenVerlauf.zuletzt('materie'), isNull);
      await WissenVerlauf.loeschen();
      expect(await WissenVerlauf.zuletzt('ursprung'), isNull);
    });

    test('the mentor says one calm sentence for the situation', () {
      expect(const MentorLage(faellig: 2).satz(WBWorld.vorhang),
          contains('2 Fragen zum Wiederholen'));
      final z = WissenZuletzt(
          'Gateway', const WissenOrt(art: 'lokal'), DateTime(2026));
      expect(MentorLage(zuletzt: z).satz(WBWorld.ursprung),
          contains('Zuletzt warst du bei „Gateway“'));
      expect(const MentorLage().satz(WBWorld.materie), contains('Quellen'));
    });

    test('context belongs to one world and one page', () {
      MentorKontext.setzen(welt: 'vorhang', titel: 'Lektion', text: 'Text');
      expect(MentorKontext.fuer('vorhang')!.titel, 'Lektion');
      expect(MentorKontext.fuer('materie'), isNull);
      MentorKontext.loesen('andere Seite');
      expect(MentorKontext.fuer('vorhang'), isNotNull);
      MentorKontext.loesen('Lektion');
      expect(MentorKontext.fuer('vorhang'), isNull);
    });

    test('mentor answers carry their passages', () {
      final r = MentorResponse.fromJson({
        'reply': 'Siehe [1].',
        'model_used': 'x',
        'fundstellen': [_treffer],
      });
      expect(r.fundstellen.single.titel, 'Hermetik');
    });

    for (final w in [
      WBWorld.materie,
      WBWorld.energie,
      WBWorld.vorhang,
      WBWorld.ursprung,
    ]) {
      testWidgets('mentor area of ${w.name}', (tester) async {
        await tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child:
                  MentorBereich(world: w, lage: const MentorLage(faellig: 1)),
            ),
          ),
        ));
        await tester.pump();
        expect(find.text(mentorDisplayName(mentorForWorld(w.name))),
            findsOneWidget);
        expect(find.text('Jetzt wiederholen'), findsOneWidget);
        expect(find.textContaining('Frag mich zu'), findsOneWidget);
      });
    }
  });

  testWidgets('"Frag die Bibliothek" says honestly when nothing fits',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final svc = WissenService(
      baseUrl: 'https://w.test',
      client: MockClient((r) async => r.url.path.endsWith('/frage')
          ? _json({'nichts': true, 'saetze': [], 'fundstellen': []})
          : _json({'treffer': [], 'art': 'bedeutung'})),
    );
    await tester.pumpWidget(MaterialApp(
      home: WissenScreen(service: svc, lokal: (_) async => const []),
    ));
    await tester.enterText(find.byType(TextField), 'Gibt es Drachen?');
    await tester.tap(find.text('Fragen'));
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.textContaining('Dazu steht in der Bibliothek nichts'),
        findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
