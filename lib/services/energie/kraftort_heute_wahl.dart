// Which places of power lie near, which one is suggested today, and what the
// person noted there. Everything stays on the phone.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../data/karten_modell.dart';
import 'ortslinien_rechnung.dart' show entfernungKm;

/// Up to here a place counts as an outing for one day, in kilometres.
const double kraftortTagesausflug = 150;

class NaherKraftort {
  const NaherKraftort(this.ort, this.km);
  final KartenOrt ort;

  /// As the crow flies.
  final double km;
}

/// The [anzahl] nearest places, nearest first.
List<NaherKraftort> naheKraftorte(
    List<KartenOrt> orte, double lat, double lng,
    {int anzahl = 6}) {
  final alle = [
    for (final o in orte)
      NaherKraftort(o, entfernungKm(lat, lng, o.lat, o.lng)),
  ]..sort((a, b) => a.km.compareTo(b.km));
  return alle.take(anzahl).toList();
}

/// Today's suggestion: the same all day, another one tomorrow. Places that
/// were not visited yet come first, then those for a day trip.
NaherKraftort? kraftortVorschlag(
    List<NaherKraftort> nahe, Set<String> besucht, DateTime tag) {
  if (nahe.isEmpty) return null;
  final neu = [
    for (final n in nahe)
      if (!besucht.contains(n.ort.name)) n,
  ];
  final auswahl = neu.isEmpty ? nahe : neu;
  final kurz = [
    for (final n in auswahl)
      if (n.km <= kraftortTagesausflug) n,
  ];
  final liste = kurz.isEmpty ? auswahl.take(2).toList() : kurz;
  final nr = DateTime.utc(tag.year, tag.month, tag.day)
          .millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  return liste[nr % liste.length];
}

/// "800 Meter", "4,2 Kilometer", "120 Kilometer", as the crow flies.
String kraftortWeg(double km) {
  if (km < 1) return '${(km * 10).round() * 100} Meter';
  if (km < 10) {
    return '${km.toStringAsFixed(1).replaceAll('.', ',')} Kilometer';
  }
  return '${km.round()} Kilometer';
}

/// Address that opens the route in the maps app of the phone.
String kraftortRoute(double lat, double lng) =>
    'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng';

class KraftortBesuch {
  const KraftortBesuch(this.name, this.zeit, {this.notiz = ''});

  final String name;
  final DateTime zeit;
  final String notiz;
}

/// A place of power of one's own, such as a tree or a bench at a stream.
class EigenerKraftort {
  const EigenerKraftort(this.name, this.lat, this.lng);

  final String name;
  final double lat;
  final double lng;
}

class KraftortSpeicher {
  KraftortSpeicher._();

  static const _besuche = 'energie_kraftort_besuche_v1';
  static const _eigene = 'energie_kraftort_eigene_v1';

  static List<Map<Object?, Object?>> _liste(String? roh) {
    if (roh == null) return [];
    try {
      final j = jsonDecode(roh);
      return j is List ? j.whereType<Map<Object?, Object?>>().toList() : [];
    } on FormatException {
      return [];
    }
  }

  /// Newest first.
  static Future<List<KraftortBesuch>> besuche() async {
    final p = await SharedPreferences.getInstance();
    return besucheLesen(p.getString(_besuche));
  }

  static List<KraftortBesuch> besucheLesen(String? roh) {
    final alle = <KraftortBesuch>[];
    for (final j in _liste(roh)) {
      final zeit = DateTime.tryParse('${j['zeit']}');
      final name = j['name'];
      if (zeit == null || name is! String) continue;
      alle.add(KraftortBesuch(name, zeit, notiz: '${j['notiz'] ?? ''}'));
    }
    return alle..sort((a, b) => b.zeit.compareTo(a.zeit));
  }

  static Future<List<KraftortBesuch>> besucht(KraftortBesuch b) async {
    final alle = [b, ...await besuche()];
    await _besucheSchreiben(alle);
    return alle;
  }

  static Future<List<KraftortBesuch>> besuchWeg(KraftortBesuch b) async {
    final alle = [
      for (final a in await besuche())
        if (a.zeit != b.zeit) a,
    ];
    await _besucheSchreiben(alle);
    return alle;
  }

  static Future<void> _besucheSchreiben(List<KraftortBesuch> alle) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
        _besuche,
        jsonEncode([
          for (final a in alle)
            {
              'name': a.name,
              'zeit': a.zeit.toIso8601String(),
              'notiz': a.notiz,
            },
        ]));
  }

  static Future<List<EigenerKraftort>> eigene() async {
    final p = await SharedPreferences.getInstance();
    final alle = <EigenerKraftort>[];
    for (final j in _liste(p.getString(_eigene))) {
      final lat = j['lat'];
      final lng = j['lng'];
      final name = j['name'];
      if (lat is! num || lng is! num || name is! String) continue;
      alle.add(EigenerKraftort(name, lat.toDouble(), lng.toDouble()));
    }
    return alle;
  }

  static Future<List<EigenerKraftort>> eigenerDazu(EigenerKraftort o) async {
    final alle = [
      for (final a in await eigene())
        if (a.name != o.name) a,
      o,
    ];
    await _eigeneSchreiben(alle);
    return alle;
  }

  static Future<List<EigenerKraftort>> eigenerWeg(EigenerKraftort o) async {
    final alle = [
      for (final a in await eigene())
        if (a.name != o.name) a,
    ];
    await _eigeneSchreiben(alle);
    return alle;
  }

  static Future<void> _eigeneSchreiben(List<EigenerKraftort> alle) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
        _eigene,
        jsonEncode([
          for (final o in alle) {'name': o.name, 'lat': o.lat, 'lng': o.lng},
        ]));
  }
}
