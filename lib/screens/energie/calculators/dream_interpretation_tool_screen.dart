import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/services/spirit_store.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../data/buecher/buch_katalog.dart';
import '../../../data/freud_stellen.dart';
import '../../../data/spirit_tables.dart';
import '../../../services/dream_patterns.dart';
import '../../../services/dream_symbol_matcher.dart';
import '../../../services/spirit_diary.dart';
import '../../../widgets/spirit_for_you.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/wb_empty_text.dart';
import '../../wissen/buecher/leser.dart';
import '../ausbau/klartraum_screen.dart';
import 'dream_pattern_analysis_screen.dart';
import '../../../widgets/restriction_gate.dart';
// ─────────────────────────────────────────────────────────────────────────────
// DreamInterpretationToolScreen – 5 Tabs
//   Tab 0: Neuer Traum      (_NewDreamTab)
//   Tab 1: Symbol-Lexikon   (_LexiconTab)
//   Tab 2: Mein Traumbuch   (_JournalTab)
//   Tab 3: Muster           (_PatternsTab + Traum-Muster mit KI-Deutung)
//   Tab 4: Klartraum        (Klartraum-Schule)
// ─────────────────────────────────────────────────────────────────────────────

class DreamInterpretationToolScreen extends StatefulWidget {
  const DreamInterpretationToolScreen({super.key, this.start = 0});

  /// Tab to open first: 0 Neu, 1 Lexikon, 2 Tagebuch, 3 Muster, 4 Klartraum.
  final int start;

  static const tabMuster = 3;
  static const tabKlartraum = 4;

  @override
  State<DreamInterpretationToolScreen> createState() =>
      _DreamInterpretationToolScreenState();
}

class _DreamInterpretationToolScreenState
    extends State<DreamInterpretationToolScreen> with TickerProviderStateMixin {
  late final TabController _tabs;
  late AnimationController _bgCtrl;

  static const _purple = Color(0xFF7C4DFF);
  static const _teal = Color(0xFF1EDCF4);

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
        length: 5, vsync: this, initialIndex: widget.start.clamp(0, 4));
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _tabs.dispose();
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
      backgroundColor: const Color(0xFF070608),
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: Colors.white.withValues(alpha: 0.05),
        title: const Text('Traumdeutung',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: _purple,
          labelColor: _purple,
          unselectedLabelColor: Colors.white54,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(icon: Icon(Icons.add_circle_outline), text: 'Neu'),
            Tab(icon: Icon(Icons.auto_stories), text: 'Lexikon'),
            Tab(icon: Icon(Icons.book), text: 'Tagebuch'),
            Tab(icon: Icon(Icons.bar_chart), text: 'Muster'),
            Tab(icon: Icon(Icons.nightlight_round), text: 'Klartraum'),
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
                  color: _purple,
                  size: 280,
                  opacity: 0.10 + _bgCtrl.value * 0.05),
            ),
            Positioned(
              bottom: -80,
              left: -60 + _bgCtrl.value * 30,
              child: _CineOrb(color: _teal, size: 240, opacity: 0.08),
            ),
            Positioned(
              top: MediaQuery.of(context).size.height * 0.45,
              left: MediaQuery.of(context).size.width * 0.2,
              child: _CineOrb(
                  color: _purple,
                  size: 160,
                  opacity: 0.04 + _bgCtrl.value * 0.03),
            ),
            child!,
          ],
        ),
        child: TabBarView(
          controller: _tabs,
          children: const [
            _NewDreamTab(),
            _LexiconTab(),
            _JournalTab(),
            DreamPatternAnalysisScreen(
                eingebettet: true, oben: _PatternsTab(teil: true)),
            KlartraumScreen(eingebettet: true),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared constants
// ─────────────────────────────────────────────────────────────────────────────

const _kPurple = Color(0xFF7C4DFF);
const _kTeal = Color(0xFF1EDCF4);

final _db = Supabase.instance.client;

// ─────────────────────────────────────────────────────────────────────────────
// Tab 0: Neuer Traum
// ─────────────────────────────────────────────────────────────────────────────

class _NewDreamTab extends StatefulWidget {
  const _NewDreamTab();
  @override
  State<_NewDreamTab> createState() => _NewDreamTabState();
}

class _NewDreamTabState extends State<_NewDreamTab>
    with AutomaticKeepAliveClientMixin {
  // Keeps the typed dream while the user looks something up in the lexicon.
  @override
  bool get wantKeepAlive => true;

  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _mood = 'neutral';
  bool _lucid = false;
  bool _recurring = false;
  bool _saving = false;
  List<String> _found = [];
  final _added = <String>[];
  final _removed = <String>{};
  final _answers = <String, TextEditingController>{};

  /// The card shown after saving.
  SpiritForYou? _result;

  List<String> get _tags => [
        for (final t in {..._found, ..._added})
          if (!_removed.contains(t)) t,
      ];

  static const _moods = [
    ('neutral', '😐', 'Neutral'),
    ('freude', '😄', 'Freude'),
    ('angst', '😨', 'Angst'),
    ('traurig', '😢', 'Traurig'),
    ('wut', '😠', 'Wut'),
    ('ekstatisch', '🤩', 'Ekstatisch'),
  ];

  @override
  void initState() {
    super.initState();
    DreamSymbolMatcher.instance.preload().then((_) {
      if (mounted) _detectSymbols();
    });
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    for (final c in _answers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_descCtrl.text.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bitte Traum beschreiben')),
      );
      return;
    }
    setState(() => _saving = true);
    final lexicon = DreamSymbolMatcher.instance;
    final tags = _tags;
    final answers = [
      for (final t in tags)
        if (_answers[t]?.text.trim() case final String a when a.isNotEmpty)
          '${dreamQuestion(t, lexicon.nameOf(t))}\n$a',
    ];
    try {
      final dream = await SpiritStore.of('dream_journal_v2').insert({
        'title': _titleCtrl.text.trim().isEmpty ? null : _titleCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'symbol_tags': tags,
        'mood': _mood,
        'lucid': _lucid,
        'recurring': _recurring,
      });
      if (answers.isNotEmpty) {
        await SpiritDiary.saveNote(
          ref: dream['id'] as String,
          tool: 'Traumdeutung',
          note: answers.join('\n\n'),
        );
      }
      if (!mounted) return;
      final result = _resultCard(tags);
      _titleCtrl.clear();
      _descCtrl.clear();
      for (final c in _answers.values) {
        c.clear();
      }
      setState(() {
        _result = result;
        _mood = 'neutral';
        _lucid = false;
        _recurring = false;
        _found = [];
        _added.clear();
        _removed.clear();
        _saving = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Etwas ist schiefgelaufen. Bitte erneut versuchen.')),
      );
    }
  }

  SpiritForYou _resultCard(List<String> tags) {
    final lexicon = DreamSymbolMatcher.instance;
    final names = [for (final t in tags.take(3)) '„${lexicon.nameOf(t)}“'];
    final meanings =
        tags.isEmpty ? null : lexicon.symbol(tags.first)?['meanings'] as Map?;
    final first = meanings?['spiritual'] ?? meanings?['jungian'];
    return SpiritForYou(
      meaning: [
        if (names.isEmpty)
          'Dein Traum hat keine bekannten Symbole. Wichtiger ist, was du dabei '
              'gefühlt hast.'
        else
          'Das kam in deinem Traum vor: ${names.join(', ')}.',
        if (first != null) '${names.first} wird oft so gedeutet: $first',
        if (_recurring)
          'Weil der Traum wiederkommt, lohnt es sich, ihn öfter aufzuschreiben.',
      ].join(' '),
      today: dreamStep(_mood),
      question: tags.isEmpty
          ? 'Welches Bild aus dem Traum ist dir am stärksten geblieben?'
          : null,
      source: 'Traumdeutung',
      tool: 'Meditation',
      toolLabel: 'In Ruhe nachspüren',
    );
  }

  void _detectSymbols() {
    final tags = DreamSymbolMatcher.instance.match(_descCtrl.text);
    if (tags.join() != _found.join()) setState(() => _found = tags);
  }

  Future<void> _addSymbol() async {
    final taken = _tags;
    final free = [
      for (final s in DreamSymbolMatcher.instance.symbols)
        if (!taken.contains(s['symbol_key'])) s,
    ];
    final key = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0E0B0F),
      builder: (sheet) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(sheet).size.height * 0.7,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: free.length,
            itemBuilder: (_, i) => ListTile(
              leading:
                  WBEmojiIcon(free[i]['emoji'] as String? ?? '🔮', size: 28),
              title: Text(free[i]['symbol_name'] as String? ?? '',
                  style: const TextStyle(color: Colors.white, fontSize: 16)),
              onTap: () =>
                  Navigator.pop(sheet, free[i]['symbol_key'] as String),
            ),
          ),
        ),
      ),
    );
    if (key == null || !mounted) return;
    setState(() {
      _removed.remove(key);
      if (!_added.contains(key)) _added.add(key);
    });
  }

  List<Widget> _symbolSection() {
    final lexicon = DreamSymbolMatcher.instance;
    final tags = _tags;
    return [
      const Text('Symbole in deinem Traum',
          style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text(
          tags.isEmpty
              ? 'Noch keins erkannt. Du kannst selbst eins hinzufügen.'
              : 'Passt etwas nicht? Tippe auf das Kreuz.',
          style: const TextStyle(color: Colors.white54, fontSize: 14)),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          for (final t in tags)
            InputChip(
              label: Text(lexicon.nameOf(t)),
              labelStyle: const TextStyle(color: Colors.white, fontSize: 14),
              backgroundColor: _kPurple.withValues(alpha: 0.25),
              side: BorderSide(color: _kPurple.withValues(alpha: 0.6)),
              deleteIcon: const Icon(Icons.close, size: 18),
              deleteIconColor: Colors.white70,
              deleteButtonTooltipMessage: 'Entfernen',
              onDeleted: () => setState(() {
                _added.remove(t);
                _removed.add(t);
              }),
            ),
          ActionChip(
            avatar: const Icon(Icons.add, size: 18, color: Colors.white70),
            label: const Text('Symbol hinzufügen'),
            labelStyle: const TextStyle(color: Colors.white70, fontSize: 14),
            backgroundColor: Colors.white.withValues(alpha: 0.06),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
            onPressed: _addSymbol,
          ),
        ],
      ),
      const SizedBox(height: 8),
      for (final t in tags)
        if (lexicon.symbol(t) case final Map<String, dynamic> sym)
          Container(
            key: ValueKey(t),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.only(bottom: 12),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _kTeal.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  leading:
                      WBEmojiIcon(sym['emoji'] as String? ?? '🔮', size: 28),
                  title: Text(lexicon.nameOf(t),
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 16)),
                  trailing: const Icon(Icons.info_outline,
                      color: Colors.white54, size: 20),
                  onTap: () =>
                      _SymbolListTile(symbol: sym).showDetailFrom(context),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(dreamQuestion(t, lexicon.nameOf(t)),
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 15, height: 1.4)),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: TextField(
                    controller: _answers[t] ??= TextEditingController(),
                    style: const TextStyle(color: Colors.white),
                    minLines: 1,
                    maxLines: 4,
                    decoration: _inputDecoration(
                        'Deine Antwort (wenn du magst)', Icons.edit),
                  ),
                ),
              ],
            ),
          ),
      const SizedBox(height: 8),
    ];
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_result case final SpiritForYou result) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Dein Traum ist gespeichert.',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          result,
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFBB85FF)),
              onPressed: () => setState(() => _result = null),
              icon: const Icon(Icons.add),
              label: const Text('Noch einen Traum aufschreiben'),
            ),
          ),
        ],
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header – Glassmorphism card with Lila-Teal glow border
          Container(
            padding: const EdgeInsets.all(16),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: LinearGradient(
                colors: [
                  _kPurple.withValues(alpha: 0.15),
                  _kTeal.withValues(alpha: 0.07),
                  const Color(0xFF070608),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _kPurple.withValues(alpha: 0.4)),
              boxShadow: [
                BoxShadow(
                    color: _kPurple.withValues(alpha: 0.15),
                    blurRadius: 20,
                    spreadRadius: 2),
              ],
            ),
            child: const Row(
              children: [
                Text('💭', style: TextStyle(fontSize: 32)),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Traum aufzeichnen',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text(
                          'Beschreibe deinen Traum – Symbole werden automatisch erkannt.',
                          style:
                              TextStyle(color: Colors.white54, fontSize: 14)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Titel
          TextField(
            controller: _titleCtrl,
            style: const TextStyle(color: Colors.white),
            decoration: _inputDecoration('Titel (optional)', Icons.title),
          ),
          const SizedBox(height: 12),

          // Beschreibung – Dark TextField mit Lila-Border
          TextField(
            controller: _descCtrl,
            style: const TextStyle(color: Colors.white),
            maxLines: 5,
            onChanged: (_) => _detectSymbols(),
            decoration: _inputDecoration(
                'Beschreibe deinen Traum…', Icons.edit_note,
                helperText: 'Symbole werden automatisch erkannt'),
          ),
          const SizedBox(height: 16),

          // Stimmung
          const Text('Stimmung beim Aufwachen',
              style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _moods.map((m) {
              final selected = _mood == m.$1;
              return GestureDetector(
                onTap: () => setState(() => _mood = m.$1),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: selected
                        ? _kPurple.withValues(alpha: 0.3)
                        : Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: selected
                            ? _kPurple.withValues(alpha: 0.8)
                            : Colors.white.withValues(alpha: 0.2)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(m.$2, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 4),
                    Text(m.$3,
                        style: TextStyle(
                            color: selected ? Colors.white : Colors.white54,
                            fontSize: 14)),
                  ]),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          // Toggles – Glassmorphism container
          Container(
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Column(
              children: [
                Material(
                    type: MaterialType.transparency,
                    child: SwitchListTile(
                      title: const Text('Luzider Traum',
                          style: TextStyle(color: Colors.white)),
                      subtitle: const Text('Du wusstest, dass du träumst',
                          style:
                              TextStyle(color: Colors.white54, fontSize: 14)),
                      value: _lucid,
                      activeColor: _kPurple,
                      onChanged: (v) => setState(() => _lucid = v),
                    )),
                Divider(color: Colors.white.withValues(alpha: 0.1), height: 1),
                Material(
                    type: MaterialType.transparency,
                    child: SwitchListTile(
                      title: const Text('Wiederkehrender Traum',
                          style: TextStyle(color: Colors.white)),
                      subtitle: const Text(
                          'Dieser Traum kehrt regelmäßig wieder',
                          style:
                              TextStyle(color: Colors.white54, fontSize: 14)),
                      value: _recurring,
                      activeColor: _kPurple,
                      onChanged: (v) => setState(() => _recurring = v),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 16),

          ..._symbolSection(),

          // Speichern
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.save),
              label: Text(_saving ? 'Speichert…' : 'Traum speichern'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _kPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: WBSlabShape(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon,
      {String? helperText}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white60),
      helperText: helperText,
      helperStyle: const TextStyle(color: Colors.white60, fontSize: 14),
      prefixIcon: Icon(icon, color: Colors.white38),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.06),
      border: WBInsetBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
      enabledBorder: WBInsetBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
      focusedBorder: WBInsetBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _kPurple)),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab 1: Symbol-Lexikon
// ─────────────────────────────────────────────────────────────────────────────

class _LexiconTab extends StatefulWidget {
  const _LexiconTab();
  @override
  State<_LexiconTab> createState() => _LexiconTabState();
}

class _LexiconTabState extends State<_LexiconTab> {
  List<Map<String, dynamic>> _symbols = [];
  List<Map<String, dynamic>> _filtered = [];
  bool _loading = true;
  String _search = '';
  String _selectedCategory = 'alle';

  static const _categories = [
    ('alle', 'Alle'),
    ('element', 'Elemente'),
    ('tier', 'Tiere'),
    ('mensch', 'Menschen'),
    ('aktion', 'Aktionen'),
    ('ort', 'Orte'),
    ('objekt', 'Objekte'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await loadSpiritTable(
      'dream_symbols',
      () async => await _db
          .from('dream_symbols')
          .select('symbol_key, symbol_name, category, emoji, meanings')
          .order('sort_order'),
    );
    if (!mounted) return;
    setState(() {
      _symbols = data;
      _applyFilter();
      _loading = false;
    });
  }

  void _applyFilter() {
    _filtered = _symbols.where((s) {
      final catOk =
          _selectedCategory == 'alle' || s['category'] == _selectedCategory;
      final q = _search.toLowerCase();
      final nameOk =
          q.isEmpty || (s['symbol_name'] as String).toLowerCase().contains(q);
      return catOk && nameOk;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: TextField(
            style: const TextStyle(color: Colors.white),
            onChanged: (v) => setState(() {
              _search = v;
              _applyFilter();
            }),
            decoration: InputDecoration(
              hintText: 'Symbol suchen…',
              hintStyle: const TextStyle(color: Colors.white60),
              prefixIcon: const Icon(Icons.search, color: Colors.white38),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.07),
              border: WBInsetBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _categories.length,
            itemBuilder: (_, i) {
              final cat = _categories[i];
              final sel = _selectedCategory == cat.$1;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(cat.$2,
                      style: TextStyle(
                          color: sel ? Colors.white : Colors.white54,
                          fontSize: 14)),
                  selected: sel,
                  selectedColor: _kPurple.withValues(alpha: 0.35),
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                  side: BorderSide(
                      color: sel
                          ? _kPurple.withValues(alpha: 0.7)
                          : Colors.white.withValues(alpha: 0.2)),
                  onSelected: (_) => setState(() {
                    _selectedCategory = cat.$1;
                    _applyFilter();
                  }),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _loading
              ? const WBLoading(world: WBWorld.energie)
              : _filtered.isEmpty
                  ? const Center(
                      child: Text('Keine Symbole gefunden',
                          style: TextStyle(color: Colors.white60)))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: _filtered.length,
                      itemBuilder: (_, i) =>
                          _SymbolListTile(symbol: _filtered[i]),
                    ),
        ),
      ],
    );
  }
}

class _SymbolListTile extends StatelessWidget {
  final Map<String, dynamic> symbol;
  const _SymbolListTile({required this.symbol});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kTeal.withValues(alpha: 0.25)),
      ),
      child: Material(
          type: MaterialType.transparency,
          child: ListTile(
            leading: WBEmojiIcon(symbol['emoji'] ?? '🔮', size: 28),
            title: Text(symbol['symbol_name'] ?? '',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
            subtitle: Text(_kategorien[symbol['category']] ?? '',
                style: const TextStyle(color: Colors.white60, fontSize: 14)),
            trailing: const Icon(Icons.chevron_right, color: Colors.white38),
            onTap: () => showDetailFrom(context),
          )),
    );
  }

  static const _kategorien = {
    'element': 'Element',
    'tier': 'Tier',
    'mensch': 'Mensch',
    'aktion': 'Ereignis',
    'ort': 'Ort',
    'objekt': 'Gegenstand',
  };

  void showDetailFrom(BuildContext context) => _showDetail(context);

  void _showDetail(BuildContext context) {
    final meanings =
        Map<String, dynamic>.from(symbol['meanings'] as Map? ?? {});
    final traditions = [
      ('🧠 Jung', 'jungian'),
      ('🛋️ Freud', 'freudian'),
      ('✨ Spirituell', 'spiritual'),
      ('🪶 Bei anderen Völkern', 'shamanic'),
      ('🌿 Nordisch und deutsch', 'germanic'),
    ];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const WBSlabShape(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: const Color(0xFF0E0B0F),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border.all(color: _kPurple.withValues(alpha: 0.3), width: 1),
        ),
        child: DraggableScrollableSheet(
          initialChildSize: 0.7,
          maxChildSize: 0.95,
          minChildSize: 0.4,
          expand: false,
          builder: (_, sc) => ListView(
            controller: sc,
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(children: [
                WBEmojiIcon(symbol['emoji'] ?? '🔮', size: 40),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(symbol['symbol_name'] ?? '',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                ),
              ]),
              const SizedBox(height: 20),
              ...traditions.map((t) {
                final text = meanings[t.$2] as String?;
                if (text == null || text.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.$1,
                          style: const TextStyle(
                              color: Color(0xFF9B78FF),
                              fontWeight: FontWeight.bold,
                              fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(text,
                          style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              height: 1.5)),
                    ],
                  ),
                );
              }),
              const Text('Frage an dich',
                  style: TextStyle(
                      color: Color(0xFFEBBE3A),
                      fontWeight: FontWeight.bold,
                      fontSize: 14)),
              const SizedBox(height: 4),
              Text(
                  dreamQuestion('${symbol['symbol_key']}',
                      '${symbol['symbol_name'] ?? ''}'),
                  style: const TextStyle(
                      color: Colors.white, fontSize: 16, height: 1.5)),
              if (freudStellen[symbol['symbol_key']] case final stelle?) ...[
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => Leser(
                              buchMitId('freud_traumdeutung')!,
                              start: stelle))),
                  child: const Text('Bei Freud nachlesen'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab 2: Mein Traumjournal
// ─────────────────────────────────────────────────────────────────────────────

class _JournalTab extends StatefulWidget {
  const _JournalTab();
  @override
  State<_JournalTab> createState() => _JournalTabState();
}

class _JournalTabState extends State<_JournalTab> {
  List<Map<String, dynamic>> _entries = [];

  /// Answers to the symbol questions: dream id to note row.
  Map<String, Map<String, dynamic>> _notes = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await SpiritStore.of('dream_journal_v2').rows();
      final readings = await SpiritStore.of('spirit_readings').rows();
      if (!mounted) return;
      setState(() {
        _notes = {
          for (final r in readings)
            if (r['tool'] == SpiritDiary.noteTool &&
                (r['result'] as Map?)?['ref'] != null)
              '${(r['result'] as Map)['ref']}': r,
        };
        _entries = List<Map<String, dynamic>>.from(data);
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _delete(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => WBAlertDialog(
        backgroundColor: const Color(0xFF0E0B0F),
        title:
            const Text('Traum löschen?', style: TextStyle(color: Colors.white)),
        content: const Text('Dieser Eintrag wird dauerhaft gelöscht.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Löschen',
                  style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await SpiritStore.of('dream_journal_v2').delete(id);
      final note = _notes[id]?['id'] as String?;
      if (note != null) {
        await SpiritDiary.saveNote(noteId: note, ref: id, note: '');
      }
      if (!mounted) return;
      setState(() => _entries.removeWhere((e) => e['id'] == id));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Traum gelöscht')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Etwas ist schiefgelaufen. Bitte erneut versuchen.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const WBLoading(world: WBWorld.energie);
    }
    if (_entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('💭', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            const WBEmptyText('Noch keine Träume aufgezeichnet.',
                style: TextStyle(color: Colors.white54)),
            const SizedBox(height: 8),
            TextButton(
                onPressed: _load,
                child: const Text('Aktualisieren',
                    style: TextStyle(color: const Color(0xFF9B78FF)))),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _entries.length,
        itemBuilder: (_, i) {
          final e = _entries[i];
          final tags = (e['symbol_tags'] as List?)?.cast<String>() ?? [];
          final mood = e['mood'] as String? ?? 'neutral';
          final lucid = e['lucid'] == true;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _kPurple.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: PlainText(
                        e['title'] as String? ??
                            (e['description'] as String? ?? '')
                                .split(' ')
                                .take(5)
                                .join(' '),
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16)),
                  ),
                  IconButton(
                    tooltip: 'Löschen',
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.redAccent, size: 20),
                    onPressed: () => _delete(e['id'] as String),
                    visualDensity: VisualDensity.standard,
                  ),
                ]),
                const SizedBox(height: 4),
                PlainText(
                    (e['description'] as String? ?? '').length > 120
                        ? '${(e['description'] as String).substring(0, 120)}…'
                        : (e['description'] as String? ?? ''),
                    style:
                        const TextStyle(color: Colors.white60, fontSize: 14)),
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  if (lucid)
                    _pill('✨ Luzid', _kPurple.withValues(alpha: 0.35),
                        border: _kPurple),
                  _pill(_moodEmoji(mood), Colors.white.withValues(alpha: 0.07)),
                  Text(e['dream_date'] as String? ?? '',
                      style:
                          const TextStyle(color: Colors.white60, fontSize: 14)),
                ]),
                if (tags.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: tags
                        .map((t) => _pill(DreamSymbolMatcher.instance.nameOf(t),
                            Colors.white.withValues(alpha: 0.06),
                            border: _kTeal))
                        .toList(),
                  ),
                ],
                if ((_notes[e['id']]?['result'] as Map?)?['note']
                    case final String note when note.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  const Text('Deine Antworten',
                      style: TextStyle(
                          color: Color(0xFFBB85FF),
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  PlainText(note,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 14, height: 1.4)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _pill(String label, Color bg, {Color? border}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: border?.withValues(alpha: 0.5) ??
                  Colors.white.withValues(alpha: 0.15)),
        ),
        child: Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 14)),
      );

  String _moodEmoji(String mood) {
    const map = {
      'neutral': '😐 Neutral',
      'freude': '😄 Freude',
      'angst': '😨 Angst',
      'traurig': '😢 Traurig',
      'wut': '😠 Wut',
      'ekstatisch': '🤩 Ekstatisch',
    };
    return map[mood] ?? '😐';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab 3: Muster
// ─────────────────────────────────────────────────────────────────────────────

class _PatternsTab extends StatefulWidget {
  const _PatternsTab({this.teil = false});

  /// Part of another list: no own scrolling, nothing while empty.
  final bool teil;
  @override
  State<_PatternsTab> createState() => _PatternsTabState();
}

class _PatternsTabState extends State<_PatternsTab> {
  List<_TagFreq> _topTags = [];
  Map<String, int> _moodCounts = {};
  int _total = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await SpiritStore.of('dream_journal_v2').rows();
      final entries = List<Map<String, dynamic>>.from(data);
      final tagCount = <String, int>{};
      final moodCount = <String, int>{};
      for (final e in entries) {
        for (final t in (e['symbol_tags'] as List? ?? [])) {
          tagCount[t as String] = (tagCount[t] ?? 0) + 1;
        }
        final m = e['mood'] as String? ?? 'neutral';
        moodCount[m] = (moodCount[m] ?? 0) + 1;
      }
      final sorted = tagCount.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      if (!mounted) return;
      setState(() {
        _topTags =
            sorted.take(10).map((e) => _TagFreq(e.key, e.value)).toList();
        _moodCounts = moodCount;
        _total = entries.length;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.teil) {
      if (_loading || _total == 0) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _inhalt(),
      );
    }
    if (_loading) return const WBLoading(world: WBWorld.energie);
    if (_total == 0) {
      return const Center(
        child: Text('Noch keine Daten.\nZeichne Träume auf um Muster zu sehen.',
            style: TextStyle(color: Colors.white54),
            textAlign: TextAlign.center),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: _inhalt(),
      ),
    );
  }

  List<Widget> _inhalt() => [
          _sectionHeader('Gesamt: $_total Träume'),
          const SizedBox(height: 12),
          if (_topTags.isNotEmpty) ...[
            _sectionHeader('Häufigste Symbole'),
            const SizedBox(height: 8),
            ..._topTags.map((t) => _TagBar(tag: t, max: _topTags.first.count)),
            const SizedBox(height: 20),
          ],
          if (_moodCounts.isNotEmpty) ...[
            _sectionHeader('Stimmungsverteilung'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _moodCounts.entries
                  .map((e) => _MoodBubble(mood: e.key, count: e.value))
                  .toList(),
            ),
          ],
        ];

  Widget _sectionHeader(String text) => Text(text,
      style: const TextStyle(
          color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold));
}

class _TagFreq {
  final String tag;
  final int count;
  const _TagFreq(this.tag, this.count);
}

class _TagBar extends StatelessWidget {
  final _TagFreq tag;
  final int max;
  const _TagBar({required this.tag, required this.max});

  @override
  Widget build(BuildContext context) {
    final pct = max > 0 ? tag.count / max : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
                child: Text(DreamSymbolMatcher.instance.nameOf(tag.tag),
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 14))),
            Text('${tag.count}×',
                style: const TextStyle(color: Colors.white60, fontSize: 14)),
          ]),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              valueColor: const AlwaysStoppedAnimation<Color>(_kPurple),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodBubble extends StatelessWidget {
  final String mood;
  final int count;
  const _MoodBubble({required this.mood, required this.count});

  static const _emojis = {
    'neutral': '😐',
    'freude': '😄',
    'angst': '😨',
    'traurig': '😢',
    'wut': '😠',
    'ekstatisch': '🤩',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kPurple.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(_emojis[mood] ?? '😐', style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text('$count×',
              style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _CineOrb – ambient background glow orb
// ─────────────────────────────────────────────────────────────────────────────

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
