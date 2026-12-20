// "Dein Überblick": what the user really knows about himself, on one page.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../widgets/soul_reading_card.dart';
import '../../../models/energie_profile.dart';
import '../../../services/meditation_stats.dart';
import '../../../services/mentor_service.dart';
import '../../../services/spirit_calculations/gematria_meaning.dart';
import '../../../services/spirit_calculations/numerology_engine.dart';
import '../../../services/selbst_ergebnisse.dart';
import '../../../services/spirit_self.dart';
import '../../../services/storage_service.dart';
import '../../../widgets/profile_required_widget.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_kit.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../ursprung/mentor_session_screen.dart';
import '../../../widgets/restriction_gate.dart';

class SpiritProfileScreen extends StatefulWidget {
  const SpiritProfileScreen({super.key});

  @override
  State<SpiritProfileScreen> createState() => _SpiritProfileScreenState();
}

class _SpiritProfileScreenState extends State<SpiritProfileScreen> {
  static const _accent = Color(0xFFBB85FF);

  EnergieProfile? _profile;
  ChakraScan? _scan;
  ArchetypeResult? _archetype;
  MeditationStats? _meditation;
  EnneagrammErgebnis? _enneagramm;
  SelbstNotiz? _ikigai;
  SelbstNotiz? _hand;
  bool _loading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Also runs when the user comes back from a tool.
    if (ModalRoute.of(context)?.isCurrent ?? true) _load();
  }

  Future<T?> _try<T>(Future<T?> source) async {
    try {
      return await source;
    } catch (_) {
      return null;
    }
  }

  Future<void> _load() async {
    final profile = await _try(StorageService().loadEnergieProfile());
    final scan = await _try(loadLatestChakraScan());
    final archetype = await _try(loadArchetypeResult());
    final meditation = await _try(loadMeditationStats());
    final enneagramm = await _try(ladeEnneagramm());
    final ikigai = await _try(ladeSelbst(ikigaiSchluessel));
    final hand = await _try(ladeSelbst(handlinienSchluessel));
    if (!mounted) return;
    setState(() {
      _enneagramm = enneagramm;
      _ikigai = ikigai;
      _hand = hand;
      _profile = profile?.forCalculation;
      _scan = scan;
      _archetype = archetype;
      _meditation = meditation;
      _loading = false;
    });
  }

  Widget _row(IconData icon, String label, String sub, String tool) =>
      WBLinkRow(
        accent: _accent,
        link: WBTodayLink(
          icon: icon,
          label: label,
          sub: sub,
          onTap: () => openSpiritTool?.call(context, tool),
        ),
      );

  List<Widget> _birthRows(EnergieProfile p, int year) {
    final life = NumerologyEngine.calculateLifePath(p.birthDate);
    final sun = birthSigns(p, 'sun');
    final moon = birthSigns(p, 'moon');
    return [
      _row(Icons.tag, 'Lebenszahl $life', numberMeaning(life).theme,
          'Numerologie'),
      _row(Icons.calendar_today, 'Persönliches Jahr $year',
          'Für dich ${personalYearText(year)}', 'Numerologie'),
      _row(
        Icons.wb_sunny,
        'Sonne in ${sun.join(' oder ')}',
        sun.length == 1
            ? 'Dein Sternzeichen'
            : 'Wechsel am Geburtstag. Trag deine genaue Uhrzeit ein.',
        'Geburtshoroskop 360°',
      ),
      _row(
        Icons.nightlight_round,
        'Mond in ${moon.join(' oder ')}',
        moon.length == 1
            ? 'So fühlst du in der Tradition der Astrologie'
            : 'Nicht sicher. Dafür braucht es deine genaue Geburtszeit.',
        'Geburtshoroskop 360°',
      ),
    ];
  }

  String _ago(DateTime? at) {
    if (at == null) return '';
    final days = DateTime.now().difference(at).inDays;
    return switch (days) {
      <= 0 => ' · heute',
      1 => ' · gestern',
      _ => ' · vor $days Tagen',
    };
  }

  Widget _forYou(int? year) {
    final scan = _scan;
    final at = scan?.at;
    final recent = at != null && DateTime.now().difference(at).inDays <= 30;
    if (scan != null && (recent || year == null)) {
      return SpiritForYou(
        meaning: scan.meaning,
        today: 'Dein Schritt für diese Woche, fang heute an: '
            '${scan.help.today}',
        question: scan.help.question,
        source: 'Dein Überblick',
        tool: scan.help.tool,
      );
    }
    if (year != null) {
      return SpiritForYou(
        meaning: 'Du bist im persönlichen Jahr $year. In der Numerologie ist '
            'das ${personalYearText(year)}.',
        today: personalYearStep(year),
        question: 'Was soll am Ende dieser Woche anders sein?',
        source: 'Dein Überblick',
        tool: 'Chakren',
        toolLabel: 'Chakra-Scan machen',
      );
    }
    return const SpiritForYou(
      meaning: 'Dein Überblick ist noch leer. Er füllt sich mit dem, was du '
          'hier selbst herausfindest.',
      today: 'Mach den Chakra-Scan. Er dauert nur ein paar Minuten.',
      tool: 'Chakren',
      toolLabel: 'Chakra-Scan machen',
    );
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final p = _profile;
    final year = p == null
        ? null
        : NumerologyEngine.calculatePersonalYear(p.birthDate, DateTime.now());
    final scan = _scan;
    final archetype = _archetype;
    final meditation = _meditation;
    final rows = [
      if (p != null) ..._birthRows(p, year!),
      _row(
        Icons.spa,
        'Letzter Chakra-Scan',
        scan == null
            ? 'Noch kein Scan. Tippe hier und mach deinen ersten.'
            : 'Braucht Pflege: ${scan.help.name}${_ago(scan.at)}',
        'Chakren',
      ),
      archetype == null
          ? _row(Icons.psychology, 'Dein Archetyp',
              'Noch offen. Tippe hier und mach das Quiz.', 'Archetypen-Quiz')
          : _row(Icons.psychology, 'Archetyp: ${archetype.name}',
              'Aus deinem Quiz${_ago(archetype.at)}', 'Archetypen'),
      if (_enneagramm case final e?)
        _row(Icons.hub, 'Enneagramm: ${e.name}',
            'Aus deinen Antworten${_ago(e.at)}', 'Enneagramm')
      else
        _row(Icons.hub, 'Dein Enneagramm-Typ',
            'Noch offen. Tippe hier und beantworte die Fragen.', 'Enneagramm'),
      _row(
        Icons.favorite_border,
        'Dein Ikigai',
        _ikigai == null
            ? 'Noch offen. Vier Fragen warten auf dich.'
            : 'Deine Antworten${_ago(_ikigai!.at)}',
        'Ikigai',
      ),
      _row(
        Icons.back_hand,
        'Deine Handlinien',
        _hand == null
            ? 'Noch offen. Schau dir deine Hand an.'
            : 'Angesehen${_ago(_hand!.at)}',
        'Handlinien',
      ),
      _row(
        Icons.self_improvement,
        'Meditation',
        meditation == null
            ? 'Noch keine Sitzung. Tippe hier und fang mit fünf Minuten an.'
            : '${meditation.minutes} Minuten insgesamt · '
                '${meditation.daysInARow} '
                '${meditation.daysInARow == 1 ? 'Tag' : 'Tage'} in Folge',
        'Meditation',
      ),
    ];
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Dein Überblick',
      onRefresh: _load,
      children: _loading
          ? const [
              SizedBox(height: 240, child: WBLoading(world: WBWorld.energie)),
            ]
          : [
              WBPanel(
                world: WBWorld.energie,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                child: Column(
                  children: [
                    for (final (i, row) in rows.indexed) ...[
                      if (i > 0)
                        const Divider(height: 1, color: Color(0x14FFFFFF)),
                      row,
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const SoulReadingCard(),
              _forYou(year),
              if (p == null)
                ProfileRequiredWidget(
                  message: 'Für Lebenszahl und Sternzeichen fehlt dein '
                      'Geburtsdatum',
                  onProfileCreated: _load,
                ),
              const SizedBox(height: 14),
              WBPanel(
                world: WBWorld.energie,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                child: WBLinkRow(
                  accent: _accent,
                  link: WBTodayLink(
                    icon: Icons.forum,
                    label: 'Mit dem Mentor sprechen',
                    sub: 'Frag nach, was dich an deinem Überblick beschäftigt',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const MentorSessionScreen(
                          personality: MentorPersonality.alchemist,
                          world: 'energie',
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
    );
  }
}
