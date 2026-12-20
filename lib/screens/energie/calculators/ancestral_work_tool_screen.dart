import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/services/spirit_store.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../data/spirit_tables.dart';
import '../../../services/ancestor_tree.dart';
import '../../../utils/wb_error_text.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb_empty_text.dart';
import '../../../widgets/restriction_gate.dart';
// ─────────────────────────────────────────────────────────────────────────────
// AncestralWorkToolScreen – 4 Tabs
//   Tab 0: Ahnen   (eingetragene Ahnen, hinzufügen/bearbeiten)
//   Tab 1: Muster  (Familien-/Generationsmuster, hinzufügen/bearbeiten)
//   Tab 2: Rituale (8 öffentliche Rituale aus verschiedenen Traditionen)
//   Tab 3: Stammbaum (same people as Ahnen, by generation)
// ─────────────────────────────────────────────────────────────────────────────

const _kAmber = Color(0xFFD4A24C);
const _kDarkBg = Color(0xFF070608);
const _kCardBg = Color(0xFF1E1922);
const _kBorder = Color(0xFF2A2A4E);
const _kPrimary = Color(0xFF9E38FF);
const _kSecondary = Color(0xFFBB85FF);

final _db = Supabase.instance.client;

class AncestralWorkToolScreen extends StatefulWidget {
  const AncestralWorkToolScreen({super.key});

  @override
  State<AncestralWorkToolScreen> createState() =>
      _AncestralWorkToolScreenState();
}

class _AncestralWorkToolScreenState extends State<AncestralWorkToolScreen>
    with TickerProviderStateMixin {
  late final TabController _tabs;
  late AnimationController _bgCtrl;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _bgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _kDarkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        title: const Text('Ahnenarbeit',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: _kAmber,
          labelColor: _kAmber,
          unselectedLabelColor: Colors.white54,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(icon: Icon(Icons.family_restroom), text: 'Ahnen'),
            Tab(icon: Icon(Icons.hub_outlined), text: 'Muster'),
            Tab(icon: Icon(Icons.auto_stories), text: 'Rituale'),
            Tab(icon: Icon(Icons.account_tree), text: 'Stammbaum'),
          ],
        ),
      ),
      body: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (context, child) => Stack(
          children: [
            const Positioned.fill(child: WBAppBarWall(world: WBWorld.energie)),
            Positioned(
              top: -80 + _bgCtrl.value * 50,
              right: -60,
              child: _CineOrb(
                  color: _kPrimary,
                  size: 280,
                  opacity: 0.10 + _bgCtrl.value * 0.05),
            ),
            Positioned(
              bottom: -80,
              left: -60 + _bgCtrl.value * 30,
              child: _CineOrb(color: _kSecondary, size: 240, opacity: 0.08),
            ),
            Positioned(
              top: MediaQuery.of(context).size.height * 0.45,
              left: MediaQuery.of(context).size.width * 0.2,
              child: _CineOrb(
                  color: _kAmber,
                  size: 160,
                  opacity: 0.04 + _bgCtrl.value * 0.03),
            ),
            child!,
          ],
        ),
        child: TabBarView(
          controller: _tabs,
          children: const [
            _AncestorsTab(),
            _PatternsTab(),
            _RitualsTab(),
            _TreeTab(),
          ],
        ),
      ),
    );
  }
}

class _CineOrb extends StatelessWidget {
  final Color color;
  final double size;
  final double opacity;
  const _CineOrb(
      {required this.color, required this.size, required this.opacity});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: WBBoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [
            color.withValues(alpha: opacity),
            color.withValues(alpha: 0),
          ]),
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab 0: Ahnen  (Phase 4.2b)
// ─────────────────────────────────────────────────────────────────────────────

const Map<String, String> _kRelations = {
  'self': 'Ich',
  'mother': 'Mutter',
  'father': 'Vater',
  'grandmother_mat': 'Großmutter (mütterl.)',
  'grandfather_mat': 'Großvater (mütterl.)',
  'grandmother_pat': 'Großmutter (väterl.)',
  'grandfather_pat': 'Großvater (väterl.)',
  'great_grandmother': 'Urgroßmutter',
  'great_grandfather': 'Urgroßvater',
  'aunt': 'Tante',
  'uncle': 'Onkel',
  'sibling': 'Geschwisterteil',
  'other': 'Andere/r',
};

class _AncestorsTab extends StatefulWidget {
  const _AncestorsTab();
  @override
  State<_AncestorsTab> createState() => _AncestorsTabState();
}

class _AncestorsTabState extends State<_AncestorsTab> {
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await migrateFamilyTree();
      final rows = await SpiritStore.of('ancestors').rows();
      if (!mounted) return;
      setState(() {
        _rows = List<Map<String, dynamic>>.from(rows);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = wbErrorText(e);
      });
    }
  }

  Future<void> _delete(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: _kCardBg,
        title: const Text('Ahn_in löschen?',
            style: TextStyle(color: Colors.white)),
        content: const Text('Dieser Eintrag wird unwiderruflich gelöscht.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen',
                  style: TextStyle(color: Colors.white54))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Löschen', style: TextStyle(color: _kAmber))),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await SpiritStore.of('ancestors').delete(id);
      if (!mounted) return;
      setState(() => _rows.removeWhere((r) => r['id'] == id));
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Ahn_in gelöscht')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Etwas ist schiefgelaufen. Bitte erneut versuchen.')));
    }
  }

  Future<void> _openEditor({Map<String, dynamic>? existing}) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AncestorEditorSheet(existing: existing),
    );
    if (saved == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _kAmber,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('Ahn_in'),
        onPressed: () => _openEditor(),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const WBLoading(world: WBWorld.energie);
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!,
                  style: const TextStyle(color: Colors.white54),
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton(
                  onPressed: _load,
                  child: const Text('Erneut versuchen',
                      style: TextStyle(color: _kAmber))),
            ],
          ),
        ),
      );
    }
    if (_rows.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.family_restroom, color: _kAmber, size: 48),
              SizedBox(height: 12),
              WBEmptyText(
                  'Noch keine Ahnen eingetragen.\nTippe unten + Ahn_in, um zu beginnen.',
                  style: TextStyle(color: Colors.white54),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      color: _kAmber,
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
        itemCount: _rows.length,
        itemBuilder: (_, i) {
          final r = _rows[i];
          final relation = _kRelations[r['relation']] ?? r['relation'];
          final by = r['birth_year'] as int?;
          final dy = r['death_year'] as int?;
          final traits =
              List<String>.from((r['known_traits'] as List?) ?? const []);
          return Card(
            color: _kCardBg,
            margin: const EdgeInsets.only(bottom: 10),
            shape: WBSlabShape(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: _kAmber.withValues(alpha: 0.3))),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _openEditor(existing: r),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const CircleAvatar(
                        radius: 18,
                        backgroundColor: _kAmber,
                        child:
                            Icon(Icons.person, color: Colors.black, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PlainText(r['name'] as String? ?? '',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(
                                '$relation${by != null || dy != null ? '  •  ${by ?? '?'}–${dy ?? '?'}' : ''}',
                                style: const TextStyle(
                                    color: Colors.white54, fontSize: 14)),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Löschen',
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.white60, size: 20),
                        onPressed: () => _delete(r['id'] as String),
                      ),
                    ]),
                    if (traits.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: traits
                            .map((t) => Chip(
                                  label: PlainText(t,
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 14)),
                                  backgroundColor: _kBorder,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                ))
                            .toList(),
                      ),
                    ],
                    if ((r['story'] as String?)?.isNotEmpty ?? false) ...[
                      const SizedBox(height: 8),
                      PlainText(r['story'] as String,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14)),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TreeTab extends StatefulWidget {
  const _TreeTab();
  @override
  State<_TreeTab> createState() => _TreeTabState();
}

class _TreeTabState extends State<_TreeTab> {
  List<Map<String, dynamic>>? _rows;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await migrateFamilyTree();
      final rows = await SpiritStore.of('ancestors').rows();
      if (!mounted) return;
      setState(() {
        _rows = rows;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = wbErrorText(e));
    }
  }

  Future<void> _edit(String relation, [Map<String, dynamic>? person]) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _AncestorEditorSheet(existing: person, relation: relation),
    );
    if (saved == true) await _load();
  }

  Future<void> _copy() async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(
      text: [
        for (final r in _rows!)
          [
            '${_kRelations[r['relation']] ?? r['relation']}: ${r['name']}',
            (r['known_traits'] as List? ?? const []).join(', '),
            r['story'] ?? '',
          ].where((t) => '$t'.isNotEmpty).join('\n'),
      ].join('\n\n'),
    ));
    messenger.showSnackBar(const SnackBar(
        content: Text('Dein Stammbaum ist kopiert. Du kannst ihn jetzt in '
            'eine Notiz einfügen.')));
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    if (_error != null) {
      return Center(
        child: TextButton(
          onPressed: _load,
          child: Text('$_error\nErneut versuchen', textAlign: TextAlign.center),
        ),
      );
    }
    if (rows == null) return const WBLoading(world: WBWorld.energie);
    final themes = repeatedThemes(rows);
    final words = themes.values.take(3).join(', ');
    const placed = {
      'self', 'mother', 'father', 'great_grandmother', 'great_grandfather', //
      'grandmother_mat', 'grandfather_mat', 'grandmother_pat',
      'grandfather_pat',
    };
    const head = TextStyle(color: _kAmber, fontSize: 14);
    Widget slot(String relation) => _slot(relation, rows, themes);
    Widget pair(List<Widget> left, List<Widget> right) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Column(children: left)),
            const SizedBox(width: 8),
            Expanded(child: Column(children: right)),
          ],
        );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        const Text('Urgroßeltern', style: head),
        const SizedBox(height: 8),
        pair([slot('great_grandmother')], [slot('great_grandfather')]),
        const SizedBox(height: 8),
        pair([
          const Text('Seite der Mutter', style: head),
          const SizedBox(height: 8),
          slot('grandmother_mat'),
          slot('grandfather_mat'),
          slot('mother'),
        ], [
          const Text('Seite des Vaters', style: head),
          const SizedBox(height: 8),
          slot('grandmother_pat'),
          slot('grandfather_pat'),
          slot('father'),
        ]),
        slot('self'),
        const SizedBox(height: 8),
        SpiritForYou(
          meaning: rows.isEmpty
              ? 'Dein Stammbaum ist noch leer. Ein einziger Name reicht für '
                  'den Anfang.'
              : themes.isEmpty
                  ? 'Noch wiederholt sich kein Thema. Schreib bei zwei '
                      'Generationen Eigenschaften dazu, dann siehst du, was '
                      'weitergegeben wurde.'
                  : 'Das kommt in mehreren Generationen vor: $words. Du darfst '
                      'davon behalten, was dir guttut.',
          today: themes.isEmpty
              ? 'Frag jemanden aus der Familie nach einer Geschichte über '
                  'deine Großeltern und trag sie hier ein.'
              : 'Zünde eine Kerze an und sag: Danke für das Gute. Das andere '
                  'darf bei euch bleiben.',
          question: themes.isEmpty
              ? 'Welche Geschichte aus deiner Familie kennst du noch?'
              : 'Was davon möchtest du weitergeben und was nicht?',
          source: 'Ahnenarbeit',
        ),
        const SizedBox(height: 16),
        if (rows.any((r) => !placed.contains(r['relation']))) ...[
          const Text('Weitere', style: head),
          const SizedBox(height: 8),
          for (final r in rows)
            if (!placed.contains(r['relation'])) _person(r, themes),
        ],
        const Text(
          'Was du früher im Stammbaum eingetragen hast, bleibt nur auf diesem '
          'Gerät. Neue Einträge werden mit deinem Konto gesichert, wenn du '
          'angemeldet bist.',
          style: TextStyle(color: Colors.white60, fontSize: 14, height: 1.5),
        ),
        if (rows.isNotEmpty)
          TextButton.icon(
            style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: _copy,
            icon: const Icon(Icons.copy),
            label: const Text('Als Text kopieren'),
          ),
      ],
    );
  }

  Widget _slot(String relation, List<Map<String, dynamic>> rows,
      Map<String, String> themes) {
    final people = [
      for (final r in rows)
        if (r['relation'] == relation) r,
    ];
    if (people.isNotEmpty) {
      return Column(children: [for (final r in people) _person(r, themes)]);
    }
    return _card(
      onTap: () => _edit(relation),
      children: [
        Text(_kRelations[relation]!,
            style: const TextStyle(color: Colors.white60, fontSize: 14)),
        const SizedBox(height: 4),
        const Icon(Icons.add, color: _kAmber, size: 20),
      ],
    );
  }

  Widget _person(Map<String, dynamic> r, Map<String, String> themes) {
    final shared = [
      for (final w in ancestorWords(r).entries)
        if (themes.containsKey(w.key)) w.value,
    ];
    return _card(
      onTap: () => _edit(r['relation'] as String? ?? 'other', r),
      children: [
        Text(_kRelations[r['relation']] ?? '',
            style: const TextStyle(color: Colors.white60, fontSize: 14)),
        const SizedBox(height: 4),
        PlainText(r['name'] as String? ?? '',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600)),
        if (shared.isNotEmpty) ...[
          const SizedBox(height: 4),
          PlainText('Wiederholt sich: ${shared.join(', ')}',
              style: const TextStyle(color: _kAmber, fontSize: 14)),
        ],
      ],
    );
  }

  Widget _card({required VoidCallback onTap, required List<Widget> children}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: WBPanel(
          world: WBWorld.energie,
          padding: const EdgeInsets.all(12),
          onTap: onTap,
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      );
}

class _AncestorEditorSheet extends StatefulWidget {
  final Map<String, dynamic>? existing;

  /// Preselected for a new person.
  final String relation;
  const _AncestorEditorSheet({this.existing, this.relation = 'mother'});
  @override
  State<_AncestorEditorSheet> createState() => _AncestorEditorSheetState();
}

class _AncestorEditorSheetState extends State<_AncestorEditorSheet> {
  final _nameCtrl = TextEditingController();
  final _birthCtrl = TextEditingController();
  final _deathCtrl = TextEditingController();
  final _traitsCtrl = TextEditingController();
  final _storyCtrl = TextEditingController();
  final _giftsCtrl = TextEditingController();
  final _healingCtrl = TextEditingController();
  final _intentionCtrl = TextEditingController();
  late String _relation = widget.relation;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text = e['name'] as String? ?? '';
      _relation = e['relation'] as String? ?? 'mother';
      _birthCtrl.text = (e['birth_year'] as int?)?.toString() ?? '';
      _deathCtrl.text = (e['death_year'] as int?)?.toString() ?? '';
      _traitsCtrl.text =
          List<String>.from((e['known_traits'] as List?) ?? const [])
              .join(', ');
      _storyCtrl.text = e['story'] as String? ?? '';
      _giftsCtrl.text = e['gifts'] as String? ?? '';
      _healingCtrl.text = e['healing_needed'] as String? ?? '';
      _intentionCtrl.text = e['intention'] as String? ?? '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _birthCtrl.dispose();
    _deathCtrl.dispose();
    _traitsCtrl.dispose();
    _storyCtrl.dispose();
    _giftsCtrl.dispose();
    _healingCtrl.dispose();
    _intentionCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Name darf nicht leer sein')));
      return;
    }
    setState(() => _saving = true);
    try {
      final traits = _traitsCtrl.text
          .split(RegExp(r'[,\n]'))
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();
      final payload = {
        'name': name,
        'relation': _relation,
        'birth_year': int.tryParse(_birthCtrl.text.trim()),
        'death_year': int.tryParse(_deathCtrl.text.trim()),
        'known_traits': traits,
        'story': _storyCtrl.text.trim().isEmpty ? null : _storyCtrl.text.trim(),
        'gifts': _giftsCtrl.text.trim().isEmpty ? null : _giftsCtrl.text.trim(),
        'healing_needed':
            _healingCtrl.text.trim().isEmpty ? null : _healingCtrl.text.trim(),
        'intention': _intentionCtrl.text.trim().isEmpty
            ? null
            : _intentionCtrl.text.trim(),
        'updated_at': DateTime.now().toIso8601String(),
      };
      if (widget.existing == null) {
        await SpiritStore.of('ancestors').insert({
          ...payload,
        });
      } else {
        await SpiritStore.of('ancestors')
            .update(widget.existing!['id'] as String, payload);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Etwas ist schiefgelaufen. Bitte erneut versuchen.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, scrollCtrl) => Container(
          decoration: const WBBoxDecoration(
            world: WBWorld.energie,
            color: _kDarkBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 40,
                height: 4,
                decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  children: [
                    const Icon(Icons.family_restroom, color: _kAmber),
                    const SizedBox(width: 8),
                    Text(
                        widget.existing == null
                            ? 'Neue Ahn_in'
                            : 'Ahn_in bearbeiten',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Schließen',
                      icon: const Icon(Icons.close, color: Colors.white54),
                      onPressed: () => Navigator.pop(context, false),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  children: [
                    _field(_nameCtrl, 'Name*', Icons.person_outline),
                    const SizedBox(height: 12),
                    _relationPicker(),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                          child: _field(
                              _birthCtrl, 'Geburtsjahr', Icons.cake_outlined,
                              keyboard: TextInputType.number)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: _field(_deathCtrl, 'Sterbejahr',
                              Icons.nights_stay_outlined,
                              keyboard: TextInputType.number)),
                    ]),
                    const SizedBox(height: 12),
                    _field(
                        _traitsCtrl,
                        'Bekannte Eigenschaften (kommagetrennt)',
                        Icons.label_outline),
                    const SizedBox(height: 12),
                    _field(_storyCtrl, 'Geschichte / Erinnerung',
                        Icons.auto_stories_outlined,
                        maxLines: 3),
                    const SizedBox(height: 12),
                    _field(_giftsCtrl, 'Gaben, die er/sie brachte',
                        Icons.card_giftcard_outlined,
                        maxLines: 2),
                    const SizedBox(height: 12),
                    _field(_healingCtrl, 'Wunden / Themen zur Heilung',
                        Icons.healing_outlined,
                        maxLines: 2),
                    const SizedBox(height: 12),
                    _field(
                        _intentionCtrl,
                        'Was möchtest du ihm oder ihr sagen?',
                        Icons.flag_outlined,
                        maxLines: 2),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: _saving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.black))
                            : const Icon(Icons.save_outlined),
                        label: Text(widget.existing == null
                            ? 'Speichern'
                            : 'Aktualisieren'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _kAmber,
                          foregroundColor: Colors.black,
                          shape: WBSlabShape(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon,
      {int maxLines = 1, TextInputType? keyboard}) {
    return TextField(
      controller: c,
      maxLines: maxLines,
      keyboardType: keyboard,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: _kAmber),
        filled: true,
        fillColor: const Color(0x66000000),
        border: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kBorder)),
        enabledBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kBorder)),
        focusedBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kAmber)),
      ),
    );
  }

  Widget _relationPicker() {
    return DropdownButtonFormField<String>(
      value: _relation,
      dropdownColor: _kCardBg,
      iconEnabledColor: _kAmber,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: 'Beziehung',
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: const Icon(Icons.account_tree_outlined, color: _kAmber),
        filled: true,
        fillColor: const Color(0x66000000),
        border: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kBorder)),
        enabledBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kBorder)),
        focusedBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kAmber)),
      ),
      items: _kRelations.entries
          .map((e) => DropdownMenuItem(
                value: e.key,
                child:
                    Text(e.value, style: const TextStyle(color: Colors.white)),
              ))
          .toList(),
      onChanged: (v) {
        if (v != null) setState(() => _relation = v);
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab 1: Muster  (Phase 4.2c)
// ─────────────────────────────────────────────────────────────────────────────

const Map<String, String> _kPatternTypes = {
  'belief': 'Glaubenssatz',
  'trauma': 'Trauma',
  'strength': 'Stärke',
  'gift': 'Gabe',
  'silence': 'Schweigen',
  'taboo': 'Tabu',
  'other': 'Andere',
};

const Map<String, String> _kPatternStatus = {
  'recognized': 'Erkannt',
  'in_healing': 'In Heilung',
  'integrated': 'Integriert',
};

const Map<String, Color> _kPatternStatusColor = {
  'recognized': Color(0xFFD4A24C),
  'in_healing': Color(0xFF4AAFFF),
  'integrated': Color(0xFF81C784),
};

class _PatternsTab extends StatefulWidget {
  const _PatternsTab();
  @override
  State<_PatternsTab> createState() => _PatternsTabState();
}

class _PatternsTabState extends State<_PatternsTab> {
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await SpiritStore.of('ancestor_patterns').rows();
      if (!mounted) return;
      setState(() {
        _rows = List<Map<String, dynamic>>.from(rows);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = wbErrorText(e);
      });
    }
  }

  Future<void> _delete(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: _kCardBg,
        title: const Text('Muster löschen?',
            style: TextStyle(color: Colors.white)),
        content: const Text('Dieser Eintrag wird unwiderruflich gelöscht.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen',
                  style: TextStyle(color: Colors.white54))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Löschen', style: TextStyle(color: _kAmber))),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await SpiritStore.of('ancestor_patterns').delete(id);
      if (!mounted) return;
      setState(() => _rows.removeWhere((r) => r['id'] == id));
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Muster gelöscht')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Etwas ist schiefgelaufen. Bitte erneut versuchen.')));
    }
  }

  Future<void> _openEditor({Map<String, dynamic>? existing}) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PatternEditorSheet(existing: existing),
    );
    if (saved == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _kAmber,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('Muster'),
        onPressed: () => _openEditor(),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const WBLoading(world: WBWorld.energie);
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!,
                  style: const TextStyle(color: Colors.white54),
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton(
                  onPressed: _load,
                  child: const Text('Erneut versuchen',
                      style: TextStyle(color: _kAmber))),
            ],
          ),
        ),
      );
    }
    if (_rows.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.hub_outlined, color: _kAmber, size: 48),
              SizedBox(height: 12),
              WBEmptyText(
                  'Noch keine Muster erkannt.\nTippe unten + Muster, um zu beginnen.',
                  style: TextStyle(color: Colors.white54),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      color: _kAmber,
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
        itemCount: _rows.length,
        itemBuilder: (_, i) {
          final r = _rows[i];
          final pType = r['pattern_type'] as String? ?? 'other';
          final status = r['status'] as String? ?? 'recognized';
          final statusColor = _kPatternStatusColor[status] ?? Colors.white54;
          return Card(
            color: _kCardBg,
            margin: const EdgeInsets.only(bottom: 10),
            shape: WBSlabShape(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: _kAmber.withValues(alpha: 0.3))),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _openEditor(existing: r),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r['title'] as String? ?? '—',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Row(children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: WBBoxDecoration(
                                    world: WBWorld.energie,
                                    color: _kBorder,
                                    borderRadius: BorderRadius.circular(10)),
                                child: Text(_kPatternTypes[pType] ?? pType,
                                    style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: WBBoxDecoration(
                                    world: WBWorld.energie,
                                    color: statusColor.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: statusColor.withValues(
                                            alpha: 0.5))),
                                child: Text(_kPatternStatus[status] ?? status,
                                    style: TextStyle(
                                        color: statusColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600)),
                              ),
                            ]),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Löschen',
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.white60, size: 20),
                        onPressed: () => _delete(r['id'] as String),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    Text(r['description'] as String? ?? '',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14)),
                    if ((r['generations_affected'] as String?)?.isNotEmpty ??
                        false) ...[
                      const SizedBox(height: 6),
                      Row(children: [
                        const Icon(Icons.people_outline,
                            size: 13, color: Colors.white38),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(r['generations_affected'] as String,
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 14)),
                        ),
                      ]),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PatternEditorSheet extends StatefulWidget {
  final Map<String, dynamic>? existing;
  const _PatternEditorSheet({this.existing});
  @override
  State<_PatternEditorSheet> createState() => _PatternEditorSheetState();
}

class _PatternEditorSheetState extends State<_PatternEditorSheet> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _genCtrl = TextEditingController();
  final _healCtrl = TextEditingController();
  String _type = 'other';
  String _status = 'recognized';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _titleCtrl.text = e['title'] as String? ?? '';
      _descCtrl.text = e['description'] as String? ?? '';
      _genCtrl.text = e['generations_affected'] as String? ?? '';
      _healCtrl.text = e['healing_intention'] as String? ?? '';
      _type = e['pattern_type'] as String? ?? 'other';
      _status = e['status'] as String? ?? 'recognized';
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _genCtrl.dispose();
    _healCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    if (title.isEmpty || desc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Titel und Beschreibung sind Pflicht')));
      return;
    }
    setState(() => _saving = true);
    try {
      final payload = {
        'title': title,
        'description': desc,
        'pattern_type': _type,
        'status': _status,
        'generations_affected':
            _genCtrl.text.trim().isEmpty ? null : _genCtrl.text.trim(),
        'healing_intention':
            _healCtrl.text.trim().isEmpty ? null : _healCtrl.text.trim(),
        'updated_at': DateTime.now().toIso8601String(),
      };
      if (widget.existing == null) {
        await SpiritStore.of('ancestor_patterns').insert({
          ...payload,
        });
      } else {
        await SpiritStore.of('ancestor_patterns')
            .update(widget.existing!['id'] as String, payload);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Etwas ist schiefgelaufen. Bitte erneut versuchen.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, scrollCtrl) => Container(
          decoration: const WBBoxDecoration(
            world: WBWorld.energie,
            color: _kDarkBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 40,
                height: 4,
                decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  children: [
                    const Icon(Icons.hub_outlined, color: _kAmber),
                    const SizedBox(width: 8),
                    Text(
                        widget.existing == null
                            ? 'Neues Muster'
                            : 'Muster bearbeiten',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Schließen',
                      icon: const Icon(Icons.close, color: Colors.white54),
                      onPressed: () => Navigator.pop(context, false),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  children: [
                    _field(_titleCtrl, 'Titel*', Icons.title),
                    const SizedBox(height: 12),
                    _typeDropdown(),
                    const SizedBox(height: 12),
                    _field(
                        _descCtrl, 'Beschreibung*', Icons.description_outlined,
                        maxLines: 4),
                    const SizedBox(height: 12),
                    _field(_genCtrl, 'Betroffene Generationen',
                        Icons.people_outline,
                        maxLines: 2),
                    const SizedBox(height: 12),
                    _field(_healCtrl, 'Heil-Intention', Icons.healing_outlined,
                        maxLines: 3),
                    const SizedBox(height: 12),
                    _statusDropdown(),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: _saving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.black))
                            : const Icon(Icons.save_outlined),
                        label: Text(widget.existing == null
                            ? 'Speichern'
                            : 'Aktualisieren'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _kAmber,
                          foregroundColor: Colors.black,
                          shape: WBSlabShape(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon,
      {int maxLines = 1}) {
    return TextField(
      controller: c,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: _kAmber),
        filled: true,
        fillColor: const Color(0x66000000),
        border: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kBorder)),
        enabledBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kBorder)),
        focusedBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kAmber)),
      ),
    );
  }

  Widget _typeDropdown() {
    return DropdownButtonFormField<String>(
      value: _type,
      dropdownColor: _kCardBg,
      iconEnabledColor: _kAmber,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: 'Typ',
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: const Icon(Icons.category_outlined, color: _kAmber),
        filled: true,
        fillColor: const Color(0x66000000),
        border: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kBorder)),
        enabledBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kBorder)),
        focusedBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kAmber)),
      ),
      items: _kPatternTypes.entries
          .map((e) => DropdownMenuItem(
                value: e.key,
                child:
                    Text(e.value, style: const TextStyle(color: Colors.white)),
              ))
          .toList(),
      onChanged: (v) {
        if (v != null) setState(() => _type = v);
      },
    );
  }

  Widget _statusDropdown() {
    return DropdownButtonFormField<String>(
      value: _status,
      dropdownColor: _kCardBg,
      iconEnabledColor: _kAmber,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: 'Status',
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: const Icon(Icons.flag_outlined, color: _kAmber),
        filled: true,
        fillColor: const Color(0x66000000),
        border: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kBorder)),
        enabledBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kBorder)),
        focusedBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kAmber)),
      ),
      items: _kPatternStatus.entries
          .map((e) => DropdownMenuItem(
                value: e.key,
                child:
                    Text(e.value, style: const TextStyle(color: Colors.white)),
              ))
          .toList(),
      onChanged: (v) {
        if (v != null) setState(() => _status = v);
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab 2: Rituale  (Phase 4.2d)
// ─────────────────────────────────────────────────────────────────────────────

const Map<String, String> _kTraditionLabels = {
  'allgemein': 'Allgemein',
  'schamanisch': 'Schamanisch',
  'keltisch': 'Keltisch',
  'familienaufstellung': 'Aufstellung',
  'germanisch': 'Germanisch',
  'afrikanisch': 'Afrikanisch',
  'ostasiatisch': 'Ostasiatisch',
  'buddhistisch': 'Buddhistisch',
};

class _RitualsTab extends StatefulWidget {
  const _RitualsTab();
  @override
  State<_RitualsTab> createState() => _RitualsTabState();
}

class _RitualsTabState extends State<_RitualsTab> {
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await loadSpiritTable(
      'ancestral_rituals',
      () async => await _db
          .from('ancestral_rituals')
          .select()
          .order('sort_order', ascending: true),
    );
    if (!mounted) return;
    setState(() {
      _rows = rows;
      _loading = false;
    });
  }

  List<Map<String, dynamic>> get _filtered {
    if (_filter == 'all') return _rows;
    return _rows.where((r) => r['tradition'] == _filter).toList();
  }

  Set<String> get _traditions =>
      _rows.map((r) => r['tradition'] as String).toSet();

  void _openDetail(Map<String, dynamic> r) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _RitualDetailSheet(ritual: r),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const WBLoading(world: WBWorld.energie);
    }
    return RefreshIndicator(
      color: _kAmber,
      onRefresh: _load,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _chip('all', 'Alle'),
                  ..._traditions
                      .map((t) => _chip(t, _kTraditionLabels[t] ?? t)),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
            sliver: SliverList.builder(
              itemCount: _filtered.length,
              itemBuilder: (_, i) {
                final r = _filtered[i];
                return _RitualCard(
                  ritual: r,
                  onTap: () => _openDetail(r),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String key, String label) {
    final selected = _filter == key;
    return Padding(
      padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
      child: FilterChip(
        label: Text(label,
            style: TextStyle(
                color: selected ? Colors.black : Colors.white70,
                fontSize: 14,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
        selected: selected,
        backgroundColor: _kCardBg,
        selectedColor: _kAmber,
        checkmarkColor: Colors.black,
        side: BorderSide(color: selected ? _kAmber : _kBorder, width: 1),
        shape: WBSlabShape(borderRadius: BorderRadius.circular(20)),
        onSelected: (_) => setState(() => _filter = key),
      ),
    );
  }
}

class _RitualCard extends StatelessWidget {
  final Map<String, dynamic> ritual;
  final VoidCallback onTap;
  const _RitualCard({required this.ritual, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final emoji = ritual['emoji'] as String? ?? '🕯️';
    final tradition = ritual['tradition'] as String? ?? '';
    final duration = ritual['duration_minutes'] as int? ?? 0;
    final steps = (ritual['steps'] as List?)?.length ?? 0;
    return Card(
      color: _kCardBg,
      margin: const EdgeInsets.only(bottom: 10),
      shape: WBSlabShape(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: _kAmber.withValues(alpha: 0.3))),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                WBEmojiIcon(emoji, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ritual['title'] as String? ?? '—',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Row(children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: WBBoxDecoration(
                              world: WBWorld.energie,
                              color: _kAmber.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10)),
                          child: Text(_kTraditionLabels[tradition] ?? tradition,
                              style: const TextStyle(
                                  color: _kAmber,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.schedule,
                            color: Colors.white38, size: 12),
                        const SizedBox(width: 3),
                        Text('$duration Min',
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 14)),
                        const SizedBox(width: 10),
                        const Icon(Icons.format_list_numbered,
                            color: Colors.white38, size: 12),
                        const SizedBox(width: 3),
                        Text('$steps Schritte',
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 14)),
                      ]),
                    ],
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              Text(ritual['description'] as String? ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 14, height: 1.4)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RitualDetailSheet extends StatelessWidget {
  final Map<String, dynamic> ritual;
  const _RitualDetailSheet({required this.ritual});

  @override
  Widget build(BuildContext context) {
    final emoji = ritual['emoji'] as String? ?? '🕯️';
    final tradition = ritual['tradition'] as String? ?? '';
    final duration = ritual['duration_minutes'] as int? ?? 0;
    final steps = List<String>.from((ritual['steps'] as List?) ?? const []);
    final materials =
        List<String>.from((ritual['materials'] as List?) ?? const []);
    final bestTime = ritual['best_time'] as String?;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollCtrl) => Container(
        decoration: const WBBoxDecoration(
          world: WBWorld.energie,
          color: _kDarkBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  WBEmojiIcon(emoji, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ritual['title'] as String? ?? '—',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 3),
                        Text(
                            '${_kTraditionLabels[tradition] ?? tradition}  •  $duration Minuten',
                            style: const TextStyle(
                                color: _kAmber,
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Schließen',
                    icon: const Icon(Icons.close, color: Colors.white54),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text(ritual['description'] as String? ?? '',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 14, height: 1.5)),
                  if (bestTime != null && bestTime.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: WBBoxDecoration(
                          world: WBWorld.energie,
                          color: _kAmber.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: _kAmber.withValues(alpha: 0.3))),
                      child: Row(children: [
                        const Icon(Icons.calendar_month,
                            color: _kAmber, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text('Bester Zeitpunkt: $bestTime',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 14)),
                        ),
                      ]),
                    ),
                  ],
                  if (materials.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text('Materialien',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: materials
                          .map((m) => Chip(
                                label: Text(m,
                                    style: const TextStyle(
                                        color: Colors.white70, fontSize: 14)),
                                backgroundColor: _kCardBg,
                                side: const BorderSide(color: _kBorder),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ))
                          .toList(),
                    ),
                  ],
                  if (steps.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text('Ablauf',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    for (int i = 0; i < steps.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              decoration:
                                  const WBCoinDecoration(Color(0xFF8552CB)),
                              alignment: Alignment.center,
                              child: Text('${i + 1}',
                                  style: const TextStyle(
                                      color: WBCoinDecoration.ink,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Text(steps[i],
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        height: 1.5)),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
