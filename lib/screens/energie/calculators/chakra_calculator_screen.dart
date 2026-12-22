import 'package:weltenbibliothek/config/meldungsfarben.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_turntable.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import '../../../data/long_texts.dart';
import '../../../models/energie_profile.dart';
import '../../../services/chakra_verlauf.dart';
import '../../../services/storage_service.dart';
import '../../../services/spirit_calculations/chakra_engine.dart';
import '../../../services/spirit_self.dart';
import '../../../widgets/energie/rechenweg_box.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../chakra_history_screen.dart';
import '../chakra_scan_screen.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/restriction_gate.dart';

/// 🌈 CHAKRA-RECHNER SCREEN
class ChakraCalculatorScreen extends StatefulWidget {
  const ChakraCalculatorScreen({super.key, this.initialTab = 0});

  /// 0 Werte, 1 Balance, 2 Verlauf, 3 Alle 7, 4 Tagebuch.
  final int initialTab;

  @override
  State<ChakraCalculatorScreen> createState() => _ChakraCalculatorScreenState();
}

class _ChakraCalculatorScreenState extends State<ChakraCalculatorScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  EnergieProfile? _profile;
  bool _isLoading = true;

  Map<int, int> get _chakraScores => _scan?.scores ?? const {};

  /// Letzter echter Scan. Ohne Scan gibt es keine Werte.
  ChakraScan? _scan;
  int _overallBalance = 0;

  /// How even the own points are, in words. Replaces the old number.
  ChakraGleichmass? get _gleich =>
      _scan == null ? null : ChakraEngine.gleichmass(_scan!.scores);

  /// Scans, daily values and journal together, newest first.
  List<ChakraVerlaufEintrag> _verlauf = const [];

  // Tagebuch-State
  List<Map<String, dynamic>> _journalEntries = [];
  final TextEditingController _noteController = TextEditingController();

  // 🚀 BALANCE TRACKER STATE (v44.1.0)
  Map<String, dynamic>? _todayScores;
  List<Map<String, dynamic>> _scoreHistory = [];
  bool _isLoadingTracker = false;

  // Cinematic animation controllers
  late AnimationController _bgCtrl;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
        length: 5,
        vsync: this,
        initialIndex: widget.initialTab.clamp(0, 4)); // 5 Tabs
    _loadProfile();
    _loadJournalEntries();
    _loadBalanceTracker();

    _bgCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _noteController.dispose();
    _bgCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await StorageService().loadEnergieProfile();
      final scan = await loadLatestChakraScan();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _scan = scan;
        _overallBalance = scan == null
            ? 0
            : ChakraEngine.calculateOverallBalance(scan.scores);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _openScan() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const ChakraScanScreen()),
    );
    if (mounted) await _loadProfile();
  }

  /// Steht überall, wo ohne Scan keine Werte da sind.
  Widget _buildScanHint() => WBPanel(
        world: WBWorld.energie,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hier stehen deine eigenen Werte, sobald du den Chakra-Scan '
              'gemacht hast. Du beantwortest dafür ein paar kurze Fragen.',
              style: TextStyle(
                  color: Color(0xFFF3ECE0), fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _openScan,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Chakra-Scan starten'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9E38FF),
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 48),
              ),
            ),
          ],
        ),
      );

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
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Zurück',
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Deine Chakren im Blick',
          style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 0),
        ),
      ),
      body: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (context, child) {
          return Stack(
            children: [
              // Dark base
              const Positioned.fill(
                  child: WBAppBarWall(world: WBWorld.energie)),
              // Ambient Orb 1 — Pink oben rechts
              Positioned(
                top: -60 + _bgCtrl.value * 40,
                right: -80 + _bgCtrl.value * 30,
                child: const _CineOrb(
                  color: Color(0xFF9E38FF),
                  size: 300,
                  opacity: 0.15,
                ),
              ),
              // Ambient Orb 2 — Lila unten links
              Positioned(
                bottom: -80 + (1 - _bgCtrl.value) * 50,
                left: -60 + (1 - _bgCtrl.value) * 30,
                child: const _CineOrb(
                  color: Color(0xFF9E38FF),
                  size: 280,
                  opacity: 0.14,
                ),
              ),
              // Ambient Orb 3 — Indigo Mitte
              Positioned(
                top: 350 + _bgCtrl.value * 60,
                right: 40,
                child: const _CineOrb(
                  color: Color(0xFF3F54CB),
                  size: 180,
                  opacity: 0.10,
                ),
              ),
              // Main content
              SafeArea(
                child: _isLoading
                    ? const WBLoading(world: WBWorld.energie)
                    : Column(
                        children: [
                          _buildChakraWheelHeader(),
                          _buildProfileHeader(),
                          _buildTabBar(),
                          Expanded(
                            child: TabBarView(
                              controller: _tabController,
                              children: [
                                _buildChakraScoresTab(),
                                _buildBalanceTab(),
                                _buildBalanceTrackerTab(),
                                _buildAllChakrasTab(),
                                _buildJournalTab(),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Körper mit den sieben Chakren, dreht sich langsam.
  Widget _buildChakraWheelHeader() {
    return const SizedBox(
      height: 200,
      child: Center(
        child: WBTurntable(
          atlas: 'assets/models/turntables/chakra_body.webp',
          frames: 36,
          columns: 6,
          size: 200,
          secondsPerTurn: 30,
          semanticLabel: 'Körper mit den sieben Chakren',
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: WBCoinDecoration(Color(0xFF9E38FF)),
            child: const Icon(Icons.spa, color: WBCoinDecoration.ink, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PlainText(
                  _profile == null
                      ? 'Deine Chakren'
                      : '${_profile!.firstName} ${_profile!.lastName}',
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                if (_gleich != null)
                  Text(
                    'Deine Chakren sind ${_gleich!.wort}',
                    style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.6)),
                  ),
                Text(
                  _scan == null
                      ? 'Noch kein Scan gemacht'
                      : _scan!.at == null
                          ? 'Aus deinem letzten Chakra-Scan'
                          : 'Aus deinem Chakra-Scan vom ${_formatFullDate(_scan!.at!)}. Das ist deine Einschätzung, keine Messung.',
                  style: TextStyle(
                      fontSize: 14, color: Colors.white.withValues(alpha: 0.6)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicator: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: const LinearGradient(
              colors: [Color(0xFF9E38FF), Color(0xFF9E38FF)]),
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white.withValues(alpha: 0.45),
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        tabs: const [
          Tab(text: 'Werte'),
          Tab(text: 'Balance'),
          Tab(text: 'Verlauf'),
          Tab(text: 'Alle 7'),
          Tab(text: 'Tagebuch'),
        ],
      ),
    );
  }

  Widget _buildChakraScoresTab() {
    final scan = _scan;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        if (scan == null)
          _buildScanHint()
        else ...[
          RechenwegBox(
            tool: 'Chakren',
            ueberlieferung: 'chakren',
            accent: const Color(0xFFBB85FF),
            schritte: [
              RechenSchritt('Braucht am meisten Pflege', scan.help.name,
                  rechnung: 'Deine Antworten im Chakra-Scan ergeben für '
                      'jedes Chakra 0 bis 100 Punkte. Am wenigsten hat '
                      '${scan.help.name} mit ${scan.scores[scan.weakest]} '
                      'Punkten.'),
              RechenSchritt('Am stärksten', ChakraHelp(scan.strongest).name,
                  rechnung: '${scan.scores[scan.strongest]} Punkte.'),
            ],
          ),
          SpiritForYou(
            meaning: scan.meaning,
            today: scan.help.today,
            question: scan.help.question,
            source: 'Chakren',
            tool: scan.help.tool,
          ),
        ],
        const SizedBox(height: 16),
        ..._chakraScores.entries.map((entry) {
          final chakra = ChakraEngine.getAllChakras()[entry.key];
          if (chakra == null) return const SizedBox();

          final chakraColor = chakra['color'] as Color;
          final score = entry.value;

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: chakraColor.withValues(alpha: 0.45),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: chakraColor.withValues(alpha: 0.10),
                  blurRadius: 16,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Chakra-Nummer mit Glow
                    Container(
                      width: 50,
                      height: 50,
                      decoration: WBCoinDecoration(chakraColor),
                      child: Center(
                        child: Text(
                          '${entry.key}',
                          style: const TextStyle(
                            color: WBCoinDecoration.ink,
                            fontSize: 20,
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
                            chakra['name'] as String,
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                          Text(
                            chakra['sanskritName'] as String,
                            style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withValues(alpha: 0.6)),
                          ),
                        ],
                      ),
                    ),
                    // Score mit Farbe des Chakras
                    Text(
                      '$score',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: chakraColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Gradient-Balken mit Glow-Punkt am Ende
                LayoutBuilder(builder: (context, constraints) {
                  final barWidth = constraints.maxWidth;
                  final fillWidth = barWidth * score / 100;
                  return Stack(
                    children: [
                      // Hintergrund-Track
                      Container(
                        height: 8,
                        decoration: WBBoxDecoration(
                          world: WBWorld.energie,
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      // Gradient-Fill
                      Container(
                        height: 8,
                        width: fillWidth,
                        decoration: WBBoxDecoration(
                          world: WBWorld.energie,
                          gradient: LinearGradient(
                            colors: [
                              chakraColor.withValues(alpha: 0.6),
                              chakraColor,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: [
                            BoxShadow(
                              color: chakraColor.withValues(alpha: 0.5),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                      // Glow-Punkt am Ende
                      if (fillWidth > 8)
                        Positioned(
                          left: fillWidth - 8,
                          top: -2,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: chakraColor.withValues(alpha: 0.8),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                }),
                const SizedBox(height: 12),
                Text(
                  '${chakra['theme']}',
                  style: TextStyle(
                      fontSize: 14, color: Colors.white.withValues(alpha: 0.7)),
                ),
                const SizedBox(height: 6),
                Text(
                  'Mantra: ${chakra['mantra']} · ${chakra['frequency']} Hz',
                  style: TextStyle(
                      fontSize: 14, color: chakraColor.withValues(alpha: 0.85)),
                ),
              ],
            ),
          );
        }),
      ]),
    );
  }

  List<String> _recommendations(ChakraScan scan) {
    final all = ChakraEngine.getAllChakras();
    final strong = all[scan.strongest]!;
    final weak = all[scan.weakest]!;
    final mantra = scan.help.mantra;
    return [
      'Am stärksten, ${strong['name']}: ${strong['balanced']} '
          '${chakraStories[strong['name']] ?? ''}',
      if (scan.weakest != scan.strongest)
        'Am schwächsten, ${weak['name']}: ${weak['blocked']}',
      mantra == null
          ? 'Für das ${weak['name']}: Stille statt Mantra'
          : 'Mantra für das ${weak['name']}: $mantra',
      'Satz für das ${weak['name']}: ${weak['affirmation']}',
    ];
  }

  Widget _buildBalanceTab() {
    final scan = _scan;
    if (scan == null) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: _buildScanHint(),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: const Color(0xFF9E38FF).withValues(alpha: 0.45)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF9E38FF).withValues(alpha: 0.12),
                  blurRadius: 20,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Alles zusammen',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFBB85FF),
                      letterSpacing: 0),
                ),
                const SizedBox(height: 16),
                Text(
                  _gleich == null
                      ? 'Noch keine Werte'
                      : 'Deine Chakren sind ${_gleich!.wort}',
                  style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                if (_gleich case final g?) ...[
                  const SizedBox(height: 10),
                  Text(
                    g.abstand == 0
                        ? 'Alle sieben haben bei dir ${g.hoch} von 100 Punkten.'
                        : 'Am stärksten ist dein ${ChakraHelp(g.staerkstes).name} '
                            'mit ${g.hoch} Punkten, am schwächsten dein '
                            '${ChakraHelp(g.schwaechstes).name} mit ${g.tief}. '
                            'Dazwischen liegen ${g.abstand} Punkte.',
                    style: TextStyle(
                        fontSize: 16,
                        height: 1.45,
                        color: Colors.white.withValues(alpha: 0.85)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ChakraGleichmass.regel,
                    style: TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: Colors.white.withValues(alpha: 0.6)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Das kannst du tun',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFBB85FF),
                      letterSpacing: 0),
                ),
                const SizedBox(height: 16),
                ..._recommendations(scan).map((rec) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle,
                              color: Color(0xFF4CAF50), size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              rec,
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withValues(alpha: 0.65)),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllChakrasTab() {
    final allChakras = ChakraEngine.getAllChakras();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Alle 7 Chakren',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFFBB85FF),
                letterSpacing: 0),
          ),
          const SizedBox(height: 16),
          ...allChakras.entries.map((entry) {
            final chakra = entry.value;
            final chakraColor = chakra['color'] as Color;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: chakraColor.withValues(alpha: 0.45), width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: WBCoinDecoration(chakraColor),
                        child: Center(
                          child: Text(
                            '${entry.key}',
                            style: const TextStyle(
                                color: WBCoinDecoration.ink,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              chakra['name'] as String,
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                            Text(
                              chakra['sanskritName'] as String,
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withValues(alpha: 0.6)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('${chakra['location']}',
                      style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.65))),
                  Text('${chakra['theme']}',
                      style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.65))),
                  Text('${chakra['affirmation']}',
                      style: TextStyle(
                          fontSize: 14,
                          color: chakraColor.withValues(alpha: 0.85),
                          fontStyle: FontStyle.italic)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // 🆕 CHAKRA-TAGEBUCH TAB
  Widget _buildJournalTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildSectionHeader(
            'Chakra-Tagebuch',
            'So ging es dir in den letzten 30 Tagen',
            Icons.book,
          ),
          const SizedBox(height: 20),

          // Neuen Eintrag hinzufügen
          _buildAddEntryCard(),
          const SizedBox(height: 24),

          // Fortschritts-Grafik
          if (_journalEntries.isNotEmpty) ...[
            _buildProgressChart(),
            const SizedBox(height: 24),
          ],

          // Tagebuch-Einträge
          _buildSectionHeader(
            'Deine Einträge',
            '${_journalEntries.length} Einträge',
            Icons.list,
          ),
          const SizedBox(height: 16),

          if (_journalEntries.isEmpty)
            _buildEmptyJournalState()
          else
            ..._journalEntries.map((entry) => _buildJournalEntry(entry)),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            gradient: const LinearGradient(
              colors: [Color(0xFF9E38FF), Color(0xFF9E38FF)],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAddEntryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Color(0xFF9E38FF).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Neuer Eintrag',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 16),

          // Chakra-Scores für heute
          const Text(
            'Wie fühlst du dich heute?',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 12),

          // Schnell-Bewertung für jedes Chakra
          ...ChakraEngine.getAllChakras()
              .entries
              .map((e) => _buildChakraQuickRating(e.key, e.value)),

          const SizedBox(height: 16),

          // Notiz-Feld
          TextField(
            controller: _noteController,
            maxLines: 3,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Was ist dir heute aufgefallen?',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
              filled: true,
              fillColor: Colors.black.withValues(alpha: 0.25),
              border: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Speichern-Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saveJournalEntry,
              icon: const Icon(Icons.save),
              label: const Text('Eintrag speichern'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9E38FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: WBSlabShape(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Pro Chakra ein eigener Wert (0..5). Vorbelegt aus _chakraScores beim
  // Tab-Open, überschreibt diese beim Speichern.
  Map<int, int> _tempRatings = {};

  Widget _buildChakraQuickRating(int chakraIndex, Map<String, dynamic> chakra) {
    final chakraColor = chakra['color'] as Color;
    // Aktueller Wert: erst gewählter Wert, sonst letzter Scan, sonst 0
    final percent =
        _tempRatings[chakraIndex] ?? _chakraScores[chakraIndex] ?? 0;
    final current = (percent / 20).round(); // fünf Sterne = 100 %
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration:
                BoxDecoration(color: chakraColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              chakra['name'] as String,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
          // Rating-Stars: Tap = setze auf X. Tap auf bereits aktiven X = X−1
          // (Toggle für Korrektur ohne langes Drücken).
          ...List.generate(5, (index) {
            final filled = index < current;
            final isLastFilled = index == current - 1;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() {
                  final next = isLastFilled ? index : index + 1;
                  _tempRatings[chakraIndex] = next * 20;
                });
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 2, vertical: 11),
                child: Icon(
                  filled ? Icons.star : Icons.star_border,
                  color: filled
                      ? chakraColor
                      : chakraColor.withValues(alpha: 0.35),
                  size: 22,
                  shadows: filled
                      ? [
                          Shadow(
                              color: chakraColor.withValues(alpha: 0.6),
                              blurRadius: 6)
                        ]
                      : null,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyJournalState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.auto_stories,
            size: 64,
            color: Color(0xFF9E38FF).withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'Noch keine Einträge',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Vergib oben Sterne oder schreib einen Satz.',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6), fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProgressChart() {
    // Letzten 7 Tage Durchschnitts-Balance
    final last7Days = _journalEntries
        .where((e) => ChakraEngine.gleichmassAus(e['chakraScores']) != null)
        .take(7)
        .toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: const Color(0xFF9E38FF).withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Abstand stark zu schwach (letzte 7 Einträge)',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 20),

          // Einfache Balken-Grafik
          SizedBox(
            height: 150,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: last7Days.reversed.map((entry) {
                // Real gap between the strongest and the weakest chakra.
                final g = ChakraEngine.gleichmassAus(entry['chakraScores'])!;
                final height = (g.abstand / 100) * 120 + 4;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '${g.abstand}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 30,
                      height: height,
                      decoration: WBBoxDecoration(
                        world: WBWorld.energie,
                        gradient: const LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Color(0xFF9E38FF),
                            Color(0xFF9E38FF),
                            Color(0xFFFFEB3B),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color:
                                const Color(0xFF9E38FF).withValues(alpha: 0.3),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatShortDate(entry['date'] as DateTime),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJournalEntry(Map<String, dynamic> entry) {
    final date = entry['date'] as DateTime;
    final gleich = ChakraEngine.gleichmassAus(entry['chakraScores']);
    final note = entry['note'] as String? ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFF9E38FF).withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF9E38FF), Color(0xFF9E38FF)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _formatFullDate(date),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              if (gleich != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: _gleichFarbe(gleich).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: _gleichFarbe(gleich).withValues(alpha: 0.6)),
                  ),
                  child: Text(
                    gleich.wort,
                    style: TextStyle(
                      color: _gleichFarbe(gleich),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 12),
            PlainText(
              note,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Hilfsmethoden
  Future<void> _loadJournalEntries() async {
    // Lade Einträge aus SharedPreferences oder lokaler Datenbank
    final storage = StorageService();
    final entries = await storage.getChakraJournalEntries();
    for (final entry in entries) {
      final raw = entry['date'];
      entry['date'] =
          raw is DateTime ? raw : DateTime.tryParse('$raw') ?? DateTime.now();
    }
    entries.sort(
        (a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));
    if (!mounted) return;
    setState(() {
      _journalEntries = entries;
    });
  }

  void _saveJournalEntry() {
    // Stern-Ratings überschreiben Scan-Werte für diesen Eintrag (User-Input
    // ist aktueller). Fehlende Ratings → Scan-Wert behalten.
    final mergedScores = {..._chakraScores, ..._tempRatings};
    if (mergedScores.isEmpty && _noteController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Vergib zuerst Sterne oder schreib eine Notiz.'),
      ));
      return;
    }

    final now = DateTime.now();
    final newEntry = <String, dynamic>{
      'date': now,
      'balance': mergedScores.isEmpty
          ? null
          : ChakraEngine.calculateOverallBalance(mergedScores),
      'note': _noteController.text,
      'chakraScores': mergedScores.map((k, v) => MapEntry(k.toString(), v)),
    };

    setState(() {
      _journalEntries.insert(0, newEntry);
      _noteController.clear();
      _tempRatings = {};
    });

    // Speichere in SharedPreferences
    StorageService()
        .saveChakraJournalEntry({...newEntry, 'date': now.toIso8601String()});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Eintrag gespeichert'),
        backgroundColor: meldungErfolg,
      ),
    );
  }

  String _formatShortDate(DateTime date) {
    return '${date.day}.${date.month}';
  }

  String _formatFullDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mär',
      'Apr',
      'Mai',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Okt',
      'Nov',
      'Dez'
    ];
    return '${date.day}. ${months[date.month - 1]} ${date.year}';
  }

  /// Calm colours: uneven is no failure, only a hint.
  Color _gleichFarbe(ChakraGleichmass? g) => switch (g?.stufe) {
        0 => const Color(0xFF7FD3A0),
        1 => const Color(0xFFB9E08A),
        2 => const Color(0xFFF2C46D),
        3 => const Color(0xFFF0A070),
        _ => Colors.white60,
      };

  Color _getChakraColor(int chakraNumber) {
    const colors = {
      1: Color(0xFFE74C3C), // Rot - Wurzel
      2: Color(0xFFE67E22), // Orange - Sakral
      3: Color(0xFFF39C12), // Gelb - Solarplexus
      4: Color(0xFF27AE60), // Grün - Herz
      5: Color(0xFF3498DB), // Blau - Hals
      6: Color(0xFF8E44AD), // Indigo - Stirn
      7: Color(0xFFAC5DCC), // Violett - Krone
    };
    return colors[chakraNumber] ?? const Color(0xFFAD22C5);
  }

  // ════════════════════════════════════════════════════════════════
  // 🚀 BALANCE TRACKER METHODS (v44.1.0)
  // ════════════════════════════════════════════════════════════════

  /// Balance Tracker Daten laden
  Future<void> _loadBalanceTracker() async {
    setState(() => _isLoadingTracker = true);

    try {
      // Lade heutige Scores
      _todayScores = StorageService().getChakraDailyScores(DateTime.now());

      // Lade History (letzte 30 Tage)
      _scoreHistory = StorageService().getChakraHistory(30);
      _verlauf = await chakraVerlaufLaden();

      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fehler beim Laden. Bitte erneut versuchen.'),
            backgroundColor: meldungFehler,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingTracker = false);
    }
  }

  /// Heutige Chakra Scores speichern
  Future<void> _saveTodayScores(Map<int, int> scores) async {
    final today = DateTime.now();
    final dateStr = today.toIso8601String().split('T')[0];

    final scoresData = {
      'date': dateStr,
      'scores': scores.map((key, value) => MapEntry(key.toString(), value)),
      'overallBalance': _overallBalance,
      'timestamp': DateTime.now().toIso8601String(),
    };

    await StorageService().saveChakraDailyScores(scoresData);
    await _loadBalanceTracker();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Werte gespeichert'),
          backgroundColor: meldungErfolg,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  /// Balance Tracker Tab bauen
  Widget _buildBalanceTrackerTab() {
    if (_isLoadingTracker) {
      return const WBLoading(world: WBWorld.energie);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF9E38FF).withValues(alpha: 0.5),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.trending_up, color: Color(0xFF9E38FF), size: 32),
                    SizedBox(width: 12),
                    Text(
                      'Dein Verlauf',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF9E38FF),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Speichere jeden Tag deine Werte und sieh, was sich ändert.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 16),

                // Heutige Balance
                if (_todayScores != null) ...[
                  const Text(
                    'Heute',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF9E38FF),
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ChakraEngine.gleichmassAus(_todayScores!['scores'])?.wort ??
                        'gespeichert',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: _gleichFarbe(
                          ChakraEngine.gleichmassAus(_todayScores!['scores'])),
                    ),
                  ),
                ] else ...[
                  const Text(
                    'Heute noch nichts gespeichert',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white60,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _scan == null
                        ? _openScan
                        : () => _saveTodayScores(_chakraScores),
                    icon: const Icon(Icons.check_circle),
                    label: Text(_scan == null
                        ? 'Chakra-Scan starten'
                        : 'Heutige Werte speichern'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9E38FF),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          // One list: scans, daily values and journal.
          const Text(
            'Alles zusammen',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Hier stehen deine Chakra-Scans, deine gespeicherten Tageswerte '
            'und deine Tagebuch-Einträge in einer Liste, das Neueste oben.',
            style: TextStyle(
                fontSize: 14, color: Colors.white.withValues(alpha: 0.7)),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFBB85FF),
                  minimumSize: const Size(0, 44)),
              icon: const Icon(Icons.compare_arrows, size: 20),
              label: const Text('Scans im Einzelnen vergleichen'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                    builder: (_) => const ChakraHistoryScreen()),
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (_verlauf.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
              ),
              child: const Center(
                child: Text(
                  'Noch kein Verlauf.\nMach einen Scan oder speichere deine '
                  'Werte.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white60),
                ),
              ),
            )
          else
            ..._verlauf.take(60).map(_buildHistoryCard),

          const SizedBox(height: 24),

          // Stats Overview
          if (_scoreHistory.isNotEmpty) ...[
            const Text(
              'Auf einen Blick',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            _buildStatsOverview(),
          ],
        ],
      ),
    );
  }

  /// History Card
  Widget _buildHistoryCard(ChakraVerlaufEintrag entry) {
    final date = entry.am;
    final gleich = entry.gleichmass;
    final farbe = _gleichFarbe(gleich);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: farbe.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                color: farbe,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${_formatFullDate(date)} · ${entry.quelle.label}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: farbe,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (gleich != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: farbe.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: farbe,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    gleich.wort,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: farbe,
                    ),
                  ),
                ),
            ],
          ),
          if (entry.notiz.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(entry.notiz,
                style: TextStyle(
                    fontSize: 14, color: Colors.white.withValues(alpha: 0.8))),
          ],
          if (entry.werte.isNotEmpty) const SizedBox(height: 12),

          // Chakra Scores Mini-Viz
          if (entry.werte.isNotEmpty)
            Row(
              children: List.generate(7, (index) {
                final chakraNum = index + 1;
                final score = entry.werte[chakraNum] ?? 0;
                final color = _getChakraColor(chakraNum);

                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      children: [
                        Container(
                          height: 40,
                          decoration: WBBoxDecoration(
                            world: WBWorld.energie,
                            gradient: LinearGradient(
                              colors: [
                                color,
                                color.withValues(alpha: 0.5),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Center(
                            child: Text(
                              score.toString(),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          chakraNum.toString(),
                          style: TextStyle(
                            fontSize: 12,
                            color: color.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }

  /// Stats Overview
  Widget _buildStatsOverview() {
    if (_scoreHistory.isEmpty) return const SizedBox();

    // Berechne Stats
    // Real numbers only: the gap between strongest and weakest per day.
    final abstaende = [
      for (final e in _scoreHistory)
        if (ChakraEngine.gleichmassAus(e['scores']) case final g?) g.abstand,
    ];
    final totalDays = _scoreHistory.length;
    if (abstaende.isEmpty) return const SizedBox();
    final kleinster = abstaende.reduce((a, b) => a < b ? a : b);
    final groesster = abstaende.reduce((a, b) => a > b ? a : b);
    final schnitt = abstaende.reduce((a, b) => a + b) ~/ abstaende.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: const Color(0xFF9E38FF).withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _buildStatItem(
                  'Abstand im Schnitt', '$schnitt Punkte', Icons.analytics),
              _buildStatItem(
                  'Größter Abstand', '$groesster Punkte', Icons.arrow_upward),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatItem('Kleinster Abstand', '$kleinster Punkte',
                  Icons.arrow_downward),
              _buildStatItem('Tage erfasst', totalDays.toString(), Icons.event),
            ],
          ),
        ],
      ),
    );
  }

  /// Stat Item
  Widget _buildStatItem(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(12),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF9E38FF), size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Cinematic Orb Widget ─────────────────────────────────────────────────────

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
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      );
}
