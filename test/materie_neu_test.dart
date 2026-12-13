import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/akten/akten_modell.dart';
import 'package:weltenbibliothek/data/besondere_orte.dart';
import 'package:weltenbibliothek/data/erklaert/enthuellungen.dart';
import 'package:weltenbibliothek/data/erklaert/erklaert_modell.dart';
import 'package:weltenbibliothek/data/hidden_facts.dart';
import 'package:weltenbibliothek/data/lehre/lehre_bilder.dart';
import 'package:weltenbibliothek/data/lehre/lehre_katalog.dart';
import 'package:weltenbibliothek/data/lehre/lehre_wege.dart';
import 'package:weltenbibliothek/data/materie_gespraech.dart';
import 'package:weltenbibliothek/data/vier_linsen.dart';
import 'package:weltenbibliothek/screens/easter_egg/geheime_karte_screen.dart';
import 'package:weltenbibliothek/screens/easter_egg/hidden_facts_screen.dart';
import 'package:weltenbibliothek/screens/research/timeline_screen.dart';
import 'package:weltenbibliothek/screens/shared/erklaert/verweis_zeile.dart';
import 'package:weltenbibliothek/screens/shared/lehre_screens.dart';
import 'package:weltenbibliothek/screens/shared/secret_library_screen.dart';
import 'package:weltenbibliothek/screens/shared/vier_linsen_screen.dart';
import 'package:weltenbibliothek/services/cross_world_topics_service.dart';
import 'package:weltenbibliothek/services/live_tools.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';
import 'package:weltenbibliothek/widgets/chat/chat_tool_cards.dart';
import 'package:weltenbibliothek/widgets/live/live_tools_panels.dart';

final _stempel =
    RegExp(r'\s[–—]\s|\b(belegt|unbelegt|Mythos|Gerücht)\b|Blutlinie');

void _bildPasst(AktenBild? b) {
  if (b == null) return;
  // These arrive with a later picture run; until then the app shows a plain
  // surface.
  if (b.herkunft.startsWith('Nachgestellt mit KI') &&
      !File('pages_extra/${b.datei}').existsSync()) {
    return;
  }
  final datei = File('pages_extra/${b.datei}');
  expect(datei.existsSync(), isTrue, reason: b.datei);
  expect(datei.lengthSync(), lessThan(260 * 1024), reason: b.datei);
  expect(b.herkunft.trim(), isNotEmpty, reason: b.datei);
}

void _wegePassen(Iterable<Verweis> wege) {
  for (final v in wege) {
    // Files of other areas can come later; until then the way is hidden.
    if (v.quelle == 'akte' || v.quelle == 'ort') continue;
    expect(verweisGibtEs(v), isTrue, reason: '${v.quelle}/${v.id}');
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Enthüllungen: eindeutig, der Reihe nach, mit Dokument', () {
    expect(
        {for (final e in enthuellungen) e.id}, hasLength(enthuellungen.length));
    for (final e in enthuellungen) {
      expect(e.dokument.url, startsWith('https://'), reason: e.id);
      expect(e.filter, isNotEmpty, reason: e.id);
      expect(enthuellungFilter, containsAll(e.filter), reason: e.id);
      expect('${e.titel} ${e.geheim} ${e.wie} ${e.folge}',
          isNot(matches(_stempel)),
          reason: e.id);
      _bildPasst(e.bild);
      _wegePassen(e.verweise);
    }
  });

  test('Fakten und besondere Orte: eindeutig und mit Quelle', () {
    expect({for (final f in fakten) f.id}, hasLength(fakten.length));
    for (final f in fakten) {
      expect(f.quelle.url, startsWith('https://'), reason: f.titel);
      expect(f.text, isNot(matches(_stempel)), reason: f.titel);
      _bildPasst(f.bild);
      _wegePassen(f.verweise);
    }
    expect(
        {for (final o in besondereOrte) o.id}, hasLength(besondereOrte.length));
    for (final o in besondereOrte) {
      expect(o.quellen, isNotEmpty, reason: o.name);
      expect(o.lat.abs(), lessThanOrEqualTo(90), reason: o.name);
      expect(o.lng.abs(), lessThanOrEqualTo(180), reason: o.name);
      expect(o.text, isNot(matches(_stempel)), reason: o.name);
      _bildPasst(o.bild);
    }
  });

  test('Vier Linsen: jedes Thema hat vier Blicke, der Server geht vor', () {
    const welten = ['materie', 'energie', 'vorhang', 'ursprung'];
    for (final l in linsen) {
      expect(l.texte.keys, containsAll(welten), reason: l.slug);
      expect(l.texte.values.join(' '), isNot(matches(_stempel)),
          reason: l.slug);
      _bildPasst(l.bild);
      _wegePassen(l.wege.values);
    }
    final slug = linsen.first.slug;
    final alle = CrossWorldTopicsService.ergaenzt(
        [CrossWorldTopic(id: 'x', slug: slug, title: 'Vom Server')]);
    expect(alle.where((t) => t.slug == slug).single.title, 'Vom Server');
    expect({for (final t in alle) t.slug},
        containsAll([for (final l in linsen) l.slug]));
  });

  test('Lehren: Bilder und Wege gehören zu Lehren, die es gibt', () {
    final ids = {for (final l in alleLehren) l.id};
    expect(ids, containsAll(lehreBilder.keys));
    expect(ids, containsAll(lehreWege.keys));
    lehreBilder.values.forEach(_bildPasst);
    _wegePassen(lehreWege.values.expand((w) => w));
    for (final l in alleLehren) {
      final text = l.textAsset;
      if (text != null && text.startsWith('assets/')) {
        expect(parseVolltext(File(text).readAsStringSync()), isNotEmpty,
            reason: l.id);
      }
    }
  });

  test('Thema und Frage des Tages wechseln und sind für alle gleich', () {
    final tag = DateTime(2026, 12, 13);
    expect(themaDesTages(tag).titel,
        themaDesTages(tag.add(const Duration(hours: 20))).titel);
    final monat = [
      for (var i = 0; i < 28; i++) themaDesTages(DateTime(2026, 12, 1 + i)),
    ];
    expect({for (final t in monat) t.titel}, hasLength(28));
    for (final t in monat) {
      expect(t.kurz.trim(), isNotEmpty, reason: t.titel);
      expect(t.weg != null || t.geo.isNotEmpty, isTrue, reason: t.titel);
    }
    expect(
        {for (var i = 0; i < 21; i++) materieFrage(DateTime(2026, 1, 1 + i))},
        hasLength(materieFragen.length));
    expect(ersterSatz('Ein Satz, der lang genug ist. Und noch einer.'),
        'Ein Satz, der lang genug ist.');
  });

  test('Originaldokumente sind Papiere, nicht Seiten darüber', () {
    expect(originaldokumente.length, greaterThan(20));
    expect({for (final d in originaldokumente) d.url},
        hasLength(originaldokumente.length));
    expect(istOriginal('https://de.wikipedia.org/wiki/CIA'), isFalse);
    expect(istOriginal('https://www.cia.gov/readingroom/document/1'), isTrue);
    expect(istOriginal('https://beispiel.de/bericht.pdf'), isFalse);
    for (final d in originaldokumente) {
      expect(verweisGibtEs(d.weg), isTrue, reason: d.weg.id);
    }
  });

  test('Dokus: elfstellige Kennung, nichts doppelt', () {
    expect(
        {for (final d in freieDokus) d.videoId}, hasLength(freieDokus.length));
    for (final d in freieDokus) {
      expect(d.videoId, matches(RegExp(r'^[\w-]{11}$')), reason: d.titel);
    }
  });

  test('Nachrichten im Chat führen nur zu Seiten, die es gibt', () {
    expect(toolPage('Thema des Tages: X\nkurz\napp:artikel/mat_001', 'L')?.id,
        'mat_001');
    expect(toolPage('Buchstelle: X\napp:buch/gibt-es-nicht', 'L'), isNull);
    expect(toolPage('Buchstelle: X', 'L'), isNull);
  });

  test('gemeinsam lesen: Kennungen passen auf die Leitung', () {
    for (final welt in ['materie', 'energie', 'vorhang', 'ursprung']) {
      final werke = liveReadingWorks(welt);
      expect(werke, isNotEmpty, reason: welt);
      expect({for (final w in werke) w.id}, hasLength(werke.length));
      for (final w in werke) {
        expect(
            LiveReading.fromWire(
                {'lehre': w.id, 'ch': 0, 'p': 0}, 'ana', 'Ana'),
            isNotNull,
            reason: w.id);
      }
    }
  });

  testWidgets('jede Seite passt auf ein schmales Handy', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 4000);
    addTearDown(tester.view.reset);
    Future<void> zeige(Widget seite) async {
      await tester.pumpWidget(MaterialApp(
        key: UniqueKey(),
        home: MediaQuery(
          data: const MediaQueryData(
              size: Size(360, 4000), textScaler: TextScaler.linear(1.3)),
          child: seite,
        ),
      ));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
    }

    await zeige(const ResearchTimelineScreen());
    await zeige(EnthuellungScreen(enthuellungen.first));
    await zeige(const HiddenFactsScreen());
    await zeige(const GeheimeKarteScreen());
    await zeige(BesondererOrtScreen(besondereOrte.first,
        besucht: false, onBesucht: (_) {}));
    await zeige(VierLinsenScreen(
        topic: CrossWorldTopicsService.ergaenzt(const []).first));
    await zeige(const LehreBibliothekScreen(world: WBWorld.materie));
    await zeige(SecretLibraryScreen(
        lader: (_) async => [
              {
                'id': '1',
                'title': 'Meditationen über die Erste Philosophie',
                'author': 'René Descartes',
                'summary': 'Worauf kann ich mich verlassen?',
              },
            ]));
    for (final text in [
      'Thema des Tages: MK-Ultra\nWie die CIA forschte\napp:artikel/mat_001',
      'Originaldokument: Bericht des Church-Ausschusses\nAus: MK-Ultra\n'
          'https://www.cia.gov/readingroom/document/1\napp:artikel/mat_001',
      'Buchstelle: Die Psychologie der Massen\n„Ein langer Absatz."\nLe Bon',
    ]) {
      final art = ToolKind.values.firstWhere((k) => text.startsWith(k.start));
      await zeige(Scaffold(
        body: ChatToolCard(
            id: 'x',
            kind: art,
            text: text,
            world: 'materie',
            accent: const Color(0xFF2F8BFF),
            sent: DateTime(2026)),
      ));
    }
  });
}
