// Qigong and Tai Chi: guided programmes of 5, 10 or 20 minutes, every
// exercise to learn one by one, days in a row and the origin.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/qigong_bilder.dart';
import '../../../data/energie/qigong_daten.dart';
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

SitzungsSchritt _schritt(QigongUebung u, int sekunden) {
  final b = qigongBilder[u.bild];
  return SitzungsSchritt(
    titel: u.name,
    text: [u.anleitung, if (u.achtung != null) u.achtung!].join(' '),
    sekunden: sekunden,
    bild: b?.datei,
    bildText: b?.text,
    bildSeiten: b == null ? 1 : b.hoehe / b.breite,
    ein: u.ein,
    aus: u.aus,
  );
}

/// All steps of a programme: arrive, move, feel.
List<SitzungsSchritt> qigongSchritte(QigongReihe reihe, int minuten) {
  final uebungen = qigongProgramm(reihe, minuten);
  return [
    const SitzungsSchritt(
      titel: 'Ankommen',
      text: 'Stell die Füße schulterbreit hin. Die Knie sind weich, der '
          'Rücken ist lang, die Schultern hängen. Atme ruhig in den Bauch.',
      sekunden: qigongStille,
      bild: 'energie/qigong/kopf.webp',
      bildText: 'Eine stille Wiese im Park bei Sonnenaufgang.',
    ),
    for (final u in uebungen)
      _schritt(u, qigongSekunden(u, minuten, uebungen.length)),
    const SitzungsSchritt(
      titel: 'Nachspüren',
      text: 'Leg beide Hände auf den Bauch. Bleib stehen und spür, was sich '
          'verändert hat.',
      sekunden: qigongStille,
      bild: 'energie/qigong/kopf.webp',
      bildText: 'Eine stille Wiese im Park bei Sonnenaufgang.',
    ),
  ];
}

class QigongScreen extends StatefulWidget {
  const QigongScreen({super.key, this.reiter = 0});

  /// Opened tab, for previews.
  final int reiter;

  @override
  State<QigongScreen> createState() => _QigongScreenState();
}

class _QigongScreenState extends State<QigongScreen> {
  late int _reiter = widget.reiter;
  QigongReihe _reihe = QigongReihe.brokate;
  int _minuten = 5;
  UebungsBilanz? _bilanz;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final alle = await UebungsProtokoll.qigong.alle();
    if (!mounted) return;
    setState(() => _bilanz = UebungsBilanz.aus(alle, DateTime.now()));
  }

  int? _vorher;

  Future<void> _fertig(String art, int sekunden) async {
    if (mounted) {
      await praxisAbschliessen(context,
          werkzeug: 'Qigong und Tai Chi', sekunden: sekunden, vorher: _vorher);
    }
    final ok = await UebungsProtokoll.qigong.merke(art, sekunden);
    if (!mounted) return;
    if (!ok && sekunden >= UebungsProtokoll.mindestSekunden) {
      WBToast.error(context, 'Deine Übung konnte nicht gespeichert werden.');
    }
    await _lade();
  }

  Future<void> _oeffne(String titel, List<SitzungsSchritt> schritte) async {
    _vorher = await frageStimmung(context, vorher: true);
    if (!mounted) return;
    unawaited(Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => GefuehrteSitzungScreen(
          titel: titel,
          schritte: schritte,
          klang: WBSound.wald,
          vorher: 'Zieh bequeme Kleidung und flache Schuhe an oder üb barfuß. '
              'Stell dich dorthin, wo du die Arme ausstrecken kannst. Mach '
              'alles langsam und ohne Kraft. Tut etwas weh oder wird dir '
              'schwindelig, hörst du auf.',
          onFertig: (s) => _fertig(titel, s),
          abschluss: const SpiritForYou(
            meaning: 'Du hast Atem und Bewegung zusammengebracht. Das zählt '
                'auch dann, wenn noch nicht jede Haltung sitzt.',
            today: 'Heb heute noch einmal beim Warten die Fersen und lass sie '
                'weich sinken.',
            question: 'Welche Bewegung hat dir am besten getan?',
            source: 'Qigong',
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
          title: 'Qigong und Tai Chi',
          children: [
            const UebungsBild('energie/qigong/kopf.webp',
                label: 'Eine stille Wiese im Park bei Sonnenaufgang.'),
            const SizedBox(height: 16),
            WBTabs(
              world: WBWorld.energie,
              labels: const ['Üben', 'Acht Brokate', 'Tai Chi', 'Wissen'],
              selected: _reiter,
              onSelected: (i) => setState(() => _reiter = i),
            ),
            const SizedBox(height: 16),
            ...switch (_reiter) {
              0 => _ueben(),
              1 => _lernen(
                  'Acht ruhige Bewegungen im Stehen. Lern zuerst zwei oder '
                  'drei, der Rest kommt von allein.',
                  achtBrokate),
              2 => _lernen(
                  'Acht Figuren aus der kurzen Form im Yang-Stil. Alles geht '
                  'fließend ineinander über.',
                  taichiFolge),
              _ => _wissen(),
            },
          ],
        ),
      );

  List<Widget> _ueben() {
    final schritte = qigongSchritte(_reihe, _minuten);
    final minuten = (sitzungsSekunden(schritte) / 60).round();
    final bilanz = _bilanz;
    return [
      const Text(
        'Stell dir dein Programm zusammen. Die Stimme sagt jede Bewegung an, '
        'der Text zeigt dir den Atem und die Runde.',
        style: jlText,
      ),
      const SizedBox(height: 18),
      UebungsWahl<QigongReihe>(
        frage: 'Was möchtest du üben?',
        antworten: {for (final r in QigongReihe.values) r: r.label},
        gewaehlt: _reihe,
        onWahl: (v) => setState(() => _reihe = v),
      ),
      UebungsWahl<int>(
        frage: 'Wie lange?',
        antworten: {for (final m in qigongMinuten) m: '$m Minuten'},
        gewaehlt: _minuten,
        onWahl: (v) => setState(() => _minuten = v),
      ),
      Text(
        '${schritte.length - 2} Übungen, etwa $minuten Minuten.',
        style: jlSub,
      ),
      const SizedBox(height: 12),
      UebungsKnopf(
        'Programm öffnen',
        onTap: () => _oeffne('${_reihe.label}, $_minuten Minuten', schritte),
      ),
      const SizedBox(height: 16),
      if (bilanz != null && bilanz.anzahl > 0)
        JlKarte(children: [
          if (bilanz.tageAmStueck > 1) ...[
            Text(
              '${bilanz.tageAmStueck} Tage am Stück',
              style: const TextStyle(
                  color: jlGold, fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
          ],
          Text(bilanz.satz!, style: jlText),
        ])
      else
        const Text(
          'Nach deiner ersten Übung siehst du hier, wie viele Tage am Stück '
          'du dabei bist.',
          style: jlSub,
        ),
      const SizedBox(height: 16),
      const JlKarte(children: [
        Text('Gut zu wissen', style: uebungFett),
        SizedBox(height: 6),
        Text(
          'Du kannst fast alles auch im Sitzen üben. In der Schwangerschaft, '
          'nach einer Operation oder mit einer Krankheit an Herz oder Gelenken '
          'fragst du vorher deinen Arzt.',
          style: jlText,
        ),
      ]),
    ];
  }

  List<Widget> _lernen(String einleitung, List<QigongUebung> uebungen) => [
        Text(einleitung, style: jlText),
        const SizedBox(height: 12),
        for (final (i, u) in uebungen.indexed)
          JlAufklappen('${i + 1}. ${u.name}', children: [
            if (qigongBilder[u.bild] case final b?)
              AktenBildKarte(WBWorld.energie, b),
            for (final (n, s) in u.schritte.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('${n + 1}. $s', style: jlText),
              ),
            const SizedBox(height: 6),
            Text('Atem: ${u.ein} Sekunden ein, ${u.aus} Sekunden aus.',
                style: jlSub),
            const SizedBox(height: 6),
            Text(u.lehre, style: jlText),
            if (u.achtung != null) ...[
              const SizedBox(height: 6),
              Text(u.achtung!, style: jlSub),
            ],
            const SizedBox(height: 12),
            UebungsKnopf(
              'Einzeln üben',
              icon: Icons.timer,
              onTap: () => _oeffne(u.name, [_schritt(u, (u.ein + u.aus) * 8)]),
            ),
          ]),
      ];

  List<Widget> _wissen() => [
        for (final k in qigongWissen) ...[
          if (qigongBilder[k.bild] case final b?)
            AktenBildKarte(WBWorld.energie, b),
          JlAbschnitt(k.titel, k.text, quellen: k.quellen),
        ],
        const WissenTitel('Und du?'),
        const Text(
          'Üb lieber jeden Tag fünf Minuten als einmal im Monat lange. '
          'Bleib bei einer Reihe, bis du sie ohne Bild kannst.',
          style: jlText,
        ),
      ];
}
