// The main account has a locked name; its password field must still be there.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/models/energie_profile.dart';
import 'package:weltenbibliothek/screens/shared/konto_wiederfinden_dialog.dart';
import 'package:weltenbibliothek/screens/shared/profile_editor_screen.dart';
import 'package:weltenbibliothek/services/sqlite_storage_service_io.dart';
import 'package:weltenbibliothek/services/username_availability_service.dart';

import 'memory_database.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

String _profile(String name) => jsonEncode(EnergieProfile(
      username: name,
      firstName: 'Max',
      lastName: 'Muster',
      birthDate: DateTime(1990, 5, 1),
      birthPlace: 'Wien',
    ).toJson());

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
  });
  setUp(() {
    SqliteStorageService.instance.database = MemoryDatabase();
    UsernameAvailabilityService.instance
      ..findNames = ((_) async => [])
      ..ownName = (() async => null);
  });

  for (final world in ['energie', 'materie']) {
    testWidgets('password field of the main account in $world',
        (tester) async {
      SharedPreferences.setMockInitialValues({'sp_energie_profile': _profile('Weltenbibliothek')});
      await werkstattShot(tester, 'admin_passwort_$world',
          ProviderScope(child: ProfileEditorScreen(world: world)),
          height: 2600, folder: '', check: () {
      expect(find.text('🔐 Root-Admin Passwort'), findsOneWidget);
    });
    });
  }

  testWidgets('a connected phone needs no password', (tester) async {
    UsernameAvailabilityService.instance.ownName =
        (() async => 'Weltenbibliothek');
    SharedPreferences.setMockInitialValues(
        {'sp_energie_profile': _profile('Weltenbibliothek')});
    await werkstattShot(tester, 'admin_verbunden',
        const ProviderScope(child: ProfileEditorScreen(world: 'energie')),
        height: 2600, folder: '', check: () {
      expect(find.text('🔐 Root-Admin Passwort'), findsNothing);
      expect(find.textContaining('mit dem Hauptkonto'), findsOneWidget);
    });
  });

  testWidgets('everybody else sees no password field', (tester) async {
    SharedPreferences.setMockInitialValues({'sp_energie_profile': _profile('Sternenkind')});
    await werkstattShot(tester, 'admin_passwort_andere',
        const ProviderScope(child: ProfileEditorScreen(world: 'energie')),
        folder: '', check: () {
      expect(find.text('@Sternenkind'), findsOneWidget);
      expect(find.text('🔐 Root-Admin Passwort'), findsNothing);
    });
  });

  testWidgets('a name that belongs to another account can be solved',
      (tester) async {
    UsernameAvailabilityService.instance
      ..findNames = ((_) async => ['Mondlicht'])
      ..ownName = (() async => 'user_0a1b2c3d0a1b2c3d');
    SharedPreferences.setMockInitialValues({'sp_energie_profile': _profile('Mondlicht')});
    await werkstattShot(tester, 'name_vergeben',
        const ProviderScope(child: ProfileEditorScreen(world: 'energie')),
        height: 2600, folder: '', check: () {
      expect(find.text('Das ist mein Konto'), findsOneWidget);
      expect(find.text('Benutzername (gesperrt)'), findsNothing);
    });
  });

  testWidgets('asking the team for the old account', (tester) async {
    await werkstattShot(
        tester,
        'konto_zurueckholen',
        const Scaffold(
            body: KontoWiederfindenDialog(
                username: 'Mondlicht',
                fullName: 'Max Muster',
                birthDate: '01.05.1990',
                birthPlace: 'Wien')),
        folder: '', check: () {
      expect(find.text('Anfrage senden'), findsOneWidget);
    });
  });
}
