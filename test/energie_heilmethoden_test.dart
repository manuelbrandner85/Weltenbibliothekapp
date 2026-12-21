import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/heilmethoden.dart';
import 'package:weltenbibliothek/data/energie/heilmethoden_modell.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/heilmethoden_fall_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/heilmethoden_screen.dart';
import 'package:weltenbibliothek/services/energie/heilmethoden_speicher.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('nine complete cases with https sources and real pictures', () {
    expect(heilFaelle.length, 9);
    expect(heilFaelle.map((f) => f.id).toSet().length, 9);
    for (final f in heilFaelle) {
      expect(f.befunde.length, heilFragen.length, reason: f.id);
      expect(f.ablauf, isNotEmpty, reason: f.id);
      expect(f.dokumente, isNotEmpty, reason: f.id);
      expect(f.offen, isNotEmpty, reason: f.id);
      expect(f.quellen, isNotEmpty, reason: f.id);
      for (final t in [
        f.behauptung,
        f.heute,
        f.andere,
        f.offiziell,
        f.geld,
        f.heisst,
        f.tun,
        f.frage,
      ]) {
        expect(t.trim(), isNotEmpty, reason: f.id);
      }
      for (final q in f.quellen) {
        expect(q.url, startsWith('https://'), reason: f.id);
      }
      final bilder = [
        if (f.bild != null) f.bild!,
        for (final d in f.dokumente)
          if (d.bild != null) d.bild!,
      ];
      for (final b in bilder) {
        final datei = File('pages_extra/${b.datei}');
        expect(datei.existsSync(), isTrue, reason: b.datei);
        expect(datei.lengthSync(), lessThan(260 * 1024), reason: b.datei);
        expect(b.herkunft.trim(), isNotEmpty, reason: b.datei);
      }
      for (final d in f.dokumente) {
        expect(d.url, startsWith('https://'), reason: d.titel);
        expect(d.deutsch.isEmpty || d.zitat.isNotEmpty, isTrue,
            reason: d.titel);
      }
    }
  });

  test('the case with documented deaths carries its warning', () {
    expect(heilFallMitId('hamer')!.warnung, isNotEmpty);
    expect(heilFallMitId('gibtesnicht'), isNull);
    expect(heilArztSatz, contains('ärztliche'));
  });

  test('the comparison counts every case once', () {
    for (var i = 0; i < heilFragen.length; i++) {
      final summe = HeilAntwort.values
          .map((a) => heilZahl(i, a))
          .fold<int>(0, (a, b) => a + b);
      expect(summe, heilFaelle.length);
    }
  });

  test('answers and verdict are kept, damaged data does no harm', () async {
    final fall = heilFaelle.first;
    var stand = const HeilStand();
    for (var i = 0; i < heilFragen.length; i++) {
      expect(stand.fertig, isFalse);
      stand = stand.mitAntwort(i, fall.befunde[i].antwort);
    }
    expect(stand.fertig, isTrue);
    expect(stand.treffer(fall), heilFragen.length);
    await HeilSpeicher.sichere(fall.id, stand.mitUrteil(HeilUrteil.offen));
    final gelesen = (await HeilSpeicher.lade())[fall.id]!;
    expect(gelesen.urteil, HeilUrteil.offen);
    expect(gelesen.antworten, stand.antworten);

    await HeilSpeicher.vergiss(fall.id);
    expect((await HeilSpeicher.lade())[fall.id]!.antworten, isEmpty);

    SharedPreferences.setMockInitialValues({HeilSpeicher.key: 'kaputt'});
    expect(await HeilSpeicher.lade(), isEmpty);
    expect(
        HeilStand.fromJson({
          'antworten': {'99': 'ja', '1': 'quatsch', '2': 'nein'},
          'urteil': 'quatsch',
        }).antworten,
        {2: HeilAntwort.nein});
  });

  testWidgets('every page fits a narrow phone with large letters', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 40000);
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

    await zeige(const HeilmethodenScreen());
    for (final f in heilFaelle) {
      await zeige(HeilFallScreen(fall: f));
      expect(find.text('Die andere Version'), findsOneWidget);
      expect(find.text('Die offizielle Version'), findsOneWidget);
    }
  });
}
