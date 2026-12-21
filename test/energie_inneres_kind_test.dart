import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/inneres_kind_sitzungen.dart';
import 'package:weltenbibliothek/services/energie/inneres_kind_gespraech.dart';

void main() {
  test('enough sessions, each with branches that all reach an end', () {
    expect(inneresKindSitzungen.length, greaterThanOrEqualTo(12));
    expect(inneresKindSitzungen.where((s) => s.schatten).length,
        greaterThanOrEqualTo(3));
    expect(inneresKindSitzungen.map((s) => s.id).toSet().length,
        inneresKindSitzungen.length);
    for (final s in inneresKindSitzungen) {
      final ids = s.fragen.map((f) => f.id).toList();
      expect(ids.toSet().length, ids.length, reason: s.id);
      expect(s.fragen.any((f) => f.wahl.length > 1), isTrue, reason: s.id);
      final besucht = <String>{};
      void geh(DialogFrage f, int tiefe) {
        expect(tiefe, lessThan(30), reason: '${s.id} runs in a circle');
        besucht.add(f.id);
        if (f.wahl.isNotEmpty) {
          for (final w in f.wahl) {
            expect(ids, contains(w.ziel), reason: s.id);
            geh(s.frage(w.ziel), tiefe + 1);
          }
          return;
        }
        final n = s.nach(f);
        if (n == null) {
          expect(f.ende, isTrue, reason: '${s.id} ${f.id}');
        } else {
          geh(n, tiefe + 1);
        }
      }

      geh(s.fragen.first, 0);
      expect(besucht, ids.toSet(), reason: '${s.id} has a lost question');
    }
  });

  test('answers, choices, going back and going on later', () {
    final s = inneresKindSitzungen.first;
    final lauf = DialogLauf(s);
    expect(lauf.kannZurueck, isFalse);
    lauf
      ..antworte(' Sieben ')
      ..antworte('Gelber Pulli');
    expect(lauf.antworten.first.antwort, 'Sieben');
    expect(lauf.jetzt!.wahl, isNotEmpty);
    lauf.antworte('not possible here');
    expect(lauf.antworten.length, 2);
    lauf.waehle(lauf.jetzt!.wahl[1]);
    expect(lauf.jetzt!.id, 'scheu');

    final spaeter = DialogLauf.aus(
        s,
        Gespraech(
            id: '1',
            am: DateTime(2026),
            sitzung: s.id,
            antworten: lauf.antworten,
            bei: lauf.jetzt!.id));
    expect(spaeter.jetzt!.id, 'scheu');
    expect(spaeter.zurueck(), 'Scheu, es bleibt an der Tür');
    expect(spaeter.jetzt!.id, 'c');
    expect(spaeter.zurueck(), 'Gelber Pulli');

    while (!lauf.fertig) {
      lauf.antworte('x');
    }
    expect(lauf.jetzt, isNull);
    expect(lauf.zurueck(), 'x');
    expect(lauf.fertig, isFalse);
  });

  test('an open dialogue with an unknown question starts again', () {
    final s = inneresKindSitzungen.first;
    final lauf = DialogLauf.aus(
        s,
        Gespraech(
            id: '1',
            am: DateTime(2026),
            sitzung: s.id,
            antworten: const [],
            bei: 'gone'));
    expect(lauf.jetzt, s.fragen.first);
  });

  test('letters and dialogues are kept and can be deleted', () async {
    SharedPreferences.setMockInitialValues({});
    final am = DateTime(2026, 12, 21, 20);
    expect(
        await briefeAblage.speichere(
            KindBrief(id: 'b', am: am, alter: 7, text: 'Hallo')),
        isTrue);
    expect(
        await gespraecheAblage.speichere(Gespraech(
            id: 'g',
            am: am,
            sitzung: 'angst',
            antworten: const [DialogAntwort('a', 'Frage', 'Antwort')])),
        isTrue);
    final b = (await briefeAblage.alle()).single;
    expect(b.alter, 7);
    expect(b.am, am);
    final g = (await gespraecheAblage.alle()).single;
    expect(g.fertig, isTrue);
    expect(g.antworten.single.antwort, 'Antwort');
    await briefeAblage.loesche('b');
    expect(await briefeAblage.alle(), isEmpty);
    await gespraecheAblage.loescheAlles();
    expect(await gespraecheAblage.alle(), isEmpty);
  });
}
