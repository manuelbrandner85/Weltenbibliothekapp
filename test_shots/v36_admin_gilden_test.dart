// Preview pictures: guilds, changing a block, requests and the new names in
// the admin area. The people are samples for the picture only.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/screens/shared/guild_challenge_screen.dart';
import 'package:weltenbibliothek/screens/shared/guild_detail_screen.dart';
import 'package:weltenbibliothek/screens/shared/guild_list_screen.dart';
import 'package:weltenbibliothek/screens/shared/world_admin_dashboard.dart';
import 'package:weltenbibliothek/services/guild_service.dart';
import 'package:weltenbibliothek/services/moderation_actions.dart';
import 'package:weltenbibliothek/widgets/moderation/block_change_sheet.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

const _watch = Guild(
  id: 'g1',
  name: 'Nachtwache',
  world: 'ursprung',
  description: 'Wir schauen in klaren Nächten in den Himmel und schreiben auf, '
      'was wir sehen.',
  members: 4,
  places: 12,
  open: false,
  icon: 'nightlight_round',
  color: '#6FA3B5',
  leader: 'Jonas',
  myRole: 'leader',
  running: 1,
);

const _herbs = Guild(
  id: 'g2',
  name: 'Kräuterkreis am Deich',
  world: 'ursprung',
  description: 'Sammeln, bestimmen, trocknen.',
  members: 9,
  places: 20,
  icon: 'eco',
  color: '#8FAF7A',
  leader: 'Mira',
);

const _stones = Guild(
  id: 'g3',
  name: 'Steinsucher',
  world: 'ursprung',
  members: 6,
  places: 6,
  icon: 'diamond',
  color: '#B89478',
  leader: 'Ole',
);

const _jonas = GuildPerson(id: 'a', name: 'Jonas', role: 'leader', me: true);
const _lena = GuildPerson(id: 'b', name: 'Lena', role: 'elder');
const _mira = GuildPerson(id: 'c', name: 'Mira');
const _ole = GuildPerson(id: 'd', name: 'Ole');

final _task = GuildTask(
  id: 't1',
  title: 'Sieben Abende still draußen sitzen',
  description: 'Zehn Minuten ohne Handy, am besten immer am selben Platz.',
  end: DateTime.now().add(const Duration(days: 4)),
  goal: 7,
  reward: 35,
  running: true,
  finished: 1,
  value: 3,
  progress: const [
    GuildProgress(person: _lena, value: 7, done: true),
    GuildProgress(person: _jonas, value: 3),
    GuildProgress(person: _mira, value: 1),
  ],
);

class _Guilds extends GuildService {
  const _Guilds();

  @override
  Future<List<Guild>> all() async => const [_watch, _herbs, _stones];

  @override
  Future<GuildPage> page(String id) async => GuildPage(
        guild: _watch,
        people: const [_jonas, _lena, _mira, _ole],
        requests: const [GuildPerson(id: 'e', name: 'Henrike')],
        tasks: [_task],
        team: true,
      );
}

Widget _sheet(Widget child) =>
    Scaffold(
      backgroundColor: const Color(0xFF15161A),
      body: SafeArea(
        child: SingleChildScrollView(
            padding: const EdgeInsets.all(20), child: child),
      ),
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

  final pages = <String, Widget>{
    'v36_gilden_liste': const GuildListScreen(
        world: WBWorld.ursprung, ownPage: true, service: _Guilds()),
    'v36_gilde_aufgabe': GuildChallengeScreen(
        guild: _watch,
        task: _task,
        world: WBWorld.ursprung,
        service: const _Guilds()),
    'v36_sperre_aendern': Scaffold(
      backgroundColor: const Color(0xFF12100E),
      body: SafeArea(
        child: BlockChangeSheet(
          name: 'Lena',
          accountId: 'b',
          block: ActiveBlock('chat',
              until: DateTime(2026, 12, 27, 18, 30), reason: 'Beleidigung'),
        ),
      ),
    ),
    'v36_admin_antraege': adminRequestsPreview([
      {
        'id': 'r1',
        'type': 'self_deletion',
        'username': 'Ole',
        'message': 'Ich möchte mein Konto löschen lassen.',
        'created_at': '2026-12-19T17:20:00Z',
      },
    ]),
  };
  for (final p in pages.entries) {
    testWidgets(p.key, (t) => werkstattShot(t, p.key, p.value, folder: ''));
  }

  testWidgets('one guild, seen by its lead', (t) async {
    await werkstattShot(t, 'v36_gilde_seite',
        const GuildDetailScreen(guildId: 'g1', service: _Guilds()),
        height: 3600, folder: '');
  });

  testWidgets('forms', (t) async {
    await werkstattShot(
        t,
        'v36_gilde_gruenden',
        _sheet(const GuildForm(
            accent: Color(0xFF8FAF7A),
            world: 'ursprung',
            service: _Guilds())),
        height: 3200,
        folder: '');
    await werkstattShot(
        t,
        'v36_gilde_neue_aufgabe',
        _sheet(const GuildTaskForm(
            guildId: 'g1', accent: Color(0xFF8FAF7A), service: _Guilds())),
        height: 2900,
        folder: '');
  });

  testWidgets('admin start page and the group System', (t) async {
    await werkstattShot(t, 'v36_admin_start', adminStartPreview(),
        height: 4900, folder: '');
    await werkstattShot(t, 'v36_admin_system', adminGroupPreview('system'),
        height: 2600, folder: '');
  });
}
