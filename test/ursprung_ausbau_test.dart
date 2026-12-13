// The content of the world Ursprung that ships with the app: timeline, great
// questions, old texts, nature, peoples, sky, physics and lesson videos.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/config/enhanced_app_themes.dart';
import 'package:weltenbibliothek/data/akten/akten_modell.dart';
import 'package:weltenbibliothek/data/erklaert/erklaert_modell.dart';
import 'package:weltenbibliothek/data/ursprung/alte_texte.dart';
import 'package:weltenbibliothek/data/ursprung/grosse_fragen.dart';
import 'package:weltenbibliothek/data/ursprung/grosse_fragen_modell.dart';
import 'package:weltenbibliothek/data/ursprung/himmel_bilder.dart';
import 'package:weltenbibliothek/data/ursprung/lektion_videos.dart';
import 'package:weltenbibliothek/data/ursprung/originalakten.dart';
import 'package:weltenbibliothek/data/ursprung/ursprung_erklaert.dart';
import 'package:weltenbibliothek/data/ursprung/zeitleiste.dart';
import 'package:weltenbibliothek/data/ursprung_knowledge_data.dart';
import 'package:weltenbibliothek/screens/shared/erklaert/erklaert_screen.dart';
import 'package:weltenbibliothek/screens/shared/erklaert/verweis_zeile.dart';
import 'package:weltenbibliothek/screens/ursprung/alte_texte_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/draussen_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/grosse_fragen_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/planet/planetenmuster_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/ursprung_timeline_screen.dart';
import 'package:weltenbibliothek/services/fragen_spur.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';

Iterable<ErklaertThema> get _themen => ursprungBereiche.expand((b) => b.themen);

Iterable<AktenBild> get _bilder => [
      ...gatewaySeiten,
      ...fernwahrnehmungSkizzen,
      ...originalseitenZurLektion.values.expand((l) => l),
      ...zeitleiste.expand((e) => e.bilder),
      ...alteWerke.map((w) => w.bild).nonNulls,
      ...planetenBilder.values,
      ...sternschnuppenBilder.values,
      ...phaenomenBilder.values,
      finsternisBild,
      for (final f in grosseFragen) ...[
        if (f.titelbild != null) f.titelbild!,
        for (final a in f.ebenen) ...a.bilder,
      ],
      for (final t in _themen) ...[
        if (t.titelbild != null) t.titelbild!,
        for (final a in t.abschnitte) ...a.bilder,
      ],
    ];

Iterable<AktenAbschnitt> get _abschnitte => [
      ..._themen.expand((t) => t.abschnitte),
      ...grosseFragen.expand((f) => f.ebenen),
    ];

/// Own sentences; the old texts speak for themselves.
Map<String, String> get _texte => {
      for (final e in zeitleiste)
        'zeit ${e.id}': '${e.titel} ${e.kurz} ${e.text}',
      for (final f in grosseFragen) 'frage ${f.id}': '${f.titel} ${f.kurz}',
      for (final t in _themen) 'thema ${t.id}': '${t.titel} ${t.kurz}',
      for (final a in _abschnitte) 'abschnitt ${a.titel}': a.text,
      for (final w in alteWerke) 'werk ${w.text.info.id}': w.kurz,
      for (final b in _bilder) 'bild ${b.datei}': b.text,
      for (final v in lektionVideos.values.expand((l) => l))
        'video ${v.url}': v.hinweis,
    };

Future<void> _zeige(WidgetTester t, Widget seite) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(360, 780);
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    theme: EnhancedAppThemes.darkTheme,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: const TextScaler.linear(1.3)),
      child: child!,
    ),
    home: seite,
  ));
  await t.pump(const Duration(seconds: 1));
  expect(t.takeException(), isNull);
  // Through the whole page, so that every part is laid out once.
  final liste = find.byType(Scrollable).first;
  for (var i = 0; i < 12; i++) {
    await t.drag(liste, const Offset(0, -600), warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 300));
    expect(t.takeException(), isNull);
  }
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 1));
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FragenSpur.instance.zuruecksetzen();
  });

  test('every id exists once', () {
    for (final ids in [
      [for (final e in zeitleiste) e.id],
      [for (final f in grosseFragen) f.id],
      [for (final w in alteWerke) w.text.info.id],
      [for (final a in ursprungKnowledgeDatabase) a.id],
      [
        for (final b in ursprungBereiche) ...[
          b.id,
          for (final t in b.themen) '${b.id}/${t.id}',
        ],
      ],
    ]) {
      expect(ids.toSet(), hasLength(ids.length));
    }
  });

  test('pictures are there, small, and name their origin', () {
    for (final b in _bilder) {
      final datei = File('pages_extra/${b.datei}');
      expect(datei.existsSync(), isTrue, reason: b.datei);
      expect(datei.lengthSync(), lessThanOrEqualTo(250 * 1024),
          reason: b.datei);
      expect(b.text.trim(), isNotEmpty, reason: b.datei);
      expect(b.herkunft.trim(), isNotEmpty, reason: b.datei);
      expect(b.url, startsWith('https://'), reason: b.datei);
    }
  });

  test('calm German without labels, real umlauts', () {
    final stempel =
        RegExp(r'\s[–—]\s|\b(belegt|unbelegt|Mythos|Gerücht|Blutlinie)\b');
    final ascii = RegExp(
        r'\b(fuer|ueber|koennen|muessen|waehrend|moeglich|grosse|Voelker)\b');
    _texte.forEach((id, text) {
      expect(text.trim(), isNotEmpty, reason: id);
      expect(stempel.firstMatch(text)?.group(0), isNull, reason: id);
      expect(ascii.firstMatch(text)?.group(0), isNull, reason: id);
    });
  });

  test('sources are secure links', () {
    final quellen = [
      ...zeitleiste.expand((e) => e.quellen),
      ..._abschnitte.expand((a) => a.quellen),
    ];
    for (final q in quellen) {
      expect(q.url, startsWith('https://'), reason: q.name);
    }
    for (final e in zeitleiste) {
      expect(e.quellen, isNotEmpty, reason: e.id);
    }
  });

  test('every way into the app leads somewhere', () {
    final wege = [
      for (final e in zeitleiste) ...e.verweise,
      for (final f in grosseFragen) ...f.verweise,
      for (final b in ursprungBereiche) ...b.verweise,
      for (final t in _themen) ...t.verweise,
      ...fragenAnderswo,
    ];
    for (final v in wege) {
      expect(verweisGibtEs(v), isTrue, reason: '${v.quelle}/${v.id}');
    }
  });

  test('the timeline runs forward', () {
    expect(zeitleiste.length, greaterThanOrEqualTo(60));
    for (var i = 1; i < zeitleiste.length; i++) {
      expect(zeitleiste[i].jahr, greaterThanOrEqualTo(zeitleiste[i - 1].jahr),
          reason: zeitleiste[i].id);
    }
  });

  test('five levels each, and every door opens', () {
    expect(grosseFragen, hasLength(10));
    for (final f in grosseFragen) {
      expect(f.ebenen, hasLength(ebenenNamen.length), reason: f.id);
      for (final s in f.spruenge) {
        expect(grosseFrage(s.frage), isNotNull, reason: f.id);
        expect(s.frage, isNot(f.id));
        expect(s.ab, inInclusiveRange(1, 5));
        expect(s.ebene, inInclusiveRange(1, 5));
      }
    }
  });

  test('the trail keeps each place once, with its note', () async {
    final spur = FragenSpur.instance;
    final id = grosseFragen.first.id;
    await spur.besuche(id, 1);
    await spur.besuche(id, 2);
    await spur.besuche(id, 1);
    await spur.eigeneFrage('  Warum träume ich?  ');
    await spur.notiere('$id/2', 'Das war neu.');
    expect(spur.punkte, hasLength(3));
    expect(spur.tiefe(id), 2);

    // As after a new start of the app.
    spur.zuruecksetzen();
    await spur.lade();
    expect(spur.punkte, hasLength(3));
    expect(spur.punkt('$id/2')!.notiz, 'Das war neu.');
    await spur.entferne('eigen/Warum träume ich?');
    expect(spur.punkte, hasLength(2));
    await spur.leere();
    expect(spur.punkte, isEmpty);
  });

  test('old texts have a German version and their sources', () {
    expect(alteWerke.length, greaterThanOrEqualTo(15));
    for (final w in alteWerke) {
      final t = w.text;
      final id = t.info.id;
      expect(altesWerk(id), same(w));
      expect(t.uebersetzung.join().trim(), isNotEmpty, reason: id);
      expect(t.quelleUebersetzung?.url, startsWith('http'), reason: id);
      expect(t.original.isNotEmpty || w.bild != null, isTrue, reason: id);
      if (t.original.isNotEmpty) {
        expect(t.quelleOriginal?.url, startsWith('http'), reason: id);
      }
    }
    expect(altesWerk('gibt_es_nicht'), isNull);
  });

  test('chosen videos belong to lessons and can be opened', () {
    final code = RegExp(r'^U-(QC-)?\d\d$');
    lektionVideos.forEach((lektion, videos) {
      expect(lektion, matches(code));
      expect(videos, isNotEmpty, reason: lektion);
      for (final v in videos) {
        expect(v.url, startsWith('https://'), reason: lektion);
        expect(v.url.contains('youtube.com'), v.videoId.length == 11,
            reason: v.url);
      }
    });
  });

  test('the planets come back to where their pattern began', () {
    expect(planetenMuster.map((p) => p.name), contains('Venus'));
    for (final p in planetenMuster) {
      // The meetings in these years are the loops of the figure.
      expect(p.jahre * 365.256 / p.begegnung, closeTo(p.schleifen, 0.15),
          reason: p.name);
      final weit = p.abstand + 1;
      final ende = p.ort(p.schleifen * p.begegnung).distance;
      expect(ende, closeTo(p.ort(0).distance, 0.01 * weit), reason: p.name);
    }
  });

  test('the search for places survives odd answers', () {
    expect(orteAus(null), isEmpty);
    expect(orteAus({'results': null}), isEmpty);
    expect(
      orteAus({
        'results': [
          {
            'name': 'Aachen',
            'country': 'Deutschland',
            'latitude': 50.8,
            'longitude': 6
          },
          {'name': 'ohne Ort'},
        ],
      }),
      [('Aachen, Deutschland', 50.8, 6.0)],
    );
  });

  testWidgets('the new pages fit a narrow phone', (t) async {
    await _zeige(t, const UrsprungTimelineScreen());
    await _zeige(
        t, ZeitEintragScreen(eintrag: zeitleiste[zeitleiste.length ~/ 2]));
    await _zeige(t, const AlteTexteScreen());
    await _zeige(t, AltTextScreen(werk: altesWerk('bereschit')!));
    await _zeige(t, AltTextScreen(werk: altesWerk('totenbuch')!));
    await _zeige(t, const PlanetenMusterScreen());
  });

  testWidgets('a question and the trail fit a narrow phone', (t) async {
    for (final ebene in [1, 5]) {
      await _zeige(
          t, GrosseFrageScreen(frage: grosseFragen.first, ebene: ebene));
    }
    await _zeige(t, const SpurenkarteScreen());
  });

  testWidgets('every explained topic fits a narrow phone', (t) async {
    for (final b in ursprungBereiche) {
      await _zeige(
          t, ErklaertBereichScreen(world: WBWorld.ursprung, bereich: b));
      for (final thema in b.themen) {
        await _zeige(
            t,
            ErklaertThemaScreen(
                world: WBWorld.ursprung, bereich: b, thema: thema));
      }
    }
  });
}
