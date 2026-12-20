// The course of the year: the running Raunacht or the next start first, then
// all eight festivals with their dates.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/jahresfeste.dart';
import '../../../data/raunaechte.dart';
import '../../../services/jahreslauf.dart';
import '../../../services/raunacht_tagebuch.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'jahresfest_screen.dart';
import 'jahreslauf_teile.dart';
import 'raunacht_screen.dart';
import 'raunaechte_screen.dart';
import 'sternnamen_screen.dart';

String tageText(int tage) => switch (tage) {
      0 => 'heute',
      1 => 'morgen',
      _ => 'in $tage Tagen',
    };

/// One line for the start page: what comes next in the year.
String jahreslaufHinweis(DateTime jetzt, RaunachtZaehlung zaehlung) {
  if (raunachtJetzt(zaehlung, jetzt) != null) {
    return 'Die zwölf Nächte laufen gerade';
  }
  final t = kommendeFeste(jetzt).first;
  return '${t.fest.name} ${tageText(tageBis(jetzt, t.tag))}';
}

class JahreslaufScreen extends StatefulWidget {
  const JahreslaufScreen({super.key, this.jetzt});

  /// Only set by tests.
  final DateTime? jetzt;

  @override
  State<JahreslaufScreen> createState() => _JahreslaufScreenState();
}

class _JahreslaufScreenState extends State<JahreslaufScreen> {
  RaunachtZaehlung _zaehlung = RaunachtZaehlung.heiligabend;

  @override
  void initState() {
    super.initState();
    _lade();
  }

  Future<void> _lade() async {
    final z = await RaunachtTagebuch.zaehlung();
    if (mounted) setState(() => _zaehlung = z);
  }

  Future<void> _geh(Widget seite) async {
    await Navigator.push<void>(
        context, MaterialPageRoute<void>(builder: (_) => seite));
    await _lade();
  }

  @override
  Widget build(BuildContext context) {
    final jetzt = widget.jetzt ?? DateTime.now();
    final nacht = raunachtJetzt(_zaehlung, jetzt);
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Raunächte und Jahresfeste',
      children: [
        nacht == null ? _warten(jetzt) : _heute(nacht, jetzt),
        const SizedBox(height: 12),
        WBPanel(
          world: WBWorld.energie,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: Column(children: [
            WBLinkRow(
              accent: jlGold,
              link: WBTodayLink(
                icon: Icons.nights_stay_rounded,
                label: 'Alle zwölf Raunächte',
                sub: 'Bräuche, Fragen und dein Tagebuch',
                onTap: () => _geh(RaunaechteScreen(jetzt: widget.jetzt)),
              ),
            ),
            WBLinkRow(
              accent: jlGold,
              link: WBTodayLink(
                icon: Icons.public_rounded,
                label: 'Planetennamen und alte Sternkarten',
                sub: 'Woher die Namen und die Wochentage kommen',
                onTap: () => _geh(const SternnamenScreen()),
              ),
            ),
          ]),
        ),
        const WissenTitel('Die acht Feste im Jahr'),
        for (final t in kommendeFeste(jetzt))
          JlBildZeile(
            bild: t.fest.bild,
            titel: t.fest.name,
            text: '${tagText(t.tag)} ${t.tag.year}, '
                '${tageText(tageBis(jetzt, t.tag))}. ${t.fest.kurz}',
            onTap: () => _geh(JahresfestScreen(fest: t.fest, tag: t.tag)),
          ),
        const JlAbschnitt(
          'Wie alt ist dieser Kreis?',
          jahreskreisGeschichte,
          quellen: jahreskreisQuellen,
        ),
      ],
    );
  }

  Widget _heute(Raunacht n, DateTime jetzt) => JlKarte(
        onTap: () =>
            _geh(RaunachtScreen(nacht: n, saison: raunachtJahr(jetzt))),
        children: [
          Text('Jetzt ist die ${n.nummer}. Raunacht',
              style: jlSub.copyWith(color: jlGold)),
          const SizedBox(height: 4),
          Text(n.nacht.name,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(n.monat.gedanke, style: jlText),
          const SizedBox(height: 8),
          Text('Vom ${nachtText(n)}. Steht für den Monat ${n.monat.monat}.',
              style: jlSub),
        ],
      );

  Widget _warten(DateTime jetzt) {
    var saison = raunaechte(_zaehlung, raunachtJahr(jetzt));
    if (tageBis(jetzt, saison.first.abend) < 0) {
      saison = raunaechte(_zaehlung, raunachtJahr(jetzt) + 1);
    }
    final erste = saison.first;
    return JlKarte(
      onTap: () => _geh(RaunaechteScreen(jetzt: widget.jetzt)),
      children: [
        Text('Die Raunächte beginnen ${tageText(tageBis(jetzt, erste.abend))}',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Text('Die erste Nacht ist die vom ${nachtText(erste)}.', style: jlText),
      ],
    );
  }
}
