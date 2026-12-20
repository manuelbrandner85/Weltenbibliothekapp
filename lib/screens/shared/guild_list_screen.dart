// Guilds of the members: find one, join, or start an own.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/guild_service.dart';
import '../../utils/wb_toast.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/guild_parts.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_kit.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_tabs.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/wb/wb_world_meta.dart';
import 'guild_detail_screen.dart';

class GuildListScreen extends StatefulWidget {
  const GuildListScreen({
    super.key,
    this.world = WBWorld.materie,
    this.ownPage = false,
    this.service = const GuildService(),
  });

  /// World shown first; the others are one tap away.
  final WBWorld world;

  /// Opened on its own instead of inside the community tab.
  final bool ownPage;
  final GuildService service;

  @override
  State<GuildListScreen> createState() => _GuildListScreenState();
}

class _GuildListScreenState extends State<GuildListScreen> {
  // The own world first, then the others, then everything.
  late final List<String> _worlds = [
    widget.world.name,
    for (final w in wbWorldKeys)
      if (w != widget.world.name) w,
    '',
  ];
  int _tab = 0;
  List<Guild> _guilds = const [];
  bool _loading = true;
  String? _error;

  Color get _accent => context.wb.palette(widget.world).primary;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await widget.service.all();
      if (!mounted) return;
      setState(() {
        _guilds = list;
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = guildErrorText(e);
        _loading = false;
      });
      // With a list on screen the note below stays away, so say it here.
      if (_guilds.isNotEmpty) WBToast.error(context, _error!);
    }
  }

  Future<void> _open(String id) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => GuildDetailScreen(
            guildId: id, world: widget.world, service: widget.service),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _create() async {
    final world = _worlds[_tab];
    final id = await showGuildSheet<String>(
      context,
      GuildForm(
        accent: _accent,
        world: world.isEmpty ? widget.world.name : world,
        service: widget.service,
      ),
    );
    if (id == null || !mounted) return;
    WBToast.success(context, 'Deine Gilde steht.');
    await _open(id);
  }

  @override
  Widget build(BuildContext context) {
    final world = _worlds[_tab];
    final shown = [
      for (final g in _guilds)
        if (world.isEmpty || g.world == world) g
    ];
    final mine = [
      for (final g in shown)
        if (g.mine) g
    ];
    final others = [
      for (final g in shown)
        if (!g.mine) g
    ];
    return WBScaffold(
      world: widget.world,
      appBar: widget.ownPage
          ? WBGlassAppBar(world: widget.world, title: 'Gilden')
          : null,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'guild_${widget.world.name}_${widget.ownPage}',
        onPressed: _create,
        backgroundColor: _accent,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('Gilde gründen'),
      ),
      body: RefreshIndicator(
        color: _accent,
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(kWBMargin, 4, kWBMargin, 110),
          children: [
            WBTabs(
              world: widget.world,
              labels: [
                for (final w in _worlds) w.isEmpty ? 'Alle' : wbWorldName(w)
              ],
              selected: _tab,
              onSelected: (i) => setState(() => _tab = i),
            ),
            const SizedBox(height: 10),
            const Text(
                'Eine Gilde ist eine feste Gruppe mit gemeinsamen Aufgaben. '
                'Mitglieder gründen und leiten sie selbst.',
                style: guildSoft),
            const SizedBox(height: 16),
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 60),
                child: WBLoading(),
              )
            else if (_error != null && _guilds.isEmpty)
              GuildNote(
                _error!,
                accent: _accent,
                action: 'Nochmal laden',
                onTap: () {
                  setState(() => _loading = true);
                  _load();
                },
              )
            else if (shown.isEmpty)
              GuildNote(
                  world.isEmpty
                      ? 'Noch keine Gilde. Gründe die erste.'
                      : 'In ${wbWorldName(world)} gibt es noch keine Gilde. '
                          'Gründe die erste.',
                  accent: _accent)
            else ...[
              if (mine.isNotEmpty) ...[
                _title('Deine Gilden'),
                for (final g in mine) _card(g, world.isEmpty),
              ],
              if (others.isNotEmpty) ...[
                _title(mine.isEmpty ? 'Gilden' : 'Weitere Gilden'),
                for (final g in others) _card(g, world.isEmpty),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 10),
        child: Semantics(header: true, child: Text(text, style: guildHeading)),
      );

  Widget _card(Guild g, bool withWorld) {
    final state = g.iLead
        ? 'Du leitest sie'
        : g.mine
            ? 'Du bist dabei'
            : g.requested
                ? 'Anfrage läuft'
                : g.full
                    ? 'Voll'
                    : g.open
                        ? 'Offen für alle'
                        : 'Auf Anfrage';
    return Padding(
      key: ValueKey(g.id),
      padding: const EdgeInsets.only(bottom: 12),
      child: WBPanel(
        world: widget.world,
        padding: const EdgeInsets.all(14),
        onTap: () => _open(g.id),
        child: Row(children: [
          GuildEmblem(icon: g.icon, color: g.color),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PlainText(g.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: guildText.copyWith(
                        fontSize: 17, fontWeight: FontWeight.w600)),
                if (g.description.isNotEmpty)
                  PlainText(g.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: guildSoft.copyWith(color: Colors.white70)),
                const SizedBox(height: 4),
                Text(
                    [
                      if (withWorld) wbWorldName(g.world),
                      '${g.members} von ${g.places} Plätzen',
                      state,
                      if (g.running > 0)
                        g.running == 1
                            ? '1 Aufgabe läuft'
                            : '${g.running} Aufgaben laufen',
                    ].join(', '),
                    style: guildSoft),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Colors.white60),
        ]),
      ),
    );
  }
}

/// Starts a guild or changes [guild]. Closes with the id once it is stored.
class GuildForm extends StatefulWidget {
  const GuildForm({
    super.key,
    required this.accent,
    required this.world,
    required this.service,
    this.guild,
  });

  final Color accent;
  final String world;
  final GuildService service;
  final Guild? guild;

  @override
  State<GuildForm> createState() => _GuildFormState();
}

class _GuildFormState extends State<GuildForm> {
  late final _name = TextEditingController(text: widget.guild?.name);
  late final _about = TextEditingController(text: widget.guild?.description);
  late String _world = widget.guild?.world ?? widget.world;
  late int _places = (widget.guild?.places ?? 12).clamp(2, 50).toInt();
  late bool _free = widget.guild?.open ?? true;
  late String _icon = widget.guild?.icon ?? guildIconNames.keys.first;
  late String _color = widget.guild?.color ?? guildColorNames.keys.first;
  bool _busy = false;
  String? _problem;

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().length < 3) {
      setState(() => _problem = 'Der Name braucht mindestens drei Zeichen.');
      return;
    }
    setState(() {
      _busy = true;
      _problem = null;
    });
    final draft = GuildDraft(
      name: _name.text,
      description: _about.text,
      places: _places,
      open: _free,
      icon: _icon,
      color: _color,
    );
    try {
      final old = widget.guild;
      if (old == null) {
        final id = await widget.service.create(_world, draft);
        if (mounted) Navigator.pop(context, id);
      } else {
        await widget.service.edit(old.id, draft);
        if (mounted) Navigator.pop(context, old.id);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _problem = guildErrorText(e);
      });
    }
  }

  Widget _pick(
          {required String label,
          required bool on,
          required VoidCallback tap,
          required Widget child}) =>
      Semantics(
        button: true,
        selected: on,
        label: label,
        onTap: _busy ? null : tap,
        excludeSemantics: true,
        child: InkWell(
          onTap: _busy ? null : tap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: on ? widget.accent : Colors.white12,
                  width: on ? 2 : 1),
            ),
            child: child,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final fresh = widget.guild == null;
    // A sign or colour from before stays choosable.
    final icons = {
      ...guildIconNames.keys,
      if (widget.guild != null) widget.guild!.icon,
    };
    final colors = {
      ...guildColorNames.keys,
      if (widget.guild != null) widget.guild!.color,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(fresh ? 'Gilde gründen' : 'Gilde ändern', style: guildHeading),
        const SizedBox(height: 4),
        const Text('Den Namen und die Beschreibung sehen alle.',
            style: guildSoft),
        const SizedBox(height: 14),
        TextField(
          controller: _name,
          maxLength: 40,
          enabled: !_busy,
          style: guildText,
          decoration: guildField('Name'),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _about,
          maxLength: 300,
          minLines: 2,
          maxLines: 5,
          enabled: !_busy,
          style: guildText,
          decoration: guildField('Worum geht es?'),
        ),
        if (fresh) ...[
          const GuildLabel('Welt'),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final w in wbWorldKeys)
              GuildChoice(
                label: wbWorldName(w),
                selected: _world == w,
                accent: widget.accent,
                onTap: _busy ? null : () => setState(() => _world = w),
              ),
          ]),
        ],
        GuildLabel('Platz für $_places Mitglieder'),
        Slider(
          value: _places.toDouble(),
          min: 2,
          max: 50,
          divisions: 48,
          activeColor: widget.accent,
          semanticFormatterCallback: (v) => '${v.round()} Mitglieder',
          onChanged:
              _busy ? null : (v) => setState(() => _places = v.round()),
        ),
        Row(children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Offen für alle', style: guildText),
                Text(
                    _free
                        ? 'Wer mitmachen will, ist sofort dabei.'
                        : 'Du entscheidest bei jeder Anfrage. Wer dabei ist, '
                            'sehen nur Mitglieder und das Team.',
                    style: guildSoft),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            label: 'Offen für alle',
            child: Switch(
              value: _free,
              onChanged: _busy ? null : (v) => setState(() => _free = v),
            ),
          ),
        ]),
        const GuildLabel('Zeichen'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final i in icons)
            _pick(
              label: guildIconNames[i] ?? 'Bisheriges Zeichen',
              on: _icon == i,
              tap: () => setState(() => _icon = i),
              child: Icon(guildIcon(i),
                  color: _icon == i ? guildColor(_color) : Colors.white60),
            ),
        ]),
        const GuildLabel('Farbe'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in colors)
            _pick(
              label: guildColorNames[c] ?? 'Bisherige Farbe',
              on: _color == c,
              tap: () => setState(() => _color = c),
              child: CircleAvatar(radius: 12, backgroundColor: guildColor(c)),
            ),
        ]),
        if (_problem != null) GuildProblem(_problem!),
        const SizedBox(height: 18),
        GuildButton(
          _busy
              ? 'Wird gespeichert'
              : fresh
                  ? 'Gründen'
                  : 'Speichern',
          accent: widget.accent,
          onTap: _busy ? null : _save,
        ),
      ],
    );
  }
}
