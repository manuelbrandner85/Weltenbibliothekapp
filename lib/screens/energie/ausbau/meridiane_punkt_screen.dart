// The page of one pressure point with the old chart of its meridian.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/meridiane_punkte.dart';
import '../../../data/energie/meridiane_tafeln.dart';
import '../../../data/energie/meridiane_uhr.dart';
import '../../../services/energie/meridiane_ablage.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../utils/wb_toast.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart';
import '../jahreslauf/jahreslauf_teile.dart';
import 'reiki_sitzung_screen.dart';

/// Steps for one point: one side after the other where it exists twice.
List<SitzungsSchritt> druckSchritte(DruckPunkt p) {
  final wo = [p.lage, if (p.mass != null) p.mass!].join(' ');
  final kraft = p.vorsicht == null
      ? 'Drück fest, aber ohne Schmerz, und mach kleine Kreise.'
      : '${p.vorsicht} Mach kleine Kreise.';
  SitzungsSchritt seite(String titel, String text) => SitzungsSchritt(
        titel: titel,
        text: text,
        sekunden: p.sekunden,
      );
  if (!p.doppelt) return [seite('${p.id}, ${p.name}', '$wo $kraft')];
  return [
    seite('${p.id}, erste Seite', '$wo $kraft'),
    seite('${p.id}, zweite Seite',
        'Such dieselbe Stelle auf der anderen Seite. Kreise genauso lang.'),
  ];
}

class DruckPunktScreen extends StatefulWidget {
  const DruckPunktScreen({super.key, required this.punkt});
  final DruckPunkt punkt;

  @override
  State<DruckPunktScreen> createState() => _DruckPunktScreenState();
}

class _DruckPunktScreenState extends State<DruckPunktScreen> {
  bool _gemerkt = false;
  bool _schwanger = false;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final ids = await MeridianeAblage.gemerkt();
    final schwanger = await MeridianeAblage.schwanger();
    if (!mounted) return;
    setState(() {
      _gemerkt = ids.contains(widget.punkt.id);
      _schwanger = schwanger;
    });
  }

  Future<void> _merke() async {
    final neu = !_gemerkt;
    final ids = await MeridianeAblage.gemerkt();
    if (neu) {
      ids.add(widget.punkt.id);
    } else {
      ids.remove(widget.punkt.id);
    }
    final ok = await MeridianeAblage.setGemerkt(ids);
    if (!mounted) return;
    if (ok) {
      setState(() => _gemerkt = neu);
    } else {
      WBToast.error(context, 'Der Punkt konnte nicht gemerkt werden.');
    }
  }

  void _druecke() {
    final p = widget.punkt;
    unawaited(Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => GefuehrteSitzungScreen(
          titel: '${p.id} drücken',
          schritte: druckSchritte(p),
          vorher: 'Setz dich bequem hin. ${p.lage}',
          abschluss: SpiritForYou(
            meaning: 'Du hast ${p.name} gedrückt. ${p.tradition}',
            today: 'Drück denselben Punkt später noch einmal. Einige Male am '
                'Tag sind in Ordnung, solange nichts wehtut.',
          ),
        ),
      ),
    ));
  }

  String get _dauer => switch (widget.punkt.sekunden) {
        <= 60 => 'Eine Minute',
        <= 120 => 'Zwei Minuten',
        _ => 'Zwei bis drei Minuten',
      };

  @override
  Widget build(BuildContext context) {
    final p = widget.punkt;
    final sperre = _schwanger && p.schwanger;
    return WBSubPage(
      world: WBWorld.energie,
      title: '${p.id}, ${p.name}',
      children: [
        WissenTitel(p.deutsch),
        const Text('Wo ist er?', style: uebungFett),
        Text(p.lage, style: jlText),
        if (p.mass != null) ...[
          const SizedBox(height: 10),
          const Text('Messen', style: uebungFett),
          Text(p.mass!, style: jlText),
        ],
        const SizedBox(height: 10),
        const Text('Wie lange?', style: uebungFett),
        Text(
          '$_dauer${p.doppelt ? ' auf jeder Seite' : ''}, mit kleinen '
          'Kreisen.',
          style: jlText,
        ),
        const SizedBox(height: 10),
        const Text('Was sagt die Lehre?', style: uebungFett),
        Text(p.tradition, style: jlText),
        if (p.vorsicht != null || p.schwanger) ...[
          const SizedBox(height: 14),
          JlKarte(children: [
            const Text('Vorsicht', style: uebungFett),
            const SizedBox(height: 4),
            if (p.schwanger)
              const Text('Nicht in der Schwangerschaft drücken.',
                  style: jlText),
            if (p.vorsicht != null) Text(p.vorsicht!, style: jlText),
          ]),
        ],
        const SizedBox(height: 18),
        UebungsKnopf(
          sperre ? 'In der Schwangerschaft gesperrt' : 'Mit Uhr drücken',
          icon: sperre ? Icons.warning_amber_rounded : Icons.timer,
          onTap: sperre ? null : _druecke,
        ),
        const SizedBox(height: 4),
        TextButton.icon(
          style: TextButton.styleFrom(
              foregroundColor: jlGold, minimumSize: const Size(0, 48)),
          onPressed: () => unawaited(_merke()),
          icon:
              Icon(_gemerkt ? Icons.favorite : Icons.favorite_border, size: 20),
          label: Text(_gemerkt ? 'Gemerkt' : 'Punkt merken'),
        ),
        if (meridianTafeln[meridianKuerzel(p.id)] case final tafel?) ...[
          const WissenTitel('Der ganze Meridian'),
          const Text(
            'So haben chinesische Meister ihn gezeichnet. Tipp auf das Bild, '
            'um es groß zu sehen.',
            style: jlText,
          ),
          const SizedBox(height: 10),
          AktenBildKarte(WBWorld.energie, tafel),
        ],
        const WissenTitel('Quelle'),
        QuelleLink('Lage und Zuordnung (englisch)', p.url),
      ],
    );
  }
}
