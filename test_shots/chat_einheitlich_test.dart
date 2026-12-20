// Preview pictures of the one shared live chat (WeltLiveChatScreen) in
// Materie and Energie, and in Vorhang and Ursprung: the real screen with
// app bar, room, bubbles, answer quote, reactions, link card, pending message
// and the floating input bar. Preview mode: fixed sample messages, no backend.
// Writes build/shots/chat/chat_einheitlich_<welt>.png.

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/screens/shared/welt_live_chat_screen.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';

import 'werkstatt/shot.dart';

List<Map<String, dynamic>> _messages(WBWorld world) {
  final start = DateTime.now().subtract(const Duration(minutes: 20));
  String t(int m) => start.add(Duration(minutes: m)).toIso8601String();
  final topic = {
    WBWorld.materie: 'Die Quelle zum Bericht liegt jetzt offen.',
    WBWorld.energie: 'Heute Abend Atemrunde um neun, wer ist dabei?',
    WBWorld.vorhang: 'Der zweite Akt beginnt gleich hinter dem Vorhang.',
    WBWorld.ursprung: 'Am Steinkreis brennt schon das Feuer.',
  }[world]!;
  return [
    {
      'id': 'a1',
      'username': 'Lena',
      'user_id': 'u1',
      'avatar_emoji': '🌿',
      'message': topic,
      'created_at': t(0),
      'reactions': {
        '❤️': ['Ben', 'Mara', 'Ich'],
        '🙏': ['Ben'],
      },
    },
    {
      'id': 'a2',
      'username': 'Lena',
      'user_id': 'u1',
      'avatar_emoji': '🌿',
      'message': 'Ich hab euch den Link dazu gelegt: '
          'https://de.wikipedia.org/wiki/Bibliothek',
      'created_at': t(1),
    },
    {
      'id': 'a3',
      'username': 'Ich',
      'user_id': 'me',
      'message': 'Danke dir, das lese ich gleich **in Ruhe**.',
      'reply_to_id': 'a1',
      'reply_to_sender_name': 'Lena',
      'reply_to_content': topic,
      'created_at': t(4),
    },
    {
      'id': 'a4',
      'username': 'Ben',
      'user_id': 'u2',
      'avatar_emoji': '🦉',
      'message': '@Ich magst du später noch mal reinschauen?',
      'created_at': t(9),
    },
    {
      'id': 'pending_a5',
      'username': 'Ich',
      'user_id': 'me',
      'message': 'Klar, bis gleich!',
      'created_at': t(10),
      'is_pending': true,
    },
  ];
}

void main() {
  setUpAll(() async {
    await werkstattSetUp();
    // The preview never talks to the backend; the client only has to exist.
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
    testWidgets('one live chat for ${world.name}', (tester) async {
      await werkstattShot(
        tester,
        'chat_einheitlich_${world.name}',
        WeltLiveChatScreen(
          world: world,
          preview: WeltLiveChatPreview(
            messages: _messages(world),
            username: 'Ich',
            userId: 'me',
          ),
        ),
        folder: 'chat',
      );
    });
  }

  // Small phone with large writing: the messages must stay readable.
  testWidgets('small phone, large writing', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await werkstattShot(
      tester,
      'chat_kleines_handy',
      WeltLiveChatScreen(
        world: WBWorld.materie,
        preview: WeltLiveChatPreview(
          messages: _messages(WBWorld.materie),
          username: 'Ich',
          userId: 'me',
        ),
      ),
      height: 1650,
      folder: 'chat',
    );
  });
}
