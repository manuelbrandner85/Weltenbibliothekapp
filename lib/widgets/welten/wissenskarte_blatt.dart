// Karte: everything about one place from all four worlds, plus what free
// sources know about it (Wikipedia nearby, Wikidata dates) and old maps
// from Wikimedia Commons. A year slider shows the place up to a given year.

import 'package:latlong2/latlong.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/unified_map_data.dart';
import '../../screens/vorhang/symbol_ursprung_screen.dart' show WissenBildKarte;
import '../../services/welten_wissen_service.dart';
import 'wissen_bausteine.dart';

const _text = TextStyle(color: Colors.white70, fontSize: 15, height: 1.45);
const _soft = TextStyle(color: Colors.white54, fontSize: 13, height: 1.4);

/// Markers of all layers within [km] of [p], nearest first.
List<UnifiedMapMarker> markerInDerNaehe(List<UnifiedMapMarker> alle, LatLng p,
    {double km = 60}) {
  const d = Distance();
  final seen = <String>{};
  final out = [
    for (final m in alle)
      if (d.as(LengthUnit.Kilometer, p, m.position) <= km &&
          seen.add('${m.layerId}|${m.name}'))
        m,
  ]..sort((a, b) => d
      .as(LengthUnit.Meter, p, a.position)
      .compareTo(d.as(LengthUnit.Meter, p, b.position)));
  return out;
}

/// Events up to and including [jahr], oldest first.
List<OrtEreignis> ereignisseBis(List<OrtEreignis> alle, int jahr) => [
      for (final e in alle)
        if (e.jahr <= jahr) e
    ]..sort((a, b) => a.jahr.compareTo(b.jahr));

class WissenskarteBlatt extends StatefulWidget {
  const WissenskarteBlatt({
    super.key,
    required this.name,
    required this.ort,
    required this.marker,
    this.suchName,
    this.initialWissen,
    this.initialKarten,
    this.service,
  });

  final String name;
  final LatLng ort;

  /// Name to search old maps for, if it differs from [name].
  final String? suchName;

  /// All markers of the map; the nearby ones are picked here.
  final List<UnifiedMapMarker> marker;
  final OrtWissen? initialWissen;
  final List<WissenBild>? initialKarten;
  final WeltenWissenService? service;

  @override
  State<WissenskarteBlatt> createState() => _WissenskarteBlattState();
}

class _WissenskarteBlattState extends State<WissenskarteBlatt> {
  late final WeltenWissenService _svc = widget.service ?? WeltenWissenService();
  OrtWissen? _wissen;
  List<WissenBild>? _karten;
  String? _error;
  String? _kartenError;
  bool _kartenBusy = false;
  int? _jahr;

  @override
  void initState() {
    super.initState();
    _wissen = widget.initialWissen;
    _karten = widget.initialKarten;
    if (_wissen == null) _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final w = await _svc.ort(widget.ort.latitude, widget.ort.longitude);
      if (mounted) setState(() => _wissen = w);
    } on WissenNetError catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _loadKarten() async {
    setState(() {
      _kartenBusy = true;
      _kartenError = null;
    });
    try {
      final k = await _svc.alteKarten(widget.suchName ?? widget.name);
      if (mounted) setState(() => _karten = k);
    } on WissenNetError catch (e) {
      if (mounted) setState(() => _kartenError = e.message);
    } finally {
      if (mounted) setState(() => _kartenBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nahe = markerInDerNaehe(widget.marker, widget.ort);
    final w = _wissen;
    final now = DateTime.now().year;
    final years = [
      for (final e in w?.ereignisse ?? const <OrtEreignis>[]) e.jahr
    ];
    final minYear = years.isEmpty ? now : years.reduce((a, b) => a < b ? a : b);
    final jahr = (_jahr ?? now).clamp(minYear, now);
    final events = ereignisseBis(w?.ereignisse ?? const [], jahr);
    final karten = _karten;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, scroll) => DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0xFF0F0D0B),
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Text(widget.name,
                style: const TextStyle(color: Colors.white, fontSize: 21)),
            const SizedBox(height: 4),
            const Text('Alles an diesem Ort, aus allen vier Welten.',
                style: _soft),
            const WissenTitel('Aus den Welten'),
            if (nahe.isEmpty)
              const Text(
                  'In der Nähe ist noch nichts aus den Welten '
                  'verzeichnet.',
                  style: _text),
            for (final m in nahe.take(12))
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Icon(MapLayers.byId(m.layerId).icon,
                    color: MapLayers.byId(m.layerId).color),
                title: Text(m.name,
                    style: const TextStyle(color: Colors.white, fontSize: 15)),
                subtitle: Text(
                    '${MapLayers.byId(m.layerId).label} · '
                    '${const Distance().as(LengthUnit.Kilometer, widget.ort, m.position).round()} km',
                    style: _soft),
              ),
            const WissenTitel('Geschichte des Ortes'),
            if (_error != null) WissenFehler(_error!, onRetry: _load),
            if (w == null && _error == null)
              const WissenLaden('Ich frage Wikipedia und Wikidata …'),
            if (w != null && w.ereignisse.isNotEmpty) ...[
              Text('Zeitregler: bis ${jahrText(jahr)}',
                  style: const TextStyle(color: Colors.white, fontSize: 15)),
              if (minYear < now)
                Slider(
                  min: minYear.toDouble(),
                  max: now.toDouble(),
                  value: jahr.toDouble(),
                  label: jahrText(jahr),
                  divisions: (now - minYear).clamp(1, 400),
                  onChanged: (v) => setState(() => _jahr = v.round()),
                ),
              if (events.isEmpty)
                const Text('Bis zu diesem Jahr ist hier nichts verzeichnet.',
                    style: _text),
              for (var i = 0; i < events.length; i++)
                ZeitPunktZeile(
                  label: jahrText(events[i].jahr),
                  text: events[i].entstanden
                      ? '${events[i].titel} entsteht'
                      : events[i].beschreibung.isEmpty
                          ? events[i].titel
                          : '${events[i].titel}: ${events[i].beschreibung}',
                  quelle: events[i].quelle,
                  url: events[i].url,
                  beleg: events[i].quelle == 'Wikidata'
                      ? Beleg.belegt
                      : Beleg.berichtet,
                  last: i == events.length - 1,
                ),
            ],
            if (w != null && w.ereignisse.isEmpty)
              const Text(
                  'Zu diesem Ort fanden sich keine datierten '
                  'Ereignisse.',
                  style: _text),
            if (w != null && w.artikel.isNotEmpty) ...[
              const WissenTitel('In der Nähe auf Wikipedia'),
              for (final a in w.artikel.take(8))
                QuelleLink(
                    '${a.titel} (${(a.entfernung / 1000).toStringAsFixed(1)} km)',
                    a.url),
            ],
            const WissenTitel('Alte Karten'),
            if (karten == null && !_kartenBusy)
              OutlinedButton.icon(
                onPressed: _loadKarten,
                icon: const Icon(Icons.map),
                label: const Text('Historische Karten suchen'),
              ),
            if (_kartenBusy)
              const WissenLaden('Ich suche in Wikimedia Commons …'),
            if (_kartenError != null)
              WissenFehler(_kartenError!, onRetry: _loadKarten),
            if (karten != null && karten.isEmpty)
              const Text(
                  'Zu diesem Ort gibt es dort keine freien alten '
                  'Karten.',
                  style: _text),
            if (karten != null && karten.isNotEmpty)
              SizedBox(
                height: 250,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final k in [
                      for (final k in karten)
                        if (k.jahr == null || k.jahr! <= jahr) k
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: WissenBildKarte(k),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
