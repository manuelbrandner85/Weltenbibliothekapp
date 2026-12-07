/// 🐇 RABBIT-HOLE-PORTAL — Cinematic Entry zum Kaninchenbau.
///
/// Man sinkt in einen echten Schacht (KbShaft), dann erscheinen Virgils Frage,
/// das Suchfeld, vorgeschlagene Themen und die Werkzeuge. Beim Absenden
/// stürzt man hinab und blendet aus.
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:weltenbibliothek/widgets/wb/wb_photo_tile.dart';
import '../../tools/country_compare_tool.dart';
import '../../tools/eu_parliament_tracker_screen.dart';
import '../../tools/gdelt_tone_screen.dart';
import '../../tools/ip_osint_tool.dart';
import '../../tools/osint_tools_hub.dart';
import '../../tools/person_osint_tool.dart';
import '../../tools/power_network_explorer_screen.dart';
import '../../tools/propaganda_compare_screen.dart';
import '../../tools/study_analyst_screen.dart';
import '../../tools/version_watcher_screen.dart';
import '../../tools/world_event_radar_screen.dart';
import '../screens/my_investigations_screen.dart';
import '../services/kb_history_service.dart';
import 'kb_design.dart';
import 'kb_shaft.dart';

class _OsintToolDef {
  final IconData icon;
  final String title;
  final String subtitle;
  final String photo;
  final Widget Function() screenBuilder;
  const _OsintToolDef({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.photo,
    required this.screenBuilder,
  });
}

class CinematicIntro extends StatefulWidget {
  final void Function(String topic) onSubmit;
  const CinematicIntro({super.key, required this.onSubmit});

  @override
  State<CinematicIntro> createState() => _CinematicIntroState();
}

class _CinematicIntroState extends State<CinematicIntro>
    with TickerProviderStateMixin {
  late final AnimationController _intro; // 0→1 Aufbau-Animation
  late final AnimationController _portal; // Pulsierender Suchring
  late final AnimationController _collapse; // Submit → Portal-Kollaps

  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  bool _ready = false;
  bool _typewriterDone = false;
  String _typed = '';
  List<String> _history = const [];
  static const String _virgilLine = 'Was möchtest du erforschen?';

  // Vorgeschlagene Themen (rotieren)
  static const List<String> _suggestions = [
    'WEF',
    'Pfizer',
    'BlackRock',
    'MK Ultra',
    'Bilderberg',
    'Klaus Schwab',
    'Bohemian Grove',
    'Operation Mockingbird',
    'Epstein-Insel',
    'JFK Akten',
    'Tartaria',
    'CERN',
  ];

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    _portal = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _collapse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _intro.forward().then((_) {
      if (!mounted) return;
      setState(() => _ready = true);
      _runTypewriter();
    });

    // G — Verlauf laden
    KbHistoryService.getHistory().then((list) {
      if (mounted) setState(() => _history = list);
    });
  }

  Future<void> _runTypewriter() async {
    for (var i = 1; i <= _virgilLine.length; i++) {
      if (!mounted) return;
      await Future.delayed(const Duration(milliseconds: 38));
      setState(() => _typed = _virgilLine.substring(0, i));
    }
    if (!mounted) return;
    setState(() => _typewriterDone = true);
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _intro.dispose();
    _portal.dispose();
    _collapse.dispose();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _skip() {
    if (_intro.isAnimating) {
      _intro.value = 1.0;
    }
    if (!_typewriterDone) {
      setState(() {
        _typed = _virgilLine;
        _typewriterDone = true;
      });
      _focus.requestFocus();
    }
  }

  Future<void> _submit([String? override]) async {
    final v = (override ?? _ctrl.text).trim();
    if (v.isEmpty) return;
    HapticFeedback.heavyImpact();
    _focus.unfocus();
    await _collapse.forward();
    if (!mounted) return;
    widget.onSubmit(v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _skip,
      behavior: HitTestBehavior.opaque,
      child: Container(
        color: KbDesign.voidBlack,
        child: AnimatedBuilder(
          animation: Listenable.merge([_intro, _portal, _collapse]),
          child: const KbShaft(),
          builder: (context, child) {
            final p = _intro.value;
            final portal = _portal.value;
            final collapse = _collapse.value;

            // Beim Kollaps: Skala explodiert, Opacity fällt
            final masterScale = 1.0 + collapse * 6.0;
            final masterOpacity = 1.0 - collapse;

            return Opacity(
              opacity: masterOpacity.clamp(0.0, 1.0),
              child: Transform.scale(
                scale: masterScale,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Beim Eintritt sinkt man schnell, danach ruhig.
                    Opacity(
                      opacity: Curves.easeOut.transform(p),
                      child: Transform.scale(
                        scale: 1 + 0.5 * Curves.easeOutCubic.transform(p),
                        child: child,
                      ),
                    ),
                    // 5. Portal-Center: Glow-Ring oder Suchfeld
                    Center(
                      child: _ready ? _buildPrompt(portal) : null,
                    ),
                    // Close-Button
                    if (_ready && collapse < 0.05)
                      Positioned(
                        top: MediaQuery.of(context).padding.top + 8,
                        left: 8,
                        child: IconButton(
                          tooltip: 'Schließen',
                          icon: const Icon(Icons.close,
                              color: Colors.white60, size: 26),
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ),
                    // "Meine Ermittlungen"-Button oben rechts
                    if (_ready && collapse < 0.05)
                      Positioned(
                        top: MediaQuery.of(context).padding.top + 12,
                        right: 12,
                        child: Row(
                          children: [
                            TextButton.icon(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) => const OsintToolsHub(),
                                ));
                              },
                              icon: Icon(Icons.manage_search_rounded,
                                  size: 16, color: KbDesign.goldAccent),
                              label: Text(
                                'Werkzeuge',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) =>
                                      const MyInvestigationsScreen(),
                                ));
                              },
                              icon: Icon(Icons.bookmark,
                                  size: 16, color: KbDesign.goldAccent),
                              label: Text(
                                'Ermittlungen',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Bereitschafts-Prompt: Virgil-Text + Glas-Suchring + Suggestion-Chips
  Widget _buildPrompt(double portalT) {
    final pulse = 0.85 + 0.15 * portalT;
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 24 + MediaQuery.of(context).padding.top,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          const KbHare(),
          const SizedBox(height: 26),
          // Virgil-Label
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.auto_awesome, size: 14, color: KbDesign.goldAccent),
              const SizedBox(width: 6),
              Text(
                'VIRGIL',
                style: TextStyle(
                  color: KbDesign.goldAccent.withValues(alpha: 0.9),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Typewriter
          SizedBox(
            height: 60,
            child: Center(
              child: RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.96),
                    fontSize: 22,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 0.4,
                    height: 1.3,
                  ),
                  children: [
                    TextSpan(text: _typed),
                    if (!_typewriterDone)
                      TextSpan(
                        text: '▍',
                        style: TextStyle(
                          color: KbDesign.neonRedSoft
                              .withValues(alpha: portalT > 0.5 ? 1.0 : 0.2),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Suchring (Materie-Blau-Border + roter Submit — recherche.html)
          AnimatedOpacity(
            duration: const Duration(milliseconds: 400),
            opacity: _typewriterDone ? 1.0 : 0.0,
            child: Container(
              decoration: WBBoxDecoration(
                world: WBWorld.materie,
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xC714080F),
                    Color(0xD108060A),
                  ],
                ),
                border: Border.all(
                  color: const Color(0xFFB08A4C).withValues(alpha: 0.55),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF8A6A34)
                        .withValues(alpha: 0.18 + 0.08 * pulse),
                    blurRadius: 32,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.55),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Roter Caret-Indikator vor Input
                  Padding(
                    padding: const EdgeInsets.only(left: 16, right: 10),
                    child: Container(
                      width: 2,
                      height: 22,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF5060),
                        boxShadow: [
                          BoxShadow(
                            color:
                                const Color(0xFFFF5060).withValues(alpha: 0.7),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      focusNode: _focus,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _submit(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        letterSpacing: 0.2,
                      ),
                      cursorColor: KbDesign.neonRedSoft,
                      decoration: InputDecoration(
                        hintText: 'Personen, Firmen, Ereignisse, Theor…',
                        hintStyle: TextStyle(
                          color: Colors.white.withValues(alpha: 0.42),
                          fontSize: 15,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 18),
                      ),
                    ),
                  ),
                  // Submit-Pfeil als roter Gradient-Kreis
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: GestureDetector(
                      onTap: () => _submit(),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(
                            center: Alignment(-0.4, -0.4),
                            radius: 0.9,
                            colors: [
                              Color(0xFFFF7280),
                              Color(0xFFB8202D),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF2638)
                                  .withValues(alpha: 0.40),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                            width: 0.5,
                          ),
                        ),
                        child: const Icon(Icons.arrow_forward,
                            size: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          // Hot-Topic Chips
          AnimatedOpacity(
            duration: const Duration(milliseconds: 600),
            opacity: _typewriterDone ? 1.0 : 0.0,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.local_fire_department,
                        size: 14,
                        color: KbDesign.goldAccent.withValues(alpha: 0.7)),
                    const SizedBox(width: 6),
                    Text(
                      'HEISSE PFADE',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 10,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: _suggestions
                      .map((s) => _SuggestionChip(
                            label: s,
                            onTap: () => _submit(s),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 36),
          // OSINT Direkt-Zugänge
          AnimatedOpacity(
            duration: const Duration(milliseconds: 800),
            opacity: _typewriterDone ? 1.0 : 0.0,
            child: _buildOsintGrid(),
          ),
          const SizedBox(height: 32),
          Text(
            'Tap zum Überspringen · Enter zum Eintauchen',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.28),
              fontSize: 11,
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // Alle verfuegbaren OSINT-Schnellzugriff-Tools.
  // Tap navigiert direkt in den jeweiligen Screen.
  static final _osintTools = [
    _OsintToolDef(
      icon: Icons.hub,
      title: 'Power-Network',
      subtitle: 'Sanktionen, Leaks, Netz',
      photo: 'power_network',
      screenBuilder: () => const PowerNetworkExplorerScreen(),
    ),
    _OsintToolDef(
      icon: Icons.biotech,
      title: 'Studien-Analyst',
      subtitle: 'PubMed + Semantic + AI',
      photo: 'studien',
      screenBuilder: () => const StudyAnalystScreen(),
    ),
    _OsintToolDef(
      icon: Icons.history,
      title: 'Versions-Waechter',
      subtitle: 'Wayback-Diff + Watchlist',
      photo: 'versionen',
      screenBuilder: () => const VersionWatcherScreen(),
    ),
    _OsintToolDef(
      icon: Icons.how_to_vote,
      title: 'EU-Parlament',
      subtitle: 'Live-Votes + MEP-Browser',
      photo: 'eu_parlament',
      screenBuilder: () => const EuParliamentTrackerScreen(),
    ),
    _OsintToolDef(
      icon: Icons.travel_explore_rounded,
      title: 'IP / ASN-Lookup',
      subtitle: 'Geolocation, ISP, ASN',
      photo: 'ip',
      screenBuilder: () => const IpOsintTool(),
    ),
    _OsintToolDef(
      icon: Icons.person_search_rounded,
      title: 'Personen-Recherche',
      subtitle: 'Wikipedia / oeffentlich',
      photo: 'personen',
      screenBuilder: () => const PersonOsintTool(),
    ),
    _OsintToolDef(
      icon: Icons.compare_rounded,
      title: 'Propaganda-Vergleich',
      subtitle: 'Zwei Quellen gegenueber',
      photo: 'propaganda',
      screenBuilder: () => const PropagandaCompareScreen(),
    ),
    _OsintToolDef(
      icon: Icons.public_rounded,
      title: 'Welt-Radar',
      subtitle: 'Erdbeben, Katastrophen live',
      photo: 'ereignisse',
      screenBuilder: () => const WorldEventRadarScreen(),
    ),
    _OsintToolDef(
      icon: Icons.insights_rounded,
      title: 'Medien-Tonalitaet',
      subtitle: 'GDELT: Weltpresse-Stimmung',
      photo: 'medien',
      screenBuilder: () => const GdeltToneScreen(),
    ),
    _OsintToolDef(
      icon: Icons.public_rounded,
      title: 'Laender-Vergleich',
      subtitle: 'Bevoelkerung, Gini, Sprachen',
      photo: 'laender',
      screenBuilder: () => const CountryCompareTool(),
    ),
  ];

  Widget _buildOsintGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.manage_search,
                  size: 14, color: KbDesign.neonRedSoft.withValues(alpha: 0.8)),
              const SizedBox(width: 6),
              Text(
                'RECHERCHE-WERKZEUGE',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 10,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.25,
          children: _osintTools
              .map((t) => WBPhotoTile(
                    photo: wbToolPhoto('materie_${t.photo}'),
                    world: WBWorld.materie,
                    icon: t.icon,
                    label: t.title,
                    sub: t.subtitle,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.push(context,
                          MaterialPageRoute(builder: (_) => t.screenBuilder()));
                    },
                  ))
              .toList(),
        ),
        const SizedBox(height: 12),
        // "Alle Werkzeuge" Link
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const OsintToolsHub()));
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: WBBoxDecoration(
              world: WBWorld.materie,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: KbDesign.neonRedSoft.withValues(alpha: 0.35)),
              color: KbDesign.neonRed.withValues(alpha: 0.06),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.arrow_forward_rounded,
                    size: 14,
                    color: KbDesign.neonRedSoft.withValues(alpha: 0.8)),
                const SizedBox(width: 6),
                Text(
                  'Alle Werkzeuge anzeigen',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 11,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // _showOsintSearch entfernt: OSINT-Tools navigieren jetzt direkt
  // in eigene Cinematic-Screens statt einen Such-Dialog zu oeffnen.
}

class _SuggestionChip extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _SuggestionChip({required this.label, required this.onTap});

  @override
  State<_SuggestionChip> createState() => _SuggestionChipState();
}

class _SuggestionChipState extends State<_SuggestionChip> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: WBBoxDecoration(
            world: WBWorld.materie,
            borderRadius: BorderRadius.circular(20),
            color: _hover
                ? KbDesign.neonRed.withValues(alpha: 0.18)
                : Colors.white.withValues(alpha: 0.05),
            border: Border.all(
              color: _hover
                  ? KbDesign.neonRed.withValues(alpha: 0.7)
                  : Colors.white.withValues(alpha: 0.18),
              width: 1,
            ),
            boxShadow: _hover
                ? [
                    BoxShadow(
                      color: KbDesign.neonRed.withValues(alpha: 0.25),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              color: _hover ? Colors.white : Colors.white70,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// PAINTERS
// ═══════════════════════════════════════════════════════════════
