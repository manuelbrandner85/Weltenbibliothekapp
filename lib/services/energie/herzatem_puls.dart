// Pulse from the tiny movements of the chest (seismocardiography) and from
// tapping along, both with a check that refuses a bad signal.
//
// Why the chest and not the camera: the installed app has no camera plugin
// that delivers a steady stream of frames with the torch on, but the
// acceleration sensor delivers about 100 values a second. Method after
// Landreani and Caiani 2017, https://pubmed.ncbi.nlm.nih.gov/29161916/:
// lie down, phone on the breastbone, band-pass filter, envelope, period.
//
// Nothing here ever guesses: every way out without a clear beat is a reason
// in [PulsGrund], never a number.

import 'dart:math' as math;

/// Values a second after resampling.
const int pulsRate = 100;

/// Shortest and longest beat interval that is searched, in samples:
/// about 220 and 40 beats a minute.
const int _kuerzester = 27;
const int _laengster = 150;

enum PulsGrund {
  ok(''),
  zuKurz('Die Messung war zu kurz.'),
  zuLangsam('Der Bewegungssensor deines Handys liefert zu wenige Werte. Zähl '
      'deinen Puls lieber mit dem Finger.'),
  zuStill('Es kam keine Bewegung an. Leg das Handy flach und ohne dicke Hülle '
      'direkt auf das Brustbein.'),
  zuUnruhig('Du oder das Handy haben sich zu viel bewegt. Bleib ganz ruhig '
      'liegen und versuch es noch einmal.'),
  undeutlich('Dein Herzschlag war nicht deutlich genug. Leg das Handy etwas '
      'höher oder tiefer auf das Brustbein und atme ruhig.'),
  ungleich('Die Schläge passten nicht gut genug zusammen. Miss noch einmal '
      'oder zähl deinen Puls mit dem Finger.');

  const PulsGrund(this.text);

  /// What the person can do about it.
  final String text;
}

class PulsErgebnis {
  const PulsErgebnis(this.grund, {this.schlaege, this.guete = 0});

  final PulsGrund grund;

  /// Beats a minute, only set when [grund] is [PulsGrund.ok].
  final int? schlaege;

  /// How alike the beats are, from 0 to 1.
  final double guete;
}

/// Pulse from the acceleration of the phone. [zeiten] in seconds, rising,
/// [achsen] the three axes in m/s².
PulsErgebnis pulsAusBewegung(List<double> zeiten, List<List<double>> achsen) {
  if (zeiten.length < 50) return const PulsErgebnis(PulsGrund.zuKurz);
  final dauer = zeiten.last - zeiten.first;
  if (dauer < 20) return const PulsErgebnis(PulsGrund.zuKurz);
  if (zeiten.length / dauer < 45) {
    return const PulsErgebnis(PulsGrund.zuLangsam);
  }
  // Only the shaking of the heart valves is left: no gravity, no breathing.
  final baender = <List<double>>[];
  for (final a in achsen) {
    final gleich = gleichmaessig(zeiten, a);
    final mitte = gleich.reduce((x, y) => x + y) / gleich.length;
    baender.add(filtern(
        filtern([for (final v in gleich) v - mitte], 6, hoch: true), 22,
        hoch: false));
  }
  final n = baender.first.length;
  final staerke = List<double>.generate(n, (i) {
    var s = 0.0;
    for (final b in baender) {
      s += b[i] * b[i];
    }
    return math.sqrt(s);
  });
  final kern = staerke.sublist(50, n - 50);
  final mitte = median(kern);
  if (mitte < 0.0004) return const PulsErgebnis(PulsGrund.zuStill);
  final stoesse = kern.where((v) => v > 12 * mitte).length / kern.length;
  if (stoesse > 0.03 || mitte > 0.6) {
    return const PulsErgebnis(PulsGrund.zuUnruhig);
  }
  final huelle =
      filtern([for (final v in staerke) math.min(v, 6 * mitte)], 3, hoch: false)
          .sublist(50, n - 50);

  final ganz = _periode(huelle);
  if (ganz == null || ganz.guete < 0.35) {
    return const PulsErgebnis(PulsGrund.undeutlich);
  }
  // The same rhythm has to be there in every third of the measurement.
  final drittel = huelle.length ~/ 3;
  for (var k = 0; k < 3; k++) {
    final teil = _periode(huelle.sublist(k * drittel, (k + 1) * drittel));
    if (teil == null ||
        teil.guete < 0.25 ||
        (teil.laenge - ganz.laenge).abs() / ganz.laenge > 0.12) {
      return const PulsErgebnis(PulsGrund.undeutlich);
    }
  }
  // And the single beats have to agree with it.
  final spitzen = _spitzen(huelle, (ganz.laenge * 0.6).floor());
  final abstaende = <double>[
    for (var i = 1; i < spitzen.length; i++)
      (spitzen[i] - spitzen[i - 1]).toDouble(),
  ];
  if (abstaende.length < 10) return const PulsErgebnis(PulsGrund.ungleich);
  final passend = [
    for (final a in abstaende)
      if ((a - ganz.laenge).abs() / ganz.laenge < 0.2) a,
  ];
  if ((median(abstaende) - ganz.laenge).abs() / ganz.laenge > 0.08 ||
      passend.length / abstaende.length < 0.7) {
    return const PulsErgebnis(PulsGrund.ungleich);
  }
  final schnitt = passend.reduce((a, b) => a + b) / passend.length;
  return PulsErgebnis(PulsGrund.ok,
      schlaege: (60 * pulsRate / schnitt).round(), guete: ganz.guete);
}

/// Pulse from tapping along with every beat, [zeiten] in milliseconds.
PulsErgebnis pulsAusTippen(List<int> zeiten) {
  if (zeiten.length < 12) return const PulsErgebnis(PulsGrund.zuKurz);
  final abstaende = <double>[
    for (var i = 1; i < zeiten.length; i++)
      (zeiten[i] - zeiten[i - 1]).toDouble(),
  ];
  final m = median(abstaende);
  if (m < 60000 / 220 || m > 60000 / 30) {
    return const PulsErgebnis(PulsGrund.ungleich);
  }
  final gut = abstaende.where((a) => (a - m).abs() / m < 0.25).toList();
  if (gut.length / abstaende.length < 0.75) {
    return const PulsErgebnis(PulsGrund.ungleich);
  }
  final schnitt = gut.reduce((a, b) => a + b) / gut.length;
  return PulsErgebnis(PulsGrund.ok,
      schlaege: (60000 / schnitt).round(),
      guete: gut.length / abstaende.length);
}

double median(List<double> werte) {
  if (werte.isEmpty) return 0;
  final s = [...werte]..sort();
  final h = s.length ~/ 2;
  return s.length.isOdd ? s[h] : (s[h - 1] + s[h]) / 2;
}

/// The values at [pulsRate] even steps a second, linear in between.
List<double> gleichmaessig(List<double> t, List<double> v) {
  final n = ((t.last - t.first) * pulsRate).floor() + 1;
  var j = 0;
  return List<double>.generate(n, (i) {
    final s = t.first + i / pulsRate;
    while (j < t.length - 2 && t[j + 1] < s) {
      j++;
    }
    final d = t[j + 1] - t[j];
    if (d <= 0) return v[j];
    return v[j] + (v[j + 1] - v[j]) * ((s - t[j]) / d).clamp(0.0, 1.0);
  });
}

/// Butterworth filter of second order, run forwards and backwards so that no
/// beat moves. [grenze] in hertz.
List<double> filtern(List<double> x, double grenze, {required bool hoch}) {
  final vor = _einmal(x, grenze, hoch);
  final rueck = _einmal(vor.reversed.toList(), grenze, hoch);
  return rueck.reversed.toList();
}

List<double> _einmal(List<double> x, double grenze, bool hoch) {
  final w = 2 * math.pi * grenze / pulsRate;
  final c = math.cos(w);
  final a = math.sin(w) / (2 * 0.7071);
  final a0 = 1 + a;
  final b1 = (hoch ? -(1 + c) : 1 - c) / a0;
  final b0 = (hoch ? 1 + c : 1 - c) / 2 / a0;
  final a1 = -2 * c / a0;
  final a2 = (1 - a) / a0;
  var x1 = x.first;
  var x2 = x.first;
  var y1 = hoch ? 0.0 : x.first;
  var y2 = y1;
  return List<double>.generate(x.length, (i) {
    final v = x[i];
    final y = b0 * v + b1 * x1 + b0 * x2 - a1 * y1 - a2 * y2;
    x2 = x1;
    x1 = v;
    y2 = y1;
    y1 = y;
    return y;
  });
}

class _Periode {
  const _Periode(this.laenge, this.guete);
  final double laenge;
  final double guete;
}

/// Period of the envelope: the shortest shift at which it resembles itself
/// almost as well as at the best one. That way the first and second heart
/// sound do not double the pulse and two beats are not taken for one.
_Periode? _periode(List<double> huelle) {
  if (huelle.length < 2 * _laengster) return null;
  final mitte = huelle.reduce((a, b) => a + b) / huelle.length;
  final e = [for (final v in huelle) v - mitte];
  final r = <double>[];
  for (var l = _kuerzester - 1; l <= _laengster + 1; l++) {
    var ab = 0.0;
    var aa = 0.0;
    var bb = 0.0;
    for (var i = 0; i < e.length - l; i++) {
      ab += e[i] * e[i + l];
      aa += e[i] * e[i];
      bb += e[i + l] * e[i + l];
    }
    r.add(aa * bb > 0 ? ab / math.sqrt(aa * bb) : 0);
  }
  final gipfel = <int>[
    for (var i = 1; i < r.length - 1; i++)
      if (r[i] >= r[i - 1] && r[i] > r[i + 1]) i,
  ];
  if (gipfel.isEmpty) return null;
  final bester = gipfel.map((i) => r[i]).reduce(math.max);
  if (bester <= 0) return null;
  final i = gipfel.firstWhere((i) => r[i] >= 0.85 * bester);
  final d = r[i - 1] - 2 * r[i] + r[i + 1];
  final fein = d == 0 ? 0.0 : 0.5 * (r[i - 1] - r[i + 1]) / d;
  return _Periode(i + _kuerzester - 1 + fein, r[i]);
}

/// Highest points that have no higher one within [abstand] samples.
List<int> _spitzen(List<double> e, int abstand) {
  final p = <int>[];
  for (var i = 1; i < e.length - 1; i++) {
    if (p.isNotEmpty && i - p.last <= abstand) continue;
    var hoechster = true;
    final bis = math.min(e.length, i + abstand + 1);
    for (var k = math.max(0, i - abstand); k < bis; k++) {
      if (e[k] > e[i]) {
        hoechster = false;
        break;
      }
    }
    if (hoechster) p.add(i);
  }
  return p;
}
