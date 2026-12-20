// Preview pictures of the shared world map: map, place page, guided tour
// and the admin area "Karten". Sample data only, no backend.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:weltenbibliothek/data/karten_orte_mehr.dart';
import 'package:weltenbibliothek/data/karten_videos.dart';
import 'package:weltenbibliothek/screens/shared/admin/karten_admin_section.dart';
import 'package:weltenbibliothek/services/karten_daten_service.dart';
import 'package:weltenbibliothek/widgets/karten/karten_tab.dart';
import 'package:weltenbibliothek/widgets/karten/karten_welten.dart';
import 'package:weltenbibliothek/data/unified_map_data.dart';
import 'package:weltenbibliothek/screens/energie/energie_karte_tab_pro.dart';
import 'package:weltenbibliothek/screens/shared/unified_world_map_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/ursprung_map_tab.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

const _gold = Color(0xFFEBBE3A);

/// Like [werkstattShot], but [vorher] may tap around before the picture.
Future<void> _shot(WidgetTester tester, String name, Widget screen,
    {double height = 2340,
    Future<void> Function(WidgetTester t)? vorher}) async {
  tester.view.physicalSize = Size(1080, height);
  tester.view.devicePixelRatio = 2.75;
  tester.view.padding = const FakeViewPadding(top: 88);
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  await tester.pumpWidget(RepaintBoundary(
    key: key,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: screen,
    ),
  ));
  Future<void> warten() async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  await warten();
  if (vorher != null) {
    await vorher(tester);
    await warten();
  }
  await tester.runAsync(() async {
    final box =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await box.toImage(pixelRatio: 1.5);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('build/shots/karten/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 30));
}

Widget _vorhangKarte() => Scaffold(
      backgroundColor: const Color(0xFF0D0B0A),
      body: KartenTab(
        world: WBWorld.vorhang,
        titel: 'Machtzentren',
        orte: vorhangOrte,
        farbe: const Color(0xFFFFDE66),
        flaeche: const Color(0xFF0F0809),
        punkteTitel: 'Zahlen und Eigentümer',
        leuteTitel: 'Personen',
        netzLaden: false,
        kacheln: false,
        kategorien: const [
          KartenKategorie('thinktank', 'Denkfabriken und Politik', Icons.groups,
              Color(0xFFFFDE66)),
          KartenKategorie(
              'finance', 'Geld', Icons.account_balance, Color(0xFFFFB300)),
          KartenKategorie(
              'media', 'Medien', Icons.newspaper, Color(0xFFE57368)),
          KartenKategorie('intel', 'Geheimdienste und Militär', Icons.shield,
              Color(0xFF90A4AE)),
          KartenKategorie(
              'secret', 'Bünde und Orden', Icons.lock, Color(0xFFA98BE0)),
        ],
      ),
    );

Widget _materieKarte() => Scaffold(
      backgroundColor: const Color(0xFF070808),
      body: KartenTab(
        world: WBWorld.materie,
        titel: 'Weltgeschichte und Macht',
        orte: materieOrte,
        kategorien: materieKategorien,
        farbe: const Color(0xFF2979FF),
        flaeche: const Color(0xFF0F1011),
        punkteTitel: 'Wichtige Punkte',
        leuteTitel: 'Beteiligte',
        startMitte: const LatLng(50, 10),
        startZoom: 4,
        netzLaden: false,
        kacheln: false,
      ),
    );

void main() {
  setUpAll(() async {
    await werkstattSetUp();
    // Pictures are cached on disk; tests have no real folders.
    final tmp = Directory.systemTemp.createTempSync('karten_shots');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => tmp.path);
    GoogleFonts.config.allowRuntimeFetching = false;
    await interAlsAsset();
  });

  testWidgets('map with markers and lines', (tester) async {
    await _shot(tester, 'karte_vorhang', _vorhangKarte(),
        vorher: (t) async {
      await t.tap(find.byTooltip('Verbindungen zeigen'));
    });
  });

  testWidgets('Ursprung map with filters and files', (tester) async {
    await _shot(
        tester,
        'karte_ursprung',
        const Scaffold(
          backgroundColor: Color(0xFF070606),
          body: UrsprungMapTab(vorschau: true),
        ));
  });

  testWidgets('Energie map with ley lines', (tester) async {
    await _shot(tester, 'karte_energie',
        const Scaffold(body: EnergieKarteTabPro(vorschau: true)));
  });

  testWidgets('menu with all topics', (tester) async {
    await _shot(tester, 'karte_menue', _materieKarte(), vorher: (t) async {
      await t.tap(find.text('Themen'));
    });
  });

  testWidgets('map of all four worlds', (tester) async {
    await _shot(tester, 'vier_welten',
        const UnifiedWorldMapScreen(world: 'energie', kacheln: false),
        vorher: (t) async {
      await t.tap(find.text('Welten'));
      await t.pump(const Duration(milliseconds: 400));
      for (final l in [MapLayers.symbolorte, MapLayers.historisch]) {
        await t.tap(find.text(l.label));
        await t.pump(const Duration(milliseconds: 200));
      }
      await t.tap(find.byTooltip('Auswahl schließen'));
    });
  });

  testWidgets('four worlds, close up', (tester) async {
    await _shot(
        tester,
        'vier_welten_nah',
        const UnifiedWorldMapScreen(
            world: 'energie', lat: 51.2, lon: -1.9, kacheln: false));
  });

  testWidgets('additional place', (tester) async {
    final ort = mehrOrte('energie').firstWhere((o) => o.punkte.length > 2);
    await _shot(
      tester,
      'ort_neu',
      Scaffold(
        backgroundColor: const Color(0xFF070608),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: KartenOrtText(
              ort: ort,
              world: WBWorld.energie,
              farbe: const Color(0xFFAD22C5),
              punkteTitel: 'Was dazu bekannt ist',
              leuteTitel: 'Personen',
              kategorie: kartenKategorie('energie', ort.category).label,
            ),
          ),
        ),
      ),
    );
  });

  testWidgets('time slider', (tester) async {
    await _shot(tester, 'karte_zeitleiste', _materieKarte(),
        vorher: (t) async {
      await t.tap(find.byTooltip('Zeitleiste'));
    });
  });

  testWidgets('place page', (tester) async {
    final ort = kartenOrteDerWelt('materie')
        .firstWhere((o) => o.name == 'Sender Gleiwitz - Überfall 1939');
    await _shot(
      tester,
      'ort_seite',
      Scaffold(
        backgroundColor: const Color(0xFF070808),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: KartenOrtText(
              ort: ort,
              world: WBWorld.materie,
              farbe: const Color(0xFF2979FF),
              punkteTitel: 'Wichtige Punkte',
              leuteTitel: 'Beteiligte',
              kategorie: 'Falsche Flagge',
            ),
          ),
        ),
      ),
      height: 5200,
    );
  });

  testWidgets('guided tour', (tester) async {
    await _shot(tester, 'tour', _materieKarte(), vorher: (t) async {
      await t.tap(find.byTooltip('Geführte Touren'));
      await t.pump(const Duration(milliseconds: 600));
      await t.tap(find.text('Wie Kriege begannen'));
      await t.pump(const Duration(milliseconds: 800));
      final zu = find.byTooltip('Schließen');
      if (zu.evaluate().isNotEmpty) await t.tap(zu.first);
    });
  });

  final vorschlaege = [
    KartenVorschlag.ausJson({
      'id': '1',
      'welt': 'energie',
      'name': 'Kloster Maulbronn',
      'beschreibung': 'Das am besten erhaltene Kloster des Mittelalters '
          'nördlich der Alpen, seit 1993 Weltkulturerbe der UNESCO.',
      'quelle': 'https://de.wikipedia.org/wiki/Kloster_Maulbronn',
      'kategorie': 'sacredSites',
      'lat': 49.0004,
      'lng': 8.8131,
      'status': 'offen',
    }),
    KartenVorschlag.ausJson({
      'id': '2',
      'welt': 'materie',
      'name': 'Bunker Valentin',
      'beschreibung': 'U-Boot-Bunker bei Bremen, von Zwangsarbeitern gebaut, '
          'heute ein Denkort.',
      'quelle': 'https://de.wikipedia.org/wiki/U-Boot-Bunker_Valentin',
      'kategorie': 'wars',
      'lat': 53.2131,
      'lng': 8.5039,
      'status': 'offen',
    }),
  ];

  testWidgets('admin suggestions', (tester) async {
    await _shot(
      tester,
      'admin_vorschlaege',
      Scaffold(
        backgroundColor: const Color(0xFF0A0907),
        body: SafeArea(
          child: KartenAdminSection(accent: _gold, demo: vorschlaege),
        ),
      ),
    );
  });

  testWidgets('admin videos', (tester) async {
    final id = kartenVideos.keys.first;
    await _shot(
      tester,
      'admin_videos',
      Scaffold(
        backgroundColor: const Color(0xFF0A0907),
        body: SafeArea(
          child: KartenAdminSection(
            accent: _gold,
            demo: vorschlaege,
            demoVideos: [
              KartenVideoWahl('Stonehenge', id, kartenVideos[id]!),
            ],
          ),
        ),
      ),
      vorher: (t) async {
        await t.tap(find.text('Videos'));
      },
    );
  });
}
