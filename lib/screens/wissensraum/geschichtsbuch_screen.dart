// Weltenbibliothek 7.0, item 33 "Lebendiges Geschichtsbuch".
//
//   GeschichtsbuchScreen   the chapters: the ages of mankind in order
//   KapitelScreen          one age: its stations with real dates and the
//                          original picture of each (with its credit); the
//                          entries of the Ursprung timeline that fall into
//                          the age are shown and linked, not repeated
//
// Data: lib/data/wissensraum/epochen.dart, lib/data/ursprung/zeitleiste.dart.
// Pictures: OriginalBildService (Wikipedia title picture + Commons credits).

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/ursprung/zeitleiste.dart';
import '../../data/ursprung/zeitleiste_modell.dart';
import '../../data/wissensraum/epochen.dart';
import '../../services/wissensraum/original_bild.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart' show oeffneQuelle;
import '../ursprung/ursprung_timeline_screen.dart';
import 'archiv_menschheit_screen.dart';
import 'wr_stil.dart';

/// Timeline entries (Ursprung) inside an age; the topic pages at the end
/// of the timeline (year 9000 and later) are not stations.
List<ZeitEintrag> zeitleisteIn(Epoche e) => [
      for (final z in zeitleiste)
        if (z.jahr < 9000 && e.enthaelt(z.jahr)) z,
    ];

/// One line of the chapter: an own station or a timeline entry.
class KapitelZeile {
  KapitelZeile.station(Station this.station)
      : eintrag = null,
        jahr = station.jahr.toDouble();
  KapitelZeile.eintrag(ZeitEintrag this.eintrag)
      : station = null,
        jahr = eintrag.jahr;
  final Station? station;
  final ZeitEintrag? eintrag;
  final double jahr;
}

/// Everything of one age in the order of time.
List<KapitelZeile> kapitelZeilen(Epoche e) => [
      for (final s in e.stationen) KapitelZeile.station(s),
      for (final z in zeitleisteIn(e)) KapitelZeile.eintrag(z),
    ]..sort((a, b) => a.jahr.compareTo(b.jahr));

class GeschichtsbuchScreen extends StatelessWidget {
  const GeschichtsbuchScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: 'Geschichtsbuch',
        children: [
          const WrKopf(
            foto: 'assets/images/tools/ursprung_zeitleiste.webp',
            text: 'Die Geschichte der Menschheit in neun Kapiteln, vom '
                'Urknall bis heute. Jede Station hat ihr Datum und, wo es '
                'eines gibt, ein echtes Originalbild mit Herkunft.',
          ),
          for (var i = 0; i < epochen.length; i++)
            WrKarte(
              welt: 'ursprung',
              onTap: () => wrOeffne<void>(context, KapitelScreen(index: i)),
              child: Row(children: [
                SizedBox(
                  width: 34,
                  child: Text('${i + 1}',
                      style: TextStyle(
                          color: wrHell('ursprung'),
                          fontSize: 22,
                          fontWeight: FontWeight.w300)),
                ),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(epochen[i].titel, style: wrTitel),
                        const SizedBox(height: 2),
                        Text(
                          '${epochen[i].zeitraum} · '
                          '${kapitelZeilen(epochen[i]).length} Stationen',
                          style: wrLeise,
                        ),
                      ]),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white38),
              ]),
            ),
        ],
      );
}

class KapitelScreen extends StatelessWidget {
  const KapitelScreen({super.key, required this.index, this.bilder});

  final int index;

  /// Source of the pictures; the free web by default (tests replace it).
  final Future<OriginalBild?> Function(String artikel)? bilder;

  @override
  Widget build(BuildContext context) {
    final e = epochen[index];
    final zeilen = kapitelZeilen(e);
    final bild = bilder ?? OriginalBildService.instance.bildZuArtikel;
    return WBSubPage(
      world: WBWorld.ursprung,
      title: 'Kapitel ${index + 1}',
      children: [
        WrKopf(foto: e.foto, text: e.einleitung, hoehe: 150),
        Text(e.titel,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w600)),
        Text(e.zeitraum, style: wrLeise),
        const SizedBox(height: 16),
        for (final z in zeilen)
          if (z.station != null)
            _StationKarte(station: z.station!, bild: bild)
          else
            _EintragKarte(eintrag: z.eintrag!),
        const SizedBox(height: 8),
        WrWeiter(
          icon: Icons.museum,
          text: 'Archiv dieser Zeit: Bilder, Schriften, Bücher',
          onTap: () =>
              wrOeffne<void>(context, ArchivMenschheitScreen(epocheId: e.id)),
        ),
        Row(children: [
          if (index > 0)
            Expanded(
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                        builder: (_) =>
                            KapitelScreen(index: index - 1, bilder: bilder))),
                icon: const Icon(Icons.arrow_back_rounded),
                label: Text(epochen[index - 1].titel,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
          if (index < epochen.length - 1)
            Expanded(
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                        builder: (_) =>
                            KapitelScreen(index: index + 1, bilder: bilder))),
                icon: const Icon(Icons.arrow_forward_rounded),
                label: Text(epochen[index + 1].titel,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
        ]),
      ],
    );
  }
}

class _Zeitpunkt extends StatelessWidget {
  const _Zeitpunkt(this.wann);
  final String wann;

  @override
  Widget build(BuildContext context) => Text(wann.toUpperCase(),
      style: TextStyle(
          color: wrHell('ursprung'),
          fontSize: 12.5,
          letterSpacing: 1.1,
          fontWeight: FontWeight.w600));
}

class _StationKarte extends StatelessWidget {
  const _StationKarte({required this.station, required this.bild});
  final Station station;
  final Future<OriginalBild?> Function(String artikel) bild;

  @override
  Widget build(BuildContext context) => WrKarte(
        welt: 'ursprung',
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Zeitpunkt(station.wann),
          const SizedBox(height: 4),
          Text(station.titel, style: wrTitel),
          const SizedBox(height: 6),
          Text(station.text, style: wrText),
          const SizedBox(height: 10),
          OriginalBildAnsicht(laden: () => bild(station.artikel)),
          TextButton.icon(
            onPressed: () => oeffneQuelle(context,
                'https://de.wikipedia.org/wiki/${Uri.encodeComponent(station.artikel.replaceAll(' ', '_'))}'),
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            label: Text('Mehr bei Wikipedia: ${station.artikel}',
                maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ]),
      );
}

class _EintragKarte extends StatelessWidget {
  const _EintragKarte({required this.eintrag});
  final ZeitEintrag eintrag;

  @override
  Widget build(BuildContext context) => WrKarte(
        welt: 'ursprung',
        onTap: () =>
            wrOeffne<void>(context, UrsprungTimelineScreen(slug: eintrag.id)),
        child: Row(children: [
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _Zeitpunkt(eintrag.wann),
              const SizedBox(height: 4),
              Text(eintrag.titel, style: wrTitel),
              const SizedBox(height: 4),
              Text(eintrag.kurz, style: wrText),
              const SizedBox(height: 4),
              const Text('Aus der Zeitleiste der Welt Ursprung',
                  style: wrLeise),
            ]),
          ),
          const Icon(Icons.chevron_right_rounded, color: Colors.white38),
        ]),
      );
}

/// An original picture with its credit line; nothing when there is none.
class OriginalBildAnsicht extends StatefulWidget {
  const OriginalBildAnsicht({super.key, required this.laden, this.hoehe = 220});
  final Future<OriginalBild?> Function() laden;
  final double hoehe;

  @override
  State<OriginalBildAnsicht> createState() => _OriginalBildAnsichtState();
}

class _OriginalBildAnsichtState extends State<OriginalBildAnsicht> {
  late final Future<OriginalBild?> _bild = widget.laden();

  @override
  Widget build(BuildContext context) => FutureBuilder<OriginalBild?>(
        future: _bild,
        builder: (context, s) {
          final b = s.data;
          if (s.connectionState != ConnectionState.done) {
            return Container(
              height: widget.hoehe,
              decoration: BoxDecoration(
                color: const Color(0xFF101114),
                borderRadius: BorderRadius.circular(10),
              ),
            );
          }
          if (b == null) return const SizedBox.shrink();
          return OriginalBildMitNachweis(bild: b, hoehe: widget.hoehe);
        },
      );
}

class OriginalBildMitNachweis extends StatelessWidget {
  const OriginalBildMitNachweis(
      {super.key, required this.bild, this.hoehe = 220});
  final OriginalBild bild;
  final double hoehe;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: ColoredBox(
              color: const Color(0xFF101114),
              child: Image.network(
                bild.bild,
                height: hoehe,
                width: double.infinity,
                fit: BoxFit.contain,
                semanticLabel: bild.titel,
                errorBuilder: (_, __, ___) => SizedBox(
                  height: 60,
                  child: Center(
                    child: Text('Bild gerade nicht erreichbar', style: wrLeise),
                  ),
                ),
              ),
            ),
          ),
          InkWell(
            onTap: () => oeffneQuelle(context, bild.seite),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(bild.nachweis,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12.5,
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.white24)),
            ),
          ),
        ],
      );
}
