// Ursprung: Naturorte lebendig. What is outside right now where you are:
// weather (Open-Meteo), the sky computed on the phone, and plants and
// animals others recently saw nearby (iNaturalist, GBIF). The place is only
// sent rounded to the free services and not stored.

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/device_location_service.dart';
import '../../services/himmel_jetzt.dart';
import '../../services/welten_wissen_service.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';

const _text = TextStyle(color: Colors.white70, fontSize: 15, height: 1.45);
const _soft = TextStyle(color: Colors.white54, fontSize: 13, height: 1.4);

/// Places to look at without sharing one's own location.
const naturOrte = <(String, double, double)>[
  ('Bayerischer Wald', 48.95, 13.42),
  ('Sächsische Schweiz', 50.92, 14.07),
  ('Wattenmeer bei Husum', 54.48, 8.92),
  ('Schwarzwald, Feldberg', 47.87, 8.00),
  ('Harz, Brocken', 51.80, 10.62),
  ('Nationalpark Hohe Tauern', 47.08, 12.69),
  ('Schweizerischer Nationalpark', 46.67, 10.20),
  ('Aletschgletscher', 46.44, 8.07),
  ('Serengeti, Tansania', -2.33, 34.83),
  ('Amazonas bei Manaus', -3.10, -60.02),
  ('Yellowstone, USA', 44.60, -110.50),
  ('Galapagos-Inseln', -0.74, -90.31),
  ('Great Barrier Reef, Cairns', -16.92, 145.78),
];

/// Places with this name from Open-Meteo, which uses GeoNames.
List<(String, double, double)> orteAus(Object? json) {
  final list = json is Map ? json['results'] : null;
  return [
    if (list is List)
      for (final r in list)
        if (r is Map && r['latitude'] is num && r['longitude'] is num)
          (
            [r['name'], r['admin1'], r['country']]
                .whereType<String>()
                .toSet()
                .join(', '),
            (r['latitude'] as num).toDouble(),
            (r['longitude'] as num).toDouble(),
          ),
  ];
}

class DraussenScreen extends StatefulWidget {
  const DraussenScreen({
    super.key,
    this.initialOrt,
    this.initialNatur,
    this.jetzt,
    this.service,
  });

  /// Place and data to show without loading (pictures, tests).
  final (String, double, double)? initialOrt;
  final NaturLive? initialNatur;
  final DateTime? jetzt;
  final WeltenWissenService? service;

  @override
  State<DraussenScreen> createState() => _DraussenScreenState();
}

class _DraussenScreenState extends State<DraussenScreen> {
  late final WeltenWissenService _svc = widget.service ?? WeltenWissenService();
  (String, double, double)? _ort;
  NaturLive? _natur;
  bool _busy = false;
  String? _error;
  final _suche = TextEditingController();
  List<(String, double, double)> _treffer = const [];
  String? _suchHinweis;

  /// Number of the last request; answers to older ones are dropped.
  int _anfrage = 0;
  int _suchAnfrage = 0;

  @override
  void dispose() {
    _suche.dispose();
    super.dispose();
  }

  Future<void> _suchen() async {
    final name = _suche.text.trim();
    if (name.length < 2) {
      setState(() => _suchHinweis = 'Schreib bitte den Namen eines Ortes.');
      return;
    }
    FocusScope.of(context).unfocus();
    final nr = ++_suchAnfrage;
    setState(() {
      _treffer = const [];
      _suchHinweis = 'Ich suche …';
    });
    try {
      final resp = await http
          .get(Uri.https('geocoding-api.open-meteo.com', '/v1/search',
              {'name': name, 'count': '5', 'language': 'de'}))
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode != 200) throw Exception('HTTP ${resp.statusCode}');
      final orte = orteAus(jsonDecode(utf8.decode(resp.bodyBytes)));
      if (!mounted || nr != _suchAnfrage) return;
      setState(() {
        _treffer = orte;
        _suchHinweis = orte.isEmpty
            ? 'Diesen Ort kenne ich nicht. Versuch es mit der nächsten Stadt.'
            : null;
      });
    } catch (_) {
      if (mounted && nr == _suchAnfrage) {
        setState(() => _suchHinweis =
            'Die Suche antwortet gerade nicht. Bitte prüfe dein Internet.');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _ort = widget.initialOrt;
    _natur = widget.initialNatur;
  }

  Future<void> _hier() async {
    final nr = ++_anfrage;
    setState(() {
      _busy = true;
      _error = null;
    });
    DeviceLocation? p;
    try {
      p = await DeviceLocationService.instance.getCurrent();
    } catch (_) {
      p = null;
    }
    if (!mounted || nr != _anfrage) return;
    if (p == null) {
      setState(() {
        _busy = false;
        _error = 'Dein Standort ist nicht freigegeben. Erlaube ihn in den '
            'Einstellungen oder wähl unten einen Ort.';
      });
      return;
    }
    await _laden(('Bei dir', p.lat, p.lng));
  }

  Future<void> _laden((String, double, double) ort) async {
    final nr = ++_anfrage;
    setState(() {
      _ort = ort;
      _busy = true;
      _error = null;
      _natur = null;
    });
    try {
      final n = await _svc.natur(ort.$2, ort.$3);
      if (mounted && nr == _anfrage) setState(() => _natur = n);
    } on WissenNetError catch (e) {
      if (mounted && nr == _anfrage) setState(() => _error = e.message);
    } finally {
      if (mounted && nr == _anfrage) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.wb.palette(WBWorld.ursprung).primary;
    final ort = _ort;
    final n = _natur;
    return WBSubPage(
      world: WBWorld.ursprung,
      title: 'Draußen, jetzt',
      children: [
        const Text(
          'Was gerade draußen ist: Wetter, Himmel und was andere in der Nähe '
          'zuletzt an Pflanzen und Tieren gesehen haben.',
          style: _text,
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _busy ? null : _hier,
          icon: const Icon(Icons.my_location),
          label: const Text('Meinen Ort verwenden'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _suche,
          textInputAction: TextInputAction.search,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          onSubmitted: (_) => _suchen(),
          decoration: InputDecoration(
            labelText: 'Anderen Ort suchen',
            helperText: _suchHinweis,
            helperMaxLines: 3,
            suffixIcon: IconButton(
              tooltip: 'Ort suchen',
              icon: const Icon(Icons.search),
              onPressed: _suchen,
            ),
          ),
        ),
        for (final o in _treffer)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.place_outlined, color: Colors.white54),
            title: Text(o.$1,
                style: const TextStyle(color: Colors.white, fontSize: 15)),
            onTap: () {
              setState(() => _treffer = const []);
              _laden(o);
            },
          ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final o in naturOrte)
            ActionChip(label: Text(o.$1), onPressed: () => _laden(o)),
        ]),
        const SizedBox(height: 6),
        const Text(
            'Der Ort geht gerundet an Open-Meteo, iNaturalist und GBIF und '
            'wird nicht gespeichert.',
            style: _soft),
        if (_busy) const WissenLaden('Ich schaue nach draußen …'),
        if (_error != null) WissenFehler(_error!),
        if (ort != null && !_busy) ...[
          WissenTitel(ort.$1),
          if (n?.wetter != null) _Wetter(n!.wetter!, accent),
          const SizedBox(height: 12),
          _Himmel(
              jetzt: widget.jetzt ?? DateTime.now(),
              lat: ort.$2,
              lng: ort.$3,
              accent: accent),
          if (n != null) ..._leben(n),
          if (n != null && n.fehler)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                  'Eine der Quellen hat nicht geantwortet. Gezeigt ist, was '
                  'da ist.',
                  style: _soft),
            ),
        ],
      ],
    );
  }

  List<Widget> _leben(NaturLive n) => [
        const WissenTitel('Zuletzt in der Nähe gesehen'),
        if (n.arten.isEmpty)
          const Text('In der Nähe wurde zuletzt nichts gemeldet.',
              style: _text),
        for (final a in n.arten)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 52,
                height: 52,
                child: a.bild == null
                    ? const ColoredBox(
                        color: Colors.white10,
                        child: Icon(Icons.forest, color: Colors.white38))
                    : Image.network(a.bild!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const ColoredBox(color: Colors.white10)),
              ),
            ),
            title: Text(a.name,
                style: const TextStyle(color: Colors.white, fontSize: 15)),
            subtitle: Text(
                '${a.wiss} · ${a.datum}'
                '${a.bildLizenz == null ? '' : ' · Foto ${a.bildLizenz}'}',
                style: _soft),
            onTap: () => oeffneQuelle(context, a.url),
          ),
        if (n.arten.isNotEmpty)
          const QuelleLink('iNaturalist', 'https://www.inaturalist.org'),
        if (n.gbifFunde != null) ...[
          const SizedBox(height: 8),
          Text(
              'Im Umkreis sind bei GBIF ${n.gbifFunde} Funde'
              '${n.gbifArten == null ? '' : ' von ${n.gbifArten} Arten'} '
              'verzeichnet.',
              style: _text),
          if ((n.gbifUrl ?? '').isNotEmpty) QuelleLink('GBIF', n.gbifUrl!),
        ],
      ];
}

class _Wetter extends StatelessWidget {
  const _Wetter(this.w, this.accent);
  final NaturWetter w;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final parts = [
      if (w.temperatur != null) '${w.temperatur!.round()} °C',
      if (w.wind != null) 'Wind ${w.wind!.round()} km/h',
      if (w.feuchte != null) 'Feuchte ${w.feuchte} %',
      if (w.wolken != null) 'Wolken ${w.wolken} %',
    ];
    return WBPanel(
      world: WBWorld.ursprung,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(w.tag ? Icons.wb_sunny : Icons.nights_stay, color: accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(w.wetter,
                  style: const TextStyle(color: Colors.white, fontSize: 17)),
            ),
          ]),
          const SizedBox(height: 6),
          Text(parts.join(' · '), style: _text),
          if (w.aufgang != null && w.untergang != null)
            Text('Sonne ${w.aufgang} bis ${w.untergang}', style: _soft),
          const QuelleLink('Open-Meteo', 'https://open-meteo.com'),
        ],
      ),
    );
  }
}

class _Himmel extends StatelessWidget {
  const _Himmel(
      {required this.jetzt,
      required this.lat,
      required this.lng,
      required this.accent});
  final DateTime jetzt;
  final double lat;
  final double lng;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final sky = himmelJetzt(jetzt, lat, lng);
    final sun = sky.where((o) => o.art == 'sonne');
    final day = sun.isNotEmpty && sun.first.hoehe > 6;
    final shown = sky.where((o) => o.art != 'stern' || !day).take(8).toList();
    return WBPanel(
      world: WBWorld.ursprung,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Am Himmel, jetzt',
              style: TextStyle(color: Colors.white, fontSize: 17)),
          const SizedBox(height: 6),
          if (shown.isEmpty)
            const Text('Gerade steht nichts Helles über dem Horizont.',
                style: _text),
          for (final o in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(children: [
                Icon(
                    o.art == 'sonne'
                        ? Icons.wb_sunny
                        : o.art == 'mond'
                            ? Icons.nights_stay
                            : Icons.star,
                    size: 18,
                    color: accent),
                const SizedBox(width: 8),
                Expanded(child: Text(o.name, style: _text)),
                Text('${o.himmelsrichtung}, ${o.hoehe.round()}° hoch',
                    style: _soft),
              ]),
            ),
          if (day)
            const Text('Sterne zeigen sich erst nach Sonnenuntergang.',
                style: _soft),
          const SizedBox(height: 4),
          const Text(
              'Berechnet auf deinem Handy aus den Bahnen der Planeten und den '
              'Sternörtern des Hipparcos-Katalogs, auf etwa ein Grad genau.',
              style: _soft),
        ],
      ),
    );
  }
}
