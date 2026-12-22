// Package B (stars and moon): constellations after Maria Thun, the two
// houses of the year, the aspect list, the biorhythm change days and the
// German grammar of the signs.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/energie/jahreshoroskop_screen.dart';
import 'package:weltenbibliothek/services/natal_astrology_service.dart';
import 'package:weltenbibliothek/services/spirit_calculations/sterne_mond.dart';
import 'package:weltenbibliothek/services/spirit_people.dart';
import 'package:weltenbibliothek/widgets/energie/geburt_seite.dart';

GeburtDaten _person(DateTime birth, {bool full = false}) => GeburtDaten(
      istIch: full,
      person: SpiritPerson(
        id: full ? 'me' : 'x',
        firstName: full ? 'Maria' : 'Tom',
        birthDate: birth,
        hour: full ? 12 : null,
        minute: full ? 30 : null,
        place: full ? 'Berlin' : '',
        latitude: full ? 52.52 : null,
        longitude: full ? 13.405 : null,
      ),
    );

void main() {
  final now = DateTime(2026, 12, 20, 15);

  group('Maria Thun with real constellations', () {
    test('ayanamsa is about 24.2 degrees in 2026', () {
      expect(ayanamsa(DateTime.utc(2026)), closeTo(24.22, 0.05));
    });

    test('0 degrees tropical is in front of Pisces, a leaf day', () {
      final t = thunTag(0, DateTime.utc(2026, 6));
      expect(t.sternbild, 11);
      expect(t.sternbildName, 'Fische');
      expect(t.typ, 'Blatt-Tag');
      expect(t.andersAlsZeichen, isTrue);
    });

    test('45 degrees (sign Taurus) is in front of Aries, a fruit day', () {
      final t = thunTag(45, DateTime.utc(2026, 6));
      expect(t.zeichen, 1);
      expect(t.sternbild, 0);
      expect(t.typ, 'Frucht-Tag');
      expect(t.rechenweg, contains('Lahiri'));
    });

    test('constellations are unequal: Virgo is wider than Cancer', () {
      final jungfrau = thunGrenzenJ2000[6] - thunGrenzenJ2000[5];
      final krebs = thunGrenzenJ2000[4] - thunGrenzenJ2000[3];
      expect(jungfrau, greaterThan(krebs));
    });
  });

  group('two houses of the year', () {
    test('without birth time no house of the sun', () {
      final d = _person(DateTime(2000, 2, 4));
      final h = jahrHaeuser(
        geburtstag: d.person.birthDate,
        geburtUtc: d.utc,
        jetzt: now,
        zeitBekannt: d.zeitBekannt,
        latitude: d.person.latitude,
        longitude: d.person.longitude,
      );
      expect(h.sonnenhaus, isNull);
      expect(h.profektion, 3);
      expect(h.vergleich, contains('kein Haus'));
    });

    test('with time and place both houses, without contradiction', () {
      final d = _person(DateTime(1990, 6, 15), full: true);
      final h = jahrHaeuser(
        geburtstag: d.person.birthDate,
        geburtUtc: d.utc,
        jetzt: now,
        zeitBekannt: d.zeitBekannt,
        latitude: d.person.latitude,
        longitude: d.person.longitude,
      );
      expect(h.sonnenhaus, 12);
      expect(h.profektion, 1);
      expect(h.gleich, isFalse);
      expect(h.vergleich, contains('nicht widersprechen'));
    });
  });

  group('aspects', () {
    const planeten = {
      'sun': PlanetPosition(0, 0, 0),
      'moon': PlanetPosition(4, 2, 122),
      'mars': PlanetPosition(3, 2.5, 92.5),
      'venus': PlanetPosition(5, 29, 179),
    };

    test('found with orb, closest first', () {
      final list = geburtsAspekte(planeten);
      expect([
        for (final a in list) a.art.name
      ], [
        'Opposition',
        'Trigon',
        'Quadrat',
        'Sextil',
        'Quadrat',
      ]);
      expect(list.first.orbis, closeTo(1, 1e-9));
      expect(list.first.titel, 'Sonne – Opposition – Venus');
      expect([
        for (final a in list) a.orbis
      ], [
        closeTo(1, 1e-9),
        closeTo(2, 1e-9),
        closeTo(2.5, 1e-9),
        closeTo(3, 1e-9),
        closeTo(3.5, 1e-9),
      ]);
    });

    test('moon aspects are uncertain without birth time', () {
      final list = geburtsAspekte(planeten, zeitBekannt: false);
      for (final a in list) {
        expect(a.unsicher, a.a == 'moon' || a.b == 'moon');
      }
    });

    test('no aspect outside the orb', () {
      expect(aspektZwischen(0, 29.5), isNull);
      expect(aspektZwischen(356, 3)?.name, 'Konjunktion');
      expect(aspektZwischen(10, 196)?.name, 'Opposition');
    });

    test('meaning is plain German', () {
      final quadrat = geburtsAspekte(planeten)
          .firstWhere((a) => a.a == 'sun' && a.b == 'mars');
      expect(
          quadrat.bedeutung,
          'Zwischen deinem Wesenskern und deinem Mut und deiner Tatkraft '
          'gibt es Reibung. Daraus kann Antrieb werden.');
    });
  });

  group('biorhythm change days', () {
    test('the days of the three classic waves', () {
      final geburt = DateTime(2000);
      final list = wechseltage(geburt, geburt);
      expect([for (final w in list) w.tag.day], [13, 15, 18, 24, 29]);
      expect([for (final w in list) w.perioden.single], [23, 28, 33, 23, 28]);
    });

    test('two waves on one day are a double change day', () {
      final list = wechseltage(DateTime(2000), DateTime(2000, 6, 30), tage: 1);
      expect(list.single.tag, DateTime(2000, 7));
      expect(list.single.perioden, [28, 33]);
      expect(list.single.doppelt, isTrue);
    });
  });

  test('grammar of the signs', () {
    expect(imZeichen(6), 'in der Waage');
    expect(imZeichen(4), 'im Löwen');
    expect(imZeichen(11), 'in den Fischen');
    expect(imZeichenName('Zwillinge ♊'), 'in den Zwillingen');
    expect(imZeichenName('Jungfrau'), 'in der Jungfrau');
    expect(transitSchritt(const []), isNull);
  });

  group('yearly horoscope screen', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    Future<void> show(WidgetTester tester, Widget screen) async {
      tester.view.physicalSize = const Size(360, 9000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester
          .pumpWidget(MaterialApp(theme: ThemeData.dark(), home: screen));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
    }

    Finder has(String text) => find.textContaining(text, findRichText: true);

    testWidgets('without time: no house of the sun, the reason is named',
        (tester) async {
      await show(
          tester,
          JahreshoroskopScreen(
              daten: _person(DateTime(2000, 2, 4)), jetzt: now));
      expect(has('Darum nennen wir dafür kein Haus'), findsOneWidget);
      expect(has('Hier scheint dein Jahr'), findsNothing);
    });

    testWidgets('tab lord of the year with the sky of today', (tester) async {
      await show(
          tester,
          JahreshoroskopScreen(
              daten: _person(DateTime(1990, 6, 15), full: true), jetzt: now));
      expect(has('(jetzt)'), findsNothing);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Jahresherrscher'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(has('(jetzt)'), findsOneWidget);
      expect(has('Wo dein Jahresherrscher gerade steht'), findsOneWidget);
      expect(has('Merkur'), findsWidgets);
    });
  });
}
