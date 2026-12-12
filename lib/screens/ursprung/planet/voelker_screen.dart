// Indigene Sprachen – Welt Ursprung, Bereich „Lebendiger Planet“.
//
// I1 43 indigene Völker aller Kontinente mit belegten Angaben
// I2 Detailseite mit Live-Daten aus Glottolog und Wikipedia
// I3 Gruß, Wörter mit Aussprache, Weltbild und Naturwissen
// I4 Umschalter Liste | Karte, Suche, Filter nach Kontinent und Gefährdung
//
// Grundstock: voelker_daten.dart. Live: Worker /api/planet/language.

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:weltenbibliothek/widgets/wb/wb_satellite_map.dart';

import '../../../theme/wb_cinematic_tokens.dart';
import '../../../utils/map_clustering_helper.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/materie/osint_source_banner.dart';
import 'voelker_daten.dart';
import 'voelker_detail.dart';

const Color _kCyan = Color(0xFF00E9BB);
const Color _kSurface = Color(0xFF0E0A08);
const Color _kBg = Color(0xFF090705);
const Color _kText = Color(0xFFF3EFEA);
const Color _kMuted = Color(0xC2FFFFFF);
const Color _kLinie = Color(0x4D00E9BB);

/// Indigene Sprachen — Völker, Sprachen, Wörter und Weltbilder.
class IndigenousLanguagesScreen extends StatefulWidget {
  const IndigenousLanguagesScreen({super.key});

  @override
  State<IndigenousLanguagesScreen> createState() =>
      _IndigenousLanguagesScreenState();
}

class _IndigenousLanguagesScreenState extends State<IndigenousLanguagesScreen> {
  final TextEditingController _suche = TextEditingController();
  VolkKontinent? _kontinent;
  VolkGefaehrdung? _gefaehrdung;
  bool _karte = false;

  @override
  void dispose() {
    _suche.dispose();
    super.dispose();
  }

  List<Volk> get _gefiltert => voelkerFiltern(
        kVoelker,
        suche: _suche.text,
        kontinent: _kontinent,
        gefaehrdung: _gefaehrdung,
      );

  void _oeffnen(Volk v) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => VolkDetailScreen(volk: v)),
    );
  }

  void _zuruecksetzen() {
    _suche.clear();
    setState(() {
      _kontinent = null;
      _gefaehrdung = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final liste = _gefiltert;
    return WBScaffold(
      world: WBWorld.ursprung,
      backgroundColor: _kBg,
      appBar: WBGlassAppBar(
        world: WBWorld.ursprung,
        titleWidget: const Row(children: [
          Icon(Icons.translate_rounded, color: _kCyan, size: 22),
          SizedBox(width: 8),
          Flexible(
            child: Text('Indigene Sprachen',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: _umschalter(),
          ),
          Expanded(
            child: _karte ? _kartenAnsicht(liste) : _listenAnsicht(liste),
          ),
        ],
      ),
    );
  }

  // ── Umschalter Liste | Karte ──────────────────────────────────────────

  Widget _umschalter() {
    Widget knopf(String text, IconData icon, bool karte) {
      final aktiv = _karte == karte;
      return Expanded(
        child: Semantics(
          button: true,
          selected: aktiv,
          label: 'Ansicht $text',
          excludeSemantics: true,
          onTap: aktiv ? null : () => setState(() => _karte = karte),
          child: Material(
            color: aktiv ? _kCyan.withValues(alpha: 0.18) : _kSurface,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: aktiv ? null : () => setState(() => _karte = karte),
              child: Container(
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: aktiv ? _kCyan : _kLinie),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: aktiv ? _kCyan : _kMuted, size: 18),
                    const SizedBox(width: 6),
                    Text(text,
                        style: TextStyle(
                            color: aktiv ? _kText : _kMuted,
                            fontSize: 15,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(children: [
      knopf('Liste', Icons.view_list_rounded, false),
      const SizedBox(width: 8),
      knopf('Karte', Icons.map_rounded, true),
    ]);
  }

  // ── Suche und Filter ──────────────────────────────────────────────────

  Widget _chip(String text, bool aktiv, VoidCallback onTap, {Color? farbe}) {
    final f = farbe ?? _kCyan;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(text),
        selected: aktiv,
        showCheckmark: false,
        onSelected: (_) => onTap(),
        backgroundColor: _kSurface,
        selectedColor: f.withValues(alpha: 0.22),
        side: BorderSide(color: aktiv ? f : _kLinie),
        labelStyle: TextStyle(
            color: aktiv ? _kText : _kMuted,
            fontSize: 14,
            fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _chipZeile(String titel, List<Widget> chips) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titel, style: const TextStyle(color: _kMuted, fontSize: 14)),
        const SizedBox(height: 4),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: chips),
        ),
      ],
    );
  }

  Widget _filter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _suche,
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(color: _kText, fontSize: 16),
          cursorColor: _kCyan,
          decoration: InputDecoration(
            hintText: 'Volk, Sprache oder Land suchen',
            hintMaxLines: 1,
            hintStyle: const TextStyle(color: _kMuted, fontSize: 15),
            filled: true,
            fillColor: _kSurface,
            prefixIcon: const Icon(Icons.search_rounded,
                color: _kCyan, size: 20, semanticLabel: 'Suche'),
            suffixIcon: _suche.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Suche leeren',
                    icon: const Icon(Icons.close_rounded,
                        color: _kMuted, size: 18),
                    onPressed: () {
                      _suche.clear();
                      setState(() {});
                    },
                  ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _kLinie),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _kCyan, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _chipZeile('Kontinent', [
          _chip('Alle', _kontinent == null,
              () => setState(() => _kontinent = null)),
          for (final k in VolkKontinent.values)
            _chip(k.label, _kontinent == k,
                () => setState(() => _kontinent = _kontinent == k ? null : k)),
        ]),
        const SizedBox(height: 8),
        _chipZeile('Gefährdung der Sprache (Glottolog)', [
          _chip('Alle', _gefaehrdung == null,
              () => setState(() => _gefaehrdung = null)),
          for (final g in VolkGefaehrdung.values)
            _chip(
                g.label,
                _gefaehrdung == g,
                () => setState(
                    () => _gefaehrdung = _gefaehrdung == g ? null : g),
                farbe: volkGefaehrdungFarbe(g)),
        ]),
      ],
    );
  }

  Widget _anzahl(int n) => Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 8, left: 2),
        child: Text(
          n == kVoelker.length
              ? '${kVoelker.length} Völker'
              : '$n von ${kVoelker.length} Völkern',
          style: const TextStyle(color: _kMuted, fontSize: 14),
        ),
      );

  Widget _leer() => Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.all(16),
        decoration: WBBoxDecoration(
          world: WBWorld.ursprung,
          color: _kSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kLinie),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Kein Volk passt zu Suche und Filter.',
                style: TextStyle(color: _kText, fontSize: 15)),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _zuruecksetzen,
              child: const Text('Filter zurücksetzen',
                  style: TextStyle(color: _kCyan, fontSize: 14)),
            ),
          ],
        ),
      );

  // ── Liste ─────────────────────────────────────────────────────────────

  Widget _listenAnsicht(List<Volk> liste) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        const OsintSourceBanner(
          source: 'Viele dieser Sprachen sind bedroht – manche sprechen nur '
              'noch wenige Ältere. Grundstock mit Herkunft: Glottolog '
              '(Code, Familie, Gefährdung), Wikidata und Volkszählungen '
              '(Sprecherzahlen mit Jahr), Wiktionary (Wörter), Wikipedia. '
              'Auf jeder Detailseite kommen Live-Daten aus Glottolog und '
              'Wikipedia hinzu.',
          accent: _kCyan,
          sources: [
            OsintSource('Glottolog', 'https://glottolog.org'),
            OsintSource('Wikipedia', 'https://de.wikipedia.org'),
            OsintSource('Wiktionary', 'https://en.wiktionary.org'),
          ],
        ),
        _filter(),
        _anzahl(liste.length),
        if (liste.isEmpty) _leer() else ...liste.map(_karteEintrag),
      ],
    );
  }

  Widget _karteEintrag(Volk v) {
    final farbe = volkGefaehrdungFarbe(v.gefaehrdung);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        label: '${v.name}. Sprache: ${v.sprache}. ${v.laender}. '
            'Gefährdung: ${v.gefaehrdung.label}. Details öffnen',
        excludeSemantics: true,
        onTap: () => _oeffnen(v),
        child: Material(
          color: _kSurface,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _oeffnen(v),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _kLinie),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: farbe.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.translate_rounded,
                        color: farbe, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(v.name,
                            style: const TextStyle(
                                color: _kText,
                                fontSize: 16,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text('${v.sprache} · ${v.sprachfamilie}',
                            style: const TextStyle(
                                color: _kCyan, fontSize: 14, height: 1.35)),
                        const SizedBox(height: 2),
                        Text(v.laender,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: _kMuted, fontSize: 14, height: 1.35)),
                        const SizedBox(height: 6),
                        Text(v.gefaehrdung.label,
                            style: TextStyle(
                                color: farbe,
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 10, left: 4),
                    child: Icon(Icons.chevron_right_rounded,
                        color: _kMuted, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Karte ─────────────────────────────────────────────────────────────

  Widget _kartenAnsicht(List<Volk> liste) {
    return LayoutBuilder(
      builder: (context, box) => Column(
        children: [
          // Suche und Filter nehmen höchstens 45 % der Höhe ein und
          // scrollen bei wenig Platz (z. B. offene Tastatur) selbst.
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: box.maxHeight * 0.45),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [_filter(), _anzahl(liste.length)],
              ),
            ),
          ),
          Expanded(child: _kartenFlaeche(liste)),
        ],
      ),
    );
  }

  Widget _kartenFlaeche(List<Volk> liste) {
    return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  FlutterMap(
                    options: MapOptions(
                      initialCenter: const LatLng(15, 10),
                      initialZoom: 1.6,
                      minZoom: 1.2,
                      maxZoom: 12,
                      backgroundColor: _kBg,
                    ),
                    children: [
                      ...wbSatelliteLayers(context),
                      MapClusteringHelper.createClusterLayer(
                        markers: [
                          for (final v in liste) _marker(v),
                        ],
                        clusterColor: _kCyan.withValues(alpha: 0.85),
                        maxClusterRadius: 45,
                        showPopup: false,
                      ),
                    ],
                  ),
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: _legende(),
                  ),
                ],
              ),
            ),
          );
  }

  Marker _marker(Volk v) {
    return Marker(
      point: LatLng(v.lat, v.lon),
      width: 76,
      height: 64,
      child: Semantics(
        button: true,
        label: '${v.name}, ${v.gefaehrdung.label}. Details öffnen',
        excludeSemantics: true,
        onTap: () => _oeffnen(v),
        child: GestureDetector(
          onTap: () => _oeffnen(v),
          child: WBMapPin(
            color: volkGefaehrdungFarbe(v.gefaehrdung),
            icon: Icons.translate_rounded,
            label: v.name,
          ),
        ),
      ),
    );
  }

  Widget _legende() {
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xCC090705),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final g in const [
              VolkGefaehrdung.nichtBedroht,
              VolkGefaehrdung.bedroht,
              VolkGefaehrdung.starkBedroht,
              VolkGefaehrdung.moribund,
            ])
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: volkGefaehrdungFarbe(g),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(g.label,
                    style: const TextStyle(color: _kText, fontSize: 14)),
              ]),
          ],
        ),
      ),
    );
  }
}
