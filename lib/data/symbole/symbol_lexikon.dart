// Symbol-Lexikon: all groups, look-up by id, search and symbol of the day.

import 'package:flutter/material.dart' show IconData, Icons;

import 'aegypten.dart';
import 'afrika.dart';
import 'alchemie.dart';
import 'alltag.dart';
import 'amerika.dart';
import 'antike.dart';
import 'buddhismus.dart';
import 'china.dart';
import 'christentum.dart';
import 'dienste.dart';
import 'extrem.dart';
import 'farben.dart';
import 'freimaurer.dart';
import 'geld.dart';
import 'geometrie.dart';
import 'hand.dart';
import 'hinduismus.dart';
import 'islam.dart';
import 'japan.dart';
import 'judentum.dart';
import 'kelten.dart';
import 'marken.dart';
import 'orden.dart';
import 'planeten.dart';
import 'runen.dart';
import 'schutz.dart';
import 'siegel.dart';
import 'symbol_modell.dart';
import 'tiere.dart';
import 'verschwoerung.dart';
import 'wappen.dart';
import 'zahlen.dart';
import 'zinken.dart';

export 'symbol_modell.dart';

class SymbolGruppe {
  const SymbolGruppe(
    this.id,
    this.name,
    this.symbole, {
    required this.icon,
    this.asset = '',
    this.zeichen = '',
  });

  final String id;
  final String name;
  final List<Symbolzeichen> symbole;
  final IconData icon;

  /// Picture of the group, as in [Symbolzeichen.asset].
  final String asset;
  final String zeichen;
}

const symbolGruppen = <SymbolGruppe>[
  SymbolGruppe(
    'freimaurer',
    'Freimaurerei',
    symboleFreimaurer,
    icon: Icons.architecture,
    asset: 'assets/images/icons3d/square_compasses.webp',
  ),
  SymbolGruppe(
    'alchemie',
    'Alchemie und Elemente',
    symboleAlchemie,
    icon: Icons.science,
    asset: 'assets/images/icons3d/cab_flask.webp',
  ),
  SymbolGruppe(
    'planeten',
    'Planeten und Sternzeichen',
    symbolePlaneten,
    icon: Icons.public,
    asset: 'assets/images/icons3d/saturn.webp',
  ),
  SymbolGruppe(
    'geometrie',
    'Heilige Geometrie',
    symboleGeometrie,
    icon: Icons.hexagon_outlined,
    asset: 'assets/images/icons3d/hexagram.webp',
  ),
  SymbolGruppe(
    'aegypten',
    'Ägypten',
    symboleAegypten,
    icon: Icons.visibility_outlined,
    asset: 'assets/images/icons3d/ankh.webp',
  ),
  SymbolGruppe(
    'antike',
    'Griechenland und Rom',
    symboleAntike,
    icon: Icons.account_balance_outlined,
    asset: 'assets/images/icons3d/temple.webp',
  ),
  SymbolGruppe(
    'kelten',
    'Kelten',
    symboleKelten,
    icon: Icons.all_inclusive,
    asset: 'assets/images/icons3d/triquetra_up.webp',
  ),
  SymbolGruppe(
    'runen',
    'Nordische Zeichen und Runen',
    symboleRunen,
    icon: Icons.history_edu,
    asset: 'assets/images/icons3d/futhark_fehu.webp',
  ),
  SymbolGruppe(
    'christentum',
    'Christentum',
    symboleChristentum,
    icon: Icons.church,
    asset: 'assets/images/icons3d/cross.webp',
  ),
  SymbolGruppe(
    'judentum',
    'Judentum und Kabbala',
    symboleJudentum,
    icon: Icons.star_border,
    asset: 'assets/images/icons3d/cab_menorah.webp',
  ),
  SymbolGruppe(
    'islam',
    'Islam und Persien',
    symboleIslam,
    icon: Icons.dark_mode_outlined,
    asset: 'assets/images/icons3d/crescent_star.webp',
  ),
  SymbolGruppe(
    'hinduismus',
    'Hinduismus und Indien',
    symboleHinduismus,
    icon: Icons.self_improvement,
    asset: 'assets/images/icons3d/om.webp',
  ),
  SymbolGruppe(
    'buddhismus',
    'Buddhismus',
    symboleBuddhismus,
    icon: Icons.spa,
    asset: 'assets/images/icons3d/dharma_wheel.webp',
  ),
  SymbolGruppe(
    'china',
    'China und Taoismus',
    symboleChina,
    icon: Icons.brightness_4_rounded,
    asset: 'assets/images/icons3d/yin_yang.webp',
  ),
  SymbolGruppe(
    'japan',
    'Japan',
    symboleJapan,
    icon: Icons.temple_buddhist,
    zeichen: '⛩',
  ),
  SymbolGruppe(
    'afrika',
    'Afrika und Adinkra',
    symboleAfrika,
    icon: Icons.landscape,
    asset: 'assets/images/icons3d/drum.webp',
  ),
  SymbolGruppe(
    'amerika',
    'Amerika',
    symboleAmerika,
    icon: Icons.nature_people,
    asset: 'assets/images/icons3d/cab_crow_feather.webp',
  ),
  SymbolGruppe(
    'orden',
    'Orden und Ritter',
    symboleOrden,
    icon: Icons.shield_outlined,
    asset: 'assets/images/icons3d/swords.webp',
  ),
  SymbolGruppe(
    'wappen',
    'Wappen und Staaten',
    symboleWappen,
    icon: Icons.flag_outlined,
    asset: 'assets/images/icons3d/cab_eagle.webp',
  ),
  SymbolGruppe(
    'geld',
    'Geld und Banknoten',
    symboleGeld,
    icon: Icons.payments,
    asset: 'assets/images/icons3d/coin.webp',
  ),
  SymbolGruppe(
    'marken',
    'Firmenlogos und Marken',
    symboleMarken,
    icon: Icons.business_outlined,
    asset: 'assets/images/icons3d/cab_megaphone.webp',
  ),
  SymbolGruppe(
    'dienste',
    'Geheimdienste und Militär',
    symboleDienste,
    icon: Icons.military_tech,
    asset: 'assets/images/icons3d/cab_medal_gold.webp',
  ),
  SymbolGruppe(
    'extrem',
    'Politische und verbotene Zeichen',
    symboleExtrem,
    icon: Icons.gavel,
  ),
  SymbolGruppe(
    'schutz',
    'Schutz- und Zauberzeichen',
    symboleSchutz,
    icon: Icons.auto_fix_high,
    asset: 'assets/images/icons3d/cab_hamsa.webp',
  ),
  SymbolGruppe(
    'siegel',
    'Magische Siegel und Teufelszeichen',
    symboleSiegel,
    icon: Icons.blur_circular_rounded,
    asset: 'assets/images/icons3d/pentagram.webp',
  ),
  SymbolGruppe(
    'tiere',
    'Tiere als Symbole',
    symboleTiere,
    icon: Icons.pets,
    asset: 'assets/images/icons3d/cab_owl.webp',
  ),
  SymbolGruppe(
    'zahlen',
    'Zahlen',
    symboleZahlen,
    icon: Icons.tag,
    asset: 'assets/images/icons3d/numbers.webp',
  ),
  SymbolGruppe(
    'farben',
    'Farben',
    symboleFarben,
    icon: Icons.palette_outlined,
    asset: 'assets/images/icons3d/cab_palette.webp',
  ),
  SymbolGruppe(
    'hand',
    'Handzeichen und Gesten',
    symboleHand,
    icon: Icons.front_hand_outlined,
    zeichen: '✋',
  ),
  SymbolGruppe(
    'alltag',
    'Alltag, Warnung und Liebe',
    symboleAlltag,
    icon: Icons.category_outlined,
    asset: 'assets/images/icons3d/heart.webp',
  ),
  SymbolGruppe(
    'zinken',
    'Zinken und Geheimzeichen',
    symboleZinken,
    icon: Icons.gesture,
    asset: 'assets/images/icons3d/scroll.webp',
  ),
  SymbolGruppe(
    'verschwoerung',
    'Verschwörungserzählungen',
    symboleVerschwoerung,
    icon: Icons.visibility_off_outlined,
    asset: 'assets/images/icons3d/cab_ufo.webp',
  ),
];

final List<Symbolzeichen> alleSymbole = List.unmodifiable([
  for (final g in symbolGruppen) ...g.symbole,
]);

final Map<String, Symbolzeichen> _nachId = {
  for (final s in alleSymbole) s.id: s
};

Symbolzeichen? symbolNachId(String id) => _nachId[id];

SymbolGruppe? symbolGruppe(String id) {
  for (final g in symbolGruppen) {
    if (g.id == id) return g;
  }
  return null;
}

/// Lower case, without umlauts and signs, so "Ägypten" is found by "aegypten".
String symbolNorm(String s) => s
    .toLowerCase()
    .replaceAll('ä', 'ae')
    .replaceAll('ö', 'oe')
    .replaceAll('ü', 'ue')
    .replaceAll('ß', 'ss')
    .replaceAll(RegExp('[áàâ]'), 'a')
    .replaceAll(RegExp('[éèê]'), 'e')
    .replaceAll(RegExp('[íìî]'), 'i')
    .replaceAll(RegExp('[óòôō]'), 'o')
    .replaceAll(RegExp('[úùûū]'), 'u')
    .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
    .trim();

class _Eintrag {
  _Eintrag(this.symbol)
      : name = symbolNorm(symbol.name),
        namen = symbolNorm('${symbol.name} ${symbol.weitere.join(' ')}'),
        worte = symbolNorm('${symbol.such.join(' ')} '
            '${symbolGruppe(symbol.gruppe)?.name ?? ''} '
            '${symbol.kultur.label}'),
        text = symbolNorm('${symbol.herkunft} ${symbol.bedeutung} '
            '${symbol.heute} ${symbol.wo} ${symbol.erzaehlt} '
            '${symbol.bekannt}');

  final Symbolzeichen symbol;
  final String name;
  final String namen;
  final String worte;
  final String text;

  /// 0 is the best hit, null is none.
  int? rang(String q, List<String> words) {
    if (name == q) return 0;
    if (name.startsWith(q)) return 1;
    if (namen.contains(q)) return 2;
    if (worte.contains(q)) return 3;
    if (words.every((w) => namen.contains(w) || worte.contains(w))) return 4;
    // Short words sit inside many others, so only whole ones count in texts.
    final voll = ' $text ';
    if (words.every((w) =>
        namen.contains(w) ||
        worte.contains(w) ||
        (w.length < 5 ? voll.contains(' $w ') : voll.contains(' $w')))) {
      return 5;
    }
    return null;
  }
}

final List<_Eintrag> _index = [for (final s in alleSymbole) _Eintrag(s)];

/// Best hits first. A single sign such as "☯" finds its symbol as well.
List<Symbolzeichen> sucheSymbole(String eingabe,
    {List<Symbolzeichen> weitere = const []}) {
  final roh = eingabe.trim();
  if (roh.isEmpty) return const [];
  final zeichen = roh.replaceAll('\uFE0F', '');
  final genau = [
    for (final s in alleSymbole)
      if (s.zeichen.isNotEmpty && s.zeichen == zeichen) s,
  ];
  final q = symbolNorm(roh);
  if (q.length < 2) return genau;
  final words = q.split(' ');
  final hits = <int, List<Symbolzeichen>>{};
  for (final e in [..._index, for (final s in weitere) _Eintrag(s)]) {
    final r = e.rang(q, words);
    if (r != null) (hits[r] ??= []).add(e.symbol);
  }
  return {
    ...genau,
    for (var r = 0; r <= 5; r++) ...?hits[r],
  }.toList();
}

/// The same symbol for everybody on one day; signs without a picture are
/// never drawn.
Symbolzeichen symbolDesTages(DateTime tag) {
  final wahl = [
    for (final s in alleSymbole)
      if (!s.ohneBild &&
          !s.rechtshinweis &&
          s.gruppe != 'extrem' &&
          s.gruppe != 'marken')
        s,
  ];
  final n = DateTime.utc(tag.year, tag.month, tag.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  // 7919 is prime, so every symbol gets its turn before one comes again.
  return wahl[n * 7919 % wahl.length];
}
