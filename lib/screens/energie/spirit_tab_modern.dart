import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/material.dart';
import '../../widgets/restriction_gate.dart';
import 'tools/cosmic_energy_tools.dart';
import '../../services/storage_service.dart';
import '../../services/favorites_service.dart';
import '../../services/recent_tools_service.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import '../../widgets/favorite_button.dart';
import '../../widgets/wb/wb_material_surface.dart';
import '../../widgets/wb/wb_remote_picture.dart';
import 'spirit_tool_photos.dart';
import '../../models/favorite.dart';
import '../../models/energie_profile.dart';
import 'calculators/numerology_calculator_screen.dart';
import 'calculators/everyday_numerology_screen.dart';
import 'calculators/numerology_quiz_screen.dart';
import 'calculators/archetype_calculator_screen.dart';
import 'chakra_hub_screen.dart';
import 'calculators/kabbalah_calculator_screen.dart';
import 'calculators/hermetic_calculator_screen.dart';
import 'calculators/gematria_calculator_screen.dart';
import 'calculators/spirit_profile_screen.dart'; // 🌟 Konsolidiert die 10 Universal-Tools
import 'calculators/epigenetik_coach_screen.dart'; // 🧬 Echte Epigenetik statt 12-Strang-DNA
import 'calculators/sacred_symbols_screen.dart'; // 🔱 Heilige Symbole multikulturell
import 'calculators/lernreihen_index_screen.dart'; // 📚 Tagesweise Lernpfade (17 Reihen)
import 'calculators/hermetic_reality_check_screen.dart'; // ✨ Reality-Check
import 'calculators/aura_quiz_screen.dart'; // 🌈 12-Fragen-Aura-Quiz
import 'calculators/archetype_quiz_screen.dart'; // 🧠 Pearson-Archetypen-Quiz
import 'calculators/relationship_numerology_screen.dart'; // 💕 Synastrie
import 'calculators/biorhythm_compatibility_screen.dart'; // 📊 Bio-Kompat
import 'calculators/god_oracle_chat_screen.dart'; // 🏛️ Götter-KI-Dialog
import 'calculators/dream_pattern_analysis_screen.dart'; // 💭 Traum-Muster
import 'calculators/family_tree_screen.dart'; // 🌳 Stammbaum
// 🔮 Tarot-Legesysteme (alt)
import 'calculators/tarot_oracle_screen.dart'; // 🔮 Cinematic mit AI-Lesung
import 'calculators/tarot_lexicon_screen.dart'; // 📚 78-Karten-Lexikon
import 'calculators/runes_oracle_screen.dart'; // ᚱ Elder Futhark Cinematic
import 'calculators/pendulum_oracle_screen.dart'; // 🪀 Pendel Ja/Nein-Orakel
import 'calculators/galdr_meditation_screen.dart'; // ᚠ Galdr-Gesang
import 'calculators/synastry_chart_screen.dart'; // 💞 Astrologie-Synastrie
import 'calculators/bind_rune_screen.dart'; // 🪬 Bind-Rune
import 'calculators/crystal_finder_screen.dart'; // 💎 K2 Wizard
import 'calculators/crystal_combiner_screen.dart'; // 💎 K3 Combiner
import 'calculators/birthstone_matcher_screen.dart'; // 💎 K4 Birthstone
import 'calculators/my_crystals_screen.dart'; // 💎 K6 Meine Sammlung
import 'calculators/akasha_chronicle_screen.dart'; // 🌌 Cinematic Journal + AI
import 'calculators/birth_chart_360_screen.dart'; // ♓ 360° Visual Geburts-Chart
import 'calculators/biorhythm_chart_screen.dart'; // 📊 90-Tage Bio + Critical Days
import 'calculators/transformation_journey_screen.dart'; // 🦋 5-Dim Tracker
import 'calculators/human_design_bodygraph_screen.dart'; // 🌀 HD Body-Graph cinematic
import 'calculators/animated_sacred_geometry_screen.dart'; // 🔯 Animierte SVG
import 'calculators/sacred_geometry_constructor_screen.dart'; // 🔯 Interaktiver Konstruktor
import 'calculators/affirmations_studio_screen.dart'; // 🌟 Cinematic AI-Studio
import 'calculators/audio_body_scan_screen.dart'; // 🧘 TTS-Körperscan
import 'calculators/audio_meditation_screen.dart'; // 🧘 TTS-Meditationen
import 'calculators/photo_progress_screen.dart'; // 📸 Vor/Nach
import 'calculators/crystal_photo_id_screen.dart'; // 💎 KI-Foto-ID
import 'calculators/voice_affirmation_screen.dart'; // 💫 Voice-Recording
import 'calculators/mantra_practice_screen.dart'; // 🕉️ Mantra-Praxis cinematic
import 'calculators/mantra_guide_screen.dart'; // 🕉️ M-Guide einsteigerfreundlich
import 'calculators/iching_oracle_screen.dart'; // ☯ I-Ging cinematic
import 'calculators/new_spirit_tool_screens.dart';
import '../../widgets/wb/wb_emoji_icon.dart';
import '../../utils/wb_error_text.dart';
import 'meditation_timer_screen.dart'; // MeditationTimerScreen (canonical, deduplicated)
import 'biometrie_screen.dart'; // ❤️ Biometrie-Analyse (HR/HRV Charts)
import 'calculators/moon_calendar_tool_screen.dart'; // 🌕 v19 Mondkalender
import 'calculators/dream_interpretation_tool_screen.dart'; // 💭 v20 Traumdeutung
import 'calculators/body_scan_tool_screen.dart'; // 🧘 v21 Körperscan
import 'calculators/ancestral_work_tool_screen.dart'; // 🕯️ v23 Ahnenarbeit
import 'calculators/shamanic_journey_tool_screen.dart'; // 🥁 v24 Schamanische Reise (Timer)
import 'calculators/shamanic_guided_journey_screen.dart'; // 🥁 AI-Guided cinematic
import 'calculators/natal_chart_tool_screen.dart'; // ♓ v25 Geburtshoroskop
import 'calculators/human_design_tool_screen.dart'; // 🌀 v26 Human Design
import 'frequency_generator_screen.dart'; // 🎵 FREQUENCY GENERATOR
// 🆕 V115 MEGA UPDATE TOOLS
import 'planetary_transit_screen.dart'; // 🪐 Planeten & Transite
import 'energie_recherche_screen.dart'; // 🔮 Spirituelle Recherche

/// Moderner Spirit-Tab mit ALLEN 16 originalen Tools
class SpiritTabModern extends StatefulWidget {
  const SpiritTabModern({super.key});

  @override
  State<SpiritTabModern> createState() => _SpiritTabModernState();
}

class _SpiritTabModernState extends State<SpiritTabModern>
    with SingleTickerProviderStateMixin {
  // ── Animations ─────────────────────────────────────────────────────────
  late AnimationController _entryCtrl;
  late Animation<double> _entryAnim;

  // ── Colors (identical to home dashboard) ───────────────────────────────
  static const _bg = Color(0xFF06040F);
  static const _card = Color(0xFF100B1E);
  static const _cardB = Color(0xFF150E25);
  static const _purple = Color(0xFFAB47BC);

  // ── State ──────────────────────────────────────────────────────────────
  final _storage = StorageService();
  EnergieProfile? _profile;
  bool _isLoading = true;
  String? _error;
  String _selectedCategory = 'all';

  late final List<Map<String, dynamic>> _allTools;

  // "Zuletzt benutzt": geordnete Tool-IDs (most-recent-first).
  List<String> _recentToolIds = [];

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _entryAnim = CurvedAnimation(
      parent: _entryCtrl,
      curve: Curves.easeOutCubic,
    );
    _entryCtrl.forward();
    _initializeTools();
    _loadProfile();
    _loadRecentTools();
  }

  Future<void> _loadRecentTools() async {
    await RecentToolsService.instance.init();
    if (!mounted) return;
    setState(() => _recentToolIds = RecentToolsService.instance.recent);
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  void _initializeTools() {
    _allTools = [
      // === KOSMISCHE ENERGIE-WERKZEUGE (key-frei, Live-Daten) ===
      {
        'icon': Icons.nightlight_round,
        'iconEmoji': '🌙',
        'title': 'Mondphasen',
        'subtitle': 'Mondenergie & 7-Tage-Vorschau',
        'color': const Color(0xFF7C4DFF),
        'category': 'astro',
        'screen': const MoonPhaseScreen(),
      },
      {
        'icon': Icons.graphic_eq_rounded,
        'iconEmoji': '〰️',
        'title': 'Erd-Resonanz',
        'subtitle': 'Geomagnetik & Schumann (NOAA)',
        'color': const Color(0xFFB388FF),
        'category': 'energie',
        'screen': const SchumannResonanceScreen(),
      },
      {
        'icon': Icons.self_improvement_rounded,
        'iconEmoji': '🧘',
        'title': 'Tages-Mantra',
        'subtitle': 'Täglicher Weisheits-Impuls',
        'color': const Color(0xFF9575CD),
        'category': 'meditation',
        'screen': const DailyMantraScreen(),
      },
      {
        'icon': Icons.favorite_rounded,
        'iconEmoji': '💗',
        'title': 'Bio-Rhythmus',
        'subtitle': 'Körper, Seele & Geist-Zyklen',
        'color': const Color(0xFFE91E63),
        'category': 'wissen',
        'screen': const BiorhythmScreen(),
      },
      // === KERN-TOOLS (6 Original-Calculators) ===
      {
        'icon': Icons.calculate,
        'iconEmoji': '🔢',
        'title': 'Numerologie',
        'subtitle': 'Zahlen deines Lebens',
        'color': const Color(0xFF9C27B0),
        'category': 'numerologie',
        'screen': const NumerologyCalculatorScreen(),
      },
      // 🎓 Numerologie-Quiz -- Wissens-Check mit Gamification
      {
        'icon': Icons.school_rounded,
        'iconEmoji': '🎓',
        'title': 'Numerologie-Quiz',
        'subtitle': '30 Fragen, 3 Levels',
        'color': const Color(0xFFCE93D8),
        'category': 'numerologie',
        'screen': const NumerologyQuizScreen(),
      },
      // 🏠 Alltags-Numerologie -- Adresse, Telefon, Kennzeichen
      {
        'icon': Icons.home_rounded,
        'iconEmoji': '🏠',
        'title': 'Alltags-Numerologie',
        'subtitle': 'Adresse, Telefon, Kennzeichen',
        'color': const Color(0xFF7C4DFF),
        'category': 'numerologie',
        'screen': const EverydayNumerologyScreen(),
      },
      // 💕 Beziehungs-Numerologie — Synastrie aus zwei Profilen
      {
        'icon': Icons.favorite,
        'iconEmoji': '💕',
        'title': 'Beziehungs-Numerologie',
        'subtitle': 'Synastrie zweier Lebenszahlen',
        'color': const Color(0xFFE91E63),
        'category': 'numerologie',
        'screen': const RelationshipNumerologyScreen(),
      },
      {
        'icon': Icons.psychology,
        'iconEmoji': '🧠',
        'title': 'Archetypen',
        'subtitle': 'Deine inneren Muster',
        'color': const Color(0xFF673AB7),
        'category': 'psyche',
        'screen': const ArchetypeCalculatorScreen(),
      },
      // 🧠 Archetypen-Quiz — Pearson-12-Test mit Szenario-Fragen
      {
        'icon': Icons.quiz,
        'iconEmoji': '🎭',
        'title': 'Archetypen-Quiz',
        'subtitle': '12 Szenario-Fragen → dein Archetyp',
        'color': const Color(0xFF673AB7),
        'category': 'psyche',
        'screen': const ArchetypeQuizScreen(),
      },
      {
        'icon': Icons.spa,
        'iconEmoji': '🌈',
        'title': 'Chakren',
        'subtitle': '7 Energiezentren im Überblick',
        'color': const Color(0xFFE91E63),
        'category': 'energie',
        'screen': const ChakraHubScreen(),
      },
      {
        'icon': Icons.account_tree,
        'iconEmoji': '🌳',
        'title': 'Kabbala',
        'subtitle': 'Lebensbaum & 22 Pfade',
        'color': const Color(0xFF00BCD4),
        'category': 'numerologie',
        'screen': const KabbalahCalculatorScreen(),
      },
      {
        'icon': Icons.auto_awesome,
        'iconEmoji': '✨',
        'title': 'Hermetik',
        'subtitle': 'Hermetische Gesetze',
        'color': const Color(0xFFFF9800),
        'category': 'psyche',
        'screen': const HermeticCalculatorScreen(),
      },
      // ✨ Reality-Check — Erweiterung zu Hermetik: aktuelle Lebenssituation
      // gegen die 7 Prinzipien prüfen, top-2-Hinweise + Praxis-Vorschlag.
      {
        'icon': Icons.psychology_outlined,
        'iconEmoji': '🔍',
        'title': 'Reality-Check',
        'subtitle': '7 hermetische Prinzipien auf deine Situation',
        'color': const Color(0xFFFF9800),
        'category': 'psyche',
        'screen': const HermeticRealityCheckScreen(),
      },
      {
        'icon': Icons.translate,
        'iconEmoji': '📖',
        'title': 'Gematria',
        'subtitle': 'Zahlen-Buchstaben',
        'color': const Color(0xFF4CAF50),
        'category': 'numerologie',
        'screen': const GematriaCalculatorScreen(),
      },

      // 📚 LERNREIHEN — Zentraler Einstieg in 17 tagesweise Lernpfade
      // (Chakren 7d, Hermetik 7d, Schamanen 7d, Ahnen 7d, Numerologie 9d,
      //  Earthing 10d, Archetypen 12d, Olymp 12d, Geometrie 12d, Kabbala 22d
      //  + Phase-2: Meditation/Mantras/Affirmationen/Tarot/Runen/Yoga/I-Ging)
      {
        'icon': Icons.menu_book,
        'iconEmoji': '📚',
        'title': 'Lernreihen',
        'subtitle': 'Tagesweise Lernpfade · 17 Reihen aktiv',
        'color': const Color(0xFF4DB6AC),
        'category': 'wissen',
        'screen': const LernreihenIndexScreen(),
      },

      // === KONSOLIDIERT: 10 frühere Universal-Tools zu 1 Spirit-Profil ===
      // Energiefeld + Polaritäten + Transformation + Unterbewusstsein +
      // Innere Karten + Zyklen + Orientierung + Meta-Spiegel + Wahrnehmung +
      // Selbstbeobachtung — jetzt als 10 Tabs in einem Bericht.
      {
        'icon': Icons.auto_graph,
        'iconEmoji': '🌟',
        'title': 'Spirit-Profil',
        'subtitle': '10 Analysen in einem Bericht',
        'color': const Color(0xFF9C27B0),
        'category': 'psyche',
        'screen': const SpiritProfileScreen(),
      },

      // ═══════════════════════════════════════════════════════════
      // 🆕 15 NEUE SPIRIT-TOOLS (v44) - IM GRID WIE ORIGINAL-TOOLS
      // ═══════════════════════════════════════════════════════════

      // 🌕 Mondkalender (v19 – echte Ephemeriden + Rituale + Tagebuch)
      {
        'icon': Icons.nightlight_round,
        'iconEmoji': '🌕',
        'title': 'Mondkalender',
        'subtitle': 'Lebe im Einklang mit dem Mond',
        'color': const Color(0xFF37474F),
        'category': 'astro',
        'screen': const MoonCalendarToolScreen(),
      },

      // 🔮 Tarot-Tagesziehung
      {
        'icon': Icons.auto_awesome,
        'iconEmoji': '🔮',
        'title': 'Tarot',
        'subtitle': 'Deine Tageskarte · 22 große Arkana',
        'color': const Color(0xFF4A148C),
        'category': 'orakel',
        'screen': const TarotDailyDrawScreen(),
      },

      // 🪀 Pendel-Orakel
      {
        'icon': Icons.touch_app,
        'iconEmoji': '🪀',
        'title': 'Pendel',
        'subtitle': 'Ja/Nein-Befragung',
        'color': const Color(0xFF8E5BD0),
        'category': 'orakel',
        'screen': const PendulumOracleScreen(),
      },

      // 💎 Kristall-Datenbank
      {
        'icon': Icons.diamond,
        'iconEmoji': '💎',
        'title': 'Kristalle',
        'subtitle': '70 Heilsteine',
        'color': const Color(0xFF1976D2),
        'category': 'energie',
        'screen': const CrystalDatabaseScreen(),
      },
      // 💎 Kristall-Foto-Erkennung — Cloudflare Workers AI Vision
      {
        'icon': Icons.camera,
        'iconEmoji': '🔍',
        'title': 'Kristall-Foto-KI',
        'subtitle': 'KI identifiziert deinen Stein',
        'color': const Color(0xFF1976D2),
        'category': 'energie',
        'screen': const CrystalPhotoIdScreen(),
      },

      // 📿 Meditation-Timer
      {
        'icon': Icons.timer,
        'iconEmoji': '📿',
        'title': 'Meditation',
        'subtitle': 'Timer & Gongs',
        'color': const Color(0xFF4527A0),
        'category': 'meditation',
        'screen': const MeditationTimerScreen(),
      },
      // 🧘 Audio-Meditationen — 5 TTS-geleitete Sessions (5-10 Min)
      {
        'icon': Icons.headphones,
        'iconEmoji': '🎧',
        'title': 'Audio-Meditation',
        'subtitle':
            '5 geführte Sessions (Atem · Metta · Berg · Vergebung · Dank)',
        'color': const Color(0xFF4527A0),
        'category': 'meditation',
        'screen': const AudioMeditationScreen(),
      },

      // 🌈 Aura-Quiz (12 Fragen → dominante Aura-Farbe via Farbpsychologie)
      {
        'icon': Icons.color_lens,
        'iconEmoji': '🌈',
        'title': 'Aura-Quiz',
        'subtitle': '12 Fragen → deine Aura-Farbe',
        'color': const Color(0xFFAD1457),
        'category': 'energie',
        'screen': const AuraQuizScreen(),
      },

      // 🧬 Epigenetik & Gen-Expression (ersetzt 12-Strang-DNA, evidenzbasiert)
      {
        'icon': Icons.biotech,
        'iconEmoji': '🧬',
        'title': 'Epigenetik',
        'subtitle': '12 Praktiken für Gen-Expression',
        'color': const Color(0xFF00695C),
        'category': 'psyche',
        'screen': const EpigenetikCoachScreen(),
      },

      // 🎵 Frequenz-Generator
      {
        'icon': Icons.graphic_eq,
        'iconEmoji': '🎵',
        'title': 'Frequenzen',
        'subtitle': 'Solfeggio & Binaural',
        'color': const Color(0xFFD32F2F),
        'category': 'energie',
        'screen': null, // Create on tap (not const-constructable)
        'screenBuilder': () => const FrequencyGeneratorScreen(),
      },

      // 🌌 Akasha-Chronik cinematic — Journal + AI-Reflexion + Mood-Tracker
      {
        'icon': Icons.menu_book,
        'iconEmoji': '🌌',
        'title': 'Akasha-Chronik',
        'subtitle': 'Journal · AI-Reflexion · 30-Tage-Mood · Streak',
        'color': const Color(0xFF7C4DFF),
        'category': 'orakel',
        'screen': const AkashaChronicleScreen(),
      },

      // 🕉️ Mantra-Bibliothek (Original)
      {
        'icon': Icons.record_voice_over,
        'iconEmoji': '🕉️',
        'title': 'Mantras',
        'subtitle': '32 Sanskrit-Mantras',
        'color': const Color(0xFFE65100),
        'category': 'meditation',
        'screen': const MantraLibraryScreen(),
      },
      // 🕉️ Mantra-Guide (v95) -- einsteigerfreundlich
      {
        'icon': Icons.menu_book_rounded,
        'iconEmoji': '🕉️',
        'title': 'Mantra-Guide',
        'subtitle': 'Was, Wofür, Wie · 12 Mantras · 21-Tage · Journal',
        'color': const Color(0xFF9C27B0),
        'category': 'meditation',
        'screen': const MantraGuideScreen(),
      },
      // 🕉️ Mantra-Praxis (advanced) — Audio + 108-Mala + Tagesmantra
      {
        'icon': Icons.spa,
        'iconEmoji': '📿',
        'title': 'Mantra-Praxis',
        'subtitle': 'Audio · 108-Mala-Zähler (Fortgeschritten)',
        'color': const Color(0xFFFFB300),
        'category': 'meditation',
        'screen': const MantraPracticeScreen(),
      },

      // 🔯 Heilige Geometrie · Interaktiver Konstruktor (cinematic)
      {
        'icon': Icons.hexagon_outlined,
        'iconEmoji': '🔯',
        'title': 'Heilige Geometrie',
        'subtitle': '6 Stufen · Touch-Konstruktor',
        'color': const Color(0xFF00838F),
        'category': 'energie',
        'screen': const SacredGeometryConstructorScreen(),
      },
      // 🌀 Animierte Geometrie — Live-Stroke-Animation der 8 Hauptformen
      {
        'icon': Icons.architecture,
        'iconEmoji': '🌀',
        'title': 'Animierte Geometrie',
        'subtitle': '8 Formen · Live-Stroke-Animation',
        'color': const Color(0xFF00ACC1),
        'category': 'energie',
        'screen': const AnimatedSacredGeometryScreen(),
      },

      // 🌍 Erdung-Übungen
      {
        'icon': Icons.nature_people,
        'iconEmoji': '🌍',
        'title': 'Erdung',
        'subtitle': '10 Grounding-Übungen',
        'color': const Color(0xFF558B2F),
        'category': 'meditation',
        'screen': const GroundingExercisesScreen(),
      },

      // 🦋 Transformation-Journey cinematic — 5-Dim + Streak + Korrelationen
      {
        'icon': Icons.trending_up,
        'iconEmoji': '🦋',
        'title': 'Transformation',
        'subtitle': '5 Dimensionen · Chart · Streak · Korrelationen',
        'color': const Color(0xFFFF7043),
        'category': 'psyche',
        'screen': const TransformationJourneyScreen(),
      },
      // 📸 Vor/Nach-Foto — Body/Mind/Soul Timeline mit Vergleich
      {
        'icon': Icons.photo_camera,
        'iconEmoji': '📸',
        'title': 'Vor/Nach-Foto',
        'subtitle': 'Foto-Timeline · Side-by-Side-Vergleich',
        'color': const Color(0xFFF57C00),
        'category': 'wissen',
        'screen': const PhotoProgressScreen(),
      },

      // 🔱 Heilige Symbole multikulturell (ersetzt esoterische Lichtsprache,
      // mit echten etymologischen/historischen Bedeutungen via Wikipedia-API)
      {
        'icon': Icons.brightness_high,
        'iconEmoji': '🔱',
        'title': 'Heilige Symbole',
        'subtitle': 'Multikulturelle Sakralsymbole',
        'color': const Color(0xFFFDD835),
        'category': 'energie',
        'screen': const SacredSymbolsScreen(),
      },

      // 🧘‍♀️ Yoga Asana
      {
        'icon': Icons.self_improvement,
        'iconEmoji': '🧘‍♀️',
        'title': 'Yoga Asanas',
        'subtitle': '40 Übungen',
        'color': const Color(0xFF00695C),
        'category': 'meditation',
        'screen': const YogaAsanaGuideScreen(),
      },

      // 🌺 Göttinnen & Götter Orakel
      {
        'icon': Icons.auto_awesome,
        'iconEmoji': '🌺',
        'title': 'Götter-Orakel',
        'subtitle': '30 Gottheiten',
        'color': const Color(0xFF6A1B9A),
        'category': 'orakel',
        'screen': const GoddessOracleScreen(),
      },
      // 🏛️ Götter-KI-Dialog — chatte mit der Persona eines gewählten Gottes
      {
        'icon': Icons.forum,
        'iconEmoji': '🏛️',
        'title': 'Götter-Dialog',
        'subtitle': 'KI-Chat mit 17 Pantheons',
        'color': const Color(0xFF6A1B9A),
        'category': 'orakel',
        'screen': const GodOracleChatScreen(),
      },

      // ═══════════════════════════════════════════════════════════
      // 🆕 V115 MEGA UPDATE - NEUE SPIRIT-TOOLS
      // ═══════════════════════════════════════════════════════════

      // 💭 Traumdeutung (v20 – Symbol-Lexikon + Auto-Tagging)
      {
        'icon': Icons.bedtime,
        'iconEmoji': '💭',
        'title': 'Traumdeutung',
        'subtitle': 'Symbole deuten & Muster erkennen',
        'color': const Color(0xFF1A237E),
        'category': 'psyche',
        'screen': const DreamInterpretationToolScreen(),
      },
      // 💭 Traum-Muster — KI-Jungianische Analyse über die letzten 60 Träume
      {
        'icon': Icons.analytics,
        'iconEmoji': '🔮',
        'title': 'Traum-Muster KI',
        'subtitle': 'Jung-Analyse aller Träume',
        'color': const Color(0xFF1A237E),
        'category': 'psyche',
        'screen': const DreamPatternAnalysisScreen(),
      },

      // 🧘 Körperscan (v21 – Chakra-Symptom-Scanner)
      {
        'icon': Icons.sensors,
        'iconEmoji': '🧘',
        'title': 'Körperscan',
        'subtitle': 'Symptome → Chakra-Blockaden',
        'color': const Color(0xFFE91E63),
        'category': 'meditation',
        'screen': const BodyScanToolScreen(),
      },
      // 🧘 Audio-Körperscan — 10 Min TTS-geführte Vipassana
      {
        'icon': Icons.spatial_audio,
        'iconEmoji': '🎙️',
        'title': 'Audio-Körperscan',
        'subtitle': '10 Min · 20 Regionen · deutsche TTS',
        'color': const Color(0xFFE91E63),
        'category': 'meditation',
        'screen': const AudioBodyScanScreen(),
      },

      // 🌳 Stammbaum-Generator — 3 Generationen Ahnenarbeit
      {
        'icon': Icons.account_tree,
        'iconEmoji': '🌳',
        'title': 'Stammbaum',
        'subtitle': '3 Generationen · lokal',
        'color': const Color(0xFFD4A24C),
        'category': 'wissen',
        'screen': const FamilyTreeScreen(),
      },

      // 🔮 Tarot-Legesysteme — 1/3/5/10-Karten-Spreads
      {
        'icon': Icons.style,
        'iconEmoji': '🃏',
        'title': 'Tarot-Orakel',
        'subtitle': 'Shuffle-Animation · 3 Spreads · AI-Lesung · Verlauf',
        'color': const Color(0xFF8E5AE2),
        'category': 'orakel',
        'screen': const TarotOracleScreen(),
      },
      // 📚 Tarot-Lexikon -- alle 78 Karten browsebar (v95)
      {
        'icon': Icons.menu_book_rounded,
        'iconEmoji': '📚',
        'title': 'Tarot-Lexikon',
        'subtitle': '78 Karten · Filter · Suche · Detail-Lesungen',
        'color': const Color(0xFFCE93D8),
        'category': 'orakel',
        'screen': const TarotLexiconScreen(),
      },

      // 🕯️ Ahnenarbeit (v23 – Ahnen, Muster, Rituale)
      {
        'icon': Icons.family_restroom,
        'iconEmoji': '🕯️',
        'title': 'Ahnenarbeit',
        'subtitle': 'Ahnen, Muster & Heil-Rituale',
        'color': const Color(0xFFD4A24C),
        'category': 'wissen',
        'screen': const AncestralWorkToolScreen(),
      },

      // 🥁 Schamanische Reise · AI-Guided 5-Phasen cinematic
      {
        'icon': Icons.nightlight_round,
        'iconEmoji': '🥁',
        'title': 'Schamanen-Reise',
        'subtitle': '3 Welten · AI-Narration · Theta-Pulse · Safety',
        'color': const Color(0xFF6D4C41),
        'category': 'meditation',
        'screen': const ShamanicGuidedJourneyScreen(),
      },
      // 🥁 Klassische Trommel-Reise (Timer + Manuelles Journal)
      {
        'icon': Icons.timer_rounded,
        'iconEmoji': '🥁',
        'title': 'Trommel-Timer',
        'subtitle': 'Trommel-BPM-Library · Manuelles Journal',
        'color': const Color(0xFF8E5AE2),
        'category': 'meditation',
        'screen': const ShamanicJourneyToolScreen(),
      },

      // ♓ Geburtshoroskop 360° — Cinematic Visual-Chart
      {
        'icon': Icons.brightness_2,
        'iconEmoji': '♓',
        'title': 'Geburtshoroskop 360°',
        'subtitle': 'Zodiac-Rad · 10 Planeten · 5 Aspekte · Transits',
        'color': const Color(0xFF7E57C2),
        'category': 'astro',
        'screen': const BirthChart360Screen(),
      },
      // ♓ Geburtshoroskop klassisch (v25 – Meeus-Astrologie + Lexikon)
      {
        'icon': Icons.auto_awesome,
        'iconEmoji': '♓',
        'title': 'Horoskop-Lexikon',
        'subtitle': 'Verlauf · Planeten · Zeichen-Lexikon',
        'color': const Color(0xFF6C63FF),
        'category': 'astro',
        'screen': const NatalChartToolScreen(),
      },

      // 🌀 Human Design — cinematic Body-Graph mit Visual-Zentren
      {
        'icon': Icons.bubble_chart_rounded,
        'iconEmoji': '🌀',
        'title': 'Human Design',
        'subtitle': '9 Zentren · Visual · 5 Typen · Strategie',
        'color': const Color(0xFF00ACC1),
        'category': 'astro',
        'screen': const HumanDesignBodyGraphScreen(),
      },
      // 🌀 Human Design klassisch (Tabs mit Tor-Liste + Lexikon)
      {
        'icon': Icons.hub,
        'iconEmoji': '🌀',
        'title': 'HD-Lexikon',
        'subtitle': 'Tor-Listen · Profil-Lexikon · Channels',
        'color': const Color(0xFF26C6DA),
        'category': 'astro',
        'screen': const HumanDesignToolScreen(),
      },

      // ᚱ Runen-Orakel cinematic — Cast-Animation, 3 Spreads, AI, Bind-Rune
      {
        'icon': Icons.auto_stories,
        'iconEmoji': 'ᚱ',
        'title': 'Runen-Orakel',
        'subtitle': '24 Elder Futhark · Cast · AI · Bind-Rune',
        'color': const Color(0xFF1B5E20),
        'category': 'orakel',
        'screen': const RunesOracleScreen(),
      },
      // ᚠ Galdr-Meditation -- Runen-Gesang (v95)
      {
        'icon': Icons.self_improvement_rounded,
        'iconEmoji': 'ᚠ',
        'title': 'Galdr-Meditation',
        'subtitle': '24 Runen-Gesänge · Atem · 3/5/9 min',
        'color': const Color(0xFFC9A84C),
        'category': 'meditation',
        'screen': const GaldrMeditationScreen(),
      },
      // 🪬 Bind-Rune (v95)
      {
        'icon': Icons.auto_awesome_rounded,
        'iconEmoji': '🪬',
        'title': 'Bind-Rune',
        'subtitle': '2-3 Runen kombinieren · Intention setzen',
        'color': const Color(0xFFC9A84C),
        'category': 'orakel',
        'screen': const BindRuneScreen(),
      },
      // 💎 Kristall-Finder (v95)
      {
        'icon': Icons.diamond_outlined,
        'iconEmoji': '💎',
        'title': 'Kristall-Finder',
        'subtitle': '3-Fragen-Wizard · Top-3 Empfehlung',
        'color': const Color(0xFF9C27B0),
        'category': 'energie',
        'screen': const CrystalFinderScreen(),
      },
      // 🪨 Kristall-Kombi (v95)
      {
        'icon': Icons.style_rounded,
        'iconEmoji': '🪨',
        'title': 'Kristall-Kombi',
        'subtitle': '2 Kristalle · Synergie-Analyse',
        'color': const Color(0xFFCE93D8),
        'category': 'energie',
        'screen': const CrystalCombinerScreen(),
      },
      // 🎂 Geburtsstein-Matcher (v95)
      {
        'icon': Icons.cake_rounded,
        'iconEmoji': '🎂',
        'title': 'Geburtsstein-Matcher',
        'subtitle': 'Monat + Sternzeichen + Lebenszahl',
        'color': const Color(0xFFC9A84C),
        'category': 'energie',
        'screen': const BirthstoneMatcherScreen(),
      },

      // 📚 Meine Kristall-Sammlung (v95)
      {
        'icon': Icons.collections_bookmark_rounded,
        'iconEmoji': '📚',
        'title': 'Meine Kristalle',
        'subtitle': 'Persönliche Sammlung mit Stats',
        'color': const Color(0xFFC9A84C),
        'category': 'energie',
        'screen': const MyCrystalsScreen(),
      },

      // 💞 Synastrie -- Astrologie Partner-Vergleich (v95)
      {
        'icon': Icons.favorite_border_rounded,
        'iconEmoji': '💞',
        'title': 'Synastrie-Chart',
        'subtitle': 'Astrologie Partner-Vergleich · 5 Aspekte',
        'color': const Color(0xFFEC407A),
        'category': 'astro',
        'screen': const SynastryChartScreen(),
      },

      // 💫 Affirmationen · Cinematic AI-Studio
      {
        'icon': Icons.format_quote,
        'iconEmoji': '💫',
        'title': 'Affirmationen',
        'subtitle': 'AI · 9 Kategorien · TTS · Sets',
        'color': const Color(0xFFE91E63),
        'category': 'psyche',
        'screen': const AffirmationsStudioScreen(),
      },
      // 💫 Voice-Affirmationen — eigene Stimme aufnehmen + loopen
      {
        'icon': Icons.mic_external_on,
        'iconEmoji': '🎤',
        'title': 'Voice-Affirmation',
        'subtitle': 'Selbstsuggestion mit eigener Stimme (Coué)',
        'color': const Color(0xFFE91E63),
        'category': 'psyche',
        'screen': const VoiceAffirmationScreen(),
      },

      // 📊 Biorhythmus cinematic — 6 Zyklen, 90-Tage-Chart, Critical Days
      {
        'icon': Icons.show_chart,
        'iconEmoji': '📊',
        'title': 'Biorhythmus',
        'subtitle': '6 Zyklen · 90-Tage-Chart · Critical Days · Mondphase',
        'color': const Color(0xFF26C6DA),
        'category': 'astro',
        'screen': const BiorhythmChartScreen(),
      },
      // 📊 Biorhythmus-Kompatibilität — zwei Geburtsdaten vergleichen
      {
        'icon': Icons.compare_arrows,
        'iconEmoji': '🔗',
        'title': 'Biorhythmus-Kompat',
        'subtitle': 'Zwei Personen heute vergleichen',
        'color': const Color(0xFF00897B),
        'category': 'astro',
        'screen': const BiorhythmCompatibilityScreen(),
      },

      // ❤️ Biometrie-Analyse — HR/HRV Verlauf als Diagramme + Detailwerte
      {
        'icon': Icons.monitor_heart,
        'iconEmoji': '❤️',
        'title': 'Biometrie-Analyse',
        'subtitle': 'Herzfrequenz & HRV als Charts · Session-Details',
        'color': const Color(0xFFE53935),
        'category': 'gesundheit',
        'screen': const BiometrieScreen(),
      },

      // ☯ I-Ging Münzwurf-Orakel (cinematic) · Wandlung + AI + Verlauf
      // (Simple I-Ging entfernt v5.43.1 - Muenzwurf ist die bessere Variante)
      {
        'icon': Icons.casino,
        'iconEmoji': '🪙',
        'title': 'I-Ging Münzwurf',
        'subtitle': 'Wandlungs-Lesung mit AI · Verlauf',
        'color': const Color(0xFF7C4DFF),
        'category': 'orakel',
        'screen': const IChingOracleScreen(),
      },

      // ═══════════════════════════════════════════════════════════
      // 🌌 KOSMOS-TOOLS — Planeten & Recherche
      // ═══════════════════════════════════════════════════════════

      // 🪐 Planeten & Transite
      {
        'icon': Icons.public,
        'iconEmoji': '🪐',
        'title': 'Planeten & Transite',
        'subtitle': 'Kosmische Einflüsse heute',
        'color': const Color(0xFF1A237E),
        'category': 'astro',
        'screen': const PlanetaryTransitScreen(),
      },

      // 🔮 Spirituelle Recherche
      {
        'icon': Icons.search,
        'iconEmoji': '🔮',
        'title': 'Spirituelle Recherche',
        'subtitle': 'Bücher, Studien & Wissen',
        'color': const Color(0xFF4A148C),
        'category': 'wissen',
        'screen': const EnergieRechercheScreen(),
      },
    ];
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final profile = await _storage.loadEnergieProfile();
      setState(() {
        _profile = profile;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Fehler beim Laden: ${wbErrorText(e)}';
        _isLoading = false;
      });
      if (kDebugMode) {
        debugPrint('❌ Fehler beim Laden des Profils: $e');
      }
    }
  }

  // E2: stabiler Favoriten-Key pro Tool (identisch zur FavoriteButton-itemId).
  String _toolFavId(Map<String, dynamic> tool) =>
      'spirit_tool_${tool['title']}';

  /// Records a tool open so it surfaces under the "Zuletzt benutzt" filter.
  void _recordToolUsage(Map<String, dynamic> tool) {
    final id = _toolFavId(tool);
    RecentToolsService.instance.record(id).then((_) {
      if (mounted) {
        setState(() => _recentToolIds = RecentToolsService.instance.recent);
      }
    });
  }

  List<Map<String, dynamic>> get _filteredTools {
    if (_selectedCategory == 'all') return _allTools;
    if (_selectedCategory == 'favorites') {
      return _allTools
          .where((tool) => FavoritesService.isFavorite(_toolFavId(tool)))
          .toList();
    }
    if (_selectedCategory == 'recent') {
      // Order tools by recency using the stored ID list.
      final byId = {for (final t in _allTools) _toolFavId(t): t};
      return [
        for (final id in _recentToolIds)
          if (byId[id] != null) byId[id]!,
      ];
    }
    return _allTools
        .where((tool) => tool['category'] == _selectedCategory)
        .toList();
  }

  int _getCategoryCount(String category) {
    if (category == 'all') return _allTools.length;
    if (category == 'favorites') {
      return _allTools
          .where((tool) => FavoritesService.isFavorite(_toolFavId(tool)))
          .length;
    }
    if (category == 'recent') {
      final ids = _allTools.map(_toolFavId).toSet();
      return _recentToolIds.where(ids.contains).length;
    }
    return _allTools.where((tool) => tool['category'] == category).length;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle.merge(
      style: const TextStyle(
        decoration: TextDecoration.none,
        decorationColor: Colors.transparent,
        fontFamily: 'Roboto',
        letterSpacing: 0.1,
        height: 1.25,
      ),
      child: WBScaffold(
        world: WBWorld.energie,
        backgroundColor: _bg,
        // v119: Spirit-Tools koennen vom Admin komplett gesperrt werden.
        body: RestrictionGate(
          scope: 'spirit_tools',
          toolLabel: 'Spirit-Tools',
          child: _isLoading
              ? _buildLoadingState()
              : _error != null
                  ? _buildErrorState()
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        const ExcludeSemantics(
                          child: WBRemotePicture(
                            'assets/images/materials/energie_page.webp',
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            fallback: SizedBox.expand(),
                          ),
                        ),
                        RefreshIndicator(
                          onRefresh: _loadProfile,
                          color: _purple,
                          backgroundColor: _cardB,
                          displacement: 60,
                          child: CustomScrollView(
                            physics: const BouncingScrollPhysics(
                              parent: AlwaysScrollableScrollPhysics(),
                            ),
                            slivers: [
                              _buildHeroHeader(),
                              _buildCategoryFilterSliver(),
                              _buildDailyInspirationSliver(),
                              _buildToolsGrid(),
                              const SliverPadding(
                                padding: EdgeInsets.only(bottom: 120),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
        ),
      ),
    );
  }

  // ── KOPFBILD ───────────────────────────────────────────────────────────
  static const _ink = Color(0xFFF3ECE0);
  static const _inkSoft = Color(0xFFCFC6D6);

  Widget _buildHeroHeader() {
    return SliverToBoxAdapter(
      child: FadeTransition(
        opacity: _entryAnim,
        child: SizedBox(
          height: 270,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ShaderMask(
                shaderCallback: (r) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white, Colors.white, Colors.transparent],
                  stops: [0, 0.62, 1],
                ).createShader(r),
                blendMode: BlendMode.dstIn,
                child: const WBRemotePicture(
                  'assets/images/spirit/header.webp',
                  width: double.infinity,
                  height: 270,
                  fit: BoxFit.cover,
                  fallback: SizedBox.expand(),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: _buildHeaderText()),
                      const SizedBox(width: 12),
                      Text(
                        '${_allTools.length} Werkzeuge',
                        style: const TextStyle(
                          color: _inkSoft,
                          fontSize: 13,
                          shadows: _textShadow,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _textShadow = [
    Shadow(color: Color(0xE6000000), blurRadius: 8, offset: Offset(0, 1)),
  ];

  Widget _buildHeaderText() {
    final name = (_profile?.firstName.isNotEmpty == true)
        ? _profile!.firstName
        : _profile?.username ?? 'Suchende/r';
    return Row(
      children: [
        SizedBox.square(
          dimension: 48,
          child: WBMaterialSurface(
            WBMaterial.slateChip,
            child: Center(
              child: WBEmojiIcon(_profile?.avatarEmoji ?? '🔮', size: 22),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Spirit',
                style: TextStyle(
                  color: _inkSoft,
                  fontSize: 13,
                  shadows: _textShadow,
                ),
              ),
              Text(
                name,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                  shadows: _textShadow,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Container(
      color: _bg,
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(_purple),
            ),
            SizedBox(height: 20),
            Text(
              'Lade Spirit-Werkzeuge …',
              style: TextStyle(fontSize: 15, color: _inkSoft),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      color: _bg,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 56, color: _inkSoft),
              const SizedBox(height: 16),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: _inkSoft),
              ),
              const SizedBox(height: 20),
              WBPressable(
                onTap: _loadProfile,
                child: const WBMaterialSurface(
                  WBMaterial.amethystChip,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 26, vertical: 13),
                    child: Text(
                      'Erneut versuchen',
                      style: TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryFilterSliver() {
    return SliverToBoxAdapter(
      child: FadeTransition(
        opacity: _entryAnim,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Row(
            children: [
              for (final cat in const [
                ['all', 'Alle'],
                ['recent', 'Zuletzt'],
                ['favorites', 'Favoriten'],
                ['numerologie', 'Numerologie'],
                ['astro', 'Astrologie'],
                ['orakel', 'Orakel'],
                ['energie', 'Energie'],
                ['meditation', 'Meditation'],
                ['psyche', 'Psyche'],
                ['gesundheit', 'Gesundheit'],
                ['wissen', 'Wissen'],
              ])
                if (_getCategoryCount(cat[0]) > 0) ...[
                  _buildCategoryChip(
                    cat[0],
                    cat[1],
                    _getCategoryCount(cat[0]),
                  ),
                  const SizedBox(width: 8),
                ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String category, String label, int count) {
    final isSelected = _selectedCategory == category;
    return WBPressable(
      selected: isSelected,
      onTap: () => setState(() => _selectedCategory = category),
      child: WBMaterialSurface(
        isSelected ? WBMaterial.amethystChip : WBMaterial.slateChip,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Text.rich(
            TextSpan(
              text: label,
              children: [
                TextSpan(
                  text: '  $count',
                  style: const TextStyle(color: _inkSoft, fontSize: 12),
                ),
              ],
            ),
            style: TextStyle(
              color: _ink,
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              shadows: _textShadow,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDailyInspirationSliver() {
    final quotes = [
      '"Deine Energie zieht an, was du ausstrahlst."',
      '"Stille ist die Sprache Gottes, alles andere ist schlechte Übersetzung."',
      '"Du bist nicht ein Mensch auf einer spirituellen Reise, sondern ein Geist auf einer menschlichen Erfahrung."',
      '"Wahres Erwachen beginnt mit der Stille in dir."',
      '"Dein Licht kann die Dunkelheit der Welt erhellen."',
    ];
    final quote = quotes[DateTime.now().day % quotes.length];

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: WBMaterialSurface(
          WBMaterial.slatePanel,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tägliche Inspiration',
                  style: TextStyle(color: Color(0xFFD9BE8C), fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  quote,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 15,
                    height: 1.45,
                    shadows: _textShadow,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildToolsGrid() {
    final tools = _filteredTools;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 230,
          childAspectRatio: 0.82,
          crossAxisSpacing: 12,
          mainAxisSpacing: 14,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildToolCard(tools[index]),
          childCount: tools.length,
        ),
      ),
    );
  }

  void _openTool(Map<String, dynamic> tool) {
    _recordToolUsage(tool);
    final screen = tool['screen'] as Widget?;
    final builder = tool['screenBuilder'] as Widget Function()?;
    if (screen != null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    } else if (builder != null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => builder()));
    }
  }

  Widget _buildToolCard(Map<String, dynamic> tool) {
    final title = tool['title'] as String;
    final emoji = ColoredBox(
      color: _card,
      child: Align(
        alignment: const Alignment(0, -0.4),
        child: WBEmojiIcon(tool['iconEmoji'] as String, size: 56),
      ),
    );
    final photo = spiritToolPhoto(title);
    return WBPressable(
      onTap: () => _openTool(tool),
      child: DecoratedBox(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0xB3000000),
              blurRadius: 14,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (_, box) => Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                padding: const EdgeInsets.all(1.5),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(19),
                  child: photo == null
                      ? emoji
                      : WBRemotePicture(
                          photo,
                          width: box.maxWidth,
                          height: box.maxHeight,
                          fit: BoxFit.cover,
                          fallback: emoji,
                        ),
                ),
              ),
              // Only as dark as the label needs.
              Padding(
                padding: const EdgeInsets.all(1.5),
                child: DecoratedBox(
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    borderRadius: BorderRadius.circular(19),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x00000000),
                        Color(0xB80B0712),
                        Color(0xE60B0712),
                      ],
                      stops: [0.48, 0.74, 1],
                    ),
                  ),
                ),
              ),
              const IgnorePointer(
                child: WBMaterialSurface(WBMaterial.brassFrame),
              ),
              Positioned(
                left: 14,
                right: 12,
                bottom: 13,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        shadows: _textShadow,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tool['subtitle'] as String,
                      style: const TextStyle(
                        color: _inkSoft,
                        fontSize: 12,
                        height: 1.3,
                        shadows: _textShadow,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: FavoriteButton(
                  itemId: 'spirit_tool_$title',
                  itemType: FavoriteType.narrative,
                  itemTitle: title,
                  itemDescription: tool['subtitle'] as String?,
                  size: 20,
                  // E2: Favoriten-Filter + Counts live aktualisieren
                  onChanged: (_) {
                    if (mounted) setState(() {});
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
