// Timeline of mankind: from the first light to the first books, with photos of
// the real finds. The stations are part of the app; entries that editors add
// on the server are put between them.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/ursprung/zeitleiste.dart';
import '../../data/ursprung/zeitleiste_modell.dart';
import '../../services/ursprung_timeline_service.dart';
import '../../widgets/merk_knopf.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../shared/akten/akten_screen.dart';
import '../shared/erklaert/erklaert_screen.dart';
import '../shared/erklaert/verweis_zeile.dart';

class UrsprungTimelineScreen extends StatefulWidget {
  const UrsprungTimelineScreen({super.key, this.slug});

  /// Entry that opens right away, for example from the search.
  final String? slug;

  @override
  State<UrsprungTimelineScreen> createState() => _UrsprungTimelineScreenState();
}

class _UrsprungTimelineScreenState extends State<UrsprungTimelineScreen> {
  List<ZeitEintrag> _alle = zeitleiste;
  String _gruppe = '';

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    final slug = widget.slug;
    final hier = slug == null ? null : zeitEintrag(slug);
    if (hier != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _oeffnen(hier);
      });
    }
    final mehr = await UrsprungTimelineService.instance.zusaetzliche();
    if (!mounted || mehr.isEmpty) return;
    setState(() {
      _alle = [...zeitleiste, ...mehr]
        ..sort((a, b) => a.jahr.compareTo(b.jahr));
    });
    if (slug == null || hier != null) return;
    for (final e in mehr) {
      if (e.id == slug) return _oeffnen(e);
    }
  }

  void _oeffnen(ZeitEintrag e) => Navigator.push<void>(
        context,
        MaterialPageRoute(
            builder: (_) => ZeitEintragScreen(eintrag: e, alle: _alle)),
      );

  @override
  Widget build(BuildContext context) {
    final gruppen = {for (final e in _alle) e.gruppe}.toList();
    return WBSubPage(
      world: WBWorld.ursprung,
      title: 'Zeitleiste der Menschheit',
      children: [
        const Text(
          'Vom ersten Licht bis zu den großen Geschichten der Völker. Tipp '
          'auf eine Station, dann siehst du den Fund und liest, was man '
          'darüber weiß.',
          style: erklaertText,
        ),
        const SizedBox(height: 12),
        FilterZeile(
          namen: ['', ...gruppen],
          gewaehlt: _gruppe,
          onWahl: (g) => setState(() => _gruppe = g),
        ),
        const SizedBox(height: 10),
        for (final e in _alle)
          if (_gruppe.isEmpty || e.gruppe == _gruppe)
            BildZeile(
              oben: e.wann,
              titel: e.titel,
              unter: e.kurz,
              bild: e.bilder.isEmpty ? null : e.bilder.first.datei,
              onTap: () => _oeffnen(e),
            ),
      ],
    );
  }
}

/// One station, with the way to the one before and after it.
class ZeitEintragScreen extends StatelessWidget {
  const ZeitEintragScreen({super.key, required this.eintrag, this.alle});

  final ZeitEintrag eintrag;
  final List<ZeitEintrag>? alle;

  @override
  Widget build(BuildContext context) {
    final e = eintrag;
    final liste = alle ?? zeitleiste;
    final i = liste.indexWhere((x) => x.id == e.id);
    final davor = i > 0 ? liste[i - 1] : null;
    final danach = i >= 0 && i + 1 < liste.length ? liste[i + 1] : null;

    void geh(ZeitEintrag ziel) => Navigator.pushReplacement<void, void>(
          context,
          MaterialPageRoute(
              builder: (_) => ZeitEintragScreen(eintrag: ziel, alle: alle)),
        );

    return WBSubPage(
      world: WBWorld.ursprung,
      title: e.titel,
      children: [
        Text(e.wann,
            style: const TextStyle(color: erklaertGold, fontSize: 16)),
        const SizedBox(height: 4),
        Text(e.kurz, style: erklaertSub),
        if (zeitEintrag(e.id) != null) MerkKnopf(quelle: 'urzeit', id: e.id),
        const SizedBox(height: 8),
        if (e.bilder.isNotEmpty)
          AktenBildKarte(WBWorld.ursprung, e.bilder.first),
        Text(e.text, style: erklaertText),
        const SizedBox(height: 16),
        for (final b in e.bilder.skip(1)) AktenBildKarte(WBWorld.ursprung, b),
        for (final q in e.quellen) QuelleLink(q.name, q.url),
        VerweisListe(e.verweise, titel: 'In der App weiterlesen'),
        if (davor != null || danach != null) const WissenTitel('Weiter'),
        if (davor != null)
          BildZeile(
            oben: 'Davor, ${davor.wann}',
            titel: davor.titel,
            unter: davor.kurz,
            onTap: () => geh(davor),
          ),
        if (danach != null)
          BildZeile(
            oben: 'Danach, ${danach.wann}',
            titel: danach.titel,
            unter: danach.kurz,
            onTap: () => geh(danach),
          ),
      ],
    );
  }
}
