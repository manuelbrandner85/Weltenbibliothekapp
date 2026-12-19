// Preview pictures of the chat 7.0 look in all four worlds: room photo with
// light, bubbles of the world, answer quote, reactions, link card, floating
// input bar. Plus the chat compass and the appearance sheet.
// Writes build/shots/chat/*.png. Runs without a backend.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/models/link_preview.dart';
import 'package:weltenbibliothek/services/chat/chat_theme_service.dart';
import 'package:weltenbibliothek/widgets/chat/chat_atmosphere_background.dart';
import 'package:weltenbibliothek/widgets/chat/chat_compass_sheet.dart';
import 'package:weltenbibliothek/widgets/chat/chat_connection_line.dart';
import 'package:weltenbibliothek/widgets/chat/chat_floating_bar.dart';
import 'package:weltenbibliothek/widgets/chat/chat_link_preview_card.dart';
import 'package:weltenbibliothek/widgets/chat/chat_message_bubble.dart';
import 'package:weltenbibliothek/widgets/chat/chat_reactions_bar.dart';
import 'package:weltenbibliothek/widgets/chat/chat_reply_quote.dart';
import 'package:weltenbibliothek/widgets/chat/chat_theme_sheet.dart';
import 'package:weltenbibliothek/widgets/chat/chat_world_style.dart';

import 'werkstatt/shot.dart';

final _at = DateTime(2026, 12, 19, 20, 15);

List<Map<String, dynamic>> _messages(String world) {
  String t(int m) => _at.add(Duration(minutes: m)).toIso8601String();
  final topic = {
    'materie': 'Die Quelle zum Bericht liegt jetzt offen.',
    'energie': 'Heute Abend Atemrunde um neun, wer ist dabei?',
    'vorhang': 'Der zweite Akt beginnt gleich hinter dem Vorhang.',
    'ursprung': 'Am Steinkreis brennt schon das Feuer.',
  }[world]!;
  return [
    {
      'id': 'a1', 'username': 'Lena', 'user_id': 'u1', 'avatar_emoji': '🌿',
      'message': topic, 'created_at': t(0),
      'reactions': {'❤️': ['Ben', 'Mara', 'Ich'], '🙏': ['Ben']},
    },
    {
      'id': 'a2', 'username': 'Lena', 'user_id': 'u1',
      'message': 'Ich hab euch den Link dazu gelegt: https://de.wikipedia.org/wiki/Bibliothek',
      'created_at': t(1),
    },
    {
      'id': 'a3', 'username': 'Ich', 'user_id': 'me',
      'message': 'Danke dir, das lese ich gleich **in Ruhe**.',
      'reply_to_id': 'a1', 'reply_to_sender_name': 'Lena',
      'reply_to_content': topic, 'created_at': t(2),
      'read_by': ['u1'],
    },
    {
      'id': 'a4', 'username': 'Ben', 'user_id': 'u2',
      'message': '@Ich magst du später noch mal reinschauen?',
      'created_at': t(4),
    },
    {
      'id': 'a5', 'username': 'Ich', 'user_id': 'me',
      'message': 'Klar, bis gleich!', 'created_at': t(5), 'is_pending': true,
    },
  ];
}

Widget _chat(ChatWorldStyle s) {
  final msgs = _messages(s.key);
  return Scaffold(
    backgroundColor: s.pageTone,
    appBar: AppBar(
      backgroundColor: s.pageTone.withValues(alpha: 0.85),
      foregroundColor: Colors.white,
      title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${s.key[0].toUpperCase()}${s.key.substring(1)} · ${s.designName}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        const ChatConnectionLine(link: ChatLink.live, online: 7),
      ]),
      actions: [
        IconButton(onPressed: () {}, icon: const Icon(Icons.explore)),
        IconButton(onPressed: () {}, icon: const Icon(Icons.search_rounded)),
      ],
    ),
    body: Stack(children: [
      Positioned.fill(
        child: ChatAtmosphereBackground(
          style: s,
          theme: const ChatPersonalTheme(motion: false),
          activity: 12,
          now: _at,
        ),
      ),
      Column(children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 12),
            children: [
              for (var i = 0; i < msgs.length; i++) ...[
                ChatMessageBubble(
                  msg: msgs[i],
                  own: msgs[i]['user_id'] == 'me',
                  grouped: i > 0 && msgs[i - 1]['user_id'] == msgs[i]['user_id'],
                  style: s,
                  ownUserId: 'me',
                  highlighted: msgs[i]['id'] == 'a4',
                  onAvatarTap: () {},
                ),
                if (msgs[i]['reactions'] != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 52, right: 12),
                    child: ChatReactionsBar(
                      message: msgs[i],
                      currentUsername: 'Ich',
                      style: s,
                      onReact: (_) {},
                    ),
                  ),
                if (msgs[i]['id'] == 'a2')
                  Padding(
                    padding: const EdgeInsets.only(left: 52, right: 16, top: 4),
                    child: ChatLinkPreviewCard(
                      url: 'https://de.wikipedia.org/wiki/Bibliothek',
                      accent: s.accent,
                      preview: const LinkPreview(
                        url: 'https://de.wikipedia.org/wiki/Bibliothek',
                        title: 'Bibliothek',
                        description:
                            'Eine Bibliothek ist eine Einrichtung, die Bücher sammelt, ordnet und zugänglich macht.',
                        siteName: 'de.wikipedia.org',
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
        ChatFloatingBar(
          style: s,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ChatReplyQuote(
                style: s,
                label: 'Antwort an',
                senderName: 'Ben',
                content: '@Ich magst du später noch mal reinschauen?',
                onClose: () {},
              ),
              Row(children: [
                IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.add_rounded, color: s.nameColor)),
                const Expanded(
                  child: Text('Nachricht',
                      style: TextStyle(color: Colors.white60, fontSize: 16)),
                ),
                IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.mic_none_rounded, color: s.nameColor)),
              ]),
            ]),
          ),
        ),
      ]),
    ]),
  );
}

void main() {
  setUpAll(() async {
    await werkstattSetUp();
  });

  for (final s in const [
    ChatWorldStyle.materie,
    ChatWorldStyle.energie,
    ChatWorldStyle.vorhang,
    ChatWorldStyle.ursprung,
  ]) {
    testWidgets('chat ${s.key}', (tester) async {
      await werkstattShot(tester, 'chat_${s.key}', _chat(s), folder: 'chat');
    });
  }

  testWidgets('chat compass', (tester) async {
    const s = ChatWorldStyle.vorhang;
    await werkstattShot(
      tester,
      'chat_kompass',
      Scaffold(
        backgroundColor: s.pageTone,
        body: SafeArea(
          child: ChatCompassSheet(
            style: s,
            messages: _messages('vorhang'),
            ownUsername: 'Ich',
            onJump: (_) {},
            lastSeen: _at,
            now: _at.add(const Duration(hours: 1)),
            onAppearance: () {},
            onPrivateRooms: () {},
          ),
        ),
      ),
      folder: 'chat',
    );
  });

  testWidgets('chat appearance', (tester) async {
    const s = ChatWorldStyle.ursprung;
    await werkstattShot(
      tester,
      'chat_aussehen',
      Scaffold(
        backgroundColor: s.pageTone,
        body: SafeArea(
          child: ChatThemeSheet(style: s),
        ),
      ),
      folder: 'chat',
    );
  });
}
