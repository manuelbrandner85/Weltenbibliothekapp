// Guilds, changing a running block, and the names of the admin areas.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;
import 'package:weltenbibliothek/screens/shared/guild_challenge_screen.dart';
import 'package:weltenbibliothek/screens/shared/guild_detail_screen.dart';
import 'package:weltenbibliothek/screens/shared/guild_list_screen.dart';
import 'package:weltenbibliothek/screens/shared/world_admin_dashboard.dart';
import 'package:weltenbibliothek/services/guild_service.dart';
import 'package:weltenbibliothek/services/moderation_actions.dart';
import 'package:weltenbibliothek/widgets/guild_parts.dart';
import 'package:weltenbibliothek/widgets/moderation/block_change_sheet.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';

const _lena = '4f5a6b7c-8d9e-4f0a-9b2c-3d4e5f607182';

class _Blocks extends ModerationActions {
  _Blocks({this.problem});

  final String? problem;
  final List<String> calls = [];

  @override
  Future<String?> changeBlock(String accountId, String scope,
      {DateTime? until,
      bool keepEnd = false,
      String reason = '',
      bool isProfileId = false}) async {
    calls.add('$scope until=$until keep=$keepEnd reason=$reason '
        'profile=$isProfileId');
    return problem;
  }
}

Map<String, dynamic> _page({String? role, bool open = true}) => {
      'id': 'g1',
      'name': 'Nachtwache',
      'description': 'Wir schauen in den Himmel',
      'world': 'ursprung',
      'members': 2,
      'max_members': 10,
      'open': open,
      'emblem_icon': 'star',
      'emblem_color': '#6FA3B5',
      'my_role': role,
      'team': false,
      'requested': false,
      'people': [
        {'id': 'a', 'role': 'leader', 'name': 'Jonas', 'me': role == 'leader'},
        {'id': 'b', 'role': 'member', 'name': 'Lena', 'me': role == 'member'},
      ],
      'requests': [
        if (role == 'leader') {'id': 'c', 'name': 'Mira'},
      ],
      'tasks': [
        {
          'id': 't1',
          'title': 'Sieben Abende still sitzen',
          'type': 'silence',
          'end': '2099-01-01',
          'goal': 7,
          'reward': 35,
          'running': true,
          'finished': 1,
          'value': 3,
          'done': false,
          'progress': const [],
        }
      ],
    };

class _Guilds extends GuildService {
  _Guilds({this.role, this.open = true, this.problem});

  String? role;
  final bool open;
  final Object? problem;
  final List<String> calls = [];

  @override
  Future<List<Guild>> all() async {
    if (problem != null) throw problem!;
    return [Guild.fromJson(_page(role: role, open: open))];
  }

  @override
  Future<GuildPage> page(String id) async {
    if (problem != null) throw problem!;
    return GuildPage.fromJson(_page(role: role, open: open));
  }

  @override
  Future<bool> join(String id) async {
    calls.add('join $id');
    role = 'member';
    return true;
  }

  @override
  Future<bool> leave(String id) async {
    calls.add('leave $id');
    role = null;
    return true;
  }

  @override
  Future<void> answer(String id, String person, bool yes) async =>
      calls.add('answer $person $yes');

  @override
  Future<GuildReport> report(String task, int value) async {
    calls.add('report $task $value');
    return const GuildReport(done: false, points: 0);
  }
}

Future<void> _open(WidgetTester t, Widget child) async {
  t.view.physicalSize = const Size(1080, 4200);
  t.view.devicePixelRatio = 2.75;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(home: child));
  await _settle(t);
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 200));
  }
}

/// Lets the short notes at the bottom run out.
Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 30));
}

void main() {
  group('running block', () {
    test('the end in words', () {
      final now = DateTime(2026, 12, 20);
      expect(blockUntilText(null), 'dauerhaft');
      expect(blockUntilText(DateTime(2026, 12, 27, 18, 5), now: now),
          'bis 27.12. um 18:05 Uhr');
      expect(blockUntilText(DateTime(2027, 1, 3, 9), now: now),
          'bis 03.01.2027 um 09:00 Uhr');
    });

    testWidgets('without a change nothing is sent', (t) async {
      final fake = _Blocks();
      await _open(
          t,
          Scaffold(
            body: BlockChangeSheet(
              name: 'Lena',
              accountId: _lena,
              block: ActiveBlock('chat', until: DateTime(2099)),
              service: fake,
            ),
          ));
      await t.tap(find.text('Änderung speichern'));
      await t.pump();
      expect(fake.calls, isEmpty);
      expect(find.text('Es hat sich nichts geändert.'), findsOneWidget);
    });

    testWidgets('for good, with a new reason', (t) async {
      final fake = _Blocks(problem: 'Das geht bei dieser Person nicht.');
      await _open(
          t,
          Scaffold(
            body: BlockChangeSheet(
              name: 'Lena',
              accountId: _lena,
              block: ActiveBlock('all', until: DateTime(2099), reason: 'Spam'),
              service: fake,
              isProfileId: true,
            ),
          ));
      await t.tap(find.text('Dauerhaft'));
      await _settle(t);
      await t.enterText(find.byType(TextField), 'Immer wieder Spam');
      await t.tap(find.text('Änderung speichern'));
      await _settle(t);
      expect(fake.calls, [
        'all until=null keep=false reason=Immer wieder Spam profile=true',
      ]);
      expect(find.text('Das geht bei dieser Person nicht.'), findsOneWidget);
    });

    testWidgets('only the reason keeps the end', (t) async {
      final fake = _Blocks(problem: 'x');
      await _open(
          t,
          Scaffold(
            body: BlockChangeSheet(
              name: 'Lena',
              accountId: _lena,
              block: const ActiveBlock('chat'),
              service: fake,
            ),
          ));
      await t.enterText(find.byType(TextField), 'Beleidigung');
      await t.tap(find.text('Änderung speichern'));
      await _settle(t);
      expect(fake.calls.single, contains('keep=true reason=Beleidigung'));
    });
  });

  group('names in the admin area', () {
    test('search finds the areas by old and new words', () {
      expect(adminSectionTitles('Antrag', 'admin'), contains('Anträge'));
      final planned = adminSectionTitles('Ankündigung', 'admin');
      expect(planned, contains('Geplante Nachrichten'));
      expect(planned, isNot(contains('Infokarten und Wartung')));
      expect(adminSectionTitles('Banner', 'admin'),
          contains('Infokarten und Wartung'));
    });

    test('no area is just called "Hinweise" any more', () {
      final all = adminSectionTitles('', 'root_admin');
      expect(all, isNot(contains('Hinweise')));
      expect(all, containsAll(['Geplante Nachrichten', 'Anträge']));
    });

    test('editors do not see requests they cannot answer', () {
      expect(adminSectionTitles('Antrag', 'content_editor'),
          isNot(contains('Anträge')));
    });

    test('switches and steps in words', () {
      expect(adminSwitchName('maintenance'), 'Wartung');
      expect(adminSwitchName('banner_energie'), 'Infokarte in Energie');
      expect(
          auditSentence({
            'action': 'guild_remove',
            'admin_username': 'Jonas',
            'target_username': 'Böser Name',
          }),
          'Jonas hat die Gilde „Böser Name“ entfernt.');
    });
  });

  group('guild data', () {
    test('a closed guild hides its people', () {
      final p = GuildPage.fromJson({..._page(), 'people': null});
      expect(p.people, isNull);
      expect(p.successor, isNull);
    });

    test('who leads next', () {
      final p = GuildPage.fromJson(_page(role: 'leader'));
      expect(p.successor?.name, 'Lena');
      expect(p.guild.iManage, isTrue);
      expect(p.guild.full, isFalse);
    });

    test('odd answers do not break the page', () {
      final g = Guild.fromJson(const {});
      expect(g.places, 12);
      expect(g.open, isTrue);
      expect(g.mine, isFalse);
      expect(GuildTask.fromJson(const {}).goal, 1);
    });

    test('time left', () {
      GuildTask task(DateTime end, {bool running = true}) =>
          GuildTask(id: 't', title: 'x', end: end, running: running);
      final now = DateTime(2026, 12, 20, 23, 30);
      expect(task(DateTime(2026, 12, 20)).endText(now), 'Endet heute');
      expect(task(DateTime(2026, 12, 21)).endText(now), 'Endet morgen');
      expect(task(DateTime(2026, 12, 25)).endText(now), 'Noch 5 Tage');
      expect(task(DateTime(2026, 12, 25), running: false).endText(now),
          'Vorbei');
    });

    test('points like the database', () {
      expect(guildTaskPoints(3), 15);
      expect(guildTaskPoints(30), 100);
    });

    test('own refusals are shown, anything else never raw', () {
      expect(
          guildErrorText(const PostgrestException(
              message: 'Diese Gilde ist voll.', code: 'P0001')),
          'Diese Gilde ist voll.');
      expect(
          guildErrorText(const PostgrestException(
              message: 'relation "guilds" does not exist', code: '42P01')),
          isNot(contains('relation')));
    });

    test('signs and colours', () {
      expect(guildColor('#6FA3B5'), const Color(0xFF6FA3B5));
      expect(guildColor('kaputt'), const Color(0xFFC9A24B));
      for (final i in guildIconNames.keys.where((i) => i != 'shield')) {
        expect(guildIcon(i), isNot(guildIcon('shield')), reason: i);
      }
      expect(guildTaskIcons.keys, guildTaskTypes.keys);
    });
  });

  group('guild pages', () {
    testWidgets('only guilds of the world are listed', (t) async {
      await _open(
          t,
          GuildListScreen(
              world: WBWorld.ursprung, ownPage: true, service: _Guilds()));
      expect(find.text('Nachtwache'), findsOneWidget);
      await t.tap(find.text('Materie'));
      await t.pump();
      expect(find.text('Nachtwache'), findsNothing);
      expect(find.textContaining('In Materie gibt es noch keine Gilde'),
          findsOneWidget);
      await _close(t);
    });

    testWidgets('a failed load offers another try', (t) async {
      await _open(
          t,
          GuildListScreen(
              world: WBWorld.energie,
              ownPage: true,
              service: _Guilds(
                  problem: const PostgrestException(
                      message: 'Bitte melde dich zuerst an.',
                      code: 'P0001'))));
      expect(find.text('Bitte melde dich zuerst an.'), findsOneWidget);
      expect(find.text('Nochmal laden'), findsOneWidget);
      await _close(t);
    });

    testWidgets('a guest joins and can leave again', (t) async {
      final fake = _Guilds();
      await _open(t, GuildDetailScreen(guildId: 'g1', service: fake));
      expect(find.text('Neue Aufgabe'), findsNothing);
      await t.tap(find.text('Beitreten'));
      await _settle(t);
      expect(find.text('Du gehörst dazu.'), findsOneWidget);
      await t.tap(find.text('Verlassen'));
      await _settle(t);
      await t.tap(find.text('Verlassen').last);
      await _settle(t);
      expect(fake.calls, ['join g1', 'leave g1']);
      await _close(t);
    });

    testWidgets('the lead answers requests and hears who follows', (t) async {
      final fake = _Guilds(role: 'leader', open: false);
      await _open(t, GuildDetailScreen(guildId: 'g1', service: fake));
      expect(find.text('Du leitest diese Gilde.'), findsOneWidget);
      expect(find.text('Neue Aufgabe'), findsOneWidget);
      await t.tap(find.byTooltip('Mira aufnehmen'));
      await _settle(t);
      expect(fake.calls, ['answer c true']);
      await t.tap(find.text('Verlassen'));
      await _settle(t);
      expect(find.textContaining('Lena leitet die Gilde dann'), findsOneWidget);
      await t.tap(find.text('Abbrechen'));
      await _settle(t);
      expect(fake.calls, hasLength(1));
      await _close(t);
    });

    testWidgets('reporting a step', (t) async {
      final fake = _Guilds(role: 'member');
      final page = GuildPage.fromJson(_page(role: 'member'));
      await _open(
          t,
          GuildChallengeScreen(
              guild: page.guild,
              task: page.tasks.single,
              world: WBWorld.ursprung,
              service: fake));
      expect(find.text('3 von 7 Mal'), findsOneWidget);
      await t.tap(find.byTooltip('Eins mehr'));
      await t.pump();
      expect(find.text('4 von 7 Mal'), findsOneWidget);
      await t.tap(find.text('Stand speichern'));
      await _settle(t);
      expect(fake.calls, ['report t1 4']);
      await _close(t);
    });
  });
}
