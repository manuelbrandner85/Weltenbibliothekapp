// Safety check before the guided incense ritual. The ritual only opens when
// every point is confirmed.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/raeuchern_daten.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../jahreslauf/jahreslauf_teile.dart';
import 'reiki_sitzung_screen.dart';

List<SitzungsSchritt> raeucherSchritte(
        Absicht absicht, List<MischungsTeil> mischung) =>
    [
      for (final s in raeucherRitual(absicht, mischung))
        SitzungsSchritt(
          titel: s.titel,
          text: s.text,
          sekunden: s.sekunden,
          bild: s.datei,
          bildText: s.bildText,
        ),
    ];

class RaeucherRitualScreen extends StatefulWidget {
  const RaeucherRitualScreen({
    super.key,
    required this.absicht,
    required this.mischung,
  });
  final Absicht absicht;
  final List<MischungsTeil> mischung;

  @override
  State<RaeucherRitualScreen> createState() => _RaeucherRitualScreenState();
}

class _RaeucherRitualScreenState extends State<RaeucherRitualScreen> {
  final Set<int> _ok = {};

  void _oeffne() {
    unawaited(Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => GefuehrteSitzungScreen(
          titel: widget.absicht.label,
          schritte: raeucherSchritte(widget.absicht, widget.mischung),
          vorher: 'Der Gong sagt dir, wann der nächste Schritt kommt. Brauchst '
              'du länger, drück auf Pause. $raeucherMelder',
          abschluss: SpiritForYou(
            meaning: 'Du hast einem Wunsch einen Ort und einen Duft gegeben: '
                '${widget.absicht.satz}',
            today: 'Räum eine kleine Ecke im selben Raum auf. So bleibt etwas '
                'davon da, auch wenn der Duft verflogen ist.',
            question: 'Was hat sich im Raum verändert?',
            source: 'Räuchern',
          ),
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final alles = _ok.length == raeucherPruefung.length;
    final kohle = widget.mischung.any((m) => m.stoff.kohle);
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Bevor du räucherst',
      children: [
        Text(
          'Du brauchst: ${widget.mischung.map((m) => m.stoff.name).join(', ')}, '
          'eine Schale mit Sand, '
          '${kohle ? 'Räucherkohle, eine Zange' : 'ein Stövchen oder Streichhölzer'} '
          'und ein Glas Wasser in Reichweite.',
          style: jlText,
        ),
        const WissenTitel('Geh das kurz durch'),
        for (final (i, p) in raeucherPruefung.indexed)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: jlGold,
            checkColor: Colors.black,
            title: Text(p, style: jlText),
            value: _ok.contains(i),
            onChanged: (v) => setState(() {
              if (v ?? false) {
                _ok.add(i);
              } else {
                _ok.remove(i);
              }
            }),
          ),
        const SizedBox(height: 8),
        const Text(raeucherMelder, style: jlSub),
        const SizedBox(height: 16),
        UebungsKnopf('Ritual öffnen', onTap: alles ? _oeffne : null),
        if (!alles) ...[
          const SizedBox(height: 8),
          const Text(
            'Erst wenn alles angehakt ist, geht es los. Passt ein Punkt nicht, '
            'dann räucher heute nicht.',
            style: jlSub,
          ),
        ],
      ],
    );
  }
}
