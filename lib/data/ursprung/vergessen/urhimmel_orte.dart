// Five old places whose sky is worth looking at, with what is proven about
// their alignment and what is only claimed.

import '../../../services/original_werk.dart';
import 'fund.dart';

/// Where the sun stands when a moment is opened.
enum UrSonne {
  keine,
  sommerAufgang,
  sommerUntergang,
  winterAufgang,
  winterUntergang,
}

/// How certain a statement is.
enum UrStand { belegt, umstritten, widerlegt }

/// A moment worth seeing: year, view and why.
class UrAugenblick {
  const UrAugenblick({
    required this.titel,
    required this.text,
    required this.jahr,
    required this.stand,
    this.sternzeit = 0,
    this.sonne = UrSonne.keine,
    this.kuppel = false,
    this.blick = 180,
  });

  final String titel;
  final String text;

  /// Astronomical count: 0 is 1 v. Chr.
  final int jahr;
  final UrStand stand;

  /// Turn of the sky in degrees, when no sun sets it.
  final double sternzeit;
  final UrSonne sonne;

  /// Whole sky instead of the view to the horizon.
  final bool kuppel;

  /// Compass direction in the middle of the view.
  final double blick;
}

class UrOrt {
  const UrOrt({
    required this.id,
    required this.name,
    required this.land,
    required this.breite,
    required this.jahr,
    required this.satz,
    required this.augenblicke,
    required this.quellen,
    this.originale = const [],
  });

  final String id;
  final String name;
  final String land;
  final double breite;

  /// Year in which the place was used, astronomical count.
  final int jahr;
  final String satz;
  final List<UrAugenblick> augenblicke;
  final List<FundQuelle> quellen;
  final List<OriginalWerk> originale;
}

const urOrte = <UrOrt>[
  UrOrt(
    id: 'stonehenge',
    name: 'Stonehenge',
    land: 'England',
    breite: 51.179,
    jahr: -2499,
    satz: 'Die Anlage zeigt auf den Sonnenaufgang im Hochsommer und, in der '
        'Gegenrichtung, auf den Sonnenuntergang im Mittwinter.',
    augenblicke: [
      UrAugenblick(
        titel: 'Sonnenaufgang im Hochsommer',
        text: 'Die Sonne steigt nahe dem Fersenstein auf, und ihre ersten '
            'Strahlen fallen in die Mitte der Anlage. Dass die Achse so liegt, '
            'beschrieb William Stukeley schon 1720.',
        jahr: -2499,
        stand: UrStand.belegt,
        sonne: UrSonne.sommerAufgang,
        blick: 48,
      ),
      UrAugenblick(
        titel: 'Sonnenuntergang im Mittwinter',
        text: 'Genau gegenüber. Funde deuten darauf hin, dass die Menschen '
            'vor allem im Winter kamen. Später hielt der Ausgräber Mike Parker '
            'Pearson auch Feiern im Sommer für möglich.',
        jahr: -2499,
        stand: UrStand.belegt,
        sonne: UrSonne.winterUntergang,
        blick: 231,
      ),
      UrAugenblick(
        titel: 'Ein Rechner aus der Steinzeit?',
        text: 'Gerald Hawkins fand 1963 mit einem Computer Dutzende '
            'Peilungen. Der Archäologe Richard Atkinson hielt dagegen: Bei 165 '
            'Messpunkten sind so viele Treffer etwa so wahrscheinlich wie ein '
            'Münzwurf, und manche Punkte waren wohl natürliche Mulden.',
        jahr: -2499,
        stand: UrStand.umstritten,
        sternzeit: 100,
        kuppel: true,
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Lockyer: Stonehenge, 1906',
        herkunft: 'Internet Archive, gemeinfrei',
        url: 'https://archive.org/details/stonehengeotherb00lockuoft',
        manifest:
            'https://iiif.archive.org/iiif/3/stonehengeotherb00lockuoft/manifest.json',
        satz: 'Das erste große Buch über Stonehenge und die Gestirne. Seine '
            'Datierung auf 1680 v. Chr. gilt als falsch, weil er einen '
            'modernen Messpunkt anpeilte.',
      ),
    ],
    quellen: [
      FundQuelle('Wikipedia: Archaeoastronomy and Stonehenge',
          'https://en.wikipedia.org/wiki/Archaeoastronomy_and_Stonehenge'),
    ],
  ),
  UrOrt(
    id: 'gizeh',
    name: 'Gizeh',
    land: 'Ägypten',
    breite: 29.979,
    jahr: -2559,
    satz: 'Die Seiten der großen Pyramide weichen im Mittel nur drei '
        'Bogenminuten und 38 Bogensekunden von den Himmelsrichtungen ab.',
    augenblicke: [
      UrAugenblick(
        titel: 'Thuban am Pol',
        text: 'Unser Polarstern stand damals weit vom Pol entfernt. Am '
            'nächsten war ihm Thuban im Drachen. Wie die Baumeister Norden '
            'fanden, ist offen: Vorgeschlagen sind Sternpeilungen und ein '
            'Schattenstab.',
        jahr: -2559,
        stand: UrStand.belegt,
        sternzeit: 190,
        blick: 0,
      ),
      UrAugenblick(
        titel: 'Zwei Sterne übereinander',
        text: 'Stehen Kochab und Mizar genau übereinander, liegt Norden '
            'senkrecht darunter. Diese Methode ist ein Vorschlag. Die '
            'Sterne wandern weiter, darum passt sie nur für einige Jahrzehnte.',
        jahr: -2466,
        stand: UrStand.umstritten,
        sternzeit: 128,
        blick: 0,
      ),
      UrAugenblick(
        titel: 'Orions Gürtel als Bauplan?',
        text: 'Robert Bauval sieht in den drei Pyramiden den Gürtel des '
            'Orion um 10.500 v. Chr. Zwei Astronomen prüften das: Der Gürtel '
            'stand damals 47 bis 50 Grad schräg, die Pyramiden liegen bei 38 '
            'Grad. Die Rechnung in dieser App ergibt 50 Grad. Auch der Knick '
            'in der Reihe zeigt in die falsche Richtung.',
        jahr: -10499,
        stand: UrStand.widerlegt,
        sternzeit: 272,
        blick: 180,
      ),
    ],
    originale: [
      OriginalWerk(
        titel: 'Lockyer: The Dawn of Astronomy, 1894',
        herkunft: 'Internet Archive, gemeinfrei',
        url: 'https://archive.org/details/dawnofastronomys00lockuoft',
        manifest:
            'https://iiif.archive.org/iiif/3/dawnofastronomys00lockuoft/manifest.json',
        satz: 'Das erste Buch, das ägyptische Tempel nach Sternen vermisst.',
      ),
    ],
    quellen: [
      FundQuelle('Wikipedia: Great Pyramid of Giza',
          'https://en.wikipedia.org/wiki/Great_Pyramid_of_Giza'),
      FundQuelle('Wikipedia: Orion correlation theory',
          'https://en.wikipedia.org/wiki/Orion_correlation_theory'),
    ],
  ),
  UrOrt(
    id: 'goseck',
    name: 'Goseck',
    land: 'Deutschland',
    breite: 51.2,
    jahr: -4899,
    satz: 'Ein Kreisgraben von 75 Metern mit zwei Ringen aus Holzpfählen, '
        'gebaut um 4900 v. Chr. Zwei Tore zeigen auf die Wintersonne.',
    augenblicke: [
      UrAugenblick(
        titel: 'Aufgang zur Wintersonnenwende',
        text: 'Durch das südöstliche Tor fällt am kürzesten Tag der erste '
            'Sonnenstrahl.',
        jahr: -4899,
        stand: UrStand.belegt,
        sonne: UrSonne.winterAufgang,
        blick: 129,
      ),
      UrAugenblick(
        titel: 'Untergang zur Wintersonnenwende',
        text: 'Durch das südwestliche Tor geht sie am selben Tag unter. Viele '
            'Kreisgräben an Elbe und Donau liegen ähnlich.',
        jahr: -4899,
        stand: UrStand.belegt,
        sonne: UrSonne.winterUntergang,
        blick: 231,
      ),
      UrAugenblick(
        titel: 'Die älteste Sternwarte?',
        text: 'So wird Goseck oft genannt. Sicher nachweisbar sind nur die '
            'Richtungen zu den Sonnenwenden. Peilungen zu Sternen sind nicht '
            'belegt.',
        jahr: -4899,
        stand: UrStand.umstritten,
        sternzeit: 60,
        kuppel: true,
      ),
    ],
    quellen: [
      FundQuelle('Wikipedia: Goseck Circle',
          'https://en.wikipedia.org/wiki/Goseck_Circle'),
    ],
  ),
  UrOrt(
    id: 'nabta_playa',
    name: 'Nabta Playa',
    land: 'Ägypten, Nubische Wüste',
    breite: 22.51,
    jahr: -4799,
    satz: 'Wo heute Wüste ist, lag ein See. Hirten setzten hier im fünften '
        'Jahrtausend v. Chr. Steinreihen und einen kleinen Steinkreis.',
    augenblicke: [
      UrAugenblick(
        titel: 'Sonnenaufgang im Hochsommer',
        text: 'Ein Durchlass des Steinkreises zeigt ungefähr dorthin. Für '
            'einen genauen Kalender sind die Lücken zu breit und der Kreis zu '
            'klein.',
        jahr: -4799,
        stand: UrStand.belegt,
        sonne: UrSonne.sommerAufgang,
        blick: 63,
      ),
      UrAugenblick(
        titel: 'Steinreihe zum Sirius?',
        text: 'Die Ausgräber deuteten eine Steinreihe als Linie zum Aufgang '
            'des Sirius um 4820 v. Chr. Andere rechneten nach und kamen auf '
            'etwa 6000 v. Chr. Die Ausgräber nennen das rund 1500 Jahre zu '
            'früh. Eine Übersicht für die UNESCO nennt die Peilungen zu '
            'Sonne und Sternen Vermutungen.',
        jahr: -4819,
        stand: UrStand.umstritten,
        sternzeit: 311.5,
        blick: 123,
      ),
    ],
    quellen: [
      FundQuelle('Wikipedia: Nabta Playa',
          'https://en.wikipedia.org/wiki/Nabta_Playa'),
    ],
  ),
  UrOrt(
    id: 'goebekli_tepe',
    name: 'Göbekli Tepe',
    land: 'Türkei',
    breite: 37.223,
    jahr: -9499,
    satz: 'Kreise aus Pfeilern mit Tierbildern, die ältesten gebaut ab '
        '9500 v. Chr. Ob sie zum Himmel offen waren, ist nicht sicher.',
    augenblicke: [
      UrAugenblick(
        titel: 'Der Himmel der ersten Bauleute',
        text: 'Kein heller Stern stand am Pol. Die Wega kreiste in etwa 16 '
            'Grad Abstand um ihn und ging nie unter. Sirius kam rechnerisch '
            'gar nicht über den Horizont.',
        jahr: -9499,
        stand: UrStand.belegt,
        sternzeit: 300,
        kuppel: true,
      ),
      UrAugenblick(
        titel: 'Der Geierstein als Datum?',
        text: 'Martin Sweatman und Dimitrios Tsikritsis lesen die Tiere auf '
            'Pfeiler 43 als Sternbilder und als Datum eines Kometeneinschlags '
            'um 10.950 v. Chr. Das Grabungsteam widerspricht: Das Datum liege '
            '700 bis 1000 Jahre vor dem ältesten Messwert der Anlage, die '
            'Auswahl der Bilder sei willkürlich, und die Räume hatten '
            'vermutlich ein Dach.',
        jahr: -10949,
        stand: UrStand.umstritten,
        sternzeit: 90,
        blick: 180,
      ),
    ],
    quellen: [
      FundQuelle(
          'Notroff und andere 2017: More than a vulture, mit Antwort von '
              'Sweatman und Tsikritsis',
          'https://zenodo.org/records/581724'),
      FundQuelle('Wikipedia: Göbekli Tepe',
          'https://en.wikipedia.org/wiki/G%C3%B6bekli_Tepe'),
    ],
  ),
];

/// Sources of the calculation itself.
const urHimmelQuellen = [
  FundQuelle('Vondrák, Capitaine, Wallace 2011: Langzeitpräzession',
      'https://doi.org/10.1051/0004-6361/201117274'),
  FundQuelle('Yale Bright Star Catalogue, 5. Ausgabe',
      'https://en.wikipedia.org/wiki/Bright_Star_Catalogue'),
  FundQuelle('Wikipedia: Axial precession',
      'https://en.wikipedia.org/wiki/Axial_precession'),
];

/// German names of bright stars and of the old pole stars, by number.
const urSternNamen = <int, String>{
  424: 'Polarstern',
  5291: 'Thuban',
  5563: 'Kochab',
  5054: 'Mizar',
  7001: 'Wega',
  7924: 'Deneb',
  7557: 'Atair',
  2491: 'Sirius',
  2061: 'Beteigeuze',
  1713: 'Rigel',
  1457: 'Aldebaran',
  5340: 'Arktur',
  5056: 'Spica',
  6134: 'Antares',
  3982: 'Regulus',
  1708: 'Kapella',
  2326: 'Canopus',
  2990: 'Pollux',
  2943: 'Prokyon',
  472: 'Achernar',
  8728: 'Fomalhaut',
  1165: 'Plejaden',
};

/// German names of the larger figures, by their short name.
const urBildNamen = <String, String>{
  'And': 'Andromeda',
  'Aqr': 'Wassermann',
  'Aql': 'Adler',
  'Ari': 'Widder',
  'Aur': 'Fuhrmann',
  'Boo': 'Bootes',
  'Cnc': 'Krebs',
  'CMa': 'Großer Hund',
  'Cap': 'Steinbock',
  'Cas': 'Kassiopeia',
  'Cen': 'Zentaur',
  'Cep': 'Kepheus',
  'Cet': 'Walfisch',
  'CrB': 'Nördliche Krone',
  'Cru': 'Kreuz des Südens',
  'Cyg': 'Schwan',
  'Dra': 'Drache',
  'Eri': 'Eridanus',
  'Gem': 'Zwillinge',
  'Her': 'Herkules',
  'Hya': 'Wasserschlange',
  'Leo': 'Löwe',
  'Lep': 'Hase',
  'Lib': 'Waage',
  'Lup': 'Wolf',
  'Lyr': 'Leier',
  'Oph': 'Schlangenträger',
  'Ori': 'Orion',
  'Peg': 'Pegasus',
  'Per': 'Perseus',
  'Psc': 'Fische',
  'Sgr': 'Schütze',
  'Sco': 'Skorpion',
  'Tau': 'Stier',
  'UMa': 'Großer Bär',
  'UMi': 'Kleiner Bär',
  'Vir': 'Jungfrau',
  'Vel': 'Segel',
};
