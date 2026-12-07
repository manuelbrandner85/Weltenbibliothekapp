import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/hermetic_laws.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';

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
  }

  @override
  void dispose() {
    _geoCtrl.dispose();
    _glowCtrl.dispose();
    _breathCtrl.dispose();
    _tabCtrl.dispose();
    super.dispose();
  }

  static const _doneKey = 'hermetic_law_done';
  String? _doneOn;

  String get _today => DateTime.now().toIso8601String().substring(0, 10);

  Future<void> _loadDone() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _doneOn = prefs.getString(_doneKey));
  }

  Future<void> _toggleDone(bool done) async {
    setState(() => _doneOn = done ? _today : null);
    final prefs = await SharedPreferences.getInstance();
    done
        ? await prefs.setString(_doneKey, _today)
        : await prefs.remove(_doneKey);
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
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF070608),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            backgroundColor: const Color(0xFF070608),
            expandedHeight: 260,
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
                color: Color(0xFFC79AFF),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              indicatorColor: const Color(0xFFC79AFF),
              labelColor: const Color(0xFFC79AFF),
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

  // ── Animierter Header mit Metatron's Cube ────────────────────────────────

  Widget _buildAnimatedHeader() {
    return Container(
      decoration: const WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(
          colors: [Color(0xFF161319), Color(0xFF070608)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: AnimatedBuilder(
        animation: Listenable.merge([_geoCtrl, _glowCtrl]),
        builder: (context, child) {
          final rotation = _geoCtrl.value * 2 * math.pi;
          final opacity = 0.5 + _glowCtrl.value * 0.5;
          return Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(double.infinity, 260),
                painter: _SacredGeometryPainter(
                  rotation: rotation,
                  opacity: opacity,
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  Text(
                    '∞',
                    style: TextStyle(
                      fontSize: 48,
                      color: const Color(0xFFC79AFF)
                          .withValues(alpha: 0.6 + _glowCtrl.value * 0.4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Kybalion',
                    style: TextStyle(
                      fontSize: 14,
                      letterSpacing: 0,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTodayTab() {
    final law = hermeticLawOfTheDay(DateTime.now());
    const text = TextStyle(color: Colors.white70, fontSize: 16, height: 1.5);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      children: [
        WBPanel(
          world: WBWorld.energie,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Gesetz des Tages',
                  style: TextStyle(color: Color(0xFFC79AFF), fontSize: 14)),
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
            ],
          ),
        ),
        const SizedBox(height: 12),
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
          child: CheckboxListTile(
            value: _doneOn == _today,
            onChanged: (v) => _toggleDone(v ?? false),
            title: const Text('Aufgabe heute erledigt',
                style: TextStyle(color: Colors.white, fontSize: 16)),
          ),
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
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFFC79AFF)
                                .withValues(alpha: 0.8 * scale),
                            const Color(0xFFA855F7)
                                .withValues(alpha: 0.4 * scale),
                            Colors.transparent,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFC79AFF)
                                .withValues(alpha: 0.3 * _breathCtrl.value),
                            blurRadius: 30,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          _breathCtrl.value > 0.5 ? 'Einatmen' : 'Ausatmen',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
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
              color: Color(0xFFC79AFF),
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
              valueColor: const AlwaysStoppedAnimation(Color(0xFFC79AFF)),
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
                  colors: [Color(0xFFC79AFF), Color(0xFFA855F7)],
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
                color: const Color(0xFFC79AFF).withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome,
                        color: Color(0xFFC79AFF), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Wie oben, so unten',
                      style: TextStyle(
                        color: const Color(0xFFC79AFF).withValues(alpha: 0.9),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Setze dich bequem. Schließe die Augen. Atme dreimal tief ein und aus.\n\n'
                  'Stelle dir vor, wie du in einem dunklen, stillen Kosmos schwebst. '
                  'Sterne umgeben dich — unzählige Lichtpunkte im Unendlichen.\n\n'
                  'Beobachte nun deinen Herzschlag. Spüre, wie er pulsiert — genauso wie '
                  'die Sterne pulsieren. Wie dein Atem sich ausdehnt und zieht, so dehnt '
                  'sich das Universum aus und zieht sich zurück.\n\n'
                  'Du bist nicht getrennt vom Kosmos. Du BIST der Kosmos, der sich selbst '
                  'betrachtet. Jede Zelle in dir ist ein Universum. Das Universum ist '
                  'eine Zelle in einem größeren Sein.\n\n'
                  'Wie oben, so unten. Wie innen, so außen. Wie im Großen, so im Kleinen.\n\n'
                  'Bleibe in dieser Stille. Du bist zuhause.',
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
              color: const Color(0xFFC79AFF).withValues(alpha: 0.15),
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
                      color: const Color(0xFFC79AFF).withValues(alpha: 0.4),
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
                    color: const Color(0xFFC79AFF).withValues(alpha: 0.6),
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

class _SacredGeometryPainter extends CustomPainter {
  final double rotation;
  final double opacity;

  _SacredGeometryPainter({required this.rotation, required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = const Color(0xFFC79AFF).withValues(alpha: opacity * 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    // Äußerer Kreis
    canvas.drawCircle(Offset.zero, size.width * 0.45, paint);

    // 6 Blüten (Flower of Life)
    final r = size.width * 0.22;
    for (int i = 0; i < 6; i++) {
      final angle = i * math.pi / 3;
      final cx = r * math.cos(angle);
      final cy = r * math.sin(angle);
      canvas.drawCircle(Offset(cx, cy), r, paint);
    }

    // Metatron's Cube Verbindungslinien
    final innerPaint = Paint()
      ..color = const Color(0xFFA855F7).withValues(alpha: opacity * 0.25)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    final points = List.generate(13, (i) {
      if (i == 0) return Offset.zero;
      final double angle =
          ((i - 1) * math.pi / 3) + (i > 6 ? math.pi / 6 : 0.0);
      final double radius = i <= 6 ? r : r * 1.73;
      return Offset(radius * math.cos(angle), radius * math.sin(angle));
    });

    for (int a = 0; a < points.length; a++) {
      for (int b = a + 1; b < points.length; b++) {
        canvas.drawLine(points[a], points[b], innerPaint);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_SacredGeometryPainter old) =>
      old.rotation != rotation || old.opacity != opacity;
}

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
    const color = Color(0xFFC79AFF);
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
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: 0.15),
                      border: Border.all(color: color.withValues(alpha: 0.5)),
                    ),
                    child: Center(
                      child: Text(
                        widget.law.number,
                        style: TextStyle(
                          color: wbReadable(color),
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
                        _infoSection('Erklärung',
                            widget.law.explanation, color),
                        const SizedBox(height: 14),
                        _infoSection(
                            'Praxis', widget.law.practice, color),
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
    const color = Color(0xFFC79AFF);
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
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.15),
                  border: Border.all(color: color.withValues(alpha: 0.4)),
                ),
                child: Center(
                  child: Text(
                    symbol['glyph'] as String,
                    style: TextStyle(
                      color: wbReadable(color),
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
    'element': 'Primärelement · Aktiv',
    'color': Color(0xFFFF5722),
    'meaning':
        'Transformation, Reinigung, Willensstärke. Das aufsteigende Dreieck symbolisiert das Streben nach Oben.',
    'spiritual': 'Wille · Mut · Transformation',
  },
  {
    'glyph': '💧',
    'name': 'Wasser',
    'element': 'Primärelement · Passiv',
    'color': Color(0xFF2196F3),
    'meaning':
        'Gefühle, Unterbewusstsein, Fließen. Das absteigende Dreieck symbolisiert Empfang und Tiefe.',
    'spiritual': 'Intuition · Emotion · Reinigung',
  },
  {
    'glyph': '◼',
    'name': 'Erde',
    'element': 'Primärelement · Fest',
    'color': Color(0xFF795548),
    'meaning':
        'Materie, Stabilität, Manifestation. Absteigendes Dreieck mit Linie symbolisiert Grundierung.',
    'spiritual': 'Körper · Erdung · Manifestation',
  },
  {
    'glyph': '💨',
    'name': 'Luft',
    'element': 'Primärelement · Beweglich',
    'color': Color(0xFF90CAF9),
    'meaning':
        'Geist, Denken, Kommunikation. Aufsteigendes Dreieck mit Linie symbolisiert das Aufsteigende.',
    'spiritual': 'Intellekt · Freiheit · Kommunikation',
  },
  {
    'glyph': 'S',
    'name': 'Schwefel',
    'element': 'Tria Prima · Seele',
    'color': Color(0xFFFFD54F),
    'meaning':
        'Einer der drei alchemistischen Grundprinzipien. Steht für die aktive, feurige Seele.',
    'spiritual': 'Seele · Leidenschaft · Aktivität',
  },
  {
    'glyph': 'Hg',
    'name': 'Quecksilber',
    'element': 'Tria Prima · Geist',
    'color': Color(0xFFB0BEC5),
    'meaning':
        'Flüssiges Metall als Symbol für den flüchtigen Geist. Verbindet Materie und Geist.',
    'spiritual': 'Geist · Beweglichkeit · Transformation',
  },
  {
    'glyph': 'NaCl',
    'name': 'Salz',
    'element': 'Tria Prima · Körper',
    'color': Color(0xFFECEFF1),
    'meaning':
        'Das dritte Grundprinzip. Kristallstruktur symbolisiert Stabilität und körperliche Manifestation.',
    'spiritual': 'Körper · Stabilität · Reinheit',
  },
  {
    'glyph': '☉',
    'name': 'Gold',
    'element': 'Planetenmetall · Sonne',
    'color': Color(0xFFFFD54F),
    'meaning':
        'Perfektion der Materie. Ziel des alchemistischen Werks: Transformation des Unreinen zum Vollkommenen.',
    'spiritual': 'Perfektion · Licht · Bewusstsein',
  },
  {
    'glyph': '☽',
    'name': 'Silber',
    'element': 'Planetenmetall · Mond',
    'color': Color(0xFFCFD8DC),
    'meaning':
        'Reinheit und Reflexion. Das silberne Metall spiegelt das Licht und steht für das weibliche Prinzip.',
    'spiritual': 'Intuition · Weiblichkeit · Reflexion',
  },
  {
    'glyph': '♂',
    'name': 'Eisen',
    'element': 'Planetenmetall · Mars',
    'color': Color(0xFFEF5350),
    'meaning':
        'Kraft, Ausdauer und Tapferkeit. Eisen tempert den Willen und stärkt den Mut im spirituellen Kampf.',
    'spiritual': 'Stärke · Mut · Willenskraft',
  },
  {
    'glyph': '⚗',
    'name': 'Stein der Weisen',
    'element': 'Opus Magnum · Ziel',
    'color': Color(0xFFAB47BC),
    'meaning':
        'Das ultimative alchemistische Ziel. Transmutiert unedlen Stoff in Gold und verleiht Unsterblichkeit.',
    'spiritual': 'Erleuchtung · Vollendung · Unsterblichkeit',
  },
  {
    'glyph': '✶',
    'name': 'Elixier',
    'element': 'Quinta Essentia',
    'color': Color(0xFF26C6DA),
    'meaning':
        'Die Quintessenz aller Elemente. Das Lebenselixier, das den Körper verjüngt und den Geist erhebt.',
    'spiritual': 'Leben · Gesundheit · Transzendenz',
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
