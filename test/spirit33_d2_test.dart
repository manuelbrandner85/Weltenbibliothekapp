// Spirit 33, package D2: logic behind Ikigai, Enneagramm, the progress
// correlations, own quotes, the journey words and the research helpers.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/spirit_practice.dart';
import 'package:weltenbibliothek/services/bibliothek_suche.dart';
import 'package:weltenbibliothek/services/eigene_worte.dart';
import 'package:weltenbibliothek/services/enneagramm_verlauf.dart';
import 'package:weltenbibliothek/services/ikigai_auswertung.dart';
import 'package:weltenbibliothek/services/reise_worte.dart';
import 'package:weltenbibliothek/services/zusammenhang_worte.dart';

void main() {
  group('Ikigai', () {
    test('Garten, Gärten und Gartenarbeit treffen sich', () {
      expect(ikigaiAehnlich(ikigaiStamm('Garten'), ikigaiStamm('Gärten')),
          isTrue);
      expect(
          ikigaiAehnlich(ikigaiStamm('Garten'), ikigaiStamm('Gartenarbeit')),
          isTrue);
      expect(ikigaiAehnlich(ikigaiStamm('Garten'), ikigaiStamm('Musik')),
          isFalse);
    });

    test('Überschneidungen ergeben Leidenschaft, Mission, Beruf, Berufung',
        () {
      final e = ikigaiAuswerten({
        'liebe': 'Ich liebe Gärten und Musik',
        'koennen': 'Gartenarbeit und Kochen',
        'welt': 'Mehr Garten in der Stadt, gesundes Kochen',
        'leben': 'Kochkurse geben',
      });
      expect(e.ausgefuellt, 4);
      expect(e.paare['Leidenschaft'], contains('Gärten'));
      expect(e.paare['Mission'], contains('Gärten'));
      expect(e.paare['Beruf'], isNotEmpty); // Kochen ~ Kochkurse
      expect(e.mitte, contains('Gärten'));
      expect(e.leer, isFalse);
    });

    test('Leere Antworten ergeben kein Ergebnis', () {
      final e = ikigaiAuswerten(const {});
      expect(e.leer, isTrue);
      expect(e.ausgefuellt, 0);
    });

    test('Füllwörter zählen nicht', () {
      expect(ikigaiWoerter('ich und du und das'), isEmpty);
    });

    test('Vergleich zweier Fassungen', () {
      final v = ikigaiVergleich(
        {'liebe': 'Musik und Garten'},
        {'liebe': 'Garten und Malen'},
      );
      expect(v.geblieben, ['Garten']);
      expect(v.neu, ['Malen']);
      expect(v.weg, ['Musik']);
    });

    test('Fassungen werden gespeichert, Doppeltes nicht', () async {
      SharedPreferences.setMockInitialValues({});
      await IkigaiFassungen.hinzufuegen({'liebe': 'Garten'});
      await IkigaiFassungen.hinzufuegen({'liebe': 'Garten'});
      await IkigaiFassungen.hinzufuegen({'liebe': 'Musik'});
      final f = await IkigaiFassungen.laden();
      expect(f.length, 2);
    });
  });

  group('Enneagramm', () {
    const jetzt = [3, 5, 12, 4, 2, 1, 6, 0, 2];
    const vorher = [3, 5, 4, 4, 2, 1, 6, 10, 2];

    test('Stärkster Typ und Schritte aus den eigenen Punkten', () {
      final d = EnneagrammDurchgang(DateTime(2026), jetzt);
      expect(d.staerkster, 3);
      final s = enneagrammSchritte(jetzt);
      expect(s.length, 5);
      expect(s[1], contains('Flügel ist Typ 2'));
      expect(s[2], contains('Typ 9'));
      expect(s[3], contains('Typ 6'));
      expect(s[4], contains('Typ 8'));
    });

    test('Rechenweg nennt jeden Typ', () {
      final r = enneagrammRechenweg(jetzt);
      expect(r.length, 9);
      expect(r[2], contains('12 von $enneagrammHoechstwert'));
    });

    test('Vergleich mit dem letzten Durchgang', () {
      final v = enneagrammVergleich(EnneagrammDurchgang(DateTime(2026), jetzt),
          EnneagrammDurchgang(DateTime(2025), vorher));
      expect(v.first, contains('Typ 8, jetzt ist es Typ 3'));
      expect(v, contains('Am meisten zugelegt hat Typ 3 (+8 Punkte).'));
      expect(v, contains('Am meisten abgenommen hat Typ 8 (-10 Punkte).'));
    });

    test('Verlauf speichern und laden, kaputte Einträge fallen weg', () async {
      SharedPreferences.setMockInitialValues({
        EnneagrammVerlauf.schluessel: '[{"wann":"x","punkte":[1]}]',
      });
      expect(await EnneagrammVerlauf.laden(), isEmpty);
      await EnneagrammVerlauf.hinzufuegen(
          EnneagrammDurchgang(DateTime(2026, 2), jetzt));
      await EnneagrammVerlauf.hinzufuegen(
          EnneagrammDurchgang(DateTime(2026, 1), vorher));
      final l = await EnneagrammVerlauf.laden();
      expect(l.length, 2);
      expect(l.first.punkte, vorher); // oldest first
      expect(l.last.staerkster, 3);
    });
  });

  group('Zusammenhang in Worten', () {
    test('Stärke als Wort', () {
      expect(zusammenhangStaerke(0.8), 'stark');
      expect(zusammenhangStaerke(-0.5), 'deutlich');
      expect(zusammenhangStaerke(0.25), 'schwach');
      expect(zusammenhangStaerke(0.05), 'kaum');
    });

    test('Zu wenige Einträge', () {
      expect(zusammenhangInWorten(0.9, 'Schlaf', 'Stimmung', 3),
          contains('mindestens $zusammenhangMindestEintraege'));
    });

    test('Positiv, negativ und erster Eindruck', () {
      final p = zusammenhangInWorten(0.75, 'Schlaf', 'Stimmung', 30);
      expect(p, contains('stark zusammen'));
      expect(p, isNot(contains('erster Eindruck')));
      final n = zusammenhangInWorten(-0.45, 'Stress', 'Schlaf', 10);
      expect(n, contains('deutlich gegeneinander'));
      expect(n, contains('erster Eindruck'));
    });
  });

  group('Eigene Worte', () {
    test('Zitat nimmt die letzte Antwort mit drei Wörtern', () {
      expect(eigenesZitat(['ja', 'Ich war damals allein', 'nein']),
          'Ich war damals allein');
      expect(eigenesZitat(['', '  ']), isNull);
      expect(eigenesZitat(['ja', 'vielleicht']), 'vielleicht');
    });

    test('Kürzen an einer Wortgrenze', () {
      final k = kuerzeZitat('eins zwei drei vier fünf sechs', max: 15);
      expect(k.endsWith(' …'), isTrue);
      expect(k.length, lessThanOrEqualTo(17));
    });
  });

  group('Reise', () {
    const basis = PracticeWords('Grund.', 'Heute.', 'Frage?');

    test('Krafttiere im Text finden', () {
      final t = krafttiereIn('Ein Wolf, ein alter Mann und ein Rabe');
      expect(t.map((k) => k.name), containsAll(['Wolf', 'Rabe']));
      expect(krafttiereIn('Wolfgang'), isEmpty);
    });

    test('Worte nennen Frage, Tier und Notiz', () {
      final w = reiseWorte(basis,
          frage: 'Wohin gehe ich?',
          tier: 'Wolf',
          notiz: 'Ich soll mutiger sein');
      expect(w.meaning, contains('Wohin gehe ich?'));
      expect(w.meaning, contains('Wolf hat dich begleitet'));
      expect(w.meaning, contains('Ich soll mutiger sein'));
      expect(w.meaning, endsWith('Grund.'));
      expect(w.question, 'Frage?');
    });

    test('Ohne eigene Angaben bleibt der Grundtext', () {
      final w = reiseWorte(basis);
      expect(w.meaning, 'Grund.');
      expect(w.today, 'Heute.');
    });
  });

  group('Recherche', () {
    test('Eigene Bibliothek findet Bücher', () {
      final b = buecherZu('Freud');
      expect(b.map((x) => x.id), contains('freud_traumdeutung'));
      expect(buecherZu('a'), isEmpty);
    });

    test('Studiensuche nur eingrenzen, wenn sinnvoll', () {
      expect(studienSuchwort('Reiki', eingrenzen: true),
          'Reiki meditation spirituality');
      expect(studienSuchwort('Reiki', eingrenzen: false), 'Reiki');
      expect(studienSuchwort('Meditation Schlaf', eingrenzen: true),
          'Meditation Schlaf');
    });
  });
}
