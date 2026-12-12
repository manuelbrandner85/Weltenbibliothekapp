// The eight Disney chapters in reading order.

import 'dokumente.dart';
import 'dokumente_geschichte.dart';
import 'faelle.dart';
import 'faelle_zeichen.dart';
import 'modelle.dart';

const disneyKapitel = <BotschaftKapitel>[
  BotschaftKapitel(
    titel: 'Filme und versteckte Bilder',
    kurz: 'Elf Stellen, über die bis heute gestritten wird',
    foto: 'assets/images/tools/materie_bild.webp',
    faelle: filmFaelle,
  ),
  BotschaftKapitel(
    titel: 'Walt Disney und die Logen',
    kurz: 'Jugendorden, Handschuhe, drei Kreise, 666',
    foto: 'assets/images/tools/vorhang_lobby.webp',
    themen: [themaLogen],
    faelle: logenFaelle,
  ),
  BotschaftKapitel(
    titel: 'Club 33 und Zeichen in den Parks',
    kurz: 'Eine Tür, eine Kiste, eine Geste',
    foto: 'assets/images/tools/vorhang_netzwerke.webp',
    themen: [themaParks],
    faelle: parkFaelle,
  ),
  BotschaftKapitel(
    titel: 'Krieg, Regierung, Propaganda',
    kurz: 'Trickfilme im Auftrag, eine Reise, ein Streik, das FBI',
    foto: 'assets/images/tools/materie_propaganda.webp',
    themen: [themaKrieg, themaSuedamerika, themaStreik, themaFbi],
  ),
  BotschaftKapitel(
    titel: 'Kinderstars und ihre Wirkung',
    kurz: 'Was frühere Mitglieder selbst erzählen',
    foto: 'assets/images/tools/materie_beitraege.webp',
    themen: [themaKinderstars],
  ),
  BotschaftKapitel(
    titel: 'Natur und Märchen umgebaut',
    kurz: 'Gestellte Tiere und geänderte Geschichten',
    foto: 'assets/images/tools/ursprung_natur.webp',
    themen: [themaNatur, themaMaerchen],
  ),
  BotschaftKapitel(
    titel: 'Unterschwellige Botschaften',
    kurz: 'Popcorn im Kino, ein CIA-Papier, Gesichter in Wolken',
    foto: 'assets/images/tools/materie_manipulation.webp',
    themen: [themaUnterschwellig],
  ),
  BotschaftKapitel(
    titel: 'Boykotte und Klagen',
    kurz: 'Wer gegen Disney protestierte und warum',
    foto: 'assets/images/tools/materie_medien.webp',
    themen: [themaBoykott],
  ),
];

final List<BotschaftFall> alleFaelle = [
  for (final k in disneyKapitel) ...k.faelle,
];

final List<DokumentThema> alleThemen = [
  for (final k in disneyKapitel) ...k.themen,
];
