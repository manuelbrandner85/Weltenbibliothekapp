// 🌟 SPIRIT-PROFIL — Konsolidierter Bericht aus 10 Analysen
//
// Ersetzt die früheren 10 separaten "Universal-Tool"-Karten (Energiefeld,
// Polaritäten, Transformation, Unterbewusstsein, Innere Karten, Zyklen,
// Orientierung, Meta-Spiegel, Wahrnehmung, Selbstbeobachtung). Alle nutzen
// die gleichen Profil-Inputs und produzieren austauschbare Numerologie-
// Prosa — daher ergibt EIN zusammengefasster Bericht mehr Sinn als 10
// Einzel-Klicks.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../widgets/chat/chat_markdown_text.dart';
import '../../../models/energie_profile.dart';
import '../../../services/mentor_service.dart';
import '../../../services/spirit_calculations/all_spirit_tools_engine.dart';
import 'journal_dates.dart';
import '../../../services/storage_service.dart';
import '../../../widgets/profile_required_widget.dart';
import '../../ursprung/mentor_session_screen.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';

class SpiritProfileScreen extends StatefulWidget {
  const SpiritProfileScreen({super.key});

  @override
  State<SpiritProfileScreen> createState() => _SpiritProfileScreenState();
}

class _SpiritProfileScreenState extends State<SpiritProfileScreen> {
  static const _bg = Color(0xFF070608);
  static const _purple = Color(0xFFA855F7);

  final _storage = StorageService();
  EnergieProfile? _profile;
  List<DateTime> _journalDates = const [];
  bool _loading = true;

  // Tab-Definitionen mit Engine-Call.
  static final List<_TabDef> _tabs = [
    _TabDef('Energiefeld', '⚡', const Color(0xFF00BCD4),
        (p, _) => AllSpiritToolsEngine.calculateEnergyField(p).interpretation),
    _TabDef('Polaritäten', '☯️', const Color(0xFFE91E63),
        (p, _) => AllSpiritToolsEngine.calculatePolarity(p).interpretation),
    _TabDef(
        'Transformation',
        '🦋',
        const Color(0xFFA855F7),
        (p, _) =>
            AllSpiritToolsEngine.calculateTransformation(p).interpretation),
    _TabDef('Schatten', '🌑', const Color(0xFF4CAF50),
        (p, _) => AllSpiritToolsEngine.calculateUnconscious(p).interpretation),
    _TabDef('Innere Karten', '🧭', const Color(0xFFFF9800),
        (p, _) => AllSpiritToolsEngine.calculateInnerMaps(p).interpretation),
    _TabDef('Zyklen', '🔄', const Color(0xFF673AB7),
        (p, _) => AllSpiritToolsEngine.calculateCycles(p).interpretation),
    _TabDef('Orientierung', '🌀', const Color(0xFF2196F3),
        (p, _) => AllSpiritToolsEngine.calculateOrientation(p).interpretation),
    _TabDef('Meta-Spiegel', '🔗', const Color(0xFFFFD700),
        (p, _) => AllSpiritToolsEngine.calculateMetaMirror(p).interpretation),
    _TabDef('Wahrnehmung', '👁️', const Color(0xFF00BCD4),
        (p, _) => AllSpiritToolsEngine.calculatePerception(p).interpretation),
    _TabDef(
        'Selbstbeobachtung',
        '🪞',
        const Color(0xFFA855F7),
        (p, dates) => AllSpiritToolsEngine.calculateSelfObservation(p,
                journalDates: dates)
            .interpretation),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = (await _storage.loadEnergieProfile())?.forCalculation;
    final dates = await loadJournalDates();
    if (!mounted) return;
    setState(() {
      _profile = p;
      _journalDates = dates;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: WBScaffold(
        world: WBWorld.energie,
        backgroundColor: _bg,
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: _purple,
          foregroundColor: Colors.white,
          icon: const Text('🧙', style: TextStyle(fontSize: 20)),
          label: const Text('Mit Mentor sprechen',
              style: TextStyle(fontWeight: FontWeight.bold)),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const MentorSessionScreen(
                personality: MentorPersonality.alchemist,
                world: 'energie',
              ),
            ),
          ),
        ),
        appBar: AppBar(
          flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
          backgroundColor: const Color(0xFF0F0D11),
          elevation: 0,
          leading: IconButton(
            tooltip: 'Zurück',
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Row(
            children: [
              Text('🌟', style: TextStyle(fontSize: 20)),
              SizedBox(width: 10),
              Text('Spirit-Profil',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: _purple,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            tabs: [
              for (final t in _tabs)
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      WBEmojiIcon(t.emoji, size: 16),
                      const SizedBox(width: 6),
                      Text(t.title,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        body: _loading
            ? const WBLoading(world: WBWorld.energie)
            : _profile == null
                ? ProfileRequiredWidget(
                    worldType: 'energie',
                    message: 'Energie-Profil erforderlich',
                    onProfileCreated: _load,
                  )
                : TabBarView(
                    children: [
                      for (final t in _tabs)
                        _InterpretationView(
                          accent: t.color,
                          interpretation: t.interpret(_profile!, _journalDates),
                        ),
                    ],
                  ),
      ),
    );
  }
}

class _TabDef {
  final String title;
  final String emoji;
  final Color color;
  final String Function(EnergieProfile, List<DateTime>) interpret;
  const _TabDef(this.title, this.emoji, this.color, this.interpret);
}

class _InterpretationView extends StatelessWidget {
  final Color accent;
  final String interpretation;
  const _InterpretationView({
    required this.accent,
    required this.interpretation,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              accent.withValues(alpha: 0.18),
              const Color(0xFF100D12),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accent.withValues(alpha: 0.35)),
        ),
        child: ChatMarkdownText(
          interpretation,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            height: 1.55,
            letterSpacing: 0.1,
          ),
        ),
      ),
    );
  }
}
