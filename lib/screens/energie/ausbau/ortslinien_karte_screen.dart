// World map with the lines of the birth chart: a small one inside a page and
// the big one, where a tap on any place tells which lines run near it.

import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;

import '../../../data/energie/ortslinien_texte.dart';
import '../../../services/energie/ortslinien_rechnung.dart';
import '../../../services/energie/sternenhimmel_planeten.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_material.dart';
import '../../../widgets/wb/wb_satellite_map.dart';
import '../../../widgets/wb/wb_tabs.dart';
import '../../../utils/wb_toast.dart';
import 'kraftort_heute_teile_screen.dart';

const _farben = <String, Color>{
  'sun': Color(0xFFFFD25A),
  'moon': Color(0xFFE4E8F2),
  'mercury': Color(0xFF9FD8C8),
  'venus': Color(0xFFFF9EC0),
  'mars': Color(0xFFFF6B4A),
  'jupiter': Color(0xFFFFB46B),
  'saturn': Color(0xFFC9B48A),
  'uranus': Color(0xFF7FE3F0),
  'neptune': Color(0xFF7FA3FF),
  'pluto': Color(0xFFC39BFF),
};

/// Lines on the satellite map, without any controls.
class OrtslinienKarte extends StatelessWidget {
  const OrtslinienKarte({
    super.key,
    required this.linien,
    this.orte = const [],
    this.punkt,
    this.onTippen,
    this.namen = true,
    this.mitte = const LatLng(24, 12),
    this.zoom = 0.7,
  });

  final List<Ortslinie> linien;
  final List<LinienOrt> orte;
  final LatLng? punkt;
  final ValueChanged<LatLng>? onTippen;
  final bool namen;
  final LatLng mitte;
  final double zoom;

  /// Place of the name on the line, stepped so that names do not cover each
  /// other.
  LatLng? _namensort(int i, Ortslinie l) {
    final breite = 46.0 - (i % 5) * 18;
    LatLng? bester;
    var naechste = double.infinity;
    for (final t in l.teile) {
      for (final (b, lng) in t) {
        final d = (b - breite).abs();
        if (d < naechste) {
          naechste = d;
          bester = LatLng(b, lng);
        }
      }
    }
    return bester;
  }

  @override
  Widget build(BuildContext context) {
    final p = punkt;
    return FlutterMap(
      options: MapOptions(
        initialCenter: mitte,
        initialZoom: zoom,
        minZoom: 0.5,
        maxZoom: 10,
        backgroundColor: const Color(0xFF070B14),
        interactionOptions: InteractionOptions(
            flags: onTippen == null
                ? InteractiveFlag.none
                : InteractiveFlag.all & ~InteractiveFlag.rotate),
        onTap: (_, ort) => onTippen?.call(ort),
      ),
      children: [
        ...wbSatelliteLayers(context, credit: false),
        PolylineLayer(polylines: [
          for (final l in linien)
            for (final t in l.teile)
              Polyline(
                points: [for (final (b, lng) in t) LatLng(b, lng)],
                strokeWidth: linien.length > 12 ? 1.6 : 2.6,
                color: (_farben[l.planet] ?? ausbauGold).withValues(
                    alpha: l.achse == Achse.ac || l.achse == Achse.mc
                        ? 0.95
                        : 0.7),
              ),
        ]),
        MarkerLayer(markers: [
          if (namen && linien.length <= 12)
            for (final (i, l) in linien.indexed)
              if (_namensort(i, l) case final LatLng o)
                Marker(
                  point: o,
                  width: 110,
                  height: 26,
                  child: Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                          color: const Color(0xB3000000),
                          borderRadius: BorderRadius.circular(6)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        child: Text(l.name,
                            maxLines: 1,
                            textScaler: TextScaler.noScaling,
                            style: TextStyle(
                                color: _farben[l.planet] ?? ausbauGold,
                                fontSize: 13,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ),
          for (final o in orte)
            Marker(
              point: LatLng(o.lat, o.lng),
              width: 76,
              height: 64,
              child: WBMapPin(
                  color: ausbauGold, icon: Icons.place, label: o.name),
            ),
          if (p != null)
            Marker(
              point: p,
              width: 40,
              height: 40,
              child: const Icon(Icons.my_location,
                  color: Colors.white,
                  size: 30,
                  shadows: [Shadow(color: Colors.black, blurRadius: 6)]),
            ),
        ]),
      ],
    );
  }
}

/// Lines near a place with their meaning.
class OrtslinienDeutung extends StatelessWidget {
  const OrtslinienDeutung(this.nah, {super.key, this.hoechstens = 4});

  final List<NaheLinie> nah;
  final int hoechstens;

  @override
  Widget build(BuildContext context) {
    if (nah.isEmpty) {
      return Text(
          'Im Umkreis von ${ortslinienNah.round()} Kilometern läuft keine '
          'deiner Linien. Das ist weder gut noch schlecht: Der Ort bringt '
          'nach dieser Methode kein eigenes Thema mit.',
          style: geburtText);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final n in nah.take(hoechstens))
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(n.linie.name, style: ausbauStark),
                Text(
                    '${himmelsKoerper[n.linie.planet]} ${n.linie.achse.text}. '
                    'Die Linie läuft ${entfernungText(n.km)}. Sie steht für: '
                    '${ortslinienAchsen[n.linie.achse]}.',
                    style: geburtKlein),
                const SizedBox(height: 4),
                Text(ortslinienTexte[n.linie.id]!, style: geburtText),
              ],
            ),
          ),
      ],
    );
  }
}

/// The big map.
class OrtslinienKarteScreen extends StatefulWidget {
  const OrtslinienKarteScreen({
    super.key,
    required this.linien,
    this.orte = const [],
    this.start,
    this.wunsch = 0,
  });

  final List<Ortslinie> linien;
  final List<LinienOrt> orte;

  /// Place that is already chosen.
  final LinienOrt? start;

  /// 0 for all lines, otherwise one of [ortslinienWuensche].
  final int wunsch;

  @override
  State<OrtslinienKarteScreen> createState() => _OrtslinienKarteScreenState();
}

class _OrtslinienKarteScreenState extends State<OrtslinienKarteScreen> {
  late int _wunsch = widget.wunsch;
  late List<LinienOrt> _orte = widget.orte;
  LinienOrt? _ort;

  @override
  void initState() {
    super.initState();
    _ort = widget.start;
  }

  void _tippen(LatLng p) {
    // A city or own place under the finger gives its name to the spot.
    LinienOrt? naechster;
    var weg = 120.0;
    for (final o in [..._orte, ...ortslinienStaedte]) {
      final km = entfernungKm(p.latitude, p.longitude, o.lat, o.lng);
      if (km < weg) {
        weg = km;
        naechster = o;
      }
    }
    setState(() => _ort = naechster ??
        LinienOrt(
            '${_grad(p.latitude, 'Nord', 'Süd')}, '
            '${_grad(p.longitude, 'Ost', 'West')}',
            p.latitude.clamp(-90.0, 90.0),
            p.longitude));
  }

  String _grad(double g, String plus, String minus) =>
      '${g.abs().round()} Grad ${g < 0 ? minus : plus}';

  Future<void> _merken(LinienOrt o) async {
    try {
      final alle = await OrtslinienSpeicher.dazu(o);
      if (!mounted) return;
      setState(() => _orte = alle);
      WBToast.success(context, '${o.name} steht jetzt bei deinen Orten.');
    } catch (e) {
      debugPrint('Ortslinien: $e');
      if (mounted) {
        WBToast.error(context, 'Das Speichern hat nicht geklappt.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final linien = _wunsch == 0
        ? widget.linien
        : [
            for (final l in widget.linien)
              if (ortslinienWuensche[_wunsch - 1].linien.contains(l.id)) l,
          ];
    final ort = _ort;
    final gemerkt = ort != null && _orte.any((o) => o.name == ort.name);
    return Scaffold(
      backgroundColor: const Color(0xFF070B14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0E12),
        foregroundColor: Colors.white,
        title: const Text('Deine Linien',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: WBTabs(
                world: WBWorld.energie,
                labels: ['Alle', for (final w in ortslinienWuensche) w.name],
                selected: _wunsch,
                onSelected: (i) => setState(() => _wunsch = i),
              ),
            ),
            Expanded(
              flex: 6,
              child: OrtslinienKarte(
                linien: linien,
                orte: _orte,
                punkt: ort == null ? null : LatLng(ort.lat, ort.lng),
                mitte: ort == null
                    ? const LatLng(24, 12)
                    : LatLng(ort.lat.clamp(-60.0, 60.0), ort.lng),
                zoom: ort == null ? 0.9 : 2.4,
                onTippen: _tippen,
              ),
            ),
            Expanded(
              flex: 5,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: ort == null
                    ? const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tipp auf einen Ort', style: ausbauStark),
                          SizedBox(height: 4),
                          Text(
                              'Dann siehst du, welche deiner Linien in der '
                              'Nähe laufen und was sie bedeuten sollen. Zieh '
                              'die Karte mit zwei Fingern größer.',
                              style: geburtText),
                          SizedBox(height: 12),
                          Text(wbSatelliteCreditText, style: geburtKlein),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ort.name,
                              style: ausbauStark.copyWith(fontSize: 20)),
                          const SizedBox(height: 10),
                          OrtslinienDeutung(naheLinien(
                              widget.linien, ort.lat, ort.lng)),
                          if (!gemerkt)
                            OutlinedButton.icon(
                              style: ausbauLeise,
                              onPressed: () => unawaited(_merken(ort)),
                              icon: const Icon(Icons.bookmark_border, size: 20),
                              label: const Text('Zu meinen Orten'),
                            ),
                          const SizedBox(height: 12),
                          const Text(wbSatelliteCreditText,
                              style: geburtKlein),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
