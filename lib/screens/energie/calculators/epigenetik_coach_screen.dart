// 🧬 EPIGENETIK-COACH
//
// Ersetzt das frühere "DNA-Aktivierung 12-Strang"-Tool (Pseudowissenschaft)
// durch 12 evidenzbasierte Lebensstil-Praktiken, die die Genexpression
// nachweislich modulieren (Studien: PMID 28215555, 25837538, 31002795,
// 29796582 etc.). Jede Praktik ist mit einem Tages-Tracker, Erklärtext
// und Live-Wikipedia-Erweiterung verlinkt.
//
// Wikipedia-API: REST v1 summary (kostenlos, kein Key) via FreeResearchToolsService.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../services/free_research_tools_service.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/restriction_gate.dart';
import 'package:weltenbibliothek/utils/link_helfer.dart';

class EpigenetikCoachScreen extends StatefulWidget {
  const EpigenetikCoachScreen({super.key, this.eingebettet = false});

  /// Shown as a tab of "Fortschritt", without its own bar.
  final bool eingebettet;

  @override
  State<EpigenetikCoachScreen> createState() => _EpigenetikCoachScreenState();
}

class _EpigenetikCoachScreenState extends State<EpigenetikCoachScreen> {
  static const _bg = Color(0xFF070608);
  static const _surface = Color(0xFF100D12);
  static const _accent = Color(0xFF9E38FF);
  static const _accentLight = Color(0xFF4DB6AC);

  // Abgehakte Praktiken je Tag, lokal gespeichert.
  // Index 0 = heute, 1 = gestern, ..., 6 = vor 6 Tagen.
  List<Set<String>> _days = List.generate(7, (_) => <String>{});
  Set<String> get _doneToday => _days[0];
  List<int> get _last7Days => [for (final d in _days) d.length];
  bool _loading = true;

  /// Gewohnheit der Woche (id der Praktik).
  String? _habit;
  static const _habitKey = 'epigenetik_week_habit';

  static const _kvKey = 'epigenetik_done';

  static final List<_Practice> _practices = [
    _Practice(
      id: 'fasting',
      emoji: '⏱️',
      title: 'Intervallfasten 16:8',
      shortDesc: 'Essen in einem Zeitfenster von 8 Stunden.',
      evidence:
          'In Versuchen fördert Fasten das Aufräumen in den Zellen (Madeo 2019). Wie stark das beim Menschen wirkt, ist noch offen. Nicht in der Schwangerschaft und nicht bei Essstörungen.',
      target: '16h Fasten / 8h Essen',
      wikiQuery: 'Intermittierendes_Fasten',
    ),
    _Practice(
      id: 'cold',
      emoji: '🥶',
      title: 'Kälte',
      shortDesc: 'Kurz kalt duschen.',
      evidence:
          'Kälte regt das braune Fettgewebe an (van Marken Lichtenbelt 2009) und macht wach. Mit Herzproblemen vorher den Arzt fragen.',
      target: '2-3 Min < 15°C',
      wikiQuery: 'Winterbaden',
    ),
    _Practice(
      id: 'sauna',
      emoji: '🔥',
      title: 'Sauna / Hitze',
      shortDesc: 'Regelmäßig schwitzen.',
      evidence:
          'In einer finnischen Langzeitstudie lebten Menschen, die oft in die Sauna gingen, länger (Laukkanen 2015). Das zeigt einen Zusammenhang, keinen Beweis.',
      target: '15-20 Min ≥ 80°C',
      wikiQuery: 'Sauna',
    ),
    _Practice(
      id: 'hiit',
      emoji: '🏃',
      title: 'Kurzes, kräftiges Training',
      shortDesc: 'Kurz und kräftig bewegen.',
      evidence:
          'Kurze, harte Einheiten regen die Kraftwerke der Muskelzellen an (Little 2011). Langsam steigern.',
      target: '4×4 Min',
      wikiQuery: 'Hochintensives_Intervalltraining',
    ),
    _Practice(
      id: 'strength',
      emoji: '🏋️',
      title: 'Krafttraining',
      shortDesc: 'Muskeln regelmäßig fordern.',
      evidence:
          'Wer sich ein Leben lang viel bewegt, hat im Muskel andere Genmarkierungen als Untrainierte (Sailani 2019). Krafttraining erhält Muskeln und Knochen.',
      target: '3-4× pro Woche',
      wikiQuery: 'Krafttraining',
    ),
    _Practice(
      id: 'sleep',
      emoji: '😴',
      title: 'Tiefschlaf 7-9h',
      shortDesc: 'Genug und regelmäßig schlafen.',
      evidence:
          'Eine Woche zu wenig Schlaf veränderte in einer Studie die Aktivität von über 700 Genen (Möller-Levet 2013).',
      target: '7-9h, 22-06 Uhr',
      wikiQuery: 'Schlaf',
    ),
    _Practice(
      id: 'meditation',
      emoji: '🧘',
      title: 'Meditation',
      shortDesc: 'Jeden Tag kurz still werden.',
      evidence:
          'Kleine Studien fanden nach Achtsamkeitstraining eine geringere Aktivität von Entzündungsgenen (Creswell 2012, Black 2013).',
      target: '15-30 Min täglich',
      wikiQuery: 'Achtsamkeit_(Geistesgegenwart)',
    ),
    _Practice(
      id: 'polyphenols',
      emoji: '🫐',
      title: 'Bunte Pflanzenkost',
      shortDesc: 'Beeren, Grüntee und Olivenöl.',
      evidence:
          'Pflanzenstoffe aus Grüntee und Beeren beeinflussen im Labor Schalter an den Genen (Fang 2003). Beim Menschen ist die Wirkung noch nicht gesichert.',
      target: 'Beeren, Grüntee, Olivenöl, Kakao',
      wikiQuery: 'Polyphenole',
    ),
    _Practice(
      id: 'omega3',
      emoji: '🐟',
      title: 'Omega-3 (EPA/DHA)',
      shortDesc: 'Fisch, Leinöl oder Algenöl.',
      evidence:
          'Menschen mit viel Omega-3 im Blut haben an einigen Genen andere Markierungen (Aslibekyan 2014).',
      target: '2-3× Fisch/Woche oder 1g EPA/DHA',
      wikiQuery: 'Omega-3-Fettsäuren',
    ),
    _Practice(
      id: 'sun',
      emoji: '☀️',
      title: 'Sonnenlicht 20 Min',
      shortDesc: 'Morgens ans Tageslicht.',
      evidence:
          'Vitamin D wirkt auf viele Gene. Licht am Morgen stellt die innere Uhr. Sonnenbrand vermeiden.',
      target: '15-30 Min direktes Sonnenlicht',
      wikiQuery: 'Vitamin_D',
    ),
    _Practice(
      id: 'social',
      emoji: '🤝',
      title: 'Soziale Verbundenheit',
      shortDesc: 'Zeit mit Menschen, die dir guttun.',
      evidence:
          'Bei einsamen Menschen sind Entzündungsgene aktiver (Cole 2013).',
      target: 'Tägliches tiefes Gespräch',
      wikiQuery: 'Soziale_Unterstützung',
    ),
    _Practice(
      id: 'breath',
      emoji: '🌬️',
      title: 'Atemarbeit',
      shortDesc: 'Langsam und ruhig atmen.',
      evidence:
          'Langsames Atmen beruhigt Herzschlag und Nerven. Ob es auch Gene verändert, ist noch offen.',
      target: '5-10 Min: 4 ein, 4 halten, 4 aus, 4 halten',
      wikiQuery: 'Pranayama',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  static String _dayKey(int daysAgo) {
    final now = DateTime.now();
    final d = DateTime(now.year, now.month, now.day - daysAgo);
    return '${_kvKey}_${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _days = [
      for (var i = 0; i < 7; i++)
        {...prefs.getStringList(_dayKey(i)) ?? const <String>[]},
    ];
    final habit = prefs.getString(_habitKey);
    if (_practices.any((p) => p.id == habit)) _habit = habit;
    if (mounted) setState(() => _loading = false);
  }

  // Aufeinanderfolgende Tage mit mindestens einer Praktik. Heute zählt erst,
  // wenn etwas abgehakt ist.
  int get _streakDays => _last7Days
      .skip(_doneToday.isEmpty ? 1 : 0)
      .takeWhile((n) => n > 0)
      .length;

  Future<void> _toggle(String id, [int daysAgo = 0]) async {
    final day = _days[daysAgo];
    setState(() => day.contains(id) ? day.remove(id) : day.add(id));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_dayKey(daysAgo), day.toList());
  }

  Future<void> _chooseHabit(String? id) async {
    if (id == null) return;
    setState(() => _habit = id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_habitKey, id);
  }

  void _openDetails(_Practice p) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _surface,
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _PracticeDetailSheet(practice: p, accent: _accent),
    );
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: !widget.eingebettet,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final progress =
        _practices.isEmpty ? 0.0 : _doneToday.length / _practices.length;
    final body = _loading
          ? const WBLoading(world: WBWorld.energie)
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              children: [
                _buildHabit(),
                const SizedBox(height: 14),
                _buildForYou(),
                const SizedBox(height: 14),
                _buildHeader(progress),
                const SizedBox(height: 20),
                for (final p in _practices) _buildPracticeCard(p),
              ],
            );
    if (widget.eingebettet) return body;
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: _accent,
        title: const Text('Epigenetik-Coach',
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: body,
    );
  }

  Widget _buildHabit() {
    final count = _days.where((d) => d.contains(_habit)).length;
    final now = DateTime.now();
    return WBPanel(
      world: WBWorld.energie,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Deine Gewohnheit der Woche',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
          DropdownButton<String>(
            value: _habit,
            isExpanded: true,
            dropdownColor: _surface,
            hint: const Text('Eine aussuchen',
                style: TextStyle(color: Colors.white70, fontSize: 16)),
            style: const TextStyle(color: Colors.white, fontSize: 16),
            items: [
              for (final p in _practices)
                DropdownMenuItem(
                  value: p.id,
                  child: Text(p.title, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: _chooseHabit,
          ),
          if (_habit != null) ...[
            const SizedBox(height: 8),
            Text('$count von 7 Tagen',
                style: const TextStyle(
                    color: _accentLight,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Row(
              children: [
                for (var i = 6; i >= 0; i--)
                  Expanded(
                    child: _dayTick(
                        i, DateTime(now.year, now.month, now.day - i).weekday),
                  ),
              ],
            ),
            const Text('Tippe auf einen Tag, um ihn abzuhaken.',
                style: TextStyle(color: Colors.white70, fontSize: 14)),
          ],
        ],
      ),
    );
  }

  Widget _dayTick(int daysAgo, int weekday) {
    final done = _days[daysAgo].contains(_habit);
    const names = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
    return Semantics(
      button: true,
      checked: done,
      child: InkWell(
        onTap: () => _toggle(_habit!, daysAgo),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(children: [
            Icon(done ? Icons.check_circle : Icons.radio_button_off,
                color: done ? _accentLight : Colors.white38, size: 26),
            const SizedBox(height: 4),
            Text(names[weekday - 1],
                style: TextStyle(
                    color: daysAgo == 0 ? Colors.white : Colors.white70,
                    fontWeight:
                        daysAgo == 0 ? FontWeight.bold : FontWeight.normal,
                    fontSize: 14)),
          ]),
        ),
      ),
    );
  }

  Widget _buildForYou() {
    if (_habit == null) {
      return const SpiritForYou(
        meaning: 'Eine einzige neue Gewohnheit bringt mehr als zwölf auf '
            'einmal. Deshalb nimmst du dir hier für eine Woche nur eine vor.',
        today: 'Such dir oben die Gewohnheit aus, die dir am leichtesten '
            'fällt.',
      );
    }
    final p = _practices.firstWhere((p) => p.id == _habit);
    final count = _days.where((d) => d.contains(_habit)).length;
    const careful = ['fasting', 'cold', 'sauna', 'hiit', 'strength'];
    return SpiritForYou(
      meaning: count == 0
          ? 'Du hast dir „${p.title}“ ausgesucht. Jetzt zählt nur der erste Tag.'
          : count < 5
              ? '„${p.title}“ hat an $count von 7 Tagen geklappt. Jeder Tag '
                  'zählt, auch nach einer Lücke.'
              : '„${p.title}“ hat an $count von 7 Tagen geklappt. Das wird '
                  'gerade zur Gewohnheit.',
      today: _doneToday.contains(_habit)
          ? 'Für heute ist es geschafft. Leg schon bereit, was du morgen dafür '
              'brauchst.'
          : 'Mach es heute einmal: ${p.shortDesc}'
              '${careful.contains(p.id) ? ' Fang klein an. Wenn du krank oder schwanger bist, frag vorher deine Ärztin oder deinen Arzt.' : ''}',
      question: 'Wann am Tag passt das am besten in dein Leben?',
      source: 'Epigenetik',
      tool: p.id == 'meditation' ? 'Meditation' : null,
    );
  }

  Widget _buildHeader(double progress) {
    final streak = _streakDays;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(
          colors: [_accent.withValues(alpha: 0.4), _surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _accent.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('12 evidenzbasierte Praktiken',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text(
            'Lebensstil-Faktoren, die Genexpression modulieren. Tippe auf eine Karte '
            'für die Studienlage.',
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 14),
          // Heute-Progress
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              valueColor: const AlwaysStoppedAnimation(_accentLight),
            ),
          ),
          const SizedBox(height: 6),
          Text('${_doneToday.length} / ${_practices.length} heute',
              style: const TextStyle(
                  color: _accentLight,
                  fontSize: 14,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          _statBox(
            '🔥',
            '$streak',
            streak == 1 ? 'Tag in Folge' : 'Tage in Folge',
            const Color(0xFFFF6F00),
          ),
          const SizedBox(height: 12),
          // 7-Tage-Mini-Chart
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 6; i >= 0; i--) _miniBar(_last7Days[i], i == 0),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('vor 6T',
                  style: TextStyle(color: Colors.white60, fontSize: 12)),
              Text('5', style: TextStyle(color: Colors.white60, fontSize: 12)),
              Text('4', style: TextStyle(color: Colors.white60, fontSize: 12)),
              Text('3', style: TextStyle(color: Colors.white60, fontSize: 12)),
              Text('2', style: TextStyle(color: Colors.white60, fontSize: 12)),
              Text('gestern',
                  style: TextStyle(color: Colors.white60, fontSize: 12)),
              Text('heute',
                  style: TextStyle(
                      color: _accentLight,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statBox(String emoji, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          WBEmojiIcon(emoji, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: TextStyle(
                        color: color,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                Text(label,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 14, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniBar(int count, bool isToday) {
    final fullness = (count / _practices.length).clamp(0.0, 1.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22,
          height: 32,
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.black.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: fullness > 0 ? fullness : 0.05,
            child: Container(
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: fullness > 0
                    ? (isToday ? _accentLight : _accent)
                    : Colors.white12,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPracticeCard(_Practice p) {
    final done = _doneToday.contains(p.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: done ? _accent.withValues(alpha: 0.2) : _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: done ? _accentLight : Colors.white.withValues(alpha: 0.1),
          width: done ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openDetails(p),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                WBEmojiIcon(p.emoji, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          )),
                      const SizedBox(height: 2),
                      Text(p.shortDesc,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 14,
                          )),
                      const SizedBox(height: 4),
                      Text(p.target,
                          style: const TextStyle(
                            color: _accentLight,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          )),
                    ],
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _toggle(p.id),
                  child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: done ? _accentLight : Colors.transparent,
                          border: Border.all(color: _accentLight, width: 2),
                        ),
                        child: done
                            ? const Icon(Icons.check,
                                color: Colors.white, size: 20)
                            : null,
                      )),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Practice {
  final String id;
  final String emoji;
  final String title;
  final String shortDesc;
  final String evidence;
  final String target;
  final String wikiQuery;
  const _Practice({
    required this.id,
    required this.emoji,
    required this.title,
    required this.shortDesc,
    required this.evidence,
    required this.target,
    required this.wikiQuery,
  });
}

class _PracticeDetailSheet extends StatefulWidget {
  final _Practice practice;
  final Color accent;
  const _PracticeDetailSheet({required this.practice, required this.accent});

  @override
  State<_PracticeDetailSheet> createState() => _PracticeDetailSheetState();
}

class _PracticeDetailSheetState extends State<_PracticeDetailSheet> {
  WikipediaSummary? _wiki;
  bool _wikiLoading = true;
  String? _wikiError;

  @override
  void initState() {
    super.initState();
    _loadWiki();
  }

  Future<void> _loadWiki() async {
    try {
      final w = await FreeResearchToolsService()
          .getWikipediaSummary(widget.practice.wikiQuery);
      if (!mounted) return;
      setState(() {
        _wiki = w;
        _wikiLoading = false;
        if (w == null) _wikiError = 'Kein Wikipedia-Artikel gefunden.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _wikiLoading = false;
        _wikiError = 'Wikipedia nicht erreichbar.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.practice;
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollCtrl) => SingleChildScrollView(
        controller: scrollCtrl,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                WBEmojiIcon(p.emoji, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(p.title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _sectionTitle('Tagesziel'),
            const SizedBox(height: 4),
            Text(p.target,
                style: TextStyle(
                    color: widget.accent.withValues(alpha: 0.95),
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            _sectionTitle('Evidenz'),
            const SizedBox(height: 6),
            Text(p.evidence,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.55,
                )),
            const SizedBox(height: 24),
            _sectionTitle('Wikipedia'),
            const SizedBox(height: 8),
            if (_wikiLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: WBLoading(world: WBWorld.energie),
              )
            else if (_wikiError != null)
              Text(_wikiError!, style: const TextStyle(color: Colors.white60))
            else if (_wiki != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Text(
                  _wiki!.extract,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () async {
                    final uri = Uri.parse(
                      'https://de.wikipedia.org/wiki/${Uri.encodeComponent(p.wikiQuery)}',
                    );
                    if (await kannOeffnen(uri)) {
                      await launchUrl(uri,
                          mode: LaunchMode.externalApplication);
                    }
                  },
                  icon: Icon(Icons.open_in_new, color: widget.accent),
                  label: Text('Vollständiger Artikel',
                      style: TextStyle(color: widget.accent)),
                ),
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String t) => Text(t,
      style: const TextStyle(
          color: Colors.white70,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 0));
}
