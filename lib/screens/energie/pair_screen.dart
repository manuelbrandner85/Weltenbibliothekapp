// "Ihr zwei": the user and one person from "Meine Menschen" on one page.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/spirit_calculations/numerology_engine.dart';
import '../../services/spirit_pair.dart';
import '../../services/spirit_people.dart';
import '../../services/storage_service.dart';
import '../../widgets/energie/rechenweg_box.dart';
import '../../widgets/profile_required_widget.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_kit.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import 'calculators/biorhythm_compatibility_screen.dart';
import 'calculators/relationship_numerology_screen.dart';
import 'calculators/synastry_chart_screen.dart';
import 'spirit_people_screen.dart';
import '../../widgets/restriction_gate.dart';

const _ink = Color(0xFFF3ECE0);
const _inkSoft = Color(0xFFC9BFB0);
const _violet = Color(0xFFBB85FF);
const _body = TextStyle(color: _ink, fontSize: 16, height: 1.45);
const _small = TextStyle(color: _inkSoft, fontSize: 14, height: 1.4);

class SpiritPairScreen extends StatefulWidget {
  const SpiritPairScreen({super.key, this.person});

  /// Null: choose someone first.
  final SpiritPerson? person;

  @override
  State<SpiritPairScreen> createState() => _SpiritPairScreenState();
}

class _SpiritPairScreenState extends State<SpiritPairScreen> {
  late SpiritPerson? _other = widget.person;
  SpiritPerson? _me;
  double? _offset;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await StorageService().loadEnergieProfile();
      if (!mounted) return;
      setState(() {
        _me = spiritMe(p);
        _offset = p?.timezoneOffsetHours;
        _failed = false;
        _loading = false;
      });
      final added = await SpiritPeople.uebernehmen(_me);
      // The list below reads the store again.
      if (mounted && added > 0) setState(() {});
    } catch (e) {
      debugPrint('Ihr zwei: $e');
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  Future<void> _pick() async {
    final p = await Navigator.push<SpiritPerson>(
      context,
      MaterialPageRoute(
        builder: (_) => const SpiritPeopleScreen(pick: true, mitMir: false),
      ),
    );
    if (!mounted) return;
    setState(() {
      // Someone may have been changed or deleted on that page.
      final id = _other?.id;
      _other = p ?? SpiritPeople.all().where((x) => x.id == id).firstOrNull;
    });
  }

  void _open(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final me = _me;
    final other = _other;
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Ihr zwei',
      children: [
        if (_loading)
          const WBLoading(world: WBWorld.energie)
        else if (_failed) ...[
          const Text('Dein Profil ließ sich gerade nicht laden.', style: _body),
          _button(Icons.refresh, 'Noch einmal versuchen', _load),
        ] else if (me == null)
          ProfileRequiredWidget(
            message: 'Dein Geburtsdatum fehlt noch',
            onProfileCreated: _load,
          )
        else if (other == null)
          ..._choose()
        else
          ..._result(me, other),
      ],
    );
  }

  List<Widget> _choose() => [
        const Text(
          'Wähle einen Menschen. Du siehst, was zwischen euch leicht läuft, '
          'worüber ihr reden solltet und was diese Woche passt.',
          style: _body,
        ),
        const SizedBox(height: 16),
        for (final p in SpiritPeople.all())
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: WBPanel(
              world: WBWorld.energie,
              onTap: () => setState(() => _other = p),
              child: Row(
                children: [
                  Expanded(child: PlainText(p.fullName, style: _body)),
                  const Icon(Icons.chevron_right_rounded, color: _inkSoft),
                ],
              ),
            ),
          ),
        _button(Icons.person_add_outlined, 'Menschen eintragen', _pick),
      ];

  /// A wave in words, as in the biorhythm.
  static String _welle(DateTime birth, int period, DateTime day) =>
      biorhythmWord(biorhythmWave(birth, period, day));

  List<Widget> _result(SpiritPerson me, SpiritPerson other) {
    final a = NumerologyEngine.calculateLifePath(me.birthDate);
    final b = NumerologyEngine.calculateLifePath(other.birthDate);
    final numbers = pairNumberTexts(a, b);
    final numberSource = 'Lebenszahl $a bei dir, $b bei ${other.firstName}';
    final aspects = closestPairAspects(
      pairChart(me, storedOffsetHours: _offset),
      pairChart(other),
    );
    String source(PairAspect x) =>
        '${pairPlanetNames[x.planetA]} bei dir, ${pairPlanetNames[x.planetB]} '
        'bei ${other.firstName} (${x.aspect})';
    final now = DateTime.now();
    final week = [
      for (var i = 0; i < 7; i++) DateTime(now.year, now.month, now.day + i),
    ];
    final today = pairDayTexts[pairDay(me.birthDate, other.birthDate, now)]!;
    const weekdays = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

    return [
      PlainText(
        'Du und ${other.firstName}',
        style: const TextStyle(
          color: _ink,
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),
      ),
      _button(Icons.people_outline, 'Anderen Menschen wählen', _pick),
      if (numbers != null || aspects.any((x) => x.easy))
        _section('Das läuft leicht', [
          if (numbers != null) _line(numbers.$1, numberSource),
          for (final x in aspects)
            if (x.easy) _line(x.text, source(x)),
        ]),
      if (numbers != null || aspects.any((x) => !x.easy))
        _section('Darüber solltet ihr reden', [
          if (numbers != null) _line(numbers.$2, numberSource),
          for (final x in aspects)
            if (!x.easy) _line(x.text, source(x)),
        ]),
      _section('Das passt diese Woche', [
        for (final d in week)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    d == week.first
                        ? 'Heute'
                        : '${weekdays[d.weekday - 1]}, ${d.day}.${d.month}.',
                    style: _body.copyWith(color: _inkSoft),
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Text(
                    pairDayTexts[pairDay(me.birthDate, other.birthDate, d)]!.$1,
                    style: _body,
                  ),
                ),
              ],
            ),
          ),
        const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Text(
            'Aus dem Biorhythmus von euch beiden. Das ist eine Überlieferung '
            'und keine Messung.',
            style: _small,
          ),
        ),
      ]),
      SpiritForYou(
        meaning: today.$2,
        today: today.$3,
        question: today.$4,
        source: 'Ihr zwei',
      ),
      const SizedBox(height: 8),
      RechenwegBox(
        tool: 'Ihr zwei',
        ueberlieferung: 'ihr_zwei',
        accent: _violet,
        // About two people: nothing goes into "Deine Muster".
        merken: false,
        schritte: [
          RechenSchritt('Deine Lebenszahl', '$a',
              merken: false, rechnung: lebenszahlWeg(me.birthDate)),
          RechenSchritt('Lebenszahl von ${other.firstName}', '$b',
              merken: false, rechnung: lebenszahlWeg(other.birthDate)),
          if (aspects.isNotEmpty)
            RechenSchritt('Eure engsten Verbindungen', '${aspects.length}',
                merken: false,
                rechnung: 'Aus beiden Geburtshoroskopen nehmen wir Sonne, '
                    'Mond, Venus und Mars und messen die Winkel zwischen '
                    'ihnen. Am engsten sind: ${[
                      for (final x in aspects)
                        '${source(x)}, ${x.orb.toStringAsFixed(1).replaceAll('.', ',')} Grad daneben',
                    ].join('; ')}.'),
          RechenSchritt('Heute', today.$1,
              merken: false,
              rechnung: 'Jeder von euch hat drei Wellen: Körper 23 Tage, '
                  'Gefühl 28 Tage, Geist 33 Tage, gezählt ab der Geburt. '
                  'Heute: Körper ${_welle(me.birthDate, 23, now)} bei dir und '
                  '${_welle(other.birthDate, 23, now)} bei ${other.firstName}, '
                  'Gefühl ${_welle(me.birthDate, 28, now)} und '
                  '${_welle(other.birthDate, 28, now)}, Geist '
                  '${_welle(me.birthDate, 33, now)} und '
                  '${_welle(other.birthDate, 33, now)}. Für gemeinsames Tun zählt die '
                  'schwächere Körperwelle von euch beiden, fürs Reden Gefühl '
                  'und Geist, für Ruhe die stärkeren Wellen. Was klar vorn '
                  'liegt, wird der Satz des Tages, sonst ein gemischter Tag.'),
        ],
      ),
      if (me.hour == null || other.hour == null)
        const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Text(
            'Ohne Geburtszeit ist die Stellung des Mondes unsicher. Wo sie '
            'fehlt, lassen wir den Mond weg.',
            style: _small,
          ),
        ),
      const SizedBox(height: 20),
      const Text('Mehr dazu', style: TextStyle(color: _violet, fontSize: 16)),
      WBLinkRow(
        accent: _violet,
        link: WBTodayLink(
          icon: Icons.favorite_border_rounded,
          label: 'Horoskop zu zweit',
          sub: 'Alle Verbindungen eurer Planeten',
          onTap: () => _open(SynastryChartScreen(other: other)),
        ),
      ),
      WBLinkRow(
        accent: _violet,
        link: WBTodayLink(
          icon: Icons.calculate_outlined,
          label: 'Eure Zahlen',
          sub: 'Lebenszahl, Seelenzahl und Ausdruckszahl',
          onTap: () => _open(RelationshipNumerologyScreen(other: other)),
        ),
      ),
      WBLinkRow(
        accent: _violet,
        link: WBTodayLink(
          icon: Icons.show_chart,
          label: 'Biorhythmus zu zweit',
          sub: 'Körper, Gefühl und Geist heute',
          onTap: () => _open(BiorhythmCompatibilityScreen(other: other)),
        ),
      ),
    ];
  }

  Widget _button(IconData icon, String label, VoidCallback onTap) => Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: _violet,
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.only(right: 12),
          ),
          onPressed: onTap,
          icon: Icon(icon, size: 20),
          label: Text(label),
        ),
      );

  Widget _section(String title, List<Widget> lines) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: WBPanel(
          world: WBWorld.energie,
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _violet,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                ...lines,
              ],
            ),
          ),
        ),
      );

  Widget _line(String text, String source) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text, style: _body),
            const SizedBox(height: 2),
            PlainText(source, style: _small),
          ],
        ),
      );
}
