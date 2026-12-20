// Old ciphers, worked out on the phone: Caesar, Vigenere, pigpen, scytale,
// Polybius square and the idea of the Enigma. Everything stays on the device.

import 'dart:math';

const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

const _umschrift = {
  'Ä': 'AE',
  'Ö': 'OE',
  'Ü': 'UE',
  'ẞ': 'SS',
  'ß': 'SS',
  'À': 'A',
  'Á': 'A',
  'Â': 'A',
  'Ã': 'A',
  'Å': 'A',
  'Ç': 'C',
  'È': 'E',
  'É': 'E',
  'Ê': 'E',
  'Ë': 'E',
  'Ì': 'I',
  'Í': 'I',
  'Î': 'I',
  'Ï': 'I',
  'Ñ': 'N',
  'Ò': 'O',
  'Ó': 'O',
  'Ô': 'O',
  'Õ': 'O',
  'Ù': 'U',
  'Ú': 'U',
  'Û': 'U',
};

/// Capital letters A to Z, umlauts written out, everything else kept.
String inGrossbuchstaben(String text) {
  final out = StringBuffer();
  for (final rune in text.runes) {
    final raw = String.fromCharCode(rune);
    final known = _umschrift[raw] ?? _umschrift[raw.toUpperCase()];
    out.write(known ?? raw.toUpperCase());
  }
  return out.toString();
}

/// Only the letters A to Z.
String nurBuchstaben(String text) =>
    inGrossbuchstaben(text).replaceAll(RegExp('[^A-Z]'), '');

/// Moves every letter [schritte] places on, a negative number goes back.
String caesar(String text, int schritte) {
  final out = StringBuffer();
  for (final c in inGrossbuchstaben(text).split('')) {
    final i = alphabet.indexOf(c);
    out.write(i < 0 ? c : alphabet[(i + schritte) % 26]);
  }
  return out.toString();
}

/// An alphabet that starts with [wort], as on the Kryptos sculpture.
String schluesselAlphabet(String wort) {
  final seen = <String>{};
  for (final c in (nurBuchstaben(wort) + alphabet).split('')) {
    seen.add(c);
  }
  return seen.join();
}

/// Vigenere with the keyword [schluessel]. [reihe] is the alphabet in use.
/// Without a keyword the text stays as it is.
String vigenere(String text, String schluessel,
    {bool zurueck = false, String reihe = alphabet}) {
  final key = nurBuchstaben(schluessel);
  final plain = inGrossbuchstaben(text);
  if (key.isEmpty) return plain;
  final out = StringBuffer();
  var n = 0;
  for (final c in plain.split('')) {
    final i = reihe.indexOf(c);
    if (i < 0) {
      out.write(c);
      continue;
    }
    final k = reihe.indexOf(key[n % key.length]);
    out.write(reihe[(zurueck ? i - k : i + k) % 26]);
    n++;
  }
  return out.toString();
}

/// Scytale: [seiten] letters go once round the rod. The strip is filled with
/// X until the last turn is complete.
String skytale(String text, int seiten) {
  var plain = nurBuchstaben(text);
  if (plain.isEmpty || seiten < 2) return plain;
  while (plain.length % seiten != 0) {
    plain += 'X';
  }
  final breite = plain.length ~/ seiten;
  return [
    for (var spalte = 0; spalte < breite; spalte++)
      for (var zeile = 0; zeile < seiten; zeile++)
        plain[zeile * breite + spalte],
  ].join();
}

/// Winds the strip back on a rod with [seiten] sides. A strip that does not
/// fit is filled up, as a wrong rod would leave it.
String skytaleZurueck(String text, int seiten) {
  var strip = nurBuchstaben(text);
  if (strip.isEmpty || seiten < 2) return strip;
  while (strip.length % seiten != 0) {
    strip += 'X';
  }
  final breite = strip.length ~/ seiten;
  return [
    for (var zeile = 0; zeile < seiten; zeile++)
      for (var spalte = 0; spalte < breite; spalte++)
        strip[spalte * seiten + zeile],
  ].join();
}

/// The square without J (J is written as I).
const polybiosQuadrat = 'ABCDEFGHIKLMNOPQRSTUVWXYZ';

/// Row and column of every letter, words separated by a slash.
String polybios(String text) {
  final woerter = <String>[];
  for (final wort in inGrossbuchstaben(text).split(RegExp(r'\s+'))) {
    final zahlen = [
      for (final c in nurBuchstaben(wort).replaceAll('J', 'I').split(''))
        if (c.isNotEmpty)
          '${polybiosQuadrat.indexOf(c) ~/ 5 + 1}'
              '${polybiosQuadrat.indexOf(c) % 5 + 1}',
    ];
    if (zahlen.isNotEmpty) woerter.add(zahlen.join(' '));
  }
  return woerter.join(' / ');
}

String polybiosZurueck(String zahlen) {
  final woerter = <String>[];
  for (final wort in zahlen.split('/')) {
    final ziffern = wort.replaceAll(RegExp('[^1-5]'), '');
    final out = StringBuffer();
    for (var i = 0; i + 1 < ziffern.length; i += 2) {
      final zeile = int.parse(ziffern[i]) - 1;
      final spalte = int.parse(ziffern[i + 1]) - 1;
      out.write(polybiosQuadrat[zeile * 5 + spalte]);
    }
    if (out.isNotEmpty) woerter.add('$out');
  }
  return woerter.join(' ');
}

/// Which lines of the pigpen sign a letter has.
class FreimaurerZeichen {
  const FreimaurerZeichen(this.feld, this.kreuz, this.punkt);

  /// Place in the grid (0 to 8) or in the cross (0 to 3).
  final int feld;
  final bool kreuz;
  final bool punkt;
}

FreimaurerZeichen? freimaurerZeichen(String buchstabe) {
  final i = alphabet.indexOf(buchstabe);
  if (i < 0) return null;
  if (i < 18) return FreimaurerZeichen(i % 9, false, i >= 9);
  return FreimaurerZeichen((i - 18) % 4, true, i >= 22);
}

/// Three rotors (I, II, III) and reflector B of the Enigma I, without
/// plugboard and with ring setting A.
class Enigma {
  Enigma([String stellung = 'AAA']) {
    final s = '${nurBuchstaben(stellung)}AAA';
    _pos = [for (var i = 0; i < 3; i++) alphabet.indexOf(s[i])];
  }

  static const walzen = [
    'EKMFLGDQVZNTOWYHXUSPAIBRCJ',
    'AJDKSIRUXBLHWTMCQGZNPYFVOE',
    'BDFHJLCPRTXVZNYEIWGAKMUSQO',
  ];
  static const umkehr = 'YRUHQSLDPXNGOKMIEBFZCWVJAT';

  /// Window letters at which the next rotor is taken along.
  static const _kerben = 'QEV';

  late final List<int> _pos;

  String get stellung => _pos.map((p) => alphabet[p]).join();

  void _weiter() {
    final mitte = _pos[1] == alphabet.indexOf(_kerben[1]);
    final rechts = _pos[2] == alphabet.indexOf(_kerben[2]);
    if (mitte) _pos[0] = (_pos[0] + 1) % 26;
    if (mitte || rechts) _pos[1] = (_pos[1] + 1) % 26;
    _pos[2] = (_pos[2] + 1) % 26;
  }

  int _hin(int walze, int c) {
    final p = _pos[walze];
    return (alphabet.indexOf(walzen[walze][(c + p) % 26]) - p) % 26;
  }

  int _her(int walze, int c) {
    final p = _pos[walze];
    return (walzen[walze].indexOf(alphabet[(c + p) % 26]) - p) % 26;
  }

  /// Path of one key press: the key, every station and the lamp.
  List<String> weg(String buchstabe) {
    _weiter();
    var c = alphabet.indexOf(buchstabe);
    final path = [c];
    for (final w in const [2, 1, 0]) {
      path.add(c = _hin(w, c));
    }
    path.add(c = alphabet.indexOf(umkehr[c]));
    for (final w in const [0, 1, 2]) {
      path.add(c = _her(w, c));
    }
    return [for (final p in path) alphabet[p]];
  }

  /// Runs the letters of [text] through the machine. The same setting turns
  /// the result back.
  String schreibe(String text) => [
        for (final c in nurBuchstaben(text).split(''))
          if (c != '') weg(c).last
      ].join();
}

/// How often every letter occurs, most frequent first.
List<(String, int)> haeufigkeit(String text) {
  final count = <String, int>{};
  for (final c in nurBuchstaben(text).split('')) {
    if (c.isNotEmpty) count[c] = (count[c] ?? 0) + 1;
  }
  final list = [for (final e in count.entries) (e.key, e.value)];
  list.sort((a, b) => a.$2 == b.$2 ? a.$1.compareTo(b.$1) : b.$2 - a.$2);
  return list;
}

/// Chance that two letters picked from the text are the same: about 7.6
/// percent in German, 3.8 percent when all letters are equally frequent.
double koinzidenz(String text) {
  final counts = haeufigkeit(text);
  final n = counts.fold(0, (sum, e) => sum + e.$2);
  if (n < 2) return 0;
  return counts.fold<int>(0, (sum, e) => sum + e.$2 * (e.$2 - 1)) /
      (n * (n - 1));
}

/// Letters in German texts, in percent.
const _deutsch = [
  6.51, 1.89, 3.06, 5.08, 17.40, 1.66, 3.01, 4.76, 7.55, 0.27, 1.21, 3.44, //
  2.53, 9.78, 2.51, 0.79, 0.02, 7.00, 7.27, 6.15, 4.35, 0.67, 1.89, 0.03, //
  0.04, 1.13,
];

/// The shift that makes [text] look most like German. 0 without letters.
int errateCaesar(String text) {
  final counts = haeufigkeit(text);
  var best = 0;
  var bestScore = double.negativeInfinity;
  for (var shift = 0; shift < 26; shift++) {
    var score = 0.0;
    for (final (letter, n) in counts) {
      score += n * log(_deutsch[(alphabet.indexOf(letter) - shift) % 26]);
    }
    if (score > bestScore + 1e-9) {
      best = shift;
      bestScore = score;
    }
  }
  return best;
}
