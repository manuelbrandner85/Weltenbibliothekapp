// Preview pictures: lord of the year, tarot birth cards, book oracle, new
// moon wishes and the shared list of people.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/models/energie_profile.dart';
import 'package:weltenbibliothek/screens/energie/buchorakel_screen.dart';
import 'package:weltenbibliothek/screens/energie/calculators/biorhythm_chart_screen.dart';
import 'package:weltenbibliothek/screens/energie/jahresherrscher_screen.dart';
import 'package:weltenbibliothek/screens/energie/neumond_wuensche_screen.dart';
import 'package:weltenbibliothek/screens/energie/spirit_people_screen.dart';
import 'package:weltenbibliothek/screens/energie/tarot_geburtskarte_screen.dart';
import 'package:weltenbibliothek/services/buecher_service.dart';
import 'package:weltenbibliothek/services/neumond_wuensche.dart';
import 'package:weltenbibliothek/services/spirit_people.dart';
import 'package:weltenbibliothek/services/sqlite_storage_service_io.dart';
import 'package:weltenbibliothek/widgets/energie/geburt_seite.dart';

import 'memory_database.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

final _ich = SpiritPerson(
  id: 'me',
  firstName: 'Maria',
  lastName: 'Muster',
  birthDate: DateTime(1990, 6, 15),
  hour: 12,
  minute: 30,
  place: 'Berlin',
  latitude: 52.52,
  longitude: 13.405,
);

final _tom = SpiritPerson(
  id: 'tom',
  firstName: 'Tom',
  lastName: 'Beispiel',
  birthDate: DateTime(1982, 1, 1),
);

/// The real books of the repository.
class _EchteBuecher extends BuecherService {
  bool netz = true;

  @override
  Future<BuchInhalt> laden(String id) async {
    if (!netz) throw BuchFehler.keinNetz;
    return leseBuch(
        File('pages_extra/buecher/texte/$id.json').readAsBytesSync());
  }

  @override
  Future<Set<String>> aufDemHandy() async => {};
}

void main() {
  final buecher = _EchteBuecher();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SqliteStorageService.instance.database = MemoryDatabase();
    final EnergieProfile profil = _ich.alsProfil;
    await werkstattSetUp(prefs: {
      'sp_energie_profile': jsonEncode(profil.toJson()),
      NeumondWuensche.schluessel: jsonEncode([
        Wunsch(
          id: 'a',
          text: 'Ich nehme mir jeden Abend eine halbe Stunde nur für mich.',
          am: DateTime(2026, 12, 9, 19),
        ).toJson(),
        Wunsch(
          id: 'b',
          text: 'Ich finde eine Arbeit, die mir Freude macht.',
          am: DateTime(2026, 11, 9, 20),
        ).toJson(),
        Wunsch(
          id: 'c',
          text: 'Ich versöhne mich mit meiner Schwester.',
          am: DateTime(2026, 10, 11, 20),
          stand: WunschStand.erfuellt,
          gedanke: 'Ein Anruf hat gereicht.',
          zuletzt: DateTime(2026, 10, 26),
        ).toJson(),
      ]),
    });
    await interAlsAsset();
    BuecherService.instance = buecher;
    await SpiritPeople.save(_tom);
    await SpiritPeople.save(SpiritPerson(
      id: 'lea',
      firstName: 'Lea',
      birthDate: DateTime(2015, 9, 3),
      hour: 7,
      minute: 45,
      place: 'Ulm',
      latitude: 48.4,
      longitude: 9.99,
    ));
  });

  final now = DateTime(2026, 12, 20, 15);
  final ich = GeburtDaten(person: _ich, istIch: true);
  final tom = GeburtDaten(person: _tom, istIch: false);

  final screens = <String, Widget>{
    'jahresherrscher': JahresherrscherScreen(daten: ich, jetzt: now),
    'jahresherrscher_ohne_zeit':
        JahresherrscherScreen(daten: tom, jetzt: now),
    'tarot_geburtskarte': TarotGeburtskarteScreen(daten: ich),
    'tarot_geburtskarte_narr': TarotGeburtskarteScreen(daten: tom),
    'neumond_wuensche': NeumondWuenscheScreen(jetzt: now),
    'meine_menschen': const SpiritPeopleScreen(),
    'mensch_waehlen': const SpiritPeopleScreen(pick: true),
    'biorhythmus_fuer_wen': const BiorhythmChartScreen(),
  };
  for (final e in screens.entries) {
    testWidgets(e.key, (tester) async {
      await werkstattShot(tester, 'v36_${e.key}', e.value,
          height: e.key.startsWith('me') || e.key.startsWith('bio')
              ? 2340
              : 6800,
          folder: 'spirit');
    });
  }

  testWidgets('neumond_rueckblick', (tester) async {
    await werkstattShot(
        tester, 'v36_neumond_rueckblick', NeumondWuenscheScreen(jetzt: now),
        height: 5200, folder: 'spirit', open: () async {
      await tester.ensureVisible(find.text('Zurückschauen'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Zurückschauen'));
    });
  });

  testWidgets('buchorakel', (tester) async {
    buecher.netz = true;
    await werkstattShot(
        tester, 'v36_buchorakel', BuchorakelScreen(zufall: Random(4)),
        height: 4200, folder: 'spirit', open: () async {
      await tester.tap(find.text('Buch aufschlagen'));
    });
  });

  testWidgets('buchorakel_offline', (tester) async {
    buecher.netz = false;
    await werkstattShot(
        tester, 'v36_buchorakel_offline', BuchorakelScreen(zufall: Random(4)),
        height: 3000, folder: 'spirit', open: () async {
      await tester.tap(find.text('Buch aufschlagen'));
    });
    buecher.netz = true;
  });
}
