// Sixteen subjects, each seen from the four worlds. The same texts stand in
// supabase/migrations/20261213_v167_vier_linsen.sql.

import 'akten/akten_modell.dart';
import 'erklaert/erklaert_modell.dart';

class Linse {
  const Linse({
    required this.slug,
    required this.titel,
    required this.kurz,
    required this.emoji,
    required this.ordnung,
    required this.texte,
    this.wege = const {},
    this.bild,
  });

  final String slug;
  final String titel;
  final String kurz;

  /// Only for the list of the older versions.
  final String emoji;
  final int ordnung;

  /// One text per world: materie, energie, vorhang, ursprung.
  final Map<String, String> texte;

  /// Where to read on, per world.
  final Map<String, Verweis> wege;
  final AktenBild? bild;
}

Linse? linseZu(String slug) {
  for (final l in linsen) {
    if (l.slug == slug) return l;
  }
  return null;
}

const linsen = <Linse>[
  Linse(
    slug: 'mond',
    titel: 'Der Mond',
    kurz: 'Ein Himmelskörper und vier Blicke darauf',
    emoji: '🌙',
    ordnung: 10,
    texte: {
      'materie':
          'Zwölf Menschen standen zwischen 1969 und 1972 auf dem Mond. Sie '
              'brachten 382 Kilogramm Gestein mit. Der Mond entfernt sich jedes '
              'Jahr um knapp vier Zentimeter von uns. Das misst man mit '
              'Spiegeln, die dort aufgestellt wurden.',
      'energie':
          'Viele richten sich nach seinen Phasen: Neumond für einen Anfang, '
              'Vollmond zum Loslassen. Als Takt für ruhige Abende ist das schön, '
              'auch wenn Studien kaum einen Einfluss auf den Körper finden.',
      'vorhang':
          'Der Mond steht auf Fahnen, Wappen und in alten Zauberbüchern. Oft '
              'ist er das Zeichen für das, was sich wandelt oder im Dunkeln '
              'liegt.',
      'ursprung':
          'Für die Sumerer war der Mond der Gott Nanna, für die Ägypter '
              'gehörte er zu Thoth, dem Herrn der Zeit. Unser Wort Monat kommt '
              'vom Mond.',
    },
    wege: {
      'energie': Verweis(
        'Der Mond und seine Phasen',
        'artikel',
        'ene_018',
      ),
      'vorhang': Verweis(
        'Das Zeichen des Mondes',
        'symbol',
        'mond',
      ),
      'ursprung': Verweis(
        'Den Mond heute sehen',
        'werkzeug',
        'ursprung/Sternenhimmel heute',
      ),
    },
    bild: AktenBild(
      datei: 'linsen/mond.webp',
      breite: 330,
      hoehe: 333,
      text: 'Der Vollmond, aufgenommen in Belgien 2006.',
      herkunft: 'Luc Viatour, CC BY-SA 3.0',
      url: 'https://commons.wikimedia.org/wiki/File:Full_Moon_Luc_Viatour.jpg',
    ),
  ),
  Linse(
    slug: 'pyramide',
    titel: 'Die Pyramide',
    kurz: 'Bauwerk, Zeichen und Rätsel',
    emoji: '🔺',
    ordnung: 20,
    texte: {
      'materie':
          'Die Cheops-Pyramide war über 3.800 Jahre lang das höchste Bauwerk '
              'der Welt. Ihre Seiten zeigen fast genau nach Norden, Süden, Osten '
              'und Westen. Wie man die Steine hob, wird noch immer erforscht.',
      'energie':
          'Manche setzen sich in kleine Pyramiden aus Holz oder Kupfer, um '
              'ruhiger zu werden. Messen ließ sich eine besondere Kraft der Form '
              'bisher nicht. Die klare Gestalt hilft aber vielen beim Sammeln.',
      'vorhang': 'Auf der Dollarnote schwebt ein Auge über einer Pyramide ohne '
          'Spitze. Das Bild stammt vom Großen Siegel der USA aus dem Jahr '
          '1782. Viele sehen darin ein Zeichen geheimer Macht.',
      'ursprung':
          'Auch die Maya und andere Völker bauten gestufte Berge aus Stein. '
              'In vielen Schöpfungsgeschichten taucht zuerst ein Hügel aus dem '
              'Wasser auf. Ein Weg von der Erde zum Himmel ist die Pyramide fast '
              'überall.',
    },
    wege: {
      'vorhang': Verweis(
        'Die Pyramide auf dem Dollar',
        'symbol',
        'pyramide_dollar',
      ),
      'ursprung': Verweis(
        'Die Pyramiden von Gizeh',
        'ort',
        'historisch/Gizeh und seine offenen Fragen',
      ),
    },
    bild: AktenBild(
      datei: 'orte/gizeh.webp',
      breite: 960,
      hoehe: 749,
      text: 'Die Cheopspyramide hinter dem Sphinx.',
      herkunft: 'National Galleries of Scotland, gemeinfrei',
      url: 'https://commons.wikimedia.org/wiki/File:The_Great_Pyramid_and_the_'
          'Sphinx.jpg',
    ),
  ),
  Linse(
    slug: 'schlange',
    titel: 'Die Schlange',
    kurz: 'Vom Tier zum Zeichen',
    emoji: '🐍',
    ordnung: 30,
    texte: {
      'materie':
          'Schlangen riechen mit der Zunge und spüren jede Erschütterung des '
              'Bodens. Nur ein kleiner Teil ist für Menschen gefährlich. '
              'Trotzdem sterben weltweit jedes Jahr Zehntausende an Bissen, '
              'meist weil das Gegengift fehlt.',
      'energie':
          'Im Yoga ruht am Ende der Wirbelsäule eine eingerollte Schlange, '
              'die Kundalini. Durch Übung soll sie erwachen und aufsteigen.',
      'vorhang':
          'Sie verführt im Paradies, sie schützt den Pharao, und sie windet '
              'sich um den Stab des Arztes. Kaum ein Tier steht zugleich so sehr '
              'für Gefahr und für Wissen.',
      'ursprung':
          'Bei den Germanen liegt sie rund um die Welt und beißt sich in den '
              'Schwanz. Im Gilgamesch-Epos frisst sie das Kraut des ewigen '
              'Lebens. Weil sie ihre Haut abstreift, galt sie als unsterblich.',
    },
    wege: {
      'energie': Verweis(
        'Kundalini: Die Schlange an der Wirbelsäule',
        'artikel',
        'ene_002',
      ),
      'vorhang': Verweis(
        'Die Schlange als Zeichen',
        'symbol',
        'schlange',
      ),
      'ursprung': Verweis(
        'Gilgamesch und die Schlange',
        'lehre',
        'gilgamesch/7',
      ),
    },
    bild: AktenBild(
      datei: 'krafttiere/schlange.webp',
      breite: 800,
      hoehe: 533,
      text: 'Eine Ringelnatter. Sie ist für Menschen harmlos.',
      herkunft: 'Charles J. Sharp, CC BY-SA 4.0',
      url: 'https://commons.wikimedia.org/wiki/File:Grass_snake_(Natrix_natrix'
          ')_Pieniny.jpg',
    ),
  ),
  Linse(
    slug: 'wasser',
    titel: 'Das Wasser',
    kurz: 'Woher das Leben kommt',
    emoji: '💧',
    ordnung: 40,
    texte: {
      'materie':
          'Nur knapp drei Prozent des Wassers auf der Erde sind süß, und das '
              'meiste davon ist Eis. Über zwei Milliarden Menschen haben zu '
              'Hause kein sicheres Trinkwasser. Um Flüsse wie Nil und Jordan '
              'streiten Staaten seit Langem.',
      'energie': 'Wasser reinigt, nicht nur den Körper. Darum gibt es Taufe, '
          'Waschung und Bad in fast jeder Religion. Wer bewusst ein Glas '
          'trinkt oder am Bach sitzt, kommt oft schneller zur Ruhe.',
      'vorhang':
          'Wer das Wasser hat, hat die Macht. Schon alte Reiche herrschten '
              'über Kanäle. Heute geht es um Staudämme, Quellen und die Frage, '
              'ob Wasser eine Ware sein darf.',
      'ursprung':
          'Am Anfang war das Wasser, so erzählen es Babylonier, Ägypter und '
              'die Bibel. Und fast überall gibt es eine Sage von der großen Flut.',
    },
    wege: {
      'vorhang': Verweis(
        'Das Wasser in der Alchemie',
        'symbol',
        'wasser_element',
      ),
      'ursprung': Verweis(
        'Die Sintflut im Gilgamesch-Epos',
        'lehre',
        'gilgamesch/6',
      ),
    },
    bild: AktenBild(
      datei: 'linsen/wasser.webp',
      breite: 1216,
      hoehe: 839,
      text: 'Die große Welle vor Kanagawa von Hokusai, in einem späteren '
          'Nachdruck.',
      herkunft: 'Nach Katsushika Hokusai, gemeinfrei',
      url: 'https://commons.wikimedia.org/wiki/File:The_Great_Wave_off_Kanagaw'
          'a.jpg',
    ),
  ),
  Linse(
    slug: 'sonne',
    titel: 'Die Sonne',
    kurz: 'Licht, Macht und Verehrung',
    emoji: '☀️',
    ordnung: 50,
    texte: {
      'materie': 'Ihr Licht braucht gut acht Minuten bis zu uns. In ihrem Innern '
          'verschmilzt Wasserstoff zu Helium, seit rund 4,6 Milliarden '
          'Jahren. Starke Ausbrüche können Satelliten und Stromnetze stören.',
      'energie':
          'Viele begrüßen sie am Morgen mit Bewegung und Atem. Tageslicht am '
              'Vormittag hilft tatsächlich beim Einschlafen am Abend. Schau '
              'dabei nie direkt in die Sonne.',
      'vorhang':
          'Ludwig XIV. ließ sich als Sonnenkönig feiern, und römische Kaiser '
              'trugen eine Strahlenkrone. Wer herrschen wollte, stellte sich '
              'gern ins Licht.',
      'ursprung':
          'Re fuhr in Ägypten täglich mit der Barke über den Himmel, bei den '
              'Griechen lenkte Helios einen Wagen. In Stonehenge und Newgrange '
              'fingen Menschen ihr Licht mit Steinen ein.',
    },
    wege: {
      'energie': Verweis(
        'Finsternisse: Wenn Sonne und Mond verschwinden',
        'artikel',
        'ene_027',
      ),
      'vorhang': Verweis(
        'Die Sonne als Zeichen',
        'symbol',
        'sonne',
      ),
      'ursprung': Verweis(
        'Den Himmel heute ansehen',
        'werkzeug',
        'ursprung/Sternenhimmel heute',
      ),
    },
    bild: AktenBild(
      datei: 'linsen/sonne.webp',
      breite: 1216,
      hoehe: 811,
      text: 'Goldblech vom Sonnenwagen von Trundholm, rund 3.400 Jahre alt.',
      herkunft: 'Nationalmuseum Dänemark, CC BY 4.0',
      url: 'https://commons.wikimedia.org/wiki/File:Trundholm_sun_chariot_Nati'
          'onalmuseet.jpg',
    ),
  ),
  Linse(
    slug: 'tod-wiedergeburt',
    titel: 'Tod und Wiedergeburt',
    kurz: 'Die Frage, die alle teilen',
    emoji: '♾️',
    ordnung: 60,
    texte: {
      'materie':
          'Ärzte stellen den Tod heute am Gehirn fest, nicht mehr allein am '
              'Herzen. Nach einer Wiederbelebung erzählt etwa jeder Zehnte von '
              'Licht, einem Tunnel oder großer Ruhe. Was dabei geschieht, wird '
              'erforscht.',
      'energie': 'Hinduismus und Buddhismus lehren, dass nach dem Tod ein neues '
          'Leben folgt. Wie es aussieht, hängt davon ab, was man getan hat. '
          'Andere sprechen von einer Reise der Seele.',
      'vorhang':
          'In den Mysterien von Eleusis erlebten Griechen nachts etwas, das '
              'ihnen die Angst vor dem Tod nahm. Wer es verriet, musste selbst '
              'mit dem Tod rechnen. Das Geheimnis hielt fast zweitausend Jahre.',
      'ursprung':
          'In Ägypten wird das Herz gegen eine Feder gewogen. Osiris stirbt '
              'und lebt wieder auf, so wie das Korn im Frühjahr. Schon vor sehr '
              'langer Zeit gab man Toten Schmuck und Essen mit.',
    },
    wege: {
      'energie': Verweis(
        'Nahtoderfahrungen',
        'artikel',
        'ene_044',
      ),
      'vorhang': Verweis(
        'Die Feder der Maat',
        'symbol',
        'feder_maat',
      ),
      'ursprung': Verweis(
        'Karma in den Upanishaden',
        'lehre',
        'upanishaden/4',
      ),
    },
    bild: AktenBild(
      datei: 'linsen/tod.webp',
      breite: 960,
      hoehe: 393,
      text: 'Das Herz des Schreibers Hunefer wird gegen eine Feder gewogen. '
          'Papyrus um 1275 vor Christus.',
      herkunft: 'British Museum, gemeinfrei',
      url: 'https://commons.wikimedia.org/wiki/File:BD_Hunefer.jpg',
    ),
  ),
  Linse(
    slug: 'zeit',
    titel: 'Die Zeit',
    kurz: 'Alle haben sie, niemand kann sie anfassen',
    emoji: '⏳',
    ordnung: 70,
    texte: {
      'materie':
          'Schnelle Uhren gehen langsamer, und oben auf dem Berg vergeht die '
              'Zeit ein wenig schneller als im Tal. Das hat Einstein '
              'vorhergesagt. Ohne diese Korrektur wäre dein Navi schon nach '
              'einem Tag um Kilometer daneben.',
      'energie':
          'Beim Meditieren verliert man oft das Gefühl für Stunden. Viele '
              'Lehrer sagen, es gebe nur diesen einen Augenblick. Gestern ist '
              'Erinnerung, morgen ist Vorstellung.',
      'vorhang':
          'Wer den Kalender macht, hat Macht. 1582 strich Papst Gregor zehn '
              'Tage. Manche behaupten sogar, ein Teil des Mittelalters sei '
              'erfunden. Baumringe und Finsternisse sprechen deutlich dagegen.',
      'ursprung': 'Für viele Völker läuft die Zeit nicht geradeaus, sondern im '
          'Kreis, wie Tag und Jahr. Die Maya rechneten in Zyklen, die länger '
          'dauerten als jedes Reich.',
    },
    wege: {
      'materie': Verweis(
        'Ausprobieren, wie Zeit sich dehnt',
        'erklaert',
        'wissenschaft/zeit',
      ),
      'vorhang': Verweis(
        'Das Zeichen der Unendlichkeit',
        'symbol',
        'lemniskate',
      ),
      'ursprung': Verweis(
        'Die Raunächte, Tage zwischen den Jahren',
        'werkzeug',
        'energie/Raunächte',
      ),
    },
    bild: AktenBild(
      datei: 'raunaechte/cellarius.webp',
      breite: 1216,
      hoehe: 1013,
      text: 'Der Sternhimmel als große Uhr, aus einem Himmelsatlas, Nachdruck '
          'von 1708.',
      herkunft: 'Andreas Cellarius, gemeinfrei',
      url: 'https://commons.wikimedia.org/wiki/File:Haemisphaerii_borealis_coe'
          'li_et_terrae_sphaerica_scenographia_-_CBT_5870392.jpg',
    ),
  ),
  Linse(
    slug: 'geld',
    titel: 'Das Geld',
    kurz: 'Es wirkt, weil alle daran glauben',
    emoji: '💰',
    ordnung: 80,
    texte: {
      'materie':
          'Das meiste Geld entsteht heute, wenn Banken Kredite vergeben. '
              'Scheine und Münzen sind nur ein kleiner Teil. Seit 1971 ist der '
              'Dollar nicht mehr an Gold gebunden.',
      'energie':
          'Geld ist auch ein Gefühl: Sicherheit, Angst, Scham oder Stolz. Es '
              'lohnt sich zu fragen, was zu Hause über Geld gesagt wurde und ob '
              'das heute noch stimmt.',
      'vorhang': 'Auf Scheinen stehen Pyramiden, Brücken, die es nie gab, und '
          'winzige gelbe Kreise, an denen Kopierer sie erkennen. Über Geld '
          'wird viel gezeigt und wenig erklärt.',
      'ursprung':
          'Am Anfang standen Schulden, auf Tontafeln notiert. Bezahlt wurde '
              'mit Gerste, Silber, Muscheln oder Salz. Geprägte Münzen kamen '
              'erst im siebten Jahrhundert vor Christus in Lydien auf.',
    },
    wege: {
      'materie': Verweis(
        'Geld einfach verstehen',
        'erklaert',
        'geld',
      ),
      'vorhang': Verweis(
        'Die Kreise auf den Scheinen',
        'symbol',
        'eurion',
      ),
    },
    bild: AktenBild(
      datei: 'erklaert/geld_schein.webp',
      breite: 720,
      hoehe: 554,
      text: 'Die Euroscheine der zweiten Serie. Der Aufdruck „Specimen“ heißt '
          'Muster.',
      herkunft: 'Europäische Zentralbank, Musterbild',
      url: 'https://commons.wikimedia.org/wiki/File:Euro_Series_Banknotes_%282'
          '019%29.jpg',
    ),
  ),
  Linse(
    slug: 'blut',
    titel: 'Das Blut',
    kurz: 'Saft des Lebens und Streit der Völker',
    emoji: '🩸',
    ordnung: 90,
    texte: {
      'materie': 'Fünf bis sechs Liter kreisen in einem Erwachsenen, das Herz '
          'schafft die ganze Menge ungefähr einmal in der Minute. 1901 '
          'beschrieb Karl Landsteiner die Blutgruppen. Erst seitdem ist das '
          'Übertragen sicher.',
      'energie':
          'In vielen Lehren trägt das Blut die Lebenskraft. Wer den eigenen '
              'Puls fühlt und dazu ruhig atmet, spürt schnell, wie beides '
              'zusammenhängt.',
      'vorhang':
          'Mit Blut schwor man Treue und unterschrieb in der Sage den Pakt '
              'mit dem Teufel. Auch schlimme Lügen hingen daran: Wegen '
              'erfundener Ritualmorde wurden im Mittelalter jüdische Gemeinden '
              'verfolgt und ermordet.',
      'ursprung':
          'Blut galt als Opfer an die Götter, bei den Azteken ebenso wie in '
              'alten Texten des Nahen Ostens. Die rote Farbe Ocker streute man '
              'schon in der Steinzeit in Gräber.',
    },
    wege: {
      'materie': Verweis(
        'Verseuchtes Blut als Medizin',
        'erklaert',
        'zeitleiste/blut',
      ),
    },
    bild: AktenBild(
      datei: 'linsen/blut.webp',
      breite: 878,
      hoehe: 658,
      text: 'Menschliches Blut unter dem Mikroskop.',
      herkunft: 'Olena Hohulia und andere, CC BY 4.0',
      url: 'https://commons.wikimedia.org/wiki/File:Human_blood.jpg',
    ),
  ),
  Linse(
    slug: 'feuer',
    titel: 'Das Feuer',
    kurz: 'Wärme, Werkzeug und Gefahr',
    emoji: '🔥',
    ordnung: 100,
    texte: {
      'materie':
          'Vor rund 400.000 Jahren nutzten Menschen in Europa regelmäßig '
              'Feuer, vielleicht schon viel früher. Gekochtes Essen gibt mehr '
              'Kraft. Eine Flamme ist heißes Gas, in dem winzige Rußteilchen '
              'glühen.',
      'energie':
          'Der Blick in eine Kerze ist eine alte Übung im Yoga. In vielen '
              'Bräuchen schreibt man auf, was man loslassen will, und verbrennt '
              'den Zettel.',
      'vorhang':
          'Feuer kann auch Wissen auslöschen. Bücher wurden in China, in '
              'Spanien und 1933 in Deutschland verbrannt. Wer Schriften '
              'fürchtet, hat meist einen Grund.',
      'ursprung':
          'Bei den Griechen stiehlt Prometheus das Feuer für die Menschen '
              'und wird hart bestraft. Bei anderen Völkern bringt es ein Vogel, '
              'ein Hase oder ein listiger Kojote.',
    },
    wege: {
      'energie': Verweis(
        'Trataka: Der Blick in die Kerze',
        'artikel',
        'ene_010',
      ),
      'vorhang': Verweis(
        'Das Feuer in der Alchemie',
        'symbol',
        'feuer_element',
      ),
    },
    bild: AktenBild(
      datei: 'raunaechte/ofenfeuer.webp',
      breite: 1216,
      hoehe: 912,
      text: 'Feuer in einem Kachelofen.',
      herkunft: 'Magnus Gertkemper, CC BY-SA 3.0',
      url: 'https://commons.wikimedia.org/wiki/File:Feuer_im_Kachelofen.jpg',
    ),
  ),
  Linse(
    slug: 'berg',
    titel: 'Der Berg',
    kurz: 'Näher am Himmel',
    emoji: '⛰️',
    ordnung: 110,
    texte: {
      'materie':
          'Der Himalaja wächst noch immer, jedes Jahr um einige Millimeter. '
              'Indien schiebt sich dabei unter Asien. Auf dem Gipfel des Everest '
              'liegen Steine, die einmal Meeresboden waren.',
      'energie':
          'Auf einen Berg zu steigen ist in vielen Religionen ein Gebet mit '
              'den Füßen. Oben wird es still, und die eigenen Sorgen wirken '
              'kleiner.',
      'vorhang':
          'Vom Untersberg erzählt man, in ihm schlafe ein Kaiser, und in '
              'seinen Höhlen vergehe die Zeit anders. Berge haben schon immer '
              'Sagen von verborgenen Hallen angezogen.',
      'ursprung':
          'Zeus wohnt auf dem Olymp, Shiva auf dem Kailash, und Mose bekommt '
              'die Gebote auf dem Sinai. Wo kein Berg war, baute man einen aus '
              'Ziegeln.',
    },
    wege: {
      'energie': Verweis(
        'Gehmeditation: Schritt für Schritt',
        'artikel',
        'ene_013',
      ),
      'ursprung': Verweis(
        'Der Berg Kailash',
        'ort',
        'kraftorte/Mount Kailash - Tibet',
      ),
    },
    bild: AktenBild(
      datei: 'orte/kailash.webp',
      breite: 960,
      hoehe: 640,
      text: 'Der Kailash. Niemand soll ihn je bestiegen haben.',
      herkunft: 'Ondřej Žváček, CC BY-SA 3.0',
      url: 'https://commons.wikimedia.org/wiki/File:Kailash_north.JPG',
    ),
  ),
  Linse(
    slug: 'baum',
    titel: 'Der Baum',
    kurz: 'Wurzeln unten, Krone oben',
    emoji: '🌳',
    ordnung: 120,
    texte: {
      'materie':
          'Über Pilzfäden im Boden sind Bäume verbunden und tauschen Stoffe '
              'aus. Wie viel sie einander wirklich helfen, darüber streiten '
              'Forscher. Die ältesten einzelnen Bäume sind fast 5.000 Jahre alt.',
      'energie':
          'Eine einfache Übung: Lehne dich an einen Stamm und stell dir vor, '
              'dass deine Füße Wurzeln haben. Zeit im Wald senkt bei vielen '
              'Menschen nachweislich die Anspannung.',
      'vorhang':
          'Der Baum der Erkenntnis ist der erste verbotene Ort der Bibel. In '
              'der Kabbala zeigt ein Baum mit zehn Stationen, wie das Göttliche '
              'in die Welt kommt.',
      'ursprung':
          'Bei den Germanen trägt die Esche Yggdrasil alle neun Welten. '
              'Unter einem Feigenbaum fand Buddha das Erwachen. Viele Dörfer '
              'hatten eine Linde, unter der man Recht sprach.',
    },
    wege: {
      'vorhang': Verweis(
        'Der Grüne Mann im Laub',
        'symbol',
        'gruener_mann',
      ),
    },
    bild: AktenBild(
      datei: 'linsen/baum.webp',
      breite: 330,
      hoehe: 257,
      text: 'Die Pferdekopfeiche bei Ivenack.',
      herkunft: 'Radomianin, CC BY-SA 4.0',
      url: 'https://commons.wikimedia.org/wiki/File:Pferdekopfeiche%2C_Ivenack'
          '%2C_NW_view.jpg',
    ),
  ),
  Linse(
    slug: 'zahl',
    titel: 'Die Zahl',
    kurz: 'Werkzeug und Geheimnis',
    emoji: '🔢',
    ordnung: 130,
    texte: {
      'materie':
          'Mit Zahlen berechnet man Brücken, Wetter und Wahlergebnisse. Man '
              'kann damit auch täuschen, wenn eine Kurve nicht bei null beginnt. '
              'Primzahlen schützen deine Nachrichten im Netz.',
      'energie':
          'In der Numerologie hat jede Zahl einen Charakter, vom Geburtstag '
              'bis zum Namen. Nimm es als Anstoß zum Nachdenken über dich, nicht '
              'als Urteil.',
      'vorhang': 'Die 13 fehlt in manchem Hochhaus, die 666 gilt als Zahl des '
          'Tieres. Wer lange genug sucht, findet seine Lieblingszahl '
          'überall. Das liegt auch daran, wie unser Gehirn Muster liebt.',
      'ursprung':
          'Die ältesten Schriftzeichen der Welt waren Zahlen für Gerste und '
              'Schafe. Den Kreis mit 360 Grad und die Stunde mit 60 Minuten '
              'verdanken wir Mesopotamien.',
    },
    wege: {
      'energie': Verweis(
        'Heilige Geometrie',
        'artikel',
        'ene_047',
      ),
      'vorhang': Verweis(
        'Die Zahl 13',
        'symbol',
        'zahl_13',
      ),
    },
    bild: AktenBild(
      datei: 'linsen/zahl.webp',
      breite: 960,
      hoehe: 665,
      text: 'Die Tontafel Plimpton 322 mit Zahlenreihen aus Babylon.',
      herkunft: 'Unbekannt, gemeinfrei',
      url: 'https://commons.wikimedia.org/wiki/File:Plimpton_322.jpg',
    ),
  ),
  Linse(
    slug: 'auge',
    titel: 'Das Auge',
    kurz: 'Sehen und gesehen werden',
    emoji: '👁️',
    ordnung: 140,
    texte: {
      'materie': 'Dein Auge sieht nur in der Mitte scharf, den Rest ergänzt das '
          'Gehirn. In jedem Auge gibt es eine Stelle, an der du blind bist, '
          'ohne es zu merken. Kameras erkennen heute Gesichter auf der '
          'Straße.',
      'energie':
          'Das dritte Auge liegt in indischen Lehren zwischen den Brauen. Es '
              'steht für ein Sehen nach innen. Viele richten ihre Aufmerksamkeit '
              'beim Meditieren genau dorthin.',
      'vorhang':
          'Das Auge im Dreieck hing jahrhundertelang in Kirchen und meinte '
              'Gott. Heute denken viele zuerst an Überwachung oder an '
              'Geheimbünde.',
      'ursprung':
          'In Ägypten verlor Horus im Kampf ein Auge, und es wurde geheilt. '
              'Seitdem trug man es als Schutz. Rund ums Mittelmeer hängt bis '
              'heute ein blaues Auge gegen den bösen Blick.',
    },
    wege: {
      'energie': Verweis(
        'Die Chakren: Alte Lehre und neue Farben',
        'artikel',
        'ene_009',
      ),
      'vorhang': Verweis(
        'Das Auge der Vorsehung',
        'symbol',
        'auge_vorsehung',
      ),
      'ursprung': Verweis(
        'Das Horusauge',
        'symbol',
        'horusauge',
      ),
    },
    bild: AktenBild(
      datei: 'linsen/auge.webp',
      breite: 1216,
      hoehe: 912,
      text: 'Ein Amulett mit dem Auge des Horus, rund 2.500 Jahre alt.',
      herkunft: 'Metropolitan Museum, CC0',
      url: 'https://commons.wikimedia.org/wiki/File:Faience_Wedjat-eye_amulet_'
          'MET_DP121843.jpg',
    ),
  ),
  Linse(
    slug: 'klang',
    titel: 'Der Klang',
    kurz: 'Luft, die etwas mit uns macht',
    emoji: '🎵',
    ordnung: 150,
    texte: {
      'materie':
          'Schall ist nichts als Druck, der sich durch Luft, Wasser oder '
              'Stein bewegt. In Luft schafft er rund 340 Meter in der Sekunde. '
              'Im leeren Weltraum ist es still.',
      'energie':
          'Mit Mantras, Trommeln und Schalen bringen Menschen sich in Ruhe '
              'oder in Trance. Dass 432 Hertz heilsamer wären als 440, ist nicht '
              'nachgewiesen. Schön klingen darf es trotzdem.',
      'vorhang':
          'Musik verkauft, treibt an und tröstet. In Läden läuft sie nicht '
              'zufällig. Auch Märsche und Parolen wirken, weil viele im selben '
              'Takt leichter zusammenhalten.',
      'ursprung': 'Im Anfang war das Wort, sagt die Bibel. In Indien beginnt die '
          'Welt mit der Silbe Om. Flöten aus Knochen und Elfenbein, gefunden '
          'auf der Schwäbischen Alb, sind rund 40.000 Jahre alt.',
    },
    wege: {
      'energie': Verweis(
        'Klang: Schalen, 432 Hertz und Solfeggio',
        'artikel',
        'ene_037',
      ),
    },
    bild: AktenBild(
      datei: 'linsen/klang.webp',
      breite: 1216,
      hoehe: 786,
      text:
          'Eine Flöte aus Geierknochen vom Hohle Fels, etwa 40.000 Jahre alt.',
      herkunft: 'Tomatenpflanze, CC BY-SA 4.0',
      url: 'https://commons.wikimedia.org/wiki/File:Fl%C3%B6te_aus_G%C3%A4nseg'
          'eierknochen_vom_Hohle_Fels_im_urmu.jpg',
    ),
  ),
  Linse(
    slug: 'traum',
    titel: 'Der Traum',
    kurz: 'Jede Nacht eine andere Welt',
    emoji: '💤',
    ordnung: 160,
    texte: {
      'materie':
          'Wir träumen jede Nacht, am lebhaftesten im REM-Schlaf, wenn sich '
              'die Augen schnell bewegen. Der Körper ist dabei wie gelähmt. Das '
              'meiste vergessen wir in den ersten Minuten nach dem Aufwachen.',
      'energie':
          'Wer morgens sofort aufschreibt, was noch da ist, erinnert sich '
              'bald an mehr. Manche lernen sogar, im Traum zu merken, dass sie '
              'träumen.',
      'vorhang': 'Freud sah im Traum den Weg zum Unbewussten. Firmen haben '
          'versucht, mit Klängen Werbung in den Schlaf zu bringen. Forscher '
          'verlangten danach klare Regeln.',
      'ursprung':
          'Im Gilgamesch-Epos kündigen Träume an, was kommt. Die Griechen '
              'schliefen im Tempel, um von einem Gott geheilt zu werden. Für '
              'viele Völker ist die Traumwelt genauso wirklich wie der Tag.',
    },
    wege: {
      'energie': Verweis(
        'Luzides Träumen: Wach im eigenen Traum',
        'artikel',
        'ene_004',
      ),
      'ursprung': Verweis(
        'Das Gilgamesch-Epos',
        'lehre',
        'gilgamesch',
      ),
    },
    bild: AktenBild(
      datei: 'linsen/traum.webp',
      breite: 1216,
      hoehe: 985,
      text: 'Der Nachtmahr von Johann Heinrich Füssli, 1781.',
      herkunft: 'Johann Heinrich Füssli, gemeinfrei',
      url: 'https://commons.wikimedia.org/wiki/File:John_Henry_Fuseli_-_The_Ni'
          'ghtmareFXD.jpg',
    ),
  ),
];
