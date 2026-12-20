// The ley lines of the world maps: an esoteric tradition, not a measured
// physical phenomenon; the app says so wherever they can be switched on.
//
// Every line runs right round the globe and closes, so none of them ends in
// the middle of the map. Between the named places the line follows the
// shortest way over the sphere (great circle); on a flat map that looks like
// a soft curve.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Beyond this latitude a Mercator map has no picture.
const _rand = 85.0;

/// A named line with the places tradition puts on it.
class LeyLinie {
  const LeyLinie({
    required this.name,
    required this.text,
    required this.orte,
    required this.punkte,
    required this.farbe,
    this.geschwungen = false,
    this.gitter = false,
  });

  final String name;

  /// Who describes the line, and what is said about it.
  final String text;

  /// Names of the places on the line, in order.
  final List<String> orte;
  final List<LatLng> punkte;
  final Color farbe;

  /// Drawn as a soft closed curve instead of the shortest way.
  final bool geschwungen;

  /// Part of the world grid: drawn thin and without a glow.
  final bool gitter;

  /// The whole line round the globe, cut where the map ends.
  List<List<LatLng>> get wege =>
      leyTeilen(geschwungen ? leyKurve(punkte) : leyKreis(punkte));
}

class _V {
  const _V(this.x, this.y, this.z);

  factory _V.ort(LatLng p) {
    final b = p.latitude * math.pi / 180, l = p.longitude * math.pi / 180;
    return _V(math.cos(b) * math.cos(l), math.cos(b) * math.sin(l),
        math.sin(b));
  }

  final double x, y, z;

  _V operator +(_V o) => _V(x + o.x, y + o.y, z + o.z);
  _V operator *(double f) => _V(x * f, y * f, z * f);
  double punkt(_V o) => x * o.x + y * o.y + z * o.z;

  _V get eins => this * (1 / math.sqrt(punkt(this)));

  LatLng get ort {
    final e = eins;
    return LatLng(math.asin(e.z.clamp(-1.0, 1.0)) * 180 / math.pi,
        math.atan2(e.y, e.x) * 180 / math.pi);
  }
}

/// Shortest way from [a] to [b] in steps of about two degrees, without [b].
List<LatLng> _bogen(_V a, _V b) {
  final w = math.acos(a.punkt(b).clamp(-1.0, 1.0));
  if (w < 1e-9) return [a.ort];
  final n = math.max(1, (w * 180 / math.pi / 2).ceil());
  return [
    for (var i = 0; i < n; i++)
      (a * math.sin(w * (1 - i / n)) + b * math.sin(w * i / n)).ort,
  ];
}

/// Closed line through all [punkte] and on round the back of the globe.
List<LatLng> leyKreis(List<LatLng> punkte) {
  final v = [for (final p in punkte) _V.ort(p)];
  if (v.length < 2) return punkte;
  var bogen = 0.0;
  for (var i = 0; i < v.length - 1; i++) {
    bogen += math.acos(v[i].punkt(v[i + 1]).clamp(-1.0, 1.0));
  }
  // A short line goes home round the back, over the point opposite its
  // middle. One that already spans half the globe just closes the gap.
  final weg = [
    ...v,
    if (bogen < math.pi) (v.first + v.last).eins * -1,
    v.first,
  ];
  return [
    for (var i = 0; i < weg.length - 1; i++) ..._bogen(weg[i], weg[i + 1]),
    v.first.ort,
  ];
}

/// Closed soft curve (Catmull-Rom) through all [punkte].
List<LatLng> leyKurve(List<LatLng> punkte) {
  final v = [for (final p in punkte) _V.ort(p)];
  final n = v.length;
  if (n < 3) return leyKreis(punkte);
  const schritte = 40;
  final aus = <LatLng>[];
  for (var i = 0; i < n; i++) {
    final a = v[(i - 1 + n) % n], b = v[i];
    final c = v[(i + 1) % n], d = v[(i + 2) % n];
    for (var s = 0; s < schritte; s++) {
      final t = s / schritte, t2 = t * t, t3 = t2 * t;
      aus.add((a * (-t3 + 2 * t2 - t) +
              b * (3 * t3 - 5 * t2 + 2) +
              c * (-3 * t3 + 4 * t2 + t) +
              d * (t3 - t2))
          .ort);
    }
  }
  return [...aus, aus.first];
}

/// Cuts a line at the date line and near the poles. Each piece is carried on
/// to the very edge of the map, so no gap is left there.
List<List<LatLng>> leyTeilen(List<LatLng> punkte) {
  final teile = <List<LatLng>>[];
  var teil = <LatLng>[];
  void fertig() {
    if (teil.length > 1) teile.add(teil);
    teil = <LatLng>[];
  }

  // Where the way from [innen] to [aussen] crosses the upper or lower edge.
  LatLng kante(LatLng innen, LatLng aussen) {
    final rand = aussen.latitude < 0 ? -_rand : _rand;
    final f = (rand - innen.latitude) / (aussen.latitude - innen.latitude);
    var d = aussen.longitude - innen.longitude;
    if (d.abs() > 180) d += d < 0 ? 360 : -360;
    return LatLng(rand, (innen.longitude + d * f).clamp(-180.0, 180.0));
  }

  LatLng? davor;
  for (final p in punkte) {
    final v0 = davor;
    davor = p;
    if (p.latitude.abs() > _rand) {
      if (teil.isNotEmpty) teil.add(kante(teil.last, p));
      fertig();
      continue;
    }
    if (v0 != null && v0.latitude.abs() > _rand) teil.add(kante(p, v0));
    if (teil.isNotEmpty) {
      final v = teil.last;
      final d = p.longitude - v.longitude;
      if (d.abs() > 180) {
        final ost = d < 0; // leaves the map in the east
        final rand = ost ? 180.0 : -180.0;
        final ganz = d + (ost ? 360 : -360);
        final f = ganz == 0 ? 0.0 : (rand - v.longitude) / ganz;
        final b = v.latitude + (p.latitude - v.latitude) * f;
        teil.add(LatLng(b, rand));
        fertig();
        teil.add(LatLng(b, -rand));
      }
    }
    teil.add(p);
  }
  fertig();
  return teile;
}

const _gold = Color(0xFFFFD66B);
const _rosa = Color(0xFFFF7BAC);
const _tuerkis = Color(0xFF5FE3E8);
const _violett = Color(0xFFC79BFF);
const _gruen = Color(0xFF8FE388);
const _orange = Color(0xFFFFA45C);
const _blau = Color(0xFF7FB8FF);
const _weiss = Color(0xFFF3ECFF);

/// The lines named in the literature on ley lines.
const leyLinien = <LeyLinie>[
  LeyLinie(
    name: 'Apollo-Michael-Achse',
    text: 'Von der irischen Felseninsel Skellig Michael bis zum Berg Karmel '
        'reihen sich sieben Heiligtümer des Erzengels Michael und ältere '
        'Orte des Apollon aneinander. Jean Richer beschrieb die Reihe in den '
        '1960er Jahren, sein Bruder Lucien gab ihr 1977 den Namen.',
    orte: [
      'Skellig Michael',
      "St. Michael's Mount",
      'Mont-Saint-Michel',
      'Sacra di San Michele',
      "Monte Sant'Angelo",
      'Delphi',
      'Athen',
      'Delos',
      'Symi',
      'Berg Karmel',
    ],
    punkte: [
      LatLng(51.7710, -10.5405),
      LatLng(50.1169, -5.4776),
      LatLng(48.6360, -1.5115),
      LatLng(45.0975, 7.3429),
      LatLng(41.7081, 15.9536),
      LatLng(38.4824, 22.5010),
      LatLng(37.9715, 23.7267),
      LatLng(37.4000, 25.2670),
      LatLng(36.5553, 27.8480),
      LatLng(32.8275, 34.9701),
    ],
    farbe: _gold,
  ),
  LeyLinie(
    name: 'St.-Michael-Linie',
    text: 'Die bekannteste Linie Englands. John Michell zog sie 1969 vom '
        "St. Michael's Mount über Glastonbury und Avebury bis an die Küste "
        'von Norfolk, entlang vieler Michaelskirchen.',
    orte: [
      "St. Michael's Mount",
      'The Hurlers',
      'Burrow Mump',
      'Glastonbury Tor',
      'Avebury',
      'Bury St Edmunds',
      'Hopton',
    ],
    punkte: [
      LatLng(50.1169, -5.4776),
      LatLng(50.5166, -4.4583),
      LatLng(51.0700, -2.9170),
      LatLng(51.1448, -2.6986),
      LatLng(51.4286, -1.8542),
      LatLng(52.2438, 0.7180),
      LatLng(52.5300, 1.7300),
    ],
    farbe: _orange,
  ),
  LeyLinie(
    name: 'Glastonbury, Stonehenge, Canterbury',
    text: 'John Michell verlängerte die Achse der Abtei von Glastonbury nach '
        'Osten. Sie trifft Stonehenge und weiter östlich Canterbury.',
    orte: ['Glastonbury Abbey', 'Stonehenge', 'Canterbury'],
    punkte: [
      LatLng(51.1466, -2.7146),
      LatLng(51.1789, -1.8262),
      LatLng(51.2798, 1.0830),
    ],
    farbe: _gruen,
  ),
  LeyLinie(
    name: 'Weltkreis der alten Stätten',
    text: 'Jim Alison und andere beschreiben einen Kreis um die ganze Erde, '
        'auf oder nahe dem die Osterinsel, Nazca, Ollantaytambo, Siwa, Gizeh, '
        'Petra, Persepolis und Preah Vihear liegen.',
    orte: [
      'Osterinsel',
      'Nazca',
      'Ollantaytambo',
      'Siwa',
      'Gizeh',
      'Petra',
      'Persepolis',
      'Khajuraho',
      'Preah Vihear',
    ],
    punkte: [
      LatLng(-27.1127, -109.3497),
      LatLng(-14.7390, -75.1300),
      LatLng(-13.2580, -72.2630),
      LatLng(29.2000, 25.5000),
      LatLng(29.9792, 31.1342),
      LatLng(30.3285, 35.4444),
      LatLng(29.9355, 52.8915),
      LatLng(24.8518, 79.9199),
      LatLng(14.3900, 104.6800),
    ],
    farbe: _tuerkis,
  ),
  LeyLinie(
    name: 'Kailash-Stonehenge-Linie',
    text: 'In der russischen Esoterik, vor allem bei Ernst Muldaschew, gilt '
        'der Berg Kailash als Mitte eines Netzes. Eine seiner Linien führt '
        'nach Stonehenge.',
    orte: ['Stonehenge', 'Kailash'],
    punkte: [LatLng(51.1789, -1.8262), LatLng(31.0667, 81.3125)],
    farbe: _violett,
  ),
  LeyLinie(
    name: 'Pariser Meridian (Rosenlinie)',
    text: 'Der alte Nullmeridian Frankreichs durch die Sternwarte von Paris. '
        'In der Überlieferung um den Heiligen Gral wird er zur Rosenlinie.',
    orte: ['Dünkirchen', 'Paris', 'Rennes-les-Bains', 'Barcelona'],
    punkte: [
      LatLng(51.0340, 2.3372),
      LatLng(48.8363, 2.3372),
      LatLng(42.9200, 2.3372),
      LatLng(41.3900, 2.3372),
    ],
    farbe: _rosa,
  ),
  LeyLinie(
    name: 'Landelinie nach Sitchin',
    text: 'Zecharia Sitchin zog eine Linie vom Ararat über Baalbek zu den '
        'Pyramiden von Gizeh und deutete sie als Anflugweg der Anunnaki.',
    orte: ['Ararat', 'Baalbek', 'Gizeh'],
    punkte: [
      LatLng(39.7020, 44.2990),
      LatLng(34.0069, 36.2039),
      LatLng(29.9792, 31.1342),
    ],
    farbe: _blau,
  ),
  LeyLinie(
    name: 'Regenbogenschlange',
    text: 'Eine der beiden großen Drachenlinien nach Robert Coon. Sie windet '
        'sich einmal um die Erde und kreuzt die Gefiederte Schlange am '
        'Titicacasee und auf Bali.',
    orte: ['Titicacasee', 'Glastonbury', 'Delphi', 'Gizeh', 'Bali', 'Uluru'],
    punkte: [
      LatLng(-15.9254, -69.3354),
      LatLng(51.1448, -2.6986),
      LatLng(38.4824, 22.5010),
      LatLng(29.9792, 31.1342),
      LatLng(-8.3433, 115.5071),
      LatLng(-25.3444, 131.0369),
    ],
    farbe: _rosa,
    geschwungen: true,
  ),
  LeyLinie(
    name: 'Gefiederte Schlange',
    text: 'Die zweite große Drachenlinie nach Robert Coon. Sie führt von den '
        'Anden über Mexiko, den Mount Shasta und Hawaii zum Fuji und über '
        'Bali zurück.',
    orte: [
      'Titicacasee',
      'Teotihuacán',
      'Mount Shasta',
      'Haleakala',
      'Fuji',
      'Bali',
    ],
    punkte: [
      LatLng(-15.9254, -69.3354),
      LatLng(19.6925, -98.8438),
      LatLng(41.4099, -122.1949),
      LatLng(20.7097, -156.2533),
      LatLng(35.3606, 138.7274),
      LatLng(-8.3433, 115.5071),
    ],
    farbe: _gruen,
    geschwungen: true,
  ),
];

/// The world grid after Becker and Hagens: the fifteen great circles of an
/// icosahedron with one corner at the pole and one above Gizeh.
final List<LeyLinie> leyWeltgitter = _weltgitter();

List<LeyLinie> _weltgitter() {
  const breite = 26.565051;
  final ecken = [
    _V.ort(const LatLng(90, 0)),
    for (var i = 0; i < 5; i++) _V.ort(LatLng(breite, _laenge(31.13 + 72 * i))),
    for (var i = 0; i < 5; i++)
      _V.ort(LatLng(-breite, _laenge(67.13 + 72 * i))),
    _V.ort(const LatLng(-90, 0)),
  ];
  final achsen = <_V>[];
  for (var i = 0; i < ecken.length; i++) {
    for (var j = i + 1; j < ecken.length; j++) {
      // Neighbouring corners are about 63 degrees apart.
      if (ecken[i].punkt(ecken[j]) < 0.4) continue;
      final m = (ecken[i] + ecken[j]).eins;
      if (achsen.every((a) => a.punkt(m).abs() < 0.999)) achsen.add(m);
    }
  }
  return [
    for (final (i, a) in achsen.indexed)
      LeyLinie(
        name: 'Weltgitter, Kreis ${i + 1} von ${achsen.length}',
        text: 'William Becker und Bethe Hagens legten in den 1980er Jahren '
            'ein Gitter aus großen Kreisen um die Erde, ausgerichtet an '
            'Gizeh. Vorläufer sind Iwan Sanderson und die russischen '
            'Forscher Gontscharow, Morosow und Makarow.',
        orte: const [],
        punkte: _quer(a),
        farbe: _weiss,
        gitter: true,
      ),
  ];
}

double _laenge(double l) => (l + 180) % 360 - 180;

/// Two points a quarter turn apart on the circle square to [achse].
List<LatLng> _quer(_V achse) {
  final hilf =
      achse.z.abs() < 0.9 ? const _V(0, 0, 1) : const _V(1, 0, 0);
  final a = (hilf + achse * -hilf.punkt(achse)).eins;
  final b = _V(achse.y * a.z - achse.z * a.y, achse.z * a.x - achse.x * a.z,
      achse.x * a.y - achse.y * a.x);
  return [a.ort, b.ort];
}

/// Map layer with all lines: a wide faint glow, a narrower one and a bright
/// core. A tap explains the line.
class LeyLinienLage extends StatefulWidget {
  const LeyLinienLage({super.key, required this.onLinie});

  final void Function(LeyLinie linie) onLinie;

  @override
  State<LeyLinienLage> createState() => _LeyLinienLageState();
}

class _LeyLinienLageState extends State<LeyLinienLage> {
  final LayerHitNotifier<LeyLinie> _treffer = ValueNotifier(null);
  static List<Polyline<LeyLinie>>? _linien;

  static List<Polyline<LeyLinie>> _bauen() {
    Polyline<LeyLinie> strich(
            LeyLinie l, List<LatLng> weg, double breite, Color farbe) =>
        Polyline<LeyLinie>(
          points: weg,
          strokeWidth: breite,
          color: farbe,
          strokeCap: StrokeCap.round,
          strokeJoin: StrokeJoin.round,
          hitValue: l,
        );
    return [
      for (final l in leyWeltgitter)
        for (final w in l.wege) ...[
          strich(l, w, 4, l.farbe.withValues(alpha: 0.07)),
          strich(l, w, 0.8, l.farbe.withValues(alpha: 0.38)),
        ],
      for (final l in leyLinien)
        for (final w in l.wege) ...[
          strich(l, w, 12, l.farbe.withValues(alpha: 0.10)),
          strich(l, w, 6, l.farbe.withValues(alpha: 0.20)),
          strich(l, w, 2.4, l.farbe.withValues(alpha: 0.85)),
          strich(l, w, 0.9, Colors.white.withValues(alpha: 0.85)),
        ],
    ];
  }

  @override
  void dispose() {
    _treffer.dispose();
    super.dispose();
  }

  void _tippen() {
    final h = _treffer.value;
    if (h == null || h.hitValues.isEmpty) return;
    // A named line wins over the grid below it.
    widget.onLinie(h.hitValues
        .firstWhere((l) => !l.gitter, orElse: () => h.hitValues.first));
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: _tippen,
        child: PolylineLayer<LeyLinie>(
          hitNotifier: _treffer,
          polylines: _linien ??= _bauen(),
        ),
      );
}

/// What the tradition says about a line.
Future<void> leyLinieErklaeren(
    BuildContext context, LeyLinie l, Color flaeche) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: flaeche,
    isScrollControlled: true,
    builder: (_) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.name,
                style: TextStyle(
                    color: l.farbe, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(l.text,
                style: const TextStyle(
                    color: Colors.white, fontSize: 15, height: 1.5)),
            if (l.orte.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l.orte.join('  ·  '),
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 14, height: 1.5)),
            ],
            const SizedBox(height: 12),
            const Text(leyHinweis,
                style: TextStyle(
                    color: Colors.white60, fontSize: 14, height: 1.4)),
          ],
        ),
      ),
    ),
  );
}

const leyHinweis = 'Ley-Lines sind eine esoterische Überlieferung, '
    'keine gemessene Erscheinung.';
