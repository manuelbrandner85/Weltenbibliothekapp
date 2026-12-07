import 'package:weltenbibliothek/services/moon_calculator.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/transit_interpretations.dart';
import '../../services/natal_astrology_service.dart';
import '../../services/personal_transits.dart';
import '../../services/storage_service.dart';
import '../../widgets/personal_transits_panel.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_emoji_icon.dart';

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

  static String getMoonPhaseName(double phase) {
    if (phase < 0.0625 || phase > 0.9375) return 'Neumond 🌑';
    if (phase < 0.1875) return 'Zunehmend ☽';
    if (phase < 0.3125) return 'Erstes Viertel 🌓';
    if (phase < 0.4375) return 'Zunehmend ☽';
    if (phase < 0.5625) return 'Vollmond 🌕';
    if (phase < 0.6875) return 'Abnehmend ☾';
    if (phase < 0.8125) return 'Letztes Viertel 🌗';
    return 'Abnehmend ☾';
  }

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
  int _tabIndex = 0; // 0=Planeten, 1=Transite, 2=Energie-Prognose
  final DateTime _today = DateTime.now();

  /// Null while the profile loads and without a birth date.
  List<PersonalTransit>? _personal;
  bool _timeKnown = false;
  bool _loaded = false;

  // ── Farben ───────────────────────────────────────────────────────────────
  static const _bg = Color(0xFF070608);
  static const _card = Color(0xFF0E0C10);
  static const _purple = Color(0xFFAB47BC);
  static const _teal = Color(0xFF26C6DA);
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
    'Pluto': Color(0xFFAB47BC),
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
            today: transitStep(list),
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
  Widget build(BuildContext context) {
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
      height: 200,
      child: Stack(
        children: [
          // Orbital-Animation
          AnimatedBuilder(
            animation: _orbitCtrl,
            builder: (_, __) => CustomPaint(
              painter: _OrbitalPainter(
                progress: _orbitCtrl.value,
                pulseProgress: _pulseCtrl.value,
              ),
              child: const SizedBox.expand(),
            ),
          ),
          // Gradient-Fade unten
          Container(
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, _bg],
                stops: const [0.5, 1.0],
              ),
            ),
          ),
          // Text-Inhalt
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: FadeTransition(
              opacity: _entryAnim,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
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
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Planeten & Transite',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildDateBadge(),
                  const SizedBox(height: 8),
                  const Text(
                    'Kosmische Einflüsse — heute',
                    style: TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _purple.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _purple.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // ── Tab Bar ───────────────────────────────────────────────────────────────
  Widget _buildTabBar() {
    const tabs = ['🪐 Planeten', '⚡ Transite', '✨ Energie', '🌒 Finsternisse'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: List.generate(4, (i) {
          final selected = _tabIndex == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _tabIndex = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: EdgeInsets.only(right: i < 3 ? 8 : 0),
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
        2 => _buildEnergyForecast(),
        _ => _buildEclipses(),
      },
    );
  }

  // ── TAB 3: Finsternisse-Kalender ─────────────────────────────────────────
  // Alle Finsternisse 2026-2030 nach NASA GSFC, SEdecade2021 und LEdecade2021
  // (eclipse.gsfc.nasa.gov).
  // Hinweis: kein `const` möglich — DateTime.utc() hat keinen const-Konstruktor.
  static final List<_Eclipse> _eclipses = [
    // 2026
    _Eclipse(
      date: _d(2026, 2, 17),
      type: 'Sonne (ringförmig)',
      name: 'Antarktis-Sonnenfinsternis',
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
      name: 'Spanien-Total-Sonnenfinsternis',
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
      name: 'Süd-Atlantik-Ringförmige',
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
      name: 'Sahara-Total-Sonnenfinsternis',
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
      name: 'Ringförmige über Spanien',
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
      name: 'Australien-Total',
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
      name: 'Sahara-Ringförmige',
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
      name: 'Süd-Afrika-Total',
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
  ];

  static DateTime _d(int y, int m, int d) => DateTime.utc(y, m, d);

  Widget _buildEclipses() {
    final upcoming = _eclipses
        .where((e) => e.date.isAfter(_today.subtract(const Duration(days: 1))))
        .toList();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: upcoming.length + 1,
      itemBuilder: (_, i) {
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
                  'Finsternisse 2026-2030',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Sonnen- und Mondfinsternisse markieren astrologische Wendepunkte. '
                  'Daten aus NASA GSFC Eclipse Catalog. Wirkung ±6 Monate.',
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
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          color.withValues(alpha: 0.4),
                          color.withValues(alpha: 0.08),
                        ],
                      ),
                      border: Border.all(color: color.withValues(alpha: 0.5)),
                    ),
                    child: Center(
                      child: WBEmojiIcon(emoji, size: 22),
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
                          'im $sign  ·  $degStr',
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
                            color: Colors.white38,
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
    final moonPhaseName = PlanetCalculator.getMoonPhaseName(moonPhase);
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
          AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFE0E0E0)
                        .withValues(alpha: 0.4 + _pulseCtrl.value * 0.15),
                    const Color(0xFFE0E0E0).withValues(alpha: 0.05),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFE0E0E0)
                        .withValues(alpha: 0.2 + _pulseCtrl.value * 0.1),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  phase < 0.03 || phase > 0.97
                      ? '🌑'
                      : phase < 0.5
                          ? '🌙'
                          : '🌕',
                  style: const TextStyle(fontSize: 30),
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
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: aspect.color.withValues(alpha: 0.18),
              border: Border.all(color: aspect.color.withValues(alpha: 0.5)),
            ),
            child: Center(
              child: Text(
                aspect.symbol,
                style: TextStyle(
                  color: aspect.color,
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
                style: TextStyle(color: Colors.white38, fontSize: 12),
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
                      ? 'im $sign. ${transitInterpretations['mercury-retro']!.body}'
                      : 'im $sign — Rückblick & Revision',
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
            style: const TextStyle(color: Colors.white38, fontSize: 14),
          ),
        ],
      ),
    );
  }

  // ── TAB 2: Energie-Prognose ───────────────────────────────────────────────
  Widget _buildEnergyForecast() {
    final moonPhase = PlanetCalculator.getMoonPhase(_today);
    final moonSign = PlanetCalculator.getZodiacSign(
      PlanetCalculator.getPlanetDegree('Mond', _today),
    );
    final sunSign = PlanetCalculator.getZodiacSign(
      PlanetCalculator.getPlanetDegree('Sonne', _today),
    );

    final forecast = _generateForecast(moonPhase, moonSign, sunSign);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      physics: const BouncingScrollPhysics(),
      children: [
        _buildForecastHero(forecast),
        const SizedBox(height: 16),
        _buildSectionHeader('Tages-Energien'),
        ..._buildEnergyCards(moonPhase, moonSign),
        const SizedBox(height: 16),
        _buildSectionHeader('Empfehlungen für heute'),
        _buildRecommendations(moonPhase),
      ],
    );
  }

  Map<String, String> _generateForecast(
    double phase,
    String moonSign,
    String sunSign,
  ) {
    // Matrix: Mondphase × Mondzeichen → Botschaft
    final phaseKey = phase < 0.25
        ? 'new'
        : phase < 0.5
            ? 'waxing'
            : phase < 0.75
                ? 'full'
                : 'waning';
    final Map<String, Map<String, String>> matrix = {
      'new': {
        'default':
            'Neuanfänge liegen in der Luft. Pflanze heute die Samen deiner Wünsche.',
        'Widder ♈':
            'Mutige Impulse erwachen. Beginne etwas Neues mit Entschlossenheit.',
        'Stier ♉': 'Manifestiere materiellen Wohlstand. Setze konkrete Ziele.',
        'Zwillinge ♊':
            'Neue Gedanken strömen ein. Schreibe deine Visionen auf.',
        'Krebs ♋':
            'Emotionale Reinigung — lass Altes los und öffne dich für Neues.',
      },
      'waxing': {
        'default':
            'Deine Energie wächst. Nimm aktiv Schritte in Richtung deiner Träume.',
        'Löwe ♌': 'Strahlende Schöpferkraft. Zeige dich der Welt.',
        'Jungfrau ♍': 'Verfeinere deine Pläne mit Präzision und Hingabe.',
        'Waage ♎': 'Suche Harmonie und Balance in allen Beziehungen.',
        'Skorpion ♏':
            'Tiefe Transformation ist möglich. Tauche in dein Inneres.',
      },
      'full': {
        'default':
            'Vollmond — Höchste Energie. Ernte die Früchte deiner Arbeit.',
        'Schütze ♐': 'Expansion und Abenteuer. Folge deiner höheren Wahrheit.',
        'Steinbock ♑':
            'Struktur und Verantwortung — deine Ausdauer zahlt sich aus.',
        'Wassermann ♒': 'Revolutionäre Einsichten. Denke außerhalb der Box.',
        'Fische ♓':
            'Mystische Verbindung zum Universum. Meditation ist jetzt besonders kraftvoll.',
      },
      'waning': {
        'default': 'Loslassen und Reinigen. Räume auf was nicht mehr dient.',
        'Widder ♈': 'Beende begonnene Projekte mit Mut und Entschlossenheit.',
        'Stier ♉': 'Dankbarkeit für das Manifestierte. Schätze was du hast.',
        'Zwillinge ♊': 'Reflexion über deine Kommunikationsmuster.',
        'Krebs ♋': 'Emotionale Verarbeitung und Heilung der Vergangenheit.',
      },
    };

    final phaseMap = matrix[phaseKey]!;
    final message = phaseMap[moonSign] ?? phaseMap['default']!;

    return {
      'message': message,
      'moon_sign': moonSign,
      'sun_sign': sunSign,
      'phase': PlanetCalculator.getMoonPhaseName(phase),
    };
  }

  Widget _buildForecastHero(Map<String, String> forecast) {
    return AnimatedBuilder(
      animation: _pulseCtrl,
      builder: (_, __) => Container(
        padding: const EdgeInsets.all(20),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _purple.withValues(alpha: 0.4 + _pulseCtrl.value * 0.1),
              _teal.withValues(alpha: 0.2),
              _gold.withValues(alpha: 0.08),
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: _purple.withValues(alpha: 0.35 + _pulseCtrl.value * 0.1),
          ),
          boxShadow: [
            BoxShadow(
              color: _purple.withValues(alpha: 0.2 + _pulseCtrl.value * 0.1),
              blurRadius: 20,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '✨',
                  style: TextStyle(fontSize: 28 + _pulseCtrl.value * 4),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Energie-Prognose heute',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              forecast['message']!,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                height: 1.5,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _buildForecastBadge('${forecast['sun_sign']}', _gold),
                const SizedBox(width: 8),
                _buildForecastBadge(
                  '${forecast['moon_sign']}',
                  const Color(0xFFE0E0E0),
                ),
                const SizedBox(width: 8),
                _buildForecastBadge(forecast['phase']!, _purple),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForecastBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  List<Widget> _buildEnergyCards(double phase, String moonSign) {
    final energies = [
      {'icon': '🧘', 'title': 'Meditation', 'desc': _getMeditationTip(phase)},
      {'icon': '💫', 'title': 'Manifestation', 'desc': _getManifestTip(phase)},
      {'icon': '🌿', 'title': 'Heilpflanzen', 'desc': _getHerbTip(moonSign)},
      {'icon': '🎨', 'title': 'Kreativität', 'desc': _getCreativityTip(phase)},
    ];
    return energies
        .map(
          (e) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: _card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _purple.withValues(alpha: 0.18)),
            ),
            child: Row(
              children: [
                WBEmojiIcon(e['icon']!, size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e['title']!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        e['desc']!,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        )
        .toList();
  }

  String _getMeditationTip(double phase) {
    if (phase < 0.25) return 'Stille Meditation zum Setzen von Absichten';
    if (phase < 0.5) {
      return 'Dynamische Meditation — Energie in Bewegung bringen';
    }
    if (phase < 0.75) return 'Dankbarkeitsmeditation im Vollmond-Licht';
    return 'Loslassmeditation — was darf gehen?';
  }

  String _getManifestTip(double phase) {
    if (phase < 0.25) {
      return 'Schreibe deine Wünsche auf — Neumond lädt zum Säen ein';
    }
    if (phase < 0.5) return 'Handle aktiv — die Energie unterstützt Wachstum';
    if (phase < 0.75) return 'Vollende Projekte und ernte deine Arbeit';
    return 'Räume auf und mache Platz für Neues';
  }

  String _getHerbTip(String moonSign) {
    bool isIn(List<String> signs) => signs.any(moonSign.contains);
    if (isIn(const ['Stier', 'Jungfrau', 'Steinbock'])) {
      return 'Erd-Kräuter: Weihrauch, Myrthe, Rosmarin';
    }
    if (isIn(const ['Krebs', 'Skorpion', 'Fische'])) {
      return 'Wasser-Kräuter: Kamille, Lavendel, Jasmin';
    }
    if (isIn(const ['Widder', 'Löwe', 'Schütze'])) {
      return 'Feuer-Kräuter: Ingwer, Kardamom, Zimt';
    }
    return 'Luft-Kräuter: Pfefferminze, Salbei, Anis';
  }

  String _getCreativityTip(double phase) {
    if (phase < 0.25) return 'Vision-Boards erstellen und Träume visualisieren';
    if (phase < 0.5) return 'Aktive Schöpfung — mach deine Ideen real';
    if (phase < 0.75) return 'Feiere deine Kreationen — teile sie mit der Welt';
    return 'Reflektiere vergangene Werke — was hat dich bewegt?';
  }

  Widget _buildRecommendations(double phase) {
    final recs = phase < 0.5
        ? [
            '🌱 Neue Projekte starten',
            '📝 Absichten schriftlich festhalten',
            '🏃 Aktiv werden und Energie entfalten',
            '🌞 Kontakte knüpfen und vernetzen',
          ]
        : [
            '🧹 Aufräumen und loslassen',
            '🙏 Dankbarkeit praktizieren',
            '😴 Mehr Ruhe und Rückzug',
            '📖 Reflexion und innere Einkehr',
          ];
    return Column(
      children: recs
          .map(
            (r) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: _card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _teal.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Text(
                    r,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// ORBITAL PAINTER — animierter Planeten-Header
// ═══════════════════════════════════════════════════════════════════════════
class _OrbitalPainter extends CustomPainter {
  final double progress;
  final double pulseProgress;

  _OrbitalPainter({required this.progress, required this.pulseProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;

    final orbits = [
      _OrbitConfig(
        radius: 55,
        speed: 1.0,
        color: const Color(0xFFFFD54F),
        size: 6,
      ),
      _OrbitConfig(
        radius: 80,
        speed: 0.6,
        color: const Color(0xFFAB47BC),
        size: 5,
      ),
      _OrbitConfig(
        radius: 108,
        speed: 0.35,
        color: const Color(0xFF26C6DA),
        size: 4.5,
      ),
      _OrbitConfig(
        radius: 140,
        speed: 0.2,
        color: const Color(0xFFEC407A),
        size: 4,
      ),
    ];

    // Orbitlinien
    for (final o in orbits) {
      canvas.drawCircle(
        Offset(cx, cy),
        o.radius,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.06)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );
    }

    // Zentrum-Sonne
    final sunPulse = 14.0 + pulseProgress * 4;
    canvas.drawCircle(
      Offset(cx, cy),
      sunPulse + 6,
      Paint()
        ..color = const Color(0xFFFFD54F)
            .withValues(alpha: 0.12 + pulseProgress * 0.06),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      sunPulse,
      Paint()..color = const Color(0xFFFFD54F).withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      sunPulse - 5,
      Paint()..color = const Color(0xFFFFE082),
    );

    // Planeten auf Orbits
    for (final o in orbits) {
      final angle = progress * math.pi * 2 * o.speed;
      final px = cx + math.cos(angle) * o.radius;
      final py = cy + math.sin(angle) * o.radius * 0.6;

      // Glow
      canvas.drawCircle(
        Offset(px, py),
        o.size + 4,
        Paint()..color = o.color.withValues(alpha: 0.2),
      );
      // Planet
      canvas.drawCircle(Offset(px, py), o.size, Paint()..color = o.color);
    }
  }

  @override
  bool shouldRepaint(_OrbitalPainter old) => true;
}

class _OrbitConfig {
  final double radius;
  final double speed;
  final Color color;
  final double size;
  const _OrbitConfig({
    required this.radius,
    required this.speed,
    required this.color,
    required this.size,
  });
}
