// The own altar: what stands where, how long a candle burns, how the table
// lies in the picture and what light there is right now. Everything stays on
// this phone.

import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:shared_preferences/shared_preferences.dart';

import '../../data/energie/altar.dart';
import '../../utils/saved_entries.dart';
import '../moon_calculator.dart';

// ── Candles ───────────────────────────────────────────────────────────────

/// A candle lit for something. It burns by the clock, also while the app is
/// closed.
class AltarLicht {
  const AltarLicht(this.seit, this.minuten, this.anliegen, {this.bisher = 0});

  factory AltarLicht.fromJson(Map<String, dynamic> m) => AltarLicht(
        DateTime.tryParse('${m['seit']}')?.toLocal(),
        (m['minuten'] as num).toInt(),
        '${m['anliegen'] ?? ''}',
        bisher: (m['bisher'] as num? ?? 0).toInt(),
      );

  /// Burning since then, null while it is blown out.
  final DateTime? seit;
  final int minuten;
  final String anliegen;

  /// Seconds burnt before [seit].
  final int bisher;

  int gebrannt(DateTime jetzt) => math.min(
      minuten * 60,
      bisher +
          (seit == null ? 0 : math.max(0, jetzt.difference(seit!).inSeconds)));

  Duration rest(DateTime jetzt) =>
      Duration(seconds: minuten * 60 - gebrannt(jetzt));

  bool aus(DateTime jetzt) => rest(jetzt) == Duration.zero;
  bool brennt(DateTime jetzt) => seit != null && !aus(jetzt);

  /// How much of the wax is left, 1 to 0.
  double wachs(DateTime jetzt) => 1 - gebrannt(jetzt) / (minuten * 60);

  AltarLicht ausblasen(DateTime jetzt) =>
      AltarLicht(null, minuten, anliegen, bisher: gebrannt(jetzt));
  AltarLicht wieder(DateTime jetzt) =>
      AltarLicht(jetzt, minuten, anliegen, bisher: bisher);

  Map<String, dynamic> toJson() => {
        'seit': seit?.toUtc().toIso8601String(),
        'minuten': minuten,
        'anliegen': anliegen,
        'bisher': bisher,
      };
}

// ── Things and altars ─────────────────────────────────────────────────────

class AltarDing {
  const AltarDing({
    required this.id,
    required this.art,
    required this.u,
    required this.v,
    this.groesse = 1,
    this.gespiegelt = false,
    this.foto = '',
    this.stoff = 'Leinen',
    this.licht,
  });

  factory AltarDing.fromJson(Map<String, dynamic> m) => AltarDing(
        id: m['id'] as String,
        art: AltarArt.values.byName(m['art'] as String),
        u: (m['u'] as num).toDouble(),
        v: (m['v'] as num).toDouble(),
        groesse: (m['groesse'] as num).toDouble(),
        gespiegelt: m['gespiegelt'] == true,
        foto: '${m['foto'] ?? ''}',
        stoff: '${m['stoff'] ?? 'Leinen'}',
        licht: m['licht'] == null
            ? null
            : AltarLicht.fromJson(m['licht'] as Map<String, dynamic>),
      );

  final String id;
  final AltarArt art;

  /// Place on the table: across from left to right, down from the back edge
  /// to the front, both 0 to 1.
  final double u;
  final double v;
  final double groesse;
  final bool gespiegelt;
  final String foto;
  final String stoff;
  final AltarLicht? licht;

  /// Half the size of a cloth on the table, in parts of the table.
  double get halbU => .3 * groesse;
  double get halbV => .36 * groesse;

  AltarDing _neu({
    double? u,
    double? v,
    double? groesse,
    bool? gespiegelt,
    String? stoff,
    AltarLicht? Function()? licht,
  }) {
    final g = groesse ?? this.groesse;
    // Things keep a little distance to the edge, a cloth stays on the table.
    final ru = art.liegt ? .3 * g : .06, rv = art.liegt ? .36 * g : .08;
    return AltarDing(
      id: id,
      art: art,
      u: (u ?? this.u).clamp(ru, 1 - ru),
      v: (v ?? this.v).clamp(rv, 1 - rv),
      groesse: g,
      gespiegelt: gespiegelt ?? this.gespiegelt,
      foto: foto,
      stoff: stoff ?? this.stoff,
      licht: licht == null ? this.licht : licht(),
    );
  }

  AltarDing nach(double u, double v) => _neu(u: u, v: v);
  AltarDing gross(double g) => _neu(groesse: g.clamp(.6, 1.35));
  AltarDing gedreht() => _neu(gespiegelt: !gespiegelt);
  AltarDing mitStoff(String s) => _neu(stoff: s);
  AltarDing mitLicht(AltarLicht? l) => _neu(licht: () => l);

  Map<String, dynamic> toJson() => {
        'id': id,
        'art': art.name,
        'u': u,
        'v': v,
        'groesse': groesse,
        'gespiegelt': gespiegelt,
        'foto': foto,
        'stoff': stoff,
        'licht': licht?.toJson(),
      };
}

/// An intention a candle was lit for, kept after it has burnt down.
class AltarAnliegen {
  const AltarAnliegen(this.am, this.text, this.minuten);
  factory AltarAnliegen.fromJson(Map<String, dynamic> m) => AltarAnliegen(
      DateTime.parse(m['am'] as String).toLocal(),
      m['text'] as String,
      (m['minuten'] as num).toInt());
  final DateTime am;
  final String text;
  final int minuten;
  Map<String, dynamic> toJson() =>
      {'am': am.toUtc().toIso8601String(), 'text': text, 'minuten': minuten};
}

class Altar {
  const Altar({
    required this.id,
    required this.am,
    required this.name,
    required this.raum,
    this.dinge = const [],
    this.anliegen = const [],
  });

  /// Throws if the entry is damaged.
  factory Altar.fromJson(Map<String, dynamic> m) => Altar(
        id: m['id'] as String,
        am: DateTime.parse(m['am'] as String).toLocal(),
        name: m['name'] as String,
        raum: m['raum'] as String,
        dinge: [
          for (final d in m['dinge'] as List)
            AltarDing.fromJson(d as Map<String, dynamic>),
        ],
        anliegen: [
          for (final a in m['anliegen'] as List? ?? const [])
            AltarAnliegen.fromJson(a as Map<String, dynamic>),
        ],
      );

  final String id;
  final DateTime am;
  final String name;
  final String raum;
  final List<AltarDing> dinge;
  final List<AltarAnliegen> anliegen;

  static const hoechstens = 18;

  /// From back to front, cloths first: the order of painting.
  List<AltarDing> get folge => [...dinge]..sort((a, b) =>
      a.art.liegt == b.art.liegt
          ? a.v.compareTo(b.v)
          : (a.art.liegt ? -1 : 1));

  int brennen(DateTime jetzt) =>
      dinge.where((d) => d.licht?.brennt(jetzt) ?? false).length;

  Altar mit({
    String? name,
    String? raum,
    List<AltarDing>? dinge,
    List<AltarAnliegen>? anliegen,
  }) =>
      Altar(
        id: id,
        am: am,
        name: name ?? this.name,
        raum: raum ?? this.raum,
        dinge: dinge ?? this.dinge,
        anliegen: anliegen ?? this.anliegen,
      );

  Altar ersetze(AltarDing neu) =>
      mit(dinge: [for (final d in dinge) d.id == neu.id ? neu : d]);

  Map<String, dynamic> toJson() => {
        'id': id,
        'am': am.toUtc().toIso8601String(),
        'name': name,
        'raum': raum,
        'dinge': [for (final d in dinge) d.toJson()],
        'anliegen': [for (final a in anliegen) a.toJson()],
      };
}

/// A first arrangement, so that the table is not bare.
List<AltarDing> altarAnfang() => const [
      AltarDing(id: 'a1', art: AltarArt.tuch, u: .5, v: .5, groesse: 1.2),
      AltarDing(id: 'a2', art: AltarArt.blumen, u: .24, v: .26),
      AltarDing(id: 'a3', art: AltarArt.kerze, u: .52, v: .42),
      AltarDing(id: 'a4', art: AltarArt.kristall, u: .72, v: .6),
    ];

class AltarBuch {
  const AltarBuch._();

  static const schluessel = 'altar_v1';

  /// The newest first.
  static Future<List<Altar>> alle() async => savedEntries(
      await SharedPreferences.getInstance(), schluessel, Altar.fromJson)
    ..sort((a, b) => b.am.compareTo(a.am));

  static Future<bool> _schreibe(List<Altar> l) async =>
      (await SharedPreferences.getInstance())
          .setString(schluessel, jsonEncode([for (final x in l) x.toJson()]));

  static Future<bool> sichere(Altar a) async => _schreibe([
        a,
        for (final x in await alle())
          if (x.id != a.id) x,
      ]);

  static Future<bool> loesche(String id) async => _schreibe([
        for (final x in await alle())
          if (x.id != id) x,
      ]);
}

// ── The table in the picture ──────────────────────────────────────────────

/// Perspective of the table top: from the place on the table to the place in
/// the picture and back.
class AltarFlaeche {
  AltarFlaeche._(this._m, this._i);

  /// [ecken] as in [AltarRaum.tisch], for a picture of this size.
  factory AltarFlaeche(List<double> ecken, double breite, double hoehe) {
    final x = [for (var i = 0; i < 8; i += 2) ecken[i] * breite];
    final y = [for (var i = 1; i < 8; i += 2) ecken[i] * hoehe];
    final sx = x[0] - x[1] + x[2] - x[3], sy = y[0] - y[1] + y[2] - y[3];
    final dx1 = x[1] - x[2], dx2 = x[3] - x[2];
    final dy1 = y[1] - y[2], dy2 = y[3] - y[2];
    final n = dx1 * dy2 - dx2 * dy1;
    final g = (sx * dy2 - dx2 * sy) / n, h = (dx1 * sy - sx * dy1) / n;
    final m = [
      x[1] - x[0] + g * x[1], x[3] - x[0] + h * x[3], x[0], //
      y[1] - y[0] + g * y[1], y[3] - y[0] + h * y[3], y[0], //
      g, h, 1.0,
    ];
    return AltarFlaeche._(m, [
      m[4] * m[8] - m[5] * m[7], m[2] * m[7] - m[1] * m[8],
      m[1] * m[5] - m[2] * m[4], //
      m[5] * m[6] - m[3] * m[8], m[0] * m[8] - m[2] * m[6],
      m[2] * m[3] - m[0] * m[5], //
      m[3] * m[7] - m[4] * m[6], m[1] * m[6] - m[0] * m[7],
      m[0] * m[4] - m[1] * m[3],
    ]);
  }

  final List<double> _m;
  final List<double> _i;

  static Offset _durch(List<double> m, double a, double b) {
    final w = m[6] * a + m[7] * b + m[8];
    return Offset(
        (m[0] * a + m[1] * b + m[2]) / w, (m[3] * a + m[4] * b + m[5]) / w);
  }

  Offset bild(double u, double v) => _durch(_m, u, v);

  /// Place on the table for a point in the picture.
  Offset tisch(Offset p) => _durch(_i, p.dx, p.dy);

  /// Points in the picture per metre, for things standing at this depth.
  double massstab(double v) =>
      (bild(1, v).dx - bild(0, v).dx) / altarTischBreite;

  /// How flat a circle on the table looks there.
  double neigung(double v) {
    const d = .02;
    final tief = (bild(.5, v + d).dy - bild(.5, v - d).dy) /
        (2 * d * altarTischTiefe);
    return (tief / massstab(v)).clamp(.05, 1.0);
  }
}

// ── The light of this moment ──────────────────────────────────────────────

/// Light in the room without candles, as red, green and blue from 0 to 1.
class AltarStimmung {
  const AltarStimmung(this.r, this.g, this.b, this.sonne, this.mond,
      this.beleuchtet, this.worte);

  /// The height of sun and moon is worked out for the middle of
  /// German-speaking countries; the app does not ask for the place.
  factory AltarStimmung.jetzt(DateTime zeit) {
    final utc = zeit.toUtc();
    final m = calculateMoonSnapshot(utc);
    const laenge = 10.0, breite = 49.0, schiefe = 23.44;
    double sin(double g) => math.sin(g * math.pi / 180);
    double cos(double g) => math.cos(g * math.pi / 180);
    double hoehe(double lon, double stunde) {
      final dek = math.asin(sin(schiefe) * sin(lon));
      return math.asin(sin(breite) * math.sin(dek) +
              cos(breite) * math.cos(dek) * cos(stunde)) *
          180 /
          math.pi;
    }

    // Hour angle of the sun from the clock, that of the moon from its
    // distance to the sun.
    final h = (utc.hour + utc.minute / 60 - 12) * 15 + laenge;
    final sonne = hoehe(m.sunLongitude, h);
    final mond = hoehe(m.moonLongitude, h - m.phaseAngle);

    // Moonlight only when the moon is up.
    final mondlicht = m.illumination * ((mond + 2) / 20).clamp(0.0, 1.0);
    final nacht = [
      .13 + .11 * mondlicht,
      .15 + .15 * mondlicht,
      .24 + .24 * mondlicht,
    ];
    final stufen = <(double, List<double>)>[
      (-12, nacht),
      (-4, [.36, .36, .48]),
      (1, [.74, .56, .46]),
      (12, [.9, .84, .77]),
      (40, [1, .99, .96]),
    ];
    var f = stufen.first.$2;
    for (var i = 1; i < stufen.length; i++) {
      final (von, a) = stufen[i - 1];
      final (bis, b) = stufen[i];
      if (sonne <= von) break;
      final t = ((sonne - von) / (bis - von)).clamp(0.0, 1.0);
      f = [for (var k = 0; k < 3; k++) a[k] + (b[k] - a[k]) * t];
    }

    final zeitwort = sonne > 8
        ? 'Tageslicht'
        : sonne > -1
            ? 'tiefes Licht'
            : sonne > -10
                ? 'Dämmerung'
                : 'Nacht';
    final p = m.phaseAngle;
    final mondwort = p < 10 || p > 350
        ? 'Neumond'
        : (p - 180).abs() < 10
            ? 'Vollmond'
            : p < 180
                ? 'zunehmender Mond'
                : 'abnehmender Mond';
    final l = m.sunLongitude;
    final jahreszeit = l < 90
        ? 'Frühling'
        : l < 180
            ? 'Sommer'
            : l < 270
                ? 'Herbst'
                : 'Winter';
    return AltarStimmung(f[0], f[1], f[2], sonne, mond, m.illumination,
        '$jahreszeit, $zeitwort, $mondwort');
  }

  final double r;
  final double g;
  final double b;

  /// Height above the horizon in degrees.
  final double sonne;
  final double mond;
  final double beleuchtet;
  final String worte;
}

/// "noch 2 Stunden 5 Minuten"
String altarRest(Duration d) {
  final m = (d.inSeconds / 60).ceil();
  String zahl(int n, String eins, String viele) =>
      n == 1 ? '1 $eins' : '$n $viele';
  return 'noch ${[
    if (m >= 60) zahl(m ~/ 60, 'Stunde', 'Stunden'),
    if (m % 60 > 0 || m < 60) zahl(m % 60, 'Minute', 'Minuten'),
  ].join(' ')}';
}
