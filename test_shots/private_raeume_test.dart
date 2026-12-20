// Private rooms (list, chat with a running live, members) and an own picture
// shown large in a livestream, with sample data.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/screens/shared/private_rooms_screen.dart';
import 'package:weltenbibliothek/services/chat/private_room_service.dart';
import 'package:weltenbibliothek/widgets/live/live_big_picture.dart';

import 'werkstatt/shot.dart';

Map<String, dynamic> _room(String id, String name, String world, String level,
        {bool member = true, String? text}) =>
    {
      'id': id,
      'name': name,
      'world': world,
      'my_role': level == 'owner' ? 'owner' : 'member',
      'my_level': level,
      'is_member': member,
      'active': true,
      if (text != null)
        'last': {'text': text, 'type': 'text', 'at': '2026-12-20T10:00:00Z'},
      'members': [
        {
          'id': level == 'owner' ? 'me' : 'a',
          'name': level == 'owner' ? 'Weltenbibliothek' : 'Anna',
          'role': 'owner',
          'level': level == 'owner' ? 'root' : 'owner'
        },
        {'id': 'b', 'name': 'Ben', 'role': 'member', 'level': 'moderator'},
        {'id': 'c', 'name': 'Clara', 'role': 'member', 'level': 'member'},
        {
          'id': 'd',
          'name': 'David',
          'role': 'member',
          'level': 'member',
          'status': 'invited'
        },
      ],
    };

PrivateRoomService _service() => PrivateRoomService(
      auth: () => const {},
      client: MockClient((req) async {
        Map<String, dynamic> msg(String id, String who, String name, String t) =>
            {
              'id': id,
              'user_id': who,
              'username': name,
              'content': t,
              'message': t,
              'message_type': 'text',
              'created_at': '2026-12-20T10:0$id:00Z',
            };
        return http.Response.bytes(
            utf8.encode(jsonEncode(switch (req.url.path.split('/').last) {
              'rooms' => {
                  'me': 'me',
                  'rooms': [
                    _room('1', 'Lesekreis', 'vorhang', 'owner',
                        text: 'Bis heute Abend'),
                  ],
                  'all_rooms': [
                    _room('2', 'Familienrunde', 'energie', 'root',
                        member: false),
                    _room('3', 'Projekt Ahnen', 'ursprung', 'root',
                        member: false),
                  ],
                },
              'invitations' => {'invitations': <Object>[]},
              _ => {
                  'me': 'me',
                  'live': 3,
                  'room': _room('2', 'Familienrunde', 'energie', 'root',
                      member: false),
                  'messages': [
                    msg('1', 'a', 'Anna', 'Wer kommt heute in den Livestream?'),
                    msg('2', 'b', 'Ben', 'Ich bin dabei.'),
                    msg('3', 'c', 'Clara', 'Ich auch, ich zeige Fotos.'),
                  ],
                },
            })),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'});
      }),
    );

void main() {
  setUpAll(werkstattSetUp);

  testWidgets('room list of the main admin', (tester) async {
    await werkstattShot(tester, 'raeume_liste',
        PrivateRoomsScreen(world: 'vorhang', service: _service()),
        folder: 'private');
  });

  testWidgets('room with a running live', (tester) async {
    await werkstattShot(
        tester,
        'raum_mit_live',
        PrivateRoomChatScreen(
            room: PrivateRoom.fromJson(
                _room('2', 'Familienrunde', 'energie', 'root', member: false)),
            service: _service()),
        folder: 'private');
  });

  testWidgets('members and deleting', (tester) async {
    await werkstattShot(
        tester,
        'raum_verwalten',
        _TapOnce(
          tooltip: 'Mitglieder und Raum verwalten',
          child: PrivateRoomChatScreen(
              room: PrivateRoom.fromJson(_room(
                  '2', 'Familienrunde', 'energie', 'root',
                  member: false)),
              service: _service()),
        ),
        folder: 'private');
  });

  for (final own in [false, true]) {
    testWidgets('big picture own=$own', (tester) async {
      await werkstattShot(
          tester,
          own ? 'bild_eigenes' : 'bild_gross',
          Scaffold(
            backgroundColor: Colors.black,
            body: SafeArea(
              child: LiveBigPicture(
                url: '',
                name: 'Clara',
                own: own,
                onStop: () {},
                onShrink: () {},
                pictureBuilder: (fit) =>
                    Image.asset('assets/live/nature_bergsee.webp', fit: fit),
              ),
            ),
          ),
          folder: 'private');
    });
  }
}

/// Presses the button with [tooltip] once after the first frame.
class _TapOnce extends StatefulWidget {
  const _TapOnce({required this.tooltip, required this.child});
  final String tooltip;
  final Widget child;

  @override
  State<_TapOnce> createState() => _TapOnceState();
}

class _TapOnceState extends State<_TapOnce> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      void visit(Element e) {
        final w = e.widget;
        if (w is IconButton && w.tooltip == widget.tooltip) {
          w.onPressed?.call();
          return;
        }
        e.visitChildren(visit);
      }

      context.visitChildElements(visit);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
