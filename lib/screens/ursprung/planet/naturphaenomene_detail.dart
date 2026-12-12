import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:weltenbibliothek/widgets/wb/wb_satellite_map.dart';

import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/materie/osint_source_banner.dart';
import 'naturphaenomene_wissen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Naturphaenomene - data models (contract: /api/planet/events) and the detail
// page per EONET event (N2): track map, duration, GIBS satellite image, links.
// ─────────────────────────────────────────────────────────────────────────────

double? npDouble(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

/// Parses `YYYY-MM-DD` or a full ISO string; null when empty or invalid.
DateTime? npParseDate(Object? v) {
  final s = (v ?? '').toString().trim();
  if (s.isEmpty) return null;
  return DateTime.tryParse(s);
}

String _two(int n) => n.toString().padLeft(2, '0');

/// `12.03.2026`
String npFormatDate(DateTime d) => '${_two(d.day)}.${_two(d.month)}.${d.year}';

/// `YYYY-MM-DD` for API/GIBS parameters.
String npIsoDay(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

String npFormatCoords(double lat, double lon) {
  final ns = lat >= 0 ? 'N' : 'S';
  final ew = lon >= 0 ? 'O' : 'W';
  return '${lat.abs().toStringAsFixed(2)}° $ns, '
      '${lon.abs().toStringAsFixed(2)}° $ew';
}

bool npValidLatLon(double? lat, double? lon) =>
    lat != null &&
    lon != null &&
    lat >= -90 &&
    lat <= 90 &&
    lon >= -180 &&
    lon <= 180;

/// German number with comma (`4,5`).
String npNum(double v, {int digits = 1}) =>
    v.toStringAsFixed(digits).replaceAll('.', ',');

/// Saffir-Simpson class for a sustained wind speed in knots.
String saffirSimpsonLabel(double kts) {
  if (kts >= 137) return 'Kategorie 5';
  if (kts >= 113) return 'Kategorie 4';
  if (kts >= 96) return 'Kategorie 3';
  if (kts >= 83) return 'Kategorie 2';
  if (kts >= 64) return 'Kategorie 1';
  if (kts >= 34) return 'Tropischer Sturm';
  return 'Tropisches Tief';
}

/// Human readable strength: wind in kn + km/h + class, or area / raw value.
String npMagnitudeText(double? value, String unit) {
  if (value == null) return '';
  final u = unit.trim().toLowerCase();
  if (u == 'kts' || u == 'kt' || u == 'kn') {
    final kmh = value * 1.852;
    return 'Wind ${value.round()} kn (${kmh.round()} km/h) · '
        '${saffirSimpsonLabel(value)}';
  }
  if (u == 'nm^2') return '${npNum(value, digits: 0)} NM²';
  if (u.isEmpty) return npNum(value);
  return '${npNum(value)} $unit';
}

class EventTrackPoint {
  const EventTrackPoint({
    required this.date,
    required this.lat,
    required this.lon,
    this.magnitude,
    this.unit = '',
  });

  final DateTime? date;
  final double lat;
  final double lon;
  final double? magnitude;
  final String unit;

  static EventTrackPoint? fromJson(Map<String, dynamic> j) {
    final lat = npDouble(j['lat']);
    final lon = npDouble(j['lon']);
    if (!npValidLatLon(lat, lon)) return null;
    return EventTrackPoint(
      date: npParseDate(j['date']),
      lat: lat!,
      lon: lon!,
      magnitude: npDouble(j['magnitude']),
      unit: (j['unit'] ?? '').toString(),
    );
  }
}

class EventLink {
  const EventLink(this.name, this.url);
  final String name;
  final String url;
}

/// One EONET event as delivered by `/api/planet/events`.
class NatureEvent {
  const NatureEvent({
    required this.id,
    required this.title,
    required this.category,
    required this.categoryDe,
    required this.start,
    required this.last,
    required this.lat,
    required this.lon,
    required this.track,
    required this.magnitude,
    required this.unit,
    required this.links,
  });

  final String id;
  final String title;
  final String category;
  final String categoryDe;
  final DateTime? start;
  final DateTime? last;
  final double? lat;
  final double? lon;
  final List<EventTrackPoint> track;
  final double? magnitude;
  final String unit;
  final List<EventLink> links;

  PhenomenonKind get kind => phenomenonKindFor(category);
  bool get hasPosition => npValidLatLon(lat, lon);

  static NatureEvent fromJson(Map<String, dynamic> j) {
    final rawTrack = j['track'];
    final track = <EventTrackPoint>[];
    if (rawTrack is List) {
      for (final t in rawTrack.whereType<Map>()) {
        final p = EventTrackPoint.fromJson(Map<String, dynamic>.from(t));
        if (p != null) track.add(p);
      }
    }
    final rawLinks = j['links'];
    final links = <EventLink>[];
    if (rawLinks is List) {
      for (final l in rawLinks.whereType<Map>()) {
        final url = (l['url'] ?? '').toString();
        if (url.startsWith('https://') || url.startsWith('http://')) {
          final name = (l['name'] ?? '').toString();
          links.add(EventLink(name.isEmpty ? url : name, url));
        }
      }
    }
    final titleDe = (j['titleDe'] ?? '').toString();
    return NatureEvent(
      id: (j['id'] ?? '').toString(),
      title: titleDe.isNotEmpty ? titleDe : (j['title'] ?? '').toString(),
      category: (j['category'] ?? '').toString(),
      categoryDe: (j['categoryDe'] ?? '').toString(),
      start: npParseDate(j['start']),
      last: npParseDate(j['last']),
      lat: npDouble(j['lat']),
      lon: npDouble(j['lon']),
      track: track,
      magnitude: npDouble(j['magnitude']),
      unit: (j['unit'] ?? '').toString(),
      links: links,
    );
  }

  String get magnitudeText => npMagnitudeText(magnitude, unit);

  /// "seit 3 Tagen" / "12.03.2026 - 15.03.2026 (4 Tage)".
  String get durationText {
    final s = start;
    final l = last ?? start;
    if (s == null || l == null) return '';
    final days = l.difference(s).inDays + 1;
    if (days <= 1) return npFormatDate(s);
    return '${npFormatDate(s)} - ${npFormatDate(l)} ($days Tage)';
  }
}

/// Opens an http(s) link outside the app; shows a calm hint on failure.
Future<void> npOpenLink(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) return;
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    ok = false;
  }
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Link konnte nicht geöffnet werden.')),
    );
  }
}

/// NASA GIBS snapshot URL (MODIS Terra true colour) around a point.
String gibsSnapshotUrl(double lat, double lon, DateTime day) {
  double c(double v, double lo, double hi) => v < lo ? lo : (v > hi ? hi : v);
  final minLat = c(lat - 2, -90, 90);
  final maxLat = c(lat + 2, -90, 90);
  final minLon = c(lon - 2, -180, 180);
  final maxLon = c(lon + 2, -180, 180);
  return 'https://wvs.earthdata.nasa.gov/api/v1/snapshot'
      '?REQUEST=GetSnapshot'
      '&LAYERS=MODIS_Terra_CorrectedReflectance_TrueColor'
      '&CRS=EPSG:4326'
      '&TIME=${npIsoDay(day)}'
      '&BBOX=${minLat.toStringAsFixed(3)},${minLon.toStringAsFixed(3)},'
      '${maxLat.toStringAsFixed(3)},${maxLon.toStringAsFixed(3)}'
      '&FORMAT=image/jpeg&WIDTH=600&HEIGHT=600';
}

/// Satellite image of the place; on error retries one day earlier, then shows
/// a quiet note instead of a broken image.
class GibsSatelliteImage extends StatelessWidget {
  const GibsSatelliteImage({
    super.key,
    required this.lat,
    required this.lon,
    required this.day,
  });

  final double lat;
  final double lon;
  final DateTime day;

  Widget _loading(Widget child, ImageChunkEvent? progress) {
    if (progress == null) return child;
    return const ColoredBox(
      color: Color(0xFF14100D),
      child: Center(
        child: Text('Satellitenbild wird geladen …',
            style: TextStyle(color: kNpMuted, fontSize: 14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final earlier = day.subtract(const Duration(days: 1));
    return Semantics(
      image: true,
      label: 'Satellitenbild der Region um ${npFormatCoords(lat, lon)}',
      child: AspectRatio(
        aspectRatio: 1,
        child: Image.network(
          gibsSnapshotUrl(lat, lon, day),
          fit: BoxFit.cover,
          loadingBuilder: (_, child, p) => _loading(child, p),
          errorBuilder: (_, __, ___) => Image.network(
            gibsSnapshotUrl(lat, lon, earlier),
            fit: BoxFit.cover,
            loadingBuilder: (_, child, p) => _loading(child, p),
            errorBuilder: (_, __, ___) => const ColoredBox(
              color: Color(0xFF14100D),
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Satellitenbild derzeit nicht verfügbar '
                    '(keine Verbindung oder Bild noch nicht bereit).',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kNpMuted, fontSize: 14),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Detail page for one EONET event (N2 + N4).
class NatureEventDetailScreen extends StatelessWidget {
  const NatureEventDetailScreen({super.key, required this.event});

  final NatureEvent event;

  @override
  Widget build(BuildContext context) {
    final kind = event.kind;
    final points = event.track;
    final last = event.last ?? event.start;
    final pos = event.hasPosition
        ? LatLng(event.lat!, event.lon!)
        : (points.isNotEmpty
            ? LatLng(points.last.lat, points.last.lon)
            : null);

    return WBScaffold(
      world: WBWorld.ursprung,
      backgroundColor: kNpBg,
      appBar: WBGlassAppBar(
        world: WBWorld.ursprung,
        titleWidget: Row(children: [
          Icon(kind.icon, color: kind.color, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(event.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(event.title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  height: 1.3,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _Tag(
                text: event.categoryDe.isNotEmpty
                    ? event.categoryDe
                    : kind.label,
                color: kind.color),
            if (event.magnitudeText.isNotEmpty)
              _Tag(text: event.magnitudeText, color: kNpCyan),
          ]),
          const SizedBox(height: 14),
          _facts(pos),
          const SizedBox(height: 14),
          if (pos != null) ...[
            _sectionTitle('Verlauf auf der Karte'),
            _trackMap(context, kind, pos),
            const SizedBox(height: 6),
            if (points.length > 1) _trackList(points),
            const SizedBox(height: 14),
          ],
          if (pos != null && last != null) ...[
            _sectionTitle('Satellitenbild vom ${npFormatDate(last)}'),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: GibsSatelliteImage(
                  lat: pos.latitude, lon: pos.longitude, day: last),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 6, bottom: 14),
              child: Text(
                'Bildnachweis: NASA GIBS / MODIS Terra (Echtfarben, '
                'Ausschnitt ca. 4° × 4°). Wolken können den Ort verdecken.',
                style: TextStyle(color: kNpMuted, fontSize: 14, height: 1.4),
              ),
            ),
          ],
          PhenomenonInfoCard(kind: kind, initiallyExpanded: true),
          if (event.links.isNotEmpty) ...[
            _sectionTitle('Quellen zu diesem Ereignis'),
            ...event.links.map((l) => _linkTile(context, l)),
            const SizedBox(height: 12),
          ],
          const OsintSourceBanner(
            source: 'Ereignisdaten: NASA Earth Observatory Natural Event '
                'Tracker (EONET). Satellitenbild: NASA Global Imagery '
                'Browse Services (GIBS), Sensor MODIS auf dem Satelliten '
                'Terra. Karte: Sentinel-2 cloudless von EOX.',
            accent: kNpCyan,
            sources: [
              OsintSource('NASA EONET', 'https://eonet.gsfc.nasa.gov'),
              OsintSource('NASA GIBS', 'https://www.earthdata.nasa.gov/gibs'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t,
            style: const TextStyle(
                color: kNpCyan, fontSize: 15, fontWeight: FontWeight.w600)),
      );

  Widget _facts(LatLng? pos) {
    final rows = <Widget>[
      if (event.durationText.isNotEmpty)
        _fact(Icons.schedule_rounded, 'Dauer', event.durationText),
      if (event.last != null)
        _fact(Icons.timeline_rounded, 'Letzte Meldung',
            npFormatDate(event.last!)),
      if (pos != null)
        _fact(Icons.public_rounded, 'Letzte Position',
            npFormatCoords(pos.latitude, pos.longitude)),
      if (event.magnitudeText.isNotEmpty)
        _fact(Icons.info_outline_rounded, 'Stärke', event.magnitudeText),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.ursprung,
        color: kNpSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kNpCyan.withValues(alpha: 0.22)),
      ),
      child: Column(children: rows),
    );
  }

  Widget _fact(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: kNpCyan, size: 16),
          const SizedBox(width: 10),
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(color: kNpMuted, fontSize: 14)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    color: Colors.white, fontSize: 14, height: 1.35)),
          ),
        ]),
      );

  Widget _trackMap(BuildContext context, PhenomenonKind kind, LatLng pos) {
    final pts = event.track.map((p) => LatLng(p.lat, p.lon)).toList();
    final distinct = <String>{
      for (final p in pts)
        '${p.latitude.toStringAsFixed(3)},${p.longitude.toStringAsFixed(3)}'
    };
    final fit = distinct.length >= 2;
    return Semantics(
      label: 'Karte mit dem Verlauf des Ereignisses, '
          '${event.track.length} Messpunkte',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 280,
          child: FlutterMap(
            options: MapOptions(
              initialCenter: pos,
              initialZoom: 4.5,
              initialCameraFit: fit
                  ? CameraFit.coordinates(
                      coordinates: pts,
                      padding: const EdgeInsets.fromLTRB(40, 40, 50, 40),
                    )
                  : null,
              minZoom: 1,
              maxZoom: 12,
              backgroundColor: kNpBg,
            ),
            children: [
              ...wbSatelliteLayers(context),
              if (pts.length >= 2)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: pts,
                      strokeWidth: 3,
                      color: kind.color.withValues(alpha: 0.85),
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  for (var i = 0; i < pts.length - 1; i++)
                    Marker(
                      point: pts[i],
                      width: 12,
                      height: 12,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: kind.color,
                          border: Border.all(color: Colors.white70, width: 1.5),
                        ),
                      ),
                    ),
                  Marker(
                    point: pos,
                    width: 46,
                    height: 46,
                    child: WBMapPin(color: kind.color, icon: kind.icon),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _trackList(List<EventTrackPoint> points) {
    final sorted = List<EventTrackPoint>.from(points.reversed);
    return Container(
      decoration: WBBoxDecoration(
        world: WBWorld.ursprung,
        color: kNpSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kNpCyan.withValues(alpha: 0.18)),
      ),
      child: Theme(
        data: ThemeData.dark().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: kNpCyan,
          collapsedIconColor: kNpCyan,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          title: Text('Messpunkte (${points.length}), neueste zuerst',
              style: const TextStyle(color: Colors.white, fontSize: 14)),
          children: [
            for (final p in sorted)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 92,
                        child: Text(
                            p.date != null ? npFormatDate(p.date!) : '-',
                            style: const TextStyle(
                                color: kNpMuted, fontSize: 14)),
                      ),
                      Expanded(
                        child: Text(
                          [
                            npFormatCoords(p.lat, p.lon),
                            if (p.magnitude != null)
                              npMagnitudeText(p.magnitude, p.unit),
                          ].join('\n'),
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14, height: 1.35),
                        ),
                      ),
                    ]),
              ),
          ],
        ),
      ),
    );
  }

  Widget _linkTile(BuildContext context, EventLink l) {
    return Semantics(
      button: true,
      label: 'Quelle öffnen: ${l.name}',
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: WBBoxDecoration(
          world: WBWorld.ursprung,
          color: kNpSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: kNpCyan.withValues(alpha: 0.22)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => npOpenLink(context, l.url),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              Expanded(
                child: Text(l.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 14)),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.open_in_new_rounded, color: kNpCyan, size: 18),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 14, fontWeight: FontWeight.w600)),
    );
  }
}
