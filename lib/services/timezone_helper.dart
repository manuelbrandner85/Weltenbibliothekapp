// Koordinate + Ortszeit -> UTC-Offset (Stunden).
//
// Die Spirit-Werkzeuge brauchen den Offset, der am Geburtsort zur Geburtszeit
// galt. Der nächstgelegene Referenzort aus `timezone_history.dart` bestimmt
// die Zeitzone, deren Uhrumstellungen seit 1920 dort hinterlegt sind (z. B.
// keine Sommerzeit in Deutschland von 1950 bis 1979).
//
// Grenzen:
//  - Nahe an Ländergrenzen kann der Referenzort des Nachbarlandes näher sein.
//    In Mitteleuropa ist die Uhrzeit dort seit 1981 trotzdem gleich.
//  - Vor 1920 gilt der Offset von 1920, nach 2030 der letzte bekannte.

import 'dart:math' as math;

import '../data/timezone_history.dart';

class TimezoneHelper {
  TimezoneHelper._();

  // Berlin: Annahme, wenn kein Geburtsort mit Koordinaten bekannt ist.
  static const double _defaultLat = 52.5;
  static const double _defaultLng = 13.37;

  static List<List<double>>? _placesCache;
  static final Map<int, List<List<int>>> _historyCache = {};

  /// UTC-Offset in Stunden. [localDate] wird als Uhrzeit am Ort gelesen.
  /// Beispiel: Wien 15.7.2000 -> 2.0, Wien 15.1.2000 -> 1.0, Mumbai -> 5.5
  static double offsetForCoordinate(
    double lat,
    double lng,
    DateTime localDate,
  ) {
    final zone = _nearestZone(lat, lng);
    final segments = _historyCache.putIfAbsent(zone, () => _decode(zone));
    final wall = DateTime.utc(
          localDate.year,
          localDate.month,
          localDate.day,
          localDate.hour,
          localDate.minute,
        ).millisecondsSinceEpoch ~/
        60000;
    var offset = segments.first[1];
    for (var i = 1; i < segments.length; i++) {
      // Die Umstellung gilt, sobald die Uhr vor der Umstellung sie erreicht.
      // Eine doppelte Stunde im Herbst zählt damit als Sommerzeit.
      if (wall - offset < segments[i][0]) break;
      offset = segments[i][1];
    }
    return offset / 60.0;
  }

  /// Offset für das Profil, null ohne Koordinaten.
  static double? inferOffsetHours({
    required double? latitude,
    required double? longitude,
    required DateTime? birthDate,
  }) {
    if (latitude == null || longitude == null) return null;
    if (!latitude.isFinite || !longitude.isFinite) return null;
    return offsetForCoordinate(
      latitude,
      longitude,
      birthDate ?? DateTime.now(),
    );
  }

  /// Offset zur Ortszeit [local]: aus den Koordinaten, sonst
  /// [storedOffsetHours], sonst deutsche Zeit.
  static double birthOffsetHours({
    required DateTime local,
    double? latitude,
    double? longitude,
    double? storedOffsetHours,
  }) =>
      inferOffsetHours(
        latitude: latitude,
        longitude: longitude,
        birthDate: local,
      ) ??
      storedOffsetHours ??
      offsetForCoordinate(_defaultLat, _defaultLng, local);

  /// Gemeinsamer Weg aller Horoskop-Werkzeuge: Ortszeit der Geburt -> UTC.
  /// Die Zeitzone des Geräts spielt keine Rolle.
  static DateTime birthMomentUtc({
    required DateTime local,
    double? latitude,
    double? longitude,
    double? storedOffsetHours,
  }) {
    final offset = birthOffsetHours(
      local: local,
      latitude: latitude,
      longitude: longitude,
      storedOffsetHours: storedOffsetHours,
    );
    return DateTime.utc(
      local.year,
      local.month,
      local.day,
      local.hour,
      local.minute,
    ).subtract(Duration(minutes: (offset * 60).round()));
  }

  static int _nearestZone(double lat, double lng) {
    final places = _placesCache ??= [
      for (final p in kZonePlaces.split(';'))
        [for (final v in p.split(' ')) double.parse(v)],
    ];
    final shrink = math.cos(lat * math.pi / 180.0);
    var best = double.infinity;
    var zone = 0;
    for (final p in places) {
      final dLat = lat - p[0];
      final dLng = ((lng - p[1] + 540.0) % 360.0 - 180.0) * shrink;
      final d = dLat * dLat + dLng * dLng;
      if (d < best) {
        best = d;
        zone = p[2].toInt();
      }
    }
    return zone;
  }

  /// [Beginn in UTC-Minuten, Offset in Minuten] je Abschnitt.
  static List<List<int>> _decode(int zone) {
    final parts = kZoneHistory[zone].split(' ');
    var at = DateTime.parse(kZoneHistoryStart).millisecondsSinceEpoch ~/ 60000;
    final out = <List<int>>[
      [at, int.parse(parts.first)],
    ];
    for (final part in parts.skip(1)) {
      final pair = part.split(':');
      at += int.parse(pair[0], radix: 36);
      out.add([at, int.parse(pair[1])]);
    }
    return out;
  }

  /// Formattiert einen Offset wie 1.5 als "+01:30" oder -3.5 als "-03:30".
  static String formatOffset(double hours) {
    final sign = hours < 0 ? '-' : '+';
    final abs = hours.abs();
    final h = abs.floor();
    final m = ((abs - h) * 60).round();
    final hh = h.toString().padLeft(2, '0');
    final mm = m.toString().padLeft(2, '0');
    return '$sign$hh:$mm';
  }
}
