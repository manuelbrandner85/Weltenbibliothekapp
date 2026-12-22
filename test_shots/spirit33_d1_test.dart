// Preview pictures of package D1: "Dein Überblick" with the whole picture,
// the Maya page with today's day next to yours, and the saved Human Design
// charts from both stores.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/models/energie_profile.dart';
import 'package:weltenbibliothek/screens/energie/calculators/human_design_tool_screen.dart';
import 'package:weltenbibliothek/screens/energie/calculators/spirit_profile_screen.dart';
import 'package:weltenbibliothek/screens/energie/weltzeichen_screens.dart';
import 'package:weltenbibliothek/services/chakra_verlauf.dart';
import 'package:weltenbibliothek/services/selbst_ergebnisse.dart';
import 'package:weltenbibliothek/services/spirit_people.dart';
import 'package:weltenbibliothek/services/spirit_store.dart';
import 'package:weltenbibliothek/services/sqlite_storage_service_io.dart';
import 'package:weltenbibliothek/widgets/energie/geburt_seite.dart';

import 'memory_database.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

final _profil = EnergieProfile(
  username: 'Sternenkind',
  firstName: 'Maria',
  lastName: 'Muster',
  birthDate: DateTime(1990, 6, 15),
  birthPlace: 'Berlin',
  birthTime: '12:30',
  birthLatitude: 52.52,
  birthLongitude: 13.405,
  timezoneOffsetHours: 2,
);

final _ich = GeburtDaten(
  istIch: true,
  geschlecht: 'female',
  person: SpiritPerson(
    id: 'me',
    firstName: 'Maria',
    birthDate: DateTime(1990, 6, 15),
    hour: 12,
    minute: 30,
    place: 'Berlin',
    latitude: 52.52,
    longitude: 13.405,
  ),
);

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp(prefs: {
      'sp_energie_profile': jsonEncode(_profil.toJson()),
      'chakra_scans_v1': [
        chakraScanRoh(
            [0.55, 0.6, 0.8, 0.9, 0.7, 0.65, 0.5], DateTime(2026, 12, 18, 9)),
      ],
      auraSchluessel: jsonEncode({
        'werte': {'farben': 'Grün'},
        'at': '2026-12-19T20:00:00.000',
      }),
    });
    await interAlsAsset();
    SqliteStorageService.instance.database = MemoryDatabase();
  });

  testWidgets('overview with the whole picture', (tester) async {
    await werkstattShot(tester, 'spirit33_d1_ueberblick',
        const SpiritProfileScreen(),
        height: 7200, folder: 'spirit');
  });

  testWidgets('Maya with today next to your day', (tester) async {
    await werkstattShot(tester, 'spirit33_d1_maya',
        MayaKeltenScreen(daten: _ich, jetzt: DateTime(2026, 12, 20, 15)),
        height: 6800, folder: 'spirit');
  });

  testWidgets('Human Design list from both stores', (tester) async {
    await SpiritStore.of('human_design_charts').insert({
      'label': 'Maria',
      'birth_date': '1990-06-15',
      'birth_time': '12:30:00',
      'birth_place': 'Berlin',
      'type': 'generator',
      'authority': 'sacral',
      'strategy': 'respond',
      'profile': '2/4',
      'defined_gates': [5, 15, 29, 46],
      'defined_centers': ['sacral', 'g'],
    }, onlyHere: true);
    await SpiritStore.of('spirit_readings').insert({
      'tool': 'human_design',
      'summary': '🌀 Projektor · 5/1',
      'result': {
        'birth_date': '1985-03-02T08:15:00.000',
        'type': 'projector',
        'authority': 'splenic',
        'strategy': 'wait_invitation',
        'profile': '5/1',
        'defined_centers': ['spleen', 'throat'],
        'defined_gates': [16, 48],
      },
    }, onlyHere: true);
    await werkstattShot(
        tester, 'spirit33_d1_hd_liste', const HumanDesignToolScreen(),
        height: 2600, folder: 'spirit');
  });
}
