// Blind test for remote viewing: the target is drawn and sealed before the
// first note, four pictures are shown only afterwards, and the hits are
// compared with chance. Everything stays on the device.

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/verborgene_lehren/rv_ziele.dart';

/// Pictures to choose from in one round.
const rvAuswahl = 4;

/// One round: four clearly different pictures, one of them is the target.
class RvRunde {
  const RvRunde({required this.bilder, required this.ziel, required this.salz});

  /// Draws a round. First four different motifs, then the target among them,
  /// so that every picture and every place has the same chance.
  factory RvRunde.neu([Random? random]) {
    final r = random ?? Random.secure();
    final pool = [...rvZiele]..shuffle(r);
    final bilder = <RvZiel>[];
    for (final z in pool) {
      if (bilder.any((b) => b.art == z.art)) continue;
      bilder.add(z);
      if (bilder.length == rvAuswahl) break;
    }
    const letters = 'abcdefghjkmnpqrstuvwxyz23456789';
    final salz =
        List.generate(16, (_) => letters[r.nextInt(letters.length)]).join();
    return RvRunde(
        bilder: bilder, ziel: r.nextInt(bilder.length), salz: salz);
  }

  final List<RvZiel> bilder;

  /// Place of the target in [bilder].
  final int ziel;

  /// Random letters, so that nobody can guess the target from the seal.
  final String salz;

  RvZiel get zielBild => bilder[ziel];

  /// The sentence that was sealed. Shown only after the choice.
  String get klartext =>
      'Ziel ${zielBild.id}; Bilder ${bilder.map((b) => b.id).join(',')}; $salz';

  /// SHA-256 of [klartext], shown before the first note.
  String get siegel => sha256.convert(utf8.encode(klartext)).toString();

  static bool passt(String klartext, String siegel) =>
      sha256.convert(utf8.encode(klartext)).toString() == siegel;
}

/// A finished round.
class RvDurchgang {
  const RvDurchgang({
    required this.wann,
    required this.ziel,
    required this.wahl,
    this.notiz = '',
  });

  factory RvDurchgang.fromJson(Map<String, dynamic> j) => RvDurchgang(
        wann: DateTime.tryParse('${j['wann']}') ?? DateTime(2000),
        ziel: '${j['ziel'] ?? ''}',
        wahl: '${j['wahl'] ?? ''}',
        notiz: '${j['notiz'] ?? ''}',
      );

  final DateTime wann;
  final String ziel;
  final String wahl;
  final String notiz;

  bool get treffer => ziel == wahl;

  Map<String, dynamic> toJson() => {
        'wann': wann.toIso8601String(),
        'ziel': ziel,
        'wahl': wahl,
        'notiz': notiz,
      };
}

/// Hits against chance.
class RvStatistik {
  const RvStatistik(this.anzahl, this.treffer, {this.abgebrochen = 0});

  factory RvStatistik.aus(RvVerlauf v) => RvStatistik(
      v.durchgaenge.length, v.durchgaenge.where((d) => d.treffer).length,
      abgebrochen: max(0, v.aufgedeckt - v.durchgaenge.length));

  final int anzahl;
  final int treffer;

  /// Rounds left after the pictures were visible.
  final int abgebrochen;

  static const chance = 1 / rvAuswahl;

  /// Below this number a rate says nothing.
  static const mindestens = 20;

  double get quote => anzahl == 0 ? 0 : treffer / anzahl;
  double get erwartet => anzahl * chance;

  /// Chance to reach this many hits or more by guessing alone.
  double get zufall {
    if (treffer <= 0) return 1;
    // Built up term by term in logarithms, safe for thousands of rounds.
    var log = 0.0;
    for (var i = 0; i < treffer; i++) {
      log += _ln((anzahl - i) / (i + 1));
    }
    log += treffer * _ln(chance) + (anzahl - treffer) * _ln(1 - chance);
    var term = exp(log);
    var sum = 0.0;
    for (var k = treffer; k <= anzahl; k++) {
      sum += term;
      term *= (anzahl - k) / (k + 1) * chance / (1 - chance);
    }
    return sum.clamp(0.0, 1.0);
  }

  static double _ln(num x) => log(x);

  /// What the numbers mean, in plain German.
  String get erklaerung {
    if (anzahl == 0) {
      return 'Noch kein Durchgang. Wer nur rät, trifft im Schnitt einen von '
          'vier.';
    }
    if (anzahl < mindestens) {
      return 'Nach $anzahl ${anzahl == 1 ? 'Durchgang' : 'Durchgängen'} sagt '
          'die Zahl noch nichts. Ab etwa $mindestens wird es spannend.';
    }
    final p = zufall;
    if (p > 0.05) {
      return 'Das liegt im Bereich des Zufalls. Wer nur rät, kommt in '
          '${_vonHundert(p)} Reihen auf so viele Treffer oder mehr.';
    }
    return 'Das ist mehr, als man beim Raten erwartet. Durch reinen Zufall '
        'kommt so eine Reihe in ${_vonHundert(p)} Fällen vor. Ein Beweis ist '
        'das noch nicht: Wer oft testet oder genau dann aufhört, wenn es gut '
        'läuft, sieht solche Reihen häufiger.';
  }

  static String _vonHundert(double p) {
    if (p >= 0.995) return '100 von 100';
    if (p >= 0.01) return '${(p * 100).round()} von 100';
    if (p >= 0.001) return '${max(1, (p * 1000).round())} von 1000';
    return 'weniger als einer von 1000';
  }
}

/// All rounds of this device.
class RvVerlauf {
  const RvVerlauf({this.durchgaenge = const [], this.aufgedeckt = 0});

  final List<RvDurchgang> durchgaenge;

  /// How often the four pictures were shown, also without a choice after it.
  final int aufgedeckt;
}

/// Keeps the rounds in the local storage.
class RvSpeicher {
  const RvSpeicher();

  static const _liste = 'rv_blind_durchgaenge_v1';
  static const _gezeigt = 'rv_blind_aufgedeckt_v1';

  Future<RvVerlauf> lade() async {
    final p = await SharedPreferences.getInstance();
    final out = <RvDurchgang>[];
    for (final s in p.getStringList(_liste) ?? const <String>[]) {
      try {
        out.add(RvDurchgang.fromJson(jsonDecode(s) as Map<String, dynamic>));
      } on FormatException {
        continue; // one damaged entry must not hide the others
      }
    }
    return RvVerlauf(durchgaenge: out, aufgedeckt: p.getInt(_gezeigt) ?? 0);
  }

  /// Counts a round as soon as the pictures are visible, so that nobody can
  /// improve the rate by walking away.
  Future<void> merkeAufgedeckt() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(_gezeigt, (p.getInt(_gezeigt) ?? 0) + 1);
  }

  Future<RvVerlauf> speichere(RvDurchgang d) async {
    final p = await SharedPreferences.getInstance();
    final list = [...p.getStringList(_liste) ?? const <String>[]]
      ..add(jsonEncode(d.toJson()));
    await p.setStringList(_liste, list);
    return lade();
  }

  Future<void> loesche() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_liste);
    await p.remove(_gezeigt);
  }
}
