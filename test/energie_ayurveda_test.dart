import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/ayurveda_bilder.dart';
import 'package:weltenbibliothek/data/energie/ayurveda_daten.dart';
import 'package:weltenbibliothek/data/energie/ayurveda_fragen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/ayurveda_fragen_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/ayurveda_screen.dart';
import 'package:weltenbibliothek/services/energie/ayurveda_ablage.dart';

Future<void> _zeig(WidgetTester tester, Widget seite) async {
  const hoehe = 9000.0;
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, hoehe);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, hoehe),
        textScaler: TextScaler.linear(1.3),
      ),
      child: seite,
    ),
  ));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
  expect(tester.takeException(), isNull);
}

Future<void> _tipp(WidgetTester tester, Finder ziel) async {
  await tester.tap(ziel);
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
  expect(tester.takeException(), isNull);
}

/// Answers with the given number of Vata and Pitta, the rest is Kapha.
Map<String, Dosha> _antworten(int vata, int pitta) => {
      for (final (i, f) in doshaFragen.indexed)
        f.id: i < vata
            ? Dosha.vata
            : i < vata + pitta
                ? Dosha.pitta
                : Dosha.kapha,
    };

DoshaErgebnis _ergebnis(int vata, int pitta) =>
    DoshaErgebnis.aus(_antworten(vata, pitta));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('mindestens 20 Fragen mit drei verschiedenen Antworten', () {
    expect(doshaFragen.length, greaterThanOrEqualTo(20));
    expect(doshaFragen.map((f) => f.id).toSet(),
        hasLength(doshaFragen.length));
    for (final f in doshaFragen) {
      expect({for (final d in Dosha.values) f.antwort(d)}, hasLength(3),
          reason: f.id);
    }
  });

  test('klarer Typ, Mischtyp und Gleichgewicht', () {
    final klar = _ergebnis(16, 4);
    expect(klar.art, TypArt.einzel);
    expect(klar.titel, 'Vata');
    final misch = _ergebnis(2, 11);
    expect(misch.art, TypArt.doppel);
    expect(misch.titel, 'Pitta und Kapha');
    expect(_ergebnis(8, 8).art, TypArt.ausgeglichen);
    expect(_ergebnis(0, 0).titel, 'Kapha');
  });

  test('die Grenze zum Mischtyp liegt bei drei Antworten', () {
    // 12 to 9 is close, 13 to 9 is not.
    expect(_ergebnis(12, 9).art, TypArt.doppel);
    expect(_ergebnis(13, 9).art, TypArt.einzel);
  });

  test('die Anteile ergeben immer 100', () {
    for (var v = 0; v <= 23; v++) {
      for (var p = 0; p + v <= 23; p++) {
        final a = _ergebnis(v, p).anteile;
        expect(a.values.reduce((x, y) => x + y), 100, reason: '$v/$p');
      }
    }
    expect(DoshaErgebnis.aus(const {}).anteile.values, everyElement(0));
  });

  test('zu jedem Dosha gibt es Rat, zu jedem Monat eine Jahreszeit', () {
    for (final d in Dosha.values) {
      final r = doshaRat[d]!;
      expect(r.gut, isNotEmpty);
      expect(r.wenig, isNotEmpty);
      expect(r.gewuerze.length, greaterThanOrEqualTo(5));
      expect(r.tag, isNotEmpty);
    }
    for (var m = 1; m <= 12; m++) {
      expect(jahreszeitIm(m).name, isNotEmpty);
    }
    expect(jahreszeitIm(12).name, 'Winter');
  });

  test('Fotos sind da, Quellen sind sicher', () {
    for (final b in ayurvedaBilder.values) {
      expect(File('pages_extra/${b.datei}').existsSync(), isTrue,
          reason: b.datei);
    }
    for (final q in [
      for (final k in ayurvedaWissen) ...k.quellen,
      ...ayurvedaEssenQuellen,
      ...ayurvedaTagQuellen,
      ...ayurvedaJahrQuellen,
    ]) {
      expect(q.url, startsWith('https://'));
    }
  });

  test('Ergebnisse bleiben, lassen sich löschen, Offenes geht weiter',
      () async {
    await AyurvedaAblage.setOffen({'bau': Dosha.pitta});
    expect(await AyurvedaAblage.offen(), {'bau': Dosha.pitta});
    final alt = AyurvedaEintrag(DateTime(2026, 11), _antworten(16, 4));
    final neu = AyurvedaEintrag(DateTime(2026, 12), _antworten(2, 11));
    expect(await AyurvedaAblage.merke(alt), isTrue);
    expect(await AyurvedaAblage.merke(neu), isTrue);
    expect(await AyurvedaAblage.offen(), isEmpty);
    final alle = await AyurvedaAblage.alle();
    expect(alle.map((e) => e.ergebnis.titel), ['Pitta und Kapha', 'Vata']);
    expect(await AyurvedaAblage.loesche(alle.first), isTrue);
    expect(await AyurvedaAblage.alle(), hasLength(1));
  });

  test('kaputte Daten werfen keinen Fehler', () async {
    SharedPreferences.setMockInitialValues({
      'energie_ayurveda_ergebnisse': '[{"am":"2026-12-01"},7]',
      'energie_ayurveda_offen': 'kaputt',
    });
    expect(await AyurvedaAblage.alle(), isEmpty);
    expect(await AyurvedaAblage.offen(), isEmpty);
  });

  for (var i = 0; i < 4; i++) {
    testWidgets(
        'Reiter $i passt auf ein schmales Handy',
        (t) => _zeig(
            t, AyurvedaScreen(reiter: i, jetzt: DateTime(2026, 12, 21))));
  }

  testWidgets('der Fragebogen führt bis zum Ergebnis', (t) async {
    final fast = _antworten(16, 4)..remove(doshaFragen.last.id);
    await AyurvedaAblage.setOffen(fast);
    await _zeig(t, const AyurvedaScreen());
    await _tipp(t, find.textContaining('Weiter bei Frage 23'));
    expect(find.text(doshaFragen.last.frage), findsOneWidget);
    await _tipp(t, find.text(doshaFragen.last.kapha));
    await _tipp(t, find.text('Ergebnis ansehen'));
    expect(find.text('Vata'), findsWidgets);
    expect(await AyurvedaAblage.alle(), hasLength(1));
  });

  testWidgets('Zurück zeigt die vorige Frage', (t) async {
    await _zeig(t, const AyurvedaFragenScreen());
    await _tipp(t, find.text(doshaFragen.first.vata));
    expect(find.text(doshaFragen[1].frage), findsOneWidget);
    await _tipp(t, find.text('Zurück'));
    expect(find.text(doshaFragen.first.frage), findsOneWidget);
  });
}
