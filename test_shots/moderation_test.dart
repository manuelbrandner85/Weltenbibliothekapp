// Preview pictures of the moderation: shields in the chat, the card of a
// person, the overview and the shield in the bar of a live.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/screens/shared/livekit_group_call_screen.dart';
import 'package:weltenbibliothek/screens/shared/welt_live_chat_screen.dart';
import 'package:weltenbibliothek/services/moderation_actions.dart';
import 'package:weltenbibliothek/services/role_lookup_service.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';
import 'package:weltenbibliothek/widgets/moderation/moderation_sheet.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

const _mod = '2d3e4f5a-6b7c-4d8e-9f0a-1b2c3d4e5f60';
const _lena = '4f5a6b7c-8d9e-4f0a-9b2c-3d4e5f607182';
const _me = '5a6b7c8d-9e0f-4a1b-8c2d-4e5f60718293';

const _people = [
  ModerationPerson(
      identity: _lena, name: 'Lena', note: 'Wer braucht noch eine?'),
  ModerationPerson(
      identity: _mod, name: 'Jonas', note: 'Bitte beim Thema bleiben'),
];

class _Service extends ModerationActions {
  const _Service();

  @override
  Future<List<ActiveBlock>> blocksOf(String accountId,
          {bool isProfileId = false}) async =>
      [ActiveBlock('livestream', until: DateTime(2026, 12, 27, 18, 30))];
}

Map<String, dynamic> _m(
    String id, String name, String user, int minute, String text) {
  final n = DateTime.now();
  return {
    'id': id,
    'username': name,
    'user_id': user,
    'message': text,
    'created_at': DateTime(n.year, n.month, n.day, 20, minute).toIso8601String(),
  };
}

Widget _page(Widget child) => Scaffold(
      backgroundColor: const Color(0xFF12100E),
      body: SafeArea(child: child),
    );

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
    await Supabase.initialize(
      url: 'https://example.invalid',
      anonKey: 'test',
      authOptions: const FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
        detectSessionInUri: false,
      ),
    );
  });

  setUp(() => RoleLookupService.instance
      .seed({_mod: 'moderator', _lena: 'user', _me: 'root_admin'}));

  testWidgets('chat with shields', (tester) async {
    await werkstattShot(
      tester,
      'moderation_chat',
      WeltLiveChatScreen(
        world: WBWorld.energie,
        preview: WeltLiveChatPreview(
          messages: [
            _m('e1', 'Jonas', _mod, 2,
                'Die Atemrunde beginnt um neun. Bitte beim Thema bleiben.'),
            _m('e2', 'Lena', _lena, 5, 'Ich bringe meine Klangschale mit'),
            _m('e3', 'Lena', _lena, 5, 'Wer braucht noch eine?'),
            _m('e4', 'Weltenbibliothek', _me, 7, 'Ich wäre froh darüber'),
          ],
          username: 'Weltenbibliothek',
          userId: _me,
          role: 'root_admin',
        ),
      ),
      folder: '',
    );
  });

  testWidgets('card of a person', (tester) async {
    await werkstattShot(
      tester,
      'moderation_person',
      _page(PersonModeration(
        role: 'root_admin',
        person: _people.first,
        service: const _Service(),
        actions: [
          ModerationAction(
              icon: Icons.delete_forever,
              title: 'Nachricht löschen',
              danger: true,
              run: () {}),
          ModerationAction(
              icon: Icons.push_pin_rounded,
              title: 'Nachricht anpinnen',
              run: () {}),
        ],
      )),
      folder: '',
    );
  });

  testWidgets('live bar and overview', (tester) async {
    await werkstattShot(
      tester,
      'moderation_live',
      _page(Column(children: [
        liveTopBarPreview('energie', onModeration: () {}),
        const SizedBox(height: 24),
        Expanded(
          child: ModerationOverview(
              role: 'root_admin',
              people: _people,
              live: true,
              onPerson: (_) {}),
        ),
      ])),
      folder: '',
    );
  });
}
