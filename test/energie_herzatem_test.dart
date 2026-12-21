import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/services/energie/herzatem_puls.dart';
import 'package:weltenbibliothek/services/energie/herzatem_uebung.dart';

/// A chest with a heart in it, as an acceleration sensor would feel it.
class _Brust {
  _Brust(double? puls,
      {double staerke = 0.08,
      double rauschen = 0.006,
      double dauer = 32,
      double rate = 100,
      int saat = 1}) {
    final zufall = math.Random(saat);
    double normal() {
      final u = 1 - zufall.nextDouble();
      return math.sqrt(-2 * math.log(u)) *
          math.cos(2 * math.pi * zufall.nextDouble());
    }

    final schlaege = <double>[];
    if (puls != null) {
      for (var t = 0.3; t < dauer; t += 60 / puls * (1 + 0.02 * normal())) {
        schlaege.add(t);
      }
    }
    for (var i = 0; i < dauer * rate; i++) {
      final t = i / rate;
      var a = 0.0;
      for (final s in schlaege) {
        final x = t - s;
        if (x >= 0 && x < 0.2) {
          a += math.exp(-x / 0.04) * math.sin(2 * math.pi * 12 * x);
        }
        final y = x - 0.3;
        if (y >= 0 && y < 0.2) {
          a += 0.5 * math.exp(-y / 0.04) * math.sin(2 * math.pi * 15 * y);
        }
      }
      zeiten.add(t);
      achsen[0].add(0.2 + rauschen * normal());
      achsen[1].add(0.1 + 0.2 * staerke * a + rauschen * normal());
      achsen[2].add(9.81 +
          staerke * a +
          0.05 * math.sin(2 * math.pi * 0.25 * t) +
          rauschen * normal());
    }
  }

  final zeiten = <double>[];
  final achsen = [<double>[], <double>[], <double>[]];

  PulsErgebnis get ergebnis => pulsAusBewegung(zeiten, achsen);
}

void main() {
  group('pulse from the chest', () {
    for (final puls in [48.0, 60.0, 72.0, 85.0, 110.0, 140.0, 170.0]) {
      test('finds $puls beats', () {
        final e = _Brust(puls).ergebnis;
        expect(e.grund, PulsGrund.ok);
        expect(e.schlaege, closeTo(puls, 3));
      });
    }

    test('works with a slower sensor', () {
      final e = _Brust(72, rate: 50).ergebnis;
      expect(e.grund, PulsGrund.ok);
      expect(e.schlaege, closeTo(72, 3));
    });

    test('noise never becomes a number', () {
      for (final r in [0.0001, 0.003, 0.01, 0.05]) {
        for (var saat = 0; saat < 25; saat++) {
          final e = _Brust(null, rauschen: r, saat: saat).ergebnis;
          expect(e.schlaege, isNull, reason: '$r, $saat');
          expect(e.grund, isNot(PulsGrund.ok));
        }
      }
    });

    test('a weak signal is refused or right, never wrong', () {
      for (var saat = 0; saat < 12; saat++) {
        final e = _Brust(72, rauschen: 0.02, saat: saat).ergebnis;
        if (e.schlaege case final int s) expect(s, closeTo(72, 5));
      }
    });

    test('says why it could not measure', () {
      expect(pulsAusBewegung([], [[], [], []]).grund, PulsGrund.zuKurz);
      expect(_Brust(72, dauer: 12).ergebnis.grund, PulsGrund.zuKurz);
      expect(_Brust(72, rate: 20).ergebnis.grund, PulsGrund.zuLangsam);
      expect(_Brust(72, rauschen: 2).ergebnis.grund, PulsGrund.zuUnruhig);
      expect(_Brust(null, rauschen: 0.0001).ergebnis.grund, PulsGrund.zuStill);
    });
  });

  group('tapping along', () {
    test('steady taps', () {
      final e = pulsAusTippen([
        for (var i = 0; i < 16; i++) i * 800 + (i.isEven ? 30 : 0),
      ]);
      expect(e.schlaege, closeTo(75, 1));
    });

    test('wild or few taps give no number', () {
      final z = math.Random(4);
      var t = 0;
      expect(
          pulsAusTippen([
            for (var i = 0; i < 20; i++) t += 250 + z.nextInt(1600),
          ]).schlaege,
          isNull);
      expect(pulsAusTippen([0, 800, 1600]).schlaege, isNull);
    });
  });

  test('rhythm of the breath', () {
    final a = atemStand(Duration.zero, 6, 0.5);
    expect(a.ein, isTrue);
    expect(a.fuelle, 0);
    final b = atemStand(const Duration(milliseconds: 7500), 6, 0.5);
    expect(b.ein, isFalse);
    expect(b.fuelle, closeTo(0.5, 1e-9));
    final c = atemStand(const Duration(seconds: 21), 6, 0.4);
    expect(c.zug, 2);
    expect(c.anteil, closeTo(0.25, 1e-9));
    expect(sekundenText(5), '5');
    expect(sekundenText(60 / 7 / 2), '4,3');
  });

  group('history', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    HerzatemEintrag eintrag(int tag, {int? vor, int? nach}) => HerzatemEintrag(
          zeit: DateTime(2026, 12, tag, 8),
          minuten: 5,
          proMinute: 6,
          vorher: vor,
          nachher: nach,
          artVorher: vor == null ? null : PulsArt.brust,
        );

    test('keeps, sorts and deletes', () async {
      await HerzatemSpeicher.dazu(eintrag(1, vor: 74, nach: 66));
      await HerzatemSpeicher.dazu(eintrag(3));
      var alle = await HerzatemSpeicher.laden();
      expect([for (final e in alle) e.zeit.day], [3, 1]);
      expect(alle.last.aenderung, -8);
      expect(alle.last.artVorher, PulsArt.brust);
      alle = await HerzatemSpeicher.weg(alle.first);
      expect(alle.length, 1);
      expect((await HerzatemSpeicher.laden()).length, 1);
    });

    test('damaged entries are left out', () {
      expect(HerzatemSpeicher.lesen('kaputt'), isEmpty);
      expect(HerzatemSpeicher.lesen('{}'), isEmpty);
      expect(HerzatemSpeicher.lesen('[{"zeit":"x"},3]'), isEmpty);
    });

    test('words fit the numbers', () {
      expect(
          herzatemDeutung(eintrag(1, vor: 74, nach: 66)), contains('herunter'));
      expect(herzatemDeutung(eintrag(1, vor: 70, nach: 71)),
          contains('fast gleich'));
      expect(herzatemDeutung(eintrag(1, vor: 70, nach: 80)),
          contains('etwas höher'));
      expect(herzatemDeutung(eintrag(1)), contains('keinen Vergleich'));
    });
  });
}
