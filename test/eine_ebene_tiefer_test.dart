// "Eine Ebene tiefer": the table of originals and the page with its levels.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/akten/akten_katalog.dart';
import 'package:weltenbibliothek/data/wissen/artikel_beilagen_energie.dart';
import 'package:weltenbibliothek/data/wissen/artikel_beilagen_materie.dart';
import 'package:weltenbibliothek/data/wissen/artikel_beilagen_ursprung.dart';
import 'package:weltenbibliothek/data/wissen/originale.dart';
import 'package:weltenbibliothek/screens/wissen/eine_ebene_tiefer_screen.dart';
import 'package:weltenbibliothek/services/eine_ebene_tiefer.dart';
import 'package:weltenbibliothek/services/original_werk.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';

class _KeinNetz extends OriginalWerkService {
  @override
  Future<List<OriginalSeite>> seiten(OriginalWerk werk) async =>
      throw Exception('offline');
}

TieferThema _artikel(String id, {String beschreibung = 'Worum es geht'}) =>
    tieferFuerArtikel(
        id: id, titel: 'Titel', beschreibung: beschreibung, text: 'Text');

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final artikel = {
    ...materieBeilagen,
    ...energieBeilagen,
    ...ursprungBeilagen,
  };
  final akten = {
    for (final b in alleAktenBereiche)
      for (final t in b.themen) t.id: t,
  };

  test('every original belongs to a known article or dossier', () {
    for (final e in originale.entries) {
      expect(artikel.containsKey(e.key) || akten.containsKey(e.key), isTrue,
          reason: e.key);
      expect(e.value, isNotEmpty, reason: e.key);
      final urls = <String>{};
      for (final w in e.value) {
        expect(urls.add(w.url), isTrue, reason: '${e.key}: ${w.url}');
        expect(w.titel.trim(), isNotEmpty, reason: e.key);
        expect(w.satz.trim(), isNotEmpty, reason: w.titel);
        expect(w.herkunft.trim(), isNotEmpty, reason: w.titel);
        expect(w.url, startsWith('https://'), reason: w.titel);
        expect(w.manifest.isNotEmpty != w.seiten.isNotEmpty, isTrue,
            reason: w.titel);
        if (w.manifest.isNotEmpty) {
          expect(w.manifest, startsWith('https://'));
          expect(w.start, greaterThanOrEqualTo(0));
        }
        for (final s in w.seiten) {
          expect(s.bild, startsWith('https://'));
        }
      }
    }
  });

  test('every article and dossier leads at least one level down', () {
    for (final id in artikel.keys) {
      final t = _artikel(id);
      expect(t.hatHintergruende, isTrue, reason: id);
      expect(t.hatLetzteEbene, isTrue, reason: id);
    }
    for (final a in akten.values) {
      final t = tieferFuerAkte(a);
      expect(t.ueberblick, isNotEmpty, reason: a.id);
      expect(t.hatHintergruende, isTrue, reason: a.id);
      expect(t.hatLetzteEbene, isTrue, reason: a.id);
      expect(t.hintergruende.map((v) => v.ziel).toSet(),
          hasLength(t.hintergruende.length),
          reason: a.id);
      for (final v in t.hintergruende) {
        expect(v.ziel, isNot('akte:${a.id}'));
      }
    }
  });

  test('an article without an enclosure has nothing below', () {
    final t = _artikel('vom_admin', beschreibung: '');
    expect(t.lohntSich, isFalse);
    expect(t.ueberblick, 'Text');
  });

  test('originals of a linked dossier name their dossier', () {
    for (final id in artikel.keys) {
      final t = _artikel(id);
      if (originale.containsKey(id)) {
        expect(t.originaleAus, isEmpty, reason: id);
      } else if (t.originale.isNotEmpty) {
        expect(t.originaleAus, isNotEmpty, reason: id);
      }
    }
  });

  Future<void> zeige(WidgetTester tester, Widget seite) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 4200);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(MaterialApp(home: seite));
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);
  }

  testWidgets('three levels on a narrow phone with large type',
      (tester) async {
    await zeige(
        tester,
        EineEbeneTieferScreen(
            world: WBWorld.materie,
            thema: _artikel('mat_002'),
            service: _KeinNetz()));
    expect(find.text('Überblick'), findsOneWidget);
    expect(find.text('Hintergründe in der App'), findsOneWidget);
    expect(find.text('Das Original'), findsOneWidget);
    expect(find.text('Im Original lesen'), findsWidgets);
  });

  testWidgets('without an original the sources are shown as such',
      (tester) async {
    final id = akten.keys.firstWhere((k) => !originale.containsKey(k));
    await zeige(
        tester,
        EineEbeneTieferScreen(
            world: WBWorld.vorhang,
            thema: tieferFuerAkte(akten[id]!),
            service: _KeinNetz()));
    expect(find.text('Die Quellen'), findsOneWidget);
    expect(find.text('Das Original'), findsNothing);
  });

  testWidgets('the button hides when there is nothing below', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Column(children: [
          EbeneTieferKnopf(
              world: WBWorld.materie, thema: _artikel('vom_admin')),
          EbeneTieferKnopf(world: WBWorld.materie, thema: _artikel('mat_001')),
        ]),
      ),
    ));
    expect(find.text('Eine Ebene tiefer'), findsOneWidget);
    expect(tester.getSize(find.byType(InkWell)).height,
        greaterThanOrEqualTo(48));
  });
}
