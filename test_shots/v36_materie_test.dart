// Preview pictures of Materie: tools by question, start page, calculated
// chances, open questions, Macht-Netz, Quervergleich and the live point.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/data/tresor/tresor_look.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_remote_asset.dart';
import 'package:weltenbibliothek/screens/materie/event_predictor_screen.dart';
import 'package:weltenbibliothek/screens/materie/home_tab_v5.dart';
import 'package:weltenbibliothek/screens/materie/power_network_mapper_screen.dart';
import 'package:weltenbibliothek/screens/materie/tools/osint_tools_hub.dart';
import 'package:weltenbibliothek/screens/research/cross_reference_screen.dart';
import 'package:weltenbibliothek/services/ereignis_aussichten.dart';
import 'package:weltenbibliothek/services/macht_netz_service.dart';
import 'package:weltenbibliothek/widgets/karten/karten_live_pin.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

/// Values as the sources gave them on 20 December 2026.
class _Aussichten extends EreignisAussichten {
  const _Aussichten();

  static BebenAussicht _b(String was, String wann, int anzahl, int tage) =>
      BebenAussicht(
        was: was,
        zeitraum: wann,
        anzahl: anzahl,
        prozent:
            chanceInProzent(anzahl: anzahl, beobachtet: 18616, tage: tage),
      );

  @override
  Future<List<BebenAussicht>> beben() async => [
        _b('Stärke 7 oder mehr, weltweit', 'in den nächsten 30 Tagen', 711, 30),
        _b('Stärke 8 oder mehr, weltweit', 'in den nächsten 12 Monaten', 40,
            365),
        _b('Stärke 6 oder mehr, Europa und Mittelmeer',
            'in den nächsten 12 Monaten', 126, 365),
      ];

  @override
  Future<SonnenAussicht> sonne() async =>
      SonnenAussicht(DateTime(2026, 12, 19), const [1, 1, 1], const [1, 1, 1]);

  @override
  Future<SturmAussicht> sturm() async =>
      SturmAussicht(3.33, DateTime.utc(2026, 12, 22, 21));
}

class _Tipps extends TippQuelle {
  const _Tipps();

  @override
  bool get angemeldet => true;

  @override
  Future<TippDaten> laden() async => const TippDaten(
        {
          'beben-staerke-8-2027': TippStand(14, 5),
          'uno-mitglieder-2028': TippStand(3, 9),
          'euro-krise-2': TippStand(6, 0),
        },
        {'beben-staerke-8-2027': true},
      );
}

class _Netz extends MachtNetzService {
  const _Netz();

  @override
  Future<List<MachtDetail>> details(String id) async => const [
        MachtDetail('Geschäftsführung', ['Satya Nadella']),
        MachtDetail('Gründung', ['Bill Gates', 'Paul Allen']),
      ];
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
    await Supabase.initialize(
      url: 'https://example.invalid',
      anonKey: 'test',
      authOptions: const FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
        detectSessionInUri: false,
      ),
    );
  });

  testWidgets('tools by question', (tester) async {
    await werkstattShot(tester, 'v36_werkzeuge', const OsintToolsHub(),
        height: 4800, folder: '');
  });

  testWidgets('start page', (tester) async {
    WBRemoteAsset.legeHin(tresorBild('kachel'),
        File('pages_extra/tresor/kachel.webp').readAsBytesSync());
    await werkstattShot(
      tester,
      'v36_materie_start',
      Scaffold(body: MaterieHomeTabV5(onSwitchTab: (_) {})),
      height: 4200,
      folder: '',
    );
  });

  for (final (reiter, name) in [
    (0, 'v36_vorhersage_aussichten'),
    (1, 'v36_vorhersage_tippen'),
    (3, 'v36_vorhersage_alle_tipps'),
  ]) {
    testWidgets(name, (tester) async {
      await werkstattShot(
        tester,
        name,
        EventPredictorScreen(
            aussichten: const _Aussichten(),
            tipps: const _Tipps(),
            reiter: reiter),
        height: 4200,
        folder: '',
      );
    });
  }

  testWidgets('net', (tester) async {
    await werkstattShot(
      tester,
      'v36_machtnetz',
      const PowerNetworkMapperScreen(service: _Netz()),
      folder: '',
    );
  });

  testWidgets('net, one entry', (tester) async {
    await werkstattShot(
      tester,
      'v36_machtnetz_eintrag',
      const PowerNetworkMapperScreen(service: _Netz()),
      folder: '',
      open: () async {
        await tester.enterText(find.byType(TextField), 'Microsoft');
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(find.textContaining('Softwarefirma'));
      },
    );
  });

  testWidgets('cross check', (tester) async {
    await werkstattShot(
        tester, 'v36_quervergleich', const CrossReferenceScreen(),
        folder: '');
  });

  testWidgets('choice for the own live point', (tester) async {
    await werkstattShot(
      tester,
      'v36_mein_punkt',
      Scaffold(
        backgroundColor: const Color(0xFF12161C),
        body: Center(
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () => kartenLivePunktWaehlen(context,
                  farbe: const Color(0xFF8FB8FF),
                  flaeche: const Color(0xFF0D1420)),
              child: const Text('Mein Punkt'),
            ),
          ),
        ),
      ),
      folder: '',
      open: () => tester.tap(find.text('Mein Punkt')),
    );
  });
}
