// Map with search, filters and a detail panel. Used by Vorhang and Ursprung.

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:weltenbibliothek/widgets/wb/wb_satellite_map.dart';

import '../../data/karten_modell.dart';
import '../../models/favorite.dart';
import '../../services/wikimedia_service.dart';
import '../../utils/map_clustering_helper.dart';
import '../wb/wb_picture_credit.dart';
import '../wb_cached_image.dart';
import '../welten/wissen_bausteine.dart';
import 'karten_bausteine.dart';
import 'karten_ort_seite.dart';

/// One filter of the map.
class KartenKategorie {
  const KartenKategorie(this.id, this.label, this.icon, this.farbe);
  final String id;
  final String label;
  final IconData icon;
  final Color farbe;
}

class KartenTab extends StatefulWidget {
  const KartenTab({
    super.key,
    required this.world,
    required this.titel,
    required this.orte,
    required this.kategorien,
    required this.farbe,
    required this.flaeche,
    required this.punkteTitel,
    required this.leuteTitel,
    this.onNetz,
    this.start,
  });

  final WBWorld world;
  final String titel;
  final List<KartenOrt> orte;
  final List<KartenKategorie> kategorien;
  final Color farbe;
  final Color flaeche;
  final String punkteTitel;
  final String leuteTitel;

  /// Follows the links of a place further, for example in the Wikidata net.
  final void Function(BuildContext context, KartenOrt ort)? onNetz;

  /// Name of the place to open first.
  final String? start;

  @override
  State<KartenTab> createState() => _KartenTabState();
}

class _KartenTabState extends State<KartenTab>
    with SingleTickerProviderStateMixin {
  final _karte = MapController();
  final _suche = TextEditingController();
  late final AnimationController _blatt = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );

  KartenOrt? _ort;
  String? _kategorie;
  String? _land;
  bool _kopfZu = false;
  int _reiter = 0;

  List<KartenOrt> get _sichtbar => [
        for (final o in widget.orte)
          if ((_kategorie == null || o.category == _kategorie) &&
              (_land == null || o.land == _land) &&
              o.passt(_suche.text))
            o,
      ];

  List<String> get _laender =>
      ({for (final o in widget.orte) o.land}.toList()..sort());

  KartenKategorie _art(KartenOrt o) => widget.kategorien.firstWhere(
        (k) => k.id == o.category,
        orElse: () => widget.kategorien.first,
      );

  @override
  void initState() {
    super.initState();
    final start = widget.start;
    if (start != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _oeffnen(start);
      });
    }
  }

  @override
  void dispose() {
    _blatt.dispose();
    _suche.dispose();
    _karte.dispose();
    super.dispose();
  }

  void _oeffnen(String name) {
    for (final o in widget.orte) {
      if (o.name == name) return _waehlen(o);
    }
  }

  void _waehlen(KartenOrt o) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _ort = o;
      _reiter = 0;
      _kopfZu = true;
    });
    _blatt.forward(from: 0);
    _karte.move(LatLng(o.lat, o.lng), 5.5);
  }

  void _zu() {
    _blatt.reverse().then((_) {
      if (mounted) setState(() => _ort = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final orte = _sichtbar;
    final o = _ort;
    return Stack(children: [
      FlutterMap(
        mapController: _karte,
        options: MapOptions(
          initialCenter: const LatLng(47, 5),
          initialZoom: 3.2,
          minZoom: 2,
          maxZoom: 14,
          backgroundColor: Colors.black,
          onPositionChanged: (_, geste) {
            if (geste && !_kopfZu) setState(() => _kopfZu = true);
          },
        ),
        children: [
          ...wbSatelliteLayers(context),
          MapClusteringHelper.createClusterLayer(
            markers: [
              for (final p in orte)
                Marker(
                  point: LatLng(p.lat, p.lng),
                  width: 52,
                  height: 52,
                  child: Semantics(
                    button: true,
                    label: p.name,
                    child: GestureDetector(
                      onTap: () => _waehlen(p),
                      child: WBMapPin(
                        color: _art(p).farbe,
                        icon: _art(p).icon,
                        isSelected: o?.name == p.name,
                      ),
                    ),
                  ),
                ),
            ],
            clusterColor: widget.farbe.withValues(alpha: 0.85),
            maxClusterRadius:
                MapClusteringHelper.calculateOptimalClusterRadius(orte.length),
          ),
        ],
      ),
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: _kopfZu ? _kopfKlein(orte) : _kopf(orte),
      ),
      if (o != null)
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                .animate(
                    CurvedAnimation(parent: _blatt, curve: Curves.easeOutCubic)),
            child: _detail(o),
          ),
        ),
    ]);
  }

  Widget _kopfKlein(List<KartenOrt> orte) => Material(
        color: Colors.black.withValues(alpha: 0.78),
        child: InkWell(
          onTap: () => setState(() => _kopfZu = false),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              Icon(Icons.search, color: widget.farbe, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${orte.length} Orte, suchen und filtern',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: widget.farbe,
                      fontSize: 14,
                      fontWeight: FontWeight.w600),
                ),
              ),
              Icon(Icons.expand_more, color: widget.farbe, size: 22),
            ]),
          ),
        ),
      );

  Widget _kopf(List<KartenOrt> orte) {
    final sucht = _suche.text.trim().isNotEmpty;
    return Material(
      color: Colors.black.withValues(alpha: 0.86),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.titel,
                style: TextStyle(
                    color: widget.farbe,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            Text(
              '${orte.length} von ${widget.orte.length} Orten',
              style: const TextStyle(color: Colors.white60, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _suche,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'Name oder Person',
                    hintStyle: const TextStyle(color: Colors.white54),
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: sucht
                        ? IconButton(
                            tooltip: 'Suche leeren',
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () => setState(_suche.clear),
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                tooltip: 'Nach Land filtern',
                initialValue: _land ?? '',
                color: widget.flaeche,
                onSelected: (l) =>
                    setState(() => _land = l.isEmpty ? null : l),
                itemBuilder: (_) => [
                  const PopupMenuItem(value: '', child: Text('Alle Länder')),
                  for (final l in _laender)
                    PopupMenuItem(value: l, child: Text(l)),
                ],
                child: Container(
                  constraints:
                      const BoxConstraints(minHeight: 48, maxWidth: 120),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Flexible(
                      child: Text(_land ?? 'Land',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: widget.farbe, fontSize: 14)),
                    ),
                    Icon(Icons.expand_more, color: widget.farbe),
                  ]),
                ),
              ),
            ]),
            if (sucht)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(top: 4),
                  children: [
                    if (orte.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('Dazu steht kein Ort auf der Karte.',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 14)),
                      ),
                    for (final o in orte)
                      KartenWeg(
                        icon: _art(o).icon,
                        titel: o.name,
                        text: o.land,
                        farbe: _art(o).farbe,
                        onTap: () => _waehlen(o),
                      ),
                  ],
                ),
              )
            else ...[
              const SizedBox(height: 4),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  _filter(null, 'Alle', Icons.public, widget.farbe),
                  for (final k in widget.kategorien)
                    _filter(k.id, k.label, k.icon, k.farbe),
                ]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _filter(String? id, String label, IconData icon, Color farbe) {
    final an = _kategorie == id;
    return Semantics(
      button: true,
      selected: an,
      child: InkWell(
        onTap: () => setState(() => _kategorie = id),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          margin: const EdgeInsets.only(right: 14),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                  color: an ? farbe : Colors.transparent, width: 2),
            ),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 16, color: an ? farbe : Colors.white60),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                  color: an ? Colors.white : Colors.white70,
                  fontSize: 14,
                  fontWeight: an ? FontWeight.w600 : FontWeight.normal,
                )),
          ]),
        ),
      ),
    );
  }

  Widget _detail(KartenOrt o) {
    final art = _art(o);
    return Container(
      height: MediaQuery.sizeOf(context).height * 0.62,
      decoration: WBBoxDecoration(
        world: widget.world,
        color: widget.flaeche,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 4, 0),
          child: Row(children: [
            Icon(art.icon, color: art.farbe, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(o.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold)),
                  Text('${art.label} · ${o.land}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: art.farbe, fontSize: 14)),
                ],
              ),
            ),
            KartenMerken(
              key: ValueKey('merken_${o.name}'),
              farbe: art.farbe,
              alteIds: [
                for (final n in o.alteNamen) 'map_${widget.world.name}_$n',
              ],
              favorit: Favorite(
                id: 'map_${widget.world.name}_${o.name}',
                type: FavoriteType.source,
                title: o.name,
                description: o.description,
                url: o.imageUrl,
                createdAt: DateTime.now(),
                metadata: {
                  'lat': o.lat,
                  'lng': o.lng,
                  'category': o.category,
                  'world': widget.world.name,
                },
              ),
            ),
            IconButton(
              tooltip: 'Schließen',
              icon: const Icon(Icons.close, color: Colors.white54),
              onPressed: _zu,
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            for (final (i, t) in const ['Überblick', 'Bilder', 'Videos'].indexed)
              Expanded(child: _reiterKnopf(t, i, art.farbe)),
          ]),
        ),
        Expanded(
          child: SingleChildScrollView(
            key: ValueKey('${o.name}$_reiter'),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            child: switch (_reiter) {
              1 => KartenBilder(
                  key: ValueKey('bilder_${o.name}'),
                  fest: [if (o.imageUrl != null) o.imageUrl!],
                  suche: o.name,
                  farbe: art.farbe,
                ),
              2 => KartenVideos(
                  key: ValueKey('videos_${o.name}'),
                  ids: o.videos,
                  suche: o.name,
                  farbe: art.farbe,
                ),
              _ => KartenOrtText(
                  ort: o,
                  world: widget.world,
                  farbe: art.farbe,
                  punkteTitel: widget.punkteTitel,
                  leuteTitel: widget.leuteTitel,
                  onZiel: _oeffnen,
                  onNetz: widget.onNetz,
                ),
            },
          ),
        ),
      ]),
    );
  }

  Widget _reiterKnopf(String label, int i, Color farbe) {
    final an = _reiter == i;
    return Semantics(
      button: true,
      selected: an,
      child: InkWell(
        onTap: () => setState(() => _reiter = i),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                  color: an ? farbe : Colors.white24, width: an ? 2 : 1),
            ),
          ),
          child: Text(label,
              style: TextStyle(
                  color: an ? Colors.white : Colors.white60,
                  fontSize: 14,
                  fontWeight: an ? FontWeight.w600 : FontWeight.normal)),
        ),
      ),
    );
  }
}

/// Text part of a place: what it is, facts, people, links, files, sources.
class KartenOrtText extends StatelessWidget {
  const KartenOrtText({
    super.key,
    required this.ort,
    required this.world,
    required this.farbe,
    required this.punkteTitel,
    required this.leuteTitel,
    this.onZiel,
    this.onNetz,
  });

  final KartenOrt ort;
  final WBWorld world;
  final Color farbe;
  final String punkteTitel;
  final String leuteTitel;

  /// Goes to another place of the same map.
  final void Function(String name)? onZiel;
  final void Function(BuildContext context, KartenOrt ort)? onNetz;

  static const _text =
      TextStyle(color: Colors.white70, fontSize: 15, height: 1.5);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (ort.imageUrl case final String bild) ...[
          WbCachedImage(
            bild,
            height: 170,
            width: double.infinity,
            fit: BoxFit.cover,
            borderRadius: BorderRadius.circular(12),
            errorWidget: const SizedBox.shrink(),
          ),
          WbPictureCredit(bild),
        ],
        Text(ort.founded,
            style: TextStyle(color: farbe, fontSize: 14, height: 1.4)),
        if (ort.influence.isNotEmpty)
          Text(ort.influence,
              style: const TextStyle(
                  color: Colors.white60, fontSize: 14, height: 1.4)),
        const SizedBox(height: 10),
        KartenFliesstext(ort.description, style: _text),
        if (ort.punkte.isNotEmpty) ...[
          WissenTitel(punkteTitel),
          for (final p in ort.punkte)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(p, style: _text),
            ),
        ],
        if (ort.leute.isNotEmpty) ...[
          WissenTitel(leuteTitel),
          for (final p in ort.leute)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.person_outline, color: farbe, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(p, style: _text)),
                ],
              ),
            ),
        ],
        if (ort.verbindungen.isNotEmpty) ...[
          const WissenTitel('Verbindungen'),
          for (final v in ort.verbindungen) _verbindung(context, v),
        ],
        if (onNetz != null) ...[
          const SizedBox(height: 8),
          KartenWeg(
            icon: Icons.hub_outlined,
            titel: 'Im Netz weiterverfolgen',
            text: 'Personen und Firmen rund um diesen Ort aus Wikidata',
            farbe: farbe,
            onTap: () => onNetz!(context, ort),
          ),
        ],
        KartenAkten(ort.akten, world: world, farbe: farbe),
        KartenAuch(ort.auch, farbe: farbe),
        KartenQuellen(ort.quellen),
      ],
    );
  }

  Widget _verbindung(BuildContext context, KartenVerbindung v) {
    final q = KartenQuelle.lesen(v.quelle);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KartenWeg(
          icon: Icons.share_outlined,
          titel: v.ziel,
          text: v.jahr.isEmpty ? v.was : '${v.jahr}: ${v.was}',
          farbe: farbe,
          onTap: () => onZiel == null
              ? kartenOrtOeffnen(context, world.name, v.ziel)
              : onZiel!(v.ziel),
        ),
        QuelleLink(q.name, q.url),
      ],
    );
  }
}

/// Checked pictures first, more from Wikimedia Commons when asked for.
class KartenBilder extends StatefulWidget {
  const KartenBilder({
    super.key,
    required this.fest,
    required this.suche,
    required this.farbe,
  });
  final List<String> fest;
  final String suche;
  final Color farbe;

  @override
  State<KartenBilder> createState() => _KartenBilderState();
}

class _KartenBilderState extends State<KartenBilder> {
  List<String> _mehr = const [];
  bool _laedt = false;
  bool _gesucht = false;

  Future<void> _suchen() async {
    setState(() => _laedt = true);
    final neu = await WikimediaService.instance.searchImages(widget.suche);
    if (!mounted) return;
    setState(() {
      _laedt = false;
      _gesucht = true;
      _mehr = [
        for (final u in neu)
          if (!widget.fest.contains(u)) u,
      ];
    });
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final u in widget.fest) _bild(u),
          if (widget.fest.isEmpty && !_gesucht)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Für diesen Ort gibt es noch kein freies Bild.',
                style: TextStyle(color: Colors.white60, fontSize: 14),
              ),
            ),
          if (_mehr.isNotEmpty) ...[
            const WissenTitel('Auf Wikimedia Commons gefunden'),
            for (final u in _mehr) _bild(u),
          ],
          if (_gesucht && _mehr.isEmpty)
            const Text('Gerade wurde nichts Weiteres gefunden.',
                style: TextStyle(color: Colors.white60, fontSize: 14)),
          if (!_gesucht)
            TextButton.icon(
              onPressed: _laedt ? null : _suchen,
              icon: _laedt
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: widget.farbe),
                    )
                  : const Icon(Icons.search),
              label: const Text('Weitere Bilder suchen'),
              style: TextButton.styleFrom(
                foregroundColor: widget.farbe,
                minimumSize: const Size(48, 48),
              ),
            ),
        ],
      );

  Widget _bild(String u) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WbCachedImage(
            u,
            width: double.infinity,
            fit: BoxFit.contain,
            borderRadius: BorderRadius.circular(12),
            errorWidget: const SizedBox.shrink(),
          ),
          WbPictureCredit(u),
        ],
      );
}
