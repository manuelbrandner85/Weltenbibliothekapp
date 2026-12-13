import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/screens/energie/chakra_scan_screen.dart';
import 'package:weltenbibliothek/services/sqlite_storage_service_io.dart';

import '../test_shots/memory_database.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    SqliteStorageService.instance.database = MemoryDatabase();
    await Supabase.initialize(
      url: 'https://example.invalid',
      anonKey: 'test',
      authOptions: const FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
        detectSessionInUri: false,
      ),
    );
  });

  for (final hoehe in [640.0, 850.0]) {
    testWidgets('the chakra questions run from start to result at $hoehe',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = Size(390, hoehe);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: ChakraScanScreen()));
      await tester.pump();

      expect(find.text('Chakra-Scan'), findsOneWidget);
      await tester.ensureVisible(find.text('Los geht es'));
      await tester.pump();
      await tester.tap(find.text('Los geht es'));
      for (var i = 1; i <= 21; i++) {
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Frage $i von 21'), findsOneWidget);
        await tester.tap(find.byType(AnimatedContainer).first);
      }
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Dein Chakra-Profil'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 30));
    });
  }
}
