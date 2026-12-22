import 'package:weltenbibliothek/config/meldungsfarben.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../data/hd_coaching.dart';
import '../../../data/spirit_tables.dart';

import '../../../services/hd_karten.dart';
import '../../../services/human_design_service.dart';
import '../../../services/birth_chart_texts.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../utils/wb_error_text.dart';
import '../../../widgets/wb_empty_text.dart';
import '../../../widgets/restriction_gate.dart';
// ─────────────────────────────────────────────────────────────────────────────
// HumanDesignToolScreen – everything around the body graph, which is the
// only calculator (the second one, "Neu", moved into the body graph):
//   Tab 0: Verlauf   (saved charts from human_design_charts and the old
//                     body-graph saves in spirit_readings)
//   Tab 1: Lexikon   (Types, Authorities, Centers, 64 Gates)
//   Tab 2: Coaching
// ─────────────────────────────────────────────────────────────────────────────

const _kPrimary = Color(0xFF9E38FF); // Türkis
const _kSecondary = Color(0xFFBB85FF); // Lila
// Legacy alias:
const _kTeal = _kPrimary;
const _kDarkBg = Color(0xFF070608);
const _kCardBg = Color(0xFF0D0B0F);
const _kBorder = Color(0xFF1E1922);

final _db = Supabase.instance.client;

class HumanDesignToolScreen extends StatefulWidget {
  const HumanDesignToolScreen({super.key, this.initialTab = 0});

  /// 0 Verlauf, 1 Lexikon, 2 Coaching.
  final int initialTab;

  @override
  State<HumanDesignToolScreen> createState() => _HumanDesignToolScreenState();
}

class _HumanDesignToolScreenState extends State<HumanDesignToolScreen>
    with TickerProviderStateMixin {
  late final TabController _tabs;
  late AnimationController _bgCtrl;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: 3,
      initialIndex: widget.initialTab.clamp(0, 2),
      vsync: this,
    );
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
      backgroundColor: _kDarkBg,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const WBBoxDecoration(
            world: WBWorld.energie,
            gradient: LinearGradient(
              colors: [Color(0xFF006064), Color(0xFF311B92)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        title: const Text(
          'Human Design',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: _kPrimary,
          labelColor: _kPrimary,
          unselectedLabelColor: Colors.white54,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.history), text: 'Verlauf'),
            Tab(icon: Icon(Icons.menu_book), text: 'Lexikon'),
            Tab(icon: Icon(Icons.fitness_center), text: 'Coaching'),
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
                opacity: 0.10 + _bgCtrl.value * 0.05,
              ),
            ),
            Positioned(
              bottom: -80,
              left: -60 + _bgCtrl.value * 30,
              child: const _CineOrb(
                color: _kSecondary,
                size: 240,
                opacity: 0.08,
              ),
            ),
            Positioned(
              top: 300 + _bgCtrl.value * 40,
              left: 60,
              child: _CineOrb(
                color: _kPrimary,
                size: 160,
                opacity: 0.04 + _bgCtrl.value * 0.03,
              ),
            ),
            child!,
          ],
        ),
        child: TabBarView(
          controller: _tabs,
          children: const [
            _HdHistoryTab(),
            _HdLexiconTab(),
            _HdCoachingTab(),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Ergebnis-Card: Type / Profile / Authority / Strategy + Centers + Gates
// ─────────────────────────────────────────────────────────────────────────────

/// Type, profile, authority, strategy, centers and the activations of both
/// moments. Used by the body graph, the only calculator.
class HdAktivierungsKarte extends StatelessWidget {
  final HumanDesignResult result;
  const HdAktivierungsKarte({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(
          colors: [
            _kPrimary.withValues(alpha: 0.15),
            _kSecondary.withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _kPrimary.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: _kPrimary.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Dein Human-Design',
            style: TextStyle(
              color: _kPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 12),
          _kvRow('Typ', kHdTypeLabels[result.type] ?? result.type),
          _kvRow('Profil', result.profile),
          _kvRow(
            'Strategie',
            kHdStrategyLabels[result.strategy] ?? result.strategy,
          ),
          _kvRow(
            'Autorität',
            kHdAuthorityLabels[result.authority] ?? result.authority,
          ),
          const SizedBox(height: 16),
          const Text(
            'Definierte Zentren',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: kCenters.map((c) {
              final def = result.definedCenters.contains(c);
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: def ? _kTeal : _kCardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: def ? _kTeal : Colors.white24,
                    width: 1,
                  ),
                ),
                child: Text(
                  kHdCenterLabels[c] ?? c,
                  style: TextStyle(
                    color: def ? Colors.black : Colors.white54,
                    fontWeight: def ? FontWeight.bold : FontWeight.normal,
                    fontSize: 14,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          const Text(
            'Aktivierte Tore',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: (result.definedGates.toList()..sort())
                .map(
                  (g) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: _kTeal.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _kTeal.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      '$g',
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          Material(
              type: MaterialType.transparency,
              child: ExpansionTile(
                title: const Text(
                  'Aktivierungen (Personality / Design)',
                  style: TextStyle(color: _kTeal, fontWeight: FontWeight.bold),
                ),
                iconColor: _kTeal,
                collapsedIconColor: _kTeal,
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                children: [
                  _activationTable(
                      'Personality ☉ (bewusst)', result.personality),
                  const SizedBox(height: 8),
                  _activationTable('Design ☉ (unbewusst, 88°)', result.design),
                ],
              )),
        ],
      ),
    );
  }

  Widget _kvRow(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 100,
              child: Text(
                k,
                style: const TextStyle(color: Colors.white54, fontSize: 14),
              ),
            ),
            Expanded(
              child: Text(
                v,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _activationTable(String title, List<HdActivation> acts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        ...acts.map(
          (a) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                SizedBox(
                  width: 120,
                  child: Text(
                    kHdBodyLabels[a.body] ?? a.body,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
                Text(
                  '${a.gate}.${a.line}',
                  style: const TextStyle(
                    color: _kTeal,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HdHistoryTab extends StatefulWidget {
  const _HdHistoryTab();
  @override
  State<_HdHistoryTab> createState() => _HdHistoryTabState();
}

class _HdHistoryTabState extends State<_HdHistoryTab> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  /// Both places where charts were ever saved.
  Future<List<Map<String, dynamic>>> _load() => hdKartenLaden();

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  Future<void> _delete(Map<String, dynamic> karte) async {
    try {
      await hdKarteLoeschen(karte);
      await _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Löschen fehlgeschlagen. Bitte erneut versuchen.'),
          backgroundColor: meldungFehler,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      color: _kTeal,
      backgroundColor: _kCardBg,
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (ctx, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const WBLoading(world: WBWorld.energie);
          }
          if (snap.hasError) {
            return ListView(
              children: [
                const SizedBox(height: 120),
                Center(
                  child: Text(
                    'Fehler: ${wbErrorText(snap.error)}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            );
          }
          final items = snap.data ?? [];
          if (items.isEmpty) {
            return ListView(
              children: const [
                SizedBox(height: 120),
                Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32),
                    child: WBEmptyText(
                      'Noch keine Karten gespeichert.\nBerechne deine Karte '
                      'im Körpergraph und tippe oben auf das Lesezeichen.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white54),
                    ),
                  ),
                ),
              ],
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (_, i) => _HdHistoryCard(
              data: items[i],
              onDelete: () => _delete(items[i]),
            ),
          );
        },
      ),
    );
  }
}

class _HdHistoryCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onDelete;
  const _HdHistoryCard({required this.data, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final label = (data['label'] as String?) ?? 'Chart';
    final date = (data['birth_date'] as String?) ?? '';
    final type = (data['type'] as String?) ?? '';
    final profile = (data['profile'] as String?) ?? '';
    final auth = (data['authority'] as String?) ?? '';

    return InkWell(
      onTap: () => _showDetail(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: _kCardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: PlainText(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _confirmDelete(context),
                  icon: const Icon(Icons.delete_outline, color: Colors.white54),
                  tooltip: 'Löschen',
                ),
              ],
            ),
            Text(
              data['_quelle'] == hdQuelleDeutungen
                  ? '$date · früher im Körpergraph gespeichert'
                  : date,
              style: const TextStyle(color: Colors.white54, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (type.isNotEmpty) _chip(kHdTypeLabels[type] ?? type),
                if (profile.isNotEmpty) _chip('Profil $profile'),
                if (auth.isNotEmpty) _chip(kHdAuthorityLabels[auth] ?? auth),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String s) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: _kTeal.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _kTeal.withValues(alpha: 0.4)),
        ),
        child:
            Text(s, style: const TextStyle(color: Colors.white, fontSize: 14)),
      );

  void _confirmDelete(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: _kCardBg,
        title: const Text(
          'Karte löschen?',
          style: TextStyle(color: Colors.white),
        ),
        content: PlainText(
          'Möchtest du "${data['label']}" wirklich entfernen?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Abbrechen',
              style: TextStyle(color: Colors.white54),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              onDelete();
            },
            child: const Text(
              'Löschen',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _kDarkBg,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, ctrl) => _HdChartDetailView(data: data, scroll: ctrl),
      ),
    );
  }
}

class _HdChartDetailView extends StatelessWidget {
  final Map<String, dynamic> data;
  final ScrollController scroll;
  const _HdChartDetailView({required this.data, required this.scroll});

  @override
  Widget build(BuildContext context) {
    final definedCenters =
        ((data['defined_centers'] as List?)?.cast<String>() ?? const [])
            .toSet();
    final definedGates =
        ((data['defined_gates'] as List?)?.cast<int>() ?? const []);
    final type = (data['type'] as String?) ?? '';
    final profile = (data['profile'] as String?) ?? '';
    final auth = (data['authority'] as String?) ?? '';
    final strategy = (data['strategy'] as String?) ?? '';

    return Container(
      decoration: const WBBoxDecoration(
        world: WBWorld.energie,
        color: _kDarkBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: ListView(
        controller: scroll,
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
          PlainText(
            data['label'] as String? ?? 'HD-Chart',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          PlainText(
            '${data['birth_date'] ?? ''}'
            '${data['birth_time'] != null ? "  ·  ${data['birth_time']}" : ""}'
            '${(data['birth_place'] as String?)?.isNotEmpty == true ? "\n${data['birth_place']}" : ""}',
            style: const TextStyle(color: Colors.white54, fontSize: 14),
          ),
          const SizedBox(height: 20),
          _row('Typ', kHdTypeLabels[type] ?? type),
          _row('Profil', profile),
          _row('Strategie', kHdStrategyLabels[strategy] ?? strategy),
          _row('Autorität', kHdAuthorityLabels[auth] ?? auth),
          if (kHdTypeLabels.containsKey(type) &&
              kHdAuthorityLabels.containsKey(auth)) ...[
            const SizedBox(height: 12),
            SpiritForYou(
              meaning: hdMeaning(type, auth),
              today: hdStep(type),
              question: hdQuestion,
              source: 'Human Design',
            ),
          ],
          const SizedBox(height: 20),
          const Text(
            'Zentren',
            style: TextStyle(
              color: _kTeal,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: kCenters.map((c) {
              final def = definedCenters.contains(c);
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: def ? _kTeal : _kCardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: def ? _kTeal : Colors.white24,
                    width: 1,
                  ),
                ),
                child: Text(
                  kHdCenterLabels[c] ?? c,
                  style: TextStyle(
                    color: def ? Colors.black : Colors.white54,
                    fontWeight: def ? FontWeight.bold : FontWeight.normal,
                    fontSize: 14,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          const Text(
            'Aktivierte Tore',
            style: TextStyle(
              color: _kTeal,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: (definedGates.toList()..sort())
                .map(
                  (g) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: _kTeal.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$g',
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 100,
              child: Text(
                k,
                style: const TextStyle(color: Colors.white54, fontSize: 14),
              ),
            ),
            Expanded(
              child: Text(
                v,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
}

class _HdLexiconTab extends StatefulWidget {
  const _HdLexiconTab();
  @override
  State<_HdLexiconTab> createState() => _HdLexiconTabState();
}

class _HdLexiconTabState extends State<_HdLexiconTab> {
  static const _cats = <Map<String, String>>[
    {'key': 'type', 'label': '5 Typen'},
    {'key': 'authority', 'label': 'Autoritäten'},
    {'key': 'center', 'label': '9 Zentren'},
    {'key': 'gate', 'label': '64 Tore'},
    {'key': 'strategy', 'label': 'Strategien'},
  ];

  String _category = 'type';
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Map<String, dynamic>>> _load() {
    final category = _category;
    return loadSpiritTable(
      'hd_meanings',
      () async => await _db
          .from('hd_meanings')
          .select()
          .eq('category', category)
          .order('sort_order', ascending: true),
      category: category,
    );
  }

  void _switch(String c) {
    if (_category == c) return;
    setState(() {
      _category = c;
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: _cats.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final c = _cats[i];
              final active = c['key'] == _category;
              return InkWell(
                onTap: () => _switch(c['key']!),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: active ? _kTeal : _kCardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: active ? _kTeal : _kBorder),
                  ),
                  child: Text(
                    c['label']!,
                    style: TextStyle(
                      color: active ? Colors.black : Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _future,
            builder: (ctx, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const WBLoading(world: WBWorld.energie);
              }
              if (snap.hasError) {
                return Center(
                  child: Text(
                    'Fehler: ${wbErrorText(snap.error)}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                );
              }
              final items = snap.data ?? [];
              if (items.isEmpty) {
                return const Center(
                  child: WBEmptyText(
                    'Keine Einträge.',
                    style: TextStyle(color: Colors.white54),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                itemCount: items.length,
                itemBuilder: (_, i) => _HdLexiconCard(data: items[i]),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HdLexiconCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _HdLexiconCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final title = data['title'] as String? ?? '';
    final emoji = data['emoji'] as String? ?? '✨';
    final short = data['short_text'] as String? ?? '';
    final keywords = (data['keywords'] as List?)?.cast<String>() ?? const [];
    final hasDeep = (data['deep_text'] as String?)?.isNotEmpty == true ||
        (data['shadow_text'] as String?)?.isNotEmpty == true;

    return InkWell(
      onTap: hasDeep ? () => _showDetail(context) : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: _kCardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WBEmojiIcon(emoji, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    short,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  if (keywords.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: keywords
                          .take(4)
                          .map(
                            (k) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: WBBoxDecoration(
                                world: WBWorld.energie,
                                color: _kTeal.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                k,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          )
                          .toList(),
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

  void _showDetail(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _kDarkBg,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (_, ctrl) => Container(
          decoration: const WBBoxDecoration(
            world: WBWorld.energie,
            color: _kDarkBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: ListView(
            controller: ctrl,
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
              Row(
                children: [
                  Text(
                    data['emoji'] as String? ?? '',
                    style: const TextStyle(fontSize: 32),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      data['title'] as String? ?? '',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                data['short_text'] as String? ?? '',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  height: 1.4,
                ),
              ),
              if ((data['deep_text'] as String?)?.isNotEmpty == true) ...[
                const SizedBox(height: 20),
                const Text(
                  'Vertiefung',
                  style: TextStyle(
                    color: _kTeal,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  data['deep_text'] as String,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
              if ((data['shadow_text'] as String?)?.isNotEmpty == true) ...[
                const SizedBox(height: 20),
                const Text(
                  'Schatten & Übung',
                  style: TextStyle(
                    color: Colors.orangeAccent,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  data['shadow_text'] as String,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Cinema Orb – ambient background glow element
// ─────────────────────────────────────────────────────────────────────────────

class _CineOrb extends StatelessWidget {
  final Color color;
  final double size;
  final double opacity;
  const _CineOrb({
    required this.color,
    required this.size,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: WBBoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      );
}

// ═══════════════════════════════════════════════════════════
// 💪 HD-COACHING · Strategie & Autorität pro Typ üben
// ═══════════════════════════════════════════════════════════
class _HdCoachingTab extends StatelessWidget {
  const _HdCoachingTab();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: hdCoaching.length + 1,
      itemBuilder: (_, i) {
        if (i == 0) {
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: const LinearGradient(
                colors: [Color(0xFF0288D1), Color(0xFF1EDCF4)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(
              'Pro HD-Typ vier praktische Übungen für deine STRATEGIE + AUTORITÄT. '
              'Tippe deinen Typ unten an, dann jeden Tag eine Übung. '
              '7 Tage Praxis = signifikante Erlebbarkeit der eigenen Energie.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          );
        }
        final t = hdCoaching[i - 1];
        return ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          backgroundColor: const Color(0xFF1E1922).withValues(alpha: 0.6),
          collapsedBackgroundColor:
              const Color(0xFF1E1922).withValues(alpha: 0.4),
          iconColor: const Color(0xFF1EDCF4),
          collapsedIconColor: const Color(0xFF1EDCF4),
          leading: WBEmojiIcon(t.emoji, size: 28),
          title: Text(
            t.typ,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            t.strategie,
            style: const TextStyle(color: Color(0xFF1EDCF4), fontSize: 14),
          ),
          children: [
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Autorität: ${t.autoritaet}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            for (var j = 0; j < t.uebungen.length; j++)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      margin: const EdgeInsets.only(top: 1, right: 8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF1EDCF4).withValues(alpha: 0.2),
                        border: Border.all(color: const Color(0xFF1EDCF4)),
                      ),
                      child: Text(
                        '${j + 1}',
                        style: const TextStyle(
                          color: Color(0xFF1EDCF4),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        t.uebungen[j],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
