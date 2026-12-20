// Known places from above: an older edition of the world map over today's.

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/akten_katalog.dart';
import '../../../data/verborgen/darknet_akten.dart';
import '../../../data/verborgen/orte_oben.dart';
import '../../../widgets/verborgen/schieber_vergleich.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart' show AktenThemaScreen;
import 'fall_screen.dart';

class OrteObenScreen extends StatelessWidget {
  const OrteObenScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.materie,
        title: 'Geheime Orte von oben',
        children: [
          const Text(
              'Alle diese Orte sind öffentlich bekannt. Schieb die Linie und '
              'vergleiche früher mit heute.',
              style: verborgenText),
          const SizedBox(height: 8),
          for (final o in orteVonOben)
            VerborgenZeile(
              titel: o.titel,
              satz: o.land,
              onTap: () => verborgenGeh(context, OrtObenScreen(o)),
            ),
        ],
      );
}

class OrtObenScreen extends StatefulWidget {
  const OrtObenScreen(this.ort, {super.key});
  final OrtVonOben ort;

  @override
  State<OrtObenScreen> createState() => _OrtObenScreenState();
}

class _OrtObenScreenState extends State<OrtObenScreen> {
  late WaybackStand _alt = widget.ort.staende.first;

  /// Both maps stay at the same place; only the line moves.
  Widget _karte(WaybackStand s) => FlutterMap(
        key: ValueKey(s.ausgabe),
        options: MapOptions(
          initialCenter: LatLng(widget.ort.breite, widget.ort.laenge),
          initialZoom: widget.ort.zoom,
          backgroundColor: const Color(0xFF15161A),
          interactionOptions:
              const InteractionOptions(flags: InteractiveFlag.none),
        ),
        children: [
          TileLayer(
            urlTemplate: waybackKachel(s.ausgabe),
            userAgentPackageName: 'com.weltenbibliothek.app',
            maxNativeZoom: 17,
            maxZoom: 18,
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final o = widget.ort;
    final akte = [
      for (final b in alleAktenBereiche)
        for (final t in b.themen)
          if (t.id == o.akte) t,
    ].firstOrNull;
    final fall = darknetAkten.where((f) => f.id == o.fall).firstOrNull;
    return WBSubPage(
      world: WBWorld.materie,
      title: o.titel,
      children: [
        Text(o.land, style: verborgenSub),
        const SizedBox(height: 6),
        Text(o.text, style: verborgenText),
        const SizedBox(height: 14),
        SchieberVergleich(
          oben: _karte(_alt),
          unten: _karte(waybackHeute),
          links: 'Ausgabe ${_alt.jahr}',
          rechts: 'Ausgabe ${waybackHeute.jahr}',
          verhaeltnis: 0.95,
          beschreibung: 'Luftbild von ${o.titel}: links die Ausgabe '
              '${_alt.jahr}, rechts die Ausgabe ${waybackHeute.jahr}.',
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 4, children: [
          for (final s in o.staende)
            ChoiceChip(
              label: Text('${s.jahr}'),
              selected: s.ausgabe == _alt.ausgabe,
              onSelected: (_) => setState(() => _alt = s),
            ),
        ]),
        const SizedBox(height: 12),
        Text(o.sehen, style: verborgenText),
        const SizedBox(height: 8),
        const Text(
            'Das Jahr nennt die Ausgabe der Karte. Das Foto selbst kann älter '
            'sein.',
            style: verborgenSub),
        if (akte != null)
          VerborgenZeile(
            titel: 'Die Akte dazu',
            satz: akte.titel,
            onTap: () => verborgenGeh(context,
                AktenThemaScreen(world: WBWorld.materie, thema: akte)),
          ),
        if (fall != null)
          VerborgenZeile(
            titel: 'Die Akte dazu',
            satz: fall.titel,
            onTap: () =>
                verborgenGeh(context, VerborgenFallScreen(fall: fall)),
          ),
        const SizedBox(height: 8),
        QuelleLink(o.quelle.name, o.quelle.url),
        const QuelleLink(waybackHerkunft, waybackSeite),
      ],
    );
  }
}
