// The pilgrim way on the satellite map: the whole line, the part already
// walked, the stations and where the person stands now.

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;

import '../../../data/energie/pilgerweg_modell.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/wb/wb_material.dart';
import '../../../widgets/wb/wb_satellite_map.dart';
import 'kraftort_heute_teile_screen.dart';

class PilgerKarte extends StatelessWidget {
  const PilgerKarte({
    super.key,
    required this.weg,
    required this.km,
    this.gehtMit = false,
    this.beweglich = false,
    this.onStation,
  });

  final PilgerWeg weg;
  final double km;

  /// Shows the own position.
  final bool gehtMit;
  final bool beweglich;
  final void Function(PilgerStation station)? onStation;

  @override
  Widget build(BuildContext context) {
    final alle = [for (final p in weg.punkte) LatLng(p.lat, p.lng)];
    final ich = weg.bei(km);
    return FlutterMap(
      options: MapOptions(
        initialCameraFit: CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(alle),
            padding: const EdgeInsets.all(28)),
        minZoom: 1,
        maxZoom: 16,
        backgroundColor: const Color(0xFF070B14),
        interactionOptions: InteractionOptions(
            flags: beweglich
                ? InteractiveFlag.all & ~InteractiveFlag.rotate
                : InteractiveFlag.none),
      ),
      children: [
        ...wbSatelliteLayers(context, credit: false),
        PolylineLayer(polylines: [
          Polyline(points: alle, strokeWidth: 3, color: Colors.white70),
          if (gehtMit && km > 0)
            Polyline(
              points: [for (final p in weg.bis(km)) LatLng(p.lat, p.lng)],
              strokeWidth: 5,
              color: ausbauGold,
            ),
        ]),
        MarkerLayer(markers: [
          for (final s in weg.stationen)
            Marker(
              point: LatLng(s.lat, s.lng),
              width: beweglich ? 48 : 14,
              height: beweglich ? 48 : 14,
              child: Semantics(
                button: onStation != null,
                label: s.name,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onStation == null ? null : () => onStation!(s),
                  child: Center(
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: gehtMit && s.km <= km
                            ? ausbauGold
                            : const Color(0xFF1B1E26),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (gehtMit)
            Marker(
              point: LatLng(ich.lat, ich.lng),
              width: 40,
              height: 40,
              child: IgnorePointer(
                child: Semantics(
                  label: 'Hier bist du',
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: geburtAkzent,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: const Icon(Icons.person,
                        size: 22, color: Color(0xFF16121C)),
                  ),
                ),
              ),
            ),
        ]),
      ],
    );
  }
}

/// The map alone, to move and zoom. A tap on a station tells its story.
class PilgerKarteScreen extends StatelessWidget {
  const PilgerKarteScreen(
      {super.key,
      required this.weg,
      required this.km,
      required this.gehtMit,
      required this.onStation});

  final PilgerWeg weg;
  final double km;
  final bool gehtMit;
  final void Function(PilgerStation station) onStation;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF070B14),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0D0E12),
          foregroundColor: Colors.white,
          title: Text(weg.name, style: const TextStyle(fontSize: 18)),
        ),
        body: Column(
          children: [
            Expanded(
              child: PilgerKarte(
                  weg: weg,
                  km: km,
                  gehtMit: gehtMit,
                  beweglich: true,
                  onStation: onStation),
            ),
            const SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: PilgerKartenNachweis(),
              ),
            ),
          ],
        ),
      );
}

class PilgerKartenNachweis extends StatelessWidget {
  const PilgerKartenNachweis({super.key});

  @override
  Widget build(BuildContext context) => const Text(
      'Weg: © OpenStreetMap-Mitwirkende (ODbL), vereinfacht. '
      'Bilder: $wbSatelliteCreditText',
      style: geburtKlein);
}
