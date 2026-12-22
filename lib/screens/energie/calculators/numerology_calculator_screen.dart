import 'package:weltenbibliothek/config/meldungsfarben.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import 'dart:io' if (dart.library.html) '../../../stubs/dart_io_stub.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../data/long_texts.dart';
import '../../../widgets/soul_reading_card.dart';
import '../../../data/numerology_texts.dart';
import '../../../models/energie_profile.dart';
import '../../../services/achievement_service.dart';
import '../../../services/activity_log_service.dart';
import '../../../services/numerology_pdf_service.dart';
import '../../../services/spirit_calculations/cross_system_engine.dart';
import '../../../services/spirit_calculations/numerology_engine.dart';
import '../../../services/spirit_day.dart';
import '../../../services/spirit_numbers.dart';
import '../../../services/spirit_people.dart';
import '../../../services/spirit_tagebuch.dart';
import '../../../services/storage_service.dart';
import '../../../services/streak_tracking_service.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../widgets/micro_interactions.dart';
import '../../../widgets/profile_required_widget.dart';
import '../../../widgets/energie/fuer_wen.dart';
import '../../../widgets/energie/rechenweg_box.dart';
import '../../../widgets/spirit/aufklapp_text.dart';
import '../../../widgets/spirit/fachwort.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/text_sections.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../pair_screen.dart';
import '../zahlen_screens.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/restriction_gate.dart';

part 'numerology_calculator_screen/widgets_1.dart';
part 'numerology_calculator_screen/widgets_2.dart';
part 'numerology_calculator_screen/widgets_3.dart';
part 'numerology_calculator_screen/widgets_4.dart';
part 'numerology_calculator_screen/widgets_5.dart';

/// 🔢 NUMEROLOGIE-RECHNER
/// Vollständige numerologische Analyse basierend auf Nutzerprofil
class NumerologyCalculatorScreen extends StatefulWidget {
  const NumerologyCalculatorScreen({super.key});

  @override
  State<NumerologyCalculatorScreen> createState() =>
      _NumerologyCalculatorScreenState();
}

class _NumerologyCalculatorScreenState extends State<NumerologyCalculatorScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  EnergieProfile? _profile;

  /// Somebody from "Meine Menschen"; null means the user.
  SpiritPerson? _person;

  // System-Toggle (Verbesserung 1): false = pythagoraeisch, true = chaldaeisch
  bool _chaldeanMode = false;

  // Cinema background
  late AnimationController _bgCtrl;
  late AnimationController _pulseCtrl;

  // Berechnete Werte
  int? _lifePath;
  int? _soul;
  int? _expression;
  int? _personality;
  int? _personalYear;
  int? _personalMonth;
  int? _personalDay;
  List<Map<String, dynamic>>? _lifeCycles;
  List<Map<String, dynamic>>? _pinnacles;
  List<Map<String, dynamic>>? _challenges;
  List<int>? _masterNumbers;
  List<int>? _karmaNumbers;

  // 🚀 PERSONAL YEAR JOURNEY MAP (v44.1.0)
  Map<String, dynamic>? _currentYearJourney;
  List<Map<String, dynamic>> _journalEntries = [];
  List<Map<String, dynamic>> _milestones = [];
  bool _isLoadingJourney = false;

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: 7, vsync: this); // 🚀 7 Tabs inkl. KOSMOS
    _loadProfileAndCalculate();
    _bgCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat(reverse: true);
    _pulseCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _pulseCtrl.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _choose(SpiritPerson? p) {
    setState(() => _person = p);
    _loadProfileAndCalculate();
  }

  Future<void> _loadProfileAndCalculate() async {
    final person = _person;
    // 🛡️ FIX grauer Screen: async-Load wartet, bis die Hive-Box offen ist.
    // Der sync-Getter konnte auf langsamen Geräten `null` liefern, obwohl
    // ein Profil vorhanden war → ProfileRequiredWidget erschien fälschlich.
    EnergieProfile? profile;
    try {
      profile = person?.alsProfil ??
          (await StorageService().loadEnergieProfile())?.forCalculation;
    } catch (e) {
      debugPrint('⚠️ Numerologie: Profil-Load fehlgeschlagen: $e');
      profile = null;
    }
    if (!mounted || person != _person) return;
    if (profile != null) {
      setState(() => _profile = profile);
      _calculateAll();
      await _loadPersonalYearJourney();
    } else {
      setState(() => _profile = null);
    }
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    const primaryColor = Color(0xFF9E38FF);
    const secondaryColor = Color(0xFFBB85FF);
    const accentCyan = Color(0xFF40C4FF);

    return WBScaffold(
      world: WBWorld.energie,
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFF080609),
      floatingActionButton: _profile != null
          ? FloatingActionButton.extended(
              onPressed: _shareSoulPortrait,
              backgroundColor: const Color(0xFF7C4DFF),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.picture_as_pdf_rounded, size: 20),
              label: const Text('Seelenporträt',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, letterSpacing: 0.4)),
            )
          : null,
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: _person == null
            ? 'Numerologie'
            : 'Numerologie: ${_person!.firstName}',
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(46),
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                color: const Color(0xFF080609).withValues(alpha: 0.55),
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  indicatorColor: secondaryColor,
                  indicatorWeight: 2.5,
                  labelColor: secondaryColor,
                  unselectedLabelColor: Colors.white60,
                  labelStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  ),
                  tabs: const [
                    Tab(text: 'Kern'),
                    Tab(text: 'Zeit'),
                    Tab(text: 'Reise'),
                    Tab(text: 'Zyklen'),
                    Tab(text: 'Spezial'),
                    Tab(text: 'Partner'),
                    Tab(text: 'Kosmos'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      body: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (context, child) => Stack(
          children: [
            // ── 1. Tiefster Layer: Nebula-Gradient ─────────────────
            Positioned.fill(
              child: DecoratedBox(
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  gradient: RadialGradient(
                    center: Alignment(
                      -0.4 + _bgCtrl.value * 0.8,
                      -0.6 + _bgCtrl.value * 0.4,
                    ),
                    radius: 1.4,
                    colors: [
                      primaryColor.withValues(alpha: 0.22),
                      accentCyan.withValues(alpha: 0.10),
                      const Color(0xFF080609),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),

            // ── 2. Hyperrealistische glühende Orbs ─────────────────
            Positioned(
              top: -120 + _bgCtrl.value * 60,
              right: -80 + _bgCtrl.value * 20,
              child: _CineOrb(
                color: primaryColor,
                size: 380,
                opacity: 0.18 + _bgCtrl.value * 0.08,
              ),
            ),
            Positioned(
              bottom: -130 + _bgCtrl.value * 50,
              left: -70 + _bgCtrl.value * 18,
              child: _CineOrb(
                color: secondaryColor,
                size: 320,
                opacity: 0.14 + (1 - _bgCtrl.value) * 0.05,
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).size.height * 0.45,
              left: MediaQuery.of(context).size.width * 0.25,
              child: _CineOrb(
                color: accentCyan,
                size: 240,
                opacity: 0.10 + _bgCtrl.value * 0.05,
              ),
            ),

            // ── 3. Ambient-Particles (Phase 6 cinematic) ──────────
            const Positioned.fill(
              child: IgnorePointer(
                child: WBAmbientParticles(
                  world: WBWorld.energie,
                  count: 42,
                ),
              ),
            ),

            // ── 4. Subtle horizontaler Light-Beam Sweep ────────────
            Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.22,
                  child: Align(
                    alignment: Alignment(0, -0.6 + _bgCtrl.value * 1.2),
                    child: Container(
                      height: 1.2,
                      width: double.infinity,
                      decoration: WBBoxDecoration(
                        world: WBWorld.energie,
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            secondaryColor.withValues(alpha: 0.5),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── 5. Vignette (oberster atmosphärischer Layer) ──────
            const Positioned.fill(
              child: IgnorePointer(child: WBVignette()),
            ),

            // ── 6. Content ────────────────────────────────────────
            child!,
          ],
        ),
        child: _profile == null
            ? SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                    16, _topInset(context), 16, _bottomInset()),
                child: Column(children: [
                  ProfileRequiredWidget(
                    worldType: 'energie',
                    message: 'Energie-Profil erforderlich',
                    onProfileCreated: _loadProfileAndCalculate,
                  ),
                  FuerWen(person: _person, onGewaehlt: _choose),
                ]),
              )
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildCoreNumbersTab(),
                  _buildTimeNumbersTab(),
                  _buildPersonalYearJourneyTab(),
                  _buildCyclesTab(),
                  _buildSpecialNumbersTab(),
                  _buildPartnerTab(),
                  _buildKosmosTab(),
                ],
              ),
      ),
    );
  }

  // Top-Inset fuer alle Tabs: Status-Bar + AppBar (56) + TabBar (46) + Puffer.
  // Wird gebraucht weil extendBodyBehindAppBar=true den Body hinter die
  // AppBar rendert -- ohne dieses Padding ist der obere Teil unsichtbar.
  double _topInset(BuildContext context) =>
      MediaQuery.of(context).padding.top + kToolbarHeight + 46 + 8;

  // Bottom-Inset fuer Tabs mit FAB darauf, damit Inhalt nicht verdeckt wird.
  double _bottomInset() => 100;

  /// "So wird gerechnet": what is counted, then the sum.
  String _method(String counted, String calculation) => _chaldeanMode
      ? '$counted Die Werte der Buchstaben gehen hier von 1 bis 8.\n\n'
          '$calculation'
      : '$counted A zählt 1, B zählt 2 und so weiter bis 9. Danach geht es '
          'wieder bei 1 los.\n\n$calculation';

  int get _age {
    final now = DateTime.now();
    final b = _profile!.birthDate;
    final hadBirthday =
        now.month > b.month || (now.month == b.month && now.day >= b.day);
    return now.year - b.year - (hadBirthday ? 0 : 1);
  }

  IconData _getCycleIcon(int cycle) {
    switch (cycle) {
      case 1:
        return Icons.child_care;
      case 2:
        return Icons.psychology;
      case 3:
        return Icons.auto_stories;
      default:
        return Icons.timeline;
    }
  }

  String _challengeStageLabel(int challenge) => const [
        'Frühe Jahre',
        'Mittlere Jahre',
        'Das ganze Leben',
        'Spätere Jahre',
      ][challenge - 1];

  String _getKarmaNumberPersonalText(int number, String name) {
    switch (number) {
      case 13:
        return '$name, die Karma-Zahl 13 ist die Lektion der TRANSFORMATION DURCH '
            'ARBEIT. Sie heißt klassisch: "Du hast in früheren Zyklen '
            'Abkürzungen gesucht -- in diesem Leben gehst du den langen Weg."\n\n'
            'WAS DAS PRAKTISCH HEISST:\n'
            '• Dinge, die anderen leicht zufallen, kosten dich Schweiß. Das '
            'ist nicht Pech -- das ist deine Schule.\n'
            '• Bequemlichkeit und Schummeln werden dir dieses Leben hindurch '
            'teuer. Disziplin baut deine Substanz.\n'
            '• Wenn du dranbleibst, bist du am Ende der 13 ein Mensch mit '
            'verlässlicher Tiefe -- jemand, dem andere vertrauen.\n\n'
            'DEINE FRAGE: Wo nimmst du gerade Abkürzungen, die dich langfristig '
            'kosten? Diese Stelle ist deine Lektion.';
      case 14:
        return '$name, die Karma-Zahl 14 ist die Lektion der BALANCE ZWISCHEN '
            'FREIHEIT UND VERANTWORTUNG. Klassisch heißt sie: "Du hast in '
            'früheren Zyklen Exzess gelebt -- jetzt lernst du das Mass."\n\n'
            'WAS DAS PRAKTISCH HEISST:\n'
            '• Versuchungen sind in deinem Leben stärker als bei anderen -- '
            'Süchte, Affären, finanzielle Risiken, Reizüberflutung.\n'
            '• Wahre Freiheit entsteht in dieser Lektion durch SELBST-'
            'DISZIPLIN, nicht durch Zügellosigkeit.\n'
            '• Achte auf deinen Körper -- die 14 hinterlässt gesundheitliche '
            'Quittungen, wenn du sie ignorierst.\n\n'
            'DEINE FRAGE: Wo lebst du gerade ohne Mass -- und welcher Preis ist '
            'dafür fällig?';
      case 16:
        return '$name, die Karma-Zahl 16 ist die Lektion der EGO-DEMUTIGUNG. '
            'Sie ist die intensivste der vier Karma-Zahlen: "Du hast in früheren '
            'Zyklen überhebliches Ego gelebt -- in diesem Leben wird das Ego '
            'gebrochen, damit etwas Wahreres entstehen kann."\n\n'
            'WAS DAS PRAKTISCH HEISST:\n'
            '• Plötzliche Brüche sind möglich -- Karriere-Knicke, Beziehungs-'
            'Verluste, Image-Schaden. Sie sind keine Strafe, sondern Reinigung.\n'
            '• Was du verloren hast, war oft Identifikation mit Äußerem.\n'
            '• Die 16 macht dich nicht klein -- sie macht dich echt. Wer das '
            'aushält, wird tief weise.\n\n'
            'DEINE FRAGE: Welcher Bruch fühlte sich wie eine Katastrophe an -- '
            'und was hat er dir freigeräumt, das jetzt erst Platz haben darf?';
      case 19:
        return '$name, die Karma-Zahl 19 ist die Lektion der WAHREN UNABHÄNGIG-'
            'KEIT. Klassisch: "Du hast in früheren Zyklen Macht oder '
            'Eigenständigkeit missbraucht -- in diesem Leben lernst du, allein '
            'zu stehen, ohne über andere zu herrschen."\n\n'
            'WAS DAS PRAKTISCH HEISST:\n'
            '• Du wirst in Lebens-Situationen geworfen, in denen niemand für '
            'dich entscheidet. Du musst selbst entscheiden.\n'
            '• Macht-Missbrauch (auch subtil: Kontrolle in Beziehungen) wird '
            'sich rasch rächen.\n'
            '• Wenn du echt eigenständig wirst -- frei von Anlehnung, aber '
            'auch frei von Herrschsucht -- wirst du zum natürlichen Anker '
            'für andere.\n\n'
            'DEINE FRAGE: Wo erlaubst du anderen, deine Entscheidungen zu '
            'treffen -- oder wo versuchst du, die Entscheidungen anderer zu '
            'kontrollieren?';
      default:
        return '$name, deine Karma-Zahl $number zeigt eine wichtige Lebenslektion. '
            'Beobachte, welche Themen sich in deinem Leben wiederholen -- dort '
            'liegt die Lektion verborgen.';
    }
  }

  String _getKarmaNumberMeaning(int number) {
    switch (number) {
      case 13:
        return 'Transformation durch Disziplin und Fokus';
      case 14:
        return 'Balance zwischen Freiheit und Verantwortung';
      case 16:
        return 'Ego-Transformation und spirituelles Erwachen';
      case 19:
        return 'Unabhängigkeit und Selbstständigkeit lernen';
      default:
        return 'Karmische Lernaufgabe';
    }
  }

  Color _getNumberColor(int number) {
    switch (number) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.yellow.shade700;
      case 4:
        return Colors.green;
      case 5:
        return Colors.blue;
      case 6:
        return Colors.indigo;
      case 7:
        return Colors.purple;
      case 8:
        return Colors.pink;
      case 9:
        return Colors.teal;
      case 11:
        return Colors.cyan;
      case 22:
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

  // ════════════════════════════════════════════════════════════════
  // 🚀 PERSONAL YEAR JOURNEY MAP METHODS (v44.1.0)
  // ════════════════════════════════════════════════════════════════

  /// Personal Year Journey von Hive laden
  Future<void> _loadPersonalYearJourney() async {
    if (_profile == null) return;

    if (_person != null) {
      // Computed only: the saved journey, milestones and diary are the user's.
      setState(() {
        _isLoadingJourney = false;
        _currentYearJourney = {
          'year': DateTime.now().year,
          'personalYear': _personalYear ?? 1,
        };
      });
      return;
    }

    setState(() => _isLoadingJourney = true);

    try {
      final now = DateTime.now();
      final currentYear = now.year;

      // Lade Year Journey aus Hive
      final journey = StorageService().getPersonalYearJourney(currentYear);

      if (journey != null) {
        setState(() => _currentYearJourney = journey);
      } else {
        // Erstelle neue Journey für dieses Jahr
        await _createPersonalYearJourney();
        if (!mounted) return;
      }

      // Lade Journal Entries
      final entries = StorageService().getNumerologyJournalEntries();
      setState(() => _journalEntries = entries);

      // Lade Milestones
      final milestones = StorageService().getNumerologyMilestones();
      setState(() => _milestones = milestones);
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
      if (mounted) setState(() => _isLoadingJourney = false);
    }
  }

  /// Monatliche Energien berechnen
  List<Map<String, dynamic>> _calculateMonthlyEnergies() {
    if (_profile == null) return [];

    final now = DateTime.now();
    final List<Map<String, dynamic>> months = [];

    for (int month = 1; month <= 12; month++) {
      final date = DateTime(now.year, month, 1);
      final monthEnergy =
          NumerologyEngine.calculatePersonalMonth(_profile!.birthDate, date);

      months.add({
        'month': month,
        'monthName': _getMonthName(month),
        'energy': monthEnergy,
        'theme': monthTexts(monthEnergy).$1,
        'isCurrent': month == now.month,
      });
    }

    return months;
  }

  /// Monatsname zurückgeben
  String _getMonthName(int month) {
    const months = [
      'Januar',
      'Februar',
      'März',
      'April',
      'Mai',
      'Juni',
      'Juli',
      'August',
      'September',
      'Oktober',
      'November',
      'Dezember'
    ];
    return months[month - 1];
  }

  /// Energie-Farbe basierend auf Nummer
  Color _getEnergyColor(int energy) {
    const colors = {
      1: Color(0xFFE74C3C), // Rot
      2: Color(0xFFE67E22), // Orange
      3: Color(0xFFF39C12), // Gelb
      4: Color(0xFF27AE60), // Grün
      5: Color(0xFF3498DB), // Blau
      6: Color(0xFFAC5DCC), // Lila
      7: Color(0xFF8E44AD), // Dunkel-Lila
      8: Color(0xFFBB85FF), // Gold
      9: Color(0xFF9E38FF), // Pink
      11: Color(0xFF00D3ED), // Cyan
      22: Color(0xFFFF5722), // Deep Orange
    };
    return colors[energy] ?? const Color(0xFFFFD700);
  }

  /// Mood Emoji
  String _getMoodEmoji(String mood) {
    const emojis = {
      'happy': '😊',
      'neutral': '😐',
      'sad': '😢',
      'excited': '🤩',
      'anxious': '😰',
      'peaceful': '😌',
    };
    return emojis[mood] ?? '😐';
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

// ══════════════════════════════════════════════════════════════════════
// v95: FormattedNumerologyText -- Markdown-Lite-Parser fuer schoene
// Darstellung der ausfuehrlichen Numerologie-Texte. Erkennt:
//   • UPPERCASE-Zeilen mit ':' am Ende -> Section-Pille
//   • Zeilen mit "DEINE FRAGE:" am Anfang -> Highlight-Quote-Box
//   • Zeilen mit "• " oder "- " am Anfang -> Bullet-Item
//   • Leerzeile -> Spacing
//   • Sonst: normaler Paragraph
// ══════════════════════════════════════════════════════════════════════
class _FormattedNumerologyText extends StatelessWidget {
  final String text;
  final Color accent;
  final double baseFontSize;

  const _FormattedNumerologyText({
    required this.text,
    required this.accent,
    this.baseFontSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    final blocks = _parse(text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: blocks,
    );
  }

  List<Widget> _parse(String input) {
    final widgets = <Widget>[];
    final lines = input.split('\n');
    final bulletBuffer = <String>[];
    final paragraphBuffer = <String>[];

    void flushParagraph() {
      if (paragraphBuffer.isEmpty) return;
      final p = paragraphBuffer.join(' ').trim();
      paragraphBuffer.clear();
      if (p.isEmpty) return;
      widgets.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          p,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.92),
            fontSize: baseFontSize,
            height: 1.6,
          ),
        ),
      ));
    }

    void flushBullets() {
      if (bulletBuffer.isEmpty) return;
      final items = bulletBuffer.toList();
      bulletBuffer.clear();
      widgets.add(Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: items
              .map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.only(top: 8, right: 10),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accent.withValues(alpha: 0.85),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            item,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.95),
                              fontSize: baseFontSize - 0.5,
                              height: 1.55,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ))
              .toList(),
        ),
      ));
    }

    for (final raw in lines) {
      final line = raw.trim();
      if (line.isEmpty) {
        flushParagraph();
        flushBullets();
        widgets.add(const SizedBox(height: 4));
        continue;
      }

      // Section-Pille: UPPERCASE-Zeile mit ':' am Ende
      if (_isSectionHeader(line)) {
        flushParagraph();
        flushBullets();
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: accent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: accent.withValues(alpha: 0.5)),
            ),
            child: Text(
              line.replaceAll(':', '').trim(),
              style: TextStyle(
                color: accent,
                fontSize: baseFontSize - 2.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 0,
              ),
            ),
          ),
        ));
        continue;
      }

      // DEINE FRAGE: Highlight-Box
      if (line.startsWith('DEINE FRAGE')) {
        flushParagraph();
        flushBullets();
        final body = line.contains(':')
            ? line.substring(line.indexOf(':') + 1).trim()
            : line;
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: const Color(0xFFBB85FF).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: const Border(
                left: BorderSide(color: Color(0xFFBB85FF), width: 3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(children: [
                  Icon(Icons.help_outline_rounded,
                      color: Color(0xFFBB85FF), size: 14),
                  SizedBox(width: 6),
                  Text('Deine Frage',
                      style: TextStyle(
                          color: Color(0xFFBB85FF),
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0)),
                ]),
                const SizedBox(height: 6),
                Text(body,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.5,
                        fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        ));
        continue;
      }

      // Bullet
      if (line.startsWith('• ') || line.startsWith('- ')) {
        flushParagraph();
        bulletBuffer.add(line.substring(2).trim());
        continue;
      }

      // Sonst Paragraph-Sammler
      flushBullets();
      paragraphBuffer.add(line);
    }

    flushParagraph();
    flushBullets();

    return widgets;
  }

  bool _isSectionHeader(String line) {
    // ALL-CAPS oder kombi mit Bindestrich, mit ':' am Ende und max 60 Zeichen
    if (line.length > 60) return false;
    if (!line.endsWith(':')) return false;
    final body = line.replaceAll(':', '').trim();
    if (body.isEmpty) return false;
    // Pruefen: keine Kleinbuchstaben drin (oder nur in 'und' o.ae.)
    final letters = body.replaceAll(RegExp(r'[^A-Za-zÄÖÜäöüß]'), '');
    if (letters.isEmpty) return false;
    final upper = letters.toUpperCase();
    return letters == upper;
  }
}
