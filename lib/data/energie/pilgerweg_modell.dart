// One pilgrim way: its line with kilometres, its stations and stories.

import '../akten/akten_modell.dart';

class PilgerStation {
  const PilgerStation(
      this.name, this.km, this.lat, this.lng, this.text, this.quelle,
      {this.bild});

  final String name;

  /// Distance from the start along the way.
  final double km;
  final double lat;
  final double lng;
  final String text;

  /// "Name | https://..."
  final String quelle;
  final AktenBild? bild;
}

class PilgerPunkt {
  const PilgerPunkt(this.lat, this.lng, this.km);
  final double lat;
  final double lng;
  final double km;
}

class PilgerWeg {
  const PilgerWeg({
    required this.id,
    required this.name,
    required this.unter,
    required this.land,
    required this.kurz,
    required this.geschichte,
    required this.km,
    required this.runde,
    required this.quellen,
    required this.stationen,
    required this.linie,
  });

  final String id;
  final String name;
  final String unter;
  final String land;
  final String kurz;
  final String geschichte;
  final double km;

  /// Ends where it begins.
  final bool runde;
  final List<String> quellen;
  final List<PilgerStation> stationen;

  /// "lat,lng,km lat,lng,km ..."
  final String linie;

  static final _gelesen = <String, List<PilgerPunkt>>{};

  List<PilgerPunkt> get punkte => _gelesen[id] ??= [
        for (final t in linie.split(' '))
          if (t.split(',') case [final a, final b, final c])
            PilgerPunkt(double.parse(a), double.parse(b), double.parse(c)),
      ];

  /// Where one stands after [weit] kilometres.
  PilgerPunkt bei(double weit) {
    final p = punkte;
    if (weit <= p.first.km) return p.first;
    for (var i = 1; i < p.length; i++) {
      final a = p[i - 1];
      final b = p[i];
      if (weit > b.km) continue;
      final f = b.km == a.km ? 1.0 : (weit - a.km) / (b.km - a.km);
      return PilgerPunkt(
          a.lat + (b.lat - a.lat) * f, a.lng + (b.lng - a.lng) * f, weit);
    }
    return p.last;
  }

  /// The part already walked.
  List<PilgerPunkt> bis(double weit) => [
        for (final p in punkte)
          if (p.km < weit) p,
        bei(weit),
      ];

  /// The next station ahead, null at the goal.
  PilgerStation? naechste(double weit) {
    for (final s in stationen) {
      if (s.km > weit) return s;
    }
    return null;
  }
}
