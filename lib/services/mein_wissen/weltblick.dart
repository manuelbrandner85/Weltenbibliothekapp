// "Weltobservatorium": live data of the earth and the sky from free sources
// without keys. Reuses the routes the worker already has
//   /api/planet/quakes   USGS earthquakes
//   /api/intel/spaceweather  NOAA SWPC planetary Kp index
//   /api/planet/sky      ISS position (wheretheiss.at)
//   /api/planet/events   NASA EONET natural events
// plus Open-Meteo for the weather at one's own place (direct, no key), NASA
// EPIC for the photo of the earth (world_today.dart) and Wikipedia "In den
// Nachrichten" / "An diesem Tag" through /api/weltblick/wikipedia.
//
// Every panel loads on its own and says what went wrong; nothing is made up.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/api_config.dart';

class WeltblickFehler implements Exception {
  const WeltblickFehler(this.text);
  final String text;
  @override
  String toString() => text;
}

class Beben {
  const Beben({
    required this.staerke,
    required this.ort,
    required this.zeit,
    required this.tiefeKm,
    required this.tsunami,
    required this.url,
  });

  final double staerke;
  final String ort;
  final DateTime zeit;
  final double? tiefeKm;
  final bool tsunami;
  final String url;
}

class Weltraumwetter {
  const Weltraumwetter(this.kp, this.stufe, this.zeit, this.verlauf);

  final double kp;
  final String stufe;

  /// UTC time of the measurement, as sent ("2026-12-19 06:00").
  final String zeit;

  /// Oldest first, for the small chart.
  final List<double> verlauf;

  /// Plain words for the screen.
  String get bedeutung {
    if (kp >= 7)
      return 'Starker geomagnetischer Sturm. Polarlichter bis weit in den Süden möglich.';
    if (kp >= 5)
      return 'Geomagnetischer Sturm. Polarlichter im Norden Deutschlands möglich.';
    if (kp >= 4) return 'Das Magnetfeld der Erde ist unruhig.';
    return 'Das Magnetfeld der Erde ist ruhig.';
  }
}

class IssPosition {
  const IssPosition(
      this.lat, this.lon, this.hoeheKm, this.kmh, this.imSchatten);

  final double lat;
  final double lon;
  final double? hoeheKm;
  final double? kmh;
  final bool imSchatten;

  /// "über dem Pazifik, 12,3° N 140,1° W" without a map service: the rough
  /// area by coordinates.
  String get gebiet => grobesGebiet(lat, lon);
}

class Naturereignis {
  const Naturereignis(this.titel, this.art, this.datum, this.url);
  final String titel;
  final String art;
  final String datum;
  final String url;
}

class Wetter {
  const Wetter({
    required this.temperatur,
    required this.wind,
    required this.code,
    required this.tag,
    required this.zeit,
  });

  final double temperatur;
  final double wind;
  final int code;
  final bool tag;
  final String zeit;

  String get beschreibung => wetterText(code);
}

class WikiNachricht {
  const WikiNachricht(this.text, this.url);
  final String text;
  final String url;
}

class WikiTag {
  const WikiTag(this.jahr, this.text, this.url);
  final int jahr;
  final String text;
  final String url;
}

class WikiTagesblick {
  const WikiTagesblick(this.nachrichten, this.tag);
  final List<WikiNachricht> nachrichten;
  final List<WikiTag> tag;
}

/// WMO weather code in plain German.
String wetterText(int code) => switch (code) {
      0 => 'Klar',
      1 => 'Überwiegend klar',
      2 => 'Teils bewölkt',
      3 => 'Bedeckt',
      45 || 48 => 'Nebel',
      51 || 53 || 55 => 'Nieselregen',
      56 || 57 => 'Gefrierender Niesel',
      61 || 63 || 65 => 'Regen',
      66 || 67 => 'Gefrierender Regen',
      71 || 73 || 75 || 77 => 'Schnee',
      80 || 81 || 82 => 'Regenschauer',
      85 || 86 => 'Schneeschauer',
      95 => 'Gewitter',
      96 || 99 => 'Gewitter mit Hagel',
      _ => 'Wetter unbekannt',
    };

/// Rough area of a point, enough to imagine where the ISS is.
String grobesGebiet(double lat, double lon) {
  if (lat > 66) return 'über der Arktis';
  if (lat < -60) return 'über der Antarktis';
  bool zw(double v, double a, double b) => v >= a && v <= b;
  if (zw(lat, 35, 71) && zw(lon, -10, 40)) return 'über Europa';
  if (zw(lat, -35, 37) && zw(lon, -18, 51)) return 'über Afrika';
  if (zw(lat, 5, 77) && zw(lon, 40, 180)) return 'über Asien';
  if (zw(lat, -45, -10) && zw(lon, 112, 155)) return 'über Australien';
  if (zw(lat, 15, 72) && zw(lon, -168, -52)) return 'über Nordamerika';
  if (zw(lat, -56, 13) && zw(lon, -82, -34)) return 'über Südamerika';
  if (zw(lon, -70, 20)) return 'über dem Atlantik';
  if (zw(lon, 20, 120) && lat < 25) return 'über dem Indischen Ozean';
  return 'über dem Pazifik';
}

double? _d(Object? v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}');

String _grad(double v, String plus, String minus) =>
    '${v.abs().toStringAsFixed(1).replaceAll('.', ',')}° ${v >= 0 ? plus : minus}';

/// "52,5° N, 13,4° O"
String koordinaten(double lat, double lon) =>
    '${_grad(lat, 'N', 'S')}, ${_grad(lon, 'O', 'W')}';

List<Beben> lesePlanetBeben(Map<String, dynamic> j) {
  final out = <Beben>[];
  for (final r in (j['items'] as List? ?? const []).whereType<Map>()) {
    final mag = _d(r['mag']);
    final zeit = DateTime.tryParse('${r['time'] ?? ''}');
    if (mag == null || zeit == null) continue;
    out.add(Beben(
      staerke: mag,
      ort: '${r['placeDe'] ?? r['place'] ?? 'Ort unbekannt'}',
      zeit: zeit,
      tiefeKm: _d(r['depthKm']),
      tsunami: r['tsunami'] == true,
      url: '${r['url'] ?? ''}',
    ));
  }
  out.sort((a, b) => b.staerke.compareTo(a.staerke));
  return out;
}

Weltraumwetter? leseKp(Map<String, dynamic> j) {
  final items = (j['items'] as List? ?? const []).whereType<Map>().toList();
  if (items.isEmpty) return null;
  final neu = items.first;
  final kp = _d(neu['kp']);
  if (kp == null) return null;
  return Weltraumwetter(
    kp,
    '${neu['level'] ?? ''}',
    '${neu['time'] ?? ''}',
    [
      for (final r in items.reversed)
        if (_d(r['kp']) case final v?) v,
    ],
  );
}

IssPosition? leseIss(Map<String, dynamic> j) {
  final i = j['iss'];
  if (i is! Map) return null;
  final lat = _d(i['lat']);
  final lon = _d(i['lon']);
  if (lat == null || lon == null) return null;
  return IssPosition(lat, lon, _d(i['altitudeKm']), _d(i['velocityKmh']),
      i['visibility'] == 'eclipsed');
}

List<Naturereignis> leseEreignisse(Map<String, dynamic> j) => [
      for (final r in (j['items'] as List? ?? const []).whereType<Map>())
        Naturereignis(
          '${r['titleDe'] ?? r['title'] ?? ''}',
          '${r['categoryDe'] ?? ''}',
          '${r['last'] ?? ''}',
          (r['links'] is List && (r['links'] as List).isNotEmpty)
              ? '${((r['links'] as List).first as Map?)?['url'] ?? ''}'
              : '',
        ),
    ]..removeWhere((e) => e.titel.isEmpty);

Wetter? leseWetter(Map<String, dynamic> j) {
  final c = j['current'];
  if (c is! Map) return null;
  final t = _d(c['temperature_2m']);
  if (t == null) return null;
  return Wetter(
    temperatur: t,
    wind: _d(c['wind_speed_10m']) ?? 0,
    code: (_d(c['weather_code']) ?? -1).round(),
    tag: (_d(c['is_day']) ?? 1) >= 1,
    zeit: '${c['time'] ?? ''}',
  );
}

WikiTagesblick leseWiki(Map<String, dynamic> j) => WikiTagesblick(
      [
        for (final n
            in (j['nachrichten'] as List? ?? const []).whereType<Map>())
          if ('${n['text'] ?? ''}'.trim().isNotEmpty)
            WikiNachricht('${n['text']}'.trim(), '${n['url'] ?? ''}'),
      ],
      [
        for (final t in (j['tag'] as List? ?? const []).whereType<Map>())
          if (_d(t['jahr']) != null && '${t['text'] ?? ''}'.trim().isNotEmpty)
            WikiTag(_d(t['jahr'])!.round(), '${t['text']}'.trim(),
                '${t['url'] ?? ''}'),
      ],
    );

class WeltblickService {
  WeltblickService({http.Client? client, String? basis})
      : _client = client ?? http.Client(),
        _basis = basis ?? ApiConfig.workerUrl;

  static final WeltblickService instance = WeltblickService();

  final http.Client _client;
  final String _basis;

  Future<Map<String, dynamic>> _json(Uri uri, String name) async {
    http.Response res;
    try {
      res = await _client.get(uri).timeout(const Duration(seconds: 20));
    } catch (_) {
      throw WeltblickFehler(
          '$name ist gerade nicht erreichbar. Bitte prüfe dein Internet.');
    }
    if (res.statusCode != 200) {
      throw WeltblickFehler(
          '$name antwortet gerade nicht (${res.statusCode}).');
    }
    try {
      final d = jsonDecode(utf8.decode(res.bodyBytes));
      if (d is Map) {
        final m = Map<String, dynamic>.from(d);
        final fehler = m['error'];
        final leer = (m['items'] is List && (m['items'] as List).isEmpty) ||
            m['unavailable'] == true;
        if (fehler != null && leer) throw WeltblickFehler('$fehler');
        return m;
      }
    } on WeltblickFehler {
      rethrow;
    } catch (_) {
      // reported below
    }
    throw WeltblickFehler('$name hat unlesbare Daten geschickt.');
  }

  Uri _w(String pfad) => Uri.parse('$_basis$pfad');

  Future<List<Beben>> beben() async => lesePlanetBeben(await _json(
      _w('/api/planet/quakes?min=4.5&period=day'), 'Die Erdbebenwarte (USGS)'));

  Future<Weltraumwetter> weltraumwetter() async {
    final w = leseKp(await _json(
        _w('/api/intel/spaceweather'), 'Das Weltraumwetter (NOAA)'));
    if (w == null) {
      throw const WeltblickFehler(
          'Gerade gibt es keine Messung vom Weltraumwetter.');
    }
    return w;
  }

  Future<IssPosition> iss() async {
    final p = leseIss(await _json(
        _w('/api/planet/sky?lat=51.16&lon=10.45'), 'Die ISS-Ortung'));
    if (p == null) {
      throw const WeltblickFehler(
          'Die Position der ISS ist gerade nicht bekannt.');
    }
    return p;
  }

  Future<List<Naturereignis>> ereignisse() async =>
      leseEreignisse(await _json(_w('/api/planet/events'), 'NASA EONET'));

  Future<Wetter> wetter(double lat, double lon) async {
    final w = leseWetter(await _json(
      Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': lat.toStringAsFixed(3),
        'longitude': lon.toStringAsFixed(3),
        'current': 'temperature_2m,wind_speed_10m,weather_code,is_day',
        'timezone': 'auto',
      }),
      'Open-Meteo',
    ));
    if (w == null) {
      throw const WeltblickFehler('Für deinen Ort gibt es gerade kein Wetter.');
    }
    return w;
  }

  Future<WikiTagesblick> wikipedia() async {
    final j = await _json(_w('/api/weltblick/wikipedia'), 'Wikipedia');
    final w = leseWiki(j);
    if (w.nachrichten.isEmpty && w.tag.isEmpty && j['error'] != null) {
      throw WeltblickFehler('${j['error']}');
    }
    return w;
  }
}
