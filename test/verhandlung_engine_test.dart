import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/lehre/lehre_katalog.dart';
import 'package:weltenbibliothek/data/vorhang/verhandlungen.dart';
import 'package:weltenbibliothek/services/verhandlung_engine.dart';

Verhandlung _lage(String id) => verhandlungen.firstWhere((v) => v.id == id);

void main() {
  test('Szenarien haben eindeutige IDs und stimmige Zahlen', () {
    final ids = verhandlungen.map((v) => v.id).toSet();
    expect(ids.length, verhandlungen.length);
    expect(verhandlungen.length, inInclusiveRange(5, 6));
    for (final v in verhandlungen) {
      final e = VerhandlungEngine(v);
      // start < Schmerzgrenze <= Grenze des Gegenuebers < Ziel (aus deiner Sicht)
      expect(e.nutzen(v.start) < e.nutzen(v.grenze), isTrue, reason: v.id);
      expect(e.nutzen(v.grenze) <= e.nutzen(v.gegenGrenze), isTrue,
          reason: v.id);
      expect(e.nutzen(v.gegenGrenze) < e.nutzen(v.ziel), isTrue, reason: v.id);
      expect(v.saetze, isNotEmpty);
      expect((v.start - v.ziel) % v.schritt, 0, reason: v.id);
    }
  });

  test('Jede Zugart hat einen Text und die Lektion existiert', () {
    for (final a in ZugArt.values) {
      expect(zugFuer(a).label, isNotEmpty);
    }
    final lehre = alleLehren.firstWhere((l) => l.id == verhandelnLehreId);
    expect(lehre.lessons.length, greaterThan(VerhandelnLektion.harteTaktiken));
    expect(lehre.lessons[VerhandelnLektion.anker].title, contains('Anker'));
  });

  test('Ein guter Zug verbessert das Angebot, nie ueber die Gegengrenze', () {
    for (final v in verhandlungen) {
      final e = VerhandlungEngine(v);
      final r = e.zug(ZugArt.kriterium);
      expect(e.nutzen(r.angebotNachher), greaterThan(e.nutzen(r.angebotVorher)),
          reason: v.id);
      for (var i = 0; i < 20 && !e.vorbei && !e.letzteRunde; i++) {
        e.zug(ZugArt.schweigen);
      }
      expect(e.nutzen(e.angebot) <= e.nutzen(v.gegenGrenze), isTrue);
      expect(e.angebot % v.schritt, v.start % v.schritt, reason: v.id);
    }
  });

  test('Wiederholung wirkt schwaecher', () {
    final e = VerhandlungEngine(_lage('auto'));
    final a = e.zug(ZugArt.fragen);
    final b = e.zug(ZugArt.fragen);
    final ersterSchritt = (a.angebotNachher - a.angebotVorher).abs();
    final zweiterSchritt = (b.angebotNachher - b.angebotVorher).abs();
    expect(zweiterSchritt, lessThanOrEqualTo(ersterSchritt));
  });

  test('Zu viel Druck fuehrt zum Abbruch und Plan B', () {
    final e = VerhandlungEngine(_lage('frist'));
    e.zug(ZugArt.druck);
    expect(e.vorbei, isTrue);
    expect(e.ende, VerhandlungsEnde.abbruch);
    final a = e.auswertung();
    expect(a.wert, e.v.grenze);
    expect(a.ergebnis, 0);
    expect(a.lektionen, contains(VerhandelnLektion.menschen));
    expect(() => e.zug(ZugArt.fragen), throwsStateError);
  });

  test('In der letzten Runde bleiben nur Annehmen und Aussteigen', () {
    final v = _lage('miete');
    final e = VerhandlungEngine(v);
    while (!e.letzteRunde) {
      e.zug(ZugArt.schweigen);
    }
    expect(e.erlaubteZuege, [ZugArt.annehmen, ZugArt.aussteigen]);
    expect(e.letzteRundeHinweis, contains('Letzte Runde'));
  });

  test('Aussteigen gibt Plan B, sofortiges Annehmen ist schlechter', () {
    final v = _lage('gehalt');
    final raus = VerhandlungEngine(v)..zug(ZugArt.aussteigen);
    expect(raus.ende, VerhandlungsEnde.planB);
    expect(raus.auswertung().wert, v.grenze);

    final sofort = VerhandlungEngine(v)..zug(ZugArt.annehmen);
    final a = sofort.auswertung();
    expect(a.wert, v.start);
    expect(a.schlechterAlsPlanB, isTrue);
    expect(a.lektionen, contains(VerhandelnLektion.alternative));
  });

  test('Kluge Zuege bringen eine gute Einigung mit Punkten', () {
    final v = _lage('auto');
    final e = VerhandlungEngine(v)
      ..zug(ZugArt.fragen)
      ..zug(ZugArt.kriterium)
      ..zug(ZugArt.eigenesAngebot)
      ..zug(ZugArt.schweigen)
      ..zug(ZugArt.planB);
    expect(e.letzteRunde, isTrue);
    e.zug(ZugArt.annehmen);
    final a = e.auswertung();
    expect(a.ende, VerhandlungsEnde.einigung);
    expect(a.schlechterAlsPlanB, isFalse);
    expect(a.ergebnis, greaterThan(40));
    expect(a.taktiken, 100);
    expect(a.gesamt, inInclusiveRange(0, 100));
    expect(e.sagst(ZugArt.eigenesAngebot), contains('8.000 €'));
  });

  test('Entgegenkommen kann zur Einigung beim eigenen Angebot fuehren', () {
    final v = _lage('frist');
    final e = VerhandlungEngine(v)
      ..zug(ZugArt.fragen)
      ..zug(ZugArt.eigenesAngebot);
    for (var i = 0; i < 3 && !e.vorbei; i++) {
      e.zug(ZugArt.entgegenkommen);
    }
    expect(e.ende, VerhandlungsEnde.einigung);
    expect(e.nutzen(e.angebot) >= e.nutzen(v.grenze), isTrue);
    expect(e.auswertung().beziehung, greaterThan(50));
  });

  test('Verlauf behaelt die Zahl, die im Zug genannt wurde', () {
    final v = _lage('auto');
    final e = VerhandlungEngine(v);
    final erwartet = e.sagst(ZugArt.entgegenkommen);
    final r = e.zug(ZugArt.entgegenkommen);
    expect(r.gesagt, erwartet);
    expect(r.gesagt, contains(e.zahl(e.deinAngebot!)));
    if (!e.vorbei) e.zug(ZugArt.kriterium);
    expect(e.verlauf.first.gesagt, erwartet);
  });
}
