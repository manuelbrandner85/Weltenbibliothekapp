import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import '../../widgets/restriction_gate.dart';
import 'tools/cosmic_energy_tools.dart';
import '../../services/storage_service.dart';
import '../../services/favorites_service.dart';
import '../../services/recent_tools_service.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import '../../widgets/favorite_button.dart';
import '../../widgets/wb/wb_material_surface.dart';
import '../../widgets/wb/wb_photo_tile.dart';
import '../../widgets/wb/wb_remote_picture.dart';
import 'spirit_diary_screen.dart';
import 'spirit_people_screen.dart';
import 'pair_screen.dart';
import 'spirit_tool_host.dart';
import 'spirit_tool_info.dart';
import 'spirit_tool_photos.dart';
import '../../services/spirit_day.dart';
import '../../services/spirit_tag_karte.dart';
import '../../services/personal_transits.dart';
import '../../widgets/spirit_for_you.dart';
import '../shared/profile_editor_screen.dart';
import '../../models/favorite.dart';
import '../../models/energie_profile.dart';
import 'astral_journal_screen.dart';
import 'enneagramm_screen.dart';
import 'handlinien_screen.dart';
import 'ikigai_screen.dart';
import 'krafttiere_screen.dart';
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
import 'calculators/god_oracle_chat_screen.dart'; // 🏛️ Götter-KI-Dialog
import 'calculators/dream_pattern_analysis_screen.dart'; // 💭 Traum-Muster
// 🔮 Tarot-Legesysteme (alt)
import 'calculators/tarot_oracle_screen.dart'; // 🔮 Cinematic mit AI-Lesung
import 'calculators/tarot_lexicon_screen.dart'; // 📚 78-Karten-Lexikon
import 'calculators/runes_oracle_screen.dart'; // ᚱ Elder Futhark Cinematic
import 'calculators/pendulum_oracle_screen.dart'; // 🪀 Pendel Ja/Nein-Orakel
import 'calculators/galdr_meditation_screen.dart'; // ᚠ Galdr-Gesang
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
import 'calculators/moon_calendar_tool_screen.dart'; // 🌕 v19 Mondkalender
import 'calculators/dream_interpretation_tool_screen.dart'; // 💭 v20 Traumdeutung
import 'calculators/body_scan_tool_screen.dart'; // 🧘 v21 Körperscan
import 'calculators/ancestral_work_tool_screen.dart'; // 🕯️ v23 Ahnenarbeit
import 'calculators/shamanic_journey_tool_screen.dart'; // 🥁 v24 Schamanische Reise (Timer)
import '../ursprung/heilkunde/visionen_screen.dart';
import 'calculators/shamanic_guided_journey_screen.dart'; // 🥁 AI-Guided cinematic
import 'frequency_generator_screen.dart'; // 🎵 FREQUENCY GENERATOR
import 'frequenz_regler_screen.dart';
import 'merkaba_screen.dart';
import 'mudras_screen.dart';
// 🆕 V115 MEGA UPDATE TOOLS
import 'planetary_transit_screen.dart'; // 🪐 Planeten & Transite
import 'buchorakel_screen.dart';
import 'jahresherrscher_screen.dart';
import 'jahreshoroskop_screen.dart';
import 'neumond_wuensche_screen.dart';
import 'stunden_tage_screens.dart';
import 'tarot_geburtskarte_screen.dart';
import 'weltzeichen_screens.dart';
import 'zahlen_screens.dart';
import 'energie_recherche_screen.dart'; // 🔮 Spirituelle Recherche
import 'ausbau/altar_screen.dart';
import 'ausbau/ayurveda_screen.dart';
import 'ausbau/einschlafreisen_screen.dart';
import 'ausbau/fruehere_leben_screen.dart';
import 'ausbau/geistfuehrer_screen.dart';
import 'ausbau/herzatem_screen.dart';
import 'ausbau/inneres_kind_screen.dart';
import 'ausbau/kaffeesatz_screen.dart';
import 'ausbau/klartraum_screen.dart';
import 'ausbau/kraftort_heute_screen.dart';
import 'ausbau/lenormand_screen.dart';
import 'ausbau/lichtkreis_screen.dart';
import 'ausbau/meridiane_screen.dart';
import 'ausbau/ortslinien_screen.dart';
import 'ausbau/pilgerweg_screen.dart';
import 'ausbau/qigong_screen.dart';
import 'ausbau/raeuchern_screen.dart';
import 'ausbau/reiki_screen.dart';
import 'ausbau/sigillen_screen.dart';
import 'ausbau/sternenhimmel_screen.dart';
import 'ausbau/zeichen_screen.dart';
import 'ausbau/mystiker_screen.dart';
import '../ursprung/tools/breath_hold_timer_screen.dart';
import '../ursprung/tools/breathmaster_screen.dart';
import '../ursprung/tools/reality_architect_screen.dart';

/// All Spirit tools by title; texts are in spirit_tool_info.dart.
final List<Map<String, dynamic>> _spiritTools = [
  // === KOSMISCHE ENERGIE-WERKZEUGE (key-frei, Live-Daten) ===
  {
    'icon': Icons.nightlight_round,
    'iconEmoji': '🌙',
    'title': 'Mondphasen',
    'color': const Color(0xFF7C4DFF),
    'category': 'astro',
    'screen': const MoonPhaseScreen(),
  },
  {
    'icon': Icons.graphic_eq_rounded,
    'iconEmoji': '〰️',
    'title': 'Erd-Resonanz',
    'color': const Color(0xFFB388FF),
    'category': 'energie',
    'screen': const SchumannResonanceScreen(),
  },
  {
    'icon': Icons.self_improvement_rounded,
    'iconEmoji': '🧘',
    'title': 'Tages-Mantra',
    'color': const Color(0xFF9575CD),
    'category': 'meditation',
    'screen': const DailyMantraScreen(),
  },
  // === KERN-TOOLS (6 Original-Calculators) ===
  {
    'icon': Icons.calculate,
    'iconEmoji': '🔢',
    'title': 'Numerologie',
    'color': const Color(0xFFAD22C5),
    'category': 'numerologie',
    'screen': const NumerologyCalculatorScreen(),
  },
  // 🎓 Numerologie-Quiz -- Wissens-Check mit Gamification
  {
    'icon': Icons.school_rounded,
    'iconEmoji': '🎓',
    'title': 'Numerologie-Quiz',
    'color': const Color(0xFFE091EE),
    'category': 'numerologie',
    'screen': const NumerologyQuizScreen(),
  },
  // 🏠 Alltags-Numerologie -- Adresse, Telefon, Kennzeichen
  {
    'icon': Icons.home_rounded,
    'iconEmoji': '🏠',
    'title': 'Alltags-Numerologie',
    'color': const Color(0xFF7C4DFF),
    'category': 'numerologie',
    'screen': const EverydayNumerologyScreen(),
  },
  {
    'icon': Icons.grid_view,
    'title': 'Lo-Shu-Quadrat',
    'color': const Color(0xFF7C4DFF),
    'category': 'numerologie',
    'screen': const LoShuScreen(),
  },
  {
    'icon': Icons.badge,
    'title': 'Namen vergleichen',
    'color': const Color(0xFF7C4DFF),
    'category': 'numerologie',
    'screen': const NamenVergleichScreen(),
  },
  {
    'icon': Icons.psychology,
    'iconEmoji': '🧠',
    'title': 'Archetypen',
    'color': const Color(0xFF6E39CD),
    'category': 'psyche',
    'screen': const ArchetypeCalculatorScreen(),
  },
  // 🧠 Archetypen-Quiz — Pearson-12-Test mit Szenario-Fragen
  {
    'icon': Icons.quiz,
    'iconEmoji': '🎭',
    'title': 'Archetypen-Quiz',
    'color': const Color(0xFF6E39CD),
    'category': 'psyche',
    'screen': const ArchetypeQuizScreen(),
  },
  {
    'icon': Icons.spa,
    'iconEmoji': '🌈',
    'title': 'Chakren',
    'color': const Color(0xFFE91E63),
    'category': 'energie',
    'screen': const ChakraHubScreen(),
  },
  {
    'icon': Icons.account_tree,
    'iconEmoji': '🌳',
    'title': 'Kabbala',
    'color': const Color(0xFF00D3ED),
    'category': 'numerologie',
    'screen': const KabbalahCalculatorScreen(),
  },
  {
    'icon': Icons.auto_awesome,
    'iconEmoji': '✨',
    'title': 'Hermetik',
    'color': const Color(0xFFFF9800),
    'category': 'wissen',
    'screen': const HermeticCalculatorScreen(),
  },
  // ✨ Reality-Check — Erweiterung zu Hermetik: aktuelle Lebenssituation
  // gegen die 7 Prinzipien prüfen, top-2-Hinweise + Praxis-Vorschlag.
  {
    'icon': Icons.psychology_outlined,
    'iconEmoji': '🔍',
    'title': 'Reality-Check',
    'color': const Color(0xFFFF9800),
    'category': 'psyche',
    'screen': const HermeticRealityCheckScreen(),
  },
  {
    'icon': Icons.translate,
    'iconEmoji': '📖',
    'title': 'Gematria',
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
    'color': const Color(0xFFAD22C5),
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
    'color': const Color(0xFF37474F),
    'category': 'astro',
    'screen': const MoonCalendarToolScreen(),
  },
  {
    'icon': Icons.calendar_today,
    'title': 'Guter Tag',
    'color': const Color(0xFF37474F),
    'category': 'astro',
    'screen': const GuterTagScreen(),
  },
  {
    'icon': Icons.edit_note_rounded,
    'title': 'Neumond-Wünsche',
    'color': const Color(0xFF37474F),
    'category': 'rituale',
    'screen': const NeumondWuenscheScreen(),
  },

  // 🔮 Tarot-Tagesziehung
  {
    'icon': Icons.auto_awesome,
    'iconEmoji': '🔮',
    'title': 'Tarot',
    'color': const Color(0xFF4A148C),
    'category': 'orakel',
    'screen': const TarotDailyDrawScreen(),
  },

  // 🪀 Pendel-Orakel
  {
    'icon': Icons.touch_app,
    'iconEmoji': '🪀',
    'title': 'Pendel',
    'color': const Color(0xFF8E5BD0),
    'category': 'orakel',
    'screen': const PendulumOracleScreen(),
  },

  // 💎 Kristall-Datenbank
  {
    'icon': Icons.diamond,
    'iconEmoji': '💎',
    'title': 'Kristalle',
    'color': const Color(0xFF107EEB),
    'category': 'energie',
    'screen': const CrystalDatabaseScreen(),
  },
  // 💎 Kristall-Foto-Erkennung — Cloudflare Workers AI Vision
  {
    'icon': Icons.camera,
    'iconEmoji': '🔍',
    'title': 'Kristall-Foto-KI',
    'color': const Color(0xFF107EEB),
    'category': 'energie',
    'screen': const CrystalPhotoIdScreen(),
  },

  // 📿 Meditation-Timer
  {
    'icon': Icons.timer,
    'iconEmoji': '📿',
    'title': 'Meditation',
    'color': const Color(0xFF4527A0),
    'category': 'meditation',
    'screen': const MeditationTimerScreen(),
  },
  // 🧘 Audio-Meditationen — 5 TTS-geleitete Sessions (5-10 Min)
  {
    'icon': Icons.headphones,
    'iconEmoji': '🎧',
    'title': 'Audio-Meditation',
    'color': const Color(0xFF4527A0),
    'category': 'meditation',
    'screen': const AudioMeditationScreen(),
  },

  // 🌈 Aura-Quiz (12 Fragen → dominante Aura-Farbe via Farbpsychologie)
  {
    'icon': Icons.color_lens,
    'iconEmoji': '🌈',
    'title': 'Aura-Quiz',
    'color': const Color(0xFFAD1457),
    'category': 'energie',
    'screen': const AuraQuizScreen(),
  },

  // 🧬 Epigenetik & Gen-Expression (ersetzt 12-Strang-DNA, evidenzbasiert)
  {
    'icon': Icons.biotech,
    'iconEmoji': '🧬',
    'title': 'Epigenetik',
    'color': const Color(0xFF00695C),
    'category': 'wissen',
    'screen': const EpigenetikCoachScreen(),
  },

  // 🎵 Frequenz-Generator
  {
    'icon': Icons.graphic_eq,
    'iconEmoji': '🎵',
    'title': 'Frequenzen',
    'color': const Color(0xFFD32F2F),
    'category': 'heilung',
    'screen': null, // Create on tap (not const-constructable)
    'screenBuilder': () => const FrequencyGeneratorScreen(),
  },
  {
    'icon': Icons.tune_rounded,
    'iconEmoji': '🎵',
    'title': 'Frequenz-Generator',
    'color': const Color(0xFFD32F2F),
    'category': 'heilung',
    'screen': null,
    'screenBuilder': () => const FrequenzReglerScreen(),
  },

  // 🌌 Akasha-Chronik cinematic — Journal + AI-Reflexion + Mood-Tracker
  {
    'icon': Icons.menu_book,
    'iconEmoji': '🌌',
    'title': 'Akasha-Chronik',
    'color': const Color(0xFF7C4DFF),
    'category': 'orakel',
    'screen': const AkashaChronicleScreen(),
  },

  // 🕉️ Mantra-Bibliothek (Original)
  {
    'icon': Icons.record_voice_over,
    'iconEmoji': '🕉️',
    'title': 'Mantras',
    'color': const Color(0xFFE65100),
    'category': 'meditation',
    'screen': const MantraLibraryScreen(),
  },
  // 🕉️ Mantra-Guide (v95) -- einsteigerfreundlich
  {
    'icon': Icons.menu_book_rounded,
    'iconEmoji': '🕉️',
    'title': 'Mantra-Guide',
    'color': const Color(0xFFAD22C5),
    'category': 'meditation',
    'screen': const MantraGuideScreen(),
  },
  // 🕉️ Mantra-Praxis (advanced) — Audio + 108-Mala + Tagesmantra
  {
    'icon': Icons.spa,
    'iconEmoji': '📿',
    'title': 'Mantra-Praxis',
    'color': const Color(0xFFFFB300),
    'category': 'meditation',
    'screen': const MantraPracticeScreen(),
  },

  // 🔯 Heilige Geometrie · Interaktiver Konstruktor (cinematic)
  {
    'icon': Icons.hexagon_outlined,
    'iconEmoji': '🔯',
    'title': 'Heilige Geometrie',
    'color': const Color(0xFF00838F),
    'category': 'energie',
    'screen': const SacredGeometryConstructorScreen(),
  },
  // 🌀 Animierte Geometrie — Live-Stroke-Animation der 8 Hauptformen
  {
    'icon': Icons.architecture,
    'iconEmoji': '🌀',
    'title': 'Animierte Geometrie',
    'color': const Color(0xFF00ACC1),
    'category': 'energie',
    'screen': const AnimatedSacredGeometryScreen(),
  },
  {
    'icon': Icons.change_history_outlined,
    'iconEmoji': '🔯',
    'title': 'Merkaba',
    'color': const Color(0xFF00ACC1),
    'category': 'energie',
    'screen': const MerkabaScreen(),
  },

  // 🌍 Erdung-Übungen
  {
    'icon': Icons.nature_people,
    'iconEmoji': '🌍',
    'title': 'Erdung',
    'color': const Color(0xFF558B2F),
    'category': 'meditation',
    'screen': const GroundingExercisesScreen(),
  },

  // 🦋 Transformation-Journey cinematic — 5-Dim + Streak + Korrelationen
  {
    'icon': Icons.trending_up,
    'iconEmoji': '🦋',
    'title': 'Transformation',
    'color': const Color(0xFFFF7043),
    'category': 'psyche',
    'screen': const TransformationJourneyScreen(),
  },
  // 📸 Vor/Nach-Foto — Body/Mind/Soul Timeline mit Vergleich
  {
    'icon': Icons.photo_camera,
    'iconEmoji': '📸',
    'title': 'Vor/Nach-Foto',
    'color': const Color(0xFFF57C00),
    'category': 'psyche',
    'screen': const PhotoProgressScreen(),
  },

  // 🔱 Heilige Symbole multikulturell (ersetzt esoterische Lichtsprache,
  // mit echten etymologischen/historischen Bedeutungen via Wikipedia-API)
  {
    'icon': Icons.brightness_high,
    'iconEmoji': '🔱',
    'title': 'Heilige Symbole',
    'color': const Color(0xFFFDD835),
    'category': 'energie',
    'screen': const SacredSymbolsScreen(),
  },

  // 🧘‍♀️ Yoga Asana
  {
    'icon': Icons.self_improvement,
    'iconEmoji': '🧘‍♀️',
    'title': 'Yoga Asanas',
    'color': const Color(0xFF00695C),
    'category': 'meditation',
    'screen': const YogaAsanaGuideScreen(),
  },
  {
    'icon': Icons.front_hand_outlined,
    'iconEmoji': '🙏',
    'title': 'Mudras',
    'color': const Color(0xFF8D6E3F),
    'category': 'meditation',
    'screen': const MudrasScreen(),
  },

  // 🌺 Göttinnen & Götter Orakel
  {
    'icon': Icons.auto_awesome,
    'iconEmoji': '🌺',
    'title': 'Götter-Orakel',
    'color': const Color(0xFF7316AC),
    'category': 'orakel',
    'screen': const GoddessOracleScreen(),
  },
  // 🏛️ Götter-KI-Dialog — chatte mit der Persona eines gewählten Gottes
  {
    'icon': Icons.forum,
    'iconEmoji': '🏛️',
    'title': 'Götter-Dialog',
    'color': const Color(0xFF7316AC),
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
    'color': const Color(0xFF1A237E),
    'category': 'psyche',
    'screen': const DreamInterpretationToolScreen(),
  },
  // 💭 Traum-Muster — KI-Jungianische Analyse über die letzten 60 Träume
  {
    'icon': Icons.analytics,
    'iconEmoji': '🔮',
    'title': 'Traum-Muster KI',
    'color': const Color(0xFF1A237E),
    'category': 'psyche',
    'screen': const DreamPatternAnalysisScreen(),
  },

  // 🧘 Körperscan (v21 – Chakra-Symptom-Scanner)
  {
    'icon': Icons.sensors,
    'iconEmoji': '🧘',
    'title': 'Körperscan',
    'color': const Color(0xFFE91E63),
    'category': 'meditation',
    'screen': const BodyScanToolScreen(),
  },
  // 🧘 Audio-Körperscan — 10 Min TTS-geführte Vipassana
  {
    'icon': Icons.spatial_audio,
    'iconEmoji': '🎙️',
    'title': 'Audio-Körperscan',
    'color': const Color(0xFFE91E63),
    'category': 'meditation',
    'screen': const AudioBodyScanScreen(),
  },

  // 🔮 Tarot-Legesysteme — 1/3/5/10-Karten-Spreads
  {
    'icon': Icons.style,
    'iconEmoji': '🃏',
    'title': 'Tarot-Orakel',
    'color': const Color(0xFF8E5AE2),
    'category': 'orakel',
    'screen': const TarotOracleScreen(),
  },
  // 📚 Tarot-Lexikon -- alle 78 Karten browsebar (v95)
  {
    'icon': Icons.menu_book_rounded,
    'iconEmoji': '📚',
    'title': 'Tarot-Lexikon',
    'color': const Color(0xFFE091EE),
    'category': 'orakel',
    'screen': const TarotLexiconScreen(),
  },
  {
    'icon': Icons.cake,
    'title': 'Tarot-Geburtskarte',
    'color': const Color(0xFFE091EE),
    'category': 'orakel',
    'screen': const TarotGeburtskarteScreen(),
  },
  {
    'icon': Icons.menu_book_rounded,
    'title': 'Buchorakel',
    'color': const Color(0xFF7C4DFF),
    'category': 'orakel',
    'screen': const BuchorakelScreen(),
  },

  // 🕯️ Ahnenarbeit (v23 – Ahnen, Muster, Rituale)
  {
    'icon': Icons.family_restroom,
    'iconEmoji': '🕯️',
    'title': 'Ahnenarbeit',
    'color': const Color(0xFFD4A24C),
    'category': 'rituale',
    'screen': const AncestralWorkToolScreen(),
  },

  // 🥁 Schamanische Reise · AI-Guided 5-Phasen cinematic
  {
    'icon': Icons.nightlight_round,
    'iconEmoji': '🥁',
    'title': 'Schamanen-Reise',
    'color': const Color(0xFF6D4C41),
    'category': 'orte',
    'screen': const ShamanicGuidedJourneyScreen(),
  },
  // 🥁 Klassische Trommel-Reise (Timer + Manuelles Journal)
  {
    'icon': Icons.timer_rounded,
    'iconEmoji': '🥁',
    'title': 'Trommel-Timer',
    'color': const Color(0xFF8E5AE2),
    'category': 'meditation',
    'screen': const ShamanicJourneyToolScreen(),
  },
  // 🌿 Plants of visions, the same pages as in Ursprung > Heilkunde
  {
    'icon': Icons.spa_rounded,
    'iconEmoji': '🌿',
    'title': 'Pflanzen der Visionen',
    'color': const Color(0xFF5E8C4A),
    'category': 'wissen',
    'screen': const VisionenScreen(),
  },

  // ♓ Geburtshoroskop 360° — Cinematic Visual-Chart
  {
    'icon': Icons.brightness_2,
    'iconEmoji': '♓',
    'title': 'Geburtshoroskop 360°',
    'color': const Color(0xFF895AD9),
    'category': 'astro',
    'screen': const BirthChart360Screen(),
  },
  {
    'icon': Icons.cake,
    'title': 'Jahreshoroskop',
    'color': const Color(0xFF895AD9),
    'category': 'astro',
    'screen': const JahreshoroskopScreen(),
  },
  {
    'icon': Icons.calendar_today,
    'title': 'Jahresherrscher',
    'color': const Color(0xFF895AD9),
    'category': 'astro',
    'screen': const JahresherrscherScreen(),
  },
  {
    'icon': Icons.pets,
    'title': 'Chinesisches Horoskop',
    'color': const Color(0xFF895AD9),
    'category': 'astro',
    'screen': const ChinesischScreen(),
  },
  {
    'icon': Icons.eco,
    'title': 'Maya und Baumkreis',
    'color': const Color(0xFF895AD9),
    'category': 'astro',
    'screen': const MayaKeltenScreen(),
  },
  {
    'icon': Icons.nights_stay,
    'title': 'Vedisches Horoskop',
    'color': const Color(0xFF895AD9),
    'category': 'astro',
    'screen': const VedischScreen(),
  },
  {
    'icon': Icons.explore,
    'title': 'Feng Shui',
    'color': const Color(0xFF895AD9),
    'category': 'astro',
    'screen': const FengShuiScreen(),
  },

  // 🌀 Human Design — cinematic Body-Graph mit Visual-Zentren
  {
    'icon': Icons.bubble_chart_rounded,
    'iconEmoji': '🌀',
    'title': 'Human Design',
    'color': const Color(0xFF00ACC1),
    'category': 'astro',
    'screen': const HumanDesignBodyGraphScreen(),
  },

  // ᚱ Runen-Orakel cinematic — Cast-Animation, 3 Spreads, AI, Bind-Rune
  {
    'icon': Icons.auto_stories,
    'iconEmoji': 'ᚱ',
    'title': 'Runen-Orakel',
    'color': const Color(0xFF1B5E20),
    'category': 'orakel',
    'screen': const RunesOracleScreen(),
  },
  // ᚠ Galdr-Meditation -- Runen-Gesang (v95)
  {
    'icon': Icons.self_improvement_rounded,
    'iconEmoji': 'ᚠ',
    'title': 'Galdr-Meditation',
    'color': const Color(0xFFEBBE3A),
    'category': 'meditation',
    'screen': const GaldrMeditationScreen(),
  },
  // 🪬 Bind-Rune (v95)
  {
    'icon': Icons.auto_awesome_rounded,
    'iconEmoji': '🪬',
    'title': 'Binderune',
    'color': const Color(0xFFEBBE3A),
    'category': 'rituale',
    'screen': const BindRuneScreen(),
  },
  // 💎 Kristall-Finder (v95)
  {
    'icon': Icons.diamond_outlined,
    'iconEmoji': '💎',
    'title': 'Kristall-Finder',
    'color': const Color(0xFFAD22C5),
    'category': 'energie',
    'screen': const CrystalFinderScreen(),
  },
  // 🪨 Kristall-Kombi (v95)
  {
    'icon': Icons.style_rounded,
    'iconEmoji': '🪨',
    'title': 'Kristall-Kombi',
    'color': const Color(0xFFE091EE),
    'category': 'energie',
    'screen': const CrystalCombinerScreen(),
  },
  // 🎂 Geburtsstein-Matcher (v95)
  {
    'icon': Icons.cake_rounded,
    'iconEmoji': '🎂',
    'title': 'Geburtsstein-Matcher',
    'color': const Color(0xFFEBBE3A),
    'category': 'energie',
    'screen': const BirthstoneMatcherScreen(),
  },

  // 📚 Meine Kristall-Sammlung (v95)
  {
    'icon': Icons.collections_bookmark_rounded,
    'iconEmoji': '📚',
    'title': 'Meine Kristalle',
    'color': const Color(0xFFEBBE3A),
    'category': 'energie',
    'screen': const MyCrystalsScreen(),
  },

  // 💫 Affirmationen · Cinematic AI-Studio
  {
    'icon': Icons.format_quote,
    'iconEmoji': '💫',
    'title': 'Affirmationen',
    'color': const Color(0xFFE91E63),
    'category': 'psyche',
    'screen': const AffirmationsStudioScreen(),
  },
  // 💫 Voice-Affirmationen — eigene Stimme aufnehmen + loopen
  {
    'icon': Icons.mic_external_on,
    'iconEmoji': '🎤',
    'title': 'Voice-Affirmation',
    'color': const Color(0xFFE91E63),
    'category': 'psyche',
    'screen': const VoiceAffirmationScreen(),
  },

  {
    'icon': Icons.favorite,
    'iconEmoji': '💞',
    'title': 'Ihr zwei',
    'color': const Color(0xFFE91E63),
    'category': 'astro',
    'screen': const SpiritPairScreen(),
  },
  // 📊 Biorhythmus cinematic — 6 Zyklen, 90-Tage-Chart, Critical Days
  {
    'icon': Icons.show_chart,
    'iconEmoji': '📊',
    'title': 'Biorhythmus',
    'color': const Color(0xFF1EDCF4),
    'category': 'astro',
    'screen': const BiorhythmChartScreen(),
  },

  // ☯ I-Ging Münzwurf-Orakel (cinematic) · Wandlung + AI + Verlauf
  // (Simple I-Ging entfernt v5.43.1 - Muenzwurf ist die bessere Variante)
  {
    'icon': Icons.casino,
    'iconEmoji': '🪙',
    'title': 'I-Ging Münzwurf',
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
    'color': const Color(0xFF1A237E),
    'category': 'astro',
    'screen': const PlanetaryTransitScreen(),
  },
  {
    'icon': Icons.schedule,
    'title': 'Planetenstunden',
    'color': const Color(0xFF1A237E),
    'category': 'astro',
    'screen': const PlanetenstundenScreen(),
  },

  // 🔮 Spirituelle Recherche
  {
    'icon': Icons.search,
    'iconEmoji': '🔮',
    'title': 'Spirituelle Recherche',
    'color': const Color(0xFF4A148C),
    'category': 'wissen',
    'screen': const EnergieRechercheScreen(),
  },

  // Getting to know yourself
  {
    'icon': Icons.hub,
    'title': 'Enneagramm',
    'color': const Color(0xFF8D6E63),
    'category': 'psyche',
    'screen': const EnneagrammScreen(),
  },
  {
    'icon': Icons.favorite_border,
    'title': 'Ikigai',
    'color': const Color(0xFF6D8B5E),
    'category': 'psyche',
    'screen': const IkigaiScreen(),
  },
  {
    'icon': Icons.back_hand,
    'title': 'Handlinien',
    'color': const Color(0xFFA1887F),
    'category': 'orakel',
    'screen': const HandlinienScreen(),
  },
  {
    'icon': Icons.pets,
    'title': 'Krafttiere',
    'color': const Color(0xFF8D8D7A),
    'category': 'energie',
    'screen': const KrafttiereScreen(),
  },
  {
    'icon': Icons.nightlight_round,
    'title': 'Astralreisen',
    'color': const Color(0xFF5C6BC0),
    'category': 'orte',
    'screen': const AstralJournalScreen(),
  },
  {
    'icon': Icons.local_fire_department,
    'title': 'Dein Altar',
    'color': const Color(0xFFD9A24E),
    'category': 'rituale',
    'screen': const AltarScreen(),
  },
  {
    'icon': Icons.spa,
    'title': 'Ayurveda-Typ',
    'color': const Color(0xFFC98A4B),
    'category': 'heilung',
    'screen': const AyurvedaScreen(),
  },
  {
    'icon': Icons.bedtime,
    'title': 'Einschlafreisen',
    'color': const Color(0xFF5C6BA8),
    'category': 'meditation',
    'screen': const EinschlafreisenScreen(),
  },
  {
    'icon': Icons.history,
    'title': 'Frühere Leben',
    'color': const Color(0xFF9C7B5C),
    'category': 'psyche',
    'screen': const FruehereLebenScreen(),
  },
  {
    'icon': Icons.explore,
    'title': 'Geistführer treffen',
    'color': const Color(0xFF7FA58C),
    'category': 'orte',
    'screen': const GeistfuehrerScreen(),
  },
  {
    'icon': Icons.favorite,
    'title': 'Atem und Herz',
    'color': const Color(0xFFD0706A),
    'category': 'meditation',
    'screen': const HerzatemScreen(),
  },
  {
    'icon': Icons.child_care,
    'title': 'Inneres Kind und Schatten',
    'color': const Color(0xFFC98BA0),
    'category': 'psyche',
    'screen': const InneresKindScreen(),
  },
  {
    'icon': Icons.search,
    'title': 'Kaffeesatz und Wachs lesen',
    'color': const Color(0xFF8D6E54),
    'category': 'orakel',
    'screen': const KaffeesatzScreen(),
  },
  {
    'icon': Icons.nights_stay,
    'title': 'Klartraum-Schule',
    'color': const Color(0xFF6C74C4),
    'category': 'psyche',
    'screen': const KlartraumScreen(),
  },
  {
    'icon': Icons.place,
    'title': 'Kraftort in deiner Nähe',
    'color': const Color(0xFF6E9A6A),
    'category': 'orte',
    'screen': const KraftortHeuteScreen(),
  },
  {
    'icon': Icons.style_rounded,
    'title': 'Lenormand-Karten',
    'color': const Color(0xFF9A6A8E),
    'category': 'orakel',
    'screen': const LenormandScreen(),
  },
  {
    'icon': Icons.light_mode,
    'title': 'Lichtkreis',
    'color': const Color(0xFFE6B857),
    'category': 'rituale',
    'screen': const LichtkreisScreen(),
  },
  {
    'icon': Icons.touch_app,
    'title': 'Meridiane und Druckpunkte',
    'color': const Color(0xFF6FA8A0),
    'category': 'heilung',
    'screen': const MeridianeScreen(),
  },
  {
    'icon': Icons.public,
    'title': 'Deine Orte auf der Welt',
    'color': const Color(0xFF4F93A8),
    'category': 'orte',
    'screen': const OrtslinienScreen(),
  },
  {
    'icon': Icons.flag,
    'title': 'Pilgerwege von zu Hause',
    'color': const Color(0xFF93885A),
    'category': 'orte',
    'screen': const PilgerwegScreen(),
  },
  {
    'icon': Icons.self_improvement,
    'title': 'Qigong und Tai Chi',
    'color': const Color(0xFF8FAE6B),
    'category': 'heilung',
    'screen': const QigongScreen(),
  },
  {
    'icon': Icons.local_fire_department,
    'title': 'Räuchern',
    'color': const Color(0xFFA48A78),
    'category': 'rituale',
    'screen': const RaeuchernScreen(),
  },
  {
    'icon': Icons.back_hand,
    'title': 'Reiki und Handauflegen',
    'color': const Color(0xFFE0A15A),
    'category': 'heilung',
    'screen': const ReikiScreen(),
  },
  {
    'icon': Icons.gesture,
    'title': 'Sigillen',
    'color': const Color(0xFFB07A4A),
    'category': 'rituale',
    'screen': const SigillenScreen(),
  },
  {
    'icon': Icons.star,
    'title': 'Sternenhimmel live',
    'color': const Color(0xFF5B7FC0),
    'category': 'astro',
    'screen': const SternenhimmelScreen(),
  },
  {
    'icon': Icons.star_rounded,
    'title': 'Zeichen im Alltag',
    'color': const Color(0xFFB9A04E),
    'category': 'orakel',
    'screen': const ZeichenScreen(),
  },
  {
    'icon': Icons.auto_stories,
    'title': 'Mystiker und Eingeweihte',
    'color': const Color(0xFFB48A5A),
    'category': 'wissen',
    'screen': const MystikerScreen(),
  },
  {
    'icon': Icons.air_rounded,
    'title': 'Atemmeister',
    'color': const Color(0xFF7FA6B8),
    'category': 'meditation',
    'screen': const BreathmasterScreen(),
  },
  {
    'icon': Icons.timer_outlined,
    'title': 'Atem anhalten',
    'color': const Color(0xFF7FA6B8),
    'category': 'meditation',
    'screen': const BreathHoldTimerScreen(),
  },
  {
    'icon': Icons.architecture,
    'title': 'Realitäts-Architekt',
    'color': const Color(0xFFB59A6A),
    'category': 'psyche',
    'screen': const RealityArchitectScreen(),
  },
];

Widget _spiritScreen(String title) {
  final tool = _spiritTools.firstWhere((t) => t['title'] == title);
  return tool['screen'] as Widget? ??
      (tool['screenBuilder'] as Widget Function())();
}

/// Opens a tool from anywhere, also when the Spirit page was never shown.
Future<void> oeffneSpiritWerkzeug(BuildContext context, String title) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SpiritToolHost(title: title, screenOf: _spiritScreen),
      ),
    );

/// Moderner Spirit-Tab mit ALLEN 16 originalen Tools
class SpiritTabModern extends StatefulWidget {
  const SpiritTabModern({super.key, this.jetzt});

  /// Fixed moment for pictures and tests.
  final DateTime? jetzt;

  @override
  State<SpiritTabModern> createState() => _SpiritTabModernState();
}

class _SpiritTabModernState extends State<SpiritTabModern>
    with SingleTickerProviderStateMixin {
  // ── Animations ─────────────────────────────────────────────────────────
  late AnimationController _entryCtrl;
  late Animation<double> _entryAnim;

  // ── Colors (identical to home dashboard) ───────────────────────────────
  static const _bg = Color(0xFF070608);
  static const _card = Color(0xFF100D12);
  static const _cardB = Color(0xFF141116);
  static const _purple = Color(0xFFCE31E8);

  // ── State ──────────────────────────────────────────────────────────────
  final _storage = StorageService();
  EnergieProfile? _profile;
  bool _isLoading = true;
  String? _error;
  String _selectedCategory = 'all';
  final _searchCtrl = TextEditingController();
  String _query = '';

  final _allTools = _spiritTools;

  // "Zuletzt benutzt": geordnete Tool-IDs (most-recent-first).
  List<String> _recentToolIds = [];

  // "Mein Spirit-Tag": stored place of the phone and today's transits.
  ({double lat, double lng})? _ort;
  String? _transitTag;
  EnergieProfile? _transitProfil;
  List<PersonalTransit> _transite = const [];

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
    openSpiritTool = oeffneSpiritWerkzeug;
    _loadProfile();
    _loadRecentTools();
    gespeicherterOrt().then((o) {
      if (mounted && o != null) setState(() => _ort = o);
    });
  }

  /// Favourites of merged tools go to the tool that replaced them.
  Future<void> _moveFavorites() async {
    for (final e in kMovedSpiritTools.entries) {
      final old = FavoritesService.getFavoriteById('spirit_tool_${e.key}');
      if (old == null) continue;
      await FavoritesService.addFavorite(Favorite(
        id: 'spirit_tool_${e.value}',
        type: old.type,
        title: kSpiritToolInfo[e.value]!.name ?? e.value,
        description: kSpiritToolInfo[e.value]!.subtitle,
        createdAt: old.createdAt,
      ));
      await FavoritesService.deleteFavorite(old.id);
    }
  }

  Future<void> _loadRecentTools() async {
    await RecentToolsService.instance.init();
    await _moveFavorites();
    if (!mounted) return;
    setState(() => _recentToolIds = RecentToolsService.instance.recent);
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final profile = await _storage.loadEnergieProfile();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _isLoading = false;
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Fehler beim Laden des Profils: $e');
      }
      if (!mounted) return;
      setState(() {
        _error = 'Fehler beim Laden: ${wbErrorText(e)}';
        _isLoading = false;
      });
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

  Map<String, dynamic> _tool(String title) =>
      _allTools.firstWhere((t) => t['title'] == title);

  /// Opens the tool [title]; does nothing if there is no such tool.
  void _openTitle(String title) {
    final tool = _allTools.where((t) => t['title'] == title).firstOrNull;
    if (tool != null) _openTool(tool);
  }

  /// One tile per group of related tools.
  late final _tiles = [
    for (final t in _allTools)
      if (spiritToolLeader(t['title'] as String) == t['title']) t,
  ];

  List<Map<String, dynamic>> _toolsIn(String category) {
    switch (category) {
      case 'all':
        return _tiles;
      case 'favorites':
        return _allTools
            .where((tool) => FavoritesService.isFavorite(_toolFavId(tool)))
            .toList();
      case 'recent':
        // Order tools by recency using the stored ID list.
        final byId = {for (final t in _allTools) _toolFavId(t): t};
        return [
          for (final id in _recentToolIds)
            if (byId[id] != null) byId[id]!,
        ];
      default:
        // A tile belongs to the categories of all its tools.
        final leaders = {
          for (final t in _allTools)
            if (t['category'] == category)
              spiritToolLeader(t['title'] as String),
        };
        return _tiles.where((t) => leaders.contains(t['title'])).toList();
    }
  }

  List<Map<String, dynamic>> get _filteredTools => _query.trim().isEmpty
      ? _toolsIn(_selectedCategory)
      : searchSpiritTools(_query).map(_tool).toList();

  int _getCategoryCount(String category) => _toolsIn(category).length;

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
                        ColoredBox(color: wbPageTone(WBWorld.energie)),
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
                              _buildSearchSliver(),
                              if (_query.trim().isEmpty) ...[
                                _buildTodaySliver(),
                                _buildOwnSliver(),
                                _buildCategoryFilterSliver(),
                              ],
                              _buildToolList(),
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
                        '${_tiles.length} Werkzeuge',
                        style: const TextStyle(
                          color: _inkSoft,
                          fontSize: 14,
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
                  fontSize: 14,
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
              style: TextStyle(fontSize: 16, color: _inkSoft),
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
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
          child: Row(
            children: [
              for (final cat in const [
                ['all', 'Alle'],
                ['recent', 'Zuletzt'],
                ['favorites', 'Favoriten'],
                ['numerologie', 'Numerologie'],
                ['astro', 'Astrologie'],
                ['orakel', 'Orakel'],
                ['meditation', 'Meditation'],
                ['heilung', 'Heilung'],
                ['energie', 'Energie'],
                ['rituale', 'Rituale'],
                ['orte', 'Orte und Reisen'],
                ['psyche', 'Psyche'],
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
                  style: const TextStyle(color: _inkSoft, fontSize: 14),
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

  Widget _buildSearchSliver() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: WBMaterialSurface(
          WBMaterial.slateChip,
          child: Material(
            type: MaterialType.transparency,
            child: TextField(
              controller: _searchCtrl,
              onChanged: (q) => setState(() => _query = q),
              textInputAction: TextInputAction.search,
              style: const TextStyle(color: _ink, fontSize: 16),
              decoration: InputDecoration(
                hintText: 'Suche, zum Beispiel Liebe oder Schlaf',
                hintStyle: const TextStyle(color: _inkSoft, fontSize: 16),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                prefixIcon: const Icon(Icons.search, color: _inkSoft),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Suche leeren',
                        icon: const Icon(Icons.close, color: _inkSoft),
                        onPressed: () {
                          _searchCtrl.clear();
                          FocusScope.of(context).unfocus();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Transits take a moment, so they are computed once a day.
  List<PersonalTransit> _transiteHeute(DateTime now) {
    final key = '${now.year}-${now.month}-${now.day}';
    if (_transitTag != key || !identical(_transitProfil, _profile)) {
      _transitTag = key;
      _transitProfil = _profile;
      try {
        _transite = transitsForProfile(_profile, now) ?? const [];
      } catch (e) {
        debugPrint('Spirit-Tag Transit: $e');
        _transite = const [];
      }
    }
    return _transite;
  }

  Widget _buildTodaySliver() {
    const quotes = [
      'Deine Energie zieht an, was du ausstrahlst.',
      'Stille ist die Sprache Gottes, alles andere ist schlechte Übersetzung.',
      'Du bist nicht ein Mensch auf einer spirituellen Reise, sondern ein Geist auf einer menschlichen Erfahrung.',
      'Wahres Erwachen beginnt mit der Stille in dir.',
      'Dein Licht kann die Dunkelheit der Welt erhellen.',
    ];
    final now = widget.jetzt ?? DateTime.now();
    final tag = spiritTag(
      now,
      profile: _profile,
      karte: spiritDayCard(now)?.name,
      lat: _ort?.lat,
      lng: _ort?.lng,
      transite: _transiteHeute(now),
    );
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: WBMaterialSurface(
          WBMaterial.slatePanel,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 14, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: const Text(
                    'Mein Spirit-Tag',
                    style: TextStyle(
                      color: Color(0xFFD9BE8C),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _datumText(now),
                  style: const TextStyle(color: _inkSoft, fontSize: 14),
                ),
                const SizedBox(height: 4),
                for (final z in tag.zeilen)
                  _buildTodayLine(
                      z.emoji, z.label, z.text, () => _openTitle(z.tool),
                      button: z.knopf),
                if (_profile?.forCalculation == null)
                  _buildTodayLine(
                    '🎂',
                    'Dein Geburtsdatum fehlt',
                    'Trag es ein, dann siehst du hier auch deinen Transit, '
                        'den Biorhythmus und die Tageszahl.',
                    () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const ProfileEditorScreen(world: 'energie'),
                        ),
                      );
                      if (mounted) _loadProfile();
                    },
                  ),
                const SizedBox(height: 10),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0x1FBB85FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0x33BB85FF)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Das heißt für dich heute',
                          style: TextStyle(
                            color: Color(0xFFBB85FF),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tag.satz,
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 16,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  quotes[now.day % quotes.length],
                  style: const TextStyle(
                    color: _inkSoft,
                    fontSize: 14,
                    height: 1.45,
                    fontStyle: FontStyle.italic,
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

  static const _wochentage = [
    'Montag',
    'Dienstag',
    'Mittwoch',
    'Donnerstag',
    'Freitag',
    'Samstag',
    'Sonntag',
  ];
  static const _monate = [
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

  static String _datumText(DateTime d) =>
      '${_wochentage[d.weekday - 1]}, ${d.day}. ${_monate[d.month - 1]} ${d.year}';

  Widget _buildOwnSliver() {
    Widget tile(IconData icon, String label, Widget Function() screen) =>
        Expanded(
          child: WBPressable(
            onTap: () async {
              await Navigator.push(
                  context, MaterialPageRoute<void>(builder: (_) => screen()));
              if (mounted) setState(() {});
            },
            child: WBMaterialSurface(
              WBMaterial.slateChip,
              child: SizedBox(
                height: 56,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: _inkSoft, size: 20),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: _ink, fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: Row(
          children: [
            tile(Icons.menu_book_outlined, 'Tagebuch',
                () => const SpiritDiaryScreen()),
            const SizedBox(width: 10),
            tile(Icons.people_outline, 'Meine Menschen',
                () => const SpiritPeopleScreen()),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayLine(
      String emoji, String label, String text, VoidCallback onTap,
      {String? button}) {
    return WBPressable(
      onTap: onTap,
      label: '$label: $text',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            WBEmojiIcon(emoji, size: 30),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(color: _inkSoft, fontSize: 14),
                  ),
                  Text(
                    text,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 16,
                      height: 1.35,
                      shadows: _textShadow,
                    ),
                  ),
                ],
              ),
            ),
            if (button != null)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: WBMaterialSurface(
                  WBMaterial.amethystChip,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Text(
                      button,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              )
            else
              const Icon(Icons.chevron_right, color: _inkSoft, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildToolList() {
    final tools = _filteredTools;
    if (tools.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(32, 40, 32, 0),
          child: Text(
            'Dazu gibt es kein Werkzeug. Versuch ein anderes Wort, zum Beispiel Mond oder Ruhe.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _ink, fontSize: 16, height: 1.45),
          ),
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
      sliver: SliverList.builder(
        itemCount: tools.length,
        itemBuilder: (context, index) => _buildToolRow(tools[index]),
      ),
    );
  }

  Future<void> _openTool(Map<String, dynamic> tool) async {
    FocusScope.of(context).unfocus();
    _recordToolUsage(tool);
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => SpiritToolHost(
          title: tool['title'] as String,
          screenOf: _spiritScreen,
          onOpened: (t) => _recordToolUsage(_tool(t)),
        ),
      ),
    );
    // The card of the day may have been drawn meanwhile.
    if (mounted) setState(() {});
  }

  Widget _buildToolRow(Map<String, dynamic> tool) {
    final title = tool['title'] as String;
    final info = kSpiritToolInfo[title]!;
    final name = info.name ?? title;
    return WBPhotoRow(
      photo: spiritToolPhoto(title) ?? 'assets/images/spirit/header.webp',
      icon: Icons.auto_awesome_rounded,
      label: name,
      sub: info.subtitle,
      onTap: () => _openTool(tool),
      trailing: FavoriteButton(
        itemId: 'spirit_tool_$title',
        itemType: FavoriteType.narrative,
        itemTitle: name,
        itemDescription: info.subtitle,
        size: 20,
        onChanged: (_) {
          if (mounted) setState(() {});
        },
      ),
    );
  }
}
