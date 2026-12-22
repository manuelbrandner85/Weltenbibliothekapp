import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/services/moon_calculator.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_solar_system.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/transit_interpretations.dart';
import '../../services/natal_astrology_service.dart';
import '../../services/personal_transits.dart';
import '../../services/spirit_calculations/sterne_mond.dart';
import '../../services/storage_service.dart';
import '../../widgets/personal_transits_panel.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_emoji_icon.dart';
import '../../widgets/restriction_gate.dart';

// ═══════════════════════════════════════════════════════════════════════════
// PLANET CALCULATOR — vereinfachte astronomische Berechnungen (lokal, kein API)
// ═══════════════════════════════════════════════════════════════════════════

class PlanetCalculator {
  // Geocentric longitudes from the shared Meeus engine. The old mean-motion
  // heliocentric model put Venus/Mars signs off and never went retrograde.
  static const Map<String, String> _engineKey = {
    'Sonne': 'sun',
    'Mond': 'moon',
    'Merkur': 'mercury',
    'Venus': 'venus',
    'Mars': 'mars',
    'Jupiter': 'jupiter',
    'Saturn': 'saturn',
    'Uranus': 'uranus',
    'Neptun': 'neptune',
    'Pluto': 'pluto',
  };

  static double getPlanetDegree(String planet, DateTime date) {
    final jd = NatalAstrology.julianDayFromUtc(date.toUtc());
    return NatalAstrology.longitudesAtJd(jd)[_engineKey[planet] ?? 'sun'] ?? 0;
  }

  static String getZodiacSign(double degree) {
    const signs = [
      'Widder ♈',
      'Stier ♉',
      'Zwillinge ♊',
      'Krebs ♋',
      'Löwe ♌',
      'Jungfrau ♍',
      'Waage ♎',
      'Skorpion ♏',
      'Schütze ♐',
      'Steinbock ♑',
      'Wassermann ♒',
      'Fische ♓',
    ];
    return signs[(degree ~/ 30).clamp(0, 11)];
  }

  /// Grad innerhalb des Tierkreiszeichens (0–29°)
  static String getDegreeInSign(double degree) {
    final d = degree % 30;
    final deg = d.floor();
    final minutes = ((d - deg) * 60).floor();
    return "$deg°$minutes'";
  }

  /// Retrograd-Erkennung (vereinfacht: rückläufige Bewegung über 3 Tage)
  static bool isRetrograde(String planet, DateTime date) {
    final today = getPlanetDegree(planet, date);
    final before = getPlanetDegree(
      planet,
      date.subtract(const Duration(days: 3)),
    );
    var diff = today - before;
    if (diff > 180) diff -= 360;
    if (diff < -180) diff += 360;
    return diff < 0;
  }

  /// Mondphase 0=Neumond … 1=Vollmond (zyklisch)
  static double getMoonPhase(DateTime date) {
    return calculateMoonSnapshot(date.toUtc()).phaseAngle / 360;
  }

  static String getMoonPhaseName(DateTime date) =>
      switch (calculateMoonSnapshot(date.toUtc()).phaseKey) {
        'new_moon' => 'Neumond 🌑',
        'first_quarter' => 'Erstes Viertel 🌓',
        'full_moon' => 'Vollmond 🌕',
        'last_quarter' => 'Letztes Viertel 🌗',
        'waxing_crescent' || 'waxing_gibbous' => 'Zunehmend ☽',
        _ => 'Abnehmend ☾',
      };

  /// Planetare Aspekte: Winkel zwischen zwei Planeten (nur intern verwendet)
  static List<_Aspect> _getAspects(DateTime date) {
    final planetNames = _engineKey.keys.toList();
    final aspects = <_Aspect>[];
    const aspectDefs = [
      _AspectDef('Konjunktion', 0, 8, '☌', Color(0xFFFFD700)),
      _AspectDef('Sextil', 60, 6, '⚹', Color(0xFF66BB6A)),
      _AspectDef('Quadrat', 90, 8, '□', Color(0xFFEF5350)),
      _AspectDef('Trigon', 120, 8, '△', Color(0xFF42A5F5)),
      _AspectDef('Opposition', 180, 8, '☍', Color(0xFFEC407A)),
    ];

    for (int i = 0; i < planetNames.length; i++) {
      for (int j = i + 1; j < planetNames.length; j++) {
        final degA = getPlanetDegree(planetNames[i], date);
        final degB = getPlanetDegree(planetNames[j], date);
        var diff = (degA - degB).abs();
        if (diff > 180) diff = 360 - diff;

        for (final def in aspectDefs) {
          if ((diff - def.angle).abs() <= def.orb) {
            aspects.add(
              _Aspect(
                planet1: planetNames[i],
                planet2: planetNames[j],
                type: def.name,
                symbol: def.symbol,
                color: def.color,
                exactness: 1 - ((diff - def.angle).abs() / def.orb),
              ),
            );
            break;
          }
        }
      }
    }
    aspects.sort((a, b) => b.exactness.compareTo(a.exactness));
    return aspects.take(6).toList();
  }
}

class _AspectDef {
  final String name;
  final double angle;
  final double orb;
  final String symbol;
  final Color color;
  const _AspectDef(this.name, this.angle, this.orb, this.symbol, this.color);
}

class _Aspect {
  final String planet1;
  final String planet2;
  final String type;
  final String symbol;
  final Color color;
  final double exactness;
  const _Aspect({
    required this.planet1,
    required this.planet2,
    required this.type,
    required this.symbol,
    required this.color,
    required this.exactness,
  });
}

class _Eclipse {
  final DateTime date;
  final String type;
  final String name;
  final String region;
  final String meaning;
  _Eclipse({
    required this.date,
    required this.type,
    required this.name,
    required this.region,
    required this.meaning,
  });
}

// ═══════════════════════════════════════════════════════════════════════════
// PLANETARY TRANSIT SCREEN
// ═══════════════════════════════════════════════════════════════════════════

class PlanetaryTransitScreen extends StatefulWidget {
  const PlanetaryTransitScreen({super.key});

  @override
  State<PlanetaryTransitScreen> createState() => _PlanetaryTransitScreenState();
}

class _PlanetaryTransitScreenState extends State<PlanetaryTransitScreen>
    with TickerProviderStateMixin {
  // ── Animationen ──────────────────────────────────────────────────────────
  late final AnimationController _orbitCtrl;
  late final AnimationController _pulseCtrl;
  late final AnimationController _entryCtrl;
  late final Animation<double> _entryAnim;

  // ── State ────────────────────────────────────────────────────────────────
  // 0=Planeten, 1=Transite, 2=Finsternisse. The former tab "Energie" is now
  // part of the moon calendar ("Passt zu diesem Mond").
  int _tabIndex = 0;
  final DateTime _today = DateTime.now();

  /// Null while the profile loads and without a birth date.
  List<PersonalTransit>? _personal;
  bool _timeKnown = false;
  bool _loaded = false;

  // ── Farben ───────────────────────────────────────────────────────────────
  static const _bg = Color(0xFF070608);
  static const _card = Color(0xFF0E0C10);
  static const _purple = Color(0xFFCE31E8);
  static const _teal = Color(0xFF1EDCF4);
  static const _gold = Color(0xFFFFD54F);
  static const _retroRed = Color(0xFFEF5350);

  static const Map<String, String> _planetEmojis = {
    'Sonne': '☀️',
    'Mond': '🌙',
    'Merkur': '☿',
    'Venus': '♀',
    'Mars': '♂',
    'Jupiter': '♃',
    'Saturn': '♄',
    'Uranus': '♅',
    'Neptun': '♆',
    'Pluto': '♇',
  };

  static const Map<String, Color> _planetColors = {
    'Sonne': Color(0xFFFFD54F),
    'Mond': Color(0xFFE0E0E0),
    'Merkur': Color(0xFFB0BEC5),
    'Venus': Color(0xFFEC407A),
    'Mars': Color(0xFFEF5350),
    'Jupiter': Color(0xFFFF9800),
    'Saturn': Color(0xFFBCAAA4),
    'Uranus': Color(0xFF80DEEA),
    'Neptun': Color(0xFF42A5F5),
    'Pluto': Color(0xFFCE31E8),
  };

  static const Map<String, String> _planetMeanings = {
    'Sonne': 'Identität & Lebenskraft — dein essentielles Selbst',
    'Mond': 'Emotionen & Intuition — dein inneres Gefühlsleben',
    'Merkur': 'Kommunikation & Denken — Botschaften und Ideen',
    'Venus': 'Liebe & Schönheit — Beziehungen und Ästhetik',
    'Mars': 'Energie & Wille — Antrieb und Mut',
    'Jupiter': 'Expansion & Glück — Wachstum und Weisheit',
    'Saturn': 'Struktur & Karma — Lektionen und Verantwortung',
    'Uranus': 'Revolution & Intuition — Durchbrüche und Erwachen',
    'Neptun': 'Spiritualität & Illusion — Träume und Mitgefühl',
    'Pluto': 'Transformation & Macht — Tod und Wiedergeburt',
  };

  @override
  void initState() {
    super.initState();
    _orbitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _entryAnim = CurvedAnimation(
      parent: _entryCtrl,
      curve: Curves.easeOutCubic,
    );
    _entryCtrl.forward();
    _loadPersonal();
  }

  Future<void> _loadPersonal() async {
    final profile = await StorageService().loadEnergieProfile();
    if (!mounted) return;
    setState(() {
      _personal = transitsForProfile(profile, _today);
      _timeKnown = profile != null && birthTimeKnown(profile);
      _loaded = true;
    });
  }

  Widget _buildPersonal() {
    final list = _personal;
    if (!_loaded) return const SizedBox.shrink();
    if (list == null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: BirthDateHint(
          text: 'Trag es in dein Profil ein. Dann siehst du hier, was die '
              'Planeten heute für dich bedeuten.',
          onReturn: _loadPersonal,
        ),
      );
    }
    final demanding = transitsDemanding(list);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          PersonalTransitsPanel(transits: list, timeKnown: _timeKnown),
          const SizedBox(height: 12),
          SpiritForYou(
            meaning: transitMeaning(list),
            today: transitSchritt(list) ?? transitStep(list),
            question: 'Wo in deinem Alltag erkennst du das wieder?',
            source: 'Planeten & Transite',
            tool: demanding ? 'Meditation' : null,
            toolLabel: demanding ? 'Kurz meditieren' : null,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _orbitCtrl.dispose();
    _pulseCtrl.dispose();
    _entryCtrl.dispose();
    super.dispose();
  }

  // ── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg,
      body: Stack(
        children: [
          // Ambient Hintergrund
          _buildAmbientBg(),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                _buildTabBar(),
                Expanded(child: _buildBody()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmbientBg() {
    return AnimatedBuilder(
      animation: _pulseCtrl,
      builder: (_, __) => Stack(
        children: [
          Container(color: _bg),
          Positioned(
            top: -60,
            right: -40,
            child: _buildOrb(_purple, 220, 0.10 + _pulseCtrl.value * 0.04),
          ),
          Positioned(
            bottom: -80,
            left: -60,
            child: _buildOrb(_teal, 200, 0.08 + _pulseCtrl.value * 0.03),
          ),
          Positioned(
            top: 180,
            left: 60,
            child: _buildOrb(_gold, 120, 0.05 + _pulseCtrl.value * 0.03),
          ),
        ],
      ),
    );
  }

  Widget _buildOrb(Color color, double size, double opacity) {
    return Container(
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

  // ── Header ───────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return SizedBox(
      height: 262,
      child: FadeTransition(
        opacity: _entryAnim,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Row(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.pop(context),
                    child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.08),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.15),
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.white70,
                            size: 16,
                          ),
                        )),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Planeten & Transite',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        _buildDateBadge(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: WBSolarSystem(day: DateTime.now(), clock: _orbitCtrl),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Text(
                'Start: so stehen die Planeten heute. Dann im Zeitraffer.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateBadge() {
    final months = [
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
      'Dezember',
    ];
    final days = [
      'Montag',
      'Dienstag',
      'Mittwoch',
      'Donnerstag',
      'Freitag',
      'Samstag',
      'Sonntag',
    ];
    final weekday = days[_today.weekday - 1];
    final label =
        '$weekday, ${_today.day}. ${months[_today.month - 1]} ${_today.year}';
    return Text(
      label,
      style: const TextStyle(color: Colors.white70, fontSize: 14),
    );
  }

  // ── Tab Bar ───────────────────────────────────────────────────────────────
  Widget _buildTabBar() {
    const tabs = ['🪐 Planeten', '⚡ Transite', '🌒 Finsternisse'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final selected = _tabIndex == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _tabIndex = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: EdgeInsets.only(right: i < tabs.length - 1 ? 8 : 0),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  gradient: selected
                      ? LinearGradient(
                          colors: [
                            _purple.withValues(alpha: 0.7),
                            _teal.withValues(alpha: 0.4),
                          ],
                        )
                      : null,
                  color: selected ? null : Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected
                        ? _purple
                        : Colors.white.withValues(alpha: 0.12),
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    tabs[i],
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.white54,
                      fontSize: 14,
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── Body ──────────────────────────────────────────────────────────────────
  Widget _buildBody() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: switch (_tabIndex) {
        0 => _buildPlanetList(),
        1 => _buildTransitEvents(),
        _ => _buildEclipses(),
      },
    );
  }

  // ── TAB 3: Finsternisse-Kalender ─────────────────────────────────────────
  // Alle Finsternisse 2026-2040 nach NASA GSFC, SEdecade2021/2031 und
  // LEdecade2021/2031 (eclipse.gsfc.nasa.gov). Ab 2031 rechnet _sinn das
  // Zeichen zum Zeitpunkt der größten Finsternis aus.
  // Hinweis: kein `const` möglich — DateTime.utc() hat keinen const-Konstruktor.
  static final List<_Eclipse> _eclipses = [
    // 2026
    _Eclipse(
      date: _d(2026, 2, 17),
      type: 'Sonne (ringförmig)',
      name: 'Ringförmige Sonnenfinsternis über der Antarktis',
      region: 'Antarktis, teilweise Südamerika und Südafrika',
      meaning: 'Wassermann · Loslassen kollektiver Strukturen',
    ),
    _Eclipse(
      date: _d(2026, 3, 3),
      type: 'Mond (Total)',
      name: 'Totale Mondfinsternis',
      region: 'Ostasien, Australien, Pazifik, Amerika',
      meaning: 'Jungfrau · klare Erkenntnis durch Schatten',
    ),
    _Eclipse(
      date: _d(2026, 8, 12),
      type: 'Sonne (Total)',
      name: 'Totale Sonnenfinsternis über Spanien',
      region: 'Arktis, Grönland, Island, Spanien',
      meaning: 'Löwe · neue Identität sichtbar machen',
    ),
    _Eclipse(
      date: _d(2026, 8, 28),
      type: 'Mond (partiell)',
      name: 'Partielle Mondfinsternis',
      region: 'Ostpazifik, Amerika, Europa, Afrika',
      meaning: 'Fische · Auflösen alter Träume',
    ),
    // 2027
    _Eclipse(
      date: _d(2027, 2, 6),
      type: 'Sonne (ringförmig)',
      name: 'Ringförmige Sonnenfinsternis über dem Südatlantik',
      region: 'Chile, Argentinien, Atlantik',
      meaning: 'Wassermann · Innovation jenseits Konvention',
    ),
    _Eclipse(
      date: _d(2027, 2, 20),
      type: 'Mond (Halbschatten)',
      name: 'Halbschatten-Mondfinsternis',
      region: 'Amerika, Europa, Afrika, Asien',
      meaning: 'Jungfrau · Ordnung im Alltag prüfen',
    ),
    _Eclipse(
      date: _d(2027, 7, 18),
      type: 'Mond (Halbschatten)',
      name: 'Halbschatten-Mondfinsternis',
      region: 'Ostafrika, Asien, Australien, Pazifik',
      meaning: 'Steinbock · Ziele leise nachjustieren',
    ),
    _Eclipse(
      date: _d(2027, 8, 2),
      type: 'Sonne (Total)',
      name: 'Totale Sonnenfinsternis über Nordafrika',
      region: 'Marokko, Spanien, Algerien, Libyen, Ägypten, Saudi-Arabien',
      meaning: 'Löwe · seltene 6:23 Min Totalität',
    ),
    _Eclipse(
      date: _d(2027, 8, 17),
      type: 'Mond (Halbschatten)',
      name: 'Halbschatten-Mondfinsternis',
      region: 'Pazifik, Amerika',
      meaning: 'Wassermann · Platz in der Gemeinschaft',
    ),
    // 2028
    _Eclipse(
      date: _d(2028, 1, 12),
      type: 'Mond (partiell)',
      name: 'Partielle Mondfinsternis',
      region: 'Amerika, Europa, Afrika',
      meaning: 'Krebs · familiäre Wurzeln klären',
    ),
    _Eclipse(
      date: _d(2028, 1, 26),
      type: 'Sonne (ringförmig)',
      name: 'Ringförmige Sonnenfinsternis über Spanien',
      region: 'Ecuador, Peru, Brasilien, Spanien, Portugal',
      meaning: 'Wassermann · kollektives Erwachen',
    ),
    _Eclipse(
      date: _d(2028, 7, 6),
      type: 'Mond (partiell)',
      name: 'Partielle Mondfinsternis',
      region: 'Europa, Afrika, Asien, Australien',
      meaning: 'Steinbock · Verantwortung neu verteilen',
    ),
    _Eclipse(
      date: _d(2028, 7, 22),
      type: 'Sonne (Total)',
      name: 'Totale Sonnenfinsternis über Australien',
      region: 'Australien, Neuseeland',
      meaning: 'Krebs · emotionale Heimkehr',
    ),
    _Eclipse(
      date: _d(2028, 12, 31),
      type: 'Mond (Total)',
      name: 'Totale Mondfinsternis',
      region: 'Europa, Afrika, Asien, Australien, Pazifik',
      meaning: 'Krebs · Gefühle zum Jahreswechsel klären',
    ),
    // 2029
    _Eclipse(
      date: _d(2029, 1, 14),
      type: 'Sonne (partiell)',
      name: 'Partielle Sonnenfinsternis',
      region: 'Nord- und Mittelamerika',
      meaning: 'Steinbock · Strukturbruch',
    ),
    _Eclipse(
      date: _d(2029, 6, 12),
      type: 'Sonne (partiell)',
      name: 'Partielle Sonnenfinsternis',
      region: 'Arktis, Skandinavien, Alaska, Nordasien, Nordkanada',
      meaning: 'Zwillinge · Wahrheit aus mehreren Perspektiven',
    ),
    _Eclipse(
      date: _d(2029, 6, 26),
      type: 'Mond (Total)',
      name: 'Totale Mondfinsternis',
      region: 'Amerika, Europa, Afrika, Naher Osten',
      meaning: 'Steinbock · Karriere/Lebensaufgabe-Wendepunkt',
    ),
    _Eclipse(
      date: _d(2029, 7, 11),
      type: 'Sonne (partiell)',
      name: 'Partielle Sonnenfinsternis',
      region: 'Süden von Chile und Argentinien',
      meaning: 'Krebs · Geborgenheit neu finden',
    ),
    _Eclipse(
      date: _d(2029, 12, 5),
      type: 'Sonne (partiell)',
      name: 'Partielle Sonnenfinsternis',
      region: 'Süden von Chile und Argentinien, Antarktis',
      meaning: 'Schütze · Überzeugungen prüfen',
    ),
    _Eclipse(
      date: _d(2029, 12, 20),
      type: 'Mond (Total)',
      name: 'Totale Mondfinsternis',
      region: 'Amerika, Europa, Afrika, Asien',
      meaning: 'Zwillinge · Kommunikations-Klärung',
    ),
    // 2030
    _Eclipse(
      date: _d(2030, 6, 1),
      type: 'Sonne (ringförmig)',
      name: 'Ringförmige Sonnenfinsternis über Nordafrika',
      region:
          'Algerien, Tunesien, Griechenland, Türkei, Russland, Nordchina, Japan',
      meaning: 'Zwillinge · neue Lernfelder',
    ),
    _Eclipse(
      date: _d(2030, 6, 15),
      type: 'Mond (partiell)',
      name: 'Partielle Mondfinsternis',
      region: 'Europa, Afrika, Asien, Australien',
      meaning: 'Schütze · Sinn und Richtung klären',
    ),
    _Eclipse(
      date: _d(2030, 11, 25),
      type: 'Sonne (Total)',
      name: 'Totale Sonnenfinsternis über dem südlichen Afrika',
      region: 'Botswana, Südafrika, Australien',
      meaning: 'Schütze · Sinnsuche und Expansion',
    ),
    _Eclipse(
      date: _d(2030, 12, 9),
      type: 'Mond (Halbschatten)',
      name: 'Halbschatten-Mondfinsternis',
      region: 'Amerika, Europa, Afrika, Asien',
      meaning: 'Zwillinge · genau zuhören',
    ),
    // 2031
    _Eclipse(
      date: _d(2031, 5, 7),
      type: 'Mond (Halbschatten)',
      name: 'Halbschatten-Mondfinsternis',
      region: 'Amerika, Europa, Afrika',
      meaning: _sinn(DateTime.utc(2031, 5, 7, 3, 52), sonne: false),
    ),
    _Eclipse(
      date: _d(2031, 5, 21),
      type: 'Sonne (ringförmig)',
      name: 'Ringförmige Sonnenfinsternis (5 Min 26 Sek)',
      region: 'Afrika, Südasien, Indonesien, Australien',
      meaning: _sinn(DateTime.utc(2031, 5, 21, 7, 16), sonne: true),
    ),
    _Eclipse(
      date: _d(2031, 6, 5),
      type: 'Mond (Halbschatten)',
      name: 'Halbschatten-Mondfinsternis',
      region: 'Indonesien, Australien, Pazifik',
      meaning: _sinn(DateTime.utc(2031, 6, 5, 11, 45), sonne: false),
    ),
    _Eclipse(
      date: _d(2031, 10, 30),
      type: 'Mond (Halbschatten)',
      name: 'Halbschatten-Mondfinsternis',
      region: 'Amerika',
      meaning: _sinn(DateTime.utc(2031, 10, 30, 7, 47), sonne: false),
    ),
    _Eclipse(
      date: _d(2031, 11, 14),
      type: 'Sonne (hybrid)',
      name: 'Hybride Sonnenfinsternis',
      region: 'Pazifik, südliche USA, Mittelamerika, Nordwesten Südamerikas',
      meaning: _sinn(DateTime.utc(2031, 11, 14, 21, 8), sonne: true),
    ),
    // 2032
    _Eclipse(
      date: _d(2032, 4, 25),
      type: 'Mond (Total)',
      name: 'Totale Mondfinsternis',
      region: 'Ostafrika, Asien, Australien, Pazifik',
      meaning: _sinn(DateTime.utc(2032, 4, 25, 15, 15), sonne: false),
    ),
    _Eclipse(
      date: _d(2032, 5, 9),
      type: 'Sonne (ringförmig)',
      name: 'Ringförmige Sonnenfinsternis (0 Min 22 Sek)',
      region: 'Südliches Südamerika, südliches Afrika',
      meaning: _sinn(DateTime.utc(2032, 5, 9, 13, 27), sonne: true),
    ),
    _Eclipse(
      date: _d(2032, 10, 18),
      type: 'Mond (Total)',
      name: 'Totale Mondfinsternis',
      region: 'Afrika, Europa, Asien, Australien',
      meaning: _sinn(DateTime.utc(2032, 10, 18, 19, 4), sonne: false),
    ),
    _Eclipse(
      date: _d(2032, 11, 3),
      type: 'Sonne (partiell)',
      name: 'Partielle Sonnenfinsternis',
      region: 'Asien',
      meaning: _sinn(DateTime.utc(2032, 11, 3, 5, 34), sonne: true),
    ),
    // 2033
    _Eclipse(
      date: _d(2033, 3, 30),
      type: 'Sonne (Total)',
      name: 'Totale Sonnenfinsternis (2 Min 37 Sek)',
      region: 'Nordamerika',
      meaning: _sinn(DateTime.utc(2033, 3, 30, 18, 3), sonne: true),
    ),
    _Eclipse(
      date: _d(2033, 4, 14),
      type: 'Mond (Total)',
      name: 'Totale Mondfinsternis',
      region: 'Europa, Afrika, Asien, Australien',
      meaning: _sinn(DateTime.utc(2033, 4, 14, 19, 14), sonne: false),
    ),
    _Eclipse(
      date: _d(2033, 9, 23),
      type: 'Sonne (partiell)',
      name: 'Partielle Sonnenfinsternis',
      region: 'Südliches Südamerika, Antarktis',
      meaning: _sinn(DateTime.utc(2033, 9, 23, 13, 55), sonne: true),
    ),
    _Eclipse(
      date: _d(2033, 10, 8),
      type: 'Mond (Total)',
      name: 'Totale Mondfinsternis',
      region: 'Asien, Australien, Pazifik, Amerika',
      meaning: _sinn(DateTime.utc(2033, 10, 8, 10, 56), sonne: false),
    ),
    // 2034
    _Eclipse(
      date: _d(2034, 3, 20),
      type: 'Sonne (Total)',
      name: 'Totale Sonnenfinsternis (4 Min 09 Sek)',
      region: 'Afrika, Europa, Westasien',
      meaning: _sinn(DateTime.utc(2034, 3, 20, 10, 19), sonne: true),
    ),
    _Eclipse(
      date: _d(2034, 4, 3),
      type: 'Mond (Halbschatten)',
      name: 'Halbschatten-Mondfinsternis',
      region: 'Europa, Afrika, Asien, Australien',
      meaning: _sinn(DateTime.utc(2034, 4, 3, 19, 7), sonne: false),
    ),
    _Eclipse(
      date: _d(2034, 9, 12),
      type: 'Sonne (ringförmig)',
      name: 'Ringförmige Sonnenfinsternis (2 Min 58 Sek)',
      region: 'Mittelamerika, Südamerika',
      meaning: _sinn(DateTime.utc(2034, 9, 12, 16, 19), sonne: true),
    ),
    _Eclipse(
      date: _d(2034, 9, 28),
      type: 'Mond (partiell)',
      name: 'Partielle Mondfinsternis',
      region: 'Amerika, Europa, Afrika',
      meaning: _sinn(DateTime.utc(2034, 9, 28, 2, 48), sonne: false),
    ),
    // 2035
    _Eclipse(
      date: _d(2035, 2, 22),
      type: 'Mond (Halbschatten)',
      name: 'Halbschatten-Mondfinsternis',
      region: 'Ostasien, Pazifik, Amerika',
      meaning: _sinn(DateTime.utc(2035, 2, 22, 9, 6), sonne: false),
    ),
    _Eclipse(
      date: _d(2035, 3, 9),
      type: 'Sonne (ringförmig)',
      name: 'Ringförmige Sonnenfinsternis (0 Min 48 Sek)',
      region: 'Australien, Neuseeland, Südpazifik, Mexiko, Antarktis',
      meaning: _sinn(DateTime.utc(2035, 3, 9, 23, 6), sonne: true),
    ),
    _Eclipse(
      date: _d(2035, 8, 19),
      type: 'Mond (partiell)',
      name: 'Partielle Mondfinsternis',
      region: 'Amerika, Europa, Afrika, Naher Osten',
      meaning: _sinn(DateTime.utc(2035, 8, 19, 1, 12), sonne: false),
    ),
    _Eclipse(
      date: _d(2035, 9, 2),
      type: 'Sonne (Total)',
      name: 'Totale Sonnenfinsternis (2 Min 54 Sek)',
      region: 'Ostasien, Pazifik',
      meaning: _sinn(DateTime.utc(2035, 9, 2, 1, 57), sonne: true),
    ),
    // 2036
    _Eclipse(
      date: _d(2036, 2, 11),
      type: 'Mond (Total)',
      name: 'Totale Mondfinsternis',
      region: 'Amerika, Europa, Afrika, Asien, Westaustralien',
      meaning: _sinn(DateTime.utc(2036, 2, 11, 22, 13), sonne: false),
    ),
    _Eclipse(
      date: _d(2036, 2, 27),
      type: 'Sonne (partiell)',
      name: 'Partielle Sonnenfinsternis',
      region: 'Antarktis, Südaustralien, Neuseeland',
      meaning: _sinn(DateTime.utc(2036, 2, 27, 4, 47), sonne: true),
    ),
    _Eclipse(
      date: _d(2036, 7, 23),
      type: 'Sonne (partiell)',
      name: 'Partielle Sonnenfinsternis',
      region: 'Südatlantik',
      meaning: _sinn(DateTime.utc(2036, 7, 23, 10, 32), sonne: true),
    ),
    _Eclipse(
      date: _d(2036, 8, 7),
      type: 'Mond (Total)',
      name: 'Totale Mondfinsternis',
      region: 'Amerika, Europa, Afrika, Westasien',
      meaning: _sinn(DateTime.utc(2036, 8, 7, 2, 53), sonne: false),
    ),
    _Eclipse(
      date: _d(2036, 8, 21),
      type: 'Sonne (partiell)',
      name: 'Partielle Sonnenfinsternis',
      region: 'Alaska, Kanada, Arktis, Westeuropa, Nordwestafrika',
      meaning: _sinn(DateTime.utc(2036, 8, 21, 17, 26), sonne: true),
    ),
    // 2037
    _Eclipse(
      date: _d(2037, 1, 16),
      type: 'Sonne (partiell)',
      name: 'Partielle Sonnenfinsternis',
      region: 'Nordafrika, Europa, Naher Osten, Westasien',
      meaning: _sinn(DateTime.utc(2037, 1, 16, 9, 49), sonne: true),
    ),
    _Eclipse(
      date: _d(2037, 1, 31),
      type: 'Mond (Total)',
      name: 'Totale Mondfinsternis',
      region: 'Osteuropa, Ostafrika, Asien, Australien, Pazifik, Nordamerika',
      meaning: _sinn(DateTime.utc(2037, 1, 31, 14, 2), sonne: false),
    ),
    _Eclipse(
      date: _d(2037, 7, 13),
      type: 'Sonne (Total)',
      name: 'Totale Sonnenfinsternis (3 Min 58 Sek)',
      region: 'Indonesien, Australien, Pazifik',
      meaning: _sinn(DateTime.utc(2037, 7, 13, 2, 41), sonne: true),
    ),
    _Eclipse(
      date: _d(2037, 7, 27),
      type: 'Mond (partiell)',
      name: 'Partielle Mondfinsternis',
      region: 'Amerika, Europa, Afrika',
      meaning: _sinn(DateTime.utc(2037, 7, 27, 4, 10), sonne: false),
    ),
    // 2038
    _Eclipse(
      date: _d(2038, 1, 5),
      type: 'Sonne (ringförmig)',
      name: 'Ringförmige Sonnenfinsternis (3 Min 18 Sek)',
      region:
          'Östliches Nordamerika, nördliches Südamerika, Atlantik, Afrika, Europa',
      meaning: _sinn(DateTime.utc(2038, 1, 5, 13, 47), sonne: true),
    ),
    _Eclipse(
      date: _d(2038, 1, 21),
      type: 'Mond (Halbschatten)',
      name: 'Halbschatten-Mondfinsternis',
      region: 'Amerika, Europa, Afrika',
      meaning: _sinn(DateTime.utc(2038, 1, 21, 3, 50), sonne: false),
    ),
    _Eclipse(
      date: _d(2038, 6, 17),
      type: 'Mond (Halbschatten)',
      name: 'Halbschatten-Mondfinsternis',
      region:
          'Östliches Nordamerika, Mittel- und Südamerika, Afrika, Westeuropa',
      meaning: _sinn(DateTime.utc(2038, 6, 17, 2, 45), sonne: false),
    ),
    _Eclipse(
      date: _d(2038, 7, 2),
      type: 'Sonne (ringförmig)',
      name: 'Ringförmige Sonnenfinsternis (1 Min 00 Sek)',
      region:
          'Nord- und Mittelamerika, Südamerika, Afrika, Europa, Naher Osten',
      meaning: _sinn(DateTime.utc(2038, 7, 2, 13, 33), sonne: true),
    ),
    _Eclipse(
      date: _d(2038, 7, 16),
      type: 'Mond (Halbschatten)',
      name: 'Halbschatten-Mondfinsternis',
      region: 'Australien, Ostasien, Pazifik, westliches Amerika',
      meaning: _sinn(DateTime.utc(2038, 7, 16, 11, 36), sonne: false),
    ),
    _Eclipse(
      date: _d(2038, 12, 11),
      type: 'Mond (Halbschatten)',
      name: 'Halbschatten-Mondfinsternis',
      region: 'Europa, Afrika, Asien, Australien',
      meaning: _sinn(DateTime.utc(2038, 12, 11, 17, 45), sonne: false),
    ),
    _Eclipse(
      date: _d(2038, 12, 26),
      type: 'Sonne (Total)',
      name: 'Totale Sonnenfinsternis (2 Min 18 Sek)',
      region:
          'Südostasien, Indonesien, Australien, Neuseeland, Südpazifik, Antarktis',
      meaning: _sinn(DateTime.utc(2038, 12, 26, 1, 0), sonne: true),
    ),
    // 2039
    _Eclipse(
      date: _d(2039, 6, 6),
      type: 'Mond (partiell)',
      name: 'Partielle Mondfinsternis',
      region: 'Europa, Afrika, Asien, Australien',
      meaning: _sinn(DateTime.utc(2039, 6, 6, 18, 54), sonne: false),
    ),
    _Eclipse(
      date: _d(2039, 6, 21),
      type: 'Sonne (ringförmig)',
      name: 'Ringförmige Sonnenfinsternis (4 Min 05 Sek)',
      region: 'Nordamerika, Westeuropa',
      meaning: _sinn(DateTime.utc(2039, 6, 21, 17, 13), sonne: true),
    ),
    _Eclipse(
      date: _d(2039, 11, 30),
      type: 'Mond (partiell)',
      name: 'Partielle Mondfinsternis',
      region: 'Europa, Afrika, Asien, Australien, Pazifik',
      meaning: _sinn(DateTime.utc(2039, 11, 30, 16, 56), sonne: false),
    ),
    _Eclipse(
      date: _d(2039, 12, 15),
      type: 'Sonne (Total)',
      name: 'Totale Sonnenfinsternis (1 Min 51 Sek)',
      region: 'Südliches Südamerika, Antarktis',
      meaning: _sinn(DateTime.utc(2039, 12, 15, 16, 24), sonne: true),
    ),
    // 2040
    _Eclipse(
      date: _d(2040, 5, 11),
      type: 'Sonne (partiell)',
      name: 'Partielle Sonnenfinsternis',
      region: 'Australien, Neuseeland, Antarktis',
      meaning: _sinn(DateTime.utc(2040, 5, 11, 3, 43), sonne: true),
    ),
    _Eclipse(
      date: _d(2040, 5, 26),
      type: 'Mond (Total)',
      name: 'Totale Mondfinsternis',
      region: 'Ostasien, Australien, Pazifik, westliches Amerika',
      meaning: _sinn(DateTime.utc(2040, 5, 26, 11, 46), sonne: false),
    ),
    _Eclipse(
      date: _d(2040, 11, 4),
      type: 'Sonne (partiell)',
      name: 'Partielle Sonnenfinsternis',
      region: 'Nord- und Mittelamerika',
      meaning: _sinn(DateTime.utc(2040, 11, 4, 19, 9), sonne: true),
    ),
    _Eclipse(
      date: _d(2040, 11, 18),
      type: 'Mond (Total)',
      name: 'Totale Mondfinsternis',
      region: 'Östliches Amerika, Europa, Afrika, Asien, Australien',
      meaning: _sinn(DateTime.utc(2040, 11, 18, 19, 5), sonne: false),
    ),
  ];

  static const _zeichen = [
    'Widder',
    'Stier',
    'Zwillinge',
    'Krebs',
    'Löwe',
    'Jungfrau',
    'Waage',
    'Skorpion',
    'Schütze',
    'Steinbock',
    'Wassermann',
    'Fische',
  ];
  static const _anfang = [
    'Mut für einen eigenen Anfang',
    'Sicherheit neu aufbauen',
    'neue Gespräche und Ideen',
    'ein Zuhause im Inneren finden',
    'dich zeigen, wie du bist',
    'Ordnung im Alltag neu setzen',
    'Beziehungen neu ausrichten',
    'tief Verborgenes anschauen',
    'einen neuen Sinn suchen',
    'Ziele neu festlegen',
    'neue Wege mit anderen',
    'Träume ernst nehmen',
  ];
  static const _abschluss = [
    'Ungeduld loslassen',
    'Festhalten lösen',
    'Gerede und Unruhe abschließen',
    'alte Gefühle verabschieden',
    'Stolz ablegen',
    'Perfektion loslassen',
    'faule Kompromisse beenden',
    'Kontrolle abgeben',
    'leere Versprechen beenden',
    'starre Pflichten lösen',
    'Distanz überprüfen',
    'Flucht in Träume beenden',
  ];

  /// Sign and theme of an eclipse at [utc]: the Sun's sign for a solar
  /// eclipse, the Moon's sign for a lunar one.
  static String _sinn(DateTime utc, {required bool sonne}) {
    final s = calculateMoonSnapshot(utc);
    final laenge = sonne ? s.sunLongitude : s.moonLongitude;
    final i = (laenge % 360 ~/ 30).clamp(0, 11);
    return '${_zeichen[i]} · ${sonne ? _anfang[i] : _abschluss[i]}';
  }

  static DateTime _d(int y, int m, int d) => DateTime.utc(y, m, d);

  Widget _buildEclipses() {
    final upcoming = _eclipses
        .where((e) => e.date.isAfter(_today.subtract(const Duration(days: 1))))
        .toList();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: upcoming.length + (upcoming.isEmpty ? 2 : 1),
      itemBuilder: (_, i) {
        if (i == 1 && upcoming.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(8),
            child: Text(
              'Die gespeicherten Finsternisse sind alle vorbei. Neue Daten '
              'kommen mit einer späteren Version der App.',
              style: TextStyle(color: Colors.white, fontSize: 15, height: 1.5),
            ),
          );
        }
        if (i == 0) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: LinearGradient(
                colors: [
                  _purple.withValues(alpha: 0.25),
                  _teal.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _purple.withValues(alpha: 0.4)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Finsternisse bis 2040',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Sonnen- und Mondfinsternisse gelten in der Astrologie als '
                  'Wendepunkte, deren Wirkung etwa sechs Monate dauern soll. Die '
                  'Daten stammen aus dem Finsternis-Katalog der NASA (GSFC) und '
                  'reichen in dieser App bis Ende 2040. Das Sternzeichen '
                  'gilt für den Moment der größten Finsternis.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          );
        }
        final e = upcoming[i - 1];
        final isSolar = e.type.startsWith('Sonne');
        final daysUntil = e.date.difference(_today).inDays;
        final color = isSolar ? _gold : _purple;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    isSolar ? '☀️' : '🌑',
                    style: const TextStyle(fontSize: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          e.type,
                          style: TextStyle(
                            color: color,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${e.date.day}.${e.date.month}.${e.date.year}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        daysUntil == 0 ? 'heute' : 'in $daysUntil Tagen',
                        style: TextStyle(color: color, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${e.region}',
                style: const TextStyle(color: Colors.white60, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                e.meaning,
                style: TextStyle(
                  color: color.withValues(alpha: 0.9),
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── TAB 0: Planetenliste ──────────────────────────────────────────────────
  Widget _buildPlanetList() {
    final planetNames = PlanetCalculator._engineKey.keys.toList();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: planetNames.length + 1,
      itemBuilder: (_, i) {
        if (i == 0) return _buildPersonal();
        final name = planetNames[i - 1];
        final degree = PlanetCalculator.getPlanetDegree(name, _today);
        final sign = PlanetCalculator.getZodiacSign(degree);
        final degStr = PlanetCalculator.getDegreeInSign(degree);
        final retro = PlanetCalculator.isRetrograde(name, _today);
        final color = _planetColors[name]!;
        final emoji = _planetEmojis[name]!;
        final meaning = _planetMeanings[name]!;

        return FadeTransition(
          opacity: _entryAnim,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: _card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: retro
                    ? _retroRed.withValues(alpha: 0.5)
                    : color.withValues(alpha: 0.25),
                width: retro ? 1.5 : 1,
              ),
              boxShadow: retro
                  ? [
                      BoxShadow(
                        color: _retroRed.withValues(alpha: 0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: color.withValues(alpha: 0.10),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Planet-Orb
                  Container(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: WBEmojiIcon(emoji, size: 34),
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (retro) _buildRetroGrade(),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${imZeichenName(sign)}  ·  $degStr',
                          style: TextStyle(
                            color: color.withValues(alpha: 0.9),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          meaning,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 14,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRetroGrade() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _retroRed.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _retroRed.withValues(alpha: 0.5)),
      ),
      child: const Text(
        '℞ Rückläufig',
        style: TextStyle(
          color: Color(0xFFEF9A9A),
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ── TAB 1: Transit-Events ─────────────────────────────────────────────────
  Widget _buildTransitEvents() {
    final moonPhase = PlanetCalculator.getMoonPhase(_today);
    final moonPhaseName = PlanetCalculator.getMoonPhaseName(_today);
    final aspects = PlanetCalculator._getAspects(_today);

    // Retrograde Planeten
    final retrogrades = PlanetCalculator._engineKey.keys
        .where((p) => PlanetCalculator.isRetrograde(p, _today))
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      physics: const BouncingScrollPhysics(),
      children: [
        // Mondphase
        _buildSectionHeader('Mondphase heute'),
        _buildMoonPhaseCard(moonPhase, moonPhaseName),
        const SizedBox(height: 16),

        // Planetare Aspekte
        _buildSectionHeader('Aktuelle Aspekte'),
        if (aspects.isEmpty)
          _buildEmptyCard('Keine markanten Aspekte heute')
        else
          ...aspects.map((a) => _buildAspectCard(a)),
        const SizedBox(height: 16),

        // Retrograde Planeten
        _buildSectionHeader('℞ Rückläufige Planeten'),
        if (retrogrades.isEmpty)
          _buildEmptyCard('Kein Planet ist derzeit rückläufig')
        else
          ...retrogrades.map((p) => _buildRetroCard(p)),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildMoonPhaseCard(double phase, String phaseName) {
    final illumination = (1 - math.cos(2 * math.pi * phase)) / 2 * 100;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(
          colors: [
            const Color(0xFF1E1922),
            const Color(0xFF231D28).withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE0E0E0).withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Text(
            const [
              '🌑',
              '🌒',
              '🌓',
              '🌔',
              '🌕',
              '🌖',
              '🌗',
              '🌘'
            ][(phase * 8).round() % 8],
            style: const TextStyle(fontSize: 46),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  phaseName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Beleuchtung: ${illumination.toStringAsFixed(0)}%',
                  style: const TextStyle(color: Colors.white54, fontSize: 14),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: illumination / 100,
                    backgroundColor: Colors.white.withValues(alpha: 0.1),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFFE0E0E0),
                    ),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAspectCard(_Aspect aspect) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: aspect.color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: WBCoinDecoration(aspect.color),
            child: Center(
              child: Text(
                aspect.symbol,
                style: TextStyle(
                  color: WBCoinDecoration.ink,
                  fontSize: 16,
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
                  '${aspect.planet1} ${aspect.symbol} ${aspect.planet2}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  aspect.type,
                  style: TextStyle(
                    color: aspect.color.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          // Exaktheits-Indikator
          Column(
            children: [
              Text(
                '${(aspect.exactness * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  color: aspect.color,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'exakt',
                style: TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRetroCard(String planet) {
    final planetColor = _planetColors[planet]!;
    final emoji = _planetEmojis[planet]!;
    final degree = PlanetCalculator.getPlanetDegree(planet, _today);
    final sign = PlanetCalculator.getZodiacSign(degree);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _retroRed.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(color: _retroRed.withValues(alpha: 0.10), blurRadius: 8),
          BoxShadow(color: planetColor.withValues(alpha: 0.06), blurRadius: 4),
        ],
      ),
      child: Row(
        children: [
          WBEmojiIcon(emoji, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$planet rückläufig',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  planet == 'Merkur'
                      ? '${imZeichenName(sign)}. ${transitInterpretations['mercury-retro']!.body}'
                      : '${imZeichenName(sign)} — Rückblick & Revision',
                  style: const TextStyle(color: Colors.white54, fontSize: 14),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: _retroRed.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _retroRed.withValues(alpha: 0.5)),
            ),
            child: const Text(
              '℞',
              style: TextStyle(
                color: Color(0xFFEF9A9A),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCard(String message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_outline, color: Colors.white30, size: 20),
          const SizedBox(width: 10),
          Text(
            message,
            style: const TextStyle(color: Colors.white60, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// ORBITAL PAINTER — animierter Planeten-Header
// ═══════════════════════════════════════════════════════════════════════════
