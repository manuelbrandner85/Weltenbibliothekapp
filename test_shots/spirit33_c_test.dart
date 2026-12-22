// Preview pictures of package C (numbers): the numerology tab "Zyklen" with
// its "Für dich" block, the Gematria calculator as first tab, the quiz with
// questions about the own numbers, Kabbala with Malkuth, Hermetik with the
// personal law and the archetypes with quiz and calculation side by side.
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/models/energie_profile.dart';
import 'package:weltenbibliothek/screens/energie/calculators/archetype_calculator_screen.dart';
import 'package:weltenbibliothek/screens/energie/calculators/gematria_calculator_screen.dart';
import 'package:weltenbibliothek/screens/energie/calculators/hermetic_calculator_screen.dart';
import 'package:weltenbibliothek/screens/energie/calculators/kabbalah_calculator_screen.dart';
import 'package:weltenbibliothek/screens/energie/calculators/numerology_calculator_screen.dart';
import 'package:weltenbibliothek/screens/energie/calculators/numerology_quiz_screen.dart';
import 'package:weltenbibliothek/services/sqlite_storage_service_io.dart';

import 'memory_database.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

final _profilJson = {
  'username': 'test',
  'firstName': 'Maria',
  'lastName': 'Muster',
  'birthDate': '1990-06-15T00:00:00.000',
  'birthPlace': 'Berlin',
  'birthTime': '12:30',
  'birth_latitude': 52.52,
  'birth_longitude': 13.405,
  'timezone_offset_hours': 2,
};

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SqliteStorageService.instance.database = MemoryDatabase();
    await werkstattSetUp(prefs: {
      'sp_energie_profile': jsonEncode(_profilJson),
      // Quiz result for the archetype picture: index 1 of archetypes12.
      'archetype_quiz_result_v1': jsonEncode({
        'tied': [1],
        'at': '2026-12-20T10:00:00.000',
      }),
    });
    await interAlsAsset();
    // Saving mirrors to the account in the background: give it a client.
    await Supabase.initialize(
      url: 'https://example.invalid',
      anonKey: 'test',
      authOptions: const FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
        detectSessionInUri: false,
      ),
    );
  });

  Future<void> tab(WidgetTester t, String name) async {
    await t.pump(const Duration(milliseconds: 600));
    final f = find.text(name);
    await t.ensureVisible(f.first);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(f.first);
    await t.pump(const Duration(milliseconds: 600));
  }

  testWidgets('numerologie_zyklen', (t) async {
    await werkstattShot(
        t, 'spirit33_c_numerologie_zyklen', const NumerologyCalculatorScreen(),
        height: 7200, folder: 'spirit', open: () => tab(t, 'Zyklen'));
  });

  testWidgets('gematria_rechner', (t) async {
    await werkstattShot(
        t, 'spirit33_c_gematria_rechner', const GematriaCalculatorScreen(),
        height: 4200, folder: 'spirit');
  });

  testWidgets('quiz_meine_zahlen', (t) async {
    final profil = EnergieProfile.fromJson(_profilJson);
    await werkstattShot(
        t,
        'spirit33_c_quiz_meine_zahlen',
        NumerologyQuizScreen(profil: profil, zufall: Random(7)),
        height: 3400,
        folder: 'spirit',
        open: () => tab(t, 'Meine Zahlen\n10 XP'));
  });

  testWidgets('kabbala', (t) async {
    await werkstattShot(
        t, 'spirit33_c_kabbala', const KabbalahCalculatorScreen(),
        height: 6000, folder: 'spirit');
  });

  testWidgets('hermetik_heute', (t) async {
    await werkstattShot(
        t, 'spirit33_c_hermetik_heute', const HermeticCalculatorScreen(),
        height: 5200, folder: 'spirit');
  });

  testWidgets('archetypen', (t) async {
    await werkstattShot(
        t, 'spirit33_c_archetypen', const ArchetypeCalculatorScreen(),
        height: 9000, folder: 'spirit');
  });
}
