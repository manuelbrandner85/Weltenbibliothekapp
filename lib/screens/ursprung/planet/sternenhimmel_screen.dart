import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart' hide Path;
import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../config/api_config.dart';
import '../../../data/ursprung/himmel_bilder.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_remote_asset.dart';
import '../../../widgets/materie/osint_source_banner.dart';
import '../../../widgets/wb/wb_craft.dart';
import '../../../widgets/wb/wb_pictures.dart';
import '../../../widgets/wb/wb_remote_picture.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/wb_skeleton.dart';
import '../../../widgets/welten/pages_bild.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../energie/ausbau/sternenhimmel_screen.dart'
    show SternenhimmelScreen;
import '../../shared/akten/akten_screen.dart';
import '../vergessen/urhimmel_screen.dart';
import 'planetenmuster_screen.dart';
import 'sternenhimmel_astro.dart';
import 'sternenhimmel_daten.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Sternenhimmel heute (Welt Ursprung · Lebendiger Planet).
//
// S1 Mond + Sonne     – in der App berechnet (sternenhimmel_astro.dart)
// S2 Himmelskarte     – Planeten live über /api/planet/sky, Steckbriefe
//                       kuratiert (sternenhimmel_daten.dart)
// S3 ISS, Sternschnuppen, Finsternisse
// S4 Astronomiebild des Tages – /api/planet/apod (NASA APOD)
//
// Ohne Netz funktionieren S1, die Steckbriefe, der Sternschnuppen- und der
// Finsterniskalender weiter; nur Live-Daten zeigen dann eine Meldung.
// ─────────────────────────────────────────────────────────────────────────────

const Color _kCyan = Color(0xFF00E9BB);
const Color _kUrSurface = Color(0xFF0E0A08);
const Color _kUrBg = Color(0xFF090705);
const Color _kSunGold = Color(0xFFFFC970);
const Color _kMoonPale = Color(0xFFE8E4DA);

const double _kDefaultLat = 51.16;
const double _kDefaultLon = 10.45;

const List<String> _kMonths = [
  'Januar',
  'Februar',
  'März',
  'April',
  'Mai',
  'Juni',
  'Juli',
  'August',
  'September',
  'Oktober',
  'November',
  'Dezember',
];

// ── Hilfsfunktionen ──────────────────────────────────────────────────────────

double? _toDouble(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

String _de(double v, int digits) =>
    v.toStringAsFixed(digits).replaceAll('.', ',');

String _two(int v) => v.toString().padLeft(2, '0');

/// Uhrzeit in der lokalen Zeit des Geräts.
String _hm(DateTime t) {
  final l = t.toLocal();
  return '${_two(l.hour)}:${_two(l.minute)}';
}

String _date(DateTime t) {
  final l = t.toLocal();
  return '${l.day}. ${_kMonths[l.month - 1]} ${l.year}';
}

String _direction(double azimuth) {
  const names = [
    'Norden',
    'Nordosten',
    'Osten',
    'Südosten',
    'Süden',
    'Südwesten',
    'Westen',
    'Nordwesten',
  ];
  final idx = (((azimuth % 360) + 22.5) ~/ 45) % 8;
  return names[idx];
}

String _daysText(int days) {
  if (days == 0) return 'heute';
  if (days == 1) return 'morgen';
  return 'in $days Tagen';
}

// ── Datenmodelle (Server-Vertrag /api/planet/sky und /api/planet/apod) ──────

class _SkyBody {
  const _SkyBody({
    required this.name,
    required this.altitude,
    required this.azimuth,
    this.magnitude,
    this.constellation = '',
    this.nakedEye = false,
    this.computedLocally = false,
  });

  final String name;
  final double altitude;
  final double azimuth;
  final double? magnitude;
  final String constellation;
  final bool nakedEye;

  /// Sonne (und Mond ohne Netz) rechnet die App selbst.
  final bool computedLocally;

  bool get aboveHorizon => altitude > 0;

  static _SkyBody? fromJson(Map<String, dynamic> j) {
    final name = (j['name'] ?? '').toString().trim();
    final alt = _toDouble(j['altitude']);
    final az = _toDouble(j['azimuth']);
    if (name.isEmpty || alt == null || az == null) return null;
    return _SkyBody(
      name: name,
      altitude: alt,
      azimuth: az,
      magnitude: _toDouble(j['magnitude']),
      constellation: (j['constellation'] ?? '').toString(),
      nakedEye: j['nakedEye'] == true,
    );
  }
}

class _Iss {
  const _Iss({
    required this.lat,
    required this.lon,
    this.altitudeKm,
    this.velocityKmh,
    this.visibility = '',
    this.timestamp,
  });

  final double lat;
  final double lon;
  final double? altitudeKm;
  final double? velocityKmh;
  final String visibility;
  final DateTime? timestamp;

  static _Iss? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final j = Map<String, dynamic>.from(raw);
    final lat = _toDouble(j['lat']);
    final lon = _toDouble(j['lon']);
    if (lat == null || lon == null) return null;
    if (lat.abs() > 90 || lon.abs() > 180) return null;
    DateTime? ts;
    final rawTs = j['timestamp'];
    if (rawTs is num) {
      // wheretheiss.at liefert Unix-Sekunden.
      final ms = rawTs > 1e12 ? rawTs.toInt() : (rawTs * 1000).toInt();
      ts = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    } else if (rawTs is String) {
      ts = DateTime.tryParse(rawTs);
    }
    return _Iss(
      lat: lat,
      lon: lon,
      altitudeKm: _toDouble(j['altitudeKm']),
      velocityKmh: _toDouble(j['velocityKmh']),
      visibility: (j['visibility'] ?? '').toString(),
      timestamp: ts,
    );
  }
}

class _Apod {
  const _Apod({
    required this.date,
    required this.title,
    required this.text,
    required this.translated,
    required this.isVideo,
    required this.url,
    required this.hdUrl,
    required this.thumbnailUrl,
    required this.copyright,
    required this.sourceUrl,
    this.titleEn = '',
    this.textEn = '',
  });

  /// The words of NASA, empty when they are shown anyway.
  final String titleEn;
  final String textEn;
  final String date;
  final String title;
  final String text;
  final bool translated;
  final bool isVideo;
  final String url;
  final String hdUrl;
  final String thumbnailUrl;
  final String copyright;
  final String sourceUrl;

  /// Bild, das angezeigt wird (bei Video das Vorschaubild).
  String get previewUrl => isVideo ? thumbnailUrl : url;

  static _Apod fromJson(Map<String, dynamic> j) {
    String s(String k) => (j[k] ?? '').toString().trim();
    final titleDe = s('titleDe');
    final de = j['translated'] != false;
    return _Apod(
      titleEn: de ? s('title') : '',
      textEn: de ? s('explanation') : '',
      date: s('date'),
      title: titleDe.isNotEmpty ? titleDe : s('title'),
      text: s('explanationDe'),
      translated: j['translated'] != false,
      isVideo: s('mediaType') == 'video',
      url: s('url'),
      hdUrl: s('hdUrl'),
      thumbnailUrl: s('thumbnailUrl'),
      copyright: s('copyright'),
      sourceUrl:
          s('sourceUrl').isNotEmpty ? s('sourceUrl') : 'https://apod.nasa.gov',
    );
  }
}

// ── Bildschirm ───────────────────────────────────────────────────────────────

/// Sternenhimmel heute — Mond, Sonne, Planeten, ISS, Sternschnuppen,
/// Finsternisse und das Astronomiebild des Tages.
class NightSkyScreen extends StatefulWidget {
  const NightSkyScreen({super.key});

  @override
  State<NightSkyScreen> createState() => _NightSkyScreenState();
}

class _NightSkyScreenState extends State<NightSkyScreen> {
  final http.Client _client = http.Client();

  // Standort
  double _lat = _kDefaultLat;
  double _lon = _kDefaultLon;
  bool _ownLocation = false;
  bool _locating = false;

  // S1 – in der App berechnet
  late DateTime _now;
  late MoonPhaseInfo _phase;
  late RiseSet _sunTimes;
  late RiseSet _moonTimes;
  DateTime? _nextFull;
  DateTime? _nextNew;
  late HorizontalPosition _sunPos;
  late HorizontalPosition _moonPos;

  // S2/S3 – /api/planet/sky
  int _skyRequest = 0;
  bool _skyLoading = false;
  String? _skyError;
  List<_SkyBody> _planets = const [];
  _Iss? _iss;
  String _skySource = '';
  String _skySourceUrl = '';
  DateTime? _skyFetchedAt;

  // S4 – /api/planet/apod
  bool _apodLoading = false;
  String? _apodError;
  _Apod? _apod;
  bool _apodExpanded = false;
  bool _alleFinsternisse = false;

  @override
  void initState() {
    super.initState();
    _computeAstro();
    unawaited(_loadSky());
    unawaited(_loadApod());
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  // ── Berechnungen ─────────────────────────────────────────────────────────

  void _computeAstro() {
    final now = DateTime.now();
    final localMidnight = DateTime(now.year, now.month, now.day);
    final startUtc = localMidnight.toUtc();
    _now = now;
    _phase = moonPhase(now);
    _sunTimes = riseSet(RiseBody.sun, startUtc, _lat, _lon);
    _moonTimes = riseSet(RiseBody.moon, startUtc, _lat, _lon);
    _nextFull = nextMoonPhase(now.toUtc(), 180);
    _nextNew = nextMoonPhase(now.toUtc(), 0);
    _sunPos = sunHorizontal(now, _lat, _lon);
    _moonPos = moonHorizontal(now, _lat, _lon);
  }

  Future<void> _refreshAll() async {
    setState(_computeAstro);
    await Future.wait([_loadSky(), _loadApod()]);
  }

  // ── Netz ─────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> _getJson(String path) async {
    final uri = Uri.parse('${ApiConfig.workerUrl}$path');
    final resp = await _client.get(uri).timeout(const Duration(seconds: 25));
    if (resp.statusCode != 200) throw Exception('HTTP ${resp.statusCode}');
    final data = jsonDecode(resp.body);
    if (data is! Map) throw const FormatException('Unerwartete Antwort');
    return Map<String, dynamic>.from(data);
  }

  Future<void> _loadSky() async {
    final request = ++_skyRequest;
    setState(() {
      _skyLoading = true;
      _skyError = null;
    });
    try {
      final lat = _lat.toStringAsFixed(2);
      final lon = _lon.toStringAsFixed(2);
      final data = await _getJson('/api/planet/sky?lat=$lat&lon=$lon');
      final list = (data['planets'] as List?) ?? const [];
      final planets = list
          .whereType<Map>()
          .map((e) => _SkyBody.fromJson(Map<String, dynamic>.from(e)))
          .whereType<_SkyBody>()
          .toList();
      if (!mounted || request != _skyRequest) return;
      setState(() {
        _planets = planets;
        _iss = _Iss.fromJson(data['iss']);
        _skySource = (data['source'] ?? '').toString();
        _skySourceUrl = (data['sourceUrl'] ?? '').toString();
        _skyFetchedAt = DateTime.now();
        // The server answers 200 and names the source that failed.
        final fehler = '${data['error'] ?? ''}';
        if (fehler.isNotEmpty) _skyError = fehler;
      });
    } catch (_) {
      if (mounted && request == _skyRequest) {
        setState(() => _skyError =
            'Live-Daten zu Planeten und ISS konnten nicht geladen werden. '
                'Mond, Sonne und Kalender funktionieren weiter.');
      }
    } finally {
      if (mounted && request == _skyRequest) {
        setState(() => _skyLoading = false);
      }
    }
  }

  Future<void> _loadApod() async {
    setState(() {
      _apodLoading = true;
      _apodError = null;
    });
    try {
      final data = await _getJson('/api/planet/apod');
      final apod = _Apod.fromJson(data);
      if (apod.title.isEmpty && apod.previewUrl.isEmpty) {
        throw const FormatException('Leere Antwort');
      }
      if (!mounted) return;
      setState(() => _apod = apod);
    } catch (_) {
      if (mounted) {
        setState(() => _apodError =
            'Das Astronomiebild des Tages ist gerade nicht erreichbar.');
      }
    } finally {
      if (mounted) setState(() => _apodLoading = false);
    }
  }

  // ── Standort ─────────────────────────────────────────────────────────────

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: _kUrSurface,
      content:
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 14)),
    ));
  }

  Future<void> _useMyLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final serviceOk = await Geolocator.isLocationServiceEnabled();
      if (!serviceOk) {
        _snack('Die Standortdienste sind ausgeschaltet. Wir rechnen weiter '
            'mit der Mitte Deutschlands.');
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied) {
        _snack('Kein Zugriff auf den Standort – kein Problem, wir rechnen '
            'weiter mit der Mitte Deutschlands.');
        return;
      }
      if (perm == LocationPermission.deniedForever) {
        _snack('Der Standortzugriff ist abgelehnt. Du kannst ihn in den '
            'App-Einstellungen erlauben; bis dahin gilt die Mitte '
            'Deutschlands.');
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low, // Ortsgenauigkeit reicht
          timeLimit: Duration(seconds: 10),
        ),
      );
      if (!mounted) return;
      setState(() {
        // Auf etwa einen Kilometer runden – genauer braucht es nicht.
        _lat = double.parse(pos.latitude.toStringAsFixed(2));
        _lon = double.parse(pos.longitude.toStringAsFixed(2));
        _ownLocation = true;
        _computeAstro();
      });
      unawaited(_loadSky());
    } catch (_) {
      _snack('Der Standort konnte nicht ermittelt werden. Wir rechnen '
          'weiter mit der Mitte Deutschlands.');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _resetLocation() {
    setState(() {
      _lat = _kDefaultLat;
      _lon = _kDefaultLon;
      _ownLocation = false;
      _computeAstro();
    });
    unawaited(_loadSky());
  }

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      _snack('Der Link ist ungültig.');
      return;
    }
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) _snack('Der Link konnte nicht geöffnet werden.');
    } catch (_) {
      _snack('Der Link konnte nicht geöffnet werden.');
    }
  }

  // ── Aufbau ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.ursprung,
      backgroundColor: _kUrBg,
      appBar: WBGlassAppBar(
        world: WBWorld.ursprung,
        titleWidget: Row(children: const [
          Icon(Icons.stars_rounded, color: _kCyan, size: 22),
          SizedBox(width: 8),
          Flexible(
            child: Text('Sternenhimmel heute',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: _kCyan),
            tooltip: 'Aktualisieren',
            onPressed: _refreshAll,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: _kCyan,
        backgroundColor: _kUrSurface,
        onRefresh: _refreshAll,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            const OsintSourceBanner(
              source: 'Mond und Sonne rechnet die App selbst (Algorithmen '
                  'nach Jean Meeus). Planeten und ISS kommen live über den '
                  'Weltenbibliothek-Server, das Bild des Tages von der NASA. '
                  'Steckbriefe, Sternschnuppen und Finsternisse sind '
                  'geprüfte Daten von NASA und IMO.',
              accent: _kCyan,
              sources: [
                OsintSource('NASA APOD', 'https://apod.nasa.gov'),
                OsintSource('visibleplanets.dev', 'https://visibleplanets.dev'),
                OsintSource('wheretheiss.at', 'https://wheretheiss.at'),
                OsintSource(kFactSheetSource, kFactSheetUrl),
                OsintSource('IMO', kMeteorUrl),
                OsintSource('NASA Finsternisse', kEclipseUrl),
              ],
            ),
            _apodSection(),
            _locationRow(),
            _moonSunSection(),
            _skyMapSection(),
            _issSection(),
            _meteorSection(),
            _eclipseSection(),
          ],
        ),
      ),
    );
  }

  // ── Bausteine ────────────────────────────────────────────────────────────

  Widget _card({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: padding ?? const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.ursprung,
        color: _kUrSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _kCyan.withValues(alpha: 0.22)),
      ),
      child: child,
    );
  }

  Widget _heading(IconData icon, String title, {String? subtitle}) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, color: _kCyan, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 14,
                            height: 1.35)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  TextStyle get _body => TextStyle(
      color: Colors.white.withValues(alpha: 0.82), fontSize: 14, height: 1.45);

  TextStyle get _muted => TextStyle(
      color: Colors.white.withValues(alpha: 0.55), fontSize: 14, height: 1.4);

  Widget _errorBox(String text, {VoidCallback? onRetry}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        color: _kCyan.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _kCyan.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.info_outline_rounded, color: _kCyan, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: _body)),
          ]),
          if (onRetry != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onRetry,
                child: const Text('Erneut versuchen',
                    style: TextStyle(color: _kCyan, fontSize: 14)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value,
      {Color color = _kCyan}) {
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minWidth: 130),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: WBBoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: _muted),
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
          ]),
        ]),
      ),
    );
  }

  // ── S4: Astronomiebild des Tages ─────────────────────────────────────────

  Widget _apodSection() {
    final apod = _apod;
    Widget content;
    if (_apodLoading && apod == null) {
      content = Semantics(
        label: 'Astronomiebild des Tages wird geladen',
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WBSkeleton(width: double.infinity, height: 200, accent: _kCyan),
            SizedBox(height: 12),
            WBSkeleton(width: 220, height: 18, accent: _kCyan),
            SizedBox(height: 8),
            WBSkeleton(width: double.infinity, height: 14, accent: _kCyan),
          ],
        ),
      );
    } else if (apod == null) {
      content = _errorBox(
          _apodError ??
              'Das Astronomiebild des Tages ist gerade nicht '
                  'erreichbar.',
          onRetry: _loadApod);
    } else {
      content = _apodContent(apod);
    }
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _heading(Icons.auto_awesome, 'Astronomiebild des Tages',
              subtitle: apod != null && apod.date.isNotEmpty
                  ? 'NASA APOD vom ${_apodDate(apod.date)}'
                  : 'NASA Astronomy Picture of the Day'),
          content,
        ],
      ),
    );
  }

  String _apodDate(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return iso;
    return '${d.day}. ${_kMonths[d.month - 1]} ${d.year}';
  }

  Widget _apodContent(_Apod apod) {
    final preview = apod.previewUrl;
    final hasText = apod.text.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (preview.isNotEmpty)
          Semantics(
            image: true,
            label: apod.isVideo
                ? 'Vorschaubild zum Video: ${apod.title}'
                : 'Astronomiebild: ${apod.title}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Stack(fit: StackFit.expand, children: [
                  Image.network(
                    preview,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) =>
                        progress == null
                            ? child
                            : const WBSkeleton(
                                width: double.infinity,
                                height: double.infinity,
                                accent: _kCyan),
                    errorBuilder: (context, error, stack) => Container(
                      color: Colors.white.withValues(alpha: 0.04),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(16),
                      child: Text('Das Bild konnte nicht geladen werden.',
                          textAlign: TextAlign.center, style: _muted),
                    ),
                  ),
                  if (apod.isVideo)
                    const Center(
                      child: Icon(Icons.play_circle_rounded,
                          color: Colors.white, size: 56),
                    ),
                ]),
              ),
            ),
          )
        else
          Container(
            height: 120,
            alignment: Alignment.center,
            decoration: WBBoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
                apod.isVideo
                    ? 'Heute ist es ein Video – ohne Vorschaubild.'
                    : 'Kein Bild verfügbar.',
                style: _muted),
          ),
        const SizedBox(height: 12),
        Text(apod.title,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w600,
                height: 1.3)),
        if (!apod.translated) ...[
          const SizedBox(height: 6),
          Text('Text noch englisch – die Übersetzung folgt.',
              style: TextStyle(
                  color: _kSunGold.withValues(alpha: 0.9), fontSize: 14)),
        ],
        if (hasText) ...[
          const SizedBox(height: 8),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            alignment: Alignment.topCenter,
            child: Text(apod.text,
                maxLines: _apodExpanded ? null : 4,
                overflow: _apodExpanded
                    ? TextOverflow.visible
                    : TextOverflow.ellipsis,
                style: _body),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() => _apodExpanded = !_apodExpanded),
              child: Text(_apodExpanded ? 'Weniger anzeigen' : 'Weiterlesen',
                  style: const TextStyle(color: _kCyan, fontSize: 14)),
            ),
          ),
        ],
        if (apod.textEn.isNotEmpty)
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 12),
              iconColor: _kCyan,
              collapsedIconColor: _kCyan,
              title: const Text('Original auf Englisch',
                  style: TextStyle(color: _kCyan, fontSize: 14)),
              children: [
                Text('${apod.titleEn}\n\n${apod.textEn}', style: _body),
              ],
            ),
          ),
        Text(
            apod.copyright.isNotEmpty
                ? 'Bildnachweis: © ${apod.copyright}'
                : 'Bildnachweis: NASA',
            style: _muted),
        const SizedBox(height: 4),
        Wrap(spacing: 4, runSpacing: 0, children: [
          if (apod.isVideo && apod.url.isNotEmpty)
            TextButton.icon(
              onPressed: () => _open(apod.url),
              icon: const Icon(Icons.open_in_new, color: _kCyan, size: 18),
              label: const Text('Video öffnen',
                  style: TextStyle(color: _kCyan, fontSize: 14)),
            ),
          if (!apod.isVideo && apod.hdUrl.isNotEmpty)
            TextButton.icon(
              onPressed: () => _open(apod.hdUrl),
              icon: const Icon(Icons.open_in_new, color: _kCyan, size: 18),
              label: const Text('Volle Auflösung',
                  style: TextStyle(color: _kCyan, fontSize: 14)),
            ),
          TextButton.icon(
            onPressed: () => _open(apod.sourceUrl),
            icon: const Icon(Icons.open_in_new, color: _kCyan, size: 18),
            label: const Text('Quelle: NASA APOD',
                style: TextStyle(color: _kCyan, fontSize: 14)),
          ),
        ]),
      ],
    );
  }

  // ── Standort ─────────────────────────────────────────────────────────────

  Widget _locationRow() {
    final place = _ownLocation ? 'Dein Standort' : 'Mitte Deutschlands';
    final ns = _lat >= 0 ? 'N' : 'S';
    final ew = _lon >= 0 ? 'O' : 'W';
    final coords = '${_de(_lat.abs(), 2)}° $ns, ${_de(_lon.abs(), 2)}° $ew';
    return _card(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.location_on_rounded, color: _kCyan, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text('$place · $coords',
                  semanticsLabel: 'Standort: $place, $coords',
                  style: const TextStyle(color: Colors.white, fontSize: 14)),
            ),
          ]),
          Text(
              'Zeiten in der Ortszeit deines Geräts · berechnet um '
              '${_hm(_now)} Uhr',
              style: _muted),
          Wrap(spacing: 4, children: [
            TextButton.icon(
              onPressed: _locating ? null : _useMyLocation,
              icon: _locating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: _kCyan))
                  : const Icon(Icons.location_on_rounded,
                      color: _kCyan, size: 18),
              label: Text(
                  _locating
                      ? 'Standort wird ermittelt …'
                      : 'Meinen Standort verwenden',
                  style: const TextStyle(color: _kCyan, fontSize: 14)),
            ),
            if (_ownLocation)
              TextButton(
                onPressed: _resetLocation,
                child: const Text('Zurück zur Mitte Deutschlands',
                    style: TextStyle(color: _kCyan, fontSize: 14)),
              ),
          ]),
        ],
      ),
    );
  }

  // ── S1: Mond und Sonne ───────────────────────────────────────────────────

  String _riseText(DateTime? t, bool alwaysUp, String none) {
    if (t != null) return '${_hm(t)} Uhr';
    return alwaysUp ? 'ganztags oben' : none;
  }

  Widget _moonSunSection() {
    final p = _phase;
    final lightOnRight = p.waxing == (_lat >= 0);
    final moonUp = _moonPos.altitude > 0;
    final sunUp = _sunPos.altitude > -0.833;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heading(Icons.nightlight_round, 'Mond und Sonne',
              subtitle: 'Heute, ${_date(_now)}'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Semantics(
                image: true,
                label: 'Mondphase ${p.name}, ${p.illuminationPercent} Prozent '
                    'beleuchtet',
                child: SizedBox(
                  width: 120,
                  height: 120,
                  child: _MoonPhoto(
                    elongation: p.elongation,
                    south: _lat < 0,
                    fallback: CustomPaint(
                      painter: _MoonPainter(
                        illumination: p.illumination,
                        lightOnRight: lightOnRight,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(
                        '${p.illuminationPercent} % beleuchtet · '
                        '${p.waxing ? 'zunehmend' : 'abnehmend'}',
                        style: _body),
                    const SizedBox(height: 4),
                    Text(
                        moonUp
                            ? 'Steht jetzt ${_de(_moonPos.altitude, 0)}° hoch '
                                'im ${_direction(_moonPos.azimuth)}'
                            : 'Jetzt unter dem Horizont',
                        style: _muted),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _infoTile(Icons.wb_twilight_rounded, 'Sonnenaufgang',
                _riseText(_sunTimes.rise, _sunTimes.alwaysUp, 'keiner heute'),
                color: _kSunGold),
            _infoTile(Icons.wb_sunny_rounded, 'Sonnenuntergang',
                _riseText(_sunTimes.set, _sunTimes.alwaysUp, 'keiner heute'),
                color: _kSunGold),
            _infoTile(Icons.nightlight_round, 'Mondaufgang',
                _riseText(_moonTimes.rise, _moonTimes.alwaysUp, 'keiner heute'),
                color: _kMoonPale),
            _infoTile(Icons.bedtime_rounded, 'Monduntergang',
                _riseText(_moonTimes.set, _moonTimes.alwaysUp, 'keiner heute'),
                color: _kMoonPale),
          ]),
          const SizedBox(height: 12),
          if (_nextFull != null)
            Text(
                'Nächster Vollmond: ${_date(_nextFull!)}, ${_hm(_nextFull!)} Uhr',
                style: _body),
          if (_nextNew != null)
            Text('Nächster Neumond: ${_date(_nextNew!)}, ${_hm(_nextNew!)} Uhr',
                style: _body),
          const SizedBox(height: 6),
          Text(
              sunUp
                  ? 'Die Sonne steht über dem Horizont – Planeten sieht man '
                      'am besten nach Sonnenuntergang.'
                  : 'Die Sonne ist untergegangen.',
              style: _muted),
          const QuelleLink(
              'Mondbilder: NASA Scientific Visualization Studio, gemeinfrei',
              'https://svs.gsfc.nasa.gov/5587/'),
          const QuelleLink(
              'Video im Archiv: Der Mond und die Erde, 3 Stunden 35 Minuten',
              'https://t.me/ArchivWeltenBibliothek/531'),
        ],
      ),
    );
  }

  // ── S2: Himmelskarte und Planeten ────────────────────────────────────────

  /// Server-Planeten plus selbst berechnete Sonne (und Mond, falls der
  /// Server ihn nicht liefert oder nicht erreichbar ist).
  List<_SkyBody> get _mapBodies {
    final bodies = <_SkyBody>[..._planets];
    if (!bodies.any((b) => b.name == 'Mond')) {
      bodies.add(_SkyBody(
        name: 'Mond',
        altitude: _moonPos.altitude,
        azimuth: _moonPos.azimuth,
        magnitude: -12.7 * _phase.illumination,
        computedLocally: true,
      ));
    }
    bodies.add(_SkyBody(
      name: 'Sonne',
      altitude: _sunPos.altitude,
      azimuth: _sunPos.azimuth,
      magnitude: -26.7,
      computedLocally: true,
    ));
    return bodies;
  }

  Widget _skyMapSection() {
    final bodies = _mapBodies;
    final visible = bodies.where((b) => b.aboveHorizon).toList();
    final hidden = bodies.where((b) => !b.aboveHorizon).toList();
    final summary = visible.isEmpty
        ? 'Himmelskarte: zurzeit kein erfasster Himmelskörper über dem Horizont.'
        : 'Himmelskarte: ${visible.map((b) => '${b.name} ${_de(b.altitude, 0)} Grad hoch im ${_direction(b.azimuth)}').join(', ')}.';
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _heading(Icons.stars_rounded, 'Himmelskarte jetzt',
              subtitle: 'Rand = Horizont, Mitte = Zenit. Wie eine drehbare '
                  'Sternkarte über dem Kopf: Norden oben, Osten links. '
                  'Antippen öffnet den Steckbrief.'),
          LayoutBuilder(builder: (context, constraints) {
            final side = math.min(constraints.maxWidth, 360.0);
            return Center(
              child: Semantics(
                label: summary,
                child: GestureDetector(
                  onTapUp: (d) {
                    final hit = _SkyMapPainter.bodyAt(
                        visible, Size(side, side), d.localPosition);
                    if (hit != null) _showProfile(hit.name);
                  },
                  child: SizedBox(
                    width: side,
                    height: side,
                    child: Stack(fit: StackFit.expand, children: [
                      Padding(
                        padding: const EdgeInsets.all(_SkyMapPainter.inset),
                        child: ClipOval(
                          child: WBRemotePicture(
                            'assets/craft/slate.webp',
                            width: side,
                            height: side,
                            fit: BoxFit.cover,
                            fallback:
                                const ColoredBox(color: Color(0xFF1C1D21)),
                          ),
                        ),
                      ),
                      WBCraftReady(
                        child: CustomPaint(
                          painter: _SkyMapPainter(bodies: visible),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          WBLinkRow(
            accent: _kCyan,
            link: WBTodayLink(
              icon: Icons.history_edu,
              label: 'Derselbe Himmel vor 12.000 Jahren',
              sub: 'Stonehenge, Gizeh, Göbekli Tepe mit Jahresregler',
              onTap: () => Navigator.push<void>(context,
                  MaterialPageRoute(builder: (_) => const UrhimmelScreen())),
            ),
          ),
          WBLinkRow(
            accent: _kCyan,
            link: WBTodayLink(
              icon: Icons.my_location,
              label: 'Handy zum Himmel halten',
              sub: 'Sternenhimmel live: Sterne und Sternbilder dort, wohin '
                  'du zeigst',
              onTap: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const SternenhimmelScreen())),
            ),
          ),
          if (_skyLoading && _planets.isEmpty)
            Semantics(
              label: 'Planeten werden geladen',
              child: const Column(children: [
                WBSkeleton(width: double.infinity, height: 52, accent: _kCyan),
                SizedBox(height: 8),
                WBSkeleton(width: double.infinity, height: 52, accent: _kCyan),
              ]),
            )
          else if (_skyError != null && _planets.isEmpty)
            _errorBox(_skyError!, onRetry: _loadSky),
          ...visible.map(_bodyRow),
          if (hidden.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('Unter dem Horizont', style: _muted),
            const SizedBox(height: 6),
            ...hidden.map(_bodyRow),
          ],
          if (_skySource.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
                'Live-Quelle: $_skySource'
                '${_skyFetchedAt != null ? ' · Stand ${_hm(_skyFetchedAt!)} Uhr' : ''}',
                style: _muted),
            if (_skySourceUrl.startsWith('https://'))
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _open(_skySourceUrl),
                  icon: const Icon(Icons.open_in_new, color: _kCyan, size: 18),
                  label: const Text('Live-Quelle öffnen',
                      style: TextStyle(color: _kCyan, fontSize: 14)),
                ),
              ),
          ],
          const SizedBox(height: 12),
          Text('Alle Steckbriefe', style: _muted),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kPlanetProfiles.keys
                .map((name) => _pill(name, () => _showProfile(name)))
                .toList(),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => const PlanetenMusterScreen()),
              ),
              icon: const Icon(Icons.auto_awesome, color: _kCyan, size: 18),
              label: const Text('Welche Muster die Planeten zeichnen',
                  style: TextStyle(color: _kCyan, fontSize: 14)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String label, VoidCallback onTap) {
    return Semantics(
      button: true,
      label: 'Steckbrief $label öffnen',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: WBBoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _kCyan.withValues(alpha: 0.4)),
            ),
            child: Text(label,
                style: const TextStyle(color: _kCyan, fontSize: 14)),
          ),
        ),
      ),
    );
  }

  Widget _bodyRow(_SkyBody b) {
    final up = b.aboveHorizon;
    final color = b.name == 'Sonne'
        ? _kSunGold
        : (b.name == 'Mond' ? _kMoonPale : _kCyan);
    final parts = <String>[
      if (b.constellation.isNotEmpty) 'Sternbild ${b.constellation}',
      up
          ? '${_de(b.altitude, 0)}° hoch im ${_direction(b.azimuth)}'
          : '${_de(b.altitude.abs(), 0)}° unter dem Horizont',
      if (b.magnitude != null && !b.computedLocally)
        'Helligkeit ${_de(b.magnitude!, 1)} mag',
      if (b.computedLocally) 'in der App berechnet',
    ];
    final badge = !up
        ? 'unter Horizont'
        : (b.computedLocally || b.nakedEye ? 'sichtbar' : 'mit Fernglas');
    final hasProfile = kPlanetProfiles.containsKey(b.name);
    final row = Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: up ? 0.04 : 0.02),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color:
                (up ? color : Colors.white).withValues(alpha: up ? 0.3 : 0.1)),
      ),
      child: Row(children: [
        Icon(
            b.name == 'Sonne'
                ? Icons.wb_sunny_rounded
                : (b.name == 'Mond'
                    ? Icons.nightlight_round
                    : Icons.brightness_high_rounded),
            color: up ? color : Colors.white38,
            size: 20),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(b.name,
                style: TextStyle(
                    color: up ? Colors.white : Colors.white54,
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(parts.join(' · '),
                style: TextStyle(
                    color: Colors.white.withValues(alpha: up ? 0.6 : 0.4),
                    fontSize: 14,
                    height: 1.35)),
          ]),
        ),
        const SizedBox(width: 8),
        Text(badge,
            style: TextStyle(
                color: up ? color : Colors.white60,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
      ]),
    );
    if (!hasProfile) return row;
    return Semantics(
      button: true,
      label: '${b.name}, ${parts.join(', ')}, $badge. Steckbrief öffnen.',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _showProfile(b.name),
          child: row,
        ),
      ),
    );
  }

  /// Satz zur aktuellen Sichtbarkeit aus den Live-Daten.
  String _visibilityNow(String name) {
    _SkyBody? live;
    for (final b in _mapBodies) {
      if (b.name == name) live = b;
    }
    if (live == null) {
      return _skyError != null
          ? 'Live-Daten sind gerade nicht erreichbar.'
          : 'Für diesen Himmelskörper liegen gerade keine Live-Daten vor.';
    }
    final stand = live.computedLocally
        ? 'Berechnet um ${_hm(_now)} Uhr'
        : 'Stand ${_skyFetchedAt != null ? _hm(_skyFetchedAt!) : _hm(_now)} Uhr';
    if (!live.aboveHorizon) {
      final next = name == 'Mond' && _moonTimes.rise != null
          ? ' Mondaufgang heute um ${_hm(_moonTimes.rise!)} Uhr.'
          : '';
      return '$stand: unter dem Horizont, also gerade nicht zu sehen.$next';
    }
    final where = '${_de(live.altitude, 0)}° hoch im '
        '${_direction(live.azimuth)}'
        '${live.constellation.isNotEmpty ? ' im Sternbild ${live.constellation}' : ''}';
    final eye = live.computedLocally || live.nakedEye
        ? 'mit bloßem Auge sichtbar'
        : 'nur mit Fernglas oder Teleskop';
    final daylight = _sunPos.altitude > -6 && name != 'Mond'
        ? ' Noch ist es hell – am besten nach der Dämmerung schauen'
            '${_sunTimes.set != null ? ' (Sonnenuntergang ${_hm(_sunTimes.set!)} Uhr)' : ''}.'
        : '';
    return '$stand: $where, $eye.$daylight';
  }

  void _showProfile(String name) {
    final p = kPlanetProfiles[name];
    if (p == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _kUrSurface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) {
        final maxH = MediaQuery.of(ctx).size.height * 0.85;
        Widget fact(String label, String value) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Semantics(
                label: '$label: $value',
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: _muted),
                    const SizedBox(height: 2),
                    Text(value,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 15, height: 1.35)),
                  ],
                ),
              ),
            );
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxH),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(p.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Schließen',
                      icon: const Icon(Icons.close_rounded, color: _kCyan),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  if (planetenBilder[name] case final b?)
                    AktenBildKarte(WBWorld.ursprung, b),
                  if (name == 'Venus')
                    TextButton.icon(
                      onPressed: () => Navigator.of(ctx).push<void>(
                        MaterialPageRoute(
                            builder: (_) => const PlanetenMusterScreen()),
                      ),
                      icon: const Icon(Icons.auto_awesome,
                          color: _kCyan, size: 18),
                      label: const Text('Der Fünfstern der Venus',
                          style: TextStyle(color: _kCyan, fontSize: 14)),
                    ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: WBBoxDecoration(
                      color: _kCyan.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _kCyan.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Wann am besten sichtbar',
                            style: TextStyle(
                                color: _kCyan,
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(_visibilityNow(name), style: _body),
                      ],
                    ),
                  ),
                  fact('Durchmesser', p.diameter),
                  fact(
                      name == 'Mond'
                          ? 'Mittlere Entfernung'
                          : 'Mittlere Entfernung zur Sonne',
                      p.distance),
                  fact('Tageslänge', p.dayLength),
                  fact(
                      name == 'Mond' ? 'Umlaufzeit' : 'Umlaufzeit um die Sonne',
                      p.orbit),
                  fact('Monde', p.moons),
                  fact('Name und Mythologie', p.mythology),
                  if (p.weekday != null) fact('Wochentag', p.weekday!),
                  const SizedBox(height: 4),
                  Text('Quelle der Zahlen: $kFactSheetSource', style: _muted),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ── S3: ISS ──────────────────────────────────────────────────────────────

  Widget _issSection() {
    final iss = _iss;
    Widget content;
    if (_skyLoading && iss == null) {
      content = Semantics(
        label: 'ISS-Position wird geladen',
        child: const WBSkeleton(
            width: double.infinity, height: 200, accent: _kCyan),
      );
    } else if (iss == null) {
      content = _errorBox(
          _skyError != null
              ? 'Die ISS-Position konnte nicht geladen werden.'
              : 'Zurzeit liegt keine ISS-Position vor.',
          onRetry: _loadSky);
    } else {
      final point = LatLng(iss.lat, iss.lon);
      final coords = '${_de(iss.lat.abs(), 1)}° ${iss.lat >= 0 ? 'N' : 'S'}, '
          '${_de(iss.lon.abs(), 1)}° ${iss.lon >= 0 ? 'O' : 'W'}';
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: 'Karte: Die ISS befindet sich über $coords',
            excludeSemantics: true,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                height: 200,
                child: IgnorePointer(
                  child: FlutterMap(
                    key: ValueKey('iss-${iss.lat}-${iss.lon}'),
                    options: MapOptions(
                      initialCenter: point,
                      initialZoom: 2,
                      minZoom: 1,
                      maxZoom: 6,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.weltenbibliothek.app',
                        maxZoom: 19,
                      ),
                      MarkerLayer(markers: [
                        Marker(
                          point: point,
                          width: 44,
                          height: 44,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _kUrBg.withValues(alpha: 0.75),
                              border: Border.all(color: _kCyan, width: 2),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(Icons.rocket_launch_rounded,
                                color: _kCyan, size: 22),
                          ),
                        ),
                      ]),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text('Karte © OpenStreetMap-Mitwirkende', style: _muted),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _infoTile(Icons.location_on_rounded, 'Über', coords),
            if (iss.altitudeKm != null)
              _infoTile(Icons.public, 'Höhe', '${_de(iss.altitudeKm!, 0)} km'),
            if (iss.velocityKmh != null)
              _infoTile(Icons.speed_rounded, 'Tempo',
                  '${_de(iss.velocityKmh!, 0)} km/h'),
          ]),
          const SizedBox(height: 8),
          Text(
              [
                if (iss.visibility == 'daylight')
                  'Die ISS fliegt gerade im Sonnenlicht.',
                if (iss.visibility == 'eclipsed')
                  'Die ISS fliegt gerade im Erdschatten.',
                if (iss.timestamp != null)
                  'Position von ${_hm(iss.timestamp!)} Uhr.',
              ].join(' '),
              style: _muted),
        ],
      );
    }
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _heading(Icons.rocket_launch_rounded, 'Internationale Raumstation',
              subtitle: 'Umrundet die Erde etwa alle 90 Minuten.'),
          content,
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _skyLoading ? null : _loadSky,
              icon: const Icon(Icons.refresh_rounded, color: _kCyan, size: 18),
              label: const Text('ISS-Position aktualisieren',
                  style: TextStyle(color: _kCyan, fontSize: 14)),
            ),
          ),
        ],
      ),
    );
  }

  // ── S3: Sternschnuppen ───────────────────────────────────────────────────

  Widget _meteorSection() {
    final today = DateTime.now();
    final sorted = [...kMeteorShowers]..sort((a, b) =>
        daysUntilAnnual(today, a.peakMonth, a.peakDay)
            .compareTo(daysUntilAnnual(today, b.peakMonth, b.peakDay)));
    final next = sorted.first;
    final nextDays = daysUntilAnnual(today, next.peakMonth, next.peakDay);
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _heading(Icons.auto_awesome, 'Sternschnuppen-Kalender',
              subtitle: 'Nächster Strom: ${next.name} '
                  '${_daysText(nextDays)}'),
          ...sorted.map((s) {
            final days = daysUntilAnnual(today, s.peakMonth, s.peakDay);
            final isNext = identical(s, next);
            return Semantics(
              container: true,
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: WBBoxDecoration(
                  color: Colors.white.withValues(alpha: isNext ? 0.06 : 0.03),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: _kCyan.withValues(alpha: isNext ? 0.5 : 0.15)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(s.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600)),
                      ),
                      Text(_daysText(days),
                          style: TextStyle(
                              color: isNext ? _kCyan : Colors.white60,
                              fontSize: 14,
                              fontWeight: FontWeight.w600)),
                    ]),
                    const SizedBox(height: 2),
                    Text(
                        'Maximum um den ${s.peakLabel} · bis zu ${s.zhr} '
                        'pro Stunde unter idealem Himmel',
                        style: _muted),
                    Text('Ursprung: ${s.parent}', style: _muted),
                    if (sternschnuppenBilder[s.name] case final b?) ...[
                      const SizedBox(height: 10),
                      AktenBildKarte(WBWorld.ursprung, b),
                    ],
                  ],
                ),
              ),
            );
          }),
          Text(
              'ZHR = Zenitale Stundenrate bei perfekt dunklem Himmel und '
              'Radiant im Zenit; in der Praxis sieht man meist deutlich '
              'weniger. Das genaue Maximum schwankt je nach Jahr um etwa '
              'einen Tag. Quelle: $kMeteorSource.',
              style: _muted),
        ],
      ),
    );
  }

  // ── S3: Finsternisse ─────────────────────────────────────────────────────

  Widget _eclipseSection() {
    final now = DateTime.now().toUtc();
    final upcoming = kEclipses.where((e) => e.maximumUtc.isAfter(now)).toList();
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _heading(Icons.calendar_month_rounded, 'Finsternisse bis 2035',
              subtitle: 'Sonnen- und Mondfinsternisse mit '
                  'Sichtbarkeitsgebiet'),
          if (upcoming.isEmpty)
            Text('Alle Finsternisse dieser Liste liegen in der Vergangenheit.',
                style: _muted),
          const AktenBildKarte(WBWorld.ursprung, finsternisBild),
          ...upcoming.take(_alleFinsternisse ? upcoming.length : 5).map((e) {
            final solar = e.kind == EclipseKind.solar;
            final kind = solar ? 'Sonnenfinsternis' : 'Mondfinsternis';
            final color = solar ? _kSunGold : _kMoonPale;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: WBBoxDecoration(
                color: Colors.white.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: color.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(
                        solar ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                        color: color,
                        size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('$kind · ${e.type}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Text(
                      '${_date(e.maximumUtc)} · Maximum gegen '
                      '${_hm(e.maximumUtc)} Uhr',
                      style: _body),
                  Text('Sichtbar: ${e.visibility}', style: _muted),
                  if (e.centralPath != null)
                    Text(
                        '${e.type == 'Hybrid' ? 'Total oder ringförmig' : e.type} '
                        'zu sehen in: ${e.centralPath}',
                        style: _muted),
                  if (e.europe)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('Europa liegt im Sichtbarkeitsgebiet',
                          style: TextStyle(
                              color: _kCyan.withValues(alpha: 0.9),
                              fontSize: 14)),
                    ),
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                          builder: (_) => _KarteScreen(
                              e, '$kind am ${_date(e.maximumUtc)}')),
                    ),
                    icon: const Icon(Icons.map, color: _kCyan, size: 18),
                    label: const Text('Karte ansehen',
                        style: TextStyle(color: _kCyan, fontSize: 14)),
                  ),
                ],
              ),
            );
          }),
          if (upcoming.length > 5)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () =>
                    setState(() => _alleFinsternisse = !_alleFinsternisse),
                child: Text(
                    _alleFinsternisse
                        ? 'Weniger anzeigen'
                        : 'Alle ${upcoming.length} bis 2035 anzeigen',
                    style: const TextStyle(color: _kCyan, fontSize: 14)),
              ),
            ),
          Text(
              'Quelle: $kEclipseSource, Tabellen der Sonnen- und '
              'Mondfinsternisse. Halbschatten-Mondfinsternisse '
              'sind mit bloßem Auge kaum zu bemerken.',
              style: _muted),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _open(kEclipseUrl),
              icon: const Icon(Icons.open_in_new, color: _kCyan, size: 18),
              label: const Text('NASA-Finsternisseite öffnen',
                  style: TextStyle(color: _kCyan, fontSize: 14)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Where an eclipse can be seen.
class _KarteScreen extends StatelessWidget {
  const _KarteScreen(this.e, this.titel);
  final Eclipse e;
  final String titel;

  @override
  Widget build(BuildContext context) {
    const text = TextStyle(color: Colors.white70, fontSize: 16, height: 1.55);
    final solar = e.kind == EclipseKind.solar;
    return WBSubPage(
      world: WBWorld.ursprung,
      title: titel,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: ColoredBox(
            color: Colors.white,
            child: AspectRatio(
              aspectRatio: solar ? 1 : 2.26,
              child: InteractiveViewer(
                maxScale: 6,
                child: Semantics(
                  image: true,
                  label: 'Karte. Sichtbar: ${e.visibility}',
                  child: PagesBild(e.karte, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text('Zieh mit zwei Fingern, um näher heranzugehen.',
            style: TextStyle(color: Colors.white60, fontSize: 14)),
        const SizedBox(height: 14),
        Text(
            solar
                ? 'Sichtbar ist die Finsternis in: ${e.visibility}. Die '
                    'hellblauen Linien sagen, wie viel vom Durchmesser der '
                    'Sonne bedeckt wird, 0.80 heißt vier Fünftel. Auf dem '
                    'schmalen Streifen steht der Mond genau vor der Sonne. '
                    'Blau bedeutet total, rot bedeutet ringförmig. Die grünen '
                    'Linien tragen die Uhrzeit in Weltzeit.'
                : 'Sichtbar ist die Finsternis in: ${e.visibility}. Im '
                    'weißen Bereich siehst du sie von Anfang bis Ende, im '
                    'dunklen gar nicht. Dazwischen geht der Mond auf oder '
                    'unter, während sie läuft.',
            style: text),
        if (solar) ...[
          const SizedBox(height: 12),
          const Text(
              'Schau nie ohne geprüfte Finsternisbrille in die Sonne, auch '
              'nicht durch Kamera oder Fernglas. Das kann blind machen.',
              style: text),
        ],
        const SizedBox(height: 12),
        const QuelleLink(
            'Karte: Fred Espenak, NASA/GSFC, gemeinfrei, Ausschnitt',
            kEclipseUrl),
      ],
    );
  }
}

/// Moon as NASA shows it for this phase, one picture for each 12 degrees.
class _MoonPhoto extends StatelessWidget {
  const _MoonPhoto({
    required this.elongation,
    required this.south,
    required this.fallback,
  });
  final double elongation;

  /// South of the equator the moon stands on its head.
  final bool south;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final i = (elongation / 12).round() % 30;
    return ClipOval(
      child: RotatedBox(
        quarterTurns: south ? 2 : 0,
        child: Image.network(
          '${WBRemoteAsset.pagesBase}/ursprung/himmel/mond/'
          '${'$i'.padLeft(2, '0')}.webp',
          fit: BoxFit.cover,
          gaplessPlayback: true,
          excludeFromSemantics: true,
          frameBuilder: (_, child, frame, sync) =>
              frame == null && !sync ? fallback : child,
          errorBuilder: (_, __, ___) => fallback,
        ),
      ),
    );
  }
}

// ── Mondbild ─────────────────────────────────────────────────────────────────

/// Photo of the full moon with the computed shadow on it. The edge of the
/// shadow is half an ellipse with the half axis r·(1 − 2k), k = lit part.
class _MoonPainter extends CustomPainter {
  _MoonPainter({required this.illumination, required this.lightOnRight})
      : super(repaint: WBPictures.changes);

  final double illumination;
  final bool lightOnRight;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 4;
    final k = illumination.clamp(0.0, 1.0);
    final box = Rect.fromCircle(center: c, radius: r);

    // Leichter Schein um den Mond.
    canvas.drawCircle(
        c,
        r + 4,
        Paint()
          ..color = _kMoonPale.withValues(alpha: 0.06 + 0.1 * k)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));

    final photo = WBPictures.get(wbPlanetAsset('moon')!);
    if (photo == null) {
      canvas.drawCircle(c, r, Paint()..color = const Color(0xFF8E897D));
    } else {
      craftPicture(canvas, photo, box);
    }

    if (k > 0.995) return;
    // Night side; a little earthshine lets the photo show through.
    final side = lightOnRight ? 1.0 : -1.0;
    final e = r * (1 - 2 * k);
    final dark = Path()..moveTo(c.dx, c.dy - r);
    const steps = 48;
    for (var i = 0; i <= steps; i++) {
      final a = math.pi * i / steps;
      dark.lineTo(c.dx - side * (r + 3) * math.sin(a), c.dy - r * math.cos(a));
    }
    for (var i = steps; i >= 0; i--) {
      final a = math.pi * i / steps;
      dark.lineTo(c.dx + side * e * math.sin(a), c.dy - r * math.cos(a));
    }
    dark.close();
    canvas
      ..save()
      ..clipPath(Path()..addOval(box))
      ..drawPath(
        dark,
        Paint()
          ..color = const Color(0xF0080807)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _MoonPainter old) =>
      old.illumination != illumination || old.lightOnRight != lightOnRight;
}

// ── Himmelskarte ─────────────────────────────────────────────────────────────

/// Engraved lines and a brass horizon on slate, the planets as photos.
class _SkyMapPainter extends CustomPainter {
  _SkyMapPainter({required this.bodies}) : super(repaint: WBPictures.changes);

  final List<_SkyBody> bodies;

  /// Room for the directions around the horizon.
  static const double inset = 22;

  static double _radius(Size size) => size.shortestSide / 2 - inset;

  /// Polarprojektion: Zenit in der Mitte, Horizont am Rand,
  /// Norden oben, Osten links (Blick nach oben).
  static Offset position(Size size, double altitude, double azimuth) {
    final c = size.center(Offset.zero);
    final r = _radius(size);
    final rr = r * (90 - altitude.clamp(0.0, 90.0)) / 90;
    final a = azimuth * math.pi / 180;
    return Offset(c.dx - rr * math.sin(a), c.dy - rr * math.cos(a));
  }

  static double dotRadius(_SkyBody b) {
    if (b.name == 'Sonne') return 13;
    if (b.name == 'Mond') return 12;
    // Brighter ones larger, but large enough to recognise the photo.
    final m = b.magnitude ?? 3;
    return (8.5 - m * 0.8).clamp(6.0, 11.0).toDouble();
  }

  /// Nächster Körper im Umkreis von 28 px um [p].
  static _SkyBody? bodyAt(List<_SkyBody> bodies, Size size, Offset p) {
    _SkyBody? best;
    var bestD = 28.0;
    for (final b in bodies) {
      final d = (position(size, b.altitude, b.azimuth) - p).distance;
      if (d < bestD) {
        bestD = d;
        best = b;
      }
    }
    return best;
  }

  void _label(Canvas canvas, String text, Offset at, Color color,
      {bool center = false,
      double maxX = double.infinity,
      double flipOffset = 0}) {
    final tp = TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(
              color: color, fontSize: 14, fontWeight: FontWeight.w600)),
      textDirection: TextDirection.ltr,
    )..layout();
    var o = center
        ? at - Offset(tp.width / 2, tp.height / 2)
        : at - Offset(0, tp.height / 2);
    if (!center && o.dx + tp.width > maxX) {
      // Kein Platz rechts: Beschriftung links vom Punkt.
      o = Offset(at.dx - flipOffset - tp.width, o.dy);
    }
    tp.paint(canvas, o);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = _radius(size);

    // Höhenkreise 30° und 60° und Himmelsrichtungen, in den Schiefer geritzt.
    final lines = Path()
      ..addOval(Rect.fromCircle(center: c, radius: r * 2 / 3))
      ..addOval(Rect.fromCircle(center: c, radius: r / 3))
      ..moveTo(c.dx - r, c.dy)
      ..lineTo(c.dx + r, c.dy)
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx, c.dy + r);
    final scratch = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas
      ..drawPath(lines, scratch..color = const Color(0x99000000))
      ..drawPath(lines.shift(const Offset(0.7, 0.9)),
          scratch..color = const Color(0x33FFFFFF));

    // Horizont.
    craftRod(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: r)), 5);

    final dirColor = _kCyan.withValues(alpha: 0.9);
    const gap = inset / 2 + 1;
    _label(canvas, 'N', c - Offset(0, r + gap), dirColor, center: true);
    _label(canvas, 'S', c + Offset(0, r + gap), dirColor, center: true);
    _label(canvas, 'O', c - Offset(r + gap, 0), dirColor, center: true);
    _label(canvas, 'W', c + Offset(r + gap, 0), dirColor, center: true);

    for (final b in bodies) {
      final p = position(size, b.altitude, b.azimuth);
      final dr = dotRadius(b);
      final color = b.name == 'Sonne'
          ? _kSunGold
          : (b.name == 'Mond' ? _kMoonPale : const Color(0xFFEAF7F3));
      canvas.drawCircle(
          p,
          dr * 2.2,
          Paint()
            ..color = color.withValues(alpha: b.name == 'Sonne' ? 0.3 : 0.1)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
      if (!craftPlanet(canvas, b.name, p, dr)) {
        craftBall(canvas, Rect.fromCircle(center: p, radius: dr), color);
      }
      _label(canvas, b.name, p + Offset(dr + 5, 0),
          Colors.white.withValues(alpha: 0.88),
          maxX: size.width - 2, flipOffset: 2 * (dr + 5));
    }
  }

  @override
  bool shouldRepaint(covariant _SkyMapPainter old) => old.bodies != bodies;
}
