// Paket E: Praxis, Stimmung, Übungs-Player, Erdung, Atem, Mantras, Töne.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/atem_tabellen.dart';
import 'package:weltenbibliothek/data/erdung_schritte.dart';
import 'package:weltenbibliothek/data/mantras_extended.dart';
import 'package:weltenbibliothek/data/meditation_zeiten.dart';
import 'package:weltenbibliothek/models/frequency_preset.dart';
import 'package:weltenbibliothek/screens/energie/wim_hof_screen.dart';
import 'package:weltenbibliothek/services/mantra_serie.dart';
import 'package:weltenbibliothek/services/spirit_praxis.dart';
import 'package:weltenbibliothek/widgets/spirit/uebung_player.dart';

PraxisEintrag _e(DateTime wann,
        {int min = 10, int? v, int? n, String w = 'Meditation'}) =>
    PraxisEintrag(werkzeug: w, wann: wann, minuten: min, vorher: v, nachher: n);

void main() {
  group('Deine Praxis', () {
    final jetzt = DateTime(2026, 12, 22, 20); // Dienstag

    test('Serie zählt Tage in Folge, gestern zählt noch', () {
      final eintraege = [
        _e(DateTime(2026, 12, 19, 8)),
        _e(DateTime(2026, 12, 20, 8)),
        _e(DateTime(2026, 12, 21, 21)),
        _e(DateTime(2026, 12, 21, 22)),
      ];
      expect(praxisSerie(eintraege, jetzt), 3);
      expect(praxisSerie([_e(DateTime(2026, 12, 18))], jetzt), 0);
      expect(praxisSerie(const [], jetzt), 0);
    });

    test('Minuten je Woche, laufende Woche zuletzt', () {
      final wochen = minutenJeWoche([
        _e(DateTime(2026, 12, 22, 7), min: 15), // diese Woche
        _e(DateTime(2026, 12, 21, 7), min: 5), // Montag dieser Woche
        _e(DateTime(2026, 12, 20, 7), min: 30), // Sonntag davor
        _e(DateTime(2026, 11, 1), min: 99), // zu alt
      ], jetzt);
      expect(wochen.length, 4);
      expect(wochen.last.beginn, DateTime(2026, 12, 21));
      expect(wochen.last.minuten, 20);
      expect(wochen[2].minuten, 30);
      expect(wochen.first.minuten, 0);
    });

    test('Stimmungswirkung erst ab drei Paaren, beste zuerst', () {
      final eintraege = [
        for (var i = 0; i < 3; i++)
          _e(jetzt, w: 'Atemmeister', v: 2, n: 4), // +2
        for (var i = 0; i < 3; i++) _e(jetzt, w: 'Erdung', v: 3, n: 4), // +1
        _e(jetzt, w: 'Mudras', v: 1, n: 5),
        _e(jetzt, w: 'Frequenzen'), // ohne Stimmung
      ];
      final w = stimmungsWirkung(eintraege);
      expect(w.map((x) => x.werkzeug), ['Atemmeister', 'Erdung', 'Mudras']);
      expect(w[0].schnitt, 2);
      expect(w[1].schnitt, 1);
      expect(w[2].schnitt, isNull);
      expect(stimmungsText(0.7), 'um 0,7 Stufen besser');
      expect(stimmungsText(0), 'gleich geblieben');
    });

    test('Eintrag hält JSON aus und verwirft Unsinn', () {
      final e = _e(jetzt, v: 2, n: 5);
      final zurueck = PraxisEintrag.fromJson(e.toJson())!;
      expect(zurueck.werkzeug, 'Meditation');
      expect(zurueck.aenderung, 3);
      expect(PraxisEintrag.fromJson({'w': '', 't': 'x'}), isNull);
      expect(
          PraxisEintrag.fromJson(
                  {'w': 'A', 't': jetzt.toIso8601String(), 'v': 9})!
              .vorher,
          isNull);
    });

    test('Speichern und Lesen', () async {
      SharedPreferences.setMockInitialValues({});
      await SpiritPraxis.eintragen(
          werkzeug: 'Atemmeister',
          minuten: 6,
          stimmungVorher: 2,
          stimmungNachher: 4);
      await SpiritPraxis.eintragen(werkzeug: ' ', minuten: 3);
      final alle = await SpiritPraxis.alle();
      expect(alle.length, 2);
      expect(alle.map((e) => e.werkzeug).toSet(), {'Atemmeister', 'Übung'});
      final atem = alle.firstWhere((e) => e.werkzeug == 'Atemmeister');
      expect(atem.aenderung, 2);
    });

    test('Jedes Werkzeug der Praxis hat eine Kachel', () {
      for (final name in [
        'Meditation',
        'Wim-Hof-Atmung',
        'Atemmeister',
        'Atem anhalten',
        'Atem und Herz',
        'Erdung',
        'Mudras',
        'Mantra-Praxis',
        'Galdr-Meditation',
        'Frequenzen',
        'Frequenz-Generator',
        'Trommel-Timer',
        'Qigong und Tai Chi',
        'Reiki und Handauflegen',
        'Meridiane und Druckpunkte',
        'Einschlafreisen',
      ]) {
        expect(praxisWerkzeugKachel.containsKey(name), isTrue, reason: name);
      }
    });
  });

  group('Übungs-Player', () {
    final t0 = DateTime(2026, 12, 22, 10);
    DateTime s(int sek) => t0.add(Duration(seconds: sek));

    test('Pause hält die Zeit an, Weiter läuft weiter', () {
      final a = UebungAblauf([60, 30]);
      a.start(t0);
      expect(a.restSchritt(s(20)), 40);
      a.pause(s(20));
      expect(a.restSchritt(s(500)), 40, reason: 'in der Pause steht die Uhr');
      expect(a.restGesamt(s(500)), 70);
      a.start(s(500));
      expect(a.restSchritt(s(510)), 30);
    });

    test('Schritte wechseln von selbst und enden', () {
      final a = UebungAblauf([10, 10]);
      a.start(t0);
      expect(a.tick(s(5)), isFalse);
      expect(a.tick(s(10)), isTrue);
      expect(a.index, 1);
      expect(a.tick(s(20)), isTrue);
      expect(a.fertig, isTrue);
      expect(a.geuebt(s(20)), 20);
    });

    test('Zurück: erst Schrittanfang, dann Schritt davor', () {
      final a = UebungAblauf([30, 30, 30]);
      a.start(t0);
      a.vor(s(5));
      expect(a.index, 1);
      a.zurueck(s(15)); // 10 s im Schritt
      expect(a.index, 1);
      expect(a.restSchritt(s(15)), 30);
      a.zurueck(s(16)); // 1 s im Schritt
      expect(a.index, 0);
    });

    test('Früher beenden behält die geübte Zeit', () {
      final a = UebungAblauf([120]);
      a.start(t0);
      a.beenden(s(45));
      expect(a.fertig, isTrue);
      expect(a.geuebt(s(99)), 45);
      expect(praxisMinuten(45), 1);
      expect(praxisMinuten(20), 0);
      expect(praxisMinuten(150), 3);
    });
  });

  group('Erdung', () {
    test('Waldbaden 20, 40 und 60 Minuten gehen genau auf', () {
      final u = erdungUebung('Waldbaden')!;
      for (final m in [20, 40, 60]) {
        final schritte = erdungSchritte(u, m);
        expect(schritte.fold<int>(0, (a, x) => a + x.sekunden), m * 60,
            reason: '$m Minuten');
        expect(
            schritte.every((x) => x.sekunden >= erdungMindestSekunden), isTrue);
        expect(schritte.length, u.phasen.length);
      }
    });

    test('Jede Übung und jede Länge geht auf', () {
      for (final u in erdungUebungen) {
        expect(u.minuten.contains(u.startMinuten), isTrue, reason: u.name);
        for (final m in u.minuten) {
          final summe =
              erdungSchritte(u, m).fold<int>(0, (a, x) => a + x.sekunden);
          expect(summe, m * 60, reason: '${u.name} $m');
        }
      }
    });
  });

  group('Meditation und Atem', () {
    test('Schrittzeiten: kurzer Anfang und Schluss, Summe stimmt', () {
      for (final (gesamt, n) in [
        (300, 4),
        (600, 7),
        (1200, 4),
        (3600, 7),
        (180, 2)
      ]) {
        final z = meditationsSchrittZeiten(gesamt, n);
        expect(z.length, n);
        expect(z.fold<int>(0, (a, b) => a + b), gesamt);
        if (n > 2) expect(z.first <= z[1], isTrue);
      }
      expect(schrittBei([60, 120, 60], 0), 0);
      expect(schrittBei([60, 120, 60], 61), 1);
      expect(schrittBei([60, 120, 60], 999), 2);
    });

    test('Eigene Absicht steht in den Schritten', () {
      final s = persoenlicheSchritte('Ich bin ruhig', '4-7-8');
      expect(
          s.where((x) => x.contains('Ich bin ruhig')).length, greaterThan(1));
      expect(s.any((x) => x.contains('4 Sekunden ein')), isTrue);
      expect(persoenlicheSchritte('', '4-4-8').any((x) => x.contains('„')),
          isFalse);
    });

    test('CO2- und O2-Tabelle aus der Bestzeit', () {
      final co2 = co2Tabelle(80);
      expect(co2.length, 8);
      expect(co2.every((r) => r.halten == 40), isTrue);
      expect(co2.first.atmen, 120);
      expect(co2.last.atmen, 15);
      final o2 = o2Tabelle(100);
      expect(o2.every((r) => r.atmen == 120), isTrue);
      expect(o2.first.halten, 40);
      expect(o2.last.halten, 80);
      expect(tabellenDauer(co2),
          co2.fold<int>(0, (a, r) => a + r.atmen + r.halten));
    });

    test('Wim-Hof-Runden halten JSON aus', () {
      final s = WimHofSitzung(DateTime(2026, 12, 22, 7), [65, 80, 92]);
      final z = WimHofSitzung.fromJson(s.toJson())!;
      expect(z.pausen, [65, 80, 92]);
      expect(z.laengste, 92);
      expect(WimHofSitzung.fromJson('kaputt'), isNull);
      expect(pausenText(65), '1:05');
    });
  });

  group('Eine Mantra-Liste', () {
    test('keine doppelten Mantras', () {
      final ids = mantraLibrary.map((m) => m.id).toList();
      expect(ids.toSet().length, ids.length);
      final texte = mantraLibrary.map((m) => m.bibliothek).toList();
      expect(texte.toSet().length, texte.length);
    });

    test('die Texte der alten Bibliothek bleiben, damit die Zähler bleiben',
        () {
      final texte = mantraLibrary.map((m) => m.bibliothek).toSet();
      for (final alt in [
        'OM',
        'SO HAM',
        'OM MANI PADME HUM',
        'OM NAMAH SHIVAYA',
        'OM DUM DURGAYEI NAMAHA',
        'NAMU MYOHO RENGE KYO',
        'WAHE GURU',
      ]) {
        expect(texte.contains(alt), isTrue, reason: alt);
      }
    });

    test('Mitsprechen hat Silben, Tippfehler ist weg', () {
      for (final m in mantraLibrary) {
        expect(m.silben, isNotEmpty, reason: m.id);
      }
      expect(mantraLibrary.first.silben, ['Aaa', 'Uuu', 'Mmm']);
      expect(mantraJourney21Days.any((d) => d['focus']!.contains('Früh-stück')),
          isFalse);
      for (final d in mantraJourney21Days) {
        expect(mantraLibrary.any((m) => m.id == d['mantra']), isTrue);
      }
    });

    test('21-Tage-Reise merkt sich den ersten Tag', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await MantraSerie.start(), isNull);
      final start = await MantraSerie.beginnen(DateTime(2026, 12, 20, 9));
      expect(start, DateTime(2026, 12, 20));
      // Ein zweites Mal ändert den Anfang nicht.
      await MantraSerie.beginnen(DateTime(2026, 12, 21));
      expect(await MantraSerie.start(), DateTime(2026, 12, 20));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(MantraSerie.startSchluessel), '2026-12-20');
      expect(serienTag(DateTime(2026, 12, 20), DateTime(2026, 12, 22, 23)), 3);
      expect(startAusText('2026-02-30'), isNull);
      await MantraSerie.neuBeginnen();
      expect(await MantraSerie.start(), isNull);
    });
  });

  group('Frequenzen', () {
    test('jede Frequenz nur einmal, alte Chakra-Kennungen gehen weiter', () {
      final alle = FrequencyPreset.getAllPresets()
          .where((p) => p.category != 'binaural')
          .map((p) => p.frequency)
          .toList();
      expect(alle.toSet().length, alle.length);
      expect(FrequencyPreset.getById('chakra_root')!.frequency, 396);
      expect(FrequencyPreset.getById('chakra_crown')!.id, 'solfeggio_963');
      final chakren = FrequencyPreset.getByCategory('chakra');
      expect(chakren.length, 7);
      expect(chakren.first.chakra, startsWith('Wurzelchakra'));
      expect(FrequencyPreset.searchByKeyword('wurzel').length, 1);
      for (final id in [
        'planet_earth',
        'solfeggio_174',
        'binaural_beta',
        'binaural_theta'
      ]) {
        expect(FrequencyPreset.getById(id), isNotNull, reason: id);
      }
    });
  });
}
