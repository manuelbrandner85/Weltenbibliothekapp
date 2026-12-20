// The main account has a locked name; its password field must still be there.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/models/energie_profile.dart';
import 'package:weltenbibliothek/screens/shared/profile_editor_screen.dart';
import 'package:weltenbibliothek/services/sqlite_storage_service_io.dart';

import 'memory_database.dart';
import 'werkstatt/shot.dart';

String _profile(String name) => jsonEncode(EnergieProfile(
      username: name,
      firstName: 'Max',
      lastName: 'Muster',
      birthDate: DateTime(1990, 5, 1),
      birthPlace: 'Wien',
    ).toJson());

void main() {
  setUp(() => SqliteStorageService.instance.database = MemoryDatabase());

  for (final world in ['energie', 'materie']) {
    testWidgets('password field of the main account in $world',
        (tester) async {
      await werkstattSetUp(
          prefs: {'sp_energie_profile': _profile('Weltenbibliothek')});
      await werkstattShot(tester, 'admin_passwort_$world',
          ProviderScope(child: ProfileEditorScreen(world: world)),
          height: 2600, folder: '');
      expect(find.text('🔐 Root-Admin Passwort'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }

  testWidgets('everybody else sees no password field', (tester) async {
    await werkstattSetUp(prefs: {'sp_energie_profile': _profile('Sternenkind')});
    await werkstattShot(tester, 'admin_passwort_andere',
        const ProviderScope(child: ProfileEditorScreen(world: 'energie')),
        folder: '');
    expect(find.text('@Sternenkind'), findsOneWidget);
    expect(find.text('🔐 Root-Admin Passwort'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
