// Preview pictures of the reworked world chat: grouped bubbles with name on
// the first and avatar next to the last message, role badges, an answer,
// reactions, a picture, a voice message, day and "Neue Nachrichten" lines.
// Materie and Vorhang show a full conversation, Energie the message bar
// while typing, Ursprung the empty room. Preview mode of the real screen,
// no backend. Writes build/shots/chat_design/*.png.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/screens/shared/welt_live_chat_screen.dart';
import 'package:weltenbibliothek/services/role_lookup_service.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';
import 'package:weltenbibliothek/widgets/chat/chat_message_bubble.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

const _root = '0b7e1c52-6a43-4d2e-9f11-3c5d8a7e2b01';
const _mod = '2d3e4f5a-6b7c-4d8e-9f0a-1b2c3d4e5f60';
const _editor = '3e4f5a6b-7c8d-4e9f-8a1b-2c3d4e5f6071';
const _lena = '4f5a6b7c-8d9e-4f0a-9b2c-3d4e5f607182';
const _me = '5a6b7c8d-9e0f-4a1b-8c2d-4e5f60718293';

DateTime _today(int h, int m) {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day, h, m);
}

Map<String, dynamic> _m(String id, String name, String user, DateTime at,
        String text,
        {Map<String, dynamic> extra = const {}}) =>
    {
      'id': id,
      'username': name,
      'user_id': user,
      'message': text,
      'created_at': at.toIso8601String(),
      ...extra,
    };

/// One evening in the chat of a world.
List<Map<String, dynamic>> _conversation(WBWorld world) {
  final y = _today(21, 4).subtract(const Duration(days: 1));
  final topic = {
    WBWorld.materie: 'Ich habe die Originalakte zum Bericht gefunden. '
        'Seite 14 widerspricht der Pressemeldung.',
    WBWorld.vorhang: 'Heute Abend lesen wir den zweiten Akt gemeinsam. '
        'Wer mag die Rolle des Erzählers?',
  }[world]!;
  final answer = {
    WBWorld.materie: 'Danke dir. Ich lege die beiden Stellen nebeneinander '
        'und schreibe dazu, was belegt ist.',
    WBWorld.vorhang: 'Ich übernehme den Erzähler, wenn ich die ersten '
        'Seiten vorher noch einmal lesen darf.',
  }[world]!;
  return [
    _m('d1', 'Elif Redaktion', _editor, y,
        'Der Wochenrückblick ist online. Danke für eure Hinweise.'),
    _m('d2', 'Ich', _me, y.add(const Duration(minutes: 3)),
        'Sehr gut geworden', extra: {
      'read_by': [_editor]
    }),
    _m('a1', 'Weltenbibliothek', _root, _today(19, 30), topic, extra: {
      'reactions': {
        '👍': ['Lena', 'Jonas', 'Ich'],
        '🔥': ['Elif Redaktion'],
      },
    }),
    _m('a2', 'Weltenbibliothek', _root, _today(19, 31),
        'Ich stelle sie gleich in den Kompass.'),
    _m('a3', 'Lena', _lena, _today(19, 36), 'So sah es heute am See aus',
        extra: {
          'message_type': 'image',
          'media_url': 'https://example.invalid/media/see.webp',
        }),
    _m('a4', 'Ich', _me, _today(19, 42), answer, extra: {
      'reply_to_id': 'a1',
      'reply_to_sender_name': 'Weltenbibliothek',
      'reply_to_content': topic,
      'read_by': [_root, _lena],
    }),
    _m('a5', 'Ich', _me, _today(19, 42), 'Bis gleich', extra: {
      'read_by': [_root],
    }),
    _m('a6', 'Jonas', _mod, _today(19, 50), '🎤 Sprachnachricht (24s)',
        extra: {
          'message_type': 'voice',
          'media_url': 'https://example.invalid/media/jonas.m4a',
        }),
    _m('a7', 'Jonas', _mod, _today(19, 51),
        'Kurz gesagt: bitte beim Thema bleiben, dann finden alle die Quellen '
        'später wieder.'),
    _m('a8', 'Lena', _lena, _today(19, 55), 'Bin dabei'),
  ];
}

void _seed() => RoleLookupService.instance.seed({
      _root: 'root_admin',
      _mod: 'moderator',
      _editor: 'content_editor',
      _lena: 'user',
    });

/// The voice player talks to the audio plugin; in the picture test every
/// call to it simply succeeds. Each player gets its own event channel,
/// named after the id it is created with.
void _quietAudioPlugin() {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  Future<Object?> ok(MethodCall _) async => null;
  messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'), (call) async {
    final args = call.arguments;
    if (call.method == 'create' && args is Map) {
      messenger.setMockMethodCallHandler(
          MethodChannel('xyz.luan/audioplayers/events/${args['playerId']}'),
          ok);
    }
    return null;
  });
  messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'), ok);
  messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global/events'), ok);
}

Widget _chat(WBWorld world, WeltLiveChatPreview preview) =>
    WeltLiveChatScreen(world: world, preview: preview);

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
    _quietAudioPlugin();
    ChatMessageBubble.previewImage = (_) => Image.asset(
          'assets/live/nature_bergsee.webp',
          width: 252,
          height: 168,
          fit: BoxFit.cover,
        );
    await Supabase.initialize(
      url: 'https://example.invalid',
      anonKey: 'test',
      authOptions: const FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
        detectSessionInUri: false,
      ),
    );
  });

  tearDownAll(() {
    ChatMessageBubble.previewImage = null;
  });

  setUp(_seed);

  for (final world in const [WBWorld.materie, WBWorld.vorhang]) {
    testWidgets('conversation in ${world.name}', (tester) async {
      await werkstattShot(
        tester,
        'chat_design_${world.name}',
        _chat(
          world,
          WeltLiveChatPreview(
            messages: _conversation(world),
            username: 'Ich',
            userId: _me,
            unreadSince: _today(19, 45),
          ),
        ),
        // Tall enough for the whole evening without scrolling.
        height: 4300,
        folder: 'chat_design',
      );
    });
  }

  testWidgets('energie while typing', (tester) async {
    await werkstattShot(
      tester,
      'chat_design_energie_tippen',
      _chat(
        WBWorld.energie,
        WeltLiveChatPreview(
          messages: [
            _m('e1', 'Weltenbibliothek', _root, _today(20, 2),
                'Die Atemrunde beginnt um neun. Kommt einfach dazu.'),
            _m('e2', 'Lena', _lena, _today(20, 5),
                'Ich bringe meine Klangschale mit'),
            _m('e3', 'Lena', _lena, _today(20, 5), 'Wer braucht noch eine?'),
            _m('e4', 'Ich', _me, _today(20, 7), 'Ich wäre froh darüber',
                extra: {
                  'read_by': [_lena]
                }),
          ],
          username: 'Ich',
          userId: _me,
          typing: const ['Lena'],
          draft: 'Dann bis gleich, ich halte euch einen Platz frei',
        ),
      ),
      folder: 'chat_design',
    );
  });

  testWidgets('ursprung empty room', (tester) async {
    await werkstattShot(
      tester,
      'chat_design_ursprung_leer',
      _chat(
        WBWorld.ursprung,
        const WeltLiveChatPreview(
          messages: [],
          username: 'Ich',
          userId: _me,
        ),
      ),
      folder: 'chat_design',
    );
  });
}
