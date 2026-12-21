// One view on everything a person saved: articles, places, posts, books,
// passages, notes, cases, tools and sources of all four worlds. Every store
// stays as it is; here are only the common shape and the filters.

import 'package:flutter/widgets.dart' show BuildContext;

import '../data/karten_umzug.dart';
import '../utils/suche.dart';

enum GespeichertArt {
  wissen('Wissen'),
  buch('Bücher'),
  stelle('Stellen und Notizen'),
  artikel('Artikel'),
  ort('Orte'),
  beitrag('Beiträge'),
  fall('Fälle'),
  werkzeug('Werkzeuge'),
  quelle('Quellen');

  const GespeichertArt(this.titel);
  final String titel;
}

class GespeicherterEintrag {
  const GespeicherterEintrag({
    required this.art,
    required this.titel,
    required this.oeffnen,
    required this.entfernen,
    this.welt = '',
    this.unter = '',
    this.worte = '',
    this.zeit,
    this.frage,
  });

  final GespeichertArt art;
  final String titel;

  /// Empty when the store does not say which world it was; such an entry is
  /// shown in every world, so that nothing seems to be lost.
  final String welt;
  final String unter;

  /// More words for the search only.
  final String worte;
  final DateTime? zeit;

  /// Null: there is nothing behind it, the entry is the content itself.
  final Future<void> Function(BuildContext context)? oeffnen;
  final Future<void> Function() entfernen;

  /// Asked before removing, for what cannot be brought back.
  final String? frage;
}

/// [welt], [art] null = all. The order stays.
List<GespeicherterEintrag> gespeichertFilter(
  Iterable<GespeicherterEintrag> alle, {
  String? welt,
  GespeichertArt? art,
  String suche = '',
}) =>
    [
      for (final e in alle)
        if ((welt == null || e.welt.isEmpty || e.welt == welt) &&
            (art == null || e.art == art) &&
            sucheTrifft(suche, [e.titel, e.unter, e.worte]))
          e,
    ];

/// World and kind of a favourite, from its id and its extra data.
/// 'map_<world>_<name>' is a place, older ones are 'map_<name>'.
(String, GespeichertArt) favoritEinordnen(
    String id, Map<String, dynamic>? daten,
    {required bool istArtikel}) {
  const welten = ['materie', 'energie', 'vorhang', 'ursprung'];
  var welt = '${daten?['world'] ?? ''}';
  if (!welten.contains(welt)) welt = '';
  if (id.startsWith('map_')) {
    final rest = id.substring(4);
    final teil = rest.split('_').first;
    // Places that moved to another map.
    final alt = welten.contains(teil)
        ? rest.replaceFirst('_', '|')
        : 'materie|$rest';
    if (kartenUmzug[alt] case final neu?) {
      return (neu.split('|').first, GespeichertArt.ort);
    }
    return (
      welt.isNotEmpty ? welt : (welten.contains(teil) ? teil : 'materie'),
      GespeichertArt.ort,
    );
  }
  if (id.startsWith('spirit_tool_'))
    return ('energie', GespeichertArt.werkzeug);
  if (id.startsWith('kb_source_')) return ('materie', GespeichertArt.quelle);
  return (welt, istArtikel ? GespeichertArt.artikel : GespeichertArt.quelle);
}
