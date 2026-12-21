// Sigils: from a sentence to its remaining letters and on to one connected
// sign. Everything stays on this phone.

import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/saved_entries.dart';

/// One line of a sign, points between 0 and 1.
typedef Strich = List<Offset>;

/// A to Z in the order of the sentence, umlauts written out.
List<String> sigillenBuchstaben(String satz) {
  final s = satz
      .toUpperCase()
      .replaceAll('Ä', 'AE')
      .replaceAll('Ö', 'OE')
      .replaceAll('Ü', 'UE')
      .replaceAll('ß', 'SS')
      .replaceAll('ẞ', 'SS');
  return [
    for (final c in s.split(''))
      if (RegExp('[A-Z]').hasMatch(c)) c,
  ];
}

/// Every letter once, on request without vowels. Never empty for a sentence
/// that has letters.
List<String> sigillenRest(String satz, {bool ohneVokale = false}) {
  final alle = sigillenBuchstaben(satz).toSet().toList();
  if (!ohneVokale) return alle;
  final rest = alle.where((c) => !'AEIOU'.contains(c)).toList();
  return rest.isEmpty ? alle : rest;
}

class _Kasten {
  _Kasten(List<Strich> striche) {
    for (final s in striche) {
      for (final p in s) {
        links = math.min(links, p.dx);
        rechts = math.max(rechts, p.dx);
        oben = math.min(oben, p.dy);
        unten = math.max(unten, p.dy);
      }
    }
  }
  double links = double.infinity, rechts = double.negativeInfinity;
  double oben = double.infinity, unten = double.negativeInfinity;
  double get breite => rechts - links;
  double get hoehe => unten - oben;
}

/// Fits the lines into 0..1, centred, without distorting them.
List<Strich> sigillenEinpassen(List<Strich> striche) {
  if (striche.every((s) => s.isEmpty)) return const [];
  final k = _Kasten(striche);
  final g = math.max(math.max(k.breite, k.hoehe), 1e-6);
  final mitte = Offset((k.links + k.rechts) / 2, (k.oben + k.unten) / 2);
  return [
    for (final s in striche)
      [for (final p in s) (p - mitte) / g + const Offset(.5, .5)],
  ];
}

// The letters live on a small grid. So their lines fall on top of each other
// when they are put together, and the sign stays calm. Points are (x, y) with
// y pointing down. A piece is (0, x1, y1, x2, y2) for a line of one step and
// (1, cx, cy, radius, quarter) for a quarter circle.
typedef _P = (int, int);
typedef _Teil = (int, int, int, int, int);

/// Quarters: 0 right below, 1 left below, 2 left above, 3 right above.
const _viertel = <_P>[(1, 1), (-1, 1), (-1, -1), (1, -1)];

class _Form {
  const _Form(this.linien, [this.kreise = const []]);

  /// Corners of lines.
  final List<List<_P>> linien;

  /// Centre x, centre y, radius, then the quarters.
  final List<List<int>> kreise;
}

/// The simplified capitals.
const _alphabet = <String, _Form>{
  'A': _Form([
    [(0, 2), (2, 0), (4, 2)],
    [(0, 2), (4, 2)],
  ]),
  'B': _Form([
    [(0, 0), (0, 4)],
  ], [
    [0, 1, 1, 3, 0],
    [0, 3, 1, 3, 0],
  ]),
  'C': _Form([], [
    [2, 2, 2, 1, 2],
  ]),
  'D': _Form([
    [(0, 0), (0, 4)],
  ], [
    [0, 2, 2, 3, 0],
  ]),
  'E': _Form([
    [(2, 0), (0, 0), (0, 4), (2, 4)],
    [(0, 2), (2, 2)],
  ]),
  'F': _Form([
    [(2, 0), (0, 0), (0, 4)],
    [(0, 2), (2, 2)],
  ]),
  'G': _Form([
    [(2, 2), (4, 2)],
  ], [
    [2, 2, 2, 0, 1, 2],
  ]),
  'H': _Form([
    [(0, 0), (0, 4)],
    [(2, 0), (2, 4)],
    [(0, 2), (2, 2)],
  ]),
  'I': _Form([
    [(0, 0), (0, 4)],
  ]),
  'J': _Form([
    [(2, 0), (2, 2)],
  ], [
    [0, 2, 2, 0],
  ]),
  'K': _Form([
    [(0, 0), (0, 4)],
    [(2, 0), (0, 2), (2, 4)],
  ]),
  'L': _Form([
    [(0, 0), (0, 4), (2, 4)],
  ]),
  'M': _Form([
    [(0, 4), (0, 0), (2, 2), (4, 0), (4, 4)],
  ]),
  'N': _Form([
    [(0, 4), (0, 0), (4, 4), (4, 0)],
  ]),
  'O': _Form([], [
    [2, 2, 2, 0, 1, 2, 3],
  ]),
  'P': _Form([
    [(0, 0), (0, 4)],
  ], [
    [0, 1, 1, 3, 0],
  ]),
  'Q': _Form([
    [(2, 2), (4, 4)],
  ], [
    [2, 2, 2, 0, 1, 2, 3],
  ]),
  'R': _Form([
    [(0, 0), (0, 4)],
    [(0, 2), (2, 4)],
  ], [
    [0, 1, 1, 3, 0],
  ]),
  'S': _Form([], [
    [0, 1, 1, 1, 2],
    [0, 3, 1, 3, 0],
  ]),
  'T': _Form([
    [(0, 0), (4, 0)],
    [(2, 0), (2, 4)],
  ]),
  'U': _Form([
    [(0, 0), (0, 2)],
    [(4, 2), (4, 0)],
  ], [
    [2, 2, 2, 0, 1],
  ]),
  'V': _Form([
    [(0, 0), (2, 2), (4, 0)],
  ]),
  'W': _Form([
    [(0, 0), (0, 4), (2, 2), (4, 4), (4, 0)],
  ]),
  'X': _Form([
    [(0, 0), (4, 4)],
    [(4, 0), (0, 4)],
  ]),
  'Y': _Form([
    [(0, 0), (2, 2), (4, 0)],
    [(2, 2), (2, 4)],
  ]),
  'Z': _Form([
    [(0, 0), (4, 0), (0, 4), (4, 4)],
  ]),
};

_Teil _linie(_P a, _P b) =>
    a.$1 < b.$1 || (a.$1 == b.$1 && a.$2 < b.$2)
        ? (0, a.$1, a.$2, b.$1, b.$2)
        : (0, b.$1, b.$2, a.$1, a.$2);

Set<_Teil> _teile(_Form f) {
  final out = <_Teil>{};
  for (final l in f.linien) {
    for (var i = 1; i < l.length; i++) {
      final (ax, ay) = l[i - 1];
      final (bx, by) = l[i];
      final n = math.max((bx - ax).abs(), (by - ay).abs());
      final sx = (bx - ax) ~/ n, sy = (by - ay) ~/ n;
      for (var j = 0; j < n; j++) {
        out.add(_linie((ax + sx * j, ay + sy * j),
            (ax + sx * (j + 1), ay + sy * (j + 1))));
      }
    }
  }
  for (final k in f.kreise) {
    for (final q in k.skip(3)) {
      out.add((1, k[0], k[1], k[2], q));
    }
  }
  return out;
}

/// Turned by [viertel] quarter turns after mirroring, then moved.
Set<_Teil> _setze(
    Set<_Teil> form, int viertel, bool spiegel, int dx, int dy) {
  _P dreh(int x, int y) {
    if (spiegel) x = -x;
    for (var i = 0; i < viertel; i++) {
      (x, y) = (-y, x);
    }
    return (x, y);
  }

  return {
    for (final (art, a, b, c, d) in form)
      if (art == 0)
        () {
          final (ax, ay) = dreh(a, b);
          final (bx, by) = dreh(c, d);
          return _linie((ax + dx, ay + dy), (bx + dx, by + dy));
        }()
      else
        () {
          final (cx, cy) = dreh(a, b);
          final (qx, qy) = _viertel[d];
          return (1, cx + dx, cy + dy, c, _viertel.indexOf(dreh(qx, qy)));
        }(),
  };
}

List<_P> _teilEnden(_Teil t) {
  final (art, a, b, c, d) = t;
  if (art == 0) return [(a, b), (c, d)];
  final (qx, qy) = _viertel[d];
  return [(a + qx * c, b), (a, b + qy * c)];
}

double _laenge(_Teil t) {
  final (art, a, b, c, d) = t;
  return art == 1
      ? c * math.pi / 2
      : math.sqrt((c - a) * (c - a) + (d - b) * (d - b));
}

List<_P> _punkte(Set<_Teil> s) =>
    {for (final t in s) ..._teilEnden(t)}.toList();

_P _groesse(Set<_Teil> s) {
  final p = _punkte(s);
  final x = p.map((e) => e.$1), y = p.map((e) => e.$2);
  return (
    x.reduce(math.max) - x.reduce(math.min),
    y.reduce(math.max) - y.reduce(math.min),
  );
}

/// How the letters come together.
enum SigillenArt {
  dicht('Verschlungen'),
  stab('An einem Stab'),
  spiegel('Gespiegelt');

  const SigillenArt(this.titel);
  final String titel;
}

/// One sign made of [buchstaben]. The same [saat] gives the same sign, another
/// one a different sign. All lines are connected.
List<Strich> sigillenZeichen(
    List<String> buchstaben, SigillenArt art, int saat) {
  if (buchstaben.isEmpty) return const [];
  final wort =
      buchstaben.join().codeUnits.fold(7, (h, c) => (h * 31 + c) % 99991);
  final z = math.Random(saat * 7919 + wort);
  Set<_Teil>? bestes;
  var note = double.infinity;
  // Several drafts, the calmest one wins: few lines and not too long.
  for (var v = 0; v < 8; v++) {
    final e = _entwurf(buchstaben, art, z);
    final (b, h) = _groesse(e);
    final linien = e.fold(0.0, (s, t) => s + _laenge(t));
    final n = linien * .12 +
        math.max(b, h) / math.max(math.min(b, h), 1) +
        // Upright signs look better than broad ones.
        (b > h ? .5 : 0);
    if (n < note) {
      note = n;
      bestes = e;
    }
  }
  return sigillenEinpassen(_striche(bestes!));
}

Set<_Teil> _entwurf(List<String> buchstaben, SigillenArt art, math.Random z) {
  final breit = art == SigillenArt.spiegel ? 4 : 6;
  var bild = <_Teil>{
    if (art == SigillenArt.stab)
      for (var i = 0; i < 8; i++) (0, 0, i, 0, i + 1),
  };
  for (final b in [...buchstaben]..shuffle(z)) {
    final form = _teile(_alphabet[b]!);
    final da = bild.isEmpty ? const <_P>[] : _punkte(bild);
    Set<_Teil>? naechstes;
    var preis = double.infinity;
    // Out of many places the one that needs the fewest new lines.
    for (var t = 0; t < 40; t++) {
      var g = _setze(form, z.nextInt(4), z.nextBool(), 0, 0);
      final p = _punkte(g);
      if (da.isEmpty) {
        // The first letter touches the middle line.
        final links = p.map((e) => e.$1).reduce(math.min);
        g = _setze(g, 0, false, -links, 0);
      } else {
        final a = da[z.nextInt(da.length)], q = p[z.nextInt(p.length)];
        g = _setze(g, 0, false, a.$1 - q.$1, a.$2 - q.$2);
      }
      if (art == SigillenArt.spiegel && _punkte(g).any((e) => e.$1 < 0)) {
        continue;
      }
      final neu = {...bild, ...g};
      final (w, h) = _groesse(neu);
      final n = g
              .where((e) => !bild.contains(e))
              .fold(0.0, (s, e) => s + _laenge(e)) +
          math.max(0, w - breit) * 4 +
          math.max(0, h - 8) * 4 +
          z.nextDouble() * 2.5;
      if (n < preis) {
        preis = n;
        naechstes = neu;
      }
    }
    // Forty places without a fit are as good as impossible; the letter then
    // goes to the middle line, where it always fits.
    if (naechstes == null) {
      final g = _setze(form, 0, false, 0, 0);
      final links = _punkte(g).map((e) => e.$1).reduce(math.min);
      final oben = _punkte(g).firstWhere((e) => e.$1 == links).$2;
      final achse =
          da.firstWhere((e) => e.$1 == 0, orElse: () => (0, 0)).$2;
      naechstes = {
        ...bild,
        ..._setze(g, 0, false, -links, achse - oben),
      };
    }
    bild = naechstes;
  }
  return art == SigillenArt.spiegel
      ? {...bild, ..._setze(bild, 0, true, 0, 0)}
      : bild;
}

/// Joins the pieces to long lines and arcs, as a hand would draw them.
List<Strich> _striche(Set<_Teil> teile) {
  final out = <Strich>[];
  final rest = {...teile};
  Offset o(int x, int y) => Offset(x.toDouble(), y.toDouble());
  while (rest.isNotEmpty) {
    final (art, a, b, c, d) = rest.first;
    if (art == 0) {
      final dx = c - a, dy = d - b;
      var (x, y) = (a, b);
      while (rest.contains((0, x - dx, y - dy, x, y))) {
        (x, y) = (x - dx, y - dy);
      }
      final von = o(x, y);
      while (rest.remove((0, x, y, x + dx, y + dy))) {
        (x, y) = (x + dx, y + dy);
      }
      out.add([von, o(x, y)]);
    } else {
      // Quarters follow each other clockwise: 0, 1, 2, 3.
      var q = d;
      for (var i = 0; i < 3 && rest.contains((1, a, b, c, (q + 3) % 4)); i++) {
        q = (q + 3) % 4;
      }
      final start = q;
      var n = 0;
      while (n < 4 && rest.remove((1, a, b, c, q))) {
        n++;
        q = (q + 1) % 4;
      }
      out.add([
        for (var i = 0; i <= n * 8; i++)
          Offset(a + c * math.cos((start + i / 8) * math.pi / 2),
              b + c * math.sin((start + i / 8) * math.pi / 2)),
      ]);
    }
  }
  return out;
}

/// Ends that touch no other line; they get a small ring or bar.
List<Offset> sigillenEnden(List<Strich> striche) {
  final out = <Offset>[];
  for (var i = 0; i < striche.length; i++) {
    final s = striche[i];
    if (s.length < 2 || (s.first - s.last).distance < .02) continue;
    for (final p in [s.first, s.last]) {
      var frei = true;
      for (var j = 0; j < striche.length && frei; j++) {
        if (j != i && abstand(p, striche[j]) < .02) frei = false;
      }
      if (frei) out.add(p);
    }
  }
  return out;
}

/// Distance of [p] to the nearest place of [s].
double abstand(Offset p, Strich s) {
  if (s.length == 1) return (p - s.first).distance;
  var d = double.infinity;
  for (var i = 1; i < s.length; i++) {
    final a = s[i - 1], ab = s[i] - s[i - 1];
    final l = ab.distanceSquared;
    final t = l == 0
        ? 0.0
        : (((p - a).dx * ab.dx + (p - a).dy * ab.dy) / l).clamp(0.0, 1.0);
    d = math.min(d, (p - (a + ab * t)).distance);
  }
  return d;
}

enum SigillenMaterial {
  tinte('Tinte auf Papier', 'papier'),
  holz('In Holz geschnitzt', 'holz'),
  wachs('In Wachs geritzt', 'wachs');

  const SigillenMaterial(this.titel, this.bild);
  final String titel;
  final String bild;
}

/// What became of it when looking back.
enum SigillenErgebnis {
  ja('Es ist wahr geworden'),
  teils('Ein Stück davon'),
  nein('Noch nicht');

  const SigillenErgebnis(this.titel);
  final String titel;
}

class Sigille {
  const Sigille({
    required this.id,
    required this.am,
    required this.wunsch,
    required this.striche,
    this.vonHand = false,
    this.material = SigillenMaterial.tinte,
    this.geladenAm,
    this.ruhtBis,
    this.ergebnis,
    this.rueckblick = '',
  });

  /// Throws if the entry is damaged.
  factory Sigille.fromJson(Map<String, dynamic> m) {
    final striche = [
      for (final s in m['striche'] as List)
        [
          for (var i = 0; i + 1 < (s as List).length; i += 2)
            Offset((s[i] as num) / 1000, (s[i + 1] as num) / 1000),
        ],
    ];
    if (striche.isEmpty) throw const FormatException('lines');
    DateTime? zeit(Object? v) =>
        v == null ? null : DateTime.parse(v as String).toLocal();
    return Sigille(
      id: m['id'] as String,
      am: zeit(m['am'])!,
      wunsch: '${m['wunsch'] ?? ''}',
      striche: striche,
      vonHand: m['vonHand'] == true,
      material: SigillenMaterial.values.byName(m['material'] as String),
      geladenAm: zeit(m['geladenAm']),
      ruhtBis: zeit(m['ruhtBis']),
      ergebnis: m['ergebnis'] == null
          ? null
          : SigillenErgebnis.values.byName(m['ergebnis'] as String),
      rueckblick: '${m['rueckblick'] ?? ''}',
    );
  }

  final String id;
  final DateTime am;
  final String wunsch;
  final List<Strich> striche;
  final bool vonHand;
  final SigillenMaterial material;
  final DateTime? geladenAm;

  /// Hidden until then.
  final DateTime? ruhtBis;
  final SigillenErgebnis? ergebnis;
  final String rueckblick;

  bool ruht(DateTime jetzt) => ruhtBis != null && jetzt.isBefore(ruhtBis!);

  /// Rested long enough and nothing noted yet.
  bool faellig(DateTime jetzt) =>
      ruhtBis != null && !ruht(jetzt) && ergebnis == null;

  Sigille mit({
    SigillenMaterial? material,
    DateTime? geladenAm,
    DateTime? ruhtBis,
    SigillenErgebnis? ergebnis,
    String? rueckblick,
  }) =>
      Sigille(
        id: id,
        am: am,
        wunsch: wunsch,
        striche: striche,
        vonHand: vonHand,
        material: material ?? this.material,
        geladenAm: geladenAm ?? this.geladenAm,
        ruhtBis: ruhtBis ?? this.ruhtBis,
        ergebnis: ergebnis ?? this.ergebnis,
        rueckblick: rueckblick ?? this.rueckblick,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'am': am.toUtc().toIso8601String(),
        'wunsch': wunsch,
        'striche': [
          for (final s in striche)
            [
              for (final p in s) ...[
                (p.dx * 1000).round(),
                (p.dy * 1000).round(),
              ],
            ],
        ],
        'vonHand': vonHand,
        'material': material.name,
        'geladenAm': geladenAm?.toUtc().toIso8601String(),
        'ruhtBis': ruhtBis?.toUtc().toIso8601String(),
        'ergebnis': ergebnis?.name,
        'rueckblick': rueckblick,
      };
}

class SigillenBuch {
  const SigillenBuch._();

  static const schluessel = 'sigillen_v1';

  /// The newest first.
  static Future<List<Sigille>> alle() async => savedEntries(
      await SharedPreferences.getInstance(), schluessel, Sigille.fromJson)
    ..sort((a, b) => b.am.compareTo(a.am));

  static Future<bool> _schreibe(List<Sigille> l) async =>
      (await SharedPreferences.getInstance())
          .setString(schluessel, jsonEncode([for (final x in l) x.toJson()]));

  /// Adds the sign or replaces it.
  static Future<bool> sichere(Sigille s) async => _schreibe([
        s,
        for (final x in await alle())
          if (x.id != s.id) x,
      ]);

  static Future<bool> loesche(String id) async => _schreibe([
        for (final x in await alle())
          if (x.id != id) x,
      ]);
}
