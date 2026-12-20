// One guild: its tasks, its people, and everything the lead can do.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/guild_service.dart';
import '../../utils/wb_toast.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/guild_parts.dart';
import '../../widgets/user_quick_profile_sheet.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_kit.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/wb/wb_world_meta.dart';
import 'guild_challenge_screen.dart';
import 'guild_list_screen.dart';

class GuildDetailScreen extends StatefulWidget {
  const GuildDetailScreen({
    super.key,
    required this.guildId,
    this.world = WBWorld.neutral,
    this.service = const GuildService(),
  });

  final String guildId;

  /// Colours of the world somebody comes from; neutral = those of the guild.
  final WBWorld world;
  final GuildService service;

  @override
  State<GuildDetailScreen> createState() => _GuildDetailScreenState();
}

class _GuildDetailScreenState extends State<GuildDetailScreen> {
  GuildPage? _page;
  String? _error;
  bool _busy = false;

  GuildService get _service => widget.service;

  /// Opened from a notice there is no world yet, then the guild gives it.
  WBWorld get _world => widget.world != WBWorld.neutral
      ? widget.world
      : WBWorld.values.asNameMap()[_page?.guild.world] ?? WBWorld.neutral;
  Color get _accent => context.wb.palette(_world).primary;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final page = await _service.page(widget.guildId);
      if (!mounted) return;
      setState(() {
        _page = page;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = guildErrorText(e));
      if (_page != null) WBToast.error(context, _error!);
    }
  }

  /// Runs one step, says how it went and shows the new state. True = done.
  Future<bool> _do(Future<void> Function() step, {String? done}) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await step();
      if (mounted && done != null) WBToast.success(context, done);
      return true;
    } catch (e) {
      if (mounted) WBToast.error(context, guildErrorText(e));
      return false;
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        await _load();
      }
    }
  }

  /// A step after which the guild is gone for this person.
  Future<void> _doAndClose(Future<void> Function() step, String done) async {
    setState(() => _busy = true);
    try {
      await step();
      if (!mounted) return;
      WBToast.success(context, done);
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      WBToast.error(context, guildErrorText(e));
    }
  }

  Future<void> _join() async {
    var inside = false;
    final ok = await _do(() async {
      inside = await _service.join(widget.guildId);
    });
    if (!ok || !mounted) return;
    WBToast.success(
        context, inside ? 'Du bist dabei.' : 'Deine Anfrage ist unterwegs.');
  }

  Future<void> _leave(GuildPage page) async {
    final g = page.guild;
    final next = page.successor;
    final sure = await askGuild(
      context,
      title: 'Gilde verlassen?',
      text: !g.iLead
          ? 'Deine Punkte behältst du.'
          : next == null
              ? 'Du bist allein in der Gilde. Wenn du gehst, wird sie '
                  'gelöscht.'
              : '${next.name} leitet die Gilde dann. Wenn jemand anders sie '
                  'leiten soll, gib die Leitung vorher ab.',
      action: 'Verlassen',
    );
    if (!sure || !mounted) return;
    if (g.iLead && next == null) {
      await _doAndClose(
          () => _service.leave(g.id), 'Die Gilde ist gelöscht.');
    } else {
      await _do(() => _service.leave(g.id),
          done: 'Du hast die Gilde verlassen.');
    }
  }

  Future<void> _edit(Guild g) async {
    final id = await showGuildSheet<String>(
      context,
      GuildForm(
          accent: _accent, world: g.world, service: _service, guild: g),
    );
    if (id == null || !mounted) return;
    WBToast.success(context, 'Gespeichert.');
    await _load();
  }

  Future<void> _dissolve(Guild g) async {
    final sure = await askGuild(context,
        title: 'Gilde auflösen?',
        text: 'Die Gilde und ihre Aufgaben sind danach für alle weg. '
            'Schon erhaltene Punkte bleiben.',
        action: 'Auflösen');
    if (!sure || !mounted) return;
    await _doAndClose(() => _service.dissolve(g.id), 'Die Gilde ist aufgelöst.');
  }

  Future<void> _removeAsTeam(Guild g) async {
    final reason = await showGuildSheet<String>(
        context, _TeamRemoval(name: g.name, accent: _accent));
    if (reason == null || !mounted) return;
    await _doAndClose(
        () => _service.removeAsTeam(g.id, reason), 'Die Gilde ist entfernt.');
  }

  Future<void> _newTask(Guild g) async {
    final done = await showGuildSheet<bool>(
      context,
      GuildTaskForm(guildId: g.id, accent: _accent, service: _service),
    );
    if (done != true || !mounted) return;
    WBToast.success(context, 'Die Aufgabe läuft.');
    await _load();
  }

  Future<void> _openTask(Guild g, GuildTask t) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => GuildChallengeScreen(
            guild: g, task: t, world: _world, service: _service),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _person(Guild g, GuildPerson p) async {
    final pick = await showGuildSheet<String>(
      context,
      Builder(
        builder: (ctx) {
          Widget row(String key, IconData icon, String label) => ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: 52,
                leading: Icon(icon, color: Colors.white70),
                title: Text(label, style: guildText),
                onTap: () => Navigator.pop(ctx, key),
              );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PlainText(p.name, style: guildHeading),
              const SizedBox(height: 8),
              row('profile', Icons.person_outline, 'Profil ansehen'),
              if (g.iLead) ...[
                if (p.role == 'member')
                  row('elder', Icons.star_rounded, 'Zur Stellvertretung machen')
                else
                  row('member', Icons.person_outline,
                      'Stellvertretung beenden'),
                row('leader', Icons.shield_outlined, 'Leitung übergeben'),
              ],
              row('remove', Icons.person_remove_rounded,
                  'Aus der Gilde entfernen'),
            ],
          );
        },
      ),
    );
    if (pick == null || !mounted) return;
    switch (pick) {
      case 'profile':
        await _profile(p);
      case 'elder':
        await _do(() => _service.setRole(g.id, p.id, 'elder'),
            done: '${p.name} vertritt dich jetzt.');
      case 'member':
        await _do(() => _service.setRole(g.id, p.id, 'member'),
            done: 'Gespeichert.');
      case 'leader':
        final sure = await askGuild(context,
            title: 'Leitung übergeben?',
            text: '${p.name} leitet die Gilde dann, und du bist '
                'Stellvertretung. Zurückgeben kann sie nur ${p.name}.',
            action: 'Übergeben');
        if (!sure || !mounted) return;
        await _do(() => _service.setRole(g.id, p.id, 'leader'),
            done: '${p.name} leitet die Gilde jetzt.');
      case 'remove':
        final sure = await askGuild(context,
            title: '${p.name} entfernen?',
            text: '${p.name} bekommt einen Hinweis und gehört dann nicht '
                'mehr zur Gilde. Zurück geht es nur mit einer Anfrage, die '
                'du annimmst.',
            action: 'Entfernen');
        if (!sure || !mounted) return;
        await _do(() => _service.removeMember(g.id, p.id),
            done: '${p.name} ist nicht mehr dabei.');
    }
  }

  Future<void> _profile(GuildPerson p) => UserQuickProfileSheet.show(context,
      username: p.name, avatarUrl: p.avatar, accent: _accent);

  @override
  Widget build(BuildContext context) {
    final page = _page;
    final g = page?.guild;
    return WBScaffold(
      world: _world,
      appBar: WBGlassAppBar(
        world: _world,
        title: 'Gilde',
        actions: [
          if (page != null && g != null && (g.iLead || page.team))
            PopupMenuButton<String>(
              tooltip: 'Mehr',
              enabled: !_busy,
              icon: const Icon(Icons.more_vert, color: Colors.white70),
              onSelected: (pick) {
                if (pick == 'edit') _edit(g);
                if (pick == 'dissolve') _dissolve(g);
                if (pick == 'team') _removeAsTeam(g);
              },
              itemBuilder: (_) => [
                if (g.iLead) ...const [
                  PopupMenuItem(value: 'edit', child: Text('Gilde ändern')),
                  PopupMenuItem(
                      value: 'dissolve', child: Text('Gilde auflösen')),
                ],
                if (page.team)
                  const PopupMenuItem(
                      value: 'team', child: Text('Als Team entfernen')),
              ],
            ),
        ],
      ),
      body: page == null
          ? Center(
              child: _error == null
                  ? const WBLoading()
                  : Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: kWBMargin),
                      child: GuildNote(
                        _error!,
                        accent: _accent,
                        action: 'Nochmal laden',
                        onTap: () {
                          setState(() => _error = null);
                          _load();
                        },
                      ),
                    ),
            )
          : RefreshIndicator(
              color: _accent,
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding:
                    const EdgeInsets.fromLTRB(kWBMargin, 12, kWBMargin, 40),
                children: _content(page),
              ),
            ),
    );
  }

  List<Widget> _content(GuildPage page) {
    final g = page.guild;
    final people = page.people;
    final running = [
      for (final t in page.tasks)
        if (t.running) t
    ];
    final past = [
      for (final t in page.tasks)
        if (!t.running) t
    ];
    return [
      Row(children: [
        GuildEmblem(icon: g.icon, color: g.color, size: 64),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PlainText(g.name, style: guildHeading.copyWith(fontSize: 24)),
              const SizedBox(height: 4),
              Text(
                  [
                    wbWorldName(g.world),
                    '${g.members} von ${g.places} Plätzen',
                    g.open ? 'offen für alle' : 'auf Anfrage',
                  ].join(', '),
                  style: guildSoft),
            ],
          ),
        ),
      ]),
      if (g.description.isNotEmpty) ...[
        const SizedBox(height: 16),
        PlainText(g.description, style: guildText),
      ],
      const SizedBox(height: 18),
      ..._myPart(page),
      if (page.requests.isNotEmpty) ...[
        _title('Anfragen'),
        for (final p in page.requests) _request(g, p),
      ],
      _title('Aufgaben'),
      if (running.isEmpty)
        Text(
            g.iManage
                ? 'Gerade läuft keine. Leg eine für alle an.'
                : 'Gerade läuft keine.',
            style: guildSoft),
      for (final t in running) _task(g, t),
      if (g.iManage && running.length < 3)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _busy ? null : () => _newTask(g),
            style: TextButton.styleFrom(
                foregroundColor: _accent, minimumSize: const Size(48, 48)),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Neue Aufgabe'),
          ),
        ),
      if (past.isNotEmpty)
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          shape: const Border(),
          collapsedShape: const Border(),
          iconColor: Colors.white60,
          collapsedIconColor: Colors.white60,
          title: Text('Vorbei (${past.length})', style: guildText),
          children: [for (final t in past) _task(g, t)],
        ),
      _title('Mitglieder'),
      if (people == null)
        const Text('Wer dabei ist, sehen nur die Mitglieder.',
            style: guildSoft)
      else
        for (final p in people) _member(g, p),
    ];
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(top: 26, bottom: 10),
        child: Semantics(header: true, child: Text(text, style: guildHeading)),
      );

  List<Widget> _myPart(GuildPage page) {
    final g = page.guild;
    if (g.mine) {
      return [
        Row(children: [
          Expanded(
            child: Text(
                switch (g.myRole) {
                  'leader' => 'Du leitest diese Gilde.',
                  'elder' => 'Du vertrittst die Leitung.',
                  _ => 'Du gehörst dazu.',
                },
                style: guildText),
          ),
          TextButton(
            onPressed: _busy ? null : () => _leave(page),
            style: TextButton.styleFrom(
                foregroundColor: Colors.white70,
                minimumSize: const Size(48, 48)),
            child: const Text('Verlassen'),
          ),
        ]),
      ];
    }
    if (g.requested) {
      return [
        const Text('Deine Anfrage ist unterwegs. Die Leitung antwortet dir.',
            style: guildText),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: _busy
                ? null
                : () => _do(() => _service.leave(g.id),
                    done: 'Anfrage zurückgenommen.'),
            style: TextButton.styleFrom(
                foregroundColor: _accent, minimumSize: const Size(48, 48)),
            child: const Text('Anfrage zurücknehmen'),
          ),
        ),
      ];
    }
    if (g.full) {
      return const [
        Text('Alle Plätze sind besetzt. Schau später wieder vorbei.',
            style: guildText)
      ];
    }
    return [
      GuildButton(g.open ? 'Beitreten' : 'Anfrage schicken',
          accent: _accent, onTap: _busy ? null : _join),
      if (!g.open)
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text('Die Leitung entscheidet, wer dazukommt.',
              style: guildSoft),
        ),
    ];
  }

  Widget _request(Guild g, GuildPerson p) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          Expanded(
            child: InkWell(
              onTap: () => _profile(p),
              borderRadius: BorderRadius.circular(12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Row(children: [
                  GuildAvatar(name: p.name, url: p.avatar),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PlainText(p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: guildText),
                  ),
                ]),
              ),
            ),
          ),
          IconButton(
            tooltip: '${p.name} ablehnen',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const Icon(Icons.close_rounded, color: Colors.white70),
            onPressed: _busy
                ? null
                : () => _do(() => _service.answer(g.id, p.id, false),
                    done: 'Abgelehnt.'),
          ),
          IconButton(
            tooltip: '${p.name} aufnehmen',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: Icon(Icons.check_rounded, color: _accent),
            onPressed: _busy
                ? null
                : () => _do(() => _service.answer(g.id, p.id, true),
                    done: '${p.name} ist dabei.'),
          ),
        ]),
      );

  Widget _task(Guild g, GuildTask t) => Padding(
        key: ValueKey(t.id),
        padding: const EdgeInsets.only(bottom: 10),
        child: WBPanel(
          world: _world,
          padding: const EdgeInsets.all(14),
          onTap: () => _openTask(g, t),
          child: Row(children: [
            ExcludeSemantics(
              child: Icon(guildTaskIcons[t.type] ?? Icons.auto_awesome,
                  color: _accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PlainText(t.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: guildText.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                      [
                        t.endText(DateTime.now()),
                        if (g.mine)
                          t.done ? 'von dir geschafft' : t.stepText(t.value),
                        t.finished == 1
                            ? '1 Person am Ziel'
                            : '${t.finished} Personen am Ziel',
                      ].join(', '),
                      style: guildSoft),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white60),
          ]),
        ),
      );

  Widget _member(Guild g, GuildPerson p) {
    final canManage = !p.me &&
        p.role != 'leader' &&
        (g.iLead || (g.iManage && p.role == 'member'));
    return Row(children: [
      Expanded(
        child: InkWell(
          onTap: p.me ? null : () => _profile(p),
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Row(children: [
              GuildAvatar(name: p.name, url: p.avatar),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlainText(p.me ? '${p.name} (du)' : p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: guildText),
                    if (p.role != 'member')
                      Text(guildRoles[p.role] ?? '', style: guildSoft),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ),
      if (canManage)
        IconButton(
          tooltip: 'Mehr zu ${p.name}',
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: const Icon(Icons.more_vert, color: Colors.white60),
          onPressed: _busy ? null : () => _person(g, p),
        ),
    ]);
  }
}

/// The team says why a guild has to go. Closes with the reason.
class _TeamRemoval extends StatefulWidget {
  const _TeamRemoval({required this.name, required this.accent});

  final String name;
  final Color accent;

  @override
  State<_TeamRemoval> createState() => _TeamRemovalState();
}

class _TeamRemovalState extends State<_TeamRemoval> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PlainText('„${widget.name}“ entfernen', style: guildHeading),
          const SizedBox(height: 4),
          const Text(
              'Die Gilde ist danach für alle weg. Die Leitung bekommt einen '
              'Hinweis mit deinem Grund, und der Schritt steht im Protokoll.',
              style: guildSoft),
          const SizedBox(height: 14),
          TextField(
            controller: _reason,
            maxLength: 300,
            minLines: 1,
            maxLines: 4,
            style: guildText,
            decoration: guildField('Grund'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          GuildButton(
            'Gilde entfernen',
            accent: widget.accent,
            onTap: _reason.text.trim().length < 3
                ? null
                : () => Navigator.pop(context, _reason.text.trim()),
          ),
        ],
      );
}
