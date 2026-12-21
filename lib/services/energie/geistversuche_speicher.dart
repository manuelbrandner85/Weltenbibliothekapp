// Two own tests: steering chance as in Princeton, and sending a picture to
// another person. Everything is counted, also what was broken off, and stays
// on this phone.

import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/saved_entries.dart';
import '../rv_blindversuch.dart';

/// Coins in one series and series in one run.
const gvMuenzen = 200;
const gvReihen = 10;

/// One series: how many of the [gvMuenzen] coins fell on 1.
int gvReihe(Random zufall) {
  var einsen = 0;
  for (var i = 0; i < gvMuenzen; i++) {
    if (zufall.nextBool()) einsen++;
  }
  return einsen;
}

/// A run with the wish made before.
class ZufallsLauf {
  const ZufallsLauf(
      {required this.wann, required this.hoch, required this.reihen});

  factory ZufallsLauf.fromJson(Map<String, dynamic> j) => ZufallsLauf(
        wann: DateTime.parse('${j['wann']}'),
        hoch: j['hoch'] == true,
        reihen: [
          for (final r in j['reihen'] as List)
            if (r is num && r >= 0 && r <= gvMuenzen) r.toInt(),
        ],
      );

  final DateTime wann;

  /// Wished for many ones.
  final bool hoch;
  final List<int> reihen;

  bool get fertig => reihen.length == gvReihen;
  int get muenzen => reihen.length * gvMuenzen;

  /// Coins that fell as wished.
  int get treffer {
    final einsen = reihen.fold<int>(0, (a, b) => a + b);
    return hoch ? einsen : muenzen - einsen;
  }

  /// Hits above (or below) one half after each series, starting with 0.
  List<int> get verlauf {
    final out = <int>[0];
    for (final r in reihen) {
      final wie = hoch ? r : gvMuenzen - r;
      out.add(out.last + wie - gvMuenzen ~/ 2);
    }
    return out;
  }

  Map<String, dynamic> toJson() =>
      {'wann': wann.toIso8601String(), 'hoch': hoch, 'reihen': reihen};
}

/// All runs together against pure chance.
class ZufallsBilanz {
  const ZufallsBilanz(this.muenzen, this.treffer);

  factory ZufallsBilanz.aus(Iterable<ZufallsLauf> laeufe) {
    var n = 0;
    var t = 0;
    for (final l in laeufe) {
      n += l.muenzen;
      t += l.treffer;
    }
    return ZufallsBilanz(n, t);
  }

  final int muenzen;
  final int treffer;

  double get prozent => muenzen == 0 ? 50 : treffer * 100 / muenzen;

  /// Distance from the middle in standard deviations.
  double get z => muenzen == 0 ? 0 : (2 * treffer - muenzen) / sqrt(muenzen);

  /// Chance to land at least this far in the wished direction by luck alone.
  double get glueck => 1 - _normal(z);

  /// Distribution function of the normal curve (Abramowitz and Stegun
  /// 26.2.17, error below 0.0000001).
  static double _normal(double x) {
    if (x < 0) return 1 - _normal(-x);
    final t = 1 / (1 + 0.2316419 * x);
    final dichte = exp(-x * x / 2) / sqrt(2 * pi);
    final reihe = t *
        (0.319381530 +
            t *
                (-0.356563782 +
                    t *
                        (1.781477937 +
                            t * (-1.821255978 + t * 1.330274429))));
    return 1 - dichte * reihe;
  }

  /// What the number means, in plain German.
  String get erklaerung {
    if (muenzen == 0) {
      return 'Noch kein Lauf. Ohne jeden Einfluss landen die Münzen bei etwa '
          '50 Prozent.';
    }
    if (z >= 3) {
      return 'So weit in deine Richtung kommt der reine Zufall sehr selten. '
          'Mach weiter und schau, ob es bleibt.';
    }
    if (z >= 1.65) {
      return 'Das liegt etwas in deiner Richtung. Durch Glück allein kommt so '
          'etwas höchstens in einem von zwanzig Fällen vor.';
    }
    if (z <= -1.65) {
      return 'Die Münzen fielen eher gegen deinen Wunsch. Auch das schafft der '
          'Zufall ab und zu.';
    }
    return 'Das passt gut zum reinen Zufall. Eine kleine Abweichung ist ganz '
        'normal.';
  }
}

/// One picture sent from one person to the other.
class GedankenRunde {
  const GedankenRunde(
      {required this.wann, required this.ziel, required this.wahl});

  factory GedankenRunde.fromJson(Map<String, dynamic> j) => GedankenRunde(
        wann: DateTime.parse('${j['wann']}'),
        ziel: '${j['ziel']}',
        wahl: '${j['wahl']}',
      );

  final DateTime wann;
  final String ziel;
  final String wahl;

  bool get treffer => ziel == wahl;

  Map<String, dynamic> toJson() =>
      {'wann': wann.toIso8601String(), 'ziel': ziel, 'wahl': wahl};
}

/// Hits against chance, one of four, counted like the remote viewing tool.
RvStatistik gedankenBilanz(Iterable<GedankenRunde> runden) =>
    RvStatistik(runden.length, runden.where((r) => r.treffer).length);

class GeistSpeicher {
  static const laeufeKey = 'energie_geistversuche_zufall';
  static const rundenKey = 'energie_geistversuche_gedanken';

  static Future<List<ZufallsLauf>> laeufe() async => savedEntries(
      await SharedPreferences.getInstance(), laeufeKey, ZufallsLauf.fromJson);

  static Future<List<GedankenRunde>> runden() async => savedEntries(
      await SharedPreferences.getInstance(),
      rundenKey,
      GedankenRunde.fromJson);

  static Future<bool> merkeLauf(ZufallsLauf l) async {
    if (l.reihen.isEmpty) return true;
    final alle = [...await laeufe(), l];
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(
        laeufeKey, jsonEncode([for (final x in alle) x.toJson()]));
  }

  static Future<bool> merkeRunde(GedankenRunde r) async {
    final alle = [...await runden(), r];
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(
        rundenKey, jsonEncode([for (final x in alle) x.toJson()]));
  }
}

/// 50.4 becomes 50,4.
String gvKomma(double zahl) => zahl.toStringAsFixed(1).replaceAll('.', ',');
