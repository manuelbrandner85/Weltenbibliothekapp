// Legends nearby, the same beings among distant peoples, haunted places of the
// world and the state of the earth today.

import 'package:weltenbibliothek/utils/map_clustering_helper.dart';
import 'package:weltenbibliothek/widgets/loeschen.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/unseen.dart';
import '../../../data/unseen_world.dart';
import '../../../data/vorhang/haunted_texts.dart';
import '../../../data/vorhang/raetsel.dart';
import '../../../services/device_location_service.dart';
import '../../../services/moon_calculator.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_satellite_map.dart';
import '../../../widgets/wb/wb_wiki_picture.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../shared/akten/akten_screen.dart';
import 'unseen_screen.dart';

const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.45);
const _quiet = TextStyle(color: Colors.white70, fontSize: 14, height: 1.4);
const _gold = Color(0xFFE8D6A0);
final _button = FilledButton.styleFrom(
  backgroundColor: const Color(0xFFEBBE3A),
  foregroundColor: Colors.black,
  minimumSize: const Size(48, 48),
);

void _go(BuildContext context, Widget screen) => Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );

Marker _pin(LatLng at, String label, VoidCallback onTap, {double size = 34}) =>
    Marker(
      point: at,
      width: 44,
      height: 44,
      child: Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          child: Icon(
            Icons.location_on,
            color: _gold,
            size: size,
            shadows: const [Shadow(blurRadius: 6)],
          ),
        ),
      ),
    );

/// Legends sorted by distance once the member allows the location.
class LegendsScreen extends StatefulWidget {
  const LegendsScreen({super.key});

  @override
  State<LegendsScreen> createState() => _LegendsScreenState();
}

class _LegendsScreenState extends State<LegendsScreen> {
  LatLng? _here;
  bool _busy = false;
  bool _failed = false;

  Future<void> _locate() async {
    setState(() => _busy = true);
    DeviceLocation? l;
    try {
      l = await DeviceLocationService.instance.getCurrent();
    } catch (_) {
      // shown below
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failed = l == null;
      if (l != null) _here = LatLng(l.lat, l.lng);
    });
  }

  @override
  Widget build(BuildContext context) {
    final here = _here;
    double far(UnseenEntry e) => here == null
        ? 0
        : const Distance()
            .as(LengthUnit.Kilometer, here, LatLng(e.lat!, e.lon!));
    final legends = [...unseenLegends];
    if (here != null) legends.sort((a, b) => far(a).compareTo(far(b)));
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Sagen aus deiner Gegend',
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(height: 440, child: UnseenMap(entries: legends)),
        ),
        const SizedBox(height: 12),
        if (here == null)
          FilledButton(
            style: _button,
            onPressed: _busy ? null : _locate,
            child: const Text('Sagen in meiner Nähe zeigen'),
          ),
        if (here == null)
          Text(
            _failed
                ? 'Dein Standort ist nicht freigegeben. Die Karte geht auch so.'
                : 'Dein Standort bleibt auf deinem Gerät.',
            style: _quiet,
          ),
        for (final e in legends)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(e.title, style: _text),
            subtitle: Text(
              here == null ? e.sub : '${e.sub}, ${far(e).round()} km entfernt',
              style: _quiet,
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.white38),
            onTap: () => _go(context, UnseenEntryScreen(entry: e)),
          ),
      ],
    );
  }
}

/// The same being in places that are far apart.
class SameBeingsScreen extends StatelessWidget {
  const SameBeingsScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Wesen im Vergleich',
        children: [
          const Text(
            'Völker, die sich nie trafen, erzählen fast dasselbe.',
            style: _text,
          ),
          for (final g in sameBeings)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(g.title, style: _text),
              subtitle:
                  Text(g.beings.map((b) => b.$1).join(', '), style: _quiet),
              trailing: const Icon(Icons.chevron_right, color: Colors.white38),
              onTap: () => _go(context, SameBeingScreen(group: g)),
            ),
        ],
      );
}

class SameBeingScreen extends StatelessWidget {
  const SameBeingScreen({super.key, required this.group});

  final SameBeing group;

  @override
  Widget build(BuildContext context) {
    void open(String name) {
      final hits = unseenBeings.where((e) => e.title == name);
      if (hits.isNotEmpty) _go(context, UnseenEntryScreen(entry: hits.first));
    }

    return WBSubPage(
      world: WBWorld.vorhang,
      title: group.title,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 440,
            child: FlutterMap(
              options: MapOptions(
                initialCameraFit: CameraFit.coordinates(
                  coordinates: [
                    for (final b in group.beings) LatLng(b.$2, b.$3),
                  ],
                  padding: const EdgeInsets.fromLTRB(40, 60, 70, 40),
                ),
                minZoom: 0.5,
                maxZoom: 10,
              ),
              children: [
                ...wbSatelliteLayers(context),
                MarkerLayer(
                  markers: [
                    for (final b in group.beings)
                      _pin(LatLng(b.$2, b.$3), b.$1, () => open(b.$1)),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(group.told, style: _text),
        const SizedBox(height: 12),
        Text(group.why, style: _text),
        // The pictures of the same figure below each other.
        ...unseenRows(context, [
          for (final b in group.beings)
            ...unseenBeings.where((e) => e.title == b.$1),
        ]),
        for (final b in group.beings
            .where((b) => !unseenBeings.any((e) => e.title == b.$1)))
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.location_on, color: _gold),
            title: Text(b.$1, style: _text),
          ),
      ],
    );
  }
}

/// Haunted places, legends and riddles of the whole world on one map.
class HauntedWorldScreen extends StatefulWidget {
  const HauntedWorldScreen({super.key});

  @override
  State<HauntedWorldScreen> createState() => _HauntedWorldScreenState();
}

class _HauntedWorldScreenState extends State<HauntedWorldScreen> {
  static const _kinds = ['Spukorte', 'Sagen', 'Rätsel'];
  final _shown = {..._kinds};

  void _show(BuildContext context, HauntedPin p) {
    final english = p.article.startsWith('en:');
    final title = english ? p.article.substring(3) : p.article;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF191512),
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PlainText(title, style: _text.copyWith(fontSize: 20)),
              Text(p.land, style: _quiet),
              const SizedBox(height: 8),
              Text(hauntedTexts[p.article] ?? '', style: _text),
              const SizedBox(height: 12),
              WbWikiPicture(
                article: p.article,
                linkText: 'Artikel und Bildrechte bei Wikipedia',
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Weltkarte',
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final k in _kinds)
                FilterChip(
                  label: Text(k),
                  selected: _shown.contains(k),
                  onSelected: (on) =>
                      setState(() => on ? _shown.add(k) : _shown.remove(k)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: (MediaQuery.sizeOf(context).height - 260).clamp(360, 900),
              child: FlutterMap(
                options: const MapOptions(
                  initialCenter: LatLng(35, 0),
                  initialZoom: 1.6,
                  minZoom: 1,
                  maxZoom: 16,
                ),
                children: [
                  ...wbSatelliteLayers(context),
                  MapClusteringHelper.createClusterLayer(
                    clusterColor: const Color(0xFF5A4316),
                    maxClusterRadius: 60,
                    showPopup: false,
                    markers: [
                      if (_shown.contains('Spukorte'))
                        for (final p in hauntedPins)
                          _pin(
                            LatLng(p.lat, p.lon),
                            p.article,
                            () => _show(context, p),
                            size: 24,
                          ),
                      if (_shown.contains('Sagen'))
                        for (final e in unseenLegends)
                          _pin(
                            LatLng(e.lat!, e.lon!),
                            e.title,
                            () => _go(context, UnseenEntryScreen(entry: e)),
                            size: 26,
                          ),
                      if (_shown.contains('Rätsel'))
                        for (final o in raetselOrte)
                          if (aktenThema(o.id) case final t?)
                            _pin(
                              LatLng(o.lat, o.lon),
                              t.titel,
                              () => _go(
                                  context,
                                  AktenThemaScreen(
                                      world: WBWorld.vorhang, thema: t)),
                              size: 34,
                            ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${hauntedPins.length} Spukorte, ${unseenLegends.length} Sagen und '
            '${raetselOrte.length} Rätsel. Große Nadeln gehören zu Rätseln. '
            'Spukorte nach Wikipedia, Stand Dezember 2026.',
            style: _quiet,
          ),
        ],
      );
}

/// Newest planetary K index of the list from NOAA.
@visibleForTesting
double latestKp(List<dynamic> rows) {
  final last = rows.last;
  final value = last is Map ? last['Kp'] ?? last['kp'] : (last as List)[1];
  return double.parse('$value');
}

String kpText(double kp) => switch (kp) {
      < 3 => 'Ruhig. Das Magnetfeld der Erde ist heute kaum gestört.',
      < 5 => 'Leicht unruhig. Das kommt oft vor.',
      < 7 => 'Magnetischer Sturm. Im Norden sind Polarlichter möglich.',
      _ => 'Starker magnetischer Sturm. Polarlichter sind vielleicht auch bei '
          'uns zu sehen.',
    };

/// Magnetic field, moon and a small diary that stays on the device.
class EarthTodayScreen extends StatefulWidget {
  const EarthTodayScreen({super.key});

  @override
  State<EarthTodayScreen> createState() => _EarthTodayScreenState();
}

class _EarthTodayScreenState extends State<EarthTodayScreen> {
  static const _key = 'unseen_diary_v1';
  final _note = TextEditingController();
  double? _kp;
  bool _failed = false;
  List<Map<String, dynamic>> _diary = [];
  final _moon = calculateMoonSnapshot(DateTime.now().toUtc());

  @override
  void initState() {
    super.initState();
    _loadKp();
    _loadDiary();
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _loadKp() async {
    try {
      final r = await http
          .get(Uri.https('services.swpc.noaa.gov',
              '/products/noaa-planetary-k-index.json'))
          .timeout(const Duration(seconds: 15));
      final kp = latestKp(jsonDecode(r.body) as List);
      if (mounted) setState(() => _kp = kp);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _loadDiary() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null || !mounted) return;
    setState(() {
      _diary = (jsonDecode(raw) as List).cast<Map<String, dynamic>>().toList();
    });
  }

  Future<void> _save() async => (await SharedPreferences.getInstance())
      .setString(_key, jsonEncode(_diary));

  void _add() {
    final text = _note.text.trim();
    if (text.isEmpty) return;
    final now = DateTime.now();
    setState(() {
      _diary.insert(0, {
        'day': '${now.day}.${now.month}.${now.year}',
        'kp': _kp,
        'moon': _moon.phaseLabel,
        'text': text,
      });
      _note.clear();
    });
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final kp = _kp;
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Energie der Erde heute',
      children: [
        Text('Magnetfeld', style: _text.copyWith(color: _gold)),
        Text(
          kp != null
              ? 'Kp-Wert ${kp.toStringAsFixed(1).replaceAll('.', ',')} von 9. '
                  '${kpText(kp)}'
              : _failed
                  ? 'Der Messwert lädt gerade nicht.'
                  : 'Messwert lädt',
          style: _text,
        ),
        const Text('Quelle: US-Wetterbehörde NOAA', style: _quiet),
        const SizedBox(height: 16),
        Text('Mond', style: _text.copyWith(color: _gold)),
        Text(
          '${_moon.phaseLabel}, ${(_moon.illumination * 100).round()} % '
          'beleuchtet',
          style: _text,
        ),
        const SizedBox(height: 16),
        const Text(
          'Ob das Magnetfeld oder der Mond auf Menschen wirkt, ist noch nicht '
          'geklärt. '
          'Mit deinem Tagebuch kannst du es bei dir selbst beobachten.',
          style: _text,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          minLines: 2,
          maxLines: 6,
          maxLength: 500,
          style: _text,
          decoration: InputDecoration(
            hintText: 'Wie hast du geschlafen? Was hast du gespürt?',
            hintStyle: const TextStyle(color: Colors.white60),
            filled: true,
            fillColor: const Color(0x14FFFFFF),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        FilledButton(
          style: _button,
          onPressed: _add,
          child: const Text('Ins Tagebuch schreiben'),
        ),
        const Text('Bleibt nur auf diesem Gerät.', style: _quiet),
        for (final (n, d) in _diary.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: PlainText('${d['text']}', style: _text),
            subtitle: Text(
              '${d['day']}, ${d['moon']}'
              '${d['kp'] == null ? '' : ', Kp ${'${d['kp']}'.replaceAll('.', ',')}'}',
              style: _quiet,
            ),
            trailing: IconButton(
              tooltip: 'Löschen',
              icon: const Icon(Icons.delete, color: Colors.white54),
              onPressed: () {
                final weg = _diary[n];
                setState(() => _diary.removeAt(n));
                _save();
                zeigeRueckgaengig(
                    ScaffoldMessenger.of(context), 'Eintrag gelöscht.', () {
                  if (!mounted) return;
                  setState(() => _diary.insert(n.clamp(0, _diary.length), weg));
                  _save();
                });
              },
            ),
          ),
      ],
    );
  }
}

/// Real value of the compass sensor, with the usual causes.
class MagnetScreen extends StatefulWidget {
  const MagnetScreen({super.key});

  @override
  State<MagnetScreen> createState() => _MagnetScreenState();
}

class _MagnetScreenState extends State<MagnetScreen> {
  StreamSubscription<MagnetometerEvent>? _sensor;
  Timer? _wait;
  double? _now;
  double? _start;
  bool _missing = kIsWeb;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) return;
    _wait = Timer(const Duration(seconds: 4), () {
      if (mounted && _now == null) setState(() => _missing = true);
    });
    _sensor = magnetometerEventStream(
      samplingPeriod: const Duration(milliseconds: 200),
    ).listen(
      (e) {
        if (!mounted) return;
        final v = sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
        setState(() {
          _missing = false;
          _now = _now == null ? v : _now! * 0.7 + v * 0.3;
          _start ??= v;
        });
      },
      onError: (Object _) {
        if (mounted) setState(() => _missing = true);
      },
    );
  }

  @override
  void dispose() {
    _wait?.cancel();
    _sensor?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = _now;
    final change = now == null ? 0 : (now - _start!).round();
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Magnetfeld messen',
      children: [
        if (_missing)
          const Text(
            'Dieses Gerät hat keinen Magnetsensor, oder du bist im Browser. '
            'In der App auf dem Handy geht es meistens.',
            style: _text,
          )
        else if (now == null)
          const Center(child: CircularProgressIndicator())
        else ...[
          Text('${now.round()} Mikrotesla',
              style: _text.copyWith(fontSize: 34)),
          Text(
            change == 0
                ? 'Keine Änderung seit dem Start'
                : 'Seit dem Start ${change > 0 ? 'plus' : 'minus'} '
                    '${change.abs()}',
            style: _text,
          ),
          const SizedBox(height: 8),
          FilledButton(
            style: _button,
            onPressed: () => setState(() => _start = _now),
            child: const Text('Hier neu beginnen'),
          ),
        ],
        const SizedBox(height: 16),
        const Text(
          'Die Erde selbst hat bei uns etwa 48 Mikrotesla. Ist der Wert viel '
          'höher, such zuerst nach Stromkabeln, Lautsprechern, Kühlschrank, '
          'Heizkörpern oder Stahl in der Wand. Auch eine Handyhülle mit Magnet '
          'stört.',
          style: _text,
        ),
        const SizedBox(height: 12),
        const Text(
          'Das Gerät misst Magnetfelder und sonst nichts. Dass Geister eines '
          'haben, ist nie gezeigt worden.',
          style: _text,
        ),
      ],
    );
  }
}
