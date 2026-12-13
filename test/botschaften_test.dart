import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/akten/akten_modell.dart';
import 'package:weltenbibliothek/data/versteckte_botschaften/faelle.dart';
import 'package:weltenbibliothek/data/versteckte_botschaften/kapitel.dart';
import 'package:weltenbibliothek/data/versteckte_botschaften/modelle.dart';
import 'package:weltenbibliothek/screens/vorhang/botschaften/botschaft_zeichnungen.dart';
import 'package:weltenbibliothek/screens/vorhang/botschaften/botschaften_screen.dart';
import 'package:weltenbibliothek/services/botschaften_service.dart';

http.Response _json(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);

Future<void> _show(WidgetTester tester, Widget page,
    {Size size = const Size(360, 6000)}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: page));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

List<AktenBild> _alleOriginale() => [
      for (final f in alleFaelle) ...f.originale,
      for (final t in alleThemen) ...[
        ...t.originale,
        for (final a in t.abschnitte) ...a.originale,
      ],
    ];

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Inhalt', () {
    test('acht Kapitel, jedes mit Inhalt', () {
      expect(disneyKapitel, hasLength(8));
      for (final k in disneyKapitel) {
        expect(k.faelle.length + k.themen.length, greaterThan(0),
            reason: k.titel);
      }
      expect(filmFaelle, hasLength(11));
      final ids = [
        for (final f in alleFaelle) f.id,
        for (final t in alleThemen) t.id,
      ];
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('jede Behauptung hat eine Stellungnahme und Quellen', () {
      for (final f in alleFaelle) {
        for (final text in [
          f.titel, f.jahr, f.kurz, f.sehen, f.behauptung, //
          f.stellungnahme, f.danach,
        ]) {
          expect(text.trim(), isNotEmpty, reason: f.id);
        }
        expect(f.stellungnahme.length, greaterThan(80), reason: f.id);
        expect(f.quellen, isNotEmpty, reason: f.id);
      }
      for (final t in alleThemen) {
        expect(t.abschnitte, isNotEmpty, reason: t.id);
        for (final a in t.abschnitte) {
          expect(a.text.trim(), isNotEmpty, reason: a.titel);
          expect(a.quellen, isNotEmpty, reason: a.titel);
        }
      }
    });

    test('alle Adressen sind gültig und beginnen mit https', () {
      final urls = [
        for (final f in alleFaelle)
          for (final q in f.quellen) q.url,
        for (final t in alleThemen) ...[
          for (final a in t.abschnitte)
            for (final q in a.quellen) q.url,
          for (final l in t.links) l.url,
        ],
        for (final b in _alleOriginale())
          if (b.url.isNotEmpty) b.url,
      ];
      for (final u in urls) {
        final uri = Uri.tryParse(u);
        expect(uri?.scheme, 'https', reason: u);
        expect(uri!.host, contains('.'), reason: u);
        expect(u.contains(' '), isFalse, reason: u);
      }
    });

    test('jeder Fall hat ein Bild, jedes Bild Datei, Text und Herkunft', () {
      for (final f in alleFaelle) {
        expect(f.originale, isNotEmpty, reason: f.id);
      }
      final bilder = _alleOriginale();
      expect({for (final b in bilder) b.datei}, hasLength(bilder.length));
      for (final b in bilder) {
        expect(File('pages_extra/${b.datei}').existsSync(), isTrue,
            reason: b.datei);
        expect(b.text.trim(), isNotEmpty, reason: b.datei);
        expect(b.herkunft.trim(), isNotEmpty, reason: b.datei);
        final lang = b.breite > b.hoehe ? b.breite : b.hoehe;
        expect(lang, inInclusiveRange(1, istBildzitat(b) ? 800 : 1400),
            reason: b.datei);
        // Only our own re-creations have no page to link to.
        expect(b.url.isEmpty, b.herkunft.startsWith('Nachgestellt mit KI'),
            reason: b.datei);
      }
    });

    test('Bildzitate stehen nie als Vorschau in der Liste', () {
      for (final f in alleFaelle) {
        final v = f.vorschau;
        if (v != null) expect(istBildzitat(v), isFalse, reason: f.id);
        expect(v == null, f.originale.every(istBildzitat), reason: f.id);
      }
    });

    test('keine Stempel und keine ausgeschlossenen Themen', () {
      final all = [
        for (final f in alleFaelle)
          '${f.titel} ${f.kurz} ${f.sehen} ${f.behauptung} '
              '${f.stellungnahme} ${f.danach}',
        for (final t in alleThemen) ...[
          '${t.titel} ${t.kurz}',
          for (final a in t.abschnitte) '${a.titel} ${a.text}',
          for (final l in t.links) '${l.name} ${l.hinweis}',
        ],
        for (final b in _alleOriginale()) b.text,
      ].join('\n').toLowerCase();
      for (final word in [
        'belegt', 'gerücht', 'umstritten', 'pädophil', 'missbrauch', //
        'strippenzieher', 'massenmörder', 'kriegsschuld',
      ]) {
        expect(all.contains(word), isFalse, reason: word);
      }
    });
  });

  test('Alter zählt erst ab dem Geburtstag', () {
    final now = DateTime(2026, 12, 13);
    expect(botschaftenAlter(DateTime(2010, 12, 13), now), 16);
    expect(botschaftenAlter(DateTime(2010, 12, 14), now), 15);
    expect(botschaftenAlter(DateTime(1980, 1, 2), now), 46);
  });

  group('Altershinweis', () {
    testWidgets('kommt beim ersten Öffnen und merkt sich das Ja',
        (tester) async {
      await _show(tester, BotschaftenScreen(geburt: () async => null));
      expect(find.text('Ab 16 Jahren'), findsOneWidget);
      expect(find.textContaining('nicht mit Disney verbunden'), findsOneWidget);
      expect(find.textContaining('Walt Disney und die Logen'), findsNothing);

      await tester.tap(find.text('Ich bin 16 oder älter'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('Walt Disney und die Logen'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(botschaftenZustimmungKey), isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('bleibt unter 16 zu, auch mit gespeichertem Ja',
        (tester) async {
      SharedPreferences.setMockInitialValues({botschaftenZustimmungKey: true});
      final young = DateTime(DateTime.now().year - 12, 1, 5);
      await _show(tester, BotschaftenScreen(geburt: () async => young));
      expect(find.text('Dieser Bereich öffnet sich ab 16'), findsOneWidget);
      expect(find.text('Ich bin 16 oder älter'), findsNothing);
      expect(find.textContaining('Walt Disney und die Logen'), findsNothing);
    });
  });

  group('Abstimmung', () {
    const result = {
      'fall': 'loewen_plakat',
      'eigene': 'zufall',
      'summen': {'absicht': 1, 'zufall': 3, 'nichts': 0, 'unklar': 0},
      'gesamt': 4,
    };
    final fall = alleFaelle.firstWhere((f) => f.id == 'loewen_plakat');

    testWidgets('zeigt Zahlen erst nach der eigenen Stimme', (tester) async {
      final sent = <http.Request>[];
      final service = BotschaftenService(client: MockClient((req) async {
        sent.add(req);
        return req.method == 'POST'
            ? _json(result)
            : _json({'fall': fall.id, 'eigene': null});
      }));
      await _show(tester, BotschaftFallScreen(fall: fall, service: service));
      expect(find.text('Absicht'), findsOneWidget);
      expect(find.textContaining(' %'), findsNothing);

      await tester.tap(find.text('Zufall'));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('75 %'), findsOneWidget);
      expect(jsonDecode(sent.last.body),
          {'fall': 'loewen_plakat', 'antwort': 'zufall'});
      expect(
          sent.last.headers['X-Device-ID'], matches(RegExp(r'^[a-z0-9]{32}$')));
      expect(tester.takeException(), isNull);
    });

    testWidgets('ohne Netz bleibt die Seite lesbar', (tester) async {
      final service = BotschaftenService(
          client: MockClient((_) async => throw Exception('offline')));
      await _show(tester, BotschaftFallScreen(fall: fall, service: service));
      expect(find.text('Was behauptet wird'), findsOneWidget);
      expect(find.text('Was Disney und die Beteiligten sagen'), findsOneWidget);
      expect(find.textContaining('Keine Verbindung'), findsOneWidget);
      expect(find.text('Noch einmal'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('Summen ohne eigene Stimme werden verworfen', () {
      final s = BotschaftStimmen.fromJson({
        'eigene': null,
        'summen': {'absicht': 9},
        'gesamt': 9,
      });
      expect(s.eigene, isNull);
      expect(s.gesamt, 0);
    });
  });

  testWidgets('jede Seite passt auf 360 Punkte Breite', (tester) async {
    for (final k in disneyKapitel) {
      await _show(tester, BotschaftKapitelScreen(kapitel: k));
      expect(tester.takeException(), isNull, reason: k.titel);
    }
    for (final t in alleThemen) {
      await _show(tester, BotschaftThemaScreen(thema: t));
      expect(tester.takeException(), isNull, reason: t.id);
    }
    for (final f in alleFaelle) {
      await _show(
          tester,
          BotschaftFallScreen(
              key: ValueKey(f.id), fall: f, initial: const BotschaftStimmen()));
      expect(tester.takeException(), isNull, reason: f.id);
    }
  });

  testWidgets('Zeichnungen reagieren auf Antippen', (tester) async {
    for (final b in BotschaftBild.values) {
      await _show(
        tester,
        Scaffold(
          body: SingleChildScrollView(
              key: ValueKey(b), child: BotschaftZeichnung(b)),
        ),
        size: const Size(360, 800),
      );
      expect(find.text('Schematische Zeichnung, kein Originalbild.'),
          findsOneWidget);
      final texts = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data)
          .join('|');
      await tester.tapAt(const Offset(120, 150));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final after = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data)
          .join('|');
      expect(after, isNot(texts), reason: '$b');
      expect(tester.takeException(), isNull, reason: '$b');
    }
  });
}
