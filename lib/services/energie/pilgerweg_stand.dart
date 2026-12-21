// How far the person came on each pilgrim way. Kept on the phone only.

import 'dart:convert';
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

import '../../data/energie/pilgerweg_modell.dart';

/// How a stretch was measured.
enum PilgerArt {
  schritte('Schritte gezählt'),
  standort('mit Standort gemessen'),
  hand('von Hand eingetragen');

  const PilgerArt(this.text);
  final String text;
}

class PilgerEintrag {
  const PilgerEintrag(this.zeit, this.meter, this.art);

  final DateTime zeit;
  final double meter;
  final PilgerArt art;

  Map<String, Object?> toJson() =>
      {'zeit': zeit.toIso8601String(), 'm': meter, 'art': art.name};

  static PilgerEintrag? ausJson(Object? j) {
    if (j is! Map) return null;
    final zeit = DateTime.tryParse('${j['zeit']}');
    final m = j['m'];
    if (zeit == null || m is! num || m <= 0) return null;
    return PilgerEintrag(zeit, m.toDouble(),
        PilgerArt.values.asNameMap()[j['art']] ?? PilgerArt.hand);
  }
}

class PilgerStand {
  PilgerStand({
    this.aktiv,
    this.schrittCm = 70,
    Map<String, List<PilgerEintrag>>? wege,
    Map<String, List<DateTime>>? ziele,
  })  : wege = wege ?? {},
        ziele = ziele ?? {};

  /// Id of the way being walked.
  String? aktiv;

  /// Length of one step.
  int schrittCm;

  /// Oldest first.
  final Map<String, List<PilgerEintrag>> wege;

  /// Days on which a way was finished and begun anew.
  final Map<String, List<DateTime>> ziele;

  double km(String weg) =>
      (wege[weg] ?? const []).fold(0.0, (s, e) => s + e.meter) / 1000;

  /// Everything counted on this day, on all ways.
  double meterAm(DateTime tag) {
    var m = 0.0;
    for (final liste in wege.values) {
      for (final e in liste) {
        if (e.zeit.year == tag.year &&
            e.zeit.month == tag.month &&
            e.zeit.day == tag.day) {
          m += e.meter;
        }
      }
    }
    return m;
  }

  /// Metres still to add when a pedometer shows [schritte] for the whole
  /// day, so nothing counts twice.
  double fehltHeute(int schritte, DateTime jetzt) =>
      math.max(0, schritte * schrittCm / 100 - meterAm(jetzt));

  /// Day on which a station was reached, null if it still lies ahead.
  DateTime? erreicht(String weg, PilgerStation station) {
    final liste = wege[weg] ?? const <PilgerEintrag>[];
    if (liste.isEmpty) return null;
    if (station.km <= 0) return liste.first.zeit;
    var m = 0.0;
    for (final e in liste) {
      m += e.meter;
      // A metre of tolerance for rounding.
      if (m / 1000 >= station.km - 0.001) return e.zeit;
    }
    return null;
  }

  void dazu(String weg, PilgerEintrag e) {
    if (e.meter > 0) (wege[weg] ??= []).add(e);
  }

  void weg(String weg, PilgerEintrag e) => wege[weg]?.remove(e);

  /// Begins a finished way anew.
  void neueRunde(String weg, DateTime jetzt) {
    (ziele[weg] ??= []).add(jetzt);
    wege.remove(weg);
  }

  Map<String, Object?> toJson() => {
        'aktiv': aktiv,
        'schritt': schrittCm,
        'wege': {
          for (final e in wege.entries)
            e.key: [for (final x in e.value) x.toJson()],
        },
        'ziele': {
          for (final e in ziele.entries)
            e.key: [for (final z in e.value) z.toIso8601String()],
        },
      };

  factory PilgerStand.ausJson(Object? j) {
    if (j is! Map) return PilgerStand();
    final aktiv = j['aktiv'];
    final cm = j['schritt'];
    final wege = j['wege'];
    final ziele = j['ziele'];
    return PilgerStand(
      aktiv: aktiv is String ? aktiv : null,
      schrittCm: cm is num ? cm.toInt().clamp(40, 110) : 70,
      wege: {
        if (wege is Map)
          for (final e in wege.entries)
            if (e.value case final List<Object?> liste)
              '${e.key}': [
                for (final x in liste)
                  if (PilgerEintrag.ausJson(x) case final PilgerEintrag y) y,
              ],
      },
      ziele: {
        if (ziele is Map)
          for (final e in ziele.entries)
            if (e.value case final List<Object?> liste)
              '${e.key}': [
                for (final x in liste)
                  if (DateTime.tryParse('$x') case final DateTime z) z,
              ],
      },
    );
  }

  static const _schluessel = 'energie_pilgerweg_v1';

  static Future<PilgerStand> laden() async {
    final p = await SharedPreferences.getInstance();
    final roh = p.getString(_schluessel);
    if (roh == null) return PilgerStand();
    try {
      return PilgerStand.ausJson(jsonDecode(roh));
    } on FormatException {
      return PilgerStand();
    }
  }

  Future<void> sichern() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_schluessel, jsonEncode(toJson()));
  }
}

/// "850 Meter", "12,4 Kilometer".
String pilgerStrecke(double km) => km < 1
    ? '${(km * 1000).round()} Meter'
    : '${km.toStringAsFixed(1).replaceAll('.', ',')} Kilometer';
