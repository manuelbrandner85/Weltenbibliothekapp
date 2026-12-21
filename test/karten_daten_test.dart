import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie_kraftorte.dart';
import 'package:weltenbibliothek/data/karten_modell.dart';
import 'package:weltenbibliothek/data/karten_videos.dart';
import 'package:weltenbibliothek/data/materie_locations.dart';
import 'package:weltenbibliothek/data/materie_ufo_orte.dart';
import 'package:weltenbibliothek/data/ursprung_research_sites.dart';
import 'package:weltenbibliothek/data/vorhang_power_centers.dart';
import 'package:weltenbibliothek/widgets/karten/karten_bausteine.dart';
import 'package:weltenbibliothek/widgets/karten/karten_ort_seite.dart';
import 'package:weltenbibliothek/widgets/karten/karten_tab.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';

KartenOrt _ort(String welt, String name) {
  final ort = kartenOrtFinden(welt, name);
  expect(ort, isNotNull, reason: '$welt: $name');
  return ort!;
}

/// Pictures come from the network, which tests do not have.
KartenOrt _ohneBild(KartenOrt o) => KartenOrt(
      name: o.name,
      badge: o.badge,
      founded: o.founded,
      influence: o.influence,
      description: o.description,
      category: o.category,
      land: o.land,
      lat: o.lat,
      lng: o.lng,
      punkte: o.punkte,
      leute: o.leute,
      verbindungen: o.verbindungen,
      quellen: o.quellen,
      akten: o.akten,
      auch: o.auch,
    );

void main() {
  final karten = <String, List<KartenOrt>>{
    'materie': [
      for (final o in allMaterieLocations) kartenOrtFinden('materie', o.name)!,
      ...materieUfoOrte,
    ],
    'energie': [
      for (final o in allEnergieLocations) kartenOrtFinden('energie', o.name)!,
    ],
    'vorhang': allVorhangCenters,
    'ursprung': allUrsprungSites,
  };

  test('every place stands on its map once, old names point to one place', () {
    for (final MapEntry(key: welt, value: orte) in karten.entries) {
      final namen = [
        for (final o in orte) ...{o.name, ...o.alteNamen},
      ];
      expect(namen.toSet().length, namen.length, reason: welt);
      for (final o in orte) {
        expect(o.lat, inInclusiveRange(-90, 90), reason: o.name);
        expect(o.lng, inInclusiveRange(-180, 180), reason: o.name);
        for (final alt in o.alteNamen) {
          expect(_ort(welt, alt).name, o.name);
        }
      }
    }
  });

  test('earlier bookmarks of merged places still work', () {
    for (final (alt, neu) in [
      ('Mount Kailash - Tibet', 'Kailash'),
      ('Machu Picchu - Peru', 'Machu Picchu'),
      ('Sedona Vortexe - Arizona', 'Sedona'),
      ('Glastonbury Tor - Sakral-Chakra', 'Glastonbury'),
    ]) {
      expect(_ort('energie', alt).name, neu);
    }
  });

  test('texts are long enough, have sources and no stamps', () {
    final stempel = RegExp(
      r'\b(belegt|unbelegt|umstritten\w*|Gerüchte?|Mythos|Verschwörungstheorien?|widerlegt)\b'
      r'|[\u{1F300}-\u{1FAFF}]',
      unicode: true,
    );
    final ersatz = RegExp(r'\b(fuer|ueber|koennen|moeglich|waehrend)\b');
    for (final MapEntry(key: welt, value: orte) in karten.entries) {
      for (final o in orte) {
        final grund = '$welt: ${o.name}';
        expect(o.description.length, greaterThan(200), reason: grund);
        final texte = [
          o.badge,
          o.founded,
          o.description,
          o.influence,
          ...o.punkte,
          ...o.leute,
          for (final v in o.verbindungen) v.was,
        ].join('\n');
        expect(stempel.firstMatch(texte)?[0], isNull, reason: grund);
        expect(ersatz.firstMatch(texte)?[0], isNull, reason: grund);
        final links = [
          for (final q in o.quellen) KartenQuelle.lesen(q).url,
        ].where((u) => u.isNotEmpty);
        expect(links, isNotEmpty, reason: grund);
        expect(links.every((u) => u.startsWith('https://')), isTrue,
            reason: grund);
      }
    }
  });

  test('connections run both ways and name year and source', () {
    for (final orte in [allVorhangCenters, allUrsprungSites]) {
      final nachName = {for (final o in orte) o.name: o};
      for (final o in orte) {
        for (final v in o.verbindungen) {
          final ziel = nachName[v.ziel];
          expect(ziel, isNotNull, reason: '${o.name} > ${v.ziel}');
          expect(ziel!.verbindungen.any((z) => z.ziel == o.name), isTrue,
              reason: '${v.ziel} > ${o.name}');
          expect(v.jahr, isNotEmpty, reason: '${o.name} > ${v.ziel}');
          expect(KartenQuelle.lesen(v.quelle).url, startsWith('https://'));
        }
      }
    }
  });

  test('files, videos and ways to other maps exist', () {
    for (final MapEntry(key: welt, value: orte) in karten.entries) {
      for (final o in orte) {
        for (final id in o.akten) {
          expect(kartenAkte(id), isNotNull, reason: '${o.name}: $id');
        }
        for (final id in o.videos) {
          expect(kartenVideos[id], isNotNull, reason: '${o.name}: $id');
        }
        for (final a in o.auch) {
          final [andere, name] = a.split('|');
          expect(andere, isNot(welt));
          expect(_ort(andere, name).auch, contains('$welt|${o.name}'),
              reason: '${o.name} > $a');
        }
      }
    }
    final benutzt = {
      for (final orte in karten.values)
        for (final o in orte) ...o.videos,
    };
    expect(kartenVideos.keys.toSet(), benutzt);
  });

  test('search finds names, people and countries', () {
    bool findet(String s, String name) =>
        allVorhangCenters.any((o) => o.name == name && o.passt(s));
    expect(findet('bilderberg', 'Bilderberg-Konferenz'), isTrue);
    expect(findet('klaus schwab', 'Weltwirtschaftsforum'), isTrue);
    expect(findet('schweiz', 'Bank für Internationalen Zahlungsausgleich'),
        isTrue);
    expect(findet('xyz123', 'Vatikan'), isFalse);
  });

  group('Ansicht', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      GoogleFonts.config.allowRuntimeFetching = false;
    });

    Future<void> zeig(WidgetTester tester, Widget seite) async {
      const size = Size(360, 4000);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
              size: size, textScaler: TextScaler.linear(1.3)),
          child: seite,
        ),
      ));
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('texts of all places fit on 360 px with large type',
        (tester) async {
      for (final MapEntry(key: welt, value: orte) in karten.entries) {
        for (final o in orte) {
          await zeig(
            tester,
            Scaffold(
              body: SingleChildScrollView(
                key: ValueKey('$welt${o.name}'),
                child: KartenOrtText(
                  ort: _ohneBild(o),
                  world: WBWorld.values.byName(welt),
                  farbe: Colors.amber,
                  punkteTitel: 'Zahlen und Eigentümer',
                  leuteTitel: 'Personen',
                ),
              ),
            ),
          );
          expect(tester.takeException(), isNull, reason: '$welt: ${o.name}');
        }
      }
    });

    testWidgets('a place opens as a page', (tester) async {
      await zeig(
        tester,
        KartenOrtSeite(
            welt: 'vorhang', ort: _ort('vorhang', 'Associated Press')),
      );
      expect(find.text('Verbindungen'), findsOneWidget);
      expect(find.text('Selbst nachlesen'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
