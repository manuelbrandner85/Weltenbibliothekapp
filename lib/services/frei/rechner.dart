// Local calculator instead of WolframAlpha (Weltenbibliothek 7.0, item 10).
//
// Runs fully on the device: arithmetic with functions and constants,
// percentages ("19 % von 250", "80 + 19 %") and unit conversion
// ("5 km in Meilen", "100 °F in °C"). No key, no network.

import 'dart:math' as math;

class RechenFehler implements Exception {
  const RechenFehler(this.meldung);

  /// Simple German message for the screen.
  final String meldung;
  @override
  String toString() => meldung;
}

class RechenErgebnis {
  const RechenErgebnis(this.wert, this.text, {this.einheit, this.weg});

  final double wert;

  /// The result as German text, e.g. "8,047 km".
  final String text;
  final String? einheit;

  /// Short explanation of what was done.
  final String? weg;
}

// ---------------------------------------------------------------------------
// Number formatting
// ---------------------------------------------------------------------------

/// German number text with up to 10 significant digits:
/// 1234567.5 -> "1.234.567,5", 0.000012 -> "0,000012".
String zahlText(double v) {
  if (v.isNaN) return 'nicht definiert';
  if (v.isInfinite) return v > 0 ? 'unendlich' : 'minus unendlich';
  if (v == 0) return '0';
  final betrag = v.abs();
  if (betrag >= 1e15 || betrag < 1e-9) {
    final s = v.toStringAsExponential(6);
    final teile = s.split('e');
    final mant = teile[0]
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '')
        .replaceAll('.', ',');
    final exp = int.parse(teile[1]);
    return '$mant · 10^$exp';
  }
  // Round to 10 significant digits to hide binary noise (0.1 + 0.2).
  final stellen = 10 - (math.log(betrag) / math.ln10).floor() - 1;
  final gerundet = stellen > 0
      ? double.parse(v.toStringAsFixed(stellen.clamp(0, 20)))
      : v.roundToDouble();
  var s = stellen > 0 ? gerundet.toStringAsFixed(stellen.clamp(0, 20)) : gerundet.toStringAsFixed(0);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  final neg = s.startsWith('-');
  if (neg) s = s.substring(1);
  final punkt = s.indexOf('.');
  final ganz = punkt < 0 ? s : s.substring(0, punkt);
  final rest = punkt < 0 ? '' : s.substring(punkt + 1);
  final buf = StringBuffer();
  for (var i = 0; i < ganz.length; i++) {
    if (i > 0 && (ganz.length - i) % 3 == 0) buf.write('.');
    buf.write(ganz[i]);
  }
  return '${neg ? '-' : ''}$buf${rest.isEmpty ? '' : ',$rest'}';
}

// ---------------------------------------------------------------------------
// Units
// ---------------------------------------------------------------------------

class Einheit {
  const Einheit(this.art, this.name, this.faktor, {this.versatz = 0});

  /// Kind, only units of the same kind convert into each other.
  final String art;

  /// Name for the result.
  final String name;

  /// Value of one unit in the base unit of its kind.
  final double faktor;

  /// For temperatures: base = value * faktor + versatz (base is kelvin).
  final double versatz;
}

const _laenge = 'Länge';
const _masse = 'Gewicht';
const _volumen = 'Volumen';
const _flaeche = 'Fläche';
const _zeit = 'Zeit';
const _tempo = 'Geschwindigkeit';
const _temp = 'Temperatur';
const _daten = 'Datenmenge';
const _energie = 'Energie';

final Map<String, Einheit> einheiten = () {
  final m = <String, Einheit>{};
  void add(List<String> namen, Einheit e) {
    for (final n in namen) {
      m[n] = e;
    }
  }

  add(['mm', 'millimeter'], const Einheit(_laenge, 'mm', 0.001));
  add(['cm', 'zentimeter'], const Einheit(_laenge, 'cm', 0.01));
  add(['dm', 'dezimeter'], const Einheit(_laenge, 'dm', 0.1));
  add(['m', 'meter'], const Einheit(_laenge, 'm', 1));
  add(['km', 'kilometer'], const Einheit(_laenge, 'km', 1000));
  add(['in', 'zoll', 'inch', '"'], const Einheit(_laenge, 'Zoll', 0.0254));
  add(['ft', 'fuß', 'fuss', 'feet', 'foot'],
      const Einheit(_laenge, 'Fuß', 0.3048));
  add(['yd', 'yard', 'yards'], const Einheit(_laenge, 'Yard', 0.9144));
  add(['mi', 'meile', 'meilen', 'mile', 'miles'],
      const Einheit(_laenge, 'Meilen', 1609.344));
  add(['sm', 'seemeile', 'seemeilen', 'nmi'],
      const Einheit(_laenge, 'Seemeilen', 1852));

  add(['mg', 'milligramm'], const Einheit(_masse, 'mg', 0.000001));
  add(['g', 'gramm'], const Einheit(_masse, 'g', 0.001));
  add(['kg', 'kilo', 'kilogramm'], const Einheit(_masse, 'kg', 1));
  add(['t', 'tonne', 'tonnen'], const Einheit(_masse, 't', 1000));
  add(['lb', 'lbs', 'pound', 'pounds'],
      const Einheit(_masse, 'lb', 0.45359237));
  add(['pfund'], const Einheit(_masse, 'Pfund', 0.5));
  add(['oz', 'unze', 'unzen', 'ounce'],
      const Einheit(_masse, 'oz', 0.028349523125));

  add(['ml', 'milliliter'], const Einheit(_volumen, 'ml', 0.001));
  add(['cl', 'zentiliter'], const Einheit(_volumen, 'cl', 0.01));
  add(['dl', 'deziliter'], const Einheit(_volumen, 'dl', 0.1));
  add(['l', 'liter'], const Einheit(_volumen, 'l', 1));
  add(['m3', 'm³', 'kubikmeter'], const Einheit(_volumen, 'm³', 1000));
  add(['gal', 'gallone', 'gallonen', 'gallon'],
      const Einheit(_volumen, 'Gallonen (US)', 3.785411784));

  add(['mm2', 'mm²'], const Einheit(_flaeche, 'mm²', 0.000001));
  add(['cm2', 'cm²'], const Einheit(_flaeche, 'cm²', 0.0001));
  add(['m2', 'm²', 'quadratmeter', 'qm'],
      const Einheit(_flaeche, 'm²', 1));
  add(['ar'], const Einheit(_flaeche, 'Ar', 100));
  add(['ha', 'hektar'], const Einheit(_flaeche, 'ha', 10000));
  add(['km2', 'km²', 'quadratkilometer'],
      const Einheit(_flaeche, 'km²', 1000000));
  add(['acre', 'acres'], const Einheit(_flaeche, 'Acre', 4046.8564224));

  add(['ms', 'millisekunde', 'millisekunden'],
      const Einheit(_zeit, 'ms', 0.001));
  add(['s', 'sek', 'sekunde', 'sekunden'], const Einheit(_zeit, 's', 1));
  add(['min', 'minute', 'minuten'], const Einheit(_zeit, 'Minuten', 60));
  add(['h', 'std', 'stunde', 'stunden'],
      const Einheit(_zeit, 'Stunden', 3600));
  add(['d', 'tag', 'tage', 'tagen'], const Einheit(_zeit, 'Tage', 86400));
  add(['woche', 'wochen'], const Einheit(_zeit, 'Wochen', 604800));
  add(['monat', 'monate', 'monaten'],
      const Einheit(_zeit, 'Monate', 2629746));
  add(['jahr', 'jahre', 'jahren'], const Einheit(_zeit, 'Jahre', 31556952));

  add(['km/h', 'kmh', 'stundenkilometer'],
      const Einheit(_tempo, 'km/h', 1 / 3.6));
  add(['m/s'], const Einheit(_tempo, 'm/s', 1));
  add(['mph'], const Einheit(_tempo, 'mph', 0.44704));
  add(['kn', 'knoten'], const Einheit(_tempo, 'Knoten', 1852 / 3600));

  add(['°c', 'c', 'celsius', 'grad'],
      const Einheit(_temp, '°C', 1, versatz: 273.15));
  add(['°f', 'f', 'fahrenheit'],
      const Einheit(_temp, '°F', 5 / 9, versatz: 273.15 - 32 * 5 / 9));
  add(['k', 'kelvin'], const Einheit(_temp, 'K', 1));

  add(['byte', 'bytes'], const Einheit(_daten, 'Byte', 1));
  add(['kb', 'kilobyte'], const Einheit(_daten, 'KB', 1e3));
  add(['mb', 'megabyte'], const Einheit(_daten, 'MB', 1e6));
  add(['gb', 'gigabyte'], const Einheit(_daten, 'GB', 1e9));
  add(['tb', 'terabyte'], const Einheit(_daten, 'TB', 1e12));
  add(['kib'], const Einheit(_daten, 'KiB', 1024));
  add(['mib'], const Einheit(_daten, 'MiB', 1048576));
  add(['gib'], const Einheit(_daten, 'GiB', 1073741824));

  add(['j', 'joule'], const Einheit(_energie, 'J', 1));
  add(['kj', 'kilojoule'], const Einheit(_energie, 'kJ', 1000));
  add(['kcal', 'kalorien', 'kilokalorien'],
      const Einheit(_energie, 'kcal', 4184));
  add(['wh', 'wattstunde', 'wattstunden'],
      const Einheit(_energie, 'Wh', 3600));
  add(['kwh', 'kilowattstunde', 'kilowattstunden'],
      const Einheit(_energie, 'kWh', 3600000));
  return m;
}();

Einheit? _einheit(String s) => einheiten[s.trim().toLowerCase()];

double umrechnen(double wert, Einheit von, Einheit nach) {
  if (von.art != nach.art) {
    throw RechenFehler(
        '${von.name} (${von.art}) lässt sich nicht in ${nach.name} '
        '(${nach.art}) umrechnen.');
  }
  final basis = wert * von.faktor + von.versatz;
  return (basis - nach.versatz) / nach.faktor;
}

// ---------------------------------------------------------------------------
// Expression parser (recursive descent)
// ---------------------------------------------------------------------------

class _Zahl {
  const _Zahl(this.wert, {this.prozent = false});
  final double wert;

  /// The value was written as "19 %": in "+" and "-" it means a share of
  /// the left side.
  final bool prozent;
}

class _Parser {
  _Parser(this.s);
  final String s;
  int i = 0;

  void _leer() {
    while (i < s.length && s[i] == ' ') {
      i++;
    }
  }

  bool _ist(String c) {
    _leer();
    if (s.startsWith(c, i)) {
      i += c.length;
      return true;
    }
    return false;
  }

  double ganz() {
    final v = _summe();
    _leer();
    if (i < s.length) {
      throw RechenFehler('Das Zeichen „${s[i]}“ verstehe ich hier nicht.');
    }
    return v.wert;
  }

  _Zahl _summe() {
    var links = _produkt();
    while (true) {
      final plus = _ist('+');
      if (!plus && !_ist('-')) break;
      final rechts = _produkt();
      final r = rechts.prozent ? links.wert * rechts.wert : rechts.wert;
      links = _Zahl(plus ? links.wert + r : links.wert - r);
    }
    return links;
  }

  _Zahl _produkt() {
    var links = _potenz();
    while (true) {
      _leer();
      if (_ist('*') || _ist('×') || _ist('·')) {
        links = _Zahl(links.wert * _potenz().wert);
      } else if (_ist('/') || _ist('÷') || _ist(':')) {
        final r = _potenz().wert;
        if (r == 0) throw const RechenFehler('Durch null kann man nicht teilen.');
        links = _Zahl(links.wert / r);
      } else if (i < s.length && (s[i] == '(' || _buchstabe(s[i]))) {
        // "2(3+4)" or "2pi": implicit multiplication.
        links = _Zahl(links.wert * _potenz().wert);
      } else {
        break;
      }
    }
    return links;
  }

  _Zahl _potenz() {
    final basis = _vorzeichen();
    if (_ist('^')) {
      // Right associative: 2^3^2 = 2^9.
      final exp = _potenz();
      return _Zahl(math.pow(basis.wert, exp.wert).toDouble());
    }
    return basis;
  }

  _Zahl _vorzeichen() {
    if (_ist('-')) return _Zahl(-_vorzeichen().wert);
    if (_ist('+')) return _vorzeichen();
    return _nachsatz(_grund());
  }

  _Zahl _nachsatz(_Zahl z) {
    var v = z;
    while (true) {
      if (_ist('!')) {
        v = _Zahl(_fakultaet(v.wert));
      } else if (_ist('%')) {
        v = _Zahl(v.wert / 100, prozent: true);
      } else if (_ist('°')) {
        // Degrees inside trigonometry are the default anyway.
        v = _Zahl(v.wert);
      } else {
        return v;
      }
    }
  }

  static bool _buchstabe(String c) =>
      RegExp(r'[a-zA-Zäöüπ√]').hasMatch(c);

  _Zahl _grund() {
    _leer();
    if (i >= s.length) {
      throw const RechenFehler('Da fehlt noch eine Zahl.');
    }
    if (_ist('(')) {
      final v = _summe();
      if (!_ist(')')) throw const RechenFehler('Eine Klammer ist nicht zu.');
      return _Zahl(v.wert);
    }
    if (_ist('√')) return _Zahl(_wurzel(_vorzeichen().wert));
    final c = s[i];
    if (RegExp(r'[0-9.,]').hasMatch(c)) return _Zahl(_zahl());
    if (_buchstabe(c)) {
      final start = i;
      while (i < s.length && _buchstabe(s[i])) {
        i++;
      }
      final wort = s.substring(start, i).toLowerCase();
      switch (wort) {
        case 'pi' || 'π':
          return const _Zahl(math.pi);
        case 'e':
          return const _Zahl(math.e);
      }
      final f = _funktionen[wort];
      if (f == null) {
        throw RechenFehler('„$wort“ kenne ich nicht.');
      }
      final arg = _vorzeichen().wert;
      return _Zahl(f(arg));
    }
    throw RechenFehler('Das Zeichen „$c“ verstehe ich hier nicht.');
  }

  double _zahl() {
    final start = i;
    while (i < s.length && RegExp(r'[0-9.,]').hasMatch(s[i])) {
      i++;
    }
    var t = s.substring(start, i);
    // German: "1.234,5"; also "3.5" and "3,5" both mean three and a half.
    if (t.contains(',') && t.contains('.')) {
      t = t.replaceAll('.', '').replaceAll(',', '.');
    } else if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(t)) {
      t = t.replaceAll('.', '');
    } else {
      t = t.replaceAll(',', '.');
    }
    final v = double.tryParse(t);
    if (v == null) throw RechenFehler('„${s.substring(start, i)}“ ist keine Zahl.');
    // Scientific notation "3e8".
    if (i < s.length &&
        (s[i] == 'e' || s[i] == 'E') &&
        i + 1 < s.length &&
        RegExp(r'[0-9-]').hasMatch(s[i + 1])) {
      i++;
      final es = i;
      if (s[i] == '-') i++;
      while (i < s.length && RegExp(r'[0-9]').hasMatch(s[i])) {
        i++;
      }
      return v * math.pow(10, int.parse(s.substring(es, i)));
    }
    return v;
  }
}

double _rad(double grad) => grad * math.pi / 180;

double _wurzel(double v) {
  if (v < 0) {
    throw const RechenFehler('Aus einer negativen Zahl gibt es keine Wurzel.');
  }
  return math.sqrt(v);
}

double _fakultaet(double v) {
  if (v < 0 || v != v.roundToDouble()) {
    throw const RechenFehler('Fakultät nur für ganze Zahlen ab 0.');
  }
  if (v > 170) return double.infinity;
  var r = 1.0;
  for (var k = 2; k <= v; k++) {
    r *= k;
  }
  return r;
}

double _log(double v, double basis) {
  if (v <= 0) {
    throw const RechenFehler('Den Logarithmus gibt es nur für Zahlen über 0.');
  }
  return math.log(v) / math.log(basis);
}

/// Trigonometry works in degrees, as at school.
final Map<String, double Function(double)> _funktionen = {
  'sqrt': _wurzel,
  'wurzel': _wurzel,
  'sin': (v) => _rund(math.sin(_rad(v))),
  'cos': (v) => _rund(math.cos(_rad(v))),
  'tan': (v) {
    final c = math.cos(_rad(v));
    if (c.abs() < 1e-12) {
      throw const RechenFehler('Der Tangens ist dort nicht definiert.');
    }
    return _rund(math.tan(_rad(v)));
  },
  'arcsin': (v) => math.asin(v) * 180 / math.pi,
  'arccos': (v) => math.acos(v) * 180 / math.pi,
  'arctan': (v) => math.atan(v) * 180 / math.pi,
  'ln': (v) => _log(v, math.e),
  'log': (v) => _log(v, 10),
  'lg': (v) => _log(v, 10),
  'abs': (v) => v.abs(),
  'betrag': (v) => v.abs(),
  'exp': (v) => math.exp(v),
  'runden': (v) => v.roundToDouble(),
  'round': (v) => v.roundToDouble(),
};

/// Removes binary noise like sin(180°) = 1.2e-16.
double _rund(double v) => v.abs() < 1e-12 ? 0 : v;

/// Evaluates arithmetic only.
double berechne(String ausdruck) {
  final t = ausdruck
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll('−', '-')
      .replaceAll('**', '^')
      .replaceAll(RegExp(r'\bmal\b', caseSensitive: false), '*')
      .replaceAll(RegExp(r'\bgeteilt durch\b', caseSensitive: false), '/')
      .replaceAll(RegExp(r'\bplus\b', caseSensitive: false), '+')
      .replaceAll(RegExp(r'\bminus\b', caseSensitive: false), '-')
      .replaceAll(RegExp(r'\s*%\s*von\s*', caseSensitive: false), '%*')
      .replaceAll(RegExp(r'\s*prozent\s*von\s*', caseSensitive: false), '%*')
      .trim();
  if (t.isEmpty) throw const RechenFehler('Gib eine Aufgabe ein.');
  return _Parser(t).ganz();
}

final _umrechnung = RegExp(
    r'^(.+?)\s+(?:in|nach|zu|to|als)\s+([^\s].*)$|^(.+?)\s*(?:->|=>|→)\s*(.+)$',
    caseSensitive: false);

/// Splits "5,5 km" into the number part and a known unit at its end.
(String, Einheit)? _wertMitEinheit(String links) {
  final t = links.trim();
  // Longest unit first so "km/h" beats "h" and "kcal" beats "cal".
  for (var n = 1; n < t.length; n++) {
    final kopf = t.substring(0, n).trim();
    final fuss = t.substring(n).trim();
    if (kopf.isEmpty) continue;
    final e = _einheit(fuss);
    if (e != null && RegExp(r'[0-9)πe%]$').hasMatch(kopf)) return (kopf, e);
  }
  return null;
}

/// Main entry: arithmetic, percentages or a unit conversion.
RechenErgebnis rechne(String eingabe) {
  final t = eingabe.trim();
  if (t.isEmpty) throw const RechenFehler('Gib eine Aufgabe ein.');
  final m = _umrechnung.firstMatch(t);
  if (m != null) {
    final links = (m[1] ?? m[3])!;
    final rechts = (m[2] ?? m[4])!;
    final nach = _einheit(rechts);
    final wm = _wertMitEinheit(links);
    if (nach != null && wm != null) {
      final wert = berechne(wm.$1);
      final r = umrechnen(wert, wm.$2, nach);
      return RechenErgebnis(r, '${zahlText(r)} ${nach.name}',
          einheit: nach.name,
          weg: '${zahlText(wert)} ${wm.$2.name} in ${nach.name} '
              '(${nach.art})');
    }
    if (nach != null || wm != null) {
      throw RechenFehler(nach == null
          ? '„${rechts.trim()}“ kenne ich nicht als Einheit.'
          : 'Links fehlt eine Zahl mit Einheit, zum Beispiel „5 km“.');
    }
  }
  final v = berechne(t);
  return RechenErgebnis(v, zahlText(v));
}

/// Kinds and units for the help sheet.
Map<String, List<String>> einheitenNachArt() {
  final out = <String, Set<String>>{};
  for (final e in einheiten.values) {
    (out[e.art] ??= <String>{}).add(e.name);
  }
  return {for (final e in out.entries) e.key: e.value.toList()};
}
