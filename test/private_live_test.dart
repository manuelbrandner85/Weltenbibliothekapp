// Private rooms: rights, deleting, their livestream, and own pictures shown
// in a live.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/services/chat/private_room_service.dart';
import 'package:weltenbibliothek/services/live_picture_show.dart';
import 'package:weltenbibliothek/services/live_tools.dart';
import 'package:weltenbibliothek/services/live_tools_service.dart';
import 'package:weltenbibliothek/services/nachrichten/mitteilung.dart';
import 'package:weltenbibliothek/widgets/live/live_big_picture.dart';

const _room = '33333333-3333-4333-8333-333333333333';
const _pic = '44444444-4444-4444-8444-444444444444';
const _server = 'https://api.example.test';
const _url = '$_server/api/media/file/media/anna/$_pic.jpg';

Map<String, dynamic> _json(String myLevel, {bool member = true}) => {
      'id': _room,
      'name': 'Lesekreis',
      'world': 'vorhang',
      'my_role': 'member',
      'my_level': myLevel,
      'is_member': member,
      'active': true,
      'members': [
        {'id': 'a', 'name': 'Anna', 'role': 'owner', 'level': 'owner'},
        {'id': 'b', 'name': 'Ben', 'role': 'member', 'level': 'moderator'},
        {'id': 'c', 'name': 'Clara', 'role': 'member', 'level': 'member'},
      ],
    };

LivePerson _p(String id, String level) =>
    LivePerson(identity: id, name: id, joinedAtMs: 0, level: level);

void main() {
  group('rights in a private room', () {
    test('root over owner over moderator over member', () {
      final root = PrivateRoom.fromJson(_json('root', member: false));
      expect(root.canManage, isTrue);
      expect(root.isMember, isFalse);
      expect(root.mayDeleteOf('a'), isTrue);

      final owner = PrivateRoom.fromJson(_json('owner'));
      expect(owner.canManage, isTrue);
      expect(owner.mayDeleteOf('b'), isTrue);

      final mod = PrivateRoom.fromJson(_json('moderator'));
      expect(mod.canManage, isFalse);
      expect(mod.canModerate, isTrue);
      expect(mod.mayDeleteOf('a'), isFalse);
      expect(mod.mayDeleteOf('c'), isTrue);

      final member = PrivateRoom.fromJson(_json('member'));
      expect(member.canModerate, isFalse);
      expect(member.mayDeleteOf('c'), isFalse);
    });

    test('delete, moderators, rooms of others and the running live', () async {
      final sent = <String, Object?>{};
      final svc = PrivateRoomService(
        auth: () => const {},
        client: MockClient((req) async {
          final path = req.url.path.split('/').last;
          if (req.method == 'POST') sent[path] = jsonDecode(req.body);
          return http.Response(
              jsonEncode(switch (path) {
                'rooms' => {
                    'me': 'root',
                    'rooms': <Object>[],
                    'all_rooms': [_json('root', member: false)],
                  },
                'messages' => {
                    'me': 'root',
                    'room': _json('root', member: false),
                    'messages': <Object>[],
                    'live': 3,
                  },
                'moderator' => {'room': _json('owner')},
                _ => {'ok': true},
              }),
              200);
        }),
      );
      final all = await svc.overview();
      expect(all.mine, isEmpty);
      expect(all.others.single.name, 'Lesekreis');
      expect(all.me, 'root');
      final page = await svc.messages(_room);
      expect(page.live, 3);
      expect(page.me, 'root');
      await svc.setModerator(_room, 'c', on: true);
      expect(
          sent['moderator'], {'room_id': _room, 'member_id': 'c', 'on': true});
      await svc.deleteRoom(_room);
      expect(sent['delete-room'], {'room_id': _room});
    });
  });

  group('livestream of a private room', () {
    test('has its own name', () {
      final name = privateLiveName(_room);
      expect(name, 'private_33333333333343338333333333333333');
      expect(isPrivateLive(name), isTrue);
      expect(isPrivateLive('wb-materie'), isFalse);
      expect(isPrivateLive(null), isFalse);
    });

    test('is led by owner, moderator and main admin only', () {
      final people = [
        _p('m', 'member'),
        _p('root', 'root'),
        _p('mod', 'moderator'),
        _p('own', 'owner'),
      ];
      expect(privateLeader(people), 'own');
      expect(privateLeader(people.take(3)), 'mod');
      expect(privateLeader(people.take(1)), isNull);

      final t = LiveToolsService.detached()
        ..previewRoom(privateLiveName(_room));
      t.preview(people: people, me: 'm');
      t.isAdmin = true; // a team role counts nothing in here
      expect(t.canLead, isFalse);
      expect(t.canShrinkPictures, isFalse);
      t.preview(people: people, me: 'mod');
      expect(t.canLead, isTrue);
      expect(t.canShrinkPictures, isTrue);
    });

    test('in open lives only the team makes pictures small', () {
      final t = LiveToolsService.detached();
      t.preview(people: [_p('m', '')], me: 'm');
      expect(t.canShrinkPictures, isFalse);
      t.isAdmin = true;
      expect(t.canShrinkPictures, isTrue);
    });

    test('its message opens the room', () {
      const m = Mitteilung({
        'data': {'type': 'private_live', 'room_id': _room, 'world': 'vorhang'}
      });
      expect(m.artName, 'Livestream');
      expect(m.hatZiel, isTrue);
    });
  });

  group('own pictures', () {
    test('only files of our own server count', () {
      expect(livePictureId(_url, server: _server), _pic);
      for (final bad in [
        '',
        null,
        'https://evil.test/api/media/file/media/anna/$_pic.jpg',
        'http://api.example.test/api/media/file/media/anna/$_pic.jpg',
        '$_url?x=1',
        '$_server/api/media/file/media/anna/$_pic.svg',
        '$_server/api/media/file/voice/anna/$_pic.jpg',
        '$_server/api/media/file/media/a/../$_pic.jpg/x',
      ]) {
        expect(livePictureId(bad, server: _server), '', reason: '$bad');
      }
    });

    test('newest one fills the room, small ones do not', () {
      ShownPicture pic(String who, int at, {bool small = false}) =>
          ShownPicture(
              identity: who,
              name: who,
              url: _url,
              id: who,
              atMs: at,
              small: small);
      expect(biggestPicture([pic('a', 1), pic('b', 2)])?.identity, 'b');
      expect(biggestPicture([pic('a', 1), pic('b', 2, small: true)])?.identity,
          'a');
      expect(biggestPicture([pic('b', 2, small: true)]), isNull);
      expect(smallPictures('{"smallPics":["x",3]}'), {'x'});
      expect(smallPictures('kaputt'), isEmpty);
      expect(smallPictures(null), isEmpty);
    });

    testWidgets('the team sees the button, others do not', (tester) async {
      Widget page({bool own = false, VoidCallback? shrink}) => MaterialApp(
            home: LiveBigPicture(
              url: _url,
              name: 'Anna',
              own: own,
              onStop: () {},
              onShrink: shrink,
              pictureBuilder: (_) => const SizedBox(),
            ),
          );
      var shrunk = 0;
      await tester.pumpWidget(page(shrink: () => shrunk++));
      expect(find.text('Anna zeigt ein Bild'), findsOneWidget);
      await tester.tap(find.text('Klein machen'));
      expect(shrunk, 1);
      await tester.pumpWidget(page());
      expect(find.text('Klein machen'), findsNothing);
      await tester.pumpWidget(page(own: true));
      expect(find.text('Beenden'), findsOneWidget);
    });
  });
}
