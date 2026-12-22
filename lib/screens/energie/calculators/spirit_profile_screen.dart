// "Dein Überblick": what the user really knows about himself, on one page.
// On top the whole picture: every system that is known, side by side, and
// how often each theme comes up. "Deine Muster" keeps the single results
// that the tools noted; this page does not repeat that list.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/ayurveda_fragen.dart';
import '../../../services/energie/ayurveda_ablage.dart';
import '../../../services/spirit_gesamtbild.dart';
import '../../../widgets/soul_reading_card.dart';
import '../../../widgets/spirit/aufklapp_text.dart';
import '../deine_muster_screen.dart';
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
  DoshaErgebnis? _ayurveda;
  DateTime? _ayurvedaAm;
  AuraErgebnis? _aura;
  List<GesamtQuelle> _gesamt = const [];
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
    final ayurveda = await _try(AyurvedaAblage.alle());
    final aura = await _try(ladeAura());
    if (!mounted) return;
    setState(() {
      final last = ayurveda == null || ayurveda.isEmpty ? null : ayurveda.first;
      _ayurveda = last?.ergebnis;
      _ayurvedaAm = last?.am;
      _aura = aura;
      _enneagramm = enneagramm;
      _ikigai = ikigai;
      _hand = hand;
      _profile = profile?.forCalculation;
      _scan = scan;
      _archetype = archetype;
      _meditation = meditation;
      _gesamt = _quellen(_profile);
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

  Widget _forYou(int? year, List<GesamtThema> themen) {
    final top = themen.isEmpty ? null : themen.first;
    final lehren =
        top == null ? 0 : {for (final q in top.quellen) q.system}.length;
    if (top != null && top.anzahl >= 3 && lehren >= 2) {
      return SpiritForYou(
        meaning: 'Bei dir kommt „${top.thema}“ ${malWort(top.anzahl)} vor, in '
            '$lehren Lehren. ${musterBedeutung[top.thema] ?? ''} Das ist kein '
            'Urteil, sondern ein Hinweis, worauf du achten kannst.',
        today: _themaSchritt[top.thema] ??
            'Schreib heute einen Satz dazu auf, wo dir dieses Thema gerade '
                'begegnet.',
        question: 'Wo begegnet dir „${top.thema}“ gerade in deinem Leben?',
        source: 'Dein Überblick',
      );
    }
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

  static const _head =
      TextStyle(color: _accent, fontSize: 16, fontWeight: FontWeight.w600);
  static const _text =
      TextStyle(color: Color(0xFFF3ECE0), fontSize: 16, height: 1.5);
  static const _small =
      TextStyle(color: Colors.white70, fontSize: 14, height: 1.45);

  /// One small step per theme, for the strongest theme.
  static const _themaSchritt = {
    'Neubeginn': 'Fang heute eine kleine Sache an, die du schon lange '
        'aufschiebst. Zehn Minuten reichen.',
    'Verbindung': 'Schreib heute einem Menschen, an den du oft denkst.',
    'Ausdruck': 'Sag oder schreib heute etwas, das du sonst für dich '
        'behältst. Ruhig und freundlich.',
    'Ordnung': 'Räum heute eine kleine Ecke auf, die dich schon länger stört.',
    'Freiheit': 'Mach heute etwas anders als sonst: ein neuer Weg, ein '
        'neues Essen, eine neue Frage.',
    'Fürsorge': 'Tu heute einem Menschen etwas Gutes und danach dir selbst.',
    'Innenschau': 'Nimm dir heute zehn Minuten ganz allein, ohne Handy.',
    'Kraft': 'Pack heute zuerst die Aufgabe an, die am schwersten aussieht.',
    'Abschluss': 'Bring heute eine angefangene Sache zu Ende oder gib sie '
        'bewusst ab.',
    'Eingebung': 'Schreib heute Abend deinen ersten Gedanken zum Tag auf, '
        'ohne ihn zu prüfen.',
    'Aufbau': 'Mach heute einen kleinen Schritt an einem Vorhaben, das Jahre '
        'dauern darf.',
    'Hingabe': 'Widme heute zwanzig Minuten einer Sache, die dir wirklich '
        'wichtig ist.',
    'Wandel': 'Lass heute eine Gewohnheit weg, die dir nicht mehr guttut.',
  };

  List<GesamtQuelle> _quellen(EnergieProfile? p) {
    try {
      return gesamtQuellen(GesamtEingaben(
        jetzt: DateTime.now(),
        profil: p,
        chakra: _scan,
        archetyp: _archetype,
        enneagramm: _enneagramm,
        ayurveda: _ayurveda,
        aura: _aura,
      ));
    } catch (_) {
      // A calculation that fails must not hide the rest of the page.
      return const [];
    }
  }

  Widget _quelleZeile(GesamtQuelle q) => InkWell(
        onTap: q.werkzeug == null
            ? null
            : () => openSpiritTool?.call(context, q.werkzeug!),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text('• ${q.system}: ${q.label} ${q.wert}', style: _text),
        ),
      );

  Widget _gesamtbild(List<GesamtQuelle> quellen, List<GesamtThema> themen) {
    final mehrfach = [
      for (final t in themen)
        if (t.anzahl >= 2) t,
    ];
    final einzeln = [
      for (final t in themen)
        if (t.anzahl == 1) t,
    ];
    final ohne = [
      for (final q in quellen)
        if (q.thema.isEmpty) q,
    ];
    final lehren = {for (final q in quellen) q.system}.length;
    return WBPanel(
      world: WBWorld.energie,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Dein Gesamtbild', style: _head),
            const SizedBox(height: 4),
            Text(
              quellen.isEmpty
                  ? 'Noch nichts da. Trag dein Geburtsdatum ein oder mach '
                      'einen der Fragebögen, dann füllt sich dein Bild.'
                  : '${quellen.length} Ergebnisse aus $lehren Lehren, '
                      'nebeneinander gelegt.',
              style: _small,
            ),
            for (final t in mehrfach.take(5)) ...[
              const SizedBox(height: 14),
              Text(t.thema,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700)),
              if (musterBedeutung[t.thema] case final String m)
                Text(m, style: _text),
              const SizedBox(height: 4),
              Text('Dieses Thema taucht bei dir ${malWort(t.anzahl)} auf:',
                  style: _small),
              for (final q in t.quellen) _quelleZeile(q),
            ],
            if (quellen.isNotEmpty && mehrfach.isEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Noch taucht kein Thema in zwei Lehren auf. Je mehr du '
                'ausfüllst, desto deutlicher wird das Bild.',
                style: _text,
              ),
            ],
            if (einzeln.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text('Je einmal', style: _head),
              const SizedBox(height: 4),
              Text(
                [
                  for (final t in einzeln)
                    '${t.thema} (${t.quellen.first.system})',
                ].join(', '),
                style: _text,
              ),
            ],
            if (quellen.isNotEmpty) ...[
              const SizedBox(height: 14),
              AufklappText(
                titel: 'Woher die Themen kommen',
                kurz: 'Jede Lehre behält ihre eigene Bedeutung. Gezählt wird '
                    'nur, was sicher ist.',
                lang: [
                  for (final q in quellen)
                    '${q.system}, ${q.label}: ${q.wert}. '
                        '${q.thema.isEmpty ? 'Zählt nicht mit.' : 'Thema ${q.thema}.'} '
                        '${q.warum}',
                  if (ohne.isNotEmpty)
                    'Was ohne Geburtszeit oder bei Gleichstand nicht sicher '
                        'ist, zählt nicht mit. So bleibt die Zählung ehrlich.',
                  'Die Themen sind Bilder aus alten Lehren und keine '
                      'Vorhersage.',
                ].join('\n\n'),
              ),
            ],
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: _accent,
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.only(right: 12),
                ),
                icon: const Icon(Icons.insights, size: 20),
                label: const Text('Deine Muster: alle gemerkten Ergebnisse'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                      builder: (_) => const DeineMusterScreen()),
                ),
              ),
            ),
          ],
        ),
      ),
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
        Icons.local_fire_department,
        _ayurveda == null
            ? 'Dein Ayurveda-Typ'
            : 'Ayurveda: ${_ayurveda!.titel}',
        _ayurveda == null
            ? 'Noch offen. ${doshaFragen.length} kurze Fragen zeigen deine Mischung.'
            : 'Aus deinen Antworten${_ago(_ayurvedaAm)}',
        'Ayurveda-Typ',
      ),
      _row(
        Icons.blur_on,
        _aura == null
            ? 'Deine Aura-Farbe'
            : 'Aura: ${_aura!.farben.join(' und ')}',
        _aura == null
            ? 'Noch offen. Ein paar kurze Fragen zu deinen Farben.'
            : 'Aus deinem Quiz${_ago(_aura!.at)}',
        'Aura-Quiz',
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
    final quellen = _gesamt;
    final themen = themenZaehlen(quellen);
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Dein Überblick',
      onRefresh: _load,
      children: _loading
          ? const [
              SizedBox(height: 240, child: WBLoading(world: WBWorld.energie)),
            ]
          : [
              _gesamtbild(quellen, themen),
              const SizedBox(height: 14),
              const Text('Deine Werkzeuge', style: _head),
              const SizedBox(height: 6),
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
              _forYou(year, themen),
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
