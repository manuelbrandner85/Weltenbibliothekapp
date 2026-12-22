import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import '../../../data/long_texts.dart';
import '../../../widgets/soul_reading_card.dart';
import '../../../data/archetype_texts.dart';
import '../../../models/energie_profile.dart';
import '../../../services/spirit_people.dart';
import '../../../services/spirit_self.dart';
import '../../../services/storage_service.dart';
import '../../../services/spirit_calculations/archetype_engine.dart';
import '../../../widgets/energie/fuer_wen.dart';
import '../../../widgets/profile_required_widget.dart';
import '../../../services/spirit_calculations/numerology_engine.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/energie/rechenweg_box.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';
import 'archetype_quiz_screen.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/restriction_gate.dart';

/// 🎭 ARCHETYPEN-ANALYSE SCREEN
///
/// Basiert auf C.G. Jung's 12 Archetypen
/// - Ergebnis des Archetypen-Quiz
/// - Primär-Archetyp (Lebenszahl)
/// - Sekundär-Archetyp (Ausdruckszahl)
/// - Schatten-Archetyp (Gegenüber)
/// - Aktivierungs-Archetyp (Persönliches Jahr)
class ArchetypeCalculatorScreen extends StatefulWidget {
  const ArchetypeCalculatorScreen({super.key});

  @override
  State<ArchetypeCalculatorScreen> createState() =>
      _ArchetypeCalculatorScreenState();
}

class _ArchetypeCalculatorScreenState extends State<ArchetypeCalculatorScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  EnergieProfile? _profile;

  /// Somebody from "Meine Menschen"; null means the user.
  SpiritPerson? _person;

  ArchetypeResult? _quiz;
  bool _isLoading = true;

  // Berechnete Daten
  Map<String, dynamic>? _primaryArchetype;
  Map<String, dynamic>? _secondaryArchetype;
  Map<String, dynamic>? _shadowArchetype;
  Map<String, dynamic>? _activationArchetype;
  // Numbers behind the calculated types, for the calculation path.
  int _lifePath = 0;
  int _expression = 0;
  int _personalYear = 0;
  Map<String, int> _elementDistribution = {};
  List<String> _recommendations = [];

  // Cinematic animation controllers
  late AnimationController _bgCtrl;
  late AnimationController _mandalaCtrl;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadProfile();

    _bgCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat(reverse: true);
    _mandalaCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 20))
          ..repeat();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _bgCtrl.dispose();
    _mandalaCtrl.dispose();
    super.dispose();
  }

  void _choose(SpiritPerson? p) {
    setState(() => _person = p);
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final person = _person;
    try {
      final profile = person?.alsProfil ??
          (await StorageService().loadEnergieProfile())?.forCalculation;
      final quiz = await loadArchetypeResult();
      if (!mounted || person != _person) return;

      setState(() {
        _profile = profile;
        _quiz = quiz;
        _calculateArchetypes();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _calculateArchetypes() {
    if (_profile == null) return;

    // Berechne numerologische Basis-Zahlen
    final lifePathNumber =
        NumerologyEngine.calculateLifePath(_profile!.birthDate);
    final expressionNumber = NumerologyEngine.calculateExpressionNumber(
      _profile!.firstName,
      _profile!.lastName,
    );
    final personalYear = NumerologyEngine.calculatePersonalYear(
      _profile!.birthDate,
      DateTime.now(),
    );

    // Berechne Archetypen
    _primaryArchetype =
        ArchetypeEngine.calculatePrimaryArchetype(lifePathNumber);
    _secondaryArchetype =
        ArchetypeEngine.calculateSecondaryArchetype(expressionNumber);
    _shadowArchetype = ArchetypeEngine.calculateShadowArchetype(lifePathNumber);
    _activationArchetype =
        ArchetypeEngine.calculateActivationArchetype(personalYear);

    _lifePath = lifePathNumber;
    _expression = expressionNumber;
    _personalYear = personalYear;

    // Berechne Element-Verteilung
    _elementDistribution = ArchetypeEngine.calculateElementDistribution(
      _primaryArchetype!,
      _secondaryArchetype!,
      _shadowArchetype!,
      _activationArchetype!,
    );

    // Generiere Empfehlungen
    _recommendations = ArchetypeEngine.generateDevelopmentRecommendations(
      _primaryArchetype!,
      _shadowArchetype!,
    );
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
      extendBodyBehindAppBar: true,
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Archetypen',
        leading: IconButton(
          tooltip: 'Zurück',
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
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
              // Ambient Orb 1 — Lila oben links
              Positioned(
                top: -80 + _bgCtrl.value * 40,
                left: -60 + _bgCtrl.value * 30,
                child: const _CineOrb(
                  color: Color(0xFF9E38FF),
                  size: 320,
                  opacity: 0.18,
                ),
              ),
              // Ambient Orb 2 — Gold unten rechts
              Positioned(
                bottom: -60 + (1 - _bgCtrl.value) * 40,
                right: -80 + (1 - _bgCtrl.value) * 30,
                child: const _CineOrb(
                  color: Color(0xFFBB85FF),
                  size: 280,
                  opacity: 0.12,
                ),
              ),
              // Ambient Orb 3 — Dunkel-Lila Mitte
              Positioned(
                top: 300 + _bgCtrl.value * 60,
                left: 80,
                child: const _CineOrb(
                  color: Color(0xFF895AD9),
                  size: 200,
                  opacity: 0.10,
                ),
              ),
              // Main content
              SafeArea(
                child: _isLoading
                    ? const WBLoading(world: WBWorld.energie)
                    : _profile == null
                        ? _buildNoProfileView()
                        : Column(
                            children: [
                              _buildMandalaHeader(),
                              _buildProfileHeader(),
                              _buildTabBar(),
                              Expanded(
                                child: TabBarView(
                                  controller: _tabController,
                                  children: [
                                    _buildPrimaryTab(),
                                    _buildSecondaryAndShadowTab(),
                                    _buildIntegrationTab(),
                                    _buildAllArchetypesTab(),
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

  /// Messingrad mit zwölf Blättern, dreht sich langsam.
  Widget _buildMandalaHeader() => SizedBox(
        height: 200,
        child: WBBrassWheel(
          turn: _mandalaCtrl,
          petals: true,
          padding: const EdgeInsets.symmetric(vertical: 8),
          centre: Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: const WBCoinDecoration(Color(0xFF8552CB)),
            child: const Text('🎭', style: TextStyle(fontSize: 28)),
          ),
        ),
      );

  Widget _buildNoProfileView() => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildQuizResult(),
          ProfileRequiredWidget(
            worldType: 'energie',
            message: 'Energie-Profil erforderlich',
            onProfileCreated: _loadProfile,
          ),
          FuerWen(person: _person, onGewaehlt: _choose),
        ],
      );

  Future<void> _openQuiz() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const ArchetypeQuizScreen()),
    );
    if (mounted) await _loadProfile();
  }

  /// Das eigene Quiz-Ergebnis kommt vor den berechneten Archetypen.
  Widget _buildQuizResult() {
    final quiz = _quiz;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WBPanel(
          world: WBWorld.energie,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Nach deinen Antworten',
                  style: TextStyle(
                      color: Color(0xFFBB85FF),
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                quiz?.name ??
                    'Mach das Quiz mit 12 kurzen Fragen. Dann steht hier, '
                        'welcher Archetyp zu dir passt.',
                style: TextStyle(
                    color: const Color(0xFFF3ECE0),
                    fontSize: quiz == null ? 16 : 24,
                    height: 1.4),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _openQuiz,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFBB85FF),
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.only(right: 12),
                ),
                icon: Icon(
                    quiz == null ? Icons.play_arrow_rounded : Icons.refresh,
                    size: 19),
                label: Text(quiz == null ? 'Quiz starten' : 'Quiz nochmal'),
              ),
            ],
          ),
        ),
        if (quiz != null) ...[
          const SizedBox(height: 14),
          SpiritForYou(
            meaning: quiz.about,
            today: quiz.today,
            question: quiz.question,
            source: 'Archetypen',
            tool: 'Affirmationen',
          ),
        ],
        const SizedBox(height: 20),
      ],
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
            child:
                const Icon(Icons.person, color: WBCoinDecoration.ink, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PlainText(
                  '${_profile!.firstName} ${_profile!.lastName}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Geboren: ${_profile!.birthDate.day}.${_profile!.birthDate.month}.${_profile!.birthDate.year}',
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
        indicator: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: const LinearGradient(
            colors: [Color(0xFF9E38FF), Color(0xFF9E38FF)],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white.withValues(alpha: 0.45),
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        tabs: const [
          Tab(text: 'Dein Typ'),
          Tab(text: 'Schatten'),
          Tab(text: 'Zusammen'),
          Tab(text: 'Alle 12'),
        ],
      ),
    );
  }

  Widget _buildPrimaryTab() {
    if (_primaryArchetype == null || _activationArchetype == null) {
      return const Center(
          child: Text('Keine Daten', style: TextStyle(color: Colors.white)));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FuerWen(person: _person, onGewaehlt: _choose),
          const SizedBox(height: 12),
          // The quiz was answered by the user.
          if (_person == null) _buildQuizResult(),
          _buildArchetypeCard(_primaryArchetype!, 'Nach deiner Lebenszahl',
              isPrimary: true),
          const SizedBox(height: 20),
          _buildArchetypeCard(
              _activationArchetype!, 'Dein Thema ${DateTime.now().year}',
              isActivation: true),
          const SizedBox(height: 20),
          if (_person == null && _quiz != null) ...[
            _buildVergleich(),
            const SizedBox(height: 20),
          ],
          _buildZuordnungWeg(),
          const SizedBox(height: 12),
          _buildBerechnetFuerDich(),
          const SizedBox(height: 20),
          SoulReadingCard(person: _person),
        ],
      ),
    );
  }

  /// Quiz answer and calculated type next to each other.
  Widget _buildVergleich() {
    final quiz = _quiz!;
    final berechnet = _primaryArchetype!['name'] as String;
    final gleich = ArchetypeResult.nameOf(quiz.index) == berechnet ||
        quiz.number == ArchetypeEngine.archetypNummer(_lifePath);
    Widget spalte(String titel, String name) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titel,
                  style: const TextStyle(
                      color: Color(0xFFBB85FF), fontSize: 14)),
              const SizedBox(height: 4),
              Text(name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        );
    return WBPanel(
      world: WBWorld.energie,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              spalte('Im Quiz gewählt', quiz.name),
              const SizedBox(width: 12),
              spalte('Aus deiner Lebenszahl', berechnet),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            gleich
                ? 'Beide Wege kommen zum selben Typ.'
                : 'Die Wege kommen zu verschiedenen Typen. Das Quiz fragt, '
                    'wie du dich selbst siehst. Die Zahl folgt nur einer '
                    'Spielregel. Wenn du wählen musst, zählt eher dein Quiz.',
            style: const TextStyle(
                color: Colors.white70, fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildZuordnungWeg() => RechenwegBox(
        tool: 'Archetypen',
        ueberlieferung: 'archetypen',
        accent: const Color(0xFFBB85FF),
        schritte: [
          RechenSchritt('Lebenszahl', '$_lifePath',
              rechnung: lebenszahlWeg(_profile!.birthDate)),
          RechenSchritt('Dein Typ', '${_primaryArchetype!['name']}',
              rechnung: ArchetypeEngine.zuordnungWeg(_lifePath)),
          RechenSchritt('Nach deinem Namen', '${_secondaryArchetype!['name']}',
              rechnung: 'Ausdruckszahl aus allen Buchstaben deines Namens. '
                  '${ArchetypeEngine.zuordnungWeg(_expression)}',
              merken: false),
          RechenSchritt('Stille Seite', '${_shadowArchetype!['name']}',
              rechnung: 'Sechs Plätze weiter, gegenüber im Kreis: Platz '
                  '${ArchetypeEngine.schattenNummer(_lifePath)}.',
              merken: false),
          RechenSchritt('Thema ${DateTime.now().year}',
              '${_activationArchetype!['name']}',
              rechnung: 'Persönliches Jahr $_personalYear. '
                  '${ArchetypeEngine.zuordnungWeg(_personalYear)}',
              merken: false),
          const RechenSchritt('Woher die Regel kommt', 'Regel dieser App',
              rechnung: ArchetypeEngine.zuordnungHinweis, merken: false),
        ],
      );

  Widget _buildBerechnetFuerDich() {
    final name = _primaryArchetype!['name'] as String;
    final nummer = ArchetypeEngine.archetypNummer(_lifePath);
    final texts = archetypeTexts[name];
    return SpiritForYou(
      meaning: 'Nach der Spielregel dieser App gehört zu deiner Lebenszahl '
          '$_lifePath ${name.replaceFirst('Der ', 'der ')}. '
          '${texts?.drive ?? _primaryArchetype!['description']}',
      today: '${texts?.step ?? ''} Dein Satz dazu: '
              '„${ArchetypeEngine.affirmation(nummer)}.“'
          .trim(),
      question: 'Passt ${name.replaceFirst('Der ', 'der ')} zu dir, oder '
          'erkennst du dich eher in einem anderen der zwölf?',
      source: 'Archetypen',
      tool: 'Affirmationen',
    );
  }

  Widget _buildSecondaryAndShadowTab() {
    if (_secondaryArchetype == null || _shadowArchetype == null) {
      return const Center(
          child: Text('Keine Daten', style: TextStyle(color: Colors.white)));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildArchetypeCard(_secondaryArchetype!, 'Nach deinem Namen'),
          const SizedBox(height: 20),
          _buildArchetypeCard(_shadowArchetype!, 'Deine stille Seite',
              isShadow: true),
        ],
      ),
    );
  }

  Widget _buildIntegrationTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIntegrationScoreCard(),
          const SizedBox(height: 20),
          _buildElementDistributionCard(),
          const SizedBox(height: 20),
          _buildRecommendationsCard(),
        ],
      ),
    );
  }

  Widget _buildAllArchetypesTab() {
    final allArchetypes = ArchetypeEngine.getAllArchetypes();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Alle 12 Archetypen',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFFBB85FF),
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 16),
          ...allArchetypes.entries.map((entry) {
            final archetype = entry.value;
            const archetypeColor = Color(0xFFBB85FF);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: archetypeColor.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: WBCoinDecoration(archetypeColor),
                        child: Center(
                          child: Text(
                            '${entry.key}',
                            style: const TextStyle(
                              color: WBCoinDecoration.ink,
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
                              archetype['name'] as String,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              archetype['englishName'] as String,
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
                  Text(
                    archetype['description'] as String,
                    style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.65)),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildArchetypeCard(Map<String, dynamic> archetype, String label,
      {bool isPrimary = false,
      bool isShadow = false,
      bool isActivation = false}) {
    const archetypeColor = Color(0xFFBB85FF);
    final archetypeName = archetype['name'] as String;

    final texts = archetypeTexts[archetypeName]!;

    return Container(
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: archetypeColor.withValues(alpha: 0.45),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: archetypeColor.withValues(alpha: 0.12),
            blurRadius: 20,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Glassmorphischer Header-Bereich mit großem Emoji
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  archetypeColor.withValues(alpha: 0.22),
                  archetypeColor.withValues(alpha: 0.04),
                ],
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              children: [
                // Label
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: archetypeColor,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 16),
                // Großes Emoji / Symbol
                Text(
                  isPrimary
                      ? '⭐'
                      : isShadow
                          ? '🌑'
                          : isActivation
                              ? '⚡'
                              : '🔮',
                  style: const TextStyle(fontSize: 56),
                ),
                const SizedBox(height: 12),
                // Archetyp-Name
                Text(
                  archetypeName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 16),
                // Stärken-Chips
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: texts.chips
                      .map((chip) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 5),
                            decoration: WBBoxDecoration(
                              world: WBWorld.energie,
                              color: archetypeColor.withValues(alpha: 0.20),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color:
                                      archetypeColor.withValues(alpha: 0.45)),
                            ),
                            child: Text(
                              chip,
                              style: TextStyle(
                                fontSize: 14,
                                color: archetypeColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
          // Details-Bereich
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: Colors.black.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.06)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getPersonalizedArchetypeIntro(
                            archetypeName, isPrimary, isShadow, isActivation),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.88),
                          fontWeight: FontWeight.w500,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildDetailedInfoRow(
                          'Was dich antreibt',
                          archetypeDrive(
                              _profile?.firstName ?? 'Du', archetypeName)),
                      _buildDetailedInfoRow(
                          'Das kannst du gut',
                          archetypeStrength(
                              _profile?.firstName ?? 'Du', archetypeName)),
                      _buildDetailedInfoRow('Was du fürchtest',
                          _getPersonalizedFear(archetypeName)),
                      _buildDetailedInfoRow('Achte darauf',
                          _getPersonalizedWeakness(archetypeName)),
                      _buildDetailedInfoRow(
                          'Element', '${archetype['element']}'),
                      _buildDetailedInfoRow('Heute', texts.step),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFFBB85FF),
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  String _getPersonalizedArchetypeIntro(
      String archetypeName, bool isPrimary, bool isShadow, bool isActivation) {
    final name = _profile?.firstName ?? 'Du';

    if (isPrimary) {
      return '$name, zu deiner Lebenszahl gehört dieser Archetyp: $archetypeName. Er ist ein Bild für dein Lebensthema. Prüf selbst, was davon auf dich zutrifft.';
    } else if (isShadow) {
      return '$name, das ist dein Schatten-Archetyp: $archetypeName. Er steht für Seiten, die du selten zeigst. Sie sind nicht schlecht, sondern noch ungenutzt.';
    } else if (isActivation) {
      return '$name, zu deinem persönlichen Jahr ${DateTime.now().year} gehört dieser Archetyp: $archetypeName. Schau, wo er dir in diesem Jahr begegnet.';
    } else {
      return '$name, das ist dein zweiter Archetyp: $archetypeName. Er kommt aus deinem Namen und zeigt, wie du nach außen wirkst.';
    }
  }

  String _getPersonalizedFear(String archetypeName) {
    final name = _profile?.firstName ?? 'Du';

    switch (archetypeName) {
      case 'Der Unschuldige':
        return '$name, deine tiefste Angst ist Verlassenheit und Bestrafung. Du fürchtest, dass die Welt unsicher ist und du im Stich gelassen wirst. Jede Verletzung deines Vertrauens trifft dich tief.';
      case 'Der Weise':
        return '$name, Unwissenheit und getäuscht werden sind deine Urängste. Du fürchtest, etwas Wichtiges zu übersehen oder an Illusionen zu glauben. Dummheit ist für dich unerträglich.';
      case 'Der Entdecker':
        return '$name, gefangen zu sein - in Routinen, Beziehungen oder Erwartungen - ist dein Alptraum. Du fürchtest, dass dein Leben leer und bedeutungslos wird, wenn du nicht frei bist.';
      case 'Der Held':
        return '$name, Schwäche und Versagen sind das, was du am meisten fürchtest. Die Vorstellung, nicht stark genug zu sein oder als Feigling zu gelten, treibt dich manchmal zu sehr an.';
      case 'Der Magier':
        return '$name, du fürchtest, dass deine Visionen nur Träume bleiben. Machtlosigkeit und die Unfähigkeit, wirklich etwas zu verändern, sind deine Urängste.';
      case 'Der Rebell':
        return '$name, Machtlosigkeit und Irrelevanz erschrecken dich. Du fürchtest, dass du nichts verändern kannst und dass das System dich verschluckt. Konformität ist dein Alptraum.';
      case 'Der Liebende':
        return '$name, Einsamkeit und Zurückweisung sind deine tiefsten Ängste. Die Vorstellung, allein oder ungeliebt zu sein, kann dich lähmen. Verlust schmerzt dich besonders.';
      case 'Der Schöpfer':
        return '$name, Mittelmäßigkeit und Unoriginalität sind deine Urängste. Du fürchtest, nichts Bedeutsames zu erschaffen oder nur eine Kopie zu sein. Deine Vision könnte unverwirklicht bleiben.';
      case 'Der Narr':
        return '$name, Langeweile und tot zu sein, während du noch lebst, erschrecken dich. Du fürchtest, das Leben zu verpassen oder zu ernsthaft zu werden. Sinnlose Routine ist dein Albtraum.';
      case 'Der Jedermann':
        return '$name, ausgeschlossen zu werden oder aufzufallen, macht dir am meisten Angst. Du fürchtest, nicht dazuzugehören oder als abgehoben zu gelten.';
      case 'Der Fürsorger':
        return '$name, Egoismus und die Hilflosigkeit anderer zu sehen, schmerzt dich tief. Du fürchtest, undankbar oder selbstsüchtig zu sein. Leid, das du nicht lindern kannst, quält dich.';
      case 'Der Herrscher':
        return '$name, Chaos und Kontrollverlust sind deine größten Ängste. Du fürchtest, dass ohne deine Führung alles zusammenbricht. Schwäche zu zeigen, fällt dir schwer.';
      default:
        return 'Diese Angst treibt viele deiner Entscheidungen unterbewusst an.';
    }
  }

  String _getPersonalizedWeakness(String archetypeName) {
    final name = _profile?.firstName ?? 'Du';

    switch (archetypeName) {
      case 'Der Unschuldige':
        return '$name, pass auf: Deine Naivität kann dich verletzbar machen. Manchmal übersiehst du rote Flaggen, weil du das Gute sehen willst. Lerne, gesund misstrauisch zu sein.';
      case 'Der Weise':
        return '$name, deine Falle ist Überanalyse. Manchmal denkst du so viel nach, dass du nicht ins Handeln kommst. Nicht alles muss verstanden werden - manchmal musst du einfach springen.';
      case 'Der Entdecker':
        return '$name, deine Unrast kann Probleme schaffen. Du springst zum nächsten Abenteuer, bevor du das aktuelle abgeschlossen hast. Manchmal braucht es Beharrlichkeit, nicht Flucht.';
      case 'Der Held':
        return '$name, deine Schwäche ist, dass du dich überforderst. Du willst alle Probleme lösen und vergisst dabei dich selbst. Nicht jeder Kampf ist deiner - lerne loszulassen.';
      case 'Der Magier':
        return '$name, pass auf: Deine Manipulationsfähigkeit kann nach hinten losgehen. Manchmal willst du zu sehr kontrollieren, wie Dinge sich entwickeln. Vertraue auch dem natürlichen Fluss.';
      case 'Der Rebell':
        return '$name, deine Falle ist destruktive Rebellion. Manchmal lehnst du Dinge ab, nur weil sie mainstream sind - nicht weil sie wirklich falsch sind. Wähle deine Kämpfe weise.';
      case 'Der Liebende':
        return '$name, deine Schwäche ist Selbstaufgabe. Du gibst so viel in Beziehungen, dass du dich selbst verlierst. Lernen zu empfangen ist genauso wichtig wie zu geben.';
      case 'Der Schöpfer':
        return '$name, Perfektionismus kann dich lähmen. Du startest Projekte nicht, weil sie "noch nicht gut genug" sind. Manchmal ist "done" besser als "perfect".';
      case 'Der Narr':
        return '$name, deine Verantwortungslosigkeit kann Probleme schaffen. Manchmal meidest du Verpflichtungen zu sehr. Nicht alles im Leben ist ein Spiel - manche Dinge brauchen Ernsthaftigkeit.';
      case 'Der Jedermann':
        return '$name, achte darauf, dich nicht zu sehr anzupassen. Um des Friedens willen stellst du eigene Wünsche und Meinungen manchmal zurück.';
      case 'Der Fürsorger':
        return '$name, pass auf: Du vergisst dich selbst für andere. Deine Überfürsorge kann erdrücken und Menschen klein halten. Andere dürfen auch kämpfen und wachsen.';
      case 'Der Herrscher':
        return '$name, Kontrollzwang ist deine Falle. Manchmal willst du zu viel steuern und lässt anderen keinen Raum. Flexibilität ist manchmal mächtiger als Kontrolle.';
      default:
        return 'Diese Schwäche zu erkennen, ist der erste Schritt zur Integration.';
    }
  }

  Widget _buildIntegrationScoreCard() {
    final p = _primaryArchetype!;
    final n = _secondaryArchetype!;
    final d = _shadowArchetype!;
    Widget zeile(String a, Map<String, dynamic> x, String b,
            Map<String, dynamic> y) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            '$a (${x['element']}) und $b (${y['element']}): '
            '${ArchetypeEngine.elementNaehe(x['element'], y['element'])}',
            style: const TextStyle(
                fontSize: 16, color: Colors.white, height: 1.4),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: const Color(0xFF9E38FF).withValues(alpha: 0.45)),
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
            'Wie die Elemente zueinander stehen',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFFBB85FF),
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 12),
          zeile('Dein Typ', p, 'Name', n),
          zeile('Dein Typ', p, 'Stille Seite', d),
          zeile('Name', n, 'Stille Seite', d),
          const SizedBox(height: 4),
          Text(
            'Verwandt sind Feuer und Luft sowie Wasser und Erde. Äther gilt '
            'als verwandt mit allen. Das ist ein Bild aus der alten '
            'Elementlehre, keine Messung deiner Persönlichkeit.',
            style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.7),
                height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildElementDistributionCard() {
    return Container(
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
            'Deine Elemente',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFFBB85FF),
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 16),
          ..._elementDistribution.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        entry.key,
                        style:
                            const TextStyle(fontSize: 14, color: Colors.white),
                      ),
                      Text(
                        '${entry.value}',
                        style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFFBB85FF),
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: entry.value / 6,
                      backgroundColor: Colors.white.withValues(alpha: 0.12),
                      valueColor: AlwaysStoppedAnimation<Color>(
                          _getElementColor(entry.key)),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Color _getElementColor(String element) {
    switch (element) {
      case 'Feuer':
        return Colors.red;
      case 'Wasser':
        return Colors.blue;
      case 'Luft':
        return Colors.cyan;
      case 'Erde':
        return Colors.brown;
      case 'Äther':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Widget _buildRecommendationsCard() {
    return Container(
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
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 16),
          ..._recommendations.map((rec) {
            return Padding(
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
            );
          }),
        ],
      ),
    );
  }
}

// ─── Mandala CustomPainter ────────────────────────────────────────────────────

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
