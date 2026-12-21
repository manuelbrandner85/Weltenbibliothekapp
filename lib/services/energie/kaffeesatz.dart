// Reading coffee grounds and wax: marks on a photo, their place in the cup and
// the reading made from them. Readings and photos stay on this phone; a photo
// only leaves it when the picture help is asked for.

import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/api_config.dart';
import '../../data/energie/kaffeesatz.dart';
import '../../utils/saved_entries.dart';

enum SatzArt {
  kaffeesatz('Kaffeesatz oder Teeblätter'),
  wachs('Wachs');

  const SatzArt(this.titel);
  final String titel;
}

/// The cup on the photo. Middle in parts of width and height, radius in parts
/// of the width; [henkel] is the direction of the handle, 0 to the right,
/// clockwise.
class Tasse {
  const Tasse(this.x, this.y, this.r, this.henkel);
  final double x;
  final double y;
  final double r;
  final double henkel;

  Tasse mit({double? x, double? y, double? r, double? henkel}) => Tasse(
      (x ?? this.x).clamp(0.0, 1.0),
      (y ?? this.y).clamp(0.0, 1.0),
      (r ?? this.r).clamp(.12, .9),
      henkel ?? this.henkel);
}

/// Depth in the cup is time, from the rim down to the bottom.
enum TassenHoehe {
  rand('am Rand', 'Das ist bald.'),
  wand('an der Seite', 'Das hat noch etwas Zeit.'),
  boden('am Boden', 'Das liegt noch in der Ferne.'),
  ausserhalb('neben der Tasse', '');

  const TassenHoehe(this.wo, this.wann);
  final String wo;
  final String wann;
}

class TassenMarke {
  const TassenMarke(this.form, this.x, this.y, {this.deutlich = false});
  final TassenForm form;

  /// Place on the photo in parts of width and height.
  final double x;
  final double y;

  /// Large or very clear signs count more.
  final bool deutlich;

  TassenMarke mit({double? x, double? y, bool? deutlich}) => TassenMarke(
      form, (x ?? this.x).clamp(0.0, 1.0), (y ?? this.y).clamp(0.0, 1.0),
      deutlich: deutlich ?? this.deutlich);

  /// [seiten] is height divided by width of the photo.
  double _abstand(Tasse t, double seiten) {
    final dx = x - t.x, dy = (y - t.y) * seiten;
    return math.sqrt(dx * dx + dy * dy) / t.r;
  }

  TassenHoehe hoehe(Tasse t, double seiten) {
    final d = _abstand(t, seiten);
    if (d < .4) return TassenHoehe.boden;
    if (d < .75) return TassenHoehe.wand;
    return d <= 1.08 ? TassenHoehe.rand : TassenHoehe.ausserhalb;
  }

  /// The handle stands for the person who asks and for home.
  bool amHenkel(Tasse t, double seiten) {
    if (_abstand(t, seiten) < .25) return false;
    var w = math.atan2((y - t.y) * seiten, x - t.x) - t.henkel;
    w = math.atan2(math.sin(w), math.cos(w));
    return w.abs() < math.pi / 4;
  }
}

/// One sentence or two about a single mark.
class TassenSatz {
  const TassenSatz(this.marke, this.wo, this.text);
  final TassenMarke marke;
  final String wo;
  final String text;
}

class TassenDeutung {
  const TassenDeutung(this.saetze, this.ganzes, this.heisst, this.heute);

  factory TassenDeutung.von(
      SatzArt art, List<TassenMarke> marken, Tasse tasse, double seiten) {
    final folge = [...marken];
    if (art == SatzArt.kaffeesatz) {
      // What comes first stands first.
      int zeit(TassenMarke m) => m.hoehe(tasse, seiten).index;
      folge.sort((a, b) => zeit(a) != zeit(b)
          ? zeit(a).compareTo(zeit(b))
          : (b.deutlich ? 1 : 0).compareTo(a.deutlich ? 1 : 0));
    }
    final saetze = [
      for (final m in folge)
        () {
          if (art == SatzArt.wachs) {
            return TassenSatz(
                m, m.deutlich ? 'sehr deutlich' : '', _satz(m.form));
          }
          final h = m.hoehe(tasse, seiten);
          final nah = h != TassenHoehe.ausserhalb && m.amHenkel(tasse, seiten);
          return TassenSatz(
            m,
            '${h.wo}${nah ? ', beim Henkel' : ''}'
            '${m.deutlich ? ', sehr deutlich' : ''}',
            [
              _satz(m.form),
              if (h.wann.isNotEmpty) h.wann,
              if (nah) 'Es betrifft dich selbst oder dein Zuhause.',
            ].join(' '),
          );
        }(),
    ];
    final ton = marken.fold(0, (s, m) => s + m.form.ton * (m.deutlich ? 2 : 1));
    final gut = marken.where((m) => m.form.ton > 0).length;
    final warnt = marken.where((m) => m.form.ton < 0).length;
    final wolken = marken.any((m) => m.form.name == 'Wolke');
    final ganzes = [
      marken.length == 1
          ? 'Du hast ein Zeichen gefunden.'
          : 'Du hast ${marken.length} Zeichen gefunden, $gut davon '
              'freundlich, $warnt mahnend.',
      if (ton > 1)
        'Das Freundliche überwiegt deutlich.'
      else if (ton < -1)
        'Die Warnungen überwiegen. Der alte Text rät dann zur Umsicht, nicht '
            'zur Angst.'
      else
        'Gutes und Schwieriges halten sich die Waage.',
      if (wolken && marken.length > 1)
        'Die Wolken schwächen, was neben ihnen liegt.',
    ].join(' ');
    // The clearest sign, otherwise the first one in time.
    final haupt = folge.firstWhere((m) => m.deutlich, orElse: () => folge[0]);
    return TassenDeutung(
      saetze,
      ganzes,
      switch (haupt.form.ton) {
        1 => 'Du hast „${haupt.form.name}“ gesehen, etwas Gutes. '
            'Vielleicht zeigt dir das, worauf du gerade hoffst.',
        -1 => 'Du hast „${haupt.form.name}“ gesehen, eine Mahnung. Frag dich, '
            'welche Sorge gerade in dir ist. Mehr muss es nicht sein.',
        _ => 'Du hast „${haupt.form.name}“ gesehen. Das Zeichen lässt offen, '
            'was daraus wird. Du entscheidest mit.',
      },
      switch (haupt.form.ton) {
        1 => 'Tu einen kleinen Schritt auf das zu, was du dir davon '
            'versprichst.',
        -1 => 'Sprich mit einem Menschen, dem du vertraust, über das, was dich '
            'beschäftigt.',
        _ => 'Schreib in einem Satz auf, was dir zu diesem Zeichen als Erstes '
            'einfällt.',
      },
    );
  }

  final List<TassenSatz> saetze;
  final String ganzes;
  final String heisst;
  final String heute;

  static String _satz(TassenForm f) => 'Der alte Text sagt: ${f.sinn}';
}

class TassenLesung {
  const TassenLesung({
    required this.id,
    required this.am,
    required this.art,
    required this.foto,
    required this.seiten,
    required this.tasse,
    required this.marken,
    this.frage = '',
  });

  /// Throws if the entry is damaged; shapes the app no longer knows drop out.
  factory TassenLesung.fromJson(Map<String, dynamic> m) {
    final t = [for (final n in m['tasse'] as List) (n as num).toDouble()];
    return TassenLesung(
      id: m['id'] as String,
      am: DateTime.parse(m['am'] as String).toLocal(),
      art: SatzArt.values.byName(m['art'] as String),
      foto: '${m['foto'] ?? ''}',
      seiten: (m['seiten'] as num).toDouble(),
      tasse: Tasse(t[0], t[1], t[2], t[3]),
      marken: [
        for (final e in (m['marken'] as List).cast<Map<String, dynamic>>())
          if (tassenForm('${e['form']}') case final f?)
            TassenMarke(
                f, (e['x'] as num).toDouble(), (e['y'] as num).toDouble(),
                deutlich: e['deutlich'] == true),
      ],
      frage: '${m['frage'] ?? ''}',
    );
  }

  final String id;
  final DateTime am;
  final SatzArt art;

  /// Path on this phone, empty without a photo.
  final String foto;

  /// Height divided by width of the photo.
  final double seiten;
  final Tasse tasse;
  final List<TassenMarke> marken;
  final String frage;

  TassenDeutung get deutung => TassenDeutung.von(art, marken, tasse, seiten);

  Map<String, dynamic> toJson() => {
        'id': id,
        'am': am.toUtc().toIso8601String(),
        'art': art.name,
        'foto': foto,
        'seiten': seiten,
        'tasse': [tasse.x, tasse.y, tasse.r, tasse.henkel],
        'marken': [
          for (final m in marken)
            {
              'form': m.form.name,
              'x': m.x,
              'y': m.y,
              'deutlich': m.deutlich,
            },
        ],
        'frage': frage,
      };
}

class TassenBuch {
  const TassenBuch._();

  static const schluessel = 'kaffeesatz_v1';

  /// The newest first.
  static Future<List<TassenLesung>> alle() async => savedEntries(
      await SharedPreferences.getInstance(), schluessel, TassenLesung.fromJson)
    ..sort((a, b) => b.am.compareTo(a.am));

  static Future<bool> _schreibe(List<TassenLesung> l) async =>
      (await SharedPreferences.getInstance())
          .setString(schluessel, jsonEncode([for (final x in l) x.toJson()]));

  /// Adds the reading or replaces it.
  static Future<bool> sichere(TassenLesung l) async => _schreibe([
        l,
        for (final x in await alle())
          if (x.id != l.id) x,
      ]);

  static Future<bool> loesche(String id) async => _schreibe([
        for (final x in await alle())
          if (x.id != id) x,
      ]);
}

/// What the picture help found.
class BildHilfe {
  const BildHilfe(this.marken, this.unbekannt);

  /// Reads the answer of the server. Shapes that are not in the lexicon are
  /// only named.
  factory BildHilfe.lies(String body) {
    final m = jsonDecode(body);
    final formen = m is Map ? m['formen'] : null;
    // An older server only knows stones.
    if (formen is! List) throw const BildHilfeFehler(_nochNicht);
    final marken = <TassenMarke>[];
    final unbekannt = <String>[];
    for (final e in formen.whereType<Map<String, dynamic>>()) {
      final name = '${e['name'] ?? ''}'.trim();
      final x = e['x'], y = e['y'];
      final f = tassenForm(name);
      if (f != null && x is num && y is num) {
        marken.add(TassenMarke(
            f, x.toDouble().clamp(0.0, 1.0), y.toDouble().clamp(0.0, 1.0)));
      } else if (name.isNotEmpty) {
        unbekannt.add(name);
      }
    }
    return BildHilfe(marken, unbekannt);
  }

  final List<TassenMarke> marken;
  final List<String> unbekannt;

  static const _nochNicht = 'Die Bildhilfe ist gerade noch nicht bereit. Du '
      'kannst die Formen selbst markieren.';

  static Future<BildHilfe> frage(SatzArt art, List<int> bild, String token,
      {http.Client? client}) async {
    final c = client ?? http.Client();
    try {
      final res = await c
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/crystal/identify'),
            headers: {
              'Content-Type': 'application/json',
              if (token.isNotEmpty) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode(
                {'imageBase64': base64Encode(bild), 'art': art.name}),
          )
          .timeout(const Duration(seconds: 60));
      return switch (res.statusCode) {
        200 => BildHilfe.lies(utf8.decode(res.bodyBytes)),
        429 => throw const BildHilfeFehler(
            'Das waren viele Bilder kurz nacheinander. Bitte warte eine '
            'Minute.'),
        503 => throw const BildHilfeFehler(
            'Die Bildhilfe ist gerade ausgelastet. Versuch es später noch '
            'einmal oder markiere selbst.'),
        _ => throw const BildHilfeFehler(
            'Die Bildhilfe hat nicht geantwortet. Du kannst die Formen selbst '
            'markieren.'),
      };
    } finally {
      if (client == null) c.close();
    }
  }
}

/// Carries a plain German sentence for the page.
class BildHilfeFehler implements Exception {
  const BildHilfeFehler(this.text);
  final String text;
  @override
  String toString() => text;
}
