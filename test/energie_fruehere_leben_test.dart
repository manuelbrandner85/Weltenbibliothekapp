import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/fruehere_leben_bilder.dart';
import 'package:weltenbibliothek/data/energie/fruehere_leben_faelle.dart';
import 'package:weltenbibliothek/data/energie/fruehere_leben_wege.dart';
import 'package:weltenbibliothek/services/energie/fruehere_leben_ablage.dart';
import 'package:weltenbibliothek/services/energie/fruehere_leben_reise.dart';

void main() {
  test('every way through the journey ends, no step is lost', () {
    const r = frueheresLebenReise;
    final ids = r.schritte.map((s) => s.id).toList();
    expect(ids.toSet().length, ids.length);
    expect(ids, contains(r.rueckweg));
    final fertig = <String>{};
    void geh(ReiseSchritt s, Set<String> weg) {
      expect(weg, isNot(contains(s.id)), reason: 'circle at ${s.id}');
      if (!fertig.add(s.id)) return;
      final hier = {...weg, s.id};
      if (s.wahl.isNotEmpty) {
        for (final w in s.wahl) {
          expect(ids, contains(w.ziel));
          geh(r.schritt(w.ziel), hier);
        }
        return;
      }
      final n = r.nach(s);
      if (n == null) {
        expect(s.ende, isTrue, reason: s.id);
      } else {
        geh(n, hier);
      }
    }

    geh(r.schritte.first, {});
    geh(r.schritt(r.rueckweg), {});
    expect(fertig, ids.toSet());
    expect(r.minuten, greaterThanOrEqualTo(12));
    expect(r.schritte.where((s) => s.wahl.length > 1).length,
        greaterThanOrEqualTo(2));
  });

  test('choices, a step back and the safe way home', () {
    final lauf = ReiseLauf(frueheresLebenReise);
    while (!lauf.wartet) {
      lauf.weiter();
    }
    final kreuzung = lauf.jetzt;
    lauf.weiter();
    expect(lauf.jetzt, kreuzung, reason: 'waits for the choice');
    lauf.waehle(kreuzung.wahl.last);
    expect(lauf.gewaehlt, [kreuzung.wahl.last.text]);
    lauf.schrittZurueck();
    expect(lauf.jetzt, kreuzung);
    expect(lauf.gewaehlt, isEmpty);

    lauf.sanftZurueck();
    expect(lauf.aufRueckweg, isTrue);
    expect(lauf.jetzt.id, frueheresLebenReise.rueckweg);
    for (var i = 0; i < 40 && !lauf.fertig; i++) {
      lauf.weiter();
    }
    expect(lauf.fertig, isTrue);
  });

  test('ten or more cases, each with both sides, questions and sources', () {
    expect(lebensFaelle.length, greaterThanOrEqualTo(10));
    expect(
        lebensFaelle.map((f) => f.id).toSet().length, lebensFaelle.length);
    for (final f in lebensFaelle) {
      expect(f.erzaehlt.length, greaterThan(300), reason: f.id);
      expect(f.offiziell.length, greaterThan(150), reason: f.id);
      expect(f.offen, isNotEmpty, reason: f.id);
      expect(f.quellen, isNotEmpty, reason: f.id);
      for (final q in f.quellen) {
        expect(q.url, startsWith('https://'), reason: f.id);
      }
    }
    final ids = {'forschung', for (final f in lebensFaelle) f.id};
    for (final b in lebensFallBilder.entries) {
      expect(ids, contains(b.key));
      expect(b.value.herkunft, isNotEmpty);
      expect(b.value.url, startsWith('https://commons.wikimedia.org/'));
    }
  });

  test('notes are kept, changed and deleted', () async {
    SharedPreferences.setMockInitialValues({});
    ReiseNotiz n(String id, String titel) => ReiseNotiz(
            id: id,
            am: DateTime(2026, 12, 21, 20),
            reise: 'fruehere_leben',
            weg: const ['Durch die Tür'],
            felder: {
              'titel': titel
            });
    expect(await fruehereLebenAblage.speichere(n('1', 'Haus')), isTrue);
    expect(await fruehereLebenAblage.speichere(n('2', 'Fluss')), isTrue);
    expect(await fruehereLebenAblage.speichere(n('1', 'Haus am Meer')), isTrue);
    final alle = await fruehereLebenAblage.alle();
    expect(alle.map((x) => x.id), ['2', '1']);
    expect(alle.last.feld('titel'), 'Haus am Meer');
    expect(alle.last.weg, ['Durch die Tür']);
    expect(alle.last.feld('none'), '');
    expect(await fruehereLebenAblage.loesche('2'), isTrue);
    expect((await fruehereLebenAblage.alle()).single.id, '1');
  });
}
