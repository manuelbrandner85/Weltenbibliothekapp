import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/long_texts.dart';
import '../../../widgets/soul_reading_card.dart';
import '../../../data/kabbalah_paths_22.dart';
import '../../../data/sephira_texts.dart';
import '../../../services/spirit_calculations/kabbalah_engine.dart';
import '../../../services/spirit_calculations/numerology_engine.dart';
import '../../../services/spirit_people.dart';
import '../../../services/storage_service.dart';
import '../../../widgets/energie/fuer_wen.dart';
import '../../../widgets/energie/rechenweg_box.dart';
import '../../../widgets/lesson_series_screen.dart' show LessonSeriesEntry;
import '../../../widgets/spirit/aufklapp_text.dart';
import '../../../widgets/spirit/fachwort.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/restriction_gate.dart';

/// Malkuth has no entry in [sephiraTexts], which covers the life paths 1 to 9.
const _malkuthText = SephiraText(
  'Malkuth',
  'Malkuth ist das Reich, die unterste Sephira: der Körper, die Erde und der '
      'Alltag. Hier wird greifbar, was oben im Baum nur Idee ist. Für dich '
      'heißt das: Dein Weg zeigt sich weniger im Nachdenken als im Tun, mit '
      'den Händen, im Zuhause, in der Natur.',
  'Mach heute eine Sache ganz bewusst mit den Händen: kochen, gärtnern, '
      'aufräumen. Spür dabei, wie dein Körper arbeitet.',
);

/// 🌳 Kabbala-Rechner – Interaktiver Lebensbaum mit 10 Sephiroth
/// Cinema-Stil mit animiertem Tree of Life (CustomPainter)
class KabbalahCalculatorScreen extends StatefulWidget {
  const KabbalahCalculatorScreen({super.key});

  @override
  State<KabbalahCalculatorScreen> createState() =>
      _KabbalahCalculatorScreenState();
}

class _KabbalahCalculatorScreenState extends State<KabbalahCalculatorScreen>
    with TickerProviderStateMixin {
  late final TabController _tabCtrl;

  int? _selectedSephira; // null = keiner ausgewählt

  /// Life path 1 to 9, null without a birth date.
  int? _lifePath;

  /// Personal Sephira 1 to 10 (10 is Malkuth), null without a birth date.
  int? _sephira;

  /// Birth date the Sephira comes from, for the way of computing it.
  DateTime? _geburt;

  /// Somebody from "Meine Menschen"; null means the user.
  SpiritPerson? _person;

  @override
  void initState() {
    super.initState();

    _tabCtrl = TabController(length: 4, vsync: this);
    _load();
  }

  void _choose(SpiritPerson? p) {
    setState(() => _person = p);
    _load();
  }

  Future<void> _load() async {
    final person = _person;
    final p = person?.alsProfil ??
        (await StorageService().loadEnergieProfile())?.forCalculation;
    if (!mounted || person != _person) return;
    setState(() {
      _geburt = p?.birthDate;
      _lifePath = p == null
          ? null
          : NumerologyEngine.reduceMaster(
              NumerologyEngine.calculateLifePath(p.birthDate));
      _sephira = p == null ? null : KabbalahEngine.sephiraNummer(p.birthDate);
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _onTreeTap(TapDownDetails details, Size canvasSize) {
    const positions = _TreeOfLifePainter.sephirothPos;
    for (int i = 0; i < positions.length; i++) {
      final pos = Offset(
        positions[i].dx * canvasSize.width,
        positions[i].dy * canvasSize.height,
      );
      if ((details.localPosition - pos).distance < 24) {
        setState(() => _selectedSephira = (_selectedSephira == i) ? null : i);
        return;
      }
    }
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
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            backgroundColor: const Color(0xFF070608),
            flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
            pinned: true,
            leading: IconButton(
              tooltip: 'Zurück',
              icon: const Icon(Icons.arrow_back, color: Colors.white70),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Baum des Lebens',
              style: TextStyle(
                color: Color(0xFF00D3ED),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              indicatorColor: const Color(0xFF00D3ED),
              labelColor: const Color(0xFF00D3ED),
              unselectedLabelColor: Colors.white38,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: const [
                Tab(text: 'Deine Sephira'),
                Tab(text: 'Lebensbaum'),
                Tab(text: 'Die 10 Kreise'),
                Tab(text: 'Die 22 Pfade'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _buildMineTab(),
            _buildTreeTab(),
            _buildSephirothTab(),
            _buildPathsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildMineTab() {
    const text = TextStyle(color: Colors.white70, fontSize: 16, height: 1.5);
    final lifePath = _lifePath;
    final nummer = _sephira;
    if (lifePath == null || nummer == null) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Deine Sephira ergibt sich aus deinem Geburtsdatum. Trag es im '
            'Profil ein, dann siehst du sie hier.',
            style: text,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: () async {
              await Navigator.pushNamed(context, '/profile_settings');
              await _load();
            },
            icon: const Icon(Icons.edit),
            label: const Text('Geburtsdatum eintragen'),
          ),
          const SizedBox(height: 8),
          FuerWen(person: _person, onGewaehlt: _choose),
        ],
      );
    }
    final sephira = KabbalahEngine.calculatePersonalSephira(nummer);
    final own = nummer <= sephiraTexts.length
        ? sephiraTexts[nummer - 1]
        : _malkuthText;
    final path = kabbalahPathOfTheDay(own.name, DateTime.now());
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      children: [
        FuerWen(person: _person, onGewaehlt: _choose),
        const SizedBox(height: 8),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text('Was ist eine ',
                style: TextStyle(color: Colors.white70, fontSize: 14)),
            Fachwort('Sephira',
                erklaerung: 'Eine Sephira (Mehrzahl Sephiroth) ist einer der '
                    'zehn Kreise im Lebensbaum der Kabbala. Jede steht für '
                    'eine Seite des Lebens, von Kether, der Krone, oben bis '
                    'Malkuth, dem Reich der greifbaren Welt, unten.',
                style: const TextStyle(color: Colors.white, fontSize: 14)),
            const Text('?',
                style: TextStyle(color: Colors.white70, fontSize: 14)),
          ],
        ),
        const SizedBox(height: 8),
        WBPanel(
          world: WBWorld.energie,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  nummer == 10
                      ? 'Aus deinem Geburtsdatum, Summe 10'
                      : 'Aus deiner Lebenszahl $lifePath',
                  style:
                      const TextStyle(color: Color(0xFFBB85FF), fontSize: 14)),
              const SizedBox(height: 4),
              Text('${sephira['name']}, ${sephira['germanName']}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text('${sephira['meaning']}. Stärke: ${sephira['virtue']}.',
                  style: text),
              if (sephiraStories[sephira['name']] case final story?) ...[
                const SizedBox(height: 12),
                Builder(builder: (context) {
                  final ende = story.indexOf(RegExp(r'[.!?] '));
                  if (ende < 0) return Text(story, style: text);
                  return AufklappText(
                    kurz: story.substring(0, ende + 1),
                    lang: story.substring(ende + 2),
                  );
                }),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        RechenwegBox(
          tool: 'Kabbala',
          ueberlieferung: 'kabbala',
          accent: const Color(0xFFBB85FF),
          merken: _person == null,
          schritte: [
            RechenSchritt('Lebenszahl', '$lifePath',
                rechnung: 'Aus deinem Geburtsdatum, wie in der Numerologie.',
                merken: false),
            RechenSchritt('Deine Sephira', '${sephira['name']}',
                rechnung: _geburt == null
                    ? ''
                    : KabbalahEngine.sephiraWeg(_geburt!)),
          ],
        ),
        SoulReadingCard(person: _person),
        SpiritForYou(
          meaning: own.meaning,
          today: own.step,
          question: path.reflection.replaceAll(' — ', ', '),
          source: 'Kabbala',
        ),
        const SizedBox(height: 12),
        WBPanel(
          world: WBWorld.energie,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Dein Pfad für heute',
                  style: TextStyle(color: Color(0xFFBB85FF), fontSize: 14)),
              const SizedBox(height: 4),
              Text(path.title.replaceAll(' — ', ': '),
                  style: const TextStyle(color: Colors.white, fontSize: 18)),
              const SizedBox(height: 4),
              Text(path.subtitle,
                  style: const TextStyle(color: Colors.white60, fontSize: 14)),
              const SizedBox(height: 8),
              Text(path.meaning, style: text),
            ],
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: () {
            setState(() => _selectedSephira = nummer - 1);
            _tabCtrl.animateTo(1);
          },
          icon: const Icon(Icons.account_tree_outlined),
          label: const Text('Im Lebensbaum zeigen'),
        ),
      ],
    );
  }

  // ── Tab 1: Interaktiver Lebensbaum ───────────────────────────────────────

  Widget _stone(int i, Size size, double width) {
    final at = _TreeOfLifePainter.sephirothPos[i];
    return Positioned(
      left: at.dx * size.width - width / 2,
      top: at.dy * size.height - width / 2,
      child: WBGem(WBStone.values[i], size: width),
    );
  }

  Widget _buildTreeTab() {
    return Column(
      children: [
        // Tree of Life Canvas
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: WBBoard.slate(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = constraints.biggest;
                  return GestureDetector(
                    onTapDown: (d) => _onTreeTap(d, size),
                    child: CustomPaint(
                      size: size,
                      painter: _TreeOfLifePainter(_selectedSephira),
                      child: Stack(
                        children: [
                          for (var i = 0; i < 10; i++)
                            _stone(
                                i, size, _selectedSephira == i ? 46.0 : 34.0),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),

        // Detail-Karte der ausgewählten Sephira
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: _selectedSephira != null
              ? _buildSephiraDetail(
                  _kSephiroth[_selectedSephira!], _selectedSephira!)
              : Container(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Tippe auf einen Kreis, dann steht hier, was er bedeutet.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
        ),

        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildSephiraDetail(Map<String, dynamic> s, int index) {
    final color = s['color'] as Color;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: WBCoinDecoration(color),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: WBCoinDecoration.ink,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s['name'] as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '${s['hebrew'] as String} · ${s['meaning'] as String}',
                      style: TextStyle(
                        color: color.withValues(alpha: 0.7),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: (s['themes'] as List<String>)
                .map((t) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: WBBoxDecoration(
                        world: WBWorld.energie,
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: color.withValues(alpha: 0.3)),
                      ),
                      child:
                          Text(t, style: TextStyle(color: color, fontSize: 14)),
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),
          Text(
            s['lesson'] as String,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab 2: Alle 10 Sephiroth ─────────────────────────────────────────────

  Widget _buildSephirothTab() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      itemCount: _kSephiroth.length,
      itemBuilder: (context, i) {
        final s = _kSephiroth[i];
        final color = s['color'] as Color;
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: WBCoinDecoration(color),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          color: WBCoinDecoration.ink,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s['name'] as String,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '${s['hebrew'] as String} – ${s['meaning'] as String}',
                          style: TextStyle(
                            color: color.withValues(alpha: 0.7),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      s['pillar'] as String,
                      style: TextStyle(color: color, fontSize: 12),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Info rows
              _detailRow('Gottesname', s['godName'] as String, color),
              _detailRow('Erzengel', s['archangel'] as String, color),
              _detailRow('Körper', s['body'] as String, color),
              _detailRow('Planet', s['planet'] as String, color),

              const SizedBox(height: 8),

              Text(
                s['lesson'] as String,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 8),

              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: (s['themes'] as List<String>)
                    .map((t) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: WBBoxDecoration(
                            world: WBWorld.energie,
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: color.withValues(alpha: 0.25)),
                          ),
                          child: Text(t,
                              style: TextStyle(color: color, fontSize: 12)),
                        ))
                    .toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab 3: Die 22 Pfade ──────────────────────────────────────────────────

  Widget _buildPathsTab() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      itemCount: kabbalahPaths22.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Jeder ',
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
                Fachwort('Pfad',
                    erklaerung: 'Ein Pfad ist eine der 22 Linien, die zwei '
                        'Sephiroth im Lebensbaum verbinden. Jeder gehört zu '
                        'einem hebräischen Buchstaben. Die Tarotkarten dazu '
                        'hat der Orden Golden Dawn ab 1888 zugeordnet. Weil '
                        'die Sephiroth 1 bis 10 zählen, beginnen die Pfade '
                        'bei 11.',
                    style: const TextStyle(color: Colors.white, fontSize: 14)),
                const Text(
                    ' verbindet zwei Kreise. Tipp einen an, um mehr zu lesen.',
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
          );
        }
        final p = kabbalahPaths22[i - 1];
        final teile = p.subtitle.split(' · ');
        final karte = teile.isNotEmpty ? teile.first : '';
        final weg = teile.length > 1 ? teile[1] : '';
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _zeigePfad(p),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFBB85FF).withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: WBCoinDecoration(Color(0xFFBB85FF)),
                      child: Center(
                        child: Text(
                          '${i + 10}',
                          style: const TextStyle(
                            color: WBCoinDecoration.ink,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${p.title}  ${p.symbol}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            weg.isEmpty ? karte : '$karte · $weg',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.white38),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _zeigePfad(LessonSeriesEntry p) {
    const text = TextStyle(color: Colors.white70, fontSize: 16, height: 1.5);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF15131A),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (context, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Text(p.title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(p.subtitle,
                style: const TextStyle(color: Color(0xFFBB85FF), fontSize: 14)),
            const SizedBox(height: 12),
            Text(p.meaning, style: text),
            if (p.uebung != null) ...[
              const SizedBox(height: 16),
              const Text('Übung',
                  style: TextStyle(
                      color: Color(0xFFBB85FF),
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(p.uebung!, style: text),
            ],
            const SizedBox(height: 16),
            const Text('Frage an dich',
                style: TextStyle(
                    color: Color(0xFFBB85FF),
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(p.reflection, style: text),
          ],
        ),
      ),
    );
  }
}

// ── Tree of Life Painter ─────────────────────────────────────────────────────

class _TreeOfLifePainter extends CustomPainter {
  final int? selectedSephira;

  const _TreeOfLifePainter(this.selectedSephira);

  // 10 Sephiroth Positionen (normalisiert 0-1)
  static const sephirothPos = [
    Offset(0.5, 0.06), // 1 Kether
    Offset(0.75, 0.19), // 2 Chokmah
    Offset(0.25, 0.19), // 3 Binah
    Offset(0.75, 0.38), // 4 Chesed
    Offset(0.25, 0.38), // 5 Geburah
    Offset(0.5, 0.51), // 6 Tiphareth
    Offset(0.75, 0.64), // 7 Netzach
    Offset(0.25, 0.64), // 8 Hod
    Offset(0.5, 0.75), // 9 Yesod
    Offset(0.5, 0.90), // 10 Malkuth
  ];

  // 22 Pfade
  static const _paths = [
    [0, 1],
    [0, 2],
    [0, 5],
    [1, 2],
    [1, 3],
    [1, 5],
    [2, 4],
    [2, 5],
    [3, 4],
    [3, 5],
    [3, 6],
    [4, 5],
    [4, 7],
    [5, 6],
    [5, 7],
    [5, 8],
    [6, 7],
    [6, 8],
    [7, 8],
    [8, 9],
    [6, 9],
    [7, 9],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(int i) => Offset(
        sephirothPos[i].dx * size.width, sephirothPos[i].dy * size.height);
    final rods = Path(), chosen = Path();
    for (final p in _paths) {
      (p.contains(selectedSephira) ? chosen : rods)
        ..moveTo(at(p[0]).dx, at(p[0]).dy)
        ..lineTo(at(p[1]).dx, at(p[1]).dy);
    }
    craftRod(canvas, rods, 3);
    craftRod(canvas, chosen, 6);
    for (var i = 0; i < 10; i++) {
      craftText(
        canvas,
        '${i + 1} ${_kSephiroth[i]['name']}',
        at(i) + Offset(0, selectedSephira == i ? 33 : 27),
        color: const Color(0xFFF3ECE0),
        shadow: true,
      );
    }
  }

  @override
  bool shouldRepaint(_TreeOfLifePainter old) =>
      old.selectedSephira != selectedSephira;
}

// ── Daten ─────────────────────────────────────────────────────────────────────

const List<Map<String, dynamic>> _kSephiroth = [
  {
    'name': 'Kether',
    'hebrew': 'כֶּתֶר',
    'meaning': 'Krone',
    'pillar': 'Mitte',
    'color': Color(0xFFFFFFFF),
    'godName': 'Ehyeh (Ich bin)',
    'archangel': 'Metatron',
    'body': 'Scheitel',
    'planet': 'Keiner, der Ursprung der Bewegung',
    'lesson':
        'Ganz oben im Baum. Hier ist noch alles eins, bevor etwas beginnt.',
    'themes': ['Einheit', 'Anfang', 'Stille'],
  },
  {
    'name': 'Chokmah',
    'hebrew': 'חָכְמָה',
    'meaning': 'Weisheit',
    'pillar': 'Gnade',
    'color': Color(0xFFB0BEC5),
    'godName': 'Jah',
    'archangel': 'Ratziel',
    'body': 'Linke Kopfhälfte',
    'planet': 'Tierkreis / Fixsterne',
    'lesson':
        'Der erste Einfall, noch ohne Plan. In den alten Schriften der Vater.',
    'themes': ['Weisheit', 'Einfall', 'Antrieb'],
  },
  {
    'name': 'Binah',
    'hebrew': 'בִּינָה',
    'meaning': 'Verständnis',
    'pillar': 'Schwere',
    'color': Color(0xFF424242),
    'godName': 'Elohim',
    'archangel': 'Tzaphkiel',
    'body': 'Rechte Kopfhälfte',
    'planet': 'Saturn',
    'lesson':
        'Hier bekommt der Einfall eine Form. In den alten Schriften die Mutter.',
    'themes': ['Verstehen', 'Form', 'Zeit'],
  },
  {
    'name': 'Chesed',
    'hebrew': 'חֶסֶד',
    'meaning': 'Gnade / Güte',
    'pillar': 'Gnade',
    'color': Color(0xFF42A5F5),
    'godName': 'El',
    'archangel': 'Tzadkiel',
    'body': 'Linker Arm',
    'planet': 'Jupiter',
    'lesson': 'Geben, ohne zu rechnen. Güte, die sich ausbreitet.',
    'themes': ['Güte', 'Großzügigkeit', 'Liebe'],
  },
  {
    'name': 'Geburah',
    'hebrew': 'גְּבוּרָה',
    'meaning': 'Stärke / Gericht',
    'pillar': 'Schwere',
    'color': Color(0xFFEF5350),
    'godName': 'Elohim Gibor',
    'archangel': 'Kamael',
    'body': 'Rechter Arm',
    'planet': 'Mars',
    'lesson': 'Grenzen setzen und Nein sagen. Das Gegenstück zur Güte.',
    'themes': ['Stärke', 'Mut', 'Grenzen'],
  },
  {
    'name': 'Tiphareth',
    'hebrew': 'תִּפְאֶרֶת',
    'meaning': 'Schönheit',
    'pillar': 'Mitte',
    'color': Color(0xFFFFEE58),
    'godName': 'YHVH Aloah ve-Daath',
    'archangel': 'Raphael',
    'body': 'Herz',
    'planet': 'Sonne',
    'lesson':
        'Die Mitte des Baums. Hier kommen Güte und Strenge ins Gleichgewicht.',
    'themes': ['Mitte', 'Schönheit', 'Ausgleich'],
  },
  {
    'name': 'Netzach',
    'hebrew': 'נֶצַח',
    'meaning': 'Sieg / Ewigkeit',
    'pillar': 'Gnade',
    'color': Color(0xFF66BB6A),
    'godName': 'YHVH Tzabaoth',
    'archangel': 'Haniel',
    'body': 'Linkes Bein',
    'planet': 'Venus',
    'lesson':
        'Gefühl, Kunst und Natur. Und die Ausdauer, an etwas dranzubleiben.',
    'themes': ['Gefühl', 'Natur', 'Ausdauer'],
  },
  {
    'name': 'Hod',
    'hebrew': 'הוֹד',
    'meaning': 'Herrlichkeit / Pracht',
    'pillar': 'Schwere',
    'color': Color(0xFFFF7043),
    'godName': 'Elohim Tzabaoth',
    'archangel': 'Michael',
    'body': 'Rechtes Bein',
    'planet': 'Merkur',
    'lesson': 'Denken, Sprechen, Lernen. Hier finden Gefühle ihre Worte.',
    'themes': ['Verstand', 'Sprache', 'Lernen'],
  },
  {
    'name': 'Yesod',
    'hebrew': 'יְסוֹד',
    'meaning': 'Fundament',
    'pillar': 'Mitte',
    'color': Color(0xFF895AD9),
    'godName': 'Shaddai El Chai',
    'archangel': 'Gabriel',
    'body': 'Becken',
    'planet': 'Mond',
    'lesson':
        'Träume und Erinnerungen. Hier sammelt sich alles, bevor es wirklich wird.',
    'themes': ['Träume', 'Mond', 'Erinnerung'],
  },
  {
    'name': 'Malkuth',
    'hebrew': 'מַלְכוּת',
    'meaning': 'Königreich',
    'pillar': 'Mitte',
    'color': Color(0xFF795548),
    'godName': 'Adonai ha-Aretz',
    'archangel': 'Sandalphon',
    'body': 'Füße',
    'planet': 'Erde',
    'lesson':
        'Die Erde, dein Körper, dein Alltag. Hier wird aus allem darüber etwas Echtes.',
    'themes': ['Erde', 'Körper', 'Alltag'],
  },
];
