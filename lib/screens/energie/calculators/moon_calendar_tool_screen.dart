/// Mondkalender (Tool 8, Phase 8C)
///
/// Screen-Gerüst mit 5 Tabs:
///   1) Heute – aktueller Mond-Snapshot, Tagesempfehlungen, die nächsten
///      sieben Tage und die nächsten Haupttermine (früher „Mondphasen“)
///   2) Monatskalender – Grid (Phase 8C.2)
///   3) Rituale – 8 Mondphasen-Rituale aus Supabase (Phase 8C.3)
///   4) Tagebuch – user-spezifische Einträge (Phase 8C.4)
///
/// Nutzt moon_calculator.dart (Meeus-Algorithmen) +
/// moon_recommendations.dart (Zeichen × Phase Matrix).
library;

import 'package:weltenbibliothek/config/meldungsfarben.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/services/spirit_store.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../data/moon_phase_advice.dart';
import '../../../data/spirit_tables.dart';

import '../../../services/moon_calculator.dart';
import '../../../services/moon_journal_migration.dart';
import '../../../services/moon_recommendations.dart';
import '../../../services/spirit_calculations/sterne_mond.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/energie/rechenweg_box.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../utils/wb_error_text.dart';
import '../../../widgets/wb_empty_text.dart';
import '../../../widgets/restriction_gate.dart';

const _kPrimary = Color(0xFF9E38FF); // Mondblau
const _kSecondary = Color(0xFFBB85FF); // Lila

// dart2js-Bug-Workaround: Named Records kompilieren nicht zuverlaessig.
class _SignTrigon {
  final String trigon;
  final String typ;
  final String practice;
  const _SignTrigon(
      {required this.trigon, required this.typ, required this.practice});
}

class MoonCalendarToolScreen extends StatefulWidget {
  const MoonCalendarToolScreen({super.key});

  @override
  State<MoonCalendarToolScreen> createState() => _MoonCalendarToolScreenState();
}

class _MoonCalendarToolScreenState extends State<MoonCalendarToolScreen>
    with TickerProviderStateMixin {
  late final TabController _tabs;
  late AnimationController _bgCtrl;

  /// Live aktualisierter Snapshot (für den Heute-Tab).
  MoonSnapshot _snapshot = calculateMoonSnapshot(DateTime.now().toUtc());

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 5, vsync: this);
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _tabs.dispose();
    super.dispose();
  }

  void _refreshSnapshot() {
    setState(() {
      _snapshot = calculateMoonSnapshot(DateTime.now().toUtc());
    });
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF070608),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const WBBoxDecoration(
            world: WBWorld.energie,
            gradient: LinearGradient(
              colors: [Color(0xFF1E1922), Color(0xFF211C25)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('Mondkalender',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: _kPrimary,
          labelColor: _kPrimary,
          unselectedLabelColor: Colors.white54,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.today), text: 'Heute'),
            Tab(icon: Icon(Icons.calendar_month), text: 'Monat'),
            Tab(icon: Icon(Icons.self_improvement), text: 'Rituale'),
            Tab(icon: Icon(Icons.book), text: 'Tagebuch'),
            Tab(icon: Icon(Icons.grass), text: 'Gartenbau'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Aktualisieren',
            icon: const Icon(Icons.refresh),
            onPressed: _refreshSnapshot,
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (context, child) => Stack(
          children: [
            const Positioned.fill(child: WBAppBarWall(world: WBWorld.energie)),
            Positioned(
              top: -80 + _bgCtrl.value * 50,
              right: -60,
              child: _CineOrb(
                color: _kPrimary,
                size: 280,
                opacity: 0.10 + _bgCtrl.value * 0.05,
              ),
            ),
            Positioned(
              bottom: -80,
              left: -60 + _bgCtrl.value * 30,
              child: const _CineOrb(
                color: _kSecondary,
                size: 240,
                opacity: 0.08,
              ),
            ),
            Positioned(
              top: 300 + _bgCtrl.value * 40,
              left: 60,
              child: _CineOrb(
                color: _kPrimary,
                size: 160,
                opacity: 0.04 + _bgCtrl.value * 0.03,
              ),
            ),
            child!,
          ],
        ),
        child: TabBarView(
          controller: _tabs,
          children: [
            _TodayTab(snapshot: _snapshot),
            const _MonthTab(),
            _RitualsTab(currentPhaseKey: _snapshot.phaseKey),
            _JournalTab(snapshot: _snapshot),
            _GardeningTab(snapshot: _snapshot),
          ],
        ),
      ),
    );
  }
}

// 🌱 Gartenbau-Tab — Maria-Thun-Biodynamik
// Mondphase plus das Sternbild, vor dem der Mond steht (siderisch, ungleich
// große Sternbilder, siehe sterne_mond.dart), plus Tagestyp.
class _GardeningTab extends StatelessWidget {
  final MoonSnapshot snapshot;
  const _GardeningTab({required this.snapshot});

  static const Map<String, String> _phaseRecommend = {
    'new_moon':
        'Säen: tiefe Wurzeln. Bauen, schneiden, pflügen. Mondzeit für Nullpunkt-Rituale.',
    'waxing_crescent':
        'Pflanzzeit für Blätter und Stängel-Gewächse. Aufrechte Pflanzen bevorzugt.',
    'first_quarter':
        'Optimal für Wurzelschnitte. Düngen, gießen, Stecklinge schneiden.',
    'waxing_gibbous':
        'Beste Wachstumsphase. Säen für oberirdische Ernte. Hochsaison.',
    'full_moon':
        'Heilkräuter ernten (max. Wirkstoffe). Nicht säen. Energetisch aufgeladen.',
    'waning_gibbous':
        'Wurzel-Gemüse ernten (Kartoffeln, Möhren). Lagern, einkochen, konservieren.',
    'last_quarter':
        'Boden bearbeiten, jäten, Unkraut entfernen. Pflanzen umsetzen.',
    'waning_crescent':
        'Rückzug. Beete vorbereiten. Pflege statt Säen. Kompost wenden.',
  };

  // Sternzeichen-Trigone (Maria Thun)
  // 'static final' statt 'static const' — dart2js (Flutter Web) hat
  // einen Bug mit const Maps die Records als Werte halten.
  static final Map<String, _SignTrigon> _signTrigon = {
    'Widder': _SignTrigon(
        trigon: 'Feuer-Trigon',
        typ: 'Frucht-Tag',
        practice: 'Tomaten, Paprika, Zucchini, Mais — alles was Frucht trägt.'),
    'Stier': _SignTrigon(
        trigon: 'Erde-Trigon',
        typ: 'Wurzel-Tag',
        practice: 'Möhren, Kartoffeln, Sellerie, Rote Bete säen/ernten.'),
    'Zwillinge': _SignTrigon(
        trigon: 'Luft-Trigon',
        typ: 'Blüten-Tag',
        practice: 'Blumen säen, schneiden. Lavendel, Rosen, Kamille.'),
    'Krebs': _SignTrigon(
        trigon: 'Wasser-Trigon',
        typ: 'Blatt-Tag',
        practice: 'Salate, Spinat, Kohl, Kräuter. Gießen ideal.'),
    'Löwe': _SignTrigon(
        trigon: 'Feuer-Trigon',
        typ: 'Frucht-Tag',
        practice: 'Frucht-Pflanzen. Beeren, Tomaten, Trauben.'),
    'Jungfrau': _SignTrigon(
        trigon: 'Erde-Trigon',
        typ: 'Wurzel-Tag',
        practice: 'Wurzelernte. Lagerung. Boden bearbeiten.'),
    'Waage': _SignTrigon(
        trigon: 'Luft-Trigon',
        typ: 'Blüten-Tag',
        practice: 'Blühpflanzen säen. Brokkoli, Blumenkohl.'),
    'Skorpion': _SignTrigon(
        trigon: 'Wasser-Trigon',
        typ: 'Blatt-Tag',
        practice: 'Blattgewächse, Heilkräuter. Wassergaben gut aufgenommen.'),
    'Schütze': _SignTrigon(
        trigon: 'Feuer-Trigon',
        typ: 'Frucht-Tag',
        practice: 'Frucht-Pflanzen, Getreide. Ernte für Vorrat.'),
    'Steinbock': _SignTrigon(
        trigon: 'Erde-Trigon',
        typ: 'Wurzel-Tag',
        practice: 'Wurzelarbeit, Umsetzen. Boden tief lockern.'),
    'Wassermann': _SignTrigon(
        trigon: 'Luft-Trigon',
        typ: 'Blüten-Tag',
        practice: 'Blumen, Zierpflanzen. Wenig gießen.'),
    'Fische': _SignTrigon(
        trigon: 'Wasser-Trigon',
        typ: 'Blatt-Tag',
        practice: 'Salate, Kohl, Spinat. Optimal für Blattfrüchte.'),
  };

  @override
  Widget build(BuildContext context) {
    final phaseRec =
        _phaseRecommend[snapshot.phaseKey] ?? 'Beobachte das Mondlicht.';
    // Maria Thun uses the constellations in the sky, not the signs.
    final thun = thunTag(snapshot.moonLongitude, snapshot.utc);
    final sign = thun.sternbildName;
    final trigon = _signTrigon[sign];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: const LinearGradient(
                  colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)]),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Biodynamischer Gartenbau',
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        letterSpacing: 0,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('Maria-Thun-Aussaattage',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(
                  'Empfehlungen nach Mondphase und nach dem Sternbild, vor dem '
                  'der Mond gerade steht. So rechnet die biodynamische Tradition '
                  'nach Maria Thun (1922–2012): mit den echten Sternbildern am '
                  'Himmel, nicht mit den Tierkreiszeichen.',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14,
                      height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          // Phase-Empfehlung
          _sectionCard(
            label: 'Aktuelle Mondphase',
            value: snapshot.phaseLabel,
            body: phaseRec,
            accent: const Color(0xFF66BB6A),
          ),
          const SizedBox(height: 12),
          // Sternzeichen-Trigon
          if (trigon != null)
            _sectionCard(
              label: 'Sternbild am Himmel',
              value: 'Mond vor dem Sternbild $sign · ${trigon.typ}',
              body: '${trigon.typ} (${thun.element}): ${trigon.practice}'
                  '${thun.andersAlsZeichen ? ' Im Tierkreis steht der Mond '
                      '${imZeichen(thun.zeichen)}. Das Sternbild liegt wegen '
                      'der Verschiebung der Erdachse heute an anderer Stelle.' : ''}',
              accent: const Color(0xFFFFB300),
            ),
          RechenwegBox(
            tool: 'Mondkalender',
            ueberlieferung: 'mondkalender',
            merken: false,
            schritte: [
              RechenSchritt('Sternbild', sign,
                  rechnung: thun.rechenweg, merken: false),
              RechenSchritt('Tagestyp', trigon?.typ ?? thun.typ,
                  rechnung: 'Widder, Löwe und Schütze sind Frucht-Tage, '
                      'Stier, Jungfrau und Steinbock Wurzel-Tage, Zwillinge, '
                      'Waage und Wassermann Blüten-Tage, Krebs, Skorpion und '
                      'Fische Blatt-Tage.',
                  merken: false),
            ],
          ),
          const SizedBox(height: 24),
          const Text('4 Tagestypen im Überblick',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _typeRow('🍅 Frucht-Tag', 'Feuer-Trigon', 'Widder · Löwe · Schütze',
              'Tomaten, Bohnen, Mais, Beeren — alles was Frucht trägt'),
          _typeRow(
              '🥕 Wurzel-Tag',
              'Erde-Trigon',
              'Stier · Jungfrau · Steinbock',
              'Möhren, Kartoffeln, Sellerie, Rote Bete'),
          _typeRow(
              '🌸 Blüten-Tag',
              'Luft-Trigon',
              'Zwillinge · Waage · Wassermann',
              'Brokkoli, Blumenkohl, Rosen, Blumen'),
          _typeRow('🥬 Blatt-Tag', 'Wasser-Trigon', 'Krebs · Skorpion · Fische',
              'Salate, Kohl, Spinat, Kräuter'),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: const Text(
              'Hinweis: Biodynamik ist eine anthroposophische Tradition, kein wissenschaftlich '
              'bewiesenes System. Viele Bauern und Gärtner berichten jedoch von empirisch besseren '
              'Ergebnissen. Empfehlung: ausprobieren und eigene Erfahrung machen.',
              style:
                  TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
            ),
          ),
          const SizedBox(height: 16),
          SpiritForYou(
            meaning:
                'Heute ist nach Maria Thun ein ${thun.typ}: Der Mond steht '
                'vor dem Sternbild $sign. Dazu kommt die Mondphase: $phaseRec',
            today: trigon == null
                ? 'Geh heute fünf Minuten zu einer Pflanze und schau, was sie '
                    'braucht.'
                : 'Nimm dir heute eine Pflanze vor, die zum ${thun.typ} passt: '
                    '${trigon.practice}',
            question: 'Was wächst bei dir gerade, im Garten oder im Leben?',
            source: 'Mondkalender',
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String label,
    required String value,
    required String body,
    required Color accent,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: const Color(0xFF100D12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  color: accent,
                  fontSize: 12,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(body,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 14, height: 1.5)),
        ],
      ),
    );
  }

  Widget _typeRow(String emoji, String trigon, String signs, String practice) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            WBEmojiIcon(emoji, size: 16),
            const SizedBox(width: 8),
            Text(trigon,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
            const Spacer(),
            Text(signs,
                style: const TextStyle(color: Colors.white54, fontSize: 14)),
          ]),
          const SizedBox(height: 4),
          Text(practice,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 14, height: 1.4)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// Tab 1: Heute
// ═══════════════════════════════════════════════════════════

class _TodayTab extends StatelessWidget {
  const _TodayTab({required this.snapshot});

  final MoonSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final tips = getDailyMoonTips(snapshot);
    final headline = buildMoonHeadline(snapshot);
    final advice = moonPhaseAdvice[snapshot.phaseKey]!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _MoonHeroCard(snapshot: snapshot, headline: headline),
        const SizedBox(height: 16),
        _FactsRow(snapshot: snapshot),
        const SizedBox(height: 16),
        RechenwegBox(
          tool: 'Mondkalender',
          ueberlieferung: 'mondkalender',
          schritte: [
            RechenSchritt('Mondphase', snapshot.phaseLabel,
                rechnung: 'Länge des Mondes '
                    '${snapshot.moonLongitude.toStringAsFixed(1)}° minus Länge '
                    'der Sonne ${snapshot.sunLongitude.toStringAsFixed(1)}° '
                    'ergibt den Phasenwinkel '
                    '${snapshot.phaseAngle.toStringAsFixed(1)}°. 0° ist '
                    'Neumond, 180° Vollmond. Beleuchtet: '
                    '${snapshot.illuminationPercent}.',
                merken: false),
            RechenSchritt('Mondzeichen', snapshot.moonSignName,
                rechnung: tierkreisWeg(snapshot.moonLongitude), merken: false),
          ],
        ),
        SpiritForYou(
          meaning: '${advice.meaning} Der Mond steht '
              '${imZeichen(snapshot.moonSignIndex)}.',
          today: advice.today,
          question: advice.question,
          source: 'Mondkalender',
        ),
        const SizedBox(height: 16),
        _WocheKarte(from: snapshot.utc),
        const SizedBox(height: 16),
        _PassendKarte(snapshot: snapshot),
        const SizedBox(height: 20),
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'Tagesempfehlungen',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        for (final tip in tips) _TipCard(tip: tip),
        const SizedBox(height: 24),
      ],
    );
  }
}

/// The next seven days and the next main phases (formerly the tool
/// "Mondphasen").
class _WocheKarte extends StatelessWidget {
  const _WocheKarte({required this.from});

  final DateTime from;

  static const _tage = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _datum(DateTime d) =>
      '${_tage[d.weekday - 1]}, ${_two(d.day)}.${_two(d.month)}.';

  static IconData _icon(String key) => switch (key) {
        'new_moon' => Icons.brightness_3_rounded,
        'full_moon' => Icons.brightness_1_rounded,
        'first_quarter' || 'last_quarter' => Icons.brightness_2_rounded,
        _ => Icons.nightlight_round,
      };

  @override
  Widget build(BuildContext context) {
    final now = from.toLocal();
    final next = nextFourMoonPhases(from.toUtc()).entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    final days = [
      for (var i = 1; i <= 7; i++)
        DateTime(now.year, now.month, now.day + i, 12),
    ];
    const head = TextStyle(
        color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600);
    const small = TextStyle(color: Colors.white70, fontSize: 14, height: 1.35);
    Widget row(IconData icon, String title, String sub, String badge) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Icon(icon, color: _kSecondary, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                  Text(sub, style: small),
                ],
              ),
            ),
            if (badge.isNotEmpty)
              Text(badge,
                  style: const TextStyle(
                      color: _kSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
          ]),
        );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Die nächsten sieben Tage', style: head),
          const SizedBox(height: 2),
          const Text('Die Prozentzahl ist der beleuchtete Teil des Mondes.',
              style: small),
          for (final day in days)
            row(
                _icon(calculateMoonSnapshot(day.toUtc()).phaseKey),
                calculateMoonSnapshot(day.toUtc()).phaseLabel,
                '${_datum(day)} · Mond '
                '${imZeichen(calculateMoonSnapshot(day.toUtc()).moonSignIndex)}',
                calculateMoonSnapshot(day.toUtc()).illuminationPercent),
          const SizedBox(height: 12),
          const Text('Die nächsten Haupttermine', style: head),
          for (final e in next)
            row(
                _icon(e.key),
                moonPhaseLabels[e.key] ?? e.key,
                '${_datum(e.value.toLocal())}${e.value.toLocal().year} um '
                    '${_two(e.value.toLocal().hour)}:'
                    '${_two(e.value.toLocal().minute)} Uhr',
                ''),
        ],
      ),
    );
  }
}

/// What used to be the "Energie" tab of the transits: meditation, herbs and
/// creativity that fit the phase and the element of the moon sign.
class _PassendKarte extends StatelessWidget {
  const _PassendKarte({required this.snapshot});

  final MoonSnapshot snapshot;

  String get _meditation {
    final p = snapshot.phaseAngle / 360;
    if (p < 0.25)
      return 'Eine stille Meditation, in der du eine Absicht setzt.';
    if (p < 0.5) return 'Eine bewegte Meditation, etwa Gehen in Stille.';
    if (p < 0.75)
      return 'Eine Dankbarkeitsmeditation für das, was schon da ist.';
    return 'Eine Loslass-Meditation: Was darf jetzt gehen?';
  }

  String get _kraeuter => switch (snapshot.moonElement) {
        'Erde' => 'Rosmarin und Myrte. Zum Räuchern passt Weihrauch, ein Harz.',
        'Wasser' => 'Kamille, Lavendel und Jasmin.',
        'Feuer' => 'Ingwer, Kardamom und Zimt.',
        _ => 'Pfefferminze, Salbei und Anis.',
      };

  String get _kreativ {
    final p = snapshot.phaseAngle / 360;
    if (p < 0.25)
      return 'Sammle Bilder und Wörter für das, was du dir wünschst.';
    if (p < 0.5) return 'Fang etwas an und mach eine Idee sichtbar.';
    if (p < 0.75) return 'Zeig jemandem, was du gemacht hast.';
    return 'Schau auf alte Werke zurück: Was hat dich damals bewegt?';
  }

  @override
  Widget build(BuildContext context) {
    const label = TextStyle(
        color: _kSecondary, fontSize: 14, fontWeight: FontWeight.w600);
    const text = TextStyle(color: Colors.white, fontSize: 15, height: 1.45);
    Widget part(String title, String body) => Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(title, style: label), Text(body, style: text)],
          ),
        );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Passt zu diesem Mond',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          Text(
              'Nach alter Überlieferung, zur ${snapshot.phaseLabel} und zum '
              'Element ${snapshot.moonElement}.',
              style: const TextStyle(color: Colors.white70, fontSize: 14)),
          part('Meditation', _meditation),
          part('Kräuter und Düfte', _kraeuter),
          part('Kreativ sein', _kreativ),
        ],
      ),
    );
  }
}

class _MoonHeroCard extends StatelessWidget {
  const _MoonHeroCard({required this.snapshot, required this.headline});

  final MoonSnapshot snapshot;
  final String headline;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _kSecondary.withValues(alpha: 0.35),
            _kPrimary.withValues(alpha: 0.15),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _kPrimary.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: _kSecondary.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          WBEmojiIcon(snapshot.phaseEmoji, size: 64),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headline,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${snapshot.phaseLabel}   •   ${snapshot.illuminationPercent} beleuchtet',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Mond ${imZeichen(snapshot.moonSignIndex)} ${snapshot.moonSignSymbol}   '
                  '(${snapshot.moonSignDegree.toStringAsFixed(1)}°)',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FactsRow extends StatelessWidget {
  const _FactsRow({required this.snapshot});

  final MoonSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _Fact(
            icon: Icons.wb_sunny,
            label: 'Element',
            value: snapshot.moonElement,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Fact(
            icon: snapshot.isWaxing ? Icons.trending_up : Icons.trending_down,
            label: 'Tendenz',
            value: snapshot.isWaxing ? 'zunehmend' : 'abnehmend',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Fact(
            icon: Icons.light_mode,
            label: 'Beleuchtung',
            value: snapshot.illuminationPercent,
          ),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white70, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.tip});

  final MoonDailyTip tip;

  @override
  Widget build(BuildContext context) {
    final warn = !tip.positive;
    final bg = warn
        ? const Color(0xFF312938).withValues(alpha: 0.9)
        : Colors.white.withValues(alpha: 0.06);
    final border = warn
        ? Colors.orange.withValues(alpha: 0.55)
        : Colors.white.withValues(alpha: 0.08);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WBEmojiIcon(tip.emoji, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tip.topic,
                  style: TextStyle(
                    color: warn ? Colors.orangeAccent : Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tip.text,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// Tab 2: Monatskalender
// ═══════════════════════════════════════════════════════════

class _MonthTab extends StatefulWidget {
  const _MonthTab();

  @override
  State<_MonthTab> createState() => _MonthTabState();
}

class _MonthTabState extends State<_MonthTab> {
  /// Anzeigemonat (nur Jahr + Monat relevant).
  DateTime _month = _firstOfMonth(DateTime.now());

  /// Ausgewählter Tag im angezeigten Monat.
  DateTime _selected = _stripTime(DateTime.now());

  static DateTime _firstOfMonth(DateTime d) => DateTime(d.year, d.month, 1);
  static DateTime _stripTime(DateTime d) => DateTime(d.year, d.month, d.day);

  void _shiftMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta, 1);
    });
  }

  void _selectDay(DateTime day) {
    setState(() => _selected = day);
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = calculateMoonSnapshot(
      DateTime(_selected.year, _selected.month, _selected.day, 12).toUtc(),
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _MonthHeader(
          month: _month,
          onPrev: () => _shiftMonth(-1),
          onNext: () => _shiftMonth(1),
        ),
        const SizedBox(height: 12),
        _WeekdayRow(),
        const SizedBox(height: 6),
        _MonthGrid(
          month: _month,
          selected: _selected,
          onTap: _selectDay,
        ),
        const SizedBox(height: 20),
        _SelectedDayCard(day: _selected, snapshot: snapshot),
      ],
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.month,
    required this.onPrev,
    required this.onNext,
  });

  final DateTime month;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  static const _names = [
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

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          tooltip: 'Zurück',
          onPressed: onPrev,
          icon: const Icon(Icons.chevron_left, color: Colors.white),
        ),
        Text(
          '${_names[month.month - 1]} ${month.year}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        IconButton(
          tooltip: 'Weiter',
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right, color: Colors.white),
        ),
      ],
    );
  }
}

class _WeekdayRow extends StatelessWidget {
  static const _labels = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final l in _labels)
          Expanded(
            child: Center(
              child: Text(
                l,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.onTap,
  });

  final DateTime month;
  final DateTime selected;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    // Monday=1, Sunday=7 → leading empty cells
    final leading = month.weekday - 1;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final totalCells = ((leading + daysInMonth + 6) ~/ 7) * 7;
    final today = _MonthTabState._stripTime(DateTime.now());

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        childAspectRatio: 0.85,
      ),
      itemCount: totalCells,
      itemBuilder: (_, i) {
        final dayNum = i - leading + 1;
        if (dayNum < 1 || dayNum > daysInMonth) {
          return const SizedBox.shrink();
        }
        final day = DateTime(month.year, month.month, dayNum);
        final snap = calculateMoonSnapshot(
          DateTime(day.year, day.month, day.day, 12).toUtc(),
        );
        final isSelected = day == selected;
        final isToday = day == today;

        return _DayCell(
          day: dayNum,
          emoji: snap.phaseEmoji,
          isSelected: isSelected,
          isToday: isToday,
          onTap: () => onTap(day),
        );
      },
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.emoji,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  final int day;
  final String emoji;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final border = isSelected
        ? Color(0xFFBB85FF)
        : (isToday ? Colors.lightBlueAccent : Colors.white12);
    final bg = isSelected
        ? Color(0xFFBB85FF).withValues(alpha: 0.18)
        : Colors.white.withValues(alpha: 0.04);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: bg,
          border: Border.all(color: border, width: isSelected ? 2 : 1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$day',
              style: TextStyle(
                color: isSelected ? Color(0xFFBB85FF) : Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            WBEmojiIcon(emoji, size: 16),
          ],
        ),
      ),
    );
  }
}

class _SelectedDayCard extends StatelessWidget {
  const _SelectedDayCard({required this.day, required this.snapshot});

  final DateTime day;
  final MoonSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WBEmojiIcon(snapshot.phaseEmoji, size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatDate(day),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  buildMoonHeadline(snapshot),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${snapshot.phaseLabel}  •  ${snapshot.illuminationPercent}  •  ${snapshot.moonElement}',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _monthNames = [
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

  static String _formatDate(DateTime d) =>
      '${d.day}. ${_monthNames[d.month - 1]} ${d.year}';
}

// ═══════════════════════════════════════════════════════════
// Tab 3: Rituale (Supabase: moon_rituals)
// ═══════════════════════════════════════════════════════════

class _MoonRitual {
  final String phaseKey;
  final String title;
  final String description;
  final List<String> steps;
  final int sortOrder;

  _MoonRitual({
    required this.phaseKey,
    required this.title,
    required this.description,
    required this.steps,
    required this.sortOrder,
  });

  factory _MoonRitual.fromRow(Map<String, dynamic> row) {
    final rawSteps = (row['steps'] as String? ?? '').trim();
    final parsed = rawSteps
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    return _MoonRitual(
      phaseKey: row['moon_phase'] as String,
      title: row['title'] as String,
      description: row['description'] as String,
      steps: parsed,
      sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
    );
  }
}

class _RitualsTab extends StatefulWidget {
  const _RitualsTab({required this.currentPhaseKey});

  final String currentPhaseKey;

  @override
  State<_RitualsTab> createState() => _RitualsTabState();
}

class _RitualsTabState extends State<_RitualsTab> {
  late Future<List<_MoonRitual>> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadRituals();
  }

  Future<List<_MoonRitual>> _loadRituals() async {
    final rows = await loadSpiritTable(
      'moon_rituals',
      () async => await Supabase.instance.client
          .from('moon_rituals')
          .select('moon_phase,title,description,steps,sort_order')
          .order('sort_order', ascending: true),
    );
    return rows.map(_MoonRitual.fromRow).toList();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _loadRituals();
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      color: Color(0xFFBB85FF),
      backgroundColor: const Color(0xFF1A237E),
      child: FutureBuilder<List<_MoonRitual>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const WBLoading(world: WBWorld.energie);
          }
          if (snap.hasError) {
            return ListView(
              children: [
                const SizedBox(height: 80),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Icon(Icons.cloud_off,
                            size: 48, color: Colors.white38),
                        const SizedBox(height: 12),
                        const Text(
                          'Rituale konnten nicht geladen werden.',
                          style: TextStyle(color: Colors.white70),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          wbErrorText(snap.error),
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _refresh,
                          child: const Text('Erneut versuchen'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          final rituals = snap.data ?? const [];
          if (rituals.isEmpty) {
            return ListView(
              children: const [
                SizedBox(height: 80),
                Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: WBEmptyText(
                      'Noch keine Rituale hinterlegt.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
              ],
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rituals.length,
            itemBuilder: (_, i) => _RitualCard(
              ritual: rituals[i],
              isCurrent: rituals[i].phaseKey == widget.currentPhaseKey,
              initiallyExpanded: rituals[i].phaseKey == widget.currentPhaseKey,
            ),
          );
        },
      ),
    );
  }
}

class _RitualCard extends StatelessWidget {
  const _RitualCard({
    required this.ritual,
    required this.isCurrent,
    required this.initiallyExpanded,
  });

  final _MoonRitual ritual;
  final bool isCurrent;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final emoji = moonPhaseEmojis[ritual.phaseKey] ?? '🌙';
    final phaseLabel = moonPhaseLabels[ritual.phaseKey] ?? ritual.phaseKey;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCurrent
              ? Color(0xFFBB85FF).withValues(alpha: 0.75)
              : Colors.white12,
          width: isCurrent ? 2 : 1,
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          unselectedWidgetColor: Colors.white70,
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: Color(0xFFBB85FF),
              ),
        ),
        child: Material(
            type: MaterialType.transparency,
            child: ExpansionTile(
              initiallyExpanded: initiallyExpanded,
              tilePadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              iconColor: Colors.white70,
              collapsedIconColor: Colors.white54,
              leading: WBEmojiIcon(emoji, size: 32),
              title: Text(
                ritual.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              subtitle: Row(
                children: [
                  Text(
                    phaseLabel,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 14,
                    ),
                  ),
                  if (isCurrent) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: WBBoxDecoration(
                        world: WBWorld.energie,
                        color: Color(0xFFBB85FF).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Heute',
                        style: TextStyle(
                          color: Color(0xFFBB85FF),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              children: [
                Text(
                  ritual.description,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Ablauf',
                  style: TextStyle(
                    color: Color(0xFFBB85FF),
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                for (final step in ritual.steps)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      step,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ),
              ],
            )),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// Tab 4: Mond-Tagebuch (Supabase: moon_journal, RLS pro User)
// ═══════════════════════════════════════════════════════════

class _JournalEntry {
  final String id;
  final DateTime entryDate;
  final String? phaseKey;
  final String? moonSign;
  final String content;
  final bool ritualCompleted;

  _JournalEntry({
    required this.id,
    required this.entryDate,
    required this.phaseKey,
    required this.moonSign,
    required this.content,
    required this.ritualCompleted,
  });

  factory _JournalEntry.fromRow(Map<String, dynamic> row) {
    return _JournalEntry(
      id: row['id'] as String,
      entryDate: DateTime.parse(row['entry_date'] as String),
      phaseKey: row['moon_phase'] as String?,
      moonSign: row['moon_sign'] as String?,
      content: (row['content'] as String?) ?? '',
      ritualCompleted: (row['ritual_completed'] as bool?) ?? false,
    );
  }
}

class _JournalTab extends StatefulWidget {
  const _JournalTab({required this.snapshot});

  final MoonSnapshot snapshot;

  @override
  State<_JournalTab> createState() => _JournalTabState();
}

class _JournalTabState extends State<_JournalTab> {
  Future<List<_JournalEntry>>? _future;

  @override
  void initState() {
    super.initState();
    _future = _loadEntries();
  }

  Future<List<_JournalEntry>> _loadEntries() async {
    await migrateMoonJournal();
    final rows = await SpiritStore.of('moon_journal').rows();
    return rows.map(_JournalEntry.fromRow).toList();
  }

  Future<void> _refresh() async {
    setState(() => _future = _loadEntries());
    await _future;
  }

  Future<void> _openNewEntrySheet() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1922),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _NewEntrySheet(snapshot: widget.snapshot),
    );

    if (saved == true) {
      _refresh();
    }
  }

  Future<void> _confirmDelete(_JournalEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF1E1922),
        title: const Text(
          'Eintrag löschen?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Dieser Tagebuch-Eintrag wird dauerhaft gelöscht.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await SpiritStore.of('moon_journal').delete(entry.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Eintrag gelöscht.'),
          backgroundColor: Color(0xFF1A237E),
        ),
      );
      _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Löschen fehlgeschlagen. Bitte erneut versuchen.'),
          backgroundColor: meldungFehler,
        ),
      );
    }
  }

  /// The answer belongs into this journal, so the card has no own question.
  Widget _forYou() {
    final advice = moonPhaseAdvice[widget.snapshot.phaseKey]!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SpiritForYou(
        meaning: advice.meaning,
        today: 'Tippe auf Eintrag und beantworte in zwei Sätzen: '
            '${advice.question}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: _refresh,
          color: Color(0xFFBB85FF),
          backgroundColor: const Color(0xFF1A237E),
          child: FutureBuilder<List<_JournalEntry>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const WBLoading(world: WBWorld.energie);
              }
              if (snap.hasError) {
                return ListView(
                  children: [
                    const SizedBox(height: 80),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            const Icon(Icons.cloud_off,
                                size: 48, color: Colors.white38),
                            const SizedBox(height: 12),
                            Text(
                              'Einträge konnten nicht geladen werden:\n${wbErrorText(snap.error)}',
                              style: const TextStyle(color: Colors.white70),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _refresh,
                              child: const Text('Erneut versuchen'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }
              final entries = snap.data ?? const [];
              if (entries.isEmpty) {
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  children: [
                    _forYou(),
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            Text(
                              'Dein Mond-Tagebuch ist noch leer.',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Notiere deine Reflexionen, Träume oder Ritual-Erlebnisse zu jedem Mondzyklus. '
                              'Tippe auf +, um den ersten Eintrag anzulegen.',
                              style: TextStyle(
                                  color: Colors.white54, fontSize: 14),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: entries.length + 1,
                itemBuilder: (_, i) => i == 0
                    ? _forYou()
                    : _JournalEntryCard(
                        entry: entries[i - 1],
                        onDelete: () => _confirmDelete(entries[i - 1]),
                      ),
              );
            },
          ),
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            backgroundColor: Color(0xFFBB85FF),
            foregroundColor: Colors.black,
            onPressed: _openNewEntrySheet,
            icon: const Icon(Icons.add),
            label: const Text('Eintrag'),
          ),
        ),
      ],
    );
  }
}

class _JournalEntryCard extends StatelessWidget {
  const _JournalEntryCard({required this.entry, required this.onDelete});

  final _JournalEntry entry;
  final VoidCallback onDelete;

  static const _monthNames = [
    'Jan',
    'Feb',
    'Mär',
    'Apr',
    'Mai',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Okt',
    'Nov',
    'Dez',
  ];

  String _formatDate(DateTime d) =>
      '${d.day}. ${_monthNames[d.month - 1]} ${d.year}';

  @override
  Widget build(BuildContext context) {
    final emoji = moonPhaseEmojis[entry.phaseKey ?? ''] ?? '🌙';
    final phaseLabel =
        moonPhaseLabels[entry.phaseKey ?? ''] ?? (entry.phaseKey ?? '');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              WBEmojiIcon(emoji, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatDate(entry.entryDate),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (phaseLabel.isNotEmpty || entry.moonSign != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          [
                            if (phaseLabel.isNotEmpty) phaseLabel,
                            if (entry.moonSign != null)
                              'Mond ${imZeichenName(entry.moonSign ?? '')}',
                          ].join('  •  '),
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 14,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (entry.ritualCompleted)
                const Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: Tooltip(
                    message: 'Ritual ausgeführt',
                    child: Icon(Icons.check_circle,
                        color: Colors.greenAccent, size: 20),
                  ),
                ),
              IconButton(
                tooltip: 'Löschen',
                icon: const Icon(Icons.delete_outline,
                    color: Colors.white54, size: 20),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 8),
          PlainText(
            entry.content,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _NewEntrySheet extends StatefulWidget {
  const _NewEntrySheet({required this.snapshot});

  final MoonSnapshot snapshot;

  @override
  State<_NewEntrySheet> createState() => _NewEntrySheetState();
}

class _NewEntrySheetState extends State<_NewEntrySheet> {
  final _controller = TextEditingController();
  bool _ritualDone = false;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final content = _controller.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bitte etwas schreiben.')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final today = DateTime.now();
      await SpiritStore.of('moon_journal').insert({
        'entry_date':
            '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}',
        'moon_phase': widget.snapshot.phaseKey,
        'moon_sign': widget.snapshot.moonSignName,
        'content': content,
        'ritual_completed': _ritualDone,
      });
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Speichern fehlgeschlagen. Bitte erneut versuchen.'),
          backgroundColor: meldungFehler,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: 20 + bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              WBEmojiIcon(widget.snapshot.phaseEmoji, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Neuer Tagebuch-Eintrag',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${widget.snapshot.phaseLabel}  •  Mond ${imZeichen(widget.snapshot.moonSignIndex)}',
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 4,
            maxLines: 10,
            maxLength: 4000,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText:
                  'Was bewegt dich heute? Träume, Gedanken, Ritual-Erlebnisse…',
              hintStyle: const TextStyle(color: Colors.white60),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.06),
              border: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              counterStyle: const TextStyle(color: Colors.white60),
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _ritualDone,
            onChanged: (v) => setState(() => _ritualDone = v),
            activeColor: Color(0xFFBB85FF),
            title: const Text(
              'Ritual wurde heute ausgeführt',
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed:
                      _saving ? null : () => Navigator.pop(context, false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white70,
                    side: const BorderSide(color: Colors.white30),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Abbrechen'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFBB85FF),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.black),
                        )
                      : const Text('Speichern'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Cinema Orb – ambient background glow element
// ─────────────────────────────────────────────────────────────────────────────

class _CineOrb extends StatelessWidget {
  final Color color;
  final double size;
  final double opacity;
  const _CineOrb({
    required this.color,
    required this.size,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: WBBoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [
            color.withValues(alpha: opacity),
            color.withValues(alpha: 0),
          ]),
        ),
      );
}
