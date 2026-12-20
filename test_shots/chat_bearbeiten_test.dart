// Own messages can be edited and deleted in every world, also when the
// server stored another name than the local profile. Preview mode, no backend.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/screens/shared/welt_live_chat_screen.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';

import 'werkstatt/shot.dart';

const _me = '5a6b7c8d-9e0f-4a1b-8c2d-4e5f60718293';
const _lena = '4f5a6b7c-8d9e-4f0a-9b2c-3d4e5f607182';

Map<String, dynamic> _m(String id, String name, String user, String text) => {
      'id': id,
      'username': name,
      'user_id': user,
      'message': text,
      'created_at': DateTime.now().toIso8601String(),
    };

/// The bubble text ends with invisible room for the time, so no exact match.
Finder _bubble(String text) => find.textContaining(text);

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await Supabase.initialize(
      url: 'https://example.invalid',
      anonKey: 'test',
      authOptions: const FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
        detectSessionInUri: false,
      ),
    );
  });

  for (final world in const [
    WBWorld.materie,
    WBWorld.energie,
    WBWorld.vorhang,
    WBWorld.ursprung,
  ]) {
    testWidgets('edit and delete own messages in ${world.name}', (t) async {
      t.view.physicalSize = const Size(1080, 2400);
      t.view.devicePixelRatio = 2.75;
      addTearDown(t.view.reset);
      Future<void> settle() async {
        for (var i = 0; i < 4; i++) {
          await t.pump(const Duration(milliseconds: 300));
        }
      }

      await t.pumpWidget(MaterialApp(
        home: WeltLiveChatScreen(
          world: world,
          preview: WeltLiveChatPreview(
            messages: [
              _m('f1', 'Lena', _lena, 'Nachricht von Lena'),
              _m('o1', 'Anderer Name', _me, 'Meine Nachricht'),
            ],
            username: 'Ich',
            userId: _me,
          ),
        ),
      ));
      await settle();

      await t.longPress(_bubble('Nachricht von Lena'));
      await settle();
      expect(find.text('Antworten'), findsOneWidget);
      expect(find.text('Bearbeiten'), findsNothing);
      await t.tapAt(const Offset(20, 20));
      await settle();

      await t.longPress(_bubble('Meine Nachricht'));
      await settle();
      expect(find.text('Löschen'), findsOneWidget);
      await t.tap(find.text('Bearbeiten'));
      await settle();
      await t.enterText(
          find.widgetWithText(TextField, 'Meine Nachricht'), 'Neuer Text');
      await t.tap(find.text('Speichern'));
      await settle();
      expect(_bubble('Neuer Text'), findsOneWidget);
      expect(_bubble('Meine Nachricht'), findsNothing);

      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 30));
    });
  }
}
