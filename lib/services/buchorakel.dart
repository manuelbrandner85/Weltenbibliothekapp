// Book oracle (bibliomancy): a random passage from the complete books of the
// app. The words always come from the book itself, nothing is made up.

import 'dart:math';

import '../data/buecher/buch_katalog.dart';
import 'buecher_service.dart';

/// Books whose passages stand well on their own. The others (politics, travel,
/// natural history) do not suit a personal question.
const orakelBuecher = [
  'buddha_1',
  'buddha_2',
  'buddha_3',
  'bhagavadgita',
  'i_ging',
  'tagore_gitanjali',
  'nietzsche_zarathustra',
  'schopenhauer_aphorismen',
  'edda_simrock',
  'grimm_maerchen_1',
  'grimm_maerchen_2',
];

const _mindestens = 90;
const _hoechstens = 420;

/// Nothing longer is shown, even where the old text has no full stop.
const _grenze = 620;

/// Parts around the work itself.
final _beiwerk = RegExp(
    'vorwort|vorrede|vorbericht|einleitung|anmerkung|register|nachwort|'
    'verzeichni|literatur|erläuterung|inhalt',
    caseSensitive: false);

/// Passages that only hurt or cannot be understood out of their context:
/// insults of that time, suicide, and Low German tales.
final _unpassend = RegExp('[Jj]ude|[Jj]üdisch|Neger|Zigeuner|Hure|Krüppel|'
    'Weib|[Ss]elbstm[oö]rd|umbring|gehenkt|'
    r'\b(un|dat|ik|sik|nich)\b');

final _satzende =
    RegExp(r'[a-zäöüß]{3}[.!?…]["“”»«’‘\)]*\s+(?=["„“»«‚‘(A-ZÄÖÜ])');

/// Numbers of verses and notes, they disturb outside of the book.
final _fussnote = RegExp(r'\[\d+\]');
final _verszahl = RegExp(r'[ \t]+\d{1,4}(?=\n|$)');

class OrakelStelle {
  const OrakelStelle({
    required this.buchId,
    required this.kapitel,
    required this.stelle,
    required this.text,
  });

  final String buchId;

  /// Title of the chapter, may be empty.
  final String kapitel;

  /// Where it stands in the book.
  final BuchStelle stelle;
  final String text;

  Buch get buch => buchMitId(buchId)!;

  /// "Also sprach Zarathustra, Friedrich Nietzsche, Vom freien Tode".
  String get herkunft => [
        buch.titel,
        buch.autor,
        if (kapitel.isNotEmpty) kapitel,
      ].join(', ');
}

/// Start and end of a few whole sentences within [text].
(int, int) _ausschnitt(String text, Random zufall) {
  if (text.length <= _hoechstens) return (0, text.length);
  final grenzen = [
    0,
    for (final m in _satzende.allMatches(text)) m.end,
    text.length,
  ];
  final anfaenge = [
    for (var i = 0; i < grenzen.length - 1; i++)
      if (text.length - grenzen[i] >= _mindestens) i,
  ];
  final i = anfaenge[zufall.nextInt(anfaenge.length)];
  var j = i + 1;
  while (j < grenzen.length - 1 &&
      (grenzen[j] - grenzen[i] < _mindestens ||
          grenzen[j + 1] - grenzen[i] <= _hoechstens)) {
    j++;
  }
  return (grenzen[i], grenzen[j]);
}

/// A random passage, or null if the book has none that fits. [nicht] is the
/// passage shown last.
OrakelStelle? zieheStelle(BuchInhalt buch, Random zufall, {BuchStelle? nicht}) {
  // Every block that may be drawn, with its place in the chapter.
  final wahl = <(int, int, String)>[];
  for (var k = 0; k < buch.kapitel.length; k++) {
    final kapitel = buch.kapitel[k];
    if (_beiwerk.hasMatch(kapitel.titel)) continue;
    var ort = 0;
    for (final b in kapitel.bloecke) {
      // Grimm's tales end with the notes of the brothers.
      if (b.art == 'h' && _beiwerk.hasMatch(b.text)) break;
      if (b.text.length >= _mindestens &&
          const {'p', 'v', 'q'}.contains(b.art)) {
        wahl.add((k, ort, b.text));
      }
      ort += b.text.length + 1;
    }
  }
  if (wahl.isEmpty) return null;
  for (var versuch = 0; versuch < 400; versuch++) {
    final (k, ort, text) = wahl[zufall.nextInt(wahl.length)];
    final (von, bis) = _ausschnitt(text, zufall);
    final roh = text.substring(von, bis);
    final stelle = BuchStelle(k, ort + von);
    if (bis - von > _grenze ||
        stelle == nicht ||
        roh.trimRight().endsWith(':') ||
        _unpassend.hasMatch(roh)) {
      continue;
    }
    return OrakelStelle(
      buchId: buch.id,
      kapitel: buch.kapitel[k].titel,
      stelle: stelle,
      text: roh.replaceAll(_fussnote, '').replaceAll(_verszahl, '').trim(),
    );
  }
  return null;
}

class OrakelZug {
  const OrakelZug(this.stelle, {this.vomHandy = false});

  final OrakelStelle stelle;

  /// The wanted book could not be fetched, so one from the phone was taken.
  final bool vomHandy;
}

class Buchorakel {
  Buchorakel({Random? zufall}) : _zufall = zufall ?? Random();

  final Random _zufall;

  /// Draws from [buchId], or from any of [orakelBuecher] if null. [waehlt]
  /// hears which book is being opened. Throws [BuchFehler].
  Future<OrakelZug> ziehe({
    String? buchId,
    OrakelStelle? nicht,
    void Function(String buchId)? waehlt,
  }) async {
    final id = buchId ?? orakelBuecher[_zufall.nextInt(orakelBuecher.length)];
    try {
      return OrakelZug(await _aus(id, nicht, waehlt));
    } on BuchFehler {
      if (buchId != null) rethrow;
      // Without internet any book on the phone will do.
      final da = await BuecherService.instance.aufDemHandy();
      final rest = orakelBuecher
          .where((b) => b != id && da.contains(b))
          .toList()
        ..shuffle(_zufall);
      for (final b in rest) {
        try {
          return OrakelZug(await _aus(b, nicht, waehlt), vomHandy: true);
        } on BuchFehler {
          // This copy is damaged, try the next one.
        }
      }
      rethrow;
    }
  }

  Future<OrakelStelle> _aus(String id, OrakelStelle? nicht,
      void Function(String buchId)? waehlt) async {
    waehlt?.call(id);
    final inhalt = await BuecherService.instance.laden(id);
    final s = zieheStelle(inhalt, _zufall,
        nicht: nicht?.buchId == id ? nicht?.stelle : null);
    if (s == null) throw BuchFehler.nochNichtDa;
    return s;
  }
}
