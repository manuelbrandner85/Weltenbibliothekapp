import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/pilgerweg_modell.dart';
import 'package:weltenbibliothek/data/energie/pilgerweg_wege.dart';
import 'package:weltenbibliothek/services/energie/ortslinien_rechnung.dart'
    show entfernungKm;
import 'package:weltenbibliothek/services/energie/pilgerweg_stand.dart';
import 'package:weltenbibliothek/services/energie/pilgerweg_zaehler.dart';

/// A made-up walk: steps per second, strength in m/s², seconds, sensor rate.
/// Returns the true number of steps.
double _gang(Schrittzaehler z, double takt, double stark, int sekunden,
    double hz,
    {double ab = 0}) {
  final r = math.Random(7);
  var phase = 0.0;
  for (var i = 0; i < sekunden * hz; i++) {
    final t = i / hz;
    phase += takt / hz * (1 + 0.04 * math.sin(t));
    final m = 9.81 +
        stark * math.sin(2 * math.pi * phase) +
        stark * 0.35 * math.sin(4 * math.pi * phase + 0.8) +
        stark * 0.25 * math.sin(math.pi * phase) +
        (r.nextDouble() - 0.5) * 1.2;
    // Held at an angle, as in a pocket.
    z.messung(ab + t, m * 0.48, m * 0.6, m * 0.64);
  }
  return phase;
}

void main() {
  group('Schrittzaehler', () {
    test('counts steady walks within five percent', () {
      for (final takt in [1.4, 1.8, 2.1]) {
        for (final stark in [1.8, 2.5, 5.0]) {
          for (final hz in [50.0, 100.0]) {
            final z = Schrittzaehler();
            final wahr = _gang(z, takt, stark, 120, hz);
            expect(z.schritte, closeTo(wahr, wahr * 0.05),
                reason: 'takt $takt, stark $stark, $hz Hz');
          }
        }
      }
    });

    test('lying still, single knocks and shaking do not count', () {
      final r = math.Random(3);
      final ruhig = Schrittzaehler();
      final stoesse = Schrittzaehler();
      final wild = Schrittzaehler();
      var naechster = 0.0;
      final zeiten = <double>[
        for (var i = 0; i < 70; i++) naechster += 0.3 + r.nextDouble() * 2.7,
      ];
      for (var i = 0; i < 6000; i++) {
        final t = i / 50;
        final rausch = (r.nextDouble() - 0.5) * 0.5;
        ruhig.messung(t, 0, 0, 9.81 + rausch);
        stoesse.messung(
            t, 0, 0, 9.81 + rausch + 4 * math.exp(-(t % 7.3) * 6));
        var m = 9.81 + rausch;
        for (final e in zeiten) {
          if ((e - t).abs() < 0.5) m += 4 * math.exp(-math.pow((t - e) / 0.08, 2));
        }
        wild.messung(t, 0, 0, m);
      }
      expect(ruhig.schritte, 0);
      expect(stoesse.schritte, 0);
      expect(wild.schritte, lessThan(4));
    });

    test('a gap in the readings starts a new run without inventing steps', () {
      final z = Schrittzaehler();
      final a = _gang(z, 1.8, 2.5, 30, 50);
      final vorher = z.schritte;
      final b = _gang(z, 1.8, 2.5, 30, 50, ab: 600);
      expect(vorher, closeTo(a, 4));
      expect(z.schritte, closeTo(a + b, 8));
    });
  });

  group('Streckenzaehler', () {
    // One degree of latitude is about 111.2 km.
    const grad = 1 / 111195;

    test('adds a walk, not the trembling on the spot', () {
      final s = Streckenzaehler();
      for (var i = 0; i <= 100; i++) {
        s.ort(i * 8.0, 50 + i * 10 * grad, 8, 6);
      }
      expect(s.meter, closeTo(1000, 5));
      final r = math.Random(1);
      for (var i = 0; i < 200; i++) {
        s.ort(800.0 + i, 50 + (1000 + (r.nextDouble() - 0.5) * 8) * grad, 8,
            10);
      }
      expect(s.meter, closeTo(1000, 5));
    });

    test('leaves out rides and inexact places', () {
      final s = Streckenzaehler()..ort(0, 50, 8, 5);
      expect(s.ort(10, 50 + 200 * grad, 8, 5), isFalse);
      expect(s.zuSchnell, isTrue);
      expect(s.meter, 0);
      expect(s.ort(20, 50 + 220 * grad, 8, 80), isFalse);
      expect(s.ort(20, 50 + 215 * grad, 8, 5), isTrue);
      expect(s.zuSchnell, isFalse);
      expect(s.meter, closeTo(15, 1));
    });
  });

  group('ways', () {
    test('lines, stations, sources and pictures are complete', () {
      expect([for (final w in pilgerWege) w.id],
          ['camino', 'francigena', 'olav', 'shikoku', 'kailash']);
      for (final w in pilgerWege) {
        final p = w.punkte;
        expect(p.first.km, 0);
        expect(p.last.km, closeTo(w.km, 0.2), reason: w.name);
        for (var i = 1; i < p.length; i++) {
          expect(p[i].km, greaterThanOrEqualTo(p[i - 1].km));
          // The way is never shorter than the straight line.
          expect(
              entfernungKm(p[i - 1].lat, p[i - 1].lng, p[i].lat, p[i].lng),
              lessThan(p[i].km - p[i - 1].km + 0.6));
        }
        expect(w.stationen.first.km, 0);
        expect(w.stationen.last.km, w.km);
        expect(w.stationen.any((s) => s.bild != null), isTrue);
        var vorher = -1.0;
        for (final s in w.stationen) {
          expect(s.km, greaterThan(vorher), reason: s.name);
          vorher = s.km;
          final hier = w.bei(s.km);
          expect(entfernungKm(hier.lat, hier.lng, s.lat, s.lng), lessThan(1.2),
              reason: s.name);
          expect(s.quelle.split(' | ').last, startsWith('https://'));
          expect(s.text.length, greaterThan(80), reason: s.name);
          final b = s.bild;
          if (b == null) continue;
          expect(File('pages_extra/${b.datei}').existsSync(), isTrue);
          expect(b.url, startsWith('https://commons.wikimedia.org/'));
          expect(b.herkunft, contains('Wikimedia Commons'));
          expect(b.herkunft, isNot(contains('Unbekannt')));
        }
        for (final q in w.quellen) {
          expect(q.split(' | ').last, startsWith('https://'));
        }
      }
    });

    test('position between two points', () {
      const w = PilgerWeg(
        id: 'probe',
        name: '',
        unter: '',
        land: '',
        kurz: '',
        geschichte: '',
        km: 20,
        runde: false,
        quellen: [],
        stationen: [
          PilgerStation('A', 0, 0, 0, '', ''),
          PilgerStation('B', 12, 0, 0, '', ''),
          PilgerStation('C', 20, 0, 0, '', ''),
        ],
        linie: '0,0,0 10,0,10 10,20,20',
      );
      expect(w.bei(5).lat, 5);
      expect(w.bei(15).lng, 10);
      expect(w.bei(99).lng, 20);
      expect(w.bis(15).length, 3);
      expect(w.naechste(0)?.name, 'B');
      expect(w.naechste(12)?.name, 'C');
      expect(w.naechste(20), isNull);
    });
  });

  group('PilgerStand', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('kilometres, stamps and a new round', () async {
      final kora = pilgerWege.last;
      final s = PilgerStand(aktiv: kora.id);
      expect(s.erreicht(kora.id, kora.stationen.first), isNull);
      s
        ..dazu(kora.id,
            PilgerEintrag(DateTime(2026, 5, 1), 19000, PilgerArt.standort))
        ..dazu(kora.id,
            PilgerEintrag(DateTime(2026, 5, 3), 6700, PilgerArt.schritte));
      expect(s.km(kora.id), closeTo(25.7, 1e-9));
      expect(s.erreicht(kora.id, kora.stationen[0]), DateTime(2026, 5, 1));
      expect(s.erreicht(kora.id, kora.stationen[1]), DateTime(2026, 5, 3));
      expect(s.erreicht(kora.id, kora.stationen.last), isNull);
      await s.sichern();
      final neu = await PilgerStand.laden();
      expect(neu.aktiv, 'kailash');
      expect(neu.km(kora.id), closeTo(25.7, 1e-9));
      expect(neu.wege[kora.id]!.first.art, PilgerArt.standort);
      neu.neueRunde(kora.id, DateTime(2026, 6, 1));
      await neu.sichern();
      final dritte = await PilgerStand.laden();
      expect(dritte.km(kora.id), 0);
      expect(dritte.ziele[kora.id], [DateTime(2026, 6, 1)]);
    });

    test('steps typed in for the day never count twice', () {
      final heute = DateTime(2026, 5, 1, 20);
      final s = PilgerStand();
      expect(s.fehltHeute(10000, heute), 7000);
      s.dazu(
          'camino',
          PilgerEintrag(
              DateTime(2026, 5, 1, 9), 2100, PilgerArt.schritte));
      s.dazu('olav',
          PilgerEintrag(DateTime(2026, 4, 30), 5000, PilgerArt.hand));
      expect(s.fehltHeute(10000, heute), 4900);
      expect(s.fehltHeute(2000, heute), 0);
    });

    test('damaged data does not break the page', () {
      final s = PilgerStand.ausJson({
        'aktiv': 3,
        'schritt': 900,
        'wege': {
          'olav': [
            {'zeit': 'x', 'm': 5},
            {'zeit': '2026-05-01', 'm': 5, 'art': 'neu'},
          ],
          'camino': 'nein',
        },
      });
      expect(s.aktiv, isNull);
      expect(s.schrittCm, 110);
      expect(s.wege['olav']!.single.art, PilgerArt.hand);
      expect(s.km('camino'), 0);
      expect(PilgerStand.ausJson(null).km('olav'), 0);
    });

    test('distances in words', () {
      expect(pilgerStrecke(0.85), '850 Meter');
      expect(pilgerStrecke(12.44), '12,4 Kilometer');
    });
  });
}
