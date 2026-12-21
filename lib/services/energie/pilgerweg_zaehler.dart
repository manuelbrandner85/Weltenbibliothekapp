// Counts what is really walked: steps from the motion sensor and metres from
// the position. Both only while the app is running. No package involved, so
// the rules stand here and are tested with made-up walks.

import 'dart:math' as math;

import 'ortslinien_rechnung.dart' show entfernungKm;

/// Steps from the strength of the motion, without knowing how the phone is
/// held. Counts only a steady walk: single knocks and shaking do not count.
class Schrittzaehler {
  /// Steps that must follow each other evenly before anything counts.
  static const int anlauf = 8;

  int _schritte = 0;
  double? _zeit;
  double _ruhe = 0;
  double _welle = 0;
  double _hub = 0;
  bool _oben = false;
  bool _geht = false;
  double? _letzter;
  List<double> _abstaende = [];

  int get schritte => _schritte;

  /// True while an even walk is recognised.
  bool get geht => _geht;

  /// One reading: [t] in seconds, acceleration in m/s² with gravity.
  void messung(double t, double x, double y, double z) {
    final m = math.sqrt(x * x + y * y + z * z);
    final vorher = _zeit;
    if (vorher == null || t - vorher > 1) {
      _zeit = t;
      _ruhe = m;
      _welle = 0;
      _hub = 0;
      _oben = false;
      _geht = false;
      _letzter = null;
      _abstaende = [];
      return;
    }
    final dt = t - vorher;
    if (dt <= 0) return;
    _zeit = t;
    _ruhe += (m - _ruhe) * (1 - math.exp(-dt));
    _welle += ((m - _ruhe) - _welle) * (1 - math.exp(-dt / 0.06));
    _hub = math.max(_hub * math.exp(-dt / 2), _welle);
    if (_welle > math.max(0.5, 0.45 * _hub)) {
      _oben = true;
    } else if (_oben && _welle < 0) {
      _oben = false;
      _schritt(t);
    }
    final letzter = _letzter;
    if (_geht && letzter != null && t - letzter > 1.6) _geht = false;
  }

  void _schritt(double t) {
    final letzter = _letzter;
    if (letzter != null && t - letzter < 0.27) return;
    _letzter = t;
    if (letzter == null || t - letzter > 1.6) {
      _geht = false;
      _abstaende = [];
      return;
    }
    _abstaende.add(t - letzter);
    if (_abstaende.length > anlauf) _abstaende.removeAt(0);
    if (_geht) {
      _schritte++;
      return;
    }
    if (_abstaende.length < anlauf - 1) return;
    final mitte = ([..._abstaende]..sort())[_abstaende.length ~/ 2];
    if (_abstaende.every((d) => (d - mitte).abs() < 0.35 * mitte)) {
      _geht = true;
      _schritte += _abstaende.length + 1;
    }
  }
}

/// Metres from positions. Leaves out inexact places, trembling on the spot
/// and everything faster than running.
class Streckenzaehler {
  /// Metres per second, about eleven kilometres an hour.
  static const double schnellstens = 3;

  /// Worse places are not used, in metres.
  static const double genauigkeit = 30;

  double _meter = 0;
  double? _lat;
  double? _lng;
  double _zeit = 0;
  bool _zuSchnell = false;

  double get meter => _meter;

  /// The last part was too fast for walking and was left out.
  bool get zuSchnell => _zuSchnell;

  bool get hatOrt => _lat != null;

  /// One place: [t] in seconds, [genau] in metres. True when it was used.
  bool ort(double t, double lat, double lng, double genau) {
    if (genau > genauigkeit) return false;
    final altLat = _lat;
    final altLng = _lng;
    if (altLat == null || altLng == null) {
      _setzen(t, lat, lng);
      return true;
    }
    final weg = entfernungKm(altLat, altLng, lat, lng) * 1000;
    if (weg < math.max(8, genau)) return false;
    final dauer = t - _zeit;
    _zuSchnell = dauer <= 0 || weg / dauer > schnellstens;
    if (!_zuSchnell) _meter += weg;
    _setzen(t, lat, lng);
    return !_zuSchnell;
  }

  void _setzen(double t, double lat, double lng) {
    _zeit = t;
    _lat = lat;
    _lng = lng;
  }
}
