// One resin, wood or herb.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/akten_modell.dart';
import '../../../data/energie/raeuchern_bilder.dart';
import '../../../data/energie/raeuchern_daten.dart';
import '../../../data/heilkunde/heilkunde_modell.dart';
import '../../../data/heilkunde/pflanzen.dart';
import '../../../services/energie/raeuchern_ablage.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../utils/wb_toast.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart';
import '../../ursprung/heilkunde/pflanzen_screen.dart';
import '../jahreslauf/jahreslauf_teile.dart';
import 'reiki_sitzung_screen.dart';

HeilPflanze? raeucherPflanze(RaeucherStoff s) =>
    heilPflanzen.where((p) => p.id == s.pflanze).firstOrNull;

/// Own photo, or the one of the healing plant.
AktenBild? raeucherBild(RaeucherStoff s) =>
    raeuchernBilder[s.id] ?? raeucherPflanze(s)?.bild;

class RaeucherStoffScreen extends StatefulWidget {
  const RaeucherStoffScreen({super.key, required this.stoff});
  final RaeucherStoff stoff;

  @override
  State<RaeucherStoffScreen> createState() => _RaeucherStoffScreenState();
}

class _RaeucherStoffScreenState extends State<RaeucherStoffScreen> {
  bool _da = false;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final vorrat = await RaeuchernAblage.vorrat();
    if (mounted) setState(() => _da = vorrat.contains(widget.stoff.id));
  }

  Future<void> _setze(bool da) async {
    setState(() => _da = da);
    final vorrat = await RaeuchernAblage.vorrat();
    if (da) {
      vorrat.add(widget.stoff.id);
    } else {
      vorrat.remove(widget.stoff.id);
    }
    final ok = await RaeuchernAblage.setVorrat(vorrat);
    if (!ok && mounted) {
      WBToast.error(context, 'Das konnte nicht gespeichert werden.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.stoff;
    final bild = raeucherBild(s);
    final pflanze = raeucherPflanze(s);
    return WBSubPage(
      world: WBWorld.energie,
      title: s.name,
      children: [
        if (bild != null) AktenBildKarte(WBWorld.energie, bild),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Habe ich zu Hause', style: jlText),
          value: _da,
          onChanged: (v) => unawaited(_setze(v)),
        ),
        const WissenTitel('Duft'),
        Text(s.duft, style: jlText),
        const WissenTitel('Was erzählt wird'),
        Text(s.lehre, style: jlText),
        const WissenTitel('Wann du es nimmst'),
        Text(s.wann, style: jlText),
        const SizedBox(height: 8),
        Text('Passt zu: ${s.fuer.map((a) => a.label).join(', ')}.',
            style: jlSub),
        const WissenTitel('So räucherst du es'),
        Text(
          s.kohle
              ? 'Leg ein Stück, so groß wie eine Linse, auf glühende '
                  'Räucherkohle. Ohne Kohle schmilzt das Harz nur.'
              : s.art == RaeucherArt.holz
                  ? 'Nimm kleine Späne oder Pulver. Leg sie auf ein '
                      'Räucherstövchen oder auf glühende Kohle.'
                  : 'Zerreib es trocken. Leg eine Prise auf ein '
                      'Räucherstövchen, in eine Schale mit Sand oder auf '
                      'glühende Kohle.',
          style: jlText,
        ),
        if (s.achtung != null) ...[
          const SizedBox(height: 14),
          JlKarte(children: [
            const Text('Achtung', style: uebungFett),
            const SizedBox(height: 4),
            Text(s.achtung!, style: jlText),
          ]),
        ],
        if (pflanze != null) ...[
          const SizedBox(height: 14),
          WBLinkRow(
            accent: jlGold,
            link: WBTodayLink(
              icon: Icons.spa,
              label: '${pflanze.name} als Heilpflanze',
              sub: 'Erkennen, sammeln und anwenden',
              onTap: () => unawaited(Navigator.push<void>(
                context,
                MaterialPageRoute(
                    builder: (_) => PflanzeScreen(pflanze: pflanze)),
              )),
            ),
          ),
        ],
        const WissenTitel('Quellen'),
        for (final q in s.quellen) QuelleLink(q.name, q.url),
      ],
    );
  }
}
