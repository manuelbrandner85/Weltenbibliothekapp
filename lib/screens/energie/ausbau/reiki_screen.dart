// Reiki and the laying on of hands: a guided session for yourself or somebody
// else, the origin and what studies found.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/reiki_bilder.dart';
import '../../../data/energie/reiki_daten.dart';
import '../../../services/energie/reiki_ablage.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../utils/wb_toast.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/spirit/stimmung_check.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_ambient.dart';
import '../../../widgets/wb/wb_tabs.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart';
import '../jahreslauf/jahreslauf_teile.dart';
import 'reiki_sitzung_screen.dart';

/// Steps of a session with the chosen settings.
List<SitzungsSchritt> reikiSchritte({
  required ReikiBereich bereich,
  required int minuten,
  required bool selbst,
}) =>
    [
      for (final p in reikiFuer(bereich))
        SitzungsSchritt(
          titel: p.name,
          text: selbst ? p.selbst : p.andere,
          sekunden: minuten * 60,
        ),
    ];

class ReikiScreen extends StatefulWidget {
  const ReikiScreen({super.key, this.reiter = 0});

  /// Opened tab, for previews.
  final int reiter;

  @override
  State<ReikiScreen> createState() => _ReikiScreenState();
}

class _ReikiScreenState extends State<ReikiScreen> {
  late int _reiter = widget.reiter;
  bool _selbst = true;
  ReikiBereich _bereich = ReikiBereich.ganz;
  int _minuten = 2;
  UebungsBilanz? _bilanz;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final alle = await UebungsProtokoll.reiki.alle();
    if (!mounted) return;
    setState(() => _bilanz = UebungsBilanz.aus(alle, DateTime.now()));
  }

  int? _vorher;

  Future<void> _fertig(int sekunden) async {
    final art = '${_selbst ? 'Für mich' : 'Für jemand anderen'}, '
        '${_bereich.label}';
    if (mounted) {
      await praxisAbschliessen(context,
          werkzeug: 'Reiki und Handauflegen',
          sekunden: sekunden,
          vorher: _vorher);
    }
    final ok = await UebungsProtokoll.reiki.merke(art, sekunden);
    if (!mounted) return;
    if (!ok && sekunden >= UebungsProtokoll.mindestSekunden) {
      WBToast.error(context, 'Deine Sitzung konnte nicht gespeichert werden.');
    }
    await _lade();
  }

  Future<void> _starte() async {
    _vorher = await frageStimmung(context, vorher: true);
    if (!mounted) return;
    final schritte =
        reikiSchritte(bereich: _bereich, minuten: _minuten, selbst: _selbst);
    unawaited(Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => GefuehrteSitzungScreen(
          titel: _selbst ? 'Reiki für dich' : 'Reiki für jemand anderen',
          schritte: schritte,
          klang: WBSound.bergsee,
          vorher: _selbst
              ? 'Setz dich oder leg dich bequem hin. Wärm deine Hände, indem '
                  'du sie aneinander reibst. Halte die Finger locker '
                  'geschlossen. Der Gong sagt dir, wann du wechselst.'
              : 'Der andere Mensch liegt bequem und bleibt angezogen. Frag, ob '
                  'du ihn berühren darfst und wo nicht. Du kannst die Hände '
                  'überall auch ein paar Zentimeter über dem Körper halten. '
                  'Der Gong sagt dir, wann du wechselst.',
          onFertig: _fertig,
          abschluss: SpiritForYou(
            meaning: _selbst
                ? 'Du hast dir Zeit genommen, in der du nur gespürt hast. '
                    'Ruhige Hände auf dem Körper machen den Atem oft von '
                    'selbst langsamer.'
                : 'Du hast einem Menschen ungeteilte Aufmerksamkeit '
                    'geschenkt. Das ist viel, egal wie man es erklärt.',
            today: _selbst
                ? 'Trink ein Glas Wasser und bleib noch zwei Minuten sitzen, '
                    'bevor du weitermachst.'
                : 'Frag den anderen, wo es angenehm war. Lass ihn langsam '
                    'aufstehen und gib ihm ein Glas Wasser.',
            question: 'An welcher Stelle hast du am meisten gespürt?',
            source: 'Reiki',
          ),
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: 'Reiki und Handauflegen',
          children: [
            const UebungsBild('energie/reiki/kopf.webp',
                label:
                    'Eine Liege mit einer Decke in einem stillen, hellen Raum.'),
            const SizedBox(height: 16),
            WBTabs(
              world: WBWorld.energie,
              labels: const ['Sitzung', 'Positionen', 'Herkunft', 'Studien'],
              selected: _reiter,
              onSelected: (i) => setState(() => _reiter = i),
            ),
            const SizedBox(height: 16),
            ...switch (_reiter) {
              0 => _sitzung(),
              1 => _positionen(),
              2 => _herkunft(),
              _ => _studien(),
            },
          ],
        ),
      );

  List<Widget> _sitzung() {
    final anzahl = reikiFuer(_bereich).length;
    final satz = _bilanz?.satz;
    return [
      const Text(
        'Du legst die Hände auf und bleibst still. In der Lehre des Reiki '
        'fließt dabei Lebenskraft durch die Hände. Du musst nichts glauben '
        'und nichts können.',
        style: jlText,
      ),
      const SizedBox(height: 18),
      UebungsWahl<bool>(
        frage: 'Für wen?',
        antworten: const {true: 'Für mich', false: 'Für jemand anderen'},
        gewaehlt: _selbst,
        onWahl: (v) => setState(() => _selbst = v),
      ),
      UebungsWahl<ReikiBereich>(
        frage: 'Welcher Bereich?',
        antworten: {for (final b in ReikiBereich.values) b: b.label},
        gewaehlt: _bereich,
        onWahl: (v) => setState(() => _bereich = v),
      ),
      UebungsWahl<int>(
        frage: 'Wie lange an jeder Stelle?',
        antworten: {
          for (final m in reikiMinuten) m: m == 1 ? '1 Minute' : '$m Minuten',
        },
        gewaehlt: _minuten,
        onWahl: (v) => setState(() => _minuten = v),
      ),
      Text('$anzahl Stellen, zusammen ${anzahl * _minuten} Minuten.',
          style: jlSub),
      const SizedBox(height: 12),
      UebungsKnopf('Sitzung öffnen', onTap: _starte),
      const SizedBox(height: 16),
      Text(
        satz ??
            'Nach deiner ersten Sitzung siehst du hier, wie oft du geübt '
                'hast.',
        style: jlSub,
      ),
      const SizedBox(height: 16),
      const JlKarte(children: [
        Text('Gut zu wissen', style: uebungFett),
        SizedBox(height: 6),
        Text(
          'Leg die Hände nie auf Wunden, frische Narben oder Entzündungen. '
          'Halte sie dort in der Luft. Handauflegen ersetzt keinen Arzt und '
          'keine Medikamente.',
          style: jlText,
        ),
      ]),
      const WissenTitel('Fünf Regeln für heute'),
      const Text(
        'Diese Sätze stammen aus Usuis Aufzeichnungen. Er stellte „Wenigstens '
        'heute“ davor.',
        style: jlText,
      ),
      const SizedBox(height: 8),
      for (final r in reikiRegeln)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(r, style: jlText),
        ),
      const QuelleLink(
          'Wikipedia: Reiki', 'https://de.wikipedia.org/wiki/Reiki'),
    ];
  }

  List<Widget> _positionen() => [
        const Text(
          'Zwölf Stellen vom Kopf bis zu den Füßen. Andere Schulen nehmen '
          'zusätzlich den Rücken dazu oder lassen einzelne Stellen weg.',
          style: jlText,
        ),
        const SizedBox(height: 12),
        for (final (i, p) in reikiPositionen.indexed)
          JlAufklappen('${i + 1}. ${p.name}', children: [
            const Text('Bei dir selbst', style: uebungFett),
            Text(p.selbst, style: jlText),
            const SizedBox(height: 10),
            const Text('Bei einem anderen Menschen', style: uebungFett),
            Text(p.andere, style: jlText),
          ]),
        const WissenTitel('Quelle'),
        QuelleLink(reikiPositionenQuelle.name, reikiPositionenQuelle.url),
      ];

  List<Widget> _herkunft() => [
        for (final k in reikiKapitel) ...[
          if (reikiBilder[k.bild] case final b?)
            AktenBildKarte(WBWorld.energie, b),
          JlAbschnitt(k.titel, k.text, quellen: k.quellen),
        ],
        const WissenTitel('Braucht man eine Einweihung?'),
        const Text(
          'Im Reiki heißt es: Ja. Eine Lehrerin oder ein Lehrer öffnet die '
          'Schülerin für die Kraft, erst danach fließt sie. Hände auflegen, '
          'ruhig werden und da sein kann jeder Mensch auch ohne Einweihung.',
          style: jlText,
        ),
        const QuelleLink(
            'Wikipedia: Reiki', 'https://de.wikipedia.org/wiki/Reiki'),
      ];

  List<Widget> _studien() => [
        for (final k in reikiStudien)
          JlAbschnitt(k.titel, k.text, quellen: k.quellen),
        const SizedBox(height: 18),
        const SpiritForYou(
          meaning: 'Als Behandlung einer Krankheit ist Reiki nicht belegt. Als '
              'ruhige Zeit mit freundlichen Händen kannst du es trotzdem '
              'schätzen.',
          today: 'Leg dir vor dem Einschlafen beide Hände auf den Bauch und '
              'zähl zehn Atemzüge.',
        ),
      ];
}
