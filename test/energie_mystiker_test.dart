import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/mystiker.dart';
import 'package:weltenbibliothek/data/energie/mystiker_quiz.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/geheimlehren.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/meister.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/mystiker_mensch_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/mystiker_quiz_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/mystiker_screen.dart';
import 'package:weltenbibliothek/services/energie/mystiker_speicher.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('fourteen complete voices', () {
    expect(mystiker.length, 14);
    expect(mystiker.map((m) => m.id).toSet().length, 14);
    for (final m in mystiker) {
      expect(m.kapitel.length, greaterThanOrEqualTo(3), reason: m.id);
      expect(m.stationen, isNotEmpty, reason: m.id);
      expect(m.worte, isNotEmpty, reason: m.id);
      expect(m.uebung.schritte.length, greaterThanOrEqualTo(3), reason: m.id);
      for (final s in m.uebung.schritte) {
        expect(s.sekunden, greaterThan(0), reason: m.id);
      }
      for (final w in m.worte) {
        expect(w.original.trim(), isNotEmpty, reason: m.id);
        expect(w.fund.seite, greaterThanOrEqualTo(0), reason: m.id);
        expect(w.fund.url, startsWith('https://'), reason: m.id);
      }
      for (final q in m.quellen) {
        expect(q.url, startsWith('https://'), reason: m.id);
      }
      final bild = File('pages_extra/${m.bild.datei}');
      expect(bild.existsSync(), isTrue, reason: m.bild.datei);
      expect(bild.lengthSync(), lessThan(260 * 1024), reason: m.bild.datei);
      expect(m.bild.herkunft.trim(), isNotEmpty, reason: m.id);
    }
  });

  test('links into the hidden teachings lead somewhere', () {
    for (final m in mystiker) {
      for (final w in m.wege) {
        final id = w.ziel.substring(w.ziel.indexOf(':') + 1);
        if (w.ziel.startsWith('meister:')) {
          expect(meister.any((x) => x.id == id), isTrue, reason: w.ziel);
        }
        if (w.ziel.startsWith('schrift:')) {
          expect(geheimschriften.any((x) => x.id == id), isTrue,
              reason: w.ziel);
        }
      }
    }
  });

  test('the word changes every day and comes back in turn', () {
    final heute = mystikWortAm(DateTime(2026, 12, 21, 23));
    expect(mystikWortAm(DateTime(2026, 12, 21, 1)).wort, same(heute.wort));
    expect(
        mystikWortAm(DateTime(2026, 12, 22)).wort, isNot(same(heute.wort)));
    final gesehen = {
      for (var i = 0; i < mystikWorteReihe.length; i++)
        mystikWortAm(DateTime(2027, 1, 1 + i)).wort,
    };
    expect(gesehen.length, mystikWorteReihe.length);
    expect(mystikWortAm(DateTime(2020)).wort.original, isNotEmpty);
  });

  test('time line runs forward', () {
    expect(mystikZeitlinie.length, greaterThan(40));
    for (var i = 1; i < mystikZeitlinie.length; i++) {
      expect(mystikZeitlinie[i].jahr,
          greaterThanOrEqualTo(mystikZeitlinie[i - 1].jahr));
    }
  });

  test('every voice can win the quiz', () {
    final sieger = <String>{};
    final zahl = [for (final f in mystikFragen) f.antworten.length];
    void geh(List<int> wahl) {
      if (wahl.length == zahl.length) {
        sieger.add(mystikAuswertung(wahl).erste);
        return;
      }
      for (var a = 0; a < zahl[wahl.length]; a++) {
        geh([...wahl, a]);
      }
    }

    geh([]);
    expect(sieger.length, 14);
    for (final f in mystikFragen) {
      for (final a in f.antworten) {
        expect(mystikerMitId(a.erste), isNotNull);
        expect(mystikerMitId(a.zweite), isNotNull);
        expect(a.erste, isNot(a.zweite));
      }
    }
  });

  test('quiz and practices are kept on the phone', () async {
    expect(await MystikerSpeicher.quiz(), isNull);
    final wahl = [for (final _ in mystikFragen) 1];
    expect(await MystikerSpeicher.sichereQuiz(wahl), isTrue);
    expect(await MystikerSpeicher.quiz(), wahl);

    await MystikerSpeicher.merkeUebung('rumi', 300,
        jetzt: DateTime(2026, 12, 20, 21));
    await MystikerSpeicher.merkeUebung('teresa', 300,
        jetzt: DateTime(2026, 12, 21, 7));
    final alle = await MystikerSpeicher.uebungen();
    expect(alle.length, 2);
    expect(
        MystikerSpeicher.tageInFolge(alle, DateTime(2026, 12, 21, 8)), 2);
  });

  testWidgets('every page fits a narrow phone with large letters', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 9000);
    addTearDown(t.view.reset);
    Future<void> zeige(Widget seite) async {
      await t.pumpWidget(MaterialApp(
        key: UniqueKey(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: seite,
      ));
      await t.pump(const Duration(milliseconds: 400));
      expect(t.takeException(), isNull);
    }

    await zeige(MystikerScreen(jetzt: DateTime(2026, 12, 21)));
    await zeige(const MystikerZeitScreen());
    await zeige(const MystikerQuizScreen());
    await zeige(MystikerQuizScreen(wahl: [for (final _ in mystikFragen) 0]));
    for (final m in mystiker) {
      await zeige(MystikerMenschScreen(mensch: m));
      expect(find.text(m.name), findsWidgets);
    }
  });
}
