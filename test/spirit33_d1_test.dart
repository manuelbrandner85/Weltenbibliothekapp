// Package D1 of the 33 Spirit suggestions: themes per system, the whole
// picture, Human Design charts from both stores, today's Maya day, the star
// of the year, the next vedic period, the chakra history and the even-ness
// of the chakras.

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/models/energie_profile.dart';
import 'package:weltenbibliothek/services/chakra_verlauf.dart';
import 'package:weltenbibliothek/services/hd_karten.dart';
import 'package:weltenbibliothek/services/maya_kalender.dart';
import 'package:weltenbibliothek/services/selbst_ergebnisse.dart';
import 'package:weltenbibliothek/services/spirit_calculations/chakra_engine.dart';
import 'package:weltenbibliothek/services/spirit_gesamtbild.dart';
import 'package:weltenbibliothek/services/spirit_muster.dart';
import 'package:weltenbibliothek/services/vedisch.dart';
import 'package:weltenbibliothek/services/weltzeichen_alltag.dart';

void main() {
  group('themes per system', () {
    test('numbers keep numerology themes only in numerology tools', () {
      expect(themaFuerSystem('Numerologie', 'Lebenszahl', '5'), 'Freiheit');
      expect(themaFuerSystem('Lo-Shu-Quadrat', 'Zahl', '4'), 'Ordnung');
    });

    test('Maya, Feng Shui and Human Design get their own themes', () {
      expect(themaFuerSystem('Maya und Baumkreis', 'Maya-Tag', '4 Ahau'),
          mayaThemen[mayaTage.indexOf('Ahau')]);
      expect(
          themaFuerSystem('Maya und Baumkreis', 'Lange Zählung', '13.0.0'), '');
      expect(themaFuerSystem('Feng Shui', 'Jahresstern', '1'), sternThemen[0]);
      expect(themaFuerSystem('Feng Shui', 'Kua-Zahl', '8'), '');
      expect(themaFuerSystem('Human Design', 'Typ', 'Projektor'), 'Verbindung');
      expect(themaFuerSystem('Human Design', 'Typ', 'generator'), 'Kraft');
      expect(themaFuerSystem('Human Design', 'Profil', '1/3'), '');
      expect(
          themaFuerSystem(
              'Chinesisches Horoskop', 'Tagesmeister', 'Feuer (Yang)'),
          'Ausdruck');
      expect(themaFuerSystem('Vedisches Horoskop', 'Lebensphase', 'Saturn'),
          'Aufbau');
      expect(themaFuerSystem('Ayurveda-Typ', 'Typ', 'Pitta'), 'Kraft');
      expect(themaFuerSystem('Aura-Quiz', 'Farbe', 'Indigo'), 'Eingebung');
    });

    test('old entries with a number theme are corrected when shown', () {
      final alt = MusterEintrag(
        tool: 'Maya und Baumkreis',
        label: 'Maya-Tag',
        wert: '4 Ahau',
        // What the old version stored: the 4 as a number.
        thema: themaFuer('4 Ahau'),
        am: DateTime(2026, 12, 1),
      );
      expect(musterThemaVon(alt), mayaThemen[19]);
      final themen = musterAuswerten([alt]);
      expect(themen.single.thema, mayaThemen[19]);
    });
  });

  group('whole picture', () {
    GesamtQuelle q(String system, String thema) => GesamtQuelle(
        system: system, label: 'x', wert: 'y', thema: thema, warum: '');

    test('counts themes and lists where they come from', () {
      final t = themenZaehlen([
        q('Numerologie', 'Freiheit'),
        q('Maya', 'Wandel'),
        q('Ayurveda', 'Freiheit'),
        q('Feng Shui', ''),
        q('Human Design', 'Freiheit'),
        q('Aura', 'Wandel'),
      ]);
      expect(t.first.thema, 'Freiheit');
      expect(t.first.anzahl, 3);
      expect([for (final x in t.first.quellen) x.system],
          ['Numerologie', 'Ayurveda', 'Human Design']);
      expect(t[1].thema, 'Wandel');
      expect(t.length, 2, reason: 'values without a theme are not counted');
      expect(themaSatz(t.first), startsWith('Freiheit taucht bei dir dreimal'));
      expect(malWort(5), 'fünfmal');
      expect(malWort(14), '14-mal');
    });

    test('birth data and answers give real sources only', () {
      final p = EnergieProfile(
        username: 'test',
        firstName: 'Maria',
        lastName: 'Muster',
        birthDate: DateTime(1990, 6, 15),
        birthPlace: 'Berlin',
        birthTime: '12:30',
        birthLatitude: 52.52,
        birthLongitude: 13.405,
      );
      final quellen = gesamtQuellen(GesamtEingaben(
        jetzt: DateTime(2026, 12, 20, 15),
        profil: p,
        aura: AuraErgebnis(const ['Blau', 'Grün'], DateTime(2026, 12)),
      ));
      final systeme = {for (final x in quellen) x.system};
      expect(
          systeme,
          containsAll([
            'Numerologie',
            'Geburtshoroskop',
            'Ba Zi',
            'Maya',
            'Feng Shui',
            'Vedisch',
            'Human Design',
            'Aura',
          ]));
      // Two colours level: shown, but not counted.
      expect(quellen.firstWhere((x) => x.system == 'Aura').thema, '');
      final maya = quellen.firstWhere((x) => x.system == 'Maya');
      expect(maya.wert, mayaTag(DateTime.utc(1990, 6, 15, 12, 30)).name);
      for (final x in quellen) {
        expect(x.wert, isNotEmpty, reason: x.label);
      }
    });

    test('without a birth time nothing that needs it is counted', () {
      final p = EnergieProfile(
        username: 'test',
        firstName: 'Tom',
        lastName: '',
        birthDate: DateTime(2000, 2, 4),
        birthPlace: '',
        birthTimeUnknown: true,
      );
      final quellen =
          gesamtQuellen(GesamtEingaben(jetzt: DateTime(2026, 12), profil: p));
      final systeme = {for (final x in quellen) x.system};
      expect(systeme.contains('Vedisch'), isFalse);
      expect(systeme.contains('Human Design'), isFalse);
      expect(quellen.any((x) => x.label == 'Aszendent'), isFalse);
    });
  });

  group('Human Design charts from both stores', () {
    final karte = {
      'id': 'k1',
      'label': 'Ich',
      'birth_date': '1990-06-15',
      'type': 'generator',
      'profile': '2/4',
      'authority': 'sacral',
      'computed_at': '2026-12-01T10:00:00Z',
    };
    Map<String, dynamic> deutung(String id, String type, String at) => {
          'id': id,
          'tool': 'human_design',
          'summary': '🌀 x',
          'created_at': at,
          'result': {
            'birth_date': '1990-06-15T12:30:00.000',
            'type': type,
            'authority': 'sacral',
            'strategy': 'respond',
            'profile': '2/4',
            'defined_centers': ['sacral'],
            'defined_gates': [5, 15],
          },
        };

    test('reads both, newest first, without doubles', () {
      final alle = hdKartenZusammen([
        karte
      ], [
        deutung('d1', 'generator', '2026-11-01T10:00:00Z'), // same chart
        deutung('d2', 'projector', '2026-12-10T10:00:00Z'),
        {'id': 'x', 'tool': 'tarot', 'result': {}},
      ]);
      expect([for (final k in alle) k['id']], ['d2', 'k1']);
      expect(alle.first['_quelle'], hdQuelleDeutungen);
      expect(alle.last['_quelle'], hdQuelleKarten);
      expect(alle.first['birth_date'], '1990-06-15');
      expect(alle.first['birth_time'], '12:30:00');
      expect((alle.first['defined_gates'] as List).cast<int>(), [5, 15]);
    });

    test('a reading without a known time shows no time', () {
      final d = deutung('d3', 'generator', '2026-12-10T10:00:00Z');
      (d['result'] as Map)['birth_time_unknown'] = true;
      expect(hdKarteAusDeutung(d)!['birth_time'], isNull);
      expect(hdKarteAusDeutung({'tool': 'human_design', 'result': {}}), isNull);
    });
  });

  group('today next to your own sign', () {
    test('Maya day: same day, next day, days until it comes back', () {
      final g = DateTime(2012, 12, 21);
      expect(mayaTag(DateTime.utc(2012, 12, 21)).name, '4 Ahau');
      final same = mayaVergleich(g, DateTime(2013, 9, 7)); // 260 days later
      expect(same.gleicherTag, isTrue);
      expect(same.tageBis, 0);
      final next = mayaVergleich(g, DateTime(2012, 12, 22, 18));
      expect(next.heute.name, '5 Imix');
      expect(next.tageBis, 259);
      expect(next.gleichesZeichen, isFalse);
      final sign = mayaVergleich(g, DateTime(2013, 1, 10)); // 20 days later
      expect(sign.gleichesZeichen, isTrue);
      expect(sign.gleicherTon, isFalse);
      expect(sign.tageBis, 240);
    });

    test('Feng Shui: star of 2026 and where yours stands', () {
      final j = jahresSternVergleich(1, DateTime.utc(2026, 12, 20));
      expect(j.jahr, 2026);
      expect(j.jahresStern, 1);
      expect(j.haus, 5);
      expect(j.inDerMitte, isTrue);
      expect(j.bezug, ElementBezug.gleich);
      final f = jahresSternVergleich(9, DateTime.utc(2026, 12, 20));
      expect(f.haus, 4);
      expect(f.bezug, ElementBezug.bremstDich, reason: 'Wasser bremst Feuer');
      // Before about 4 February the old solar year still counts.
      expect(jahresSternVergleich(1, DateTime.utc(2026, 1, 20)).jahr, 2025);
      expect(hausImJahr(5, 5), 5);
      expect(elementBezug('Holz', 'Feuer'), ElementBezug.naehrtDich);
      expect(elementBezug('Feuer', 'Holz'), ElementBezug.duNaehrst);
      expect(elementBezug('Metall', 'Holz'), ElementBezug.bremstDich);
    });

    test('vedic: the next period starts where this one ends', () {
      final birth = DateTime.utc(1990, 6, 15, 10, 30);
      final now = DateTime.utc(2026, 12, 20);
      final n = naechstePhase(birth, now);
      expect(n.jetzt, isNotNull);
      expect(n.jetzt!.enthaelt(now), isTrue);
      expect(n.naechste!.von, n.jetzt!.bis);
      expect(n.teilJetzt!.enthaelt(now), isTrue);
      expect(n.teilNaechste!.von.isAfter(now), isTrue);
      final alle = lebensphasen(birth);
      expect(alle.any((p) => p.von == n.jetzt!.von), isTrue);
    });
  });

  group('chakras', () {
    test('even-ness in words from the real gap', () {
      final g = ChakraEngine.gleichmass(
          {1: 40, 2: 60, 3: 55, 4: 90, 5: 70, 6: 65, 7: 50})!;
      expect(g.staerkstes, 4);
      expect(g.schwaechstes, 1);
      expect(g.abstand, 50);
      expect(g.wort, 'ungleich verteilt');
      expect(ChakraEngine.gleichmass({})?.wort, isNull);
      expect(ChakraEngine.gleichmassAus({'1': 80, '2': 90})!.wort,
          'sehr gleichmäßig');
    });

    test('one history from scans, daily values and journal', () {
      final v = chakraVerlaufAus(
        scans: [
          chakraScanRoh(
              [0.5, 0.6, 0.7, 0.8, 0.4, 0.6, 0.5], DateTime(2026, 12, 3, 9)),
        ],
        tageswerte: [
          {
            'date': '2026-12-02',
            'scores': {'1': 60, '2': 60},
            'overallBalance': 55,
            'timestamp': '2026-12-02T20:00:00.000',
          },
        ],
        tagebuch: [
          {
            'date': '2026-12-04T08:00:00.000',
            'note': 'Ruhig geschlafen',
            'chakraScores': <String, int>{},
          },
          {'date': '2026-12-05T08:00:00.000', 'note': ''},
        ],
      );
      expect([
        for (final e in v) e.quelle
      ], [
        ChakraQuelle.tagebuch,
        ChakraQuelle.scan,
        ChakraQuelle.tageswert,
      ]);
      expect(v.first.notiz, 'Ruhig geschlafen');
      expect(v[1].werte[4], 80);
      expect(v.last.gleichmass!.wort, 'sehr gleichmäßig');
    });
  });
}
