// More places of the four world maps. The lines in karten_orte_mehr/*.dart
// are read when a map is opened for the first time.

import 'karten_bildnachweise.dart';
import 'karten_modell.dart';
import 'karten_orte_mehr/arten.dart';
import 'karten_orte_mehr/energie.dart';
import 'karten_orte_mehr/materie.dart';
import 'karten_orte_mehr/ursprung.dart';
import 'karten_orte_mehr/vorhang.dart';

const _zeilen = {
  'materie': mehrOrteMaterie,
  'energie': mehrOrteEnergie,
  'vorhang': mehrOrteVorhang,
  'ursprung': mehrOrteUrsprung,
};

final _gelesen = <String, List<KartenOrt>>{};

/// Additional places of a world, in the same form as the built-in ones.
List<KartenOrt> mehrOrte(String welt) => _gelesen[welt] ??= [
      for (final zeile in (_zeilen[welt] ?? '').split('\n'))
        if (zeile.contains('|')) mehrOrtLesen(zeile),
    ];

/// name|category|country|lat|lng|year|beginning|what|file|width|author|
/// licence|article|facts|kind
KartenOrt mehrOrtLesen(String zeile) {
  final t = zeile.split('|');
  final artikel = t[12].isEmpty ? t[0] : t[12];
  final land = t[2];
  return KartenOrt(
    name: t[0],
    badge: '',
    founded: t[6].isEmpty ? land : t[6],
    description: [
      '${t[7]}.',
      if (ortArten[t[14]] case final String art) art,
    ].join('\n\n'),
    category: t[1],
    land: land,
    lat: double.parse(t[3]),
    lng: double.parse(t[4]),
    punkte: [
      for (final p in t[13].split(';;'))
        if (p.isNotEmpty) p,
    ],
    quellen: [
      'Wikipedia: $artikel | https://de.wikipedia.org/wiki/'
          '${Uri.encodeComponent(artikel.replaceAll(' ', '_'))}',
    ],
    imageUrl: mehrBild(t[8], int.parse(t[9])),
    jahr: int.tryParse(t[5]),
    stichworte: [if (t[12].isNotEmpty) t[12]],
  );
}

/// Address of a Commons picture ("a/ab/File.jpg"), as a preview when the
/// original is wider.
String mehrBild(String datei, int breite) {
  const basis = 'https://upload.wikimedia.org/wikipedia/commons';
  return breite > 500
      ? '$basis/thumb/$datei/500px-${datei.split('/').last}'
      : '$basis/$datei';
}

/// Author and licence of the pictures above, by Commons file name.
final Map<String, KartenBildnachweis> mehrBildnachweise = {
  for (final text in _zeilen.values)
    for (final zeile in text.split('\n'))
      if (zeile.split('|') case final t when t.length > 11)
        Uri.decodeComponent(t[8].split('/').last):
            KartenBildnachweis(t[10], t[11]),
};
