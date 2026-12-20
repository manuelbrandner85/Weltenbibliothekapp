// One task of a guild: what to do, how far I am, how far the others are.
// Reports are stored and paid by the database, once per person and task.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/guild_service.dart';
import '../../services/points_service.dart';
import '../../utils/wb_toast.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/guild_parts.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';

class GuildChallengeScreen extends StatefulWidget {
  const GuildChallengeScreen({
    super.key,
    required this.guild,
    required this.task,
    required this.world,
    this.service = const GuildService(),
  });

  final Guild guild;
  final GuildTask task;
  final WBWorld world;
  final GuildService service;

  @override
  State<GuildChallengeScreen> createState() => _GuildChallengeScreenState();
}

class _GuildChallengeScreenState extends State<GuildChallengeScreen> {
  late GuildTask _task = widget.task;
  late int _value = widget.task.value;
  bool _busy = false;

  Color get _accent => context.wb.palette(widget.world).primary;

  /// Fresh numbers of everybody.
  Future<void> _reload() async {
    try {
      final page = await widget.service.page(widget.guild.id);
      if (!mounted) return;
      for (final t in page.tasks) {
        if (t.id == _task.id) {
          setState(() {
            _task = t;
            _value = t.value;
          });
          return;
        }
      }
      WBToast.info(context, 'Diese Aufgabe gibt es nicht mehr.');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) WBToast.error(context, guildErrorText(e));
    }
  }

  Future<void> _report(int value) async {
    setState(() => _busy = true);
    try {
      final r = await widget.service.report(_task.id, value);
      if (!mounted) return;
      if (r.points > 0) {
        WBToast.success(context, 'Geschafft, ${r.points} Punkte für dich.');
        // The total shown elsewhere comes from the server.
        unawaited(PointsService.instance
            .restore()
            .then<void>((_) {}, onError: (_) {}));
      } else {
        WBToast.success(context, r.done ? 'Geschafft.' : 'Gespeichert.');
      }
      await _reload();
    } catch (e) {
      if (mounted) WBToast.error(context, guildErrorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove() async {
    final sure = await askGuild(context,
        title: 'Aufgabe entfernen?',
        text: 'Die Aufgabe und alle Stände sind danach weg. Schon erhaltene '
            'Punkte bleiben.',
        action: 'Entfernen');
    if (!sure || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.service.removeTask(_task.id);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      WBToast.error(context, guildErrorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = _task;
    return WBScaffold(
      world: widget.world,
      appBar: WBGlassAppBar(
        world: widget.world,
        title: 'Aufgabe',
        actions: [
          if (widget.guild.iManage)
            IconButton(
              tooltip: 'Aufgabe entfernen',
              icon: const Icon(Icons.delete_outline, color: Colors.white70),
              onPressed: _busy ? null : _remove,
            ),
        ],
      ),
      body: RefreshIndicator(
        color: _accent,
        onRefresh: _reload,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(kWBMargin, 12, kWBMargin, 40),
          children: [
            PlainText(t.title, style: guildHeading.copyWith(fontSize: 24)),
            const SizedBox(height: 6),
            Text(
                [
                  guildTaskTypes[t.type] ?? 'Aufgabe',
                  t.endText(DateTime.now()),
                  if (t.goal > 1) 'Ziel: ${t.goal} Mal',
                ].join(', '),
                style: guildSoft),
            if (t.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              PlainText(t.description, style: guildText),
            ],
            const SizedBox(height: 18),
            WBPanel(
              world: widget.world,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _mine(t),
              ),
            ),
            const SizedBox(height: 24),
            Semantics(
              header: true,
              child: const Text('So weit sind alle', style: guildHeading),
            ),
            const SizedBox(height: 10),
            if (t.progress.isEmpty)
              Text(
                  widget.guild.mine
                      ? 'Noch niemand hat etwas eingetragen.'
                      : 'Das sehen nur Mitglieder der Gilde.',
                  style: guildSoft)
            else
              for (final p in t.progress) _row(t, p),
          ],
        ),
      ),
    );
  }

  List<Widget> _mine(GuildTask t) {
    if (!widget.guild.mine) {
      return const [
        Text('Tritt der Gilde bei, um mitzumachen.', style: guildText)
      ];
    }
    if (t.done) {
      return [
        Row(children: [
          Icon(Icons.check_rounded, color: _accent),
          const SizedBox(width: 10),
          const Expanded(
              child: Text('Du hast das Ziel erreicht.', style: guildText)),
        ])
      ];
    }
    if (!t.running) {
      return [
        Text('Diese Aufgabe ist vorbei. Dein Stand: ${t.stepText(t.value)}.',
            style: guildText)
      ];
    }
    return [
      if (t.goal == 1) ...[
        const Text('Trag es ein, sobald du es getan hast.', style: guildText),
        const SizedBox(height: 14),
        GuildButton('Geschafft',
            accent: _accent, onTap: _busy ? null : () => _report(1)),
      ] else ...[
        const Text('Wie oft hast du es schon getan?', style: guildText),
        const SizedBox(height: 10),
        Row(children: [
          IconButton(
            tooltip: 'Eins weniger',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const Icon(Icons.remove_rounded, color: Colors.white),
            onPressed:
                _busy || _value <= 0 ? null : () => setState(() => _value--),
          ),
          Expanded(
            child: Text(t.stepText(_value),
                textAlign: TextAlign.center,
                style: guildHeading.copyWith(color: _accent)),
          ),
          IconButton(
            tooltip: 'Eins mehr',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const Icon(Icons.add_rounded, color: Colors.white),
            onPressed: _busy || _value >= t.goal
                ? null
                : () => setState(() => _value++),
          ),
        ]),
        if (t.goal > 20)
          Slider(
            value: _value.clamp(0, t.goal).toDouble(),
            max: t.goal.toDouble(),
            divisions: t.goal,
            activeColor: _accent,
            semanticFormatterCallback: (v) => t.stepText(v.round()),
            onChanged:
                _busy ? null : (v) => setState(() => _value = v.round()),
          ),
        const SizedBox(height: 12),
        GuildButton('Stand speichern',
            accent: _accent,
            onTap: _busy || _value == t.value ? null : () => _report(_value)),
      ],
      const SizedBox(height: 12),
      Text(
          'Am Ziel gibt es einmal ${t.reward} Punkte, für höchstens zwei '
          'Gilden-Aufgaben in sieben Tagen.',
          style: guildSoft),
    ];
  }

  Widget _row(GuildTask t, GuildProgress p) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(children: [
          GuildAvatar(name: p.person.name, url: p.person.avatar),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PlainText(p.person.me ? 'Du' : p.person.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: guildText),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: (p.value / t.goal).clamp(0.0, 1.0),
                  minHeight: 4,
                  color: _accent,
                  backgroundColor: Colors.white12,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(p.done ? 'Geschafft' : t.stepText(p.value), style: guildSoft),
        ]),
      );
}

/// Writes a new task for a guild. Closes with true once it is stored.
class GuildTaskForm extends StatefulWidget {
  const GuildTaskForm({
    super.key,
    required this.guildId,
    required this.accent,
    required this.service,
  });

  final String guildId;
  final Color accent;
  final GuildService service;

  @override
  State<GuildTaskForm> createState() => _GuildTaskFormState();
}

class _GuildTaskFormState extends State<GuildTaskForm> {
  final _title = TextEditingController();
  final _about = TextEditingController();
  final _goal = TextEditingController(text: '7');
  String _type = guildTaskTypes.keys.first;
  int _days = 7;
  bool _busy = false;
  String? _problem;

  @override
  void dispose() {
    _title.dispose();
    _about.dispose();
    _goal.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final goal = int.tryParse(_goal.text.trim()) ?? 0;
    final problem = _title.text.trim().length < 3
        ? 'Der Titel braucht mindestens drei Zeichen.'
        : goal < 1 || goal > 1000
            ? 'Das Ziel liegt zwischen 1 und 1000.'
            : null;
    if (problem != null) {
      setState(() => _problem = problem);
      return;
    }
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await widget.service.createTask(widget.guildId,
          title: _title.text,
          description: _about.text,
          type: _type,
          days: _days,
          goal: goal);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _problem = guildErrorText(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Neue Aufgabe', style: guildHeading),
          const SizedBox(height: 4),
          const Text('Alle in der Gilde können mitmachen.', style: guildSoft),
          const SizedBox(height: 14),
          TextField(
            controller: _title,
            maxLength: 60,
            enabled: !_busy,
            style: guildText,
            decoration: guildField('Titel'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _about,
            maxLength: 300,
            minLines: 2,
            maxLines: 5,
            enabled: !_busy,
            style: guildText,
            decoration: guildField('Was ist zu tun?'),
          ),
          const GuildLabel('Art'),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final e in guildTaskTypes.entries)
              GuildChoice(
                label: e.value,
                selected: _type == e.key,
                accent: widget.accent,
                onTap: _busy ? null : () => setState(() => _type = e.key),
              ),
          ]),
          GuildLabel('Läuft $_days Tage, heute ist der erste'),
          Slider(
            value: _days.toDouble(),
            min: 3,
            max: 30,
            divisions: 27,
            activeColor: widget.accent,
            semanticFormatterCallback: (v) => '${v.round()} Tage',
            onChanged:
                _busy ? null : (v) => setState(() => _days = v.round()),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _goal,
            enabled: !_busy,
            keyboardType: TextInputType.number,
            style: guildText,
            decoration: guildField('Wie oft soll jeder es tun?'),
          ),
          const SizedBox(height: 12),
          Text('Am Ziel bekommt jeder einmal ${guildTaskPoints(_days)} Punkte.',
              style: guildSoft),
          if (_problem != null) GuildProblem(_problem!),
          const SizedBox(height: 18),
          GuildButton(
            _busy ? 'Wird gespeichert' : 'Aufgabe anlegen',
            accent: widget.accent,
            onTap: _busy ? null : _save,
          ),
        ],
      );
}
