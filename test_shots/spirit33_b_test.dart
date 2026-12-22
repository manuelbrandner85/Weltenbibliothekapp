// Preview pictures of package B (stars and moon): the moon calendar with the
// week and "what fits this moon", the birth chart with the aspect list, and
// the yearly horoscope with both tabs.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/energie/calculators/biorhythm_chart_screen.dart';
import 'package:weltenbibliothek/screens/energie/calculators/birth_chart_360_screen.dart';
import 'package:weltenbibliothek/screens/energie/calculators/moon_calendar_tool_screen.dart';
import 'package:weltenbibliothek/screens/energie/jahreshoroskop_screen.dart';
import 'package:weltenbibliothek/services/spirit_people.dart';
import 'package:weltenbibliothek/widgets/energie/geburt_seite.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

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

final _ohneZeit = GeburtDaten(
  istIch: false,
  person: SpiritPerson(
    id: 'x',
    firstName: 'Tom',
    birthDate: DateTime(2000, 2, 4),
  ),
);

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp(prefs: {
      'sp_energie_profile': jsonEncode({
        'username': 'test',
        'firstName': 'Maria',
        'lastName': 'Muster',
        'birthDate': '1990-05-17T00:00:00.000',
        'birthPlace': 'Berlin',
        'birthTime': '08:30',
        'birth_latitude': 52.52,
        'birth_longitude': 13.405,
        'timezone_offset_hours': 2,
      }),
    });
    await interAlsAsset();
  });

  final now = DateTime(2026, 12, 20, 15);

  testWidgets('mondkalender_heute', (tester) async {
    await werkstattShot(tester, 'b_mondkalender_heute',
        const MoonCalendarToolScreen(),
        height: 9000, folder: 'spirit');
  });

  testWidgets('mondkalender_garten', (tester) async {
    await werkstattShot(tester, 'b_mondkalender_garten',
        const MoonCalendarToolScreen(),
        height: 7000,
        folder: 'spirit',
        open: () => tester.tap(find.text('Gartenbau').first,
            warnIfMissed: false));
  });

  testWidgets('horoskop_aspekte', (tester) async {
    await werkstattShot(tester, 'b_horoskop_aspekte',
        const BirthChart360Screen(),
        height: 12000, folder: 'spirit');
  });

  testWidgets('jahreshoroskop', (tester) async {
    await werkstattShot(
        tester, 'b_jahreshoroskop', JahreshoroskopScreen(daten: _ich, jetzt: now),
        height: 6800, folder: 'spirit');
  });

  testWidgets('jahreshoroskop_ohne_zeit', (tester) async {
    await werkstattShot(tester, 'b_jahreshoroskop_ohne_zeit',
        JahreshoroskopScreen(daten: _ohneZeit, jetzt: now),
        height: 5600, folder: 'spirit');
  });

  testWidgets('jahresherrscher', (tester) async {
    await werkstattShot(tester, 'b_jahresherrscher',
        JahreshoroskopScreen(daten: _ich, jetzt: now, reiter: 1),
        height: 7600, folder: 'spirit');
  });

  testWidgets('biorhythmus', (tester) async {
    await werkstattShot(
        tester, 'b_biorhythmus', const BiorhythmChartScreen(),
        height: 8000, folder: 'spirit');
  });
}
