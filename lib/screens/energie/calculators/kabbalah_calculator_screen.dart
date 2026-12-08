import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/sephira_texts.dart';
import '../../../services/spirit_calculations/kabbalah_engine.dart';
import '../../../services/spirit_calculations/numerology_engine.dart';
import '../../../services/storage_service.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';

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
  late final AnimationController _treeCtrl;
  late final TabController _tabCtrl;

  int? _selectedSephira; // null = keiner ausgewählt

  /// Life path 1 to 9, null without a birth date.
  int? _lifePath;

  @override
  void initState() {
    super.initState();
    _treeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _tabCtrl = TabController(length: 4, vsync: this);
    _load();
  }

  Future<void> _load() async {
    final p = (await StorageService().loadEnergieProfile())?.forCalculation;
    if (!mounted) return;
    setState(() => _lifePath = p == null
        ? null
        : NumerologyEngine.reduceMaster(
            NumerologyEngine.calculateLifePath(p.birthDate)));
  }

  @override
  void dispose() {
    _treeCtrl.dispose();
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
  Widget build(BuildContext context) {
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
                color: Color(0xFF00BCD4),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              indicatorColor: const Color(0xFF00BCD4),
              labelColor: const Color(0xFF00BCD4),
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
    if (lifePath == null) {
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
        ],
      );
    }
    final sephira = KabbalahEngine.calculatePersonalSephira(lifePath);
    final own = sephiraTexts[lifePath - 1];
    final path = kabbalahPathOfTheDay(own.name, DateTime.now());
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      children: [
        WBPanel(
          world: WBWorld.energie,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Aus deiner Lebenszahl $lifePath',
                  style:
                      const TextStyle(color: Color(0xFFC79AFF), fontSize: 14)),
              const SizedBox(height: 4),
              Text('${sephira['name']}, ${sephira['germanName']}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text('${sephira['meaning']}. Stärke: ${sephira['virtue']}.',
                  style: text),
            ],
          ),
        ),
        const SizedBox(height: 12),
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
                  style: TextStyle(color: Color(0xFFC79AFF), fontSize: 14)),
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
            setState(() => _selectedSephira = lifePath - 1);
            _tabCtrl.animateTo(1);
          },
          icon: const Icon(Icons.account_tree_outlined),
          label: const Text('Im Lebensbaum zeigen'),
        ),
      ],
    );
  }

  // ── Tab 1: Interaktiver Lebensbaum ───────────────────────────────────────

  Widget _buildTreeTab() {
    return Column(
      children: [
        // Tree of Life Canvas
        Expanded(
          flex: 3,
          child: Container(
            margin: const EdgeInsets.all(16),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF00BCD4).withValues(alpha: 0.15),
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, constraints.maxHeight);
                return GestureDetector(
                  onTapDown: (d) => _onTreeTap(d, size),
                  child: AnimatedBuilder(
                    animation: _treeCtrl,
                    builder: (context, child) => CustomPaint(
                      size: size,
                      painter: _TreeOfLifePainter(
                        animValue: _treeCtrl.value,
                        selectedSephira: _selectedSephira,
                      ),
                    ),
                  ),
                );
              },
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
                      color: Colors.white.withValues(alpha: 0.4),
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
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.2),
                  border: Border.all(color: color.withValues(alpha: 0.6)),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: color,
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
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: 0.2),
                      border: Border.all(color: color.withValues(alpha: 0.6)),
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          color: color,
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
                color: Colors.white.withValues(alpha: 0.4),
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
      itemCount: _kPaths.length,
      itemBuilder: (context, i) {
        final p = _kPaths[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFC79AFF).withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            children: [
              // Pfadnummer
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFC79AFF).withValues(alpha: 0.1),
                  border: Border.all(
                      color: const Color(0xFFC79AFF).withValues(alpha: 0.3)),
                ),
                child: Center(
                  child: Text(
                    '${i + 11}',
                    style: const TextStyle(
                      color: Color(0xFFC79AFF),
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
                    Row(
                      children: [
                        Text(
                          '${p['from']} → ${p['to']}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: WBBoxDecoration(
                            world: WBWorld.energie,
                            color:
                                const Color(0xFFA855F7).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            p['letter'] as String,
                            style: const TextStyle(
                                color: Color(0xFFA855F7), fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${p['tarot'] as String} · ${p['meaning'] as String}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Tree of Life Painter ─────────────────────────────────────────────────────

class _TreeOfLifePainter extends CustomPainter {
  final double animValue;
  final int? selectedSephira;

  _TreeOfLifePainter({required this.animValue, required this.selectedSephira});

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

  static const _sephirothColors = [
    Color(0xFFFFFFFF), // Kether
    Color(0xFFB0BEC5), // Chokmah
    Color(0xFF424242), // Binah
    Color(0xFF42A5F5), // Chesed
    Color(0xFFEF5350), // Geburah
    Color(0xFFFFEE58), // Tiphareth
    Color(0xFF66BB6A), // Netzach
    Color(0xFFFF7043), // Hod
    Color(0xFF7E57C2), // Yesod
    Color(0xFF795548), // Malkuth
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
    // Pfade zeichnen (zuerst)
    for (final path in _paths) {
      final start = Offset(
        sephirothPos[path[0]].dx * size.width,
        sephirothPos[path[0]].dy * size.height,
      );
      final end = Offset(
        sephirothPos[path[1]].dx * size.width,
        sephirothPos[path[1]].dy * size.height,
      );

      final pathPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.18 + animValue * 0.08)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;
      canvas.drawLine(start, end, pathPaint);
    }

    // Sephiroth zeichnen
    for (int i = 0; i < 10; i++) {
      final pos = Offset(
        sephirothPos[i].dx * size.width,
        sephirothPos[i].dy * size.height,
      );
      final color = _sephirothColors[i];
      final isSelected = selectedSephira == i;
      final radius = isSelected ? 20.0 : 14.0;

      // Glow
      final glowPaint = Paint()
        ..color = color.withValues(
            alpha: (0.25 + animValue * 0.2) * (isSelected ? 2.0 : 1.0))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawCircle(pos, radius + 8, glowPaint);

      // Fill
      canvas.drawCircle(
        pos,
        radius,
        Paint()..color = color.withValues(alpha: 0.85),
      );

      // Border
      canvas.drawCircle(
        pos,
        radius,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 2.5 : 1.2,
      );

      // Nummer
      final textPainter = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: TextStyle(
            color: i == 1 || i == 2
                ? Colors.black87
                : Colors.black.withValues(alpha: 0.8),
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        pos - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(_TreeOfLifePainter old) =>
      old.animValue != animValue || old.selectedSephira != selectedSephira;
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
    'color': Color(0xFF7E57C2),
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

const List<Map<String, String>> _kPaths = [
  {
    'from': 'Kether',
    'to': 'Chokmah',
    'letter': 'Aleph א',
    'tarot': 'Der Narr (0)',
    'meaning': 'Unbeschwert losgehen'
  },
  {
    'from': 'Kether',
    'to': 'Binah',
    'letter': 'Beth ב',
    'tarot': 'Der Magier (I)',
    'meaning': 'Etwas wollen und anfangen'
  },
  {
    'from': 'Kether',
    'to': 'Tiphareth',
    'letter': 'Gimel ג',
    'tarot': 'Die Hohepriesterin (II)',
    'meaning': 'Auf das Gefühl hören'
  },
  {
    'from': 'Chokmah',
    'to': 'Binah',
    'letter': 'Daleth ד',
    'tarot': 'Die Kaiserin (III)',
    'meaning': 'Wachsen lassen'
  },
  {
    'from': 'Chokmah',
    'to': 'Tiphareth',
    'letter': 'Vau ו',
    'tarot': 'Der Hierophant (V)',
    'meaning': 'Von anderen lernen'
  },
  {
    'from': 'Chokmah',
    'to': 'Chesed',
    'letter': 'Heh ה',
    'tarot': 'Der Kaiser (IV)',
    'meaning': 'Ordnung schaffen'
  },
  {
    'from': 'Binah',
    'to': 'Tiphareth',
    'letter': 'Zayin ז',
    'tarot': 'Die Liebenden (VI)',
    'meaning': 'Sich entscheiden'
  },
  {
    'from': 'Binah',
    'to': 'Geburah',
    'letter': 'Cheth ח',
    'tarot': 'Der Wagen (VII)',
    'meaning': 'Die Richtung halten'
  },
  {
    'from': 'Chesed',
    'to': 'Geburah',
    'letter': 'Teth ט',
    'tarot': 'Die Stärke (VIII)',
    'meaning': 'Innere Stärke'
  },
  {
    'from': 'Chesed',
    'to': 'Tiphareth',
    'letter': 'Yod י',
    'tarot': 'Der Eremit (IX)',
    'meaning': 'Zeit für sich'
  },
  {
    'from': 'Chesed',
    'to': 'Netzach',
    'letter': 'Kaph כ',
    'tarot': 'Das Rad des Schicksals (X)',
    'meaning': 'Auf und Ab annehmen'
  },
  {
    'from': 'Geburah',
    'to': 'Tiphareth',
    'letter': 'Lamed ל',
    'tarot': 'Die Gerechtigkeit (XI)',
    'meaning': 'Beide Seiten sehen'
  },
  {
    'from': 'Geburah',
    'to': 'Hod',
    'letter': 'Mem מ',
    'tarot': 'Der Gehängte (XII)',
    'meaning': 'Anders hinschauen'
  },
  {
    'from': 'Tiphareth',
    'to': 'Netzach',
    'letter': 'Nun נ',
    'tarot': 'Der Tod (XIII)',
    'meaning': 'Altes beenden'
  },
  {
    'from': 'Tiphareth',
    'to': 'Hod',
    'letter': 'Samekh ס',
    'tarot': 'Die Mäßigkeit (XIV)',
    'meaning': 'Das rechte Maß'
  },
  {
    'from': 'Tiphareth',
    'to': 'Yesod',
    'letter': 'Ayin ע',
    'tarot': 'Der Teufel (XV)',
    'meaning': 'Bindungen lösen'
  },
  {
    'from': 'Netzach',
    'to': 'Hod',
    'letter': 'Peh פ',
    'tarot': 'Der Turm (XVI)',
    'meaning': 'Plötzlicher Wandel'
  },
  {
    'from': 'Netzach',
    'to': 'Yesod',
    'letter': 'Tzaddi צ',
    'tarot': 'Der Stern (XVII)',
    'meaning': 'Hoffnung, Erneuerung'
  },
  {
    'from': 'Hod',
    'to': 'Yesod',
    'letter': 'Qoph ק',
    'tarot': 'Der Mond (XVIII)',
    'meaning': 'Träume und Zweifel'
  },
  {
    'from': 'Netzach',
    'to': 'Malkuth',
    'letter': 'Resh ר',
    'tarot': 'Die Sonne (XIX)',
    'meaning': 'Freude und Klarheit'
  },
  {
    'from': 'Hod',
    'to': 'Malkuth',
    'letter': 'Shin ש',
    'tarot': 'Das Gericht (XX)',
    'meaning': 'Neu anfangen'
  },
  {
    'from': 'Yesod',
    'to': 'Malkuth',
    'letter': 'Tav ת',
    'tarot': 'Die Welt (XXI)',
    'meaning': 'Etwas ist fertig'
  },
];
