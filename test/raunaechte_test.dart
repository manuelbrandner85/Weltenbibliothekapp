import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/akten/akten_modell.dart';
import 'package:weltenbibliothek/data/astrology_houses.dart';
import 'package:weltenbibliothek/data/jahresfeste.dart';
import 'package:weltenbibliothek/data/mondknoten.dart';
import 'package:weltenbibliothek/data/raunaechte.dart';
import 'package:weltenbibliothek/data/sternnamen.dart';
import 'package:weltenbibliothek/screens/energie/calculators/haeuser_screen.dart';
import 'package:weltenbibliothek/screens/energie/jahreslauf/jahresfest_screen.dart';
import 'package:weltenbibliothek/screens/energie/jahreslauf/jahreslauf_screen.dart';
import 'package:weltenbibliothek/screens/energie/jahreslauf/raunacht_screen.dart';
import 'package:weltenbibliothek/screens/energie/jahreslauf/raunaechte_screen.dart';
import 'package:weltenbibliothek/screens/energie/jahreslauf/sternnamen_screen.dart';
import 'package:weltenbibliothek/services/jahreslauf.dart';
import 'package:weltenbibliothek/services/natal_astrology_service.dart';
import 'package:weltenbibliothek/services/raunacht_tagebuch.dart';

Future<void> _show(WidgetTester tester, Widget page, {double schrift = 1}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, 9000);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 9000),
        textScaler: TextScaler.linear(schrift),
      ),
      child: page,
    ),
  ));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Inhalt', () {
    test('jede Zählung findet für alle zwölf Abende eine Nacht', () {
      for (final z in RaunachtZaehlung.values) {
        final n = raunaechte(z, 2026);
        expect(n, hasLength(12));
        expect(n.map((e) => e.nacht.id).toSet(), hasLength(12));
        expect(n.map((e) => e.monat.monat).toList(), monatsnamen);
        for (final e in n) {
          expect((e.abend.month, e.abend.day), (e.nacht.monat, e.nacht.tag));
        }
      }
      final ab = raunaechte(RaunachtZaehlung.heiligabend, 2026);
      expect(nachtText(ab.first), '24. auf den 25. Dezember');
      expect(nachtText(ab.last), '4. auf den 5. Januar');
      final weihnacht = raunaechte(RaunachtZaehlung.weihnacht, 2026);
      expect(nachtText(weihnacht.last), '5. auf den 6. Januar');
      final thomas = raunaechte(RaunachtZaehlung.thomas, 2026);
      expect(nachtText(thomas.first), '20. auf den 21. Dezember');
      expect(nachtText(thomas.last), '31. Dezember auf den 1. Januar');
    });

    test('Nächte und Feste sind eindeutig und haben Quellen', () {
      expect(kalendernaechte.map((n) => n.id).toSet(), hasLength(17));
      expect(kalendernaechte.where((n) => n.gross), hasLength(4));
      expect(jahresfeste.map((f) => f.id).toSet(), hasLength(8));
      expect(jahresfeste.map((f) => f.grad).toSet(), hasLength(8));
      final quellen = [
        for (final n in kalendernaechte) ...[
          ...n.quellen,
          if (n.quellen.isEmpty) const AktenQuelle('fehlt', ''),
        ],
        for (final f in jahresfeste) ...f.quellen,
        for (final k in sternkarten) ...k.quellen,
        for (final a in raunachtGeschichte) ...a.quellen,
        ...sternnamenQuellen,
        ...raunachtQuellen,
        ...raunachtRaeuchernQuellen,
        ...jahreskreisQuellen,
      ];
      for (final q in quellen) {
        expect(q.url, startsWith('https://'), reason: q.name);
      }
      for (final f in jahresfeste) {
        expect(f.quellen, isNotEmpty, reason: f.id);
      }
    });

    test('Bilder liegen bereit und nennen Urheber und Lizenz', () {
      final bilder = [
        for (final n in kalendernaechte)
          if (n.bild case final b?) b,
        for (final f in jahresfeste) f.bild,
        for (final k in sternkarten) k.bild,
        mondknotenBild,
        raunachtRaeuchernBild,
      ];
      for (final b in bilder) {
        final datei = File('pages_extra/${b.datei}');
        expect(datei.existsSync(), isTrue, reason: b.datei);
        expect(datei.lengthSync(), lessThan(250 * 1024), reason: b.datei);
        if (b.datei.contains('/ki_')) {
          expect(b.herkunft, startsWith('Nachgestellt mit KI'));
          continue;
        }
        expect(b.url, startsWith('https://commons.wikimedia.org/'));
        expect(b.herkunft, contains('Wikimedia Commons'));
        expect(b.herkunft, matches(RegExp('CC|gemeinfrei|Namensnennung')),
            reason: b.datei);
      }
    });

    test('keine Beleg-Stempel, keine Gedankenstriche, echte Umlaute', () {
      final verboten = RegExp(
          r'\b(belegt|berichtet|Gerücht|Mythos)\b| – | — |!|\b(fuer|ueber|Naechte)\b');
      final texte = [
        raunachtEinleitung, raunachtRaeuchern, jahreskreisGeschichte, //
        sternnamenEinleitung, wochenfolgeText, ferneplanetenText,
        mondknotenErklaerung, astrologyHousesIntro, ...mondknotenThemen,
        for (final z in RaunachtZaehlung.values) z.text,
        for (final a in raunachtGeschichte) a.text,
        for (final n in kalendernaechte) n.brauch,
        for (final m in losmonate) ...[m.gedanke, m.frage, m.uebung],
        for (final f in jahresfeste) ...[
          f.herkunft, f.brauch, f.heute, f.uebung, f.frage, f.kurz, //
        ],
        for (final k in sternkarten) k.text,
        for (final w in wandelsterne) w.tagText,
        for (final h in astrologyHouses) ...[h.text, h.question],
      ];
      for (final t in texte) {
        expect(t.trim(), isNotEmpty);
        expect(verboten.firstMatch(t)?.group(0), isNull, reason: t);
      }
    });
  });

  group('Rechnung', () {
    test('Sonnenpunkte 2026 und 2027 auf eine Viertelstunde genau', () {
      // Reference times from published almanacs, in UTC.
      final soll = {
        (2026, 0): DateTime.utc(2026, 3, 20, 14, 46),
        (2026, 90): DateTime.utc(2026, 6, 21, 8, 24),
        (2026, 180): DateTime.utc(2026, 9, 23, 0, 5),
        (2026, 270): DateTime.utc(2026, 12, 21, 20, 50),
      };
      soll.forEach((k, v) {
        final ist = sonnenpunkt(k.$1, k.$2);
        expect(ist.difference(v).inMinutes.abs(), lessThanOrEqualTo(15),
            reason: '$k $ist');
      });
      expect(sonnenpunkt(2027, 315).month, 2);
      expect(sonnenpunkt(2027, 270).day, 22);
    });

    test('die acht kommenden Feste sind geordnet und alle verschieden', () {
      final feste = kommendeFeste(DateTime(2026, 12, 13));
      expect(feste.map((f) => f.fest.id).toSet(), hasLength(8));
      expect(feste.first.fest.id, 'winter');
      for (var i = 1; i < 8; i++) {
        expect(feste[i].tag.isAfter(feste[i - 1].tag), isTrue);
      }
    });

    test('eine Nacht läuft von Mittag bis Mittag', () {
      const z = RaunachtZaehlung.heiligabend;
      expect(raunachtJetzt(z, DateTime(2026, 12, 24, 11)), isNull);
      expect(raunachtJetzt(z, DateTime(2026, 12, 24, 12))?.nummer, 1);
      expect(raunachtJetzt(z, DateTime(2026, 12, 25, 8))?.nummer, 1);
      expect(raunachtJetzt(z, DateTime(2027, 1, 5, 9))?.nummer, 12);
      expect(raunachtJetzt(z, DateTime(2027, 1, 5, 13)), isNull);
    });

    test('Mondknoten: bekannte Lage und Grenzfall ohne Uhrzeit', () {
      // The mean ascending node stood at 125 degrees, in Leo, on 1 Jan 2000.
      final lon = NatalAstrology.longitudesAtJd(2451545)['north_node']!;
      expect(lon, closeTo(125.04, 0.1));
      expect(knotenZeichen(lon, exact: true), [4]);
      expect(knotenZeichen(30.01, exact: false).toSet(), {0, 1});
      expect(knotenZeichen(0.01, exact: false).toSet(), {0, 11});
      expect(knotenZeichen(15, exact: false), [0]);
      expect(mondknotenThemen, hasLength(12));
    });
  });

  group('Tagebuch', () {
    test('schreiben, lesen, Zählung wechseln, löschen', () async {
      final nacht = raunaechte(RaunachtZaehlung.heiligabend, 2026)[3].nacht;
      const e = RaunachtEintrag(traum: 'Ein „See“', wichtig: 'Ruhe\nund Zeit');
      expect(await RaunachtTagebuch.schreibe(2026, nacht, e), isTrue);
      await RaunachtTagebuch.setZaehlung(RaunachtZaehlung.thomas);
      expect(await RaunachtTagebuch.zaehlung(), RaunachtZaehlung.thomas);
      final gelesen = await RaunachtTagebuch.lies(2026, nacht);
      expect(gelesen.traum, e.traum);
      expect(gelesen.wichtig, e.wichtig);
      expect(await RaunachtTagebuch.jahre(), [2026]);
      expect((await RaunachtTagebuch.saison(2026)).single.$1.id, nacht.id);
      await RaunachtTagebuch.schreibe(2026, nacht, const RaunachtEintrag());
      expect(await RaunachtTagebuch.jahre(), isEmpty);
    });

    test('Erinnerungen nur für Abende, die noch kommen', () {
      const z = RaunachtZaehlung.heiligabend;
      final alle =
          RaunachtErinnerung.termine(z, 18 * 60, DateTime(2026, 12, 13));
      expect(alle, hasLength(12));
      expect(alle.first.$2, DateTime(2026, 12, 24, 18));
      expect(alle.last.$2, DateTime(2027, 1, 4, 18));
      expect(
          RaunachtErinnerung.termine(z, 18 * 60, DateTime(2027, 1, 3, 19)),
          hasLength(1));
      expect(
          RaunachtErinnerung.termine(z, 18 * 60, DateTime(2027, 1, 5)).first.$2,
          DateTime(2027, 12, 24, 18));
    });
  });

  group('Ansichten', () {
    final jetzt = DateTime(2026, 12, 24, 20);
    final nacht = raunaechte(RaunachtZaehlung.heiligabend, 2026);

    for (final schrift in [1.0, 1.3]) {
      testWidgets('alles passt bei 360 px und Schrift $schrift',
          (tester) async {
        final seiten = <Widget>[
          JahreslaufScreen(jetzt: DateTime(2026, 12, 13)),
          JahreslaufScreen(jetzt: jetzt),
          RaunaechteScreen(jetzt: jetzt),
          RaunachtScreen(nacht: nacht.first, saison: 2026),
          RaunachtScreen(nacht: nacht[4], saison: 2026),
          for (final f in jahresfeste)
            JahresfestScreen(fest: f, tag: festtag(f, 2027)),
          const SternnamenScreen(),
          const HaeuserScreen(planetHouses: {'sun': 1, 'moon': 12}),
          const RaunachtRueckblickScreen(saison: 2026),
        ];
        for (final s in seiten) {
          await _show(tester, s, schrift: schrift);
          expect(tester.takeException(), isNull, reason: '${s.runtimeType}');
          await tester.pumpWidget(const SizedBox());
        }
      });
    }

    testWidgets('der letzte Text bleibt auch beim schnellen Verlassen',
        (tester) async {
      await _show(tester, RaunachtScreen(nacht: nacht.first, saison: 2026));
      await tester.enterText(find.byType(TextField).first, 'Danke');
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      final e = await RaunachtTagebuch.lies(2026, nacht.first.nacht);
      expect(e.wichtig, 'Danke');
    });

    testWidgets('andere Zählung ändert die Liste', (tester) async {
      await _show(tester, RaunaechteScreen(jetzt: jetzt));
      expect(find.text('Die Thomasnacht'), findsNothing);
      await tester.tap(find.text('Ab der Thomasnacht'));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(find.text('Die Thomasnacht'), findsOneWidget);
      expect(await RaunachtTagebuch.zaehlung(), RaunachtZaehlung.thomas);
    });
  });
}
