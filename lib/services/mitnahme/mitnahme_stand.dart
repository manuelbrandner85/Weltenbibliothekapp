// What this phone knows about the copy of the saved things at the account:
// one trace per entry with the time of its last change. From it follows what
// has to be sent, what was deleted, and which side is newer. No network and
// no storage in here.

import 'dart:convert';

import 'package:crypto/crypto.dart';

typedef Daten = Map<String, dynamic>;

/// The same content gives the same text, whatever the order of the keys.
/// Empty values are left out.
String _geordnet(Object? v) {
  if (v is Map) {
    final k = [
      for (final e in v.entries)
        if (e.value != null) '${e.key}'
    ]..sort();
    return '{${k.map((e) => '${jsonEncode(e)}:${_geordnet(v[e])}').join(',')}}';
  }
  if (v is List) return '[${v.map(_geordnet).join(',')}]';
  // 5.0 comes back from the server as 5.
  if (v is double && v == v.truncateToDouble() && v.abs() < 1e15) {
    return '${v.toInt()}';
  }
  return jsonEncode(v);
}

String fingerabdruck(Daten d) =>
    sha1.convert(utf8.encode(_geordnet(d))).toString().substring(0, 16);

class Spur {
  const Spur(this.hash, this.zeit,
      {this.neu = false, this.weg = false, this.problem});

  final String hash;

  /// Last change in milliseconds.
  final int zeit;

  /// Not at the account yet.
  final bool neu;
  final bool weg;

  /// Why the account did not take it ('too_long', 'invalid', 'full').
  final String? problem;

  Spur mit({bool? neu, String? problem}) =>
      Spur(hash, zeit, neu: neu ?? this.neu, weg: weg, problem: problem);

  List<Object?> toJson() =>
      [hash, zeit, neu ? 1 : 0, weg ? 1 : 0, if (problem != null) problem];

  static Spur? fromJson(Object? j) {
    if (j is! List || j.length < 4 || j[0] is! String || j[1] is! int) {
      return null;
    }
    return Spur(j[0] as String, j[1] as int,
        neu: j[2] == 1,
        weg: j[3] == 1,
        problem: j.length > 4 ? '${j[4]}' : null);
  }
}

/// An entry on its way to the account or back.
class Sendung {
  const Sendung(this.art, this.id, this.zeit, {this.daten, this.weg = false});

  final String art;
  final String id;
  final int zeit;
  final Daten? daten;
  final bool weg;

  Daten toJson() => {
        'k': art,
        'i': id,
        't': zeit,
        if (weg) 'x': true else 'd': daten ?? const <String, dynamic>{},
      };

  static Sendung? fromJson(Object? j) {
    if (j is! Map) return null;
    final t = j['t'];
    final d = j['d'];
    if (j['k'] is! String || j['i'] is! String || t is! num) return null;
    final weg = j['x'] == true;
    if (!weg && d is! Map) return null;
    return Sendung(j['k'] as String, j['i'] as String, t.toInt(),
        daten: d is Map ? Map<String, dynamic>.from(d) : null, weg: weg);
  }
}

class MitnahmeStand {
  MitnahmeStand();

  /// Account the traces belong to.
  String? profil;
  int epoche = 0;

  /// Up to here the changes of the account are known.
  int marke = 0;
  final Map<String, Spur> spuren = {};

  static String schluessel(String art, String id) => '$art/$id';
  static String artVon(String k) => k.substring(0, k.indexOf('/'));
  static String idVon(String k) => k.substring(k.indexOf('/') + 1);

  String toText() => jsonEncode({
        'p': profil,
        'e': epoche,
        'm': marke,
        's': {for (final e in spuren.entries) e.key: e.value.toJson()},
      });

  factory MitnahmeStand.ausText(String? text) {
    final s = MitnahmeStand();
    if (text == null || text.isEmpty) return s;
    try {
      final j = jsonDecode(text) as Map;
      s
        ..profil = j['p'] as String?
        ..epoche = j['e'] as int? ?? 0
        ..marke = j['m'] as int? ?? 0;
      for (final e in (j['s'] as Map? ?? const {}).entries) {
        final spur = Spur.fromJson(e.value);
        if (spur == null || !'${e.key}'.contains('/')) continue;
        // A full account may have room again.
        s.spuren['${e.key}'] =
            spur.problem == 'full' ? spur.mit(neu: true) : spur;
      }
    } catch (_) {
      return MitnahmeStand();
    }
    return s;
  }

  /// Looks at the entries of one kind and notes what changed since the last
  /// look. Entries without any trace on a phone that was never matched get a
  /// very old time: if the account knows the entry, its version counts.
  void erfasse(String art, Map<String, Daten> jetzt, int uhr) {
    final nieAbgeglichen = profil == null;
    var i = 0;
    for (final e in jetzt.entries) {
      final k = schluessel(art, e.key);
      final hash = fingerabdruck(e.value);
      final s = spuren[k];
      i++;
      if (s == null) {
        spuren[k] =
            Spur(hash, nieAbgeglichen ? 10000000 - i : uhr - i, neu: true);
      } else if (s.weg || s.hash != hash) {
        spuren[k] = Spur(hash, _danach(uhr, s.zeit), neu: true);
      }
    }
    for (final k in [...spuren.keys]) {
      final s = spuren[k]!;
      if (s.weg || artVon(k) != art || jetzt.containsKey(idVon(k))) continue;
      spuren[k] = Spur('', _danach(uhr, s.zeit), neu: true, weg: true);
    }
  }

  /// A later change is always later, also when the clock was turned back.
  static int _danach(int uhr, int vorher) => uhr > vorher ? uhr : vorher + 1;

  Iterable<String> get offen => spuren.entries
      .where((e) => e.value.neu && e.value.problem == null)
      .map((e) => e.key);

  int get probleme => spuren.values.where((s) => s.problem != null).length;

  /// The next part to send: at most [hoechstens] entries and [zeichen] long.
  List<Sendung> naechste(Map<String, Map<String, Daten>> alles,
      {int hoechstens = 150, int zeichen = 500000}) {
    final out = <Sendung>[];
    var laenge = 0;
    for (final k in offen) {
      final s = spuren[k]!;
      final art = artVon(k), id = idVon(k);
      final d = alles[art]?[id];
      if (!s.weg && d == null) continue;
      final e = Sendung(art, id, s.zeit, daten: s.weg ? null : d, weg: s.weg);
      final n = jsonEncode(e.toJson()).length;
      if (out.isNotEmpty && laenge + n > zeichen) break;
      out.add(e);
      laenge += n;
      if (out.length >= hoechstens) break;
    }
    return out;
  }

  /// The account answered for [gesendet]. What changed here meanwhile stays
  /// open.
  void bestaetige(List<Sendung> gesendet, Map<String, String> abgelehnt) {
    for (final e in gesendet) {
      final k = schluessel(e.art, e.id);
      final s = spuren[k];
      if (s == null || s.zeit != e.zeit) continue;
      final warum = abgelehnt[k];
      spuren[k] =
          warum == null ? s.mit(neu: false) : s.mit(neu: true, problem: warum);
    }
  }

  /// The incoming entries that really change something on this phone; their
  /// traces are updated. An unsent newer change of this phone wins.
  List<Sendung> uebernimm(List<Sendung> ankommend) {
    final out = <Sendung>[];
    for (final e in ankommend) {
      final k = schluessel(e.art, e.id);
      final s = spuren[k];
      if (s != null && s.neu && s.zeit > e.zeit) continue;
      final hash = e.weg ? '' : fingerabdruck(e.daten!);
      final gleich = s != null && s.weg == e.weg && s.hash == hash;
      if (s == null && e.weg) continue;
      spuren[k] = Spur(hash, e.zeit, weg: e.weg);
      if (!gleich) out.add(e);
    }
    return out;
  }

  /// The copy at the account was emptied or belongs to nobody yet: all is
  /// sent again, the times stay.
  void vonVorn({int neueEpoche = 0}) {
    epoche = neueEpoche;
    marke = 0;
    for (final k in [...spuren.keys]) {
      spuren[k] = spuren[k]!.mit(neu: true);
    }
  }

  /// A store of this phone was damaged. Its traces go, so that nothing counts
  /// as deleted, and everything is fetched again.
  void vergiss(String art) {
    spuren.removeWhere((k, _) => artVon(k) == art);
    marke = 0;
  }
}

/// Entries with the same content (saved on two phones before they knew each
/// other) become one: the smallest id stays, with the content changed last.
/// Every phone comes to the same result. Null when there is nothing to do.
Map<String, Daten>? ohneDoppelte(
  Map<String, Daten> alle,
  String? Function(Daten d) inhalt,
  int Function(String id) zeit,
) {
  final gruppen = <String, List<String>>{};
  for (final e in alle.entries) {
    final k = inhalt(e.value);
    if (k != null) (gruppen[k] ??= []).add(e.key);
  }
  if (gruppen.values.every((g) => g.length < 2)) return null;
  final out = {...alle};
  for (final g in gruppen.values) {
    if (g.length < 2) continue;
    final bleibt = g.reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
    final neueste = g.reduce((a, b) {
      final za = zeit(a), zb = zeit(b);
      return za != zb ? (za > zb ? a : b) : (a.compareTo(b) <= 0 ? a : b);
    });
    final d = Map<String, dynamic>.from(alle[neueste]!);
    if (d.containsKey('id')) d['id'] = bleibt;
    for (final id in g) {
      if (id != bleibt) out.remove(id);
    }
    out[bleibt] = d;
  }
  return out;
}
