import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/hermetic_laws.dart';
import '../../../models/energie_profile.dart';
import '../../../services/spirit_calculations/numerology_engine.dart';
import '../../../services/storage_service.dart';
import 'lernreihen_index_screen.dart';
import '../../../widgets/energie/rechenweg_box.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/restriction_gate.dart';

/// ✨ Hermetischer Rechner – Die 7 Gesetze des Hermes Trismegistos (Kybalion)
/// Cinema-Stil mit Metatron's Cube / Flower of Life Animation
class HermeticCalculatorScreen extends StatefulWidget {
  const HermeticCalculatorScreen({super.key});

  @override
  State<HermeticCalculatorScreen> createState() =>
      _HermeticCalculatorScreenState();
}

class _HermeticCalculatorScreenState extends State<HermeticCalculatorScreen>
    with TickerProviderStateMixin {
  late final AnimationController _geoCtrl;
  late final AnimationController _glowCtrl;
  late final AnimationController _breathCtrl;
  late final TabController _tabCtrl;

  // Meditation Timer
  bool _meditationRunning = false;
  final int _meditationSeconds = 300; // 5 Minuten
  int _meditationElapsed = 0;

  @override
  void initState() {
    super.initState();
    _geoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _breathCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _tabCtrl = TabController(length: 5, vsync: this);
    _loadDone();
    _loadProfile();
  }

  EnergieProfile? _profil;

  Future<void> _loadProfile() async {
    try {
      final p = (await StorageService().loadEnergieProfile())?.forCalculation;
      if (mounted) setState(() => _profil = p);
    } catch (_) {
      // No profile: the screen falls back to the law of the calendar day.
    }
  }

  /// Personal law: the personal day (1 to 9) counted through the seven laws.
  /// Day 8 and 9 start again at law 1 and 2. This order is the app's own
  /// choice, the Kybalion gives no such rule.
  HermeticLaw _gesetzFuer(DateTime geburt, DateTime heute) {
    final tag = NumerologyEngine.calculatePersonalDay(geburt, heute);
    return hermeticLaws[(tag - 1) % hermeticLaws.length];
  }

  @override
  void dispose() {
    _geoCtrl.dispose();
    _glowCtrl.dispose();
    _breathCtrl.dispose();
    _tabCtrl.dispose();
    super.dispose();
  }

  /// Old key: only the last day. Still written, so older versions keep
  /// working, and read once to seed the history.
  static const _doneKey = 'hermetic_law_done';
  static const _verlaufKey = 'hermetic_law_done_verlauf_v1';
  String? _doneOn;
  List<String> _verlauf = [];

  String get _today => DateTime.now().toIso8601String().substring(0, 10);

  Future<void> _loadDone() async {
    final prefs = await SharedPreferences.getInstance();
    final alt = prefs.getString(_doneKey);
    final verlauf = {
      ...?prefs.getStringList(_verlaufKey),
      if (alt != null) alt,
    }.toList()
      ..sort((a, b) => b.compareTo(a));
    if (mounted) {
      setState(() {
        _doneOn = alt;
        _verlauf = verlauf;
      });
    }
  }

  Future<void> _toggleDone(bool done) async {
    final verlauf = {..._verlauf}..remove(_today);
    if (done) verlauf.add(_today);
    final liste = verlauf.toList()..sort((a, b) => b.compareTo(a));
    setState(() {
      _doneOn = done ? _today : null;
      _verlauf = liste;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      done
          ? await prefs.setString(_doneKey, _today)
          : await prefs.remove(_doneKey);
      // Keep one year at most.
      await prefs.setStringList(_verlaufKey, liste.take(366).toList());
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Konnte nicht gespeichert werden. Versuch es noch einmal.')));
    }
  }

  /// Done days among the last seven, today included.
  int get _letzteSieben {
    final heute = DateTime.now();
    var n = 0;
    for (var i = 0; i < 7; i++) {
      final d = DateTime(heute.year, heute.month, heute.day - i)
          .toIso8601String()
          .substring(0, 10);
      if (_verlauf.contains(d)) n++;
    }
    return n;
  }

  String _deutsch(String iso) {
    final d = DateTime.tryParse(iso);
    return d == null ? iso : '${d.day}.${d.month}.${d.year}';
  }

  void _toggleMeditation() {
    setState(() => _meditationRunning = !_meditationRunning);
    if (_meditationRunning) _runMeditationTimer();
  }

  Future<void> _runMeditationTimer() async {
    while (_meditationRunning &&
        _meditationElapsed < _meditationSeconds &&
        mounted) {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted || !_meditationRunning) break;
      setState(() => _meditationElapsed++);
      if (_meditationElapsed >= _meditationSeconds) {
        setState(() {
          _meditationRunning = false;
          _meditationElapsed = 0;
        });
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
            expandedHeight: 300,
            pinned: true,
            leading: IconButton(
              tooltip: 'Zurück',
              icon: const Icon(Icons.arrow_back, color: Colors.white70),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _buildAnimatedHeader(),
            ),
            title: const Text(
              'Hermetische Gesetze',
              style: TextStyle(
                color: Color(0xFFBB85FF),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              indicatorColor: const Color(0xFFBB85FF),
              labelColor: const Color(0xFFBB85FF),
              unselectedLabelColor: Colors.white38,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: const [
                Tab(text: 'Heute'),
                Tab(text: 'Die 7 Gesetze'),
                Tab(text: 'Alchemie'),
                Tab(text: 'Meditation'),
                Tab(text: 'Axiome'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _buildTodayTab(),
            _buildLawsTab(),
            _buildAlchemyTab(),
            _buildMeditationTab(),
            _buildAxiomsTab(),
          ],
        ),
      ),
    );
  }

  // ── Kopf: Messingrad auf Schiefer ─────────────────────────────────────────

  Widget _buildAnimatedHeader() => WBBrassWheel(
        turn: _geoCtrl,
        padding: EdgeInsets.fromLTRB(
            0, MediaQuery.paddingOf(context).top + 52, 0, 58),
        centre: Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: const WBCoinDecoration(Color(0xFF8552CB)),
          child: const Text(
            '∞',
            style: TextStyle(fontSize: 34, color: WBCoinDecoration.ink),
          ),
        ),
      );

  Widget _buildTodayTab() {
    final now = DateTime.now();
    final profil = _profil;
    final law = profil == null
        ? hermeticLawOfTheDay(now)
        : _gesetzFuer(profil.birthDate, now);
    const text = TextStyle(color: Colors.white70, fontSize: 16, height: 1.5);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      children: [
        WBPanel(
          world: WBWorld.energie,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  profil == null
                      ? 'Gesetz des Tages'
                      : 'Dein Gesetz für heute',
                  style:
                      const TextStyle(color: Color(0xFFBB85FF), fontSize: 14)),
              const SizedBox(height: 4),
              Text(law.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(law.summary, style: text),
              const SizedBox(height: 12),
              Text(law.practice, style: text),
              if (profil == null) ...[
                const SizedBox(height: 12),
                const Text(
                    'Mit einem Geburtsdatum im Energie-Profil bekommst du hier '
                    'dein eigenes Gesetz für heute.',
                    style: TextStyle(color: Colors.white60, fontSize: 14)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Builder(builder: (_) {
          if (profil != null) {
            final tag =
                NumerologyEngine.calculatePersonalDay(profil.birthDate, now);
            final stelle = (tag - 1) % hermeticLaws.length + 1;
            return RechenwegBox(
              tool: 'Hermetik',
              ueberlieferung: 'hermetik',
              accent: const Color(0xFFBB85FF),
              schritte: [
                RechenSchritt('Dein persönlicher Tag', '$tag',
                    rechnung: persoenlicherTagWeg(profil.birthDate, now)),
                RechenSchritt('Dein Gesetz', law.name,
                    rechnung: tag <= hermeticLaws.length
                        ? 'Die sieben Gesetze werden der Reihe nach '
                            'gezählt. Tag $tag ist Gesetz $stelle.'
                        : 'Es gibt sieben Gesetze. Nach dem siebten geht '
                            'es wieder von vorn los: Tag $tag ist Gesetz '
                            '$stelle.',
                    merken: false),
                const RechenSchritt('Woher die Zuordnung kommt',
                    'Regel dieser App',
                    rechnung: 'Das Kybalion von 1908 nennt die sieben '
                        'Gesetze, aber keine Rechnung, welches an welchem '
                        'Tag gilt. Diese Zählung über den persönlichen Tag '
                        'der Numerologie hat die App festgelegt.',
                    merken: false),
              ],
            );
          }
          final days = DateTime.utc(now.year, now.month, now.day)
              .difference(DateTime.utc(2024))
              .inDays;
          return RechenwegBox(
            tool: 'Hermetik',
            ueberlieferung: 'hermetik',
            accent: const Color(0xFFBB85FF),
            schritte: [
              RechenSchritt('Gesetz des Tages', law.name,
                  rechnung: 'Seit dem 1. Januar 2024 sind $days Tage '
                      'vergangen. $days geteilt durch '
                      '${hermeticLaws.length} ergibt Rest '
                      '${days % hermeticLaws.length}. Das ist das Gesetz an '
                      'Stelle ${days % hermeticLaws.length + 1}. So kommt '
                      'jedes Gesetz der Reihe nach dran.',
                  merken: false),
            ],
          );
        }),
        SpiritForYou(
          meaning: law.plain,
          today: law.taskFor('in deinem Alltag'),
          question: law.question,
          source: 'Hermetik',
          tool: 'Reality-Check',
          toolLabel: 'Auf meine Lage anwenden',
        ),
        const SizedBox(height: 12),
        WBPanel(
          world: WBWorld.energie,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CheckboxListTile(
                value: _doneOn == _today,
                onChanged: (v) => _toggleDone(v ?? false),
                title: const Text('Aufgabe heute erledigt',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
              if (_verlauf.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Text(
                    'In den letzten 7 Tagen: $_letzteSieben von 7 erledigt. '
                    'Zuletzt: ${_verlauf.take(5).map(_deutsch).join(', ')}.',
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 14, height: 1.4),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: () async {
            // The hermetic series directly; the list of all series if it
            // is missing.
            final offen = await oeffneLernreihe(context, Lernreihe.hermetik);
            if (!offen && context.mounted) {
              await Navigator.push(
                context,
                MaterialPageRoute<void>(
                    builder: (_) => const LernreihenIndexScreen()),
              );
            }
          },
          icon: const Icon(Icons.school_rounded),
          label: const Text('Lernreihe: die 7 Gesetze Schritt für Schritt'),
        ),
      ],
    );
  }

  // ── Tab 1: Die 7 Gesetze ─────────────────────────────────────────────────

  Widget _buildLawsTab() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      itemCount: hermeticLaws.length,
      itemBuilder: (context, i) => _LawCard(
        law: hermeticLaws[i],
        glowCtrl: _glowCtrl,
      ),
    );
  }

  // ── Tab 2: Alchemie & Symbole ────────────────────────────────────────────

  Widget _buildAlchemyTab() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _kAlchemySymbols.length,
      itemBuilder: (context, i) => _AlchemyCard(symbol: _kAlchemySymbols[i]),
    );
  }

  // ── Tab 3: Hermetische Meditation ────────────────────────────────────────

  Widget _buildMeditationTab() {
    final remaining = _meditationSeconds - _meditationElapsed;
    final minutes = remaining ~/ 60;
    final seconds = remaining % 60;
    final progress = _meditationElapsed / _meditationSeconds;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Atemanimation
          AnimatedBuilder(
            animation: _breathCtrl,
            builder: (context, child) {
              final scale = 0.7 + _breathCtrl.value * 0.3;
              return SizedBox(
                height: 200,
                child: Center(
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: WBCoinDecoration(Color(0xFF8552CB)),
                      child: Center(
                        child: Text(
                          _breathCtrl.value > 0.5 ? 'Einatmen' : 'Ausatmen',
                          style: TextStyle(
                            color: WBCoinDecoration.ink,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 8),

          // Timer Display
          Text(
            '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
            style: const TextStyle(
              color: Color(0xFFBB85FF),
              fontSize: 48,
              fontWeight: FontWeight.w300,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),

          const SizedBox(height: 12),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              valueColor: const AlwaysStoppedAnimation(Color(0xFFBB85FF)),
              minHeight: 4,
            ),
          ),

          const SizedBox(height: 20),

          // Start/Stop Button
          GestureDetector(
            onTap: _toggleMeditation,
            child: Container(
              width: 140,
              height: 48,
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFFBB85FF), Color(0xFF9E38FF)],
                ),
              ),
              child: Center(
                child: Text(
                  _meditationRunning ? 'Stoppen' : 'Starten',
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Geführter Meditationstext
          Container(
            padding: const EdgeInsets.all(20),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFBB85FF).withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome,
                        color: Color(0xFFBB85FF), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Wie oben, so unten',
                      style: TextStyle(
                        color: const Color(0xFFBB85FF).withValues(alpha: 0.9),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Setz dich bequem hin. Schließ die Augen. Atme dreimal ruhig ein und aus.\n\n'
                  'Stell dir den Himmel in einer klaren Nacht vor. Über dir stehen unzählige Sterne.\n\n'
                  'Spür jetzt deinen Herzschlag. Und deinen Atem, wie er kommt und geht, wie Ebbe und Flut.\n\n'
                  'Auch du bist ein Teil dieser großen Welt. Die Stoffe in deinem Körper sind zum großen Teil einmal in Sternen entstanden.\n\n'
                  'Wie oben, so unten. Wie innen, so außen.\n\n'
                  'Bleib noch einen Moment in dieser Stille.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 14,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ── Tab 4: Axiome ────────────────────────────────────────────────────────

  Widget _buildAxiomsTab() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      itemCount: _kAxioms.length,
      itemBuilder: (context, i) {
        final axiom = _kAxioms[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFBB85FF).withValues(alpha: 0.15),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '“',
                    style: TextStyle(
                      fontSize: 60,
                      height: 0.7,
                      color: const Color(0xFFBB85FF).withValues(alpha: 0.4),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      axiom['text']!,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '— ${axiom['source']}',
                  style: TextStyle(
                    color: const Color(0xFFBB85FF).withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Sacred Geometry Painter ───────────────────────────────────────────────────

// ── Law Card Widget ───────────────────────────────────────────────────────────

class _LawCard extends StatefulWidget {
  final HermeticLaw law;
  final AnimationController glowCtrl;

  const _LawCard({required this.law, required this.glowCtrl});

  @override
  State<_LawCard> createState() => _LawCardState();
}

class _LawCardState extends State<_LawCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFFBB85FF);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        children: [
          // Header
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  // Numeral
                  Container(
                    width: 48,
                    height: 48,
                    decoration: WBCoinDecoration(color),
                    child: Center(
                      child: Text(
                        widget.law.number,
                        style: TextStyle(
                          color: WBCoinDecoration.ink,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.law.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.law.latin,
                          style: TextStyle(
                            color: wbReadable(color).withValues(alpha: 0.7),
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.white38,
                  ),
                ],
              ),
            ),
          ),

          // Zusammenfassung (immer sichtbar)
          Padding(
            padding: const EdgeInsets.fromLTRB(84, 0, 20, 16),
            child: Text(
              widget.law.summary,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),

          // Expandierter Bereich
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: _expanded
                ? Container(
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.06),
                      border: Border(
                        top: BorderSide(color: color.withValues(alpha: 0.2)),
                      ),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _infoSection(
                            'Erklärung', widget.law.explanation, color),
                        const SizedBox(height: 14),
                        _infoSection(
                            'So geht es im Alltag', widget.law.practice, color),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: WBBoxDecoration(
                            world: WBWorld.energie,
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border:
                                Border.all(color: color.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.format_quote,
                                  color:
                                      wbReadable(color).withValues(alpha: 0.7),
                                  size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  widget.law.affirmation,
                                  style: TextStyle(
                                    color: wbReadable(color)
                                        .withValues(alpha: 0.9),
                                    fontSize: 14,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _infoSection(String title, String text, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: wbReadable(color).withValues(alpha: 0.8),
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          text,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 14,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}

// ── Alchemy Card Widget ───────────────────────────────────────────────────────

class _AlchemyCard extends StatelessWidget {
  final Map<String, dynamic> symbol;

  const _AlchemyCard({required this.symbol});

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFFBB85FF);
    return Container(
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Glyph + Name
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: WBCoinDecoration(color),
                child: Center(
                  child: Text(
                    symbol['glyph'] as String,
                    style: TextStyle(
                      color: WBCoinDecoration.ink,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  symbol['name'] as String,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Element Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              symbol['element'] as String,
              style: TextStyle(color: wbReadable(color), fontSize: 12),
            ),
          ),

          const SizedBox(height: 8),

          // Bedeutung
          Expanded(
            child: Text(
              symbol['meaning'] as String,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
                height: 1.4,
              ),
              overflow: TextOverflow.fade,
            ),
          ),

          // Spirituelle Korrespondenz
          Text(
            symbol['spiritual'] as String,
            style: TextStyle(
              color: wbReadable(color).withValues(alpha: 0.7),
              fontSize: 14,
              fontStyle: FontStyle.italic,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ── Daten ─────────────────────────────────────────────────────────────────────

const List<Map<String, dynamic>> _kAlchemySymbols = [
  {
    'glyph': '🔥',
    'name': 'Feuer',
    'element': 'Eines der vier Elemente',
    'color': Color(0xFFFF5722),
    'meaning':
        'Feuer verwandelt, was es berührt. In der Alchemie steht es für den Willen.',
    'spiritual': 'Wille · Mut',
  },
  {
    'glyph': '💧',
    'name': 'Wasser',
    'element': 'Eines der vier Elemente',
    'color': Color(0xFF2196F3),
    'meaning': 'Wasser findet immer einen Weg. Es steht für Gefühle.',
    'spiritual': 'Gefühl · Reinigung',
  },
  {
    'glyph': '◼',
    'name': 'Erde',
    'element': 'Eines der vier Elemente',
    'color': Color(0xFF795548),
    'meaning':
        'Erde trägt und hält. Sie steht für den Körper und das Greifbare.',
    'spiritual': 'Körper · Halt',
  },
  {
    'glyph': '💨',
    'name': 'Luft',
    'element': 'Eines der vier Elemente',
    'color': Color(0xFF90CAF9),
    'meaning':
        'Luft ist überall und doch unsichtbar. Sie steht für Gedanken und Sprache.',
    'spiritual': 'Denken · Freiheit',
  },
  {
    'glyph': 'S',
    'name': 'Schwefel',
    'element': 'Grundstoff: die Seele',
    'color': Color(0xFFFFD54F),
    'meaning': 'Schwefel brennt leicht. Er steht für das, wofür du brennst.',
    'spiritual': 'Seele · Leidenschaft',
  },
  {
    'glyph': 'Hg',
    'name': 'Quecksilber',
    'element': 'Grundstoff: der Geist',
    'color': Color(0xFFB0BEC5),
    'meaning':
        'Ein Metall, das bei Zimmertemperatur flüssig ist. Es steht für den beweglichen Geist.',
    'spiritual': 'Geist · Beweglichkeit',
  },
  {
    'glyph': 'NaCl',
    'name': 'Salz',
    'element': 'Grundstoff: der Körper',
    'color': Color(0xFFECEFF1),
    'meaning':
        'Salz bleibt übrig, wenn das Wasser verdunstet. Es steht für das Beständige.',
    'spiritual': 'Körper · Beständigkeit',
  },
  {
    'glyph': '☉',
    'name': 'Gold',
    'element': 'Metall der Sonne',
    'color': Color(0xFFFFD54F),
    'meaning':
        'Gold rostet nicht. Für die Alchemisten war es das vollendete Metall.',
    'spiritual': 'Licht · Vollendung',
  },
  {
    'glyph': '☽',
    'name': 'Silber',
    'element': 'Metall des Mondes',
    'color': Color(0xFFCFD8DC),
    'meaning': 'Silber spiegelt das Licht. Es steht für Nachdenken und Gefühl.',
    'spiritual': 'Gespür · Nachdenken',
  },
  {
    'glyph': '♂',
    'name': 'Eisen',
    'element': 'Metall des Mars',
    'color': Color(0xFFEF5350),
    'meaning':
        'Eisen wird im Feuer geschmiedet. Es steht für Kraft und Ausdauer.',
    'spiritual': 'Stärke · Ausdauer',
  },
  {
    'glyph': '⚗',
    'name': 'Stein der Weisen',
    'element': 'Das große Ziel',
    'color': Color(0xFFCE31E8),
    'meaning':
        'Er sollte Blei in Gold verwandeln. Gefunden hat ihn niemand. Viele lasen ihn als Bild dafür, selbst zu reifen.',
    'spiritual': 'Reifen · Vollendung',
  },
  {
    'glyph': '✶',
    'name': 'Elixier',
    'element': 'Der fünfte Stoff',
    'color': Color(0xFF1EDCF4),
    'meaning':
        'Ein sagenhafter Trank, der gesund und jung halten sollte. Heute ein Bild für das, was dir neue Kraft gibt.',
    'spiritual': 'Leben · Kraft',
  },
];

const List<Map<String, String>> _kAxioms = [
  {
    'text': 'Das All ist Geist; das Universum ist mental. Alles ist Geist.',
    'source': 'Kybalion, Axiom I',
  },
  {
    'text':
        'Wie oben, so unten; wie unten, so oben. Wie innen, so außen; wie außen, so innen.',
    'source': 'Kybalion, Axiom II',
  },
  {
    'text': 'Nichts ruht; alles bewegt sich; alles vibriert.',
    'source': 'Kybalion, Axiom III',
  },
  {
    'text':
        'Alles ist dual; alles hat Pole; alles hat sein Paar von Gegensätzen; Gleiches und Ungleiches sind dasselbe; Gegensätze sind identisch in der Natur, aber verschieden im Grad.',
    'source': 'Kybalion, Axiom IV',
  },
  {
    'text':
        'Alles fließt aus und ein; alles hat seine Gezeiten; alle Dinge steigen und fallen; das Pendelschwingen manifestiert sich in allem; das Maß des Schwungs nach rechts ist das Maß des Schwungs nach links.',
    'source': 'Kybalion, Axiom V',
  },
  {
    'text':
        'Jede Ursache hat ihre Wirkung; jede Wirkung hat ihre Ursache; alles geschieht gemäß dem Gesetz; Zufall ist nur ein Name für ein unbekanntes Gesetz.',
    'source': 'Kybalion, Axiom VI',
  },
  {
    'text':
        'Geschlecht ist in allem; alles hat sein maskulines und feminines Prinzip; Geschlecht manifestiert sich auf allen Ebenen.',
    'source': 'Kybalion, Axiom VII',
  },
];
