// The eight bedtime stories: old myths in the public domain, told anew and
// slowly for falling asleep.

import '../../widgets/wb/wb_ambient.dart';
import '../akten/akten_modell.dart';
import 'einschlafreisen_demeter.dart';
import 'einschlafreisen_holle.dart';
import 'einschlafreisen_insel.dart';
import 'einschlafreisen_kantele.dart';
import 'einschlafreisen_mondkind.dart';
import 'einschlafreisen_ostwind.dart';
import 'einschlafreisen_philemon.dart';
import 'einschlafreisen_urashima.dart';

class EinschlafGeschichte {
  const EinschlafGeschichte({
    required this.id,
    required this.titel,
    required this.land,
    required this.kurz,
    required this.bildText,
    required this.text,
    required this.klang,
    required this.vorlage,
  });

  final String id;
  final String titel;
  final String land;
  final String kurz;

  /// What the photo shows.
  final String bildText;
  final String text;
  final WBSound klang;

  /// The old book it is told after.
  final AktenQuelle vorlage;

  String get bild => 'energie/einschlafreisen/$id.webp';

  /// Paragraphs, read one after the other.
  List<String> get absaetze => text.trim().split('\n\n');

  /// Rough length when read calmly, pauses included.
  int get minuten => (text.length / 13 / 60 + absaetze.length * 3 / 60).round();
}

const einschlafGeschichten = [
  EinschlafGeschichte(
    id: 'mondkind',
    titel: 'Das Mondkind im Bambus',
    land: 'Japan',
    kurz: 'Ein alter Mann findet im Bambushain ein leuchtendes Kind.',
    bildText: 'Bambushain bei Nacht im Mondlicht',
    text: mondkindText,
    klang: WBSound.wald,
    vorlage: AktenQuelle(
        'Yei Theodora Ozaki, Japanese Fairy Tales, gemeinfrei',
        'https://www.gutenberg.org/ebooks/4018'),
  ),
  EinschlafGeschichte(
    id: 'urashima',
    titel: 'Urashima und die Schildkröte',
    land: 'Japan',
    kurz: 'Ein Fischer reitet zum Garten der vier Jahreszeiten im Meer.',
    bildText: 'Meeresschildkröte in klarem blauem Wasser',
    text: urashimaText,
    klang: WBSound.meer,
    vorlage: AktenQuelle(
        'Yei Theodora Ozaki, Japanese Fairy Tales, gemeinfrei',
        'https://www.gutenberg.org/ebooks/4018'),
  ),
  EinschlafGeschichte(
    id: 'philemon',
    titel: 'Philemon und Baucis',
    land: 'Phrygien, erzählt von Ovid',
    kurz: 'Zwei alte Leute öffnen Fremden die Tür und werden zu Bäumen.',
    bildText: 'Eiche und Linde nebeneinander auf einem Hügel am See',
    text: philemonText,
    klang: WBSound.feuer,
    vorlage: AktenQuelle(
        'Ovid, Metamorphosen, achtes Buch, übersetzt von Henry T. Riley, '
            'gemeinfrei',
        'https://www.gutenberg.org/ebooks/26073'),
  ),
  EinschlafGeschichte(
    id: 'ostwind',
    titel: 'Östlich der Sonne, westlich vom Mond',
    land: 'Norwegen',
    kurz: 'Vier Winde tragen ein Mädchen zu einem Schloss ohne Weg.',
    bildText: 'Verschneiter Wald im Norden in der blauen Stunde',
    text: ostwindText,
    klang: WBSound.feuer,
    vorlage: AktenQuelle(
        'George Webbe Dasent, Popular Tales from the Norse, gemeinfrei',
        'https://www.gutenberg.org/ebooks/8933'),
  ),
  EinschlafGeschichte(
    id: 'demeter',
    titel: 'Demeter und Persephone',
    land: 'Griechenland',
    kurz: 'Warum die Erde im Winter schläft und im Frühling erwacht.',
    bildText: 'Weizenfeld und Mohn im Abendlicht',
    text: demeterText,
    klang: WBSound.regen,
    vorlage: AktenQuelle(
        'Homerischer Hymnos an Demeter, übersetzt von Andrew Lang, gemeinfrei',
        'https://www.gutenberg.org/ebooks/16338'),
  ),
  EinschlafGeschichte(
    id: 'kantele',
    titel: 'Die Harfe aus Hechtknochen',
    land: 'Finnland, aus dem Kalevala',
    kurz: 'Ein alter Sänger spielt, und alle Tiere kommen und lauschen.',
    bildText: 'Stiller See im Norden mit Kiefern in heller Sommernacht',
    text: kanteleText,
    klang: WBSound.bergsee,
    vorlage: AktenQuelle(
        'Kalevala, Runen 40 und 41, übersetzt von John Martin Crawford, '
            'gemeinfrei',
        'https://www.gutenberg.org/ebooks/5186'),
  ),
  EinschlafGeschichte(
    id: 'insel',
    titel: 'Die Insel der goldenen Schlange',
    land: 'Ägypten, etwa 4000 Jahre alt',
    kurz: 'Eine Welle trägt einen Matrosen auf eine Insel, die es nicht gibt.',
    bildText: 'Einsamer Strand mit Feigenbaum bei Sonnenuntergang',
    text: inselText,
    klang: WBSound.meer,
    vorlage: AktenQuelle(
        'W. M. Flinders Petrie, Egyptian Tales, erste Reihe, gemeinfrei',
        'https://www.gutenberg.org/ebooks/7386'),
  ),
  EinschlafGeschichte(
    id: 'holle',
    titel: 'Bei Frau Holle',
    land: 'Deutschland, Brüder Grimm',
    kurz: 'Unter dem Brunnen liegt eine Wiese, auf der niemand ruft.',
    bildText: 'Alter Steinbrunnen mit Moos und frischem Schnee',
    text: holleText,
    klang: WBSound.stille,
    vorlage: AktenQuelle(
        'Kinder- und Hausmärchen der Brüder Grimm, 1857, gemeinfrei',
        'https://de.wikisource.org/wiki/Frau_Holle_(1857)'),
  ),
];
