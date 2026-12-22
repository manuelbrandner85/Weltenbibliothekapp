// Meridians and pressure points: tappable body pictures, guided pressing, the
// organ clock and what is known about it.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/meridiane_punkte.dart';
import '../../../data/energie/meridiane_tafeln.dart';
import '../../../data/energie/meridiane_uhr.dart';
import '../../../data/heilkunde/traditionen.dart';
import '../../../services/energie/meridiane_ablage.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../utils/wb_toast.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/spirit/stimmung_check.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_tabs.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart';
import '../../ursprung/heilkunde/wissen_screens.dart';
import '../jahreslauf/jahreslauf_teile.dart';
import 'meridiane_punkt_screen.dart';
import 'reiki_sitzung_screen.dart';

class MeridianeScreen extends StatefulWidget {
  const MeridianeScreen({super.key, this.reiter = 0, this.jetzt});

  /// Opened tab and time, for previews.
  final int reiter;
  final DateTime? jetzt;

  @override
  State<MeridianeScreen> createState() => _MeridianeScreenState();
}

class _MeridianeScreenState extends State<MeridianeScreen> {
  late int _reiter = widget.reiter;
  MeridianAnsicht _ansicht = MeridianAnsicht.vorne;
  Set<String> _gemerkt = {};
  bool _schwanger = false;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final gemerkt = await MeridianeAblage.gemerkt();
    final schwanger = await MeridianeAblage.schwanger();
    if (!mounted) return;
    setState(() {
      _gemerkt = gemerkt;
      _schwanger = schwanger;
    });
  }

  bool _gesperrt(DruckPunkt p) => _schwanger && p.schwanger;

  Future<void> _setzeSchwanger(bool wert) async {
    setState(() => _schwanger = wert);
    final ok = await MeridianeAblage.setSchwanger(wert);
    if (!ok && mounted) {
      WBToast.error(context, 'Das konnte nicht gespeichert werden.');
    }
  }

  Future<void> _oeffne(DruckPunkt p) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => DruckPunktScreen(punkt: p)),
    );
    await _lade();
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: 'Meridiane und Druckpunkte',
          children: [
            WBTabs(
              world: WBWorld.energie,
              labels: const ['Punkte', 'Abfolgen', 'Organuhr', 'Wissen'],
              selected: _reiter,
              onSelected: (i) => setState(() => _reiter = i),
            ),
            const SizedBox(height: 16),
            ...switch (_reiter) {
              0 => _punkte(),
              1 => _folgen(),
              2 => _uhr(),
              _ => _wissen(),
            },
          ],
        ),
      );

  Widget _schalter() => SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Ich bin schwanger', style: jlText),
        subtitle: const Text('Sperrt die Punkte, die du dann weglassen sollst.',
            style: jlSub),
        value: _schwanger,
        onChanged: (v) => unawaited(_setzeSchwanger(v)),
      );

  List<Widget> _punkte() {
    final hier = punkteAuf(_ansicht);
    return [
      const Text(
        'Wähl eine Stelle am Körper. Jeder Punkt hat eine genaue Beschreibung '
        'und ein Maß mit den Fingern.',
        style: jlText,
      ),
      const SizedBox(height: 12),
      UebungsWahl<MeridianAnsicht>(
        frage: 'Wo am Körper?',
        antworten: {for (final a in MeridianAnsicht.values) a: a.label},
        gewaehlt: _ansicht,
        onWahl: (a) => setState(() => _ansicht = a),
      ),
      for (final p in hier) _zeile(p),
      _schalter(),
      if (_gemerkt.isNotEmpty) ...[
        const WissenTitel('Deine gemerkten Punkte'),
        for (final p in druckPunkte)
          if (_gemerkt.contains(p.id)) _zeile(p),
      ],
      const WissenTitel('So drückst du'),
      for (final (i, s) in druckAnleitung.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text('${i + 1}. $s', style: jlText),
        ),
      const SizedBox(height: 8),
      const JlKarte(children: [
        Text('Wann nicht?', style: uebungFett),
        SizedBox(height: 6),
        Text(druckVerbote, style: jlText),
      ]),
      const WissenTitel('Messen mit den Fingern'),
      const Text(
        'Dein Daumen ist an der breitesten Stelle ein Cun breit. Zeige- und '
        'Mittelfinger zusammen sind eineinhalb Cun, vier Finger sind drei Cun. '
        'Nimm immer die Finger des Menschen, der gedrückt wird.',
        style: jlText,
      ),
      for (final q in druckQuellen) QuelleLink(q.name, q.url),
    ];
  }

  Widget _zeile(DruckPunkt p) => WBLinkRow(
        accent: jlGold,
        link: WBTodayLink(
          icon: _gesperrt(p) ? Icons.warning_amber_rounded : Icons.touch_app,
          label: '${p.id}, ${p.name}',
          sub: _gesperrt(p) ? 'Nicht in der Schwangerschaft' : p.deutsch,
          onTap: () => unawaited(_oeffne(p)),
        ),
      );

  Future<void> _starteFolge(DruckFolge f) async {
    final punkte = [
      for (final id in f.punkte) druckPunkte.firstWhere((p) => p.id == id),
    ].where((p) => !_gesperrt(p)).toList();
    if (punkte.isEmpty) {
      WBToast.info(
          context, 'In dieser Abfolge bleibt gerade kein Punkt übrig.');
      return;
    }
    final vorher = await frageStimmung(context, vorher: true);
    if (!mounted) return;
    unawaited(Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => GefuehrteSitzungScreen(
          titel: f.name,
          onFertig: (sekunden) => praxisAbschliessen(context,
              werkzeug: 'Meridiane und Druckpunkte',
              sekunden: sekunden,
              vorher: vorher),
          schritte: [for (final p in punkte) ...druckSchritte(p)],
          vorher: 'Diese Punkte kommen der Reihe nach: '
              '${punkte.map((p) => p.id).join(', ')}. Drück nie so fest, dass '
              'es wehtut. $druckVerbote',
          abschluss: SpiritForYou(
            meaning: 'Du hast deinem Körper ein paar ruhige Minuten gegeben. '
                'Achte auf das, was sich jetzt anders anfühlt.',
            today: f.heute,
          ),
        ),
      ),
    ));
  }

  List<Widget> _folgen() => [
        const Text(
          'Fertige Abfolgen mit Uhr und Ansage. Wir haben sie aus Punkten '
          'zusammengestellt, die in der Lehre dafür genannt werden.',
          style: jlText,
        ),
        const SizedBox(height: 8),
        for (final f in druckFolgen)
          WBLinkRow(
            accent: jlGold,
            link: WBTodayLink(
              icon: Icons.timer,
              label: f.name,
              sub: '${f.wofuer}. ${f.punkte.join(', ')}',
              onTap: () => _starteFolge(f),
            ),
          ),
        _schalter(),
      ];

  List<Widget> _uhr() {
    final jetzt = widget.jetzt ?? DateTime.now();
    final m = meridianUm(jetzt.hour);
    return [
      const Text(
        'In der chinesischen Lehre hat jeder Meridian zwei Stunden am Tag, in '
        'denen er besonders stark ist.',
        style: jlText,
      ),
      const SizedBox(height: 12),
      JlKarte(children: [
        const Text('Jetzt', style: jlSub),
        Text(m.name,
            style: const TextStyle(
                color: jlGold, fontSize: 20, fontWeight: FontWeight.w600)),
        Text(m.zeit, style: jlSub),
        const SizedBox(height: 8),
        Text(m.lehre, style: jlText),
      ]),
      const SizedBox(height: 12),
      for (final x in meridiane)
        JlAufklappen('${x.zeit}: ${x.name}', children: [
          Text(x.lehre, style: jlText),
          const SizedBox(height: 6),
          Text(x.verlauf, style: jlText),
          const SizedBox(height: 6),
          Text('Element ${x.element}, ${x.yin ? 'Yin' : 'Yang'}', style: jlSub),
          const SizedBox(height: 6),
          Text(x.tipp, style: jlText),
          const SizedBox(height: 10),
          AktenBildKarte(WBWorld.energie, meridianTafeln[x.kuerzel]!),
          for (final p in druckPunkte)
            if (meridianKuerzel(p.id) == x.kuerzel) _zeile(p),
        ]),
      const SizedBox(height: 12),
      SpiritForYou(
        meaning: 'Nach der Organuhr ist jetzt die Zeit für „${m.name}“. Nimm '
            'es als Erinnerung, einmal in dich hineinzuhören.',
        today: m.tipp,
      ),
      const QuelleLink(
          'Wikipedia: Organuhr', 'https://de.wikipedia.org/wiki/Organuhr'),
    ];
  }

  List<Widget> _wissen() {
    final china = heiltraditionen.where((t) => t.id == 'china').firstOrNull;
    return [
      for (final a in meridianWissen)
        JlAbschnitt(a.titel, a.text, quellen: a.quellen),
      if (china != null) ...[
        const WissenTitel('Weiterlesen'),
        WBLinkRow(
          accent: jlGold,
          link: WBTodayLink(
            icon: Icons.menu_book,
            label: 'Chinesische Heilkunde',
            sub: 'Im Ursprung, mit Bildern und Quellen',
            onTap: () => unawaited(Navigator.push<void>(
              context,
              MaterialPageRoute(
                  builder: (_) => TraditionScreen(tradition: china)),
            )),
          ),
        ),
      ],
    ];
  }
}
