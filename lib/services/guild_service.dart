// Guilds: groups of members with shared tasks.
//
// All rules live in the database (migration v226): who may join, lead, remove
// and what a task is worth. The app only asks and shows the answer; refusals
// come back as finished German sentences.
library;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../utils/wb_error_text.dart';
import 'admin_api_client.dart';

/// Kinds of tasks with their name for people.
const Map<String, String> guildTaskTypes = {
  'silence': 'Schweigen',
  'manifestation': 'Manifestation',
  'quiz': 'Wissen',
  'shadow': 'Schattenarbeit',
  'frequency': 'Frequenzen',
  'remote_viewing': 'Fernwahrnehmung',
};

/// What somebody is in a guild.
const Map<String, String> guildRoles = {
  'leader': 'Leitung',
  'elder': 'Stellvertretung',
  'member': 'Mitglied',
};

/// The sentence to show for a failed call.
String guildErrorText(Object? e) {
  if (e is PostgrestException) {
    // P0001: raised on purpose by the guild functions, already in German.
    if (e.code == 'P0001' && e.message.trim().isNotEmpty) return e.message;
    if (e.code == '42501') return 'Bitte melde dich zuerst an.';
  }
  if (e is AdminApiException) return e.grund;
  return wbErrorText(e);
}

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
DateTime? _date(Object? v) => DateTime.tryParse('${v ?? ''}')?.toLocal();
List<T> _rows<T>(Object? raw, T Function(Map<String, dynamic>) read) => [
      if (raw is List)
        for (final r in raw)
          if (r is Map) read(Map<String, dynamic>.from(r)),
    ];

class Guild {
  const Guild({
    required this.id,
    required this.name,
    required this.world,
    this.description = '',
    this.members = 0,
    this.places = 12,
    this.open = true,
    this.icon = 'shield',
    this.color = '#C9A24B',
    this.leader,
    this.myRole,
    this.requested = false,
    this.running = 0,
  });

  factory Guild.fromJson(Map<String, dynamic> j) => Guild(
        id: '${j['id'] ?? ''}',
        name: '${j['name'] ?? ''}',
        world: '${j['world'] ?? ''}',
        description: '${j['description'] ?? ''}',
        members: _int(j['members']),
        places: j['max_members'] == null ? 12 : _int(j['max_members']),
        open: j['open'] != false,
        icon: '${j['emblem_icon'] ?? 'shield'}',
        color: '${j['emblem_color'] ?? '#C9A24B'}',
        leader: j['leader']?.toString(),
        myRole: j['my_role']?.toString(),
        requested: j['requested'] == true,
        running: _int(j['running']),
      );

  final String id;
  final String name;
  final String world;
  final String description;
  final int members;
  final int places;

  /// Everybody may come in; otherwise the lead answers requests.
  final bool open;
  final String icon;
  final String color;
  final String? leader;

  /// null = not a member.
  final String? myRole;
  final bool requested;

  /// Tasks running right now.
  final int running;

  bool get mine => myRole != null;
  bool get full => members >= places;
  bool get iLead => myRole == 'leader';

  /// Lead or deputy.
  bool get iManage => iLead || myRole == 'elder';
}

/// Somebody in a guild, or somebody who wants to come in.
class GuildPerson {
  const GuildPerson({
    required this.id,
    required this.name,
    this.avatar,
    this.role = 'member',
    this.since,
    this.me = false,
  });

  factory GuildPerson.fromJson(Map<String, dynamic> j) => GuildPerson(
        id: '${j['id'] ?? ''}',
        name: '${j['name'] ?? 'Mitglied'}',
        avatar: j['avatar']?.toString(),
        role: '${j['role'] ?? 'member'}',
        since: _date(j['joined_at']),
        me: j['me'] == true,
      );

  final String id;
  final String name;
  final String? avatar;
  final String role;
  final DateTime? since;
  final bool me;
}

/// How far somebody is with a task.
class GuildProgress {
  const GuildProgress({
    required this.person,
    required this.value,
    this.done = false,
  });

  factory GuildProgress.fromJson(Map<String, dynamic> j) => GuildProgress(
        person: GuildPerson.fromJson(j),
        value: _int(j['value']),
        done: j['done'] == true,
      );

  final GuildPerson person;
  final int value;
  final bool done;
}

class GuildTask {
  const GuildTask({
    required this.id,
    required this.title,
    this.description = '',
    this.type = 'silence',
    this.end,
    this.goal = 1,
    this.reward = 0,
    this.running = false,
    this.finished = 0,
    this.value = 0,
    this.done = false,
    this.progress = const [],
  });

  factory GuildTask.fromJson(Map<String, dynamic> j) => GuildTask(
        id: '${j['id'] ?? ''}',
        title: '${j['title'] ?? ''}',
        description: '${j['description'] ?? ''}',
        type: '${j['type'] ?? ''}',
        end: _date(j['end']),
        goal: _int(j['goal']) < 1 ? 1 : _int(j['goal']),
        reward: _int(j['reward']),
        running: j['running'] == true,
        finished: _int(j['finished']),
        value: _int(j['value']),
        done: j['done'] == true,
        progress: _rows(j['progress'], GuildProgress.fromJson),
      );

  final String id;
  final String title;
  final String description;
  final String type;

  /// Last day it counts.
  final DateTime? end;
  final int goal;
  final int reward;
  final bool running;

  /// Members who reached the goal.
  final int finished;

  /// How far I am.
  final int value;
  final bool done;
  final List<GuildProgress> progress;

  /// Steps of the whole task: "3 von 7 Mal", or "geschafft".
  String stepText(int value) => goal == 1
      ? (value >= 1 ? 'Geschafft' : 'Noch offen')
      : '$value von $goal Mal';

  String endText(DateTime now) {
    final e = end;
    if (!running || e == null) return 'Vorbei';
    // Rounded: the day the clocks change has 23 or 25 hours.
    final hours = DateTime(e.year, e.month, e.day)
        .difference(DateTime(now.year, now.month, now.day))
        .inHours;
    final left = (hours / 24).round();
    if (left <= 0) return 'Endet heute';
    return left == 1 ? 'Endet morgen' : 'Noch $left Tage';
  }
}

/// Everything on the page of one guild.
class GuildPage {
  const GuildPage({
    required this.guild,
    this.people,
    this.requests = const [],
    this.tasks = const [],
    this.team = false,
  });

  factory GuildPage.fromJson(Map<String, dynamic> j) => GuildPage(
        guild: Guild.fromJson(j),
        people: j['people'] == null
            ? null
            : _rows(j['people'], GuildPerson.fromJson),
        requests: _rows(j['requests'], GuildPerson.fromJson),
        tasks: _rows(j['tasks'], GuildTask.fromJson),
        team: j['team'] == true,
      );

  final Guild guild;

  /// null: a closed guild does not show its people to outsiders.
  final List<GuildPerson>? people;
  final List<GuildPerson> requests;
  final List<GuildTask> tasks;

  /// I am in the team and may remove this guild.
  final bool team;

  /// Who leads when the leader leaves: a deputy first, then whoever is here
  /// longest (the list comes sorted that way).
  GuildPerson? get successor {
    for (final p in people ?? const <GuildPerson>[]) {
      if (p.role != 'leader') return p;
    }
    return null;
  }
}

/// What a guild looks like while it is written.
class GuildDraft {
  const GuildDraft({
    required this.name,
    required this.description,
    required this.places,
    required this.open,
    required this.icon,
    required this.color,
  });

  final String name;
  final String description;
  final int places;
  final bool open;
  final String icon;
  final String color;

  Map<String, dynamic> get params => {
        'p_name': name.trim(),
        'p_description': description.trim(),
        'p_max': places,
        'p_open': open,
        'p_icon': icon,
        'p_color': color,
      };
}

class GuildReport {
  const GuildReport({required this.done, required this.points});
  final bool done;
  final int points;
}

/// All calls throw; [guildErrorText] turns the problem into a sentence.
class GuildService {
  const GuildService();

  Future<dynamic> _ask(String name, [Map<String, dynamic>? params]) =>
      Supabase.instance.client
          .rpc(name, params: params)
          .timeout(const Duration(seconds: 20));

  /// Guilds of all worlds, the own ones first.
  Future<List<Guild>> all() async =>
      _rows(await _ask('guild_list'), Guild.fromJson);

  Future<GuildPage> page(String id) async => GuildPage.fromJson(
      Map<String, dynamic>.from(await _ask('guild_page', {'p_guild': id})));

  /// Gives the id of the new guild.
  Future<String> create(String world, GuildDraft d) async =>
      '${await _ask('guild_create', {'p_world': world, ...d.params})}';

  Future<void> edit(String id, GuildDraft d) =>
      _ask('guild_edit', {'p_guild': id, ...d.params});

  /// True = in, false = the lead has to answer first.
  Future<bool> join(String id) async =>
      await _ask('guild_join', {'p_guild': id}) == 'joined';

  /// Leaves or takes back the own request. False = the guild is gone now.
  Future<bool> leave(String id) async =>
      await _ask('guild_leave', {'p_guild': id}) != 'dissolved';

  Future<void> answer(String id, String person, bool yes) =>
      _ask('guild_answer', {'p_guild': id, 'p_person': person, 'p_yes': yes});

  /// 'leader' hands the lead over.
  Future<void> setRole(String id, String person, String role) => _ask(
      'guild_set_role', {'p_guild': id, 'p_person': person, 'p_role': role});

  Future<void> removeMember(String id, String person) =>
      _ask('guild_remove_member', {'p_guild': id, 'p_person': person});

  Future<void> dissolve(String id) => _ask('guild_dissolve', {'p_guild': id});

  Future<void> createTask(String id,
          {required String title,
          required String description,
          required String type,
          required int days,
          required int goal}) =>
      _ask('guild_task_create', {
        'p_guild': id,
        'p_title': title.trim(),
        'p_description': description.trim(),
        'p_type': type,
        'p_days': days,
        'p_goal': goal,
      });

  Future<void> removeTask(String task) =>
      _ask('guild_task_remove', {'p_task': task});

  Future<GuildReport> report(String task, int value) async {
    final raw =
        await _ask('guild_task_report', {'p_task': task, 'p_value': value});
    final j = raw is Map ? raw : const {};
    return GuildReport(done: j['done'] == true, points: _int(j['points']));
  }

  /// The team takes a guild away; checked and written down by the worker.
  Future<void> removeAsTeam(String id, String reason) =>
      AdminApiClient.instance.postJson('/api/admin/guilds/$id/remove',
          body: {'reason': reason.trim()});
}

/// Points of a task, as the database sets them: five per day, at most 100.
int guildTaskPoints(int days) => days * 5 > 100 ? 100 : days * 5;
