// The Epstein room of the Tresor: timeline, map of the flights, flows of
// money, trials and the most noted messages in German. The door to the whole
// archive is on top.

import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_archiv.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../data/tresor/tresor_raum.dart';
import '../../../services/tresor_service.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_satellite_map.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'tresor_archiv_screen.dart';
import 'tresor_bausteine.dart';
import 'tresor_raum.dart';
import 'tresor_screen.dart';

class TresorEpsteinScreen extends StatefulWidget {
  const TresorEpsteinScreen(
      {super.key,
      this.zeilen,
      this.service,
      this.teil = 'zeit',
      this.akten = const [],
      this.kacheln = true});

  /// Fixed rows for preview pictures.
  final List<TresorRaumZeile>? zeilen;
  final TresorService? service;
  final String teil;

  /// The files of this case, as in every other room.
  final List<TresorAkte> akten;

  /// False in preview pictures, which must not load from the net.
  final bool kacheln;

  @override
  State<TresorEpsteinScreen> createState() => _TresorEpsteinState();
}

class _TresorEpsteinState extends State<TresorEpsteinScreen> {
  late List<TresorRaumZeile>? _zeilen = widget.zeilen;
  late String _teil = widget.teil;
  String? _fehler;

  @override
  void initState() {
    super.initState();
    if (_zeilen == null) unawaited(_laden());
  }

  Future<void> _laden() async {
    setState(() => _fehler = null);
    try {
      final z =
          await (widget.service ?? TresorService.instance).raum('epstein');
      if (mounted) setState(() => _zeilen = z);
    } on TresorFehler catch (e) {
      if (mounted) setState(() => _fehler = e.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final alle = _zeilen;
    final zeilen = [
      for (final z in alle ?? const <TresorRaumZeile>[])
        if (z.teil == _teil) z
    ];
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Der Fall Epstein',
      grund: tresorGrund,
      children: [
        const TresorRaumKarte(
            rubrik: 'Jeffrey Epstein',
            raum: 'epstein',
            satz: 'Was belegt ist, mit Quelle zu jedem Punkt'),
        const SizedBox(height: 14),
        TresorWerkzeug(Icons.mail_rounded, 'Das ganze Archiv öffnen',
            'Alle E-Mails, Fotos, Dokumente und Flüge auf Deutsch',
            onTap: () => verborgenGeh(context, const TresorArchivScreen())),
        const SizedBox(height: 12),
        const Text(
            'Wer hier genannt wird, ist damit nicht beschuldigt. Betroffene '
            'nennen wir nie beim Namen.',
            style: verborgenSub),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 4, children: [
          for (final t in tresorRaumTeile.entries)
            ChoiceChip(
              label: Text(t.value),
              selected: t.key == _teil,
              onSelected: (_) => setState(() => _teil = t.key),
            ),
          if (widget.akten.isNotEmpty)
            ChoiceChip(
              label: Text('Akten (${widget.akten.length})'),
              selected: _teil == 'akten',
              onSelected: (_) => setState(() => _teil = 'akten'),
            ),
        ]),
        const SizedBox(height: 14),
        if (_teil == 'akten')
          for (final e in widget.akten)
            TresorAkteZeile(e,
                onTap: () => verborgenGeh(
                    context, TresorAkteScreen(e, service: widget.service)))
        else if (_fehler != null) ...[
          Text(_fehler!, style: verborgenText),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
                onPressed: () => unawaited(_laden()),
                child: const Text('Noch einmal versuchen')),
          ),
        ] else if (alle == null)
          tresorLaden
        else if (zeilen.isEmpty)
          const Text('Hier ist noch nichts eingetragen.', style: verborgenText)
        else
          ...switch (_teil) {
            'flug' => _fluege(zeilen),
            'geld' => _geld(zeilen),
            'prozess' => [for (final z in zeilen) _prozess(z)],
            'mail' => [for (final z in zeilen) _mail(z)],
            _ => [
                for (var i = 0; i < zeilen.length; i++)
                  _punkt(zeilen[i], i == zeilen.length - 1)
              ],
          },
      ],
    );
  }

  Widget _quelle(TresorRaumZeile z) => InkWell(
        onTap: () => unawaited(oeffneQuelle(context, z.quelleUrl)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(children: [
            const Icon(Icons.open_in_new, size: 15, color: verborgenGold),
            const SizedBox(width: 6),
            Expanded(
              child: Text('Quelle: ${z.quelleTitel}',
                  style: verborgenSub.copyWith(color: verborgenGold)),
            ),
          ]),
        ),
      );

  Widget _punkt(TresorRaumZeile z, bool letzter) => IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            width: 22,
            child: Column(children: [
              const SizedBox(height: 4),
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                    color: verborgenGold, shape: BoxShape.circle),
              ),
              if (!letzter)
                Expanded(
                  child: Container(
                      width: 2, color: verborgenGold.withValues(alpha: 0.35)),
                ),
            ]),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(z.wann,
                        style: verborgenSub.copyWith(
                            color: verborgenGold, fontWeight: FontWeight.w600)),
                    Text(z.titel, style: verborgenName),
                    const SizedBox(height: 4),
                    Text(z.text, style: verborgenText),
                    _quelle(z),
                  ]),
            ),
          ),
        ]),
      );

  List<Widget> _fluege(List<TresorRaumZeile> orte) {
    final nach = {
      for (final o in orte)
        if (o.lat != null && o.lng != null) o.id: LatLng(o.lat!, o.lng!)
    };
    if (nach.isEmpty) return const [];
    return [
      const Text(
          'Die Linien zeigen Strecken aus den Fluglisten. Jeden einzelnen '
          'Flug findest du im Archiv unter „Flüge“.',
          style: verborgenText),
      const SizedBox(height: 10),
      Semantics(
        label: 'Karte mit ${nach.length} Orten aus den Fluglisten',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 340,
            child: FlutterMap(
              options: MapOptions(
                initialCameraFit: CameraFit.coordinates(
                    coordinates: nach.values.toList(),
                    padding: const EdgeInsets.all(36)),
                minZoom: 1,
                maxZoom: 12,
                backgroundColor: const Color(0xFF0B1020),
              ),
              children: [
                if (widget.kacheln)
                  ...wbSatelliteLayers(context, credit: false),
                PolylineLayer(polylines: [
                  for (final o in orte)
                    for (final z in o.ziele)
                      if (nach[o.id] != null && nach[z] != null)
                        Polyline(
                            points: [nach[o.id]!, nach[z]!],
                            strokeWidth: 2,
                            color: verborgenGold.withValues(alpha: 0.8)),
                ]),
                MarkerLayer(markers: [
                  for (final o in orte)
                    if (nach[o.id] != null)
                      Marker(
                        point: nach[o.id]!,
                        width: 44,
                        height: 44,
                        child: Semantics(
                          button: true,
                          label: o.titel,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () =>
                                tresorMeldung(context, '${o.titel}: ${o.text}'),
                            child: Center(
                              child: Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                    color: verborgenGold,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.white, width: 2)),
                              ),
                            ),
                          ),
                        ),
                      ),
                ]),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 6),
      const Text(wbSatelliteCreditText, style: verborgenSub),
      const SizedBox(height: 14),
      for (final o in orte)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(o.titel, style: verborgenName),
            const SizedBox(height: 2),
            Text(o.text, style: verborgenText),
          ]),
        ),
      _quelle(orte.first),
    ];
  }

  List<Widget> _geld(List<TresorRaumZeile> zeilen) {
    final hoch =
        zeilen.fold<double>(1, (m, z) => z.millionen > m ? z.millionen : m);
    return [
      const Text(
          'Der Balken zeigt, wie groß eine Summe im Vergleich zu den anderen '
          'ist.',
          style: verborgenSub),
      const SizedBox(height: 12),
      for (final z in zeilen)
        _karte([
          Text(tresorBetrag(z.millionen),
              style:
                  verborgenName.copyWith(color: verborgenGold, fontSize: 22)),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            // The amount above says the same in words.
            child: ExcludeSemantics(
              child: LinearProgressIndicator(
                  value: z.millionen / hoch,
                  minHeight: 6,
                  color: verborgenGold,
                  backgroundColor: Colors.white12),
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: Text(z.von, style: verborgenName)),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Icon(Icons.arrow_forward_rounded,
                  size: 20, color: verborgenGold),
            ),
            Expanded(
                child: Text(z.nach,
                    textAlign: TextAlign.end, style: verborgenName)),
          ]),
          const SizedBox(height: 6),
          Text(z.wann, style: verborgenSub),
          const SizedBox(height: 4),
          Text(z.text, style: verborgenText),
          _quelle(z),
        ]),
    ];
  }

  Widget _prozess(TresorRaumZeile z) => _karte([
        Text(z.wann, style: verborgenSub),
        Text(z.titel, style: verborgenName),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: verborgenGold)),
          child: Text(z.ergebnis,
              style: verborgenSub.copyWith(
                  color: verborgenGold, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 8),
        Text(z.text, style: verborgenText),
        _quelle(z),
      ]);

  Widget _mail(TresorRaumZeile z) => VerborgenZeile(
        titel: z.titel,
        satz: '${z.wann} · ${_leute(z)}',
        onTap: () => verborgenGeh(context, TresorBriefScreen(z)),
      );

  String _leute(TresorRaumZeile z) =>
      {for (final b in z.briefe) b.wer.split(',').first}.join(', ');

  Widget _karte(List<Widget> kinder) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: verborgenGold.withValues(alpha: 0.35)),
        ),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: kinder),
      );
}

/// One conversation as bubbles, German first, the English words on a tap.
class TresorBriefScreen extends StatefulWidget {
  const TresorBriefScreen(this.zeile, {super.key, this.original = false});
  final TresorRaumZeile zeile;
  final bool original;

  @override
  State<TresorBriefScreen> createState() => _TresorBriefState();
}

class _TresorBriefState extends State<TresorBriefScreen> {
  late bool _original = widget.original;

  @override
  Widget build(BuildContext context) {
    final z = widget.zeile;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'E-Mails im Fall Epstein',
      grund: tresorGrund,
      children: [
        Text(z.wann, style: verborgenSub.copyWith(color: verborgenGold)),
        Text(z.titel, style: verborgenName.copyWith(fontSize: 22)),
        const SizedBox(height: 8),
        Text(z.text, style: verborgenText),
        const SizedBox(height: 12),
        Wrap(spacing: 8, children: [
          ChoiceChip(
              label: const Text('Deutsch'),
              selected: !_original,
              onSelected: (_) => setState(() => _original = false)),
          ChoiceChip(
              label: const Text('Original'),
              selected: _original,
              onSelected: (_) => setState(() => _original = true)),
        ]),
        const SizedBox(height: 12),
        for (final b in z.briefe) _blase(b),
        const SizedBox(height: 6),
        const Text(
            '[…] zeigt gekürzte Stellen. Die ganze E-Mail steht in der '
            'Quelle.',
            style: verborgenSub),
        VerborgenZeile(
          titel: 'Ganze E-Mail auf Deutsch',
          satz: 'Im Archiv öffnen',
          onTap: () => verborgenGeh(
              context,
              TresorArchivSeite(TresorArchivTeil(
                  'mail', 'E-Mail', '', Uri.parse(z.quelleUrl).path))),
        ),
        Text('Quelle: ${z.quelleTitel}', style: verborgenSub),
      ],
    );
  }

  Widget _blase(TresorRaumBrief b) {
    final er = b.wer == 'Jeffrey Epstein';
    return Align(
      alignment: er ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.82),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        decoration: BoxDecoration(
          color: er ? const Color(0xFF33270F) : const Color(0xFF1C1E24),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(b.wer,
              style: verborgenSub.copyWith(
                  color: verborgenGold, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(_original ? b.original : b.deutsch, style: verborgenText),
          const SizedBox(height: 4),
          Text(b.wann, style: verborgenSub),
        ]),
      ),
    );
  }
}
