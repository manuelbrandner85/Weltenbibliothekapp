// The eight festivals of the year. Four follow the sun and are calculated,
// four lie on an old calendar day halfway between.

import 'akten/akten_modell.dart';

class Jahresfest {
  const Jahresfest({
    required this.id,
    required this.name,
    required this.weitere,
    required this.kurz,
    required this.grad,
    required this.herkunft,
    required this.brauch,
    required this.heute,
    required this.uebung,
    required this.frage,
    required this.quellen,
    required this.bild,
    this.monat,
    this.tag,
  });

  final String id;
  final String name;
  final String weitere;
  final String kurz;

  /// Longitude of the sun: the exact moment, or the middle between two.
  final int grad;

  /// Calendar day for the four festivals that do not follow the sun.
  final int? monat;
  final int? tag;

  final String herkunft;
  final String brauch;
  final String heute;
  final String uebung;
  final String frage;
  final List<AktenQuelle> quellen;
  final AktenBild bild;

  bool get sonnenfest => tag == null;
}

const _rad = AktenQuelle('Wikipedia (englisch): Wheel of the Year',
    'https://en.wikipedia.org/wiki/Wheel_of_the_Year');

const jahreskreisGeschichte =
    'Die acht Feste sind unterschiedlich alt und kommen aus verschiedenen '
    'Gegenden. Vier hängen an der Sonne: die beiden Sonnenwenden und die beiden '
    'Tagundnachtgleichen. Die anderen vier kennen wir aus irischen '
    'Handschriften des Mittelalters: Imbolg, Beltane, Lughnasadh und Samhain.\n\n'
    'Dass alle acht zusammen einen Kreis bilden, ist eine Idee des 20. '
    'Jahrhunderts. Verbreitet haben sie zwei Gruppen in England: die Wicca um '
    'Gerald Gardner und die Druiden um Ross Nichols. Namen wie Ostara, Litha '
    'und Mabon schlug Aidan Kelly in den 1970er Jahren für die Sonnenfeste vor. '
    'Für ein gemeinsames Achterfest der Kelten oder Germanen gibt es keine alte '
    'Quelle. Schön feiern lässt es sich trotzdem.';

const jahreskreisQuellen = [_rad];

const jahresfeste = [
  Jahresfest(
    id: 'imbolg',
    name: 'Imbolg und Lichtmess',
    weitere: 'Tag der heiligen Brigid, Mariä Lichtmess am 2. Februar',
    kurz: 'Das Licht kommt merklich zurück.',
    grad: 315,
    monat: 2,
    tag: 1,
    herkunft:
        'In Irland beginnt mit dem 1. Februar der Frühling. Der andere Name, '
        'Oimelc, erinnert daran, dass die Schafe jetzt wieder Milch geben. Für '
        'die Zeit vor dem Christentum ist das Fest nur aus Irland bekannt. '
        'Lichtmess am 2. Februar ist ein eigenes, christliches Fest. Es wird '
        'vierzig Tage nach Weihnachten gefeiert und kam aus Jerusalem.',
    brauch:
        'In Irland flicht man aus Binsen oder Stroh Brigidkreuze und hängt sie '
        'unter das Dach, damit sie Haus und Menschen behüten. Schriftlich '
        'erwähnt sind sie seit dem 17. Jahrhundert. Bei uns werden an '
        'Lichtmess Kerzen geweiht. Für Knechte und Mägde endete an diesem Tag '
        'das Arbeitsjahr, sie bekamen ihren Lohn und konnten den Hof wechseln.',
    heute:
        'In Irland ist rund um den Brigidtag seit 2023 ein gesetzlicher '
        'Feiertag. In Sachsen und im Erzgebirge löschen manche Orte an Lichtmess '
        'die Weihnachtslichter und essen noch einmal festlich zusammen.',
    uebung:
        'Geh am späten Nachmittag hinaus und merk dir, wann es dunkel wird. '
        'Vergleiche es mit Weihnachten. Der Tag ist schon spürbar länger.',
    frage: 'Was beginnt sich bei dir gerade leise zu regen?',
    quellen: [
      AktenQuelle(
          'Wikipedia: Imbolg', 'https://de.wikipedia.org/wiki/Imbolg'),
      AktenQuelle('Wikipedia: Darstellung des Herrn',
          'https://de.wikipedia.org/wiki/Darstellung_des_Herrn'),
      AktenQuelle('Wikipedia (englisch): Brigid’s cross',
          'https://en.wikipedia.org/wiki/Brigid%27s_cross'),
    ],
    bild: _bImbolg,
  ),
  Jahresfest(
    id: 'fruehling',
    name: 'Frühlings-Tagundnachtgleiche',
    weitere: 'Ostara, Frühlingsanfang',
    kurz: 'Tag und Nacht sind fast gleich lang.',
    grad: 0,
    herkunft:
        'An diesem Tag steht die Sonne genau über dem Äquator und geht fast '
        'überall auf der Erde im Osten auf und im Westen unter. Danach richtet '
        'sich auch Ostern: Es fällt auf den ersten Sonntag nach dem ersten '
        'Frühlingsvollmond.\n\n'
        'Den Namen Ostara hat Jacob Grimm im 19. Jahrhundert erschlossen. Er '
        'stützte sich auf den Mönch Beda, der im 8. Jahrhundert eine Göttin '
        'Eostrae erwähnt. Ob es eine germanische Göttin Ostara gab, bezweifeln '
        'die meisten Fachleute heute.',
    brauch:
        'Ein altes gemeinsames Fest zu diesem Tag ist bei uns nicht '
        'überliefert. Die bekannten Frühlingsbräuche gehören zu Fastnacht und '
        'Ostern. An der Pyramide von Chichén Itzá in Mexiko wirft die Treppe um '
        'diese Tage herum einen Schatten, der aussieht wie eine Schlange, die '
        'herabkriecht. Tausende Menschen kommen, um das zu sehen.',
    heute:
        'In Iran und vielen Nachbarländern ist es der Neujahrstag: Nouruz. Wer '
        'heute Ostara feiert, sät oft etwas aus oder färbt Eier.',
    uebung:
        'Säe Kresse oder ein anderes schnelles Kraut in eine Schale und stell '
        'sie ans Fenster. Schreib dazu, was in den nächsten drei Monaten '
        'wachsen soll.',
    frage: 'Wo in deinem Leben fehlt gerade das Gleichgewicht?',
    quellen: [
      AktenQuelle('Wikipedia: Äquinoktium',
          'https://de.wikipedia.org/wiki/%C3%84quinoktium'),
      AktenQuelle(
          'Wikipedia: Ostara', 'https://de.wikipedia.org/wiki/Ostara'),
      AktenQuelle('Wikipedia: Nouruz', 'https://de.wikipedia.org/wiki/Nouruz'),
      AktenQuelle('Wikipedia: Chichén Itzá',
          'https://de.wikipedia.org/wiki/Chich%C3%A9n_Itz%C3%A1'),
    ],
    bild: _bFruehling,
  ),
  Jahresfest(
    id: 'beltane',
    name: 'Beltane und Walpurgisnacht',
    weitere: 'Maifest, Nacht zum 1. Mai',
    kurz: 'Feuer, Maibaum und Tanz in den Mai.',
    grad: 45,
    monat: 5,
    tag: 1,
    herkunft:
        'In Irland begann mit Beltane die warme Hälfte des Jahres. Ein Glossar, '
        'das dem Bischof Cormac um das Jahr 900 zugeschrieben wird, erzählt, dass '
        'Druiden das Vieh zwischen zwei Feuern hindurchtrieben, damit es gesund '
        'bleibt. Die Walpurgisnacht heißt nach der heiligen Walburga. Ihr Tag war '
        'im Mittelalter der 1. Mai. Dass Hexen in dieser Nacht auf den Brocken '
        'fliegen, ist eine Sage. Goethe hat sie in „Faust“ weltberühmt gemacht.',
    brauch:
        'In Bayern und Österreich stellt man den Maibaum auf, im Rheinland '
        'bekommt die Liebste eine geschmückte Birke vor das Haus. Eine Stange '
        'oder ein Baum zum Mai ist seit dem 16. Jahrhundert bekannt. Dass der '
        'Maibaum von den Kelten stammt, wird oft gesagt, ist aber nur eine '
        'Vermutung.',
    heute:
        'Viele tanzen in den Mai. In Edinburgh zieht seit 1988 am Vorabend ein '
        'großer Umzug mit Feuer und Trommeln über den Calton Hill.',
    uebung:
        'Geh in den ersten Maitagen früh am Morgen barfuß über eine Wiese. '
        'Zähle fünf Dinge, die gerade blühen.',
    frage: 'Wofür brennst du?',
    quellen: [
      AktenQuelle(
          'Wikipedia: Beltane', 'https://de.wikipedia.org/wiki/Beltane'),
      AktenQuelle('Universität Innsbruck: Der 1. Mai',
          'https://www.uibk.ac.at/de/geschichte-ekw/datenbanken/feste-und-braeuche/1mai/'),
      AktenQuelle('Universität Innsbruck: Maibaum',
          'https://www.uibk.ac.at/de/geschichte-ekw/datenbanken/feste-und-braeuche/maibaum/'),
      AktenQuelle('Wikipedia: Walpurgisnacht',
          'https://de.wikipedia.org/wiki/Walpurgisnacht'),
    ],
    bild: _bBeltane,
  ),
  Jahresfest(
    id: 'sommer',
    name: 'Sommersonnenwende',
    weitere: 'Mittsommer, Litha, Johannistag am 24. Juni',
    kurz: 'Der längste Tag und die kürzeste Nacht.',
    grad: 90,
    herkunft:
        'Die Sonne steht mittags so hoch wie an keinem anderen Tag. Ab morgen '
        'werden die Tage wieder kürzer, zuerst kaum merklich. Die Steine von '
        'Stonehenge sind auf den Sonnenaufgang an diesem Tag ausgerichtet.',
    brauch:
        'Feuer am Johannistag sind seit dem 12. Jahrhundert bezeugt. Sie sollten '
        'Krankheit und Hagel fernhalten. Paare sprangen Hand in Hand über die '
        'Glut, und gesammelte Kräuter galten als besonders kräftig. Die '
        'Nationalsozialisten haben die Sonnwendfeier für ihre Zwecke benutzt. '
        'Die Bergfeuer in Tirol und Bayern sind viel älter.',
    heute:
        'In Schweden ist Mittsommer eines der größten Feste des Jahres. In den '
        'Alpen brennen Feuer auf den Gipfeln, in Tirol oft als Herz-Jesu-Feuer.',
    uebung:
        'Bleib am längsten Tag bis zum letzten Licht draußen. Leg das Handy weg '
        'und schau zu, wie sich die Farben ändern.',
    frage: 'Was steht bei dir gerade in voller Blüte?',
    quellen: [
      AktenQuelle('Wikipedia: Sonnenwende',
          'https://de.wikipedia.org/wiki/Sonnenwende'),
      AktenQuelle('Universität Innsbruck: Jahresfeuer',
          'https://www.uibk.ac.at/de/geschichte-ekw/datenbanken/feste-und-braeuche/jahresfeuer/'),
      AktenQuelle('Wikipedia: Johannistag',
          'https://de.wikipedia.org/wiki/Johannistag'),
      AktenQuelle(
          'Wikipedia: Stonehenge', 'https://de.wikipedia.org/wiki/Stonehenge'),
    ],
    bild: _bSommer,
  ),
  Jahresfest(
    id: 'lughnasadh',
    name: 'Lughnasadh und Lammas',
    weitere: 'Schnitterfest, Beginn der Ernte',
    kurz: 'Das erste Korn und das erste Brot.',
    grad: 135,
    monat: 8,
    tag: 1,
    herkunft:
        'Der irische Gott Lugh soll das Fest für seine Ziehmutter Tailtiu '
        'gestiftet haben. Man traf sich zu Spielen, Rennen, Märkten und '
        'Verlobungen. In England brachte man an diesem Tag Brot aus dem ersten '
        'Korn in die Kirche. Daher kommt der Name Lammas, altenglisch '
        'für Laibmesse.',
    brauch:
        'In Irland steigen Pilger am letzten Sonntag im Juli auf den Berg Croagh '
        'Patrick. In Killorglin krönt man im August einen Ziegenbock zum König '
        'des Puck Fair. Beide Feste werden oft mit Lughnasadh in '
        'Verbindung gebracht.',
    heute:
        'Bei uns segnet man zwei Wochen später, an Mariä Himmelfahrt am 15. '
        'August, Kräuterbuschen. Einige davon kamen später in den Raunächten in '
        'die Räucherpfanne.',
    uebung:
        'Back ein einfaches Brot oder kauf ein gutes. Iss die erste Scheibe ohne '
        'alles und ganz langsam. Denk an alle, die daran gearbeitet haben.',
    frage: 'Was darfst du in diesem Jahr schon ernten?',
    quellen: [
      AktenQuelle(
          'Wikipedia: Lughnasadh', 'https://de.wikipedia.org/wiki/Lughnasadh'),
      AktenQuelle(
          'Wikipedia: Puck Fair', 'https://de.wikipedia.org/wiki/Puck_Fair'),
      _rad,
    ],
    bild: _bLughnasadh,
  ),
  Jahresfest(
    id: 'herbst',
    name: 'Herbst-Tagundnachtgleiche',
    weitere: 'Mabon, Herbstanfang, nahe am Erntedank',
    kurz: 'Noch einmal Gleichgewicht, dann siegt die Nacht.',
    grad: 180,
    herkunft:
        'Wieder steht die Sonne über dem Äquator. Von nun an sind die Nächte '
        'länger als die Tage. Der Name Mabon für diesen Tag ist jung: Aidan '
        'Kelly wählte ihn um 1970 nach Mabon ap Modron, einer Gestalt aus der '
        'walisischen Sage. Ein altes Fest dieses Namens gab es nicht.',
    brauch:
        'Unser großes Fest dieser Zeit ist Erntedank. In katholischen und vielen '
        'evangelischen Gemeinden liegt es am ersten Sonntag im Oktober. Vor dem '
        'Altar stehen Korn, Obst, Gemüse und Brot, in manchen Orten trägt man '
        'eine geflochtene Erntekrone durch das Dorf.',
    heute:
        'Viele Gemeinden geben die Gaben nach dem Fest an Menschen weiter, die '
        'wenig haben.',
    uebung:
        'Leg drei Dinge aus der Natur auf den Tisch: ein Blatt, eine Frucht, '
        'einen Stein. Sag zu jedem, wofür du dieses Jahr dankbar bist.',
    frage: 'Wovon hast du genug, um etwas abzugeben?',
    quellen: [
      AktenQuelle('Wikipedia: Äquinoktium',
          'https://de.wikipedia.org/wiki/%C3%84quinoktium'),
      AktenQuelle('Wikipedia: Erntedankfest',
          'https://de.wikipedia.org/wiki/Erntedankfest'),
      _rad,
    ],
    bild: _bHerbst,
  ),
  Jahresfest(
    id: 'samhain',
    name: 'Samhain und Allerheiligen',
    weitere: 'Halloween, Allerseelen am 2. November',
    kurz: 'Die Zeit des Gedenkens.',
    grad: 225,
    monat: 11,
    tag: 1,
    herkunft:
        'Mit Samhain begann in Irland der Winter. In den Sagen stehen in der '
        'Nacht davor die Hügel der Anderswelt offen. Die ältesten Texte '
        'stammen aus dem 10. Jahrhundert, also aus schon christlicher Zeit. Ob es '
        'ein Totenfest war, lässt sich daraus nicht ablesen. Allerheiligen liegt '
        'seit dem Jahr 835 in der ganzen Westkirche auf dem 1. November und kam '
        'nicht aus Irland.',
    brauch:
        'Am Nachmittag von Allerheiligen gehen viele Familien zum Friedhof, '
        'schmücken die Gräber und zünden Lichter an. Der Gang zu den '
        'geschmückten Gräbern ist seit 1578 bezeugt. In Irland '
        'stellte man Kerzen in ausgehöhlte Rüben. Auswanderer nahmen den Brauch mit nach '
        'Amerika, dort wurde der Kürbis daraus.',
    heute:
        'Halloween kam in den 1990er Jahren aus Amerika zu uns zurück. Beides hat '
        'nebeneinander Platz: das laute Verkleiden am Abend und das stille '
        'Licht am Grab.',
    uebung:
        'Such ein Foto von einem Menschen heraus, der dir fehlt. Stell eine Kerze '
        'daneben und erzähl jemandem, was er gern gesagt hat.',
    frage: 'Wessen Geschichte willst du weitertragen?',
    quellen: [
      AktenQuelle(
          'Wikipedia: Samhain', 'https://de.wikipedia.org/wiki/Samhain'),
      AktenQuelle(
          'Wikipedia: Halloween', 'https://de.wikipedia.org/wiki/Halloween'),
      AktenQuelle('Universität Innsbruck: Halloween',
          'https://www.uibk.ac.at/de/geschichte-ekw/datenbanken/feste-und-braeuche/halloween/'),
      AktenQuelle('Wikipedia: Allerheiligen',
          'https://de.wikipedia.org/wiki/Allerheiligen'),
      AktenQuelle('Wikipedia: Allerseelen',
          'https://de.wikipedia.org/wiki/Allerseelen'),
    ],
    bild: _bSamhain,
  ),
  Jahresfest(
    id: 'winter',
    name: 'Wintersonnenwende',
    weitere: 'Julfest, Mittwinter',
    kurz: 'Die längste Nacht. Danach kommt das Licht zurück.',
    grad: 270,
    herkunft:
        'Die Sonne steht mittags so tief wie an keinem anderen Tag. In der '
        'Grabkammer von Newgrange in Irland fällt das Morgenlicht um diese Zeit '
        'etwa eine Viertelstunde lang durch eine Öffnung bis ins Innere. Sie '
        'wurde vor rund 5000 Jahren gebaut.\n\n'
        'Vom nordischen Julfest erzählt der Isländer Snorri Sturluson im 13. '
        'Jahrhundert. Er nennt die Mittwinternacht. Ob er damit genau die '
        'Sonnenwende meinte, ist nicht sicher.',
    brauch:
        'In Skandinavien heißt Weihnachten bis heute Jul. Bei uns liegt die alte '
        'Thomasnacht direkt an der Sonnenwende. Für manche Gegenden beginnen '
        'hier die Raunächte.',
    heute:
        'In Stonehenge treffen sich jedes Jahr Hunderte Menschen zum '
        'Sonnenaufgang. Andere zünden zu Hause ein Feuer oder eine Kerze an.',
    uebung:
        'Mach am Abend für zehn Minuten alle Lichter aus. Sitz im Dunkeln. Zünde '
        'dann eine einzige Kerze an und schau, wie weit ihr Licht reicht.',
    frage: 'Welches Licht soll im neuen Jahr heller werden?',
    quellen: [
      AktenQuelle('Wikipedia: Sonnenwende',
          'https://de.wikipedia.org/wiki/Sonnenwende'),
      AktenQuelle(
          'Wikipedia: Newgrange', 'https://de.wikipedia.org/wiki/Newgrange'),
      AktenQuelle(
          'Wikipedia: Julfest', 'https://de.wikipedia.org/wiki/Julfest'),
    ],
    bild: _bWinter,
  ),
];

const _bImbolg = AktenBild(
  datei: 'raunaechte/imbolg.webp',
  breite: 1216,
  hoehe: 1180,
  text: 'Ein Brigidkreuz aus frischen Binsen aus der Grafschaft Down in Irland.',
  herkunft: 'Culnacreann, CC BY 3.0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Saint_Brigid%27s_cross.jpg',
);

const _bFruehling = AktenBild(
  datei: 'raunaechte/fruehling.webp',
  breite: 1216,
  hoehe: 912,
  text: 'Chichén Itzá in Mexiko im März 2009: Licht und Schatten bilden an der '
      'Treppe den Leib einer Schlange.',
  herkunft: 'ATSZ56, gemeinfrei, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:ChichenItzaEquinox.jpg',
);

const _bBeltane = AktenBild(
  datei: 'raunaechte/beltane.webp',
  breite: 1216,
  hoehe: 808,
  text: 'In Bayern richten Männer mit langen Stangen einen Maibaum auf.',
  herkunft: 'W. Paucksch, CC BY-SA 4.0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Gasthaus_Schauer-Maibaum_aufstellen.jpg',
);

const _bSommer = AktenBild(
  datei: 'raunaechte/sommer.webp',
  breite: 1216,
  hoehe: 912,
  text: 'Ein Sonnwendfeuer in Neckarweihingen im Juni 2011.',
  herkunft: 'Max Siegmayer, CC BY-SA 4.0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Sonnwendfeuer.jpg',
);

const _bLughnasadh = AktenBild(
  datei: 'raunaechte/lughnasadh.webp',
  breite: 1216,
  hoehe: 912,
  text: 'Der Pilgerweg auf den Croagh Patrick im Westen Irlands.',
  herkunft: 'Dale Simonson, CC BY-SA 2.0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Pilgrims_climb_Croagh_Patrick_trail,_2010.jpg',
);

const _bHerbst = AktenBild(
  datei: 'raunaechte/herbst.webp',
  breite: 1216,
  hoehe: 912,
  text: 'Geschmückter Altar zum Erntedankfest 2024 in der Kirche von Sosa im '
      'Erzgebirge.',
  herkunft: 'Aagnverglaser, CC BY 4.0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Erntedankfest_Sosa_2024,_Altar_(1).jpg',
);

const _bSamhain = AktenBild(
  datei: 'raunaechte/samhain.webp',
  breite: 1216,
  hoehe: 912,
  text: 'Eine Laterne aus einer Rübe, geschnitzt 2016 in Edinburgh.',
  herkunft: 'Stinglehammer, CC BY-SA 4.0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Samhuinn_carved_turnip_at_University_of_Edinburgh_editathon_-_31st_October_2016_02.jpg',
);

const _bWinter = AktenBild(
  datei: 'raunaechte/winter.webp',
  breite: 1216,
  hoehe: 810,
  text: 'Besucher in Stonehenge am Morgen der Wintersonnenwende 2012.',
  herkunft: 'Mike Peel, CC BY-SA 4.0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Stonehenge_winter_solstice_2012_11.jpg',
);
