// Stations of the timeline, ordered by year. The same texts are written to
// ursprung_timeline (migration v172) so that the library can quote them.

import '../akten/akten_modell.dart';
import '../erklaert/erklaert_modell.dart' show Verweis;
import 'zeitleiste_modell.dart';

ZeitEintrag? zeitEintrag(String id) {
  for (final e in zeitleiste) {
    if (e.id == id) return e;
  }
  return null;
}

const zeitleiste = <ZeitEintrag>[
  ZeitEintrag(
    id: 'urknall',
    gruppe: 'Weltall und Erde',
    jahr: -13800000000.0,
    wann: 'vor rund 13,8 Milliarden Jahren',
    titel: 'Der Urknall',
    kurz: 'Alles, was es gibt, war einmal unvorstellbar dicht und heiß.',
    text: 'Das Weltall dehnt sich aus. Rechnet man zurück, kommt man zu einem '
        'Anfang, an dem alles dicht beisammen und sehr heiß war. Rund '
        '380.000 Jahre danach wurde das Licht frei. Es ist bis heute '
        'unterwegs und lässt sich messen. Das Bild zeigt es als Karte des '
        'ganzen Himmels.\n\nWas davor war und warum es überhaupt etwas gibt, '
        'kann die Physik nicht sagen. Genau dort beginnen auch die '
        'Schöpfungsgeschichten der Völker.',
    quellen: [
      AktenQuelle(
          'Europäische Weltraumagentur: Planck und das erste Licht',
          'https://sci.esa.int/web/planck'),
    ],
    bilder: [
      AktenBild(
        datei: 'lektionen/u-01.webp',
        breite: 1216,
        hoehe: 608,
        text:
            'Das älteste Licht des Weltalls als Karte des ganzen Himmels. '
            'Rot ist es eine Spur wärmer, blau eine Spur kälter.',
        herkunft: 'ESA, Planck Collaboration, CC BY 4.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Cosmic_Microwave_Backgro'
            'und_(CMB).jpeg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'erste-sterne',
    gruppe: 'Weltall und Erde',
    jahr: -13500000000.0,
    wann: 'vor rund 13,5 Milliarden Jahren',
    titel: 'Die ersten Sterne',
    kurz: 'Nach langer Dunkelheit ging im Weltall das Licht an.',
    text: 'Am Anfang gab es fast nur Wasserstoff und Helium. Die Schwerkraft '
        'zog die Gase zusammen, bis die ersten Sterne zündeten. In ihrem '
        'Inneren entstanden Kohlenstoff, Sauerstoff und Eisen. Als die '
        'Sterne vergingen, verteilten sie diese Stoffe im All.\n\nDas Eisen '
        'in deinem Blut und der Sauerstoff, den du atmest, stammen aus '
        'solchen Sternen. Jeder kleine rote Punkt auf dem Bild des '
        'Webb-Teleskops ist eine ganze Galaxie aus früher Zeit.',
    quellen: [
      AktenQuelle(
          'NASA: Das Webb-Teleskop und die ersten Sterne',
          'https://science.nasa.gov/mission/webb/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/jwst.webp',
        breite: 1192,
        hoehe: 1216,
        text:
            'Das erste tiefe Bild des Webb-Teleskops von 2022. Fast jeder '
            'Punkt ist eine Galaxie.',
        herkunft: 'NASA, ESA, CSA, and STScI, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Webb%27s_First_Deep_Fiel'
            'd.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'sonne-erde',
    gruppe: 'Weltall und Erde',
    jahr: -4570000000.0,
    wann: 'vor rund 4,6 Milliarden Jahren',
    titel: 'Sonne und Erde entstehen',
    kurz: 'Aus einer Scheibe aus Staub wurden Sonne und Planeten.',
    text: 'Eine Wolke aus Gas und Staub fiel in sich zusammen und drehte sich '
        'zu einer Scheibe. In der Mitte zündete die Sonne. Aus den Klumpen '
        'ringsum wurden die Planeten. Die ältesten Körnchen in Meteoriten '
        'sind 4,567 Milliarden Jahre alt.\n\nSo eine Scheibe kann man heute '
        'bei anderen Sternen sehen. Das Bild zeigt den jungen Stern HL '
        'Tauri. In den dunklen Ringen entstehen wahrscheinlich gerade '
        'Planeten.',
    quellen: [
      AktenQuelle(
          'Europäische Südsternwarte: Planeten im Entstehen',
          'https://www.eso.org/public/germany/news/eso1436/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/hltau.webp',
        breite: 1216,
        hoehe: 1216,
        text:
            'Die Scheibe um den jungen Stern HL Tauri, aufgenommen mit der '
            'Anlage ALMA in Chile.',
        herkunft: 'ALMA (ESO/NAOJ/NRAO), CC BY 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:HL_Tau_protoplanetary_di'
            'sk.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'mond',
    gruppe: 'Weltall und Erde',
    jahr: -4500000000.0,
    wann: 'vor rund 4,5 Milliarden Jahren',
    titel: 'Der Mond entsteht',
    kurz: 'Ein Zusammenstoß gab der Erde ihren Begleiter.',
    text: 'Die Steine, die Astronauten vom Mond mitbrachten, ähneln den '
        'Gesteinen der Erde sehr. Die meisten Fachleute gehen deshalb davon '
        'aus, dass ein Himmelskörper von der Größe des Mars mit der jungen '
        'Erde zusammenstieß. Aus den Trümmern wurde der Mond.\n\nEr hält die '
        'Erdachse ruhig. Ohne ihn würden die Jahreszeiten stark schwanken.',
    quellen: [
      AktenQuelle(
          'NASA: Wie der Mond entstand',
          'https://science.nasa.gov/moon/formation/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/mond.webp',
        breite: 1216,
        hoehe: 1155,
        text:
            'Der Vollmond von der Erde aus.',
        herkunft: 'Gregory H. Revera, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:FullMoon2010.jpg',
      ),
    ],
    verweise: [
      Verweis(
          'Sternenhimmel heute',
          'werkzeug',
          'ursprung/Sternenhimmel heute'),
    ],
  ),
  ZeitEintrag(
    id: 'erstes-leben',
    gruppe: 'Weltall und Erde',
    jahr: -3500000000.0,
    wann: 'vor mindestens 3,5 Milliarden Jahren',
    titel: 'Das erste Leben',
    kurz: 'Winzige Lebewesen bauten Schichten aus Stein.',
    text: 'Die ältesten sicheren Spuren des Lebens sind Stromatolithen. So '
        'heißen Steine aus vielen dünnen Lagen, die von Matten aus '
        'Kleinstlebewesen gebaut wurden. Einige in Westaustralien sind rund '
        '3,5 Milliarden Jahre alt.\n\nAn der Küste bei Shark Bay wachsen '
        'solche Matten noch heute. Wie aus Stoffen ohne Leben das erste '
        'Lebewesen wurde, ist offen.',
    quellen: [
      AktenQuelle(
          'UNESCO: Shark Bay in Westaustralien',
          'https://whc.unesco.org/en/list/578/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/stromatolith.webp',
        breite: 1216,
        hoehe: 857,
        text:
            'Ein Stromatolith aus Westaustralien, rund 3,5 Milliarden Jahre '
            'alt.',
        herkunft: 'Didier Descouens, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Stromatolithe_Pal%C3%A9o'
            'arch%C3%A9en_-_MNHT.PAL.2009.10.1.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'sauerstoff',
    gruppe: 'Weltall und Erde',
    jahr: -2400000000.0,
    wann: 'vor rund 2,4 Milliarden Jahren',
    titel: 'Die Luft bekommt Sauerstoff',
    kurz: 'Kleine grüne Lebewesen veränderten den ganzen Planeten.',
    text: 'Lange gab es in der Luft keinen Sauerstoff. Dann lernten winzige '
        'Lebewesen im Meer, aus Sonnenlicht Kraft zu gewinnen. Dabei gaben '
        'sie Sauerstoff ab. Zuerst rostete damit das Eisen im Meerwasser. '
        'Daraus wurden die rot gestreiften Gesteine auf dem Bild. Später '
        'sammelte sich der Sauerstoff in der Luft.\n\nFür viele damalige '
        'Lebewesen war das Gas giftig. Für uns ist es der Grund, dass wir '
        'atmen.',
    quellen: [
      AktenQuelle(
          'Lyons und andere 2014: Der Aufstieg des Sauerstoffs',
          'https://doi.org/10.1038/nature13068'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/baendererz.webp',
        breite: 1000,
        hoehe: 664,
        text:
            'Gebändertes Eisenerz in der Dales-Schlucht in Westaustralien.',
        herkunft: 'Graeme Churchard, CC BY 2.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Banded_iron_formation_Da'
            'les_Gorge.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'kambrium',
    gruppe: 'Weltall und Erde',
    jahr: -520000000.0,
    wann: 'vor rund 520 Millionen Jahren',
    titel: 'Die große Vielfalt der Tiere',
    kurz: 'In kurzer Zeit tauchen Augen, Beine und Panzer auf.',
    text: 'In Gesteinen aus der Zeit des Kambriums finden sich plötzlich viele '
        'verschiedene Tiere. Manche sahen aus wie nichts, was heute lebt. '
        'Anomalocaris war mit seinen Greifarmen und großen Augen einer der '
        'ersten großen Jäger im Meer.\n\nPlötzlich heißt hier: im Lauf von '
        'etwa 20 Millionen Jahren. Warum es gerade da geschah, wird noch '
        'erforscht. Mehr Sauerstoff im Wasser spielte wohl mit.',
    quellen: [
      AktenQuelle(
          'Smithsonian: Die Kambrische Explosion',
          'https://naturalhistory.si.edu/education/teaching-resources/life-sc'
          'ience/early-life-earth-animal-origins'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/anomalocaris.webp',
        breite: 855,
        hoehe: 1216,
        text:
            'Versteinerter Anomalocaris aus Kanada.',
        herkunft: 'Chris Woodrich, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Anomalocaris_canadensis_'
            '(TMP_2023.003.0003),_Royal_Tyrrell_Museum,_Drumheller,_Alberta,_'
            '2025-07-13.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'dinosaurier-ende',
    gruppe: 'Weltall und Erde',
    jahr: -66000000.0,
    wann: 'vor 66 Millionen Jahren',
    titel: 'Das Ende der Dinosaurier',
    kurz: 'Ein Brocken aus dem All traf die Erde bei Mexiko.',
    text: 'In vielen Ländern liegt im Gestein dieselbe dünne Schicht Ton. '
        'Darin steckt viel Iridium, das auf der Erde selten ist und in '
        'Meteoriten häufig. 1980 schlossen Luis und Walter Alvarez daraus '
        'auf einen Einschlag. Später fand man den Krater bei Chicxulub in '
        'Mexiko, rund 180 Kilometer groß.\n\nRauch und Staub nahmen das '
        'Licht. Drei Viertel aller Arten starben aus. Kleine Säugetiere '
        'überlebten und hatten nun Platz. Auch die Vögel sind Nachkommen der '
        'Dinosaurier.',
    quellen: [
      AktenQuelle(
          'Alvarez und andere 1980: Ein Einschlag als Ursache',
          'https://doi.org/10.1126/science.208.4448.1095'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/chicxulub.webp',
        breite: 715,
        hoehe: 799,
        text:
            'Karte der Halbinsel Yucatán nach Radardaten der NASA. Die '
            'gestrichelte Linie folgt dem Rand des Kraters von Chicxulub.',
        herkunft: 'NASA/JPL-Caltech, modified b, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Yucatan_chix_crater.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'laetoli',
    gruppe: 'Frühe Menschen',
    jahr: -3660000.0,
    wann: 'vor 3,66 Millionen Jahren',
    titel: 'Fußspuren in der Asche',
    kurz: 'Unsere Vorfahren gingen schon aufrecht.',
    text: 'In Laetoli im heutigen Tansania fiel Vulkanasche, und Regen machte '
        'sie weich. Mehrere Wesen liefen darüber. Dann wurde alles '
        'zugedeckt. 1978 fand das Team von Mary Leakey die Spuren: Ferse, '
        'Fußgewölbe und ein großer Zeh, der nach vorn zeigt.\n\nDie Wesen '
        'hatten ein kleines Gehirn und gingen trotzdem auf zwei Beinen wie '
        'wir. Das aufrechte Gehen kam also lange vor dem großen Kopf.',
    quellen: [
      AktenQuelle(
          'Masao und andere 2016: Neue Fußspuren in Laetoli',
          'https://doi.org/10.7554/eLife.19568'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/laetoli.webp',
        breite: 667,
        hoehe: 1000,
        text:
            'Fußspuren in Laetoli, freigelegt 2015.',
        herkunft: 'Fidelis T Masao and colleagues, CC BY 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Test-pit_L8_at_Laetoli_S'
            'ite_S.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'steinwerkzeuge',
    gruppe: 'Frühe Menschen',
    jahr: -3300000.0,
    wann: 'vor rund 3,3 Millionen Jahren',
    titel: 'Die ersten Werkzeuge',
    kurz: 'Jemand schlug Stein gegen Stein und bekam eine Klinge.',
    text: 'Am Turkana-See in Kenia lagen bearbeitete Steine, die 3,3 Millionen '
        'Jahre alt sind. Damals gab es die Gattung Mensch noch gar nicht, '
        'jedenfalls kennt man keine Knochen aus dieser Zeit. Später, vor '
        'rund 2,6 Millionen Jahren, werden solche einfachen Geröllwerkzeuge '
        'häufig.\n\nMit einer scharfen Kante konnte man Fleisch schneiden '
        'und Knochen öffnen. Die Form blieb eine Million Jahre fast gleich.',
    quellen: [
      AktenQuelle(
          'Harmand und andere 2015: Werkzeuge aus Lomekwi',
          'https://doi.org/10.1038/nature14464'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/geroellgeraet.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Ein einfaches Werkzeug aus der Olduvai-Schlucht. Wenige Schläge '
            'gaben dem Stein eine scharfe Kante.',
        herkunft: 'Archaeomoonwalker, CC BY 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Olduvai_Chopper.JPG',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'lucy',
    gruppe: 'Frühe Menschen',
    jahr: -3200000.0,
    wann: 'vor rund 3,2 Millionen Jahren',
    titel: 'Lucy',
    kurz: 'Ein Skelett aus Äthiopien, benannt nach einem Lied der Beatles.',
    text: '1974 fand das Team von Donald Johanson in Äthiopien Teile eines '
        'Skeletts. Am Abend lief im Lager das Lied „Lucy in the Sky with '
        'Diamonds“. So bekam der Fund seinen Namen. In Äthiopien heißt sie '
        'Dinkinesh, das bedeutet „du bist wunderbar“.\n\nLucy war etwa einen '
        'Meter groß. Sie ging aufrecht und konnte wahrscheinlich noch gut '
        'klettern. Ihr Original liegt in Addis Abeba.',
    quellen: [
      AktenQuelle(
          'UNESCO: Das untere Tal des Awash',
          'https://whc.unesco.org/en/list/10/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/lucy.webp',
        breite: 504,
        hoehe: 1216,
        text:
            'Die gefundenen Knochen von Lucy als Nachbildung. Etwa zwei '
            'Fünftel des Skeletts sind erhalten.',
        herkunft: '120, CC BY 2.5, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Reconstruction_of_the_fo'
            'ssil_skeleton_of_%22Lucy%22_the_Australopithecus_afarensis.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'turkana-junge',
    gruppe: 'Frühe Menschen',
    jahr: -1500000.0,
    wann: 'vor rund 1,5 Millionen Jahren',
    titel: 'Der Junge vom Turkana-See',
    kurz: 'Fast ein ganzes Skelett, gebaut wie wir.',
    text: 'In Kenia fand Kamoya Kimeu 1984 das Skelett eines Jungen, der mit '
        'etwa neun Jahren starb. Er gehörte zu einer Menschenart, die man '
        'Homo erectus nennt. Vom Hals abwärts sieht er uns sehr ähnlich: '
        'lange Beine, schmale Hüfte, gut zum weiten Laufen.\n\nMenschen '
        'seiner Art waren die ersten, die Afrika verließen. Ihre Spuren '
        'findet man bis nach Java.',
    quellen: [
      AktenQuelle(
          'UNESCO: Die Nationalparks am Turkana-See',
          'https://whc.unesco.org/en/list/801/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/turkana.webp',
        breite: 426,
        hoehe: 1216,
        text:
            'Das Skelett des Jungen vom Turkana-See in einem Museum.',
        herkunft: 'Claire Houck, CC BY-SA 2.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Turkana_Boy.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'feuer',
    gruppe: 'Frühe Menschen',
    jahr: -1000000.0,
    wann: 'vor rund einer Million Jahren',
    titel: 'Das Feuer',
    kurz: 'Licht, Wärme und gekochtes Essen.',
    text: 'Tief in der Wonderwerk-Höhle in Südafrika fanden Forscher Asche von '
        'Pflanzen und angebrannte Knochen in einer Schicht, die rund eine '
        'Million Jahre alt ist. So weit drinnen kann kein Blitz ein Feuer '
        'entfacht haben.\n\nFeuer hielt Raubtiere fern und machte Nahrung '
        'weich. Vor allem schenkte es den Abend: Man saß zusammen. Viele '
        'vermuten, dass dort das Erzählen begann.',
    quellen: [
      AktenQuelle(
          'Berna und andere 2012: Feuer in der Wonderwerk-Höhle',
          'https://doi.org/10.1073/pnas.1117620109'),
    ],
  ),
  ZeitEintrag(
    id: 'neandertaler',
    gruppe: 'Frühe Menschen',
    jahr: -430000.0,
    wann: 'vor rund 430.000 bis 40.000 Jahren',
    titel: 'Die Neandertaler',
    kurz: 'Keine plumpen Keulenträger, sondern unsere nächsten Verwandten.',
    text: '1856 fanden Arbeiter im Neandertal bei Düsseldorf Knochen, die '
        'niemand einordnen konnte. Heute weiß man viel: Neandertaler jagten '
        'gemeinsam, pflegten Verletzte, machten Kleber aus Birkenrinde und '
        'trugen Schmuck.\n\nSie trafen auf unsere Vorfahren und bekamen mit '
        'ihnen Kinder. Menschen, deren Familien nicht allein aus Afrika '
        'stammen, tragen bis heute etwa zwei Prozent ihres Erbguts in sich.',
    quellen: [
      AktenQuelle(
          'Green und andere 2010: Das Erbgut der Neandertaler',
          'https://doi.org/10.1126/science.1188021'),
      AktenQuelle(
          'Neanderthal Museum in Mettmann',
          'https://www.neanderthal.de/de/start.html'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/neandertaler.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Das Schädeldach aus dem Neandertal, gefunden 1856. Nach ihm ist '
            'die Menschenart benannt.',
        herkunft: 'Eunostos, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Calotte_cr%C3%A2nienne,_'
            'type_de_l%27esp%C3%A8ce_Homo_neanderthalensis,_vall%C3%A9e_de_N%'
            'C3%A9ander.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'homo-sapiens',
    gruppe: 'Frühe Menschen',
    jahr: -300000.0,
    wann: 'vor rund 300.000 Jahren',
    titel: 'Unsere eigene Art',
    kurz: 'Die bisher ältesten Knochen von Menschen wie uns.',
    text: 'In Jebel Irhoud in Marokko fand man Schädel, deren Gesicht fast '
        'aussieht wie das heutiger Menschen. Nur der Hinterkopf ist '
        'länglicher. Mehrere Messungen ergaben ein Alter von rund 300.000 '
        'Jahren.\n\nDavor hielt man Ostafrika für die alleinige Wiege. Heute '
        'denken viele, dass unsere Art in mehreren Gegenden Afrikas zugleich '
        'entstand und sich immer wieder mischte.',
    quellen: [
      AktenQuelle(
          'Hublin und andere 2017: Neue Funde aus Jebel Irhoud',
          'https://doi.org/10.1038/nature22336'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/irhoud.webp',
        breite: 1143,
        hoehe: 1216,
        text:
            'Schädel aus Jebel Irhoud in Marokko, ausgestellt in einem '
            'Museum in Washington.',
        herkunft: 'Jonathan Chen, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Jebel_Irhoud-1_NMNH.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'schoeninger-speere',
    gruppe: 'Frühe Menschen',
    jahr: -200000.0,
    wann: 'vor rund 200.000 Jahren',
    titel: 'Die Speere von Schöningen',
    kurz: 'Die ältesten vollständigen Jagdwaffen der Welt kommen aus '
        'Niedersachsen.',
    text: 'In einem Tagebau bei Helmstedt lagen Speere aus Fichte und Kiefer '
        'zwischen den Knochen vieler Wildpferde. Sie sind so gut geschnitzt, '
        'dass man mit Nachbauten weit und genau werfen kann.\n\nLange galten '
        'sie als 300.000 bis 400.000 Jahre alt. Eine neue Messung von 2025 '
        'kommt auf rund 200.000 Jahre. Wer so etwas baut, plant voraus und '
        'jagt gemeinsam.',
    quellen: [
      AktenQuelle(
          'Hutson und andere 2025: Das neue Alter der Speere',
          'https://doi.org/10.1126/sciadv.adv0752'),
      AktenQuelle(
          'Leder und andere 2024: Das Holzhandwerk von Schöningen',
          'https://doi.org/10.1073/pnas.2320484121'),
      AktenQuelle(
          'Forschungsmuseum Schöningen',
          'https://forschungsmuseum-schoeningen.de/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/schoeningen.webp',
        breite: 944,
        hoehe: 1216,
        text:
            'Speere und Wurfhölzer aus Schöningen.',
        herkunft: 'Matthias Vogel, CC BY 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Sch%C3%B6ningen_wooden_a'
            'rtifacts_Lower_Palaeolithic.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'blombos',
    gruppe: 'Frühe Menschen',
    jahr: -75000.0,
    wann: 'vor rund 75.000 Jahren',
    titel: 'Das erste Muster',
    kurz: 'Ein Stück Ocker mit eingeritzten Kreuzen.',
    text: 'In der Blombos-Höhle an der Küste Südafrikas lag ein roter Stein '
        'mit einem sauber eingeritzten Muster. Dazu kamen durchbohrte '
        'Schneckenhäuser, die jemand als Kette trug, und eine Muschel mit '
        'angerührter Farbe.\n\nFür das Überleben braucht man das nicht. '
        'Jemand wollte etwas zeigen. Was das Muster hieß, werden wir nie '
        'erfahren.',
    quellen: [
      AktenQuelle(
          'UNESCO: Die Entstehung des modernen menschlichen Verhaltens',
          'https://whc.unesco.org/en/list/1723/'),
      AktenQuelle(
          'Henshilwood und andere 2018: Eine Zeichnung aus Blombos',
          'https://doi.org/10.1038/s41586-018-0514-3'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/blombos.webp',
        breite: 800,
        hoehe: 1200,
        text:
            'Die Blombos-Höhle an der Küste Südafrikas.',
        herkunft: 'Vincent Mourre / Inrap, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Blombos.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'toba',
    gruppe: 'Weltall und Erde',
    jahr: -74000.0,
    wann: 'vor rund 74.000 Jahren',
    titel: 'Der Ausbruch des Toba',
    kurz: 'Der stärkste Vulkanausbruch, seit es uns gibt.',
    text: 'Auf Sumatra brach ein Vulkan mit unvorstellbarer Kraft aus. Zurück '
        'blieb ein Loch von 100 Kilometern Länge. Heute liegt darin der '
        'Tobasee.\n\nLange hieß es, dabei sei die Menschheit fast '
        'ausgestorben. Ausgrabungen in Indien und Südafrika zeigen aber, '
        'dass Menschen dort vor und nach dem Ascheregen weiterlebten.',
    quellen: [
      AktenQuelle(
          'Smith und andere 2018: Menschen in Südafrika überstanden den Toba',
          'https://doi.org/10.1038/nature25967'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/toba.webp',
        breite: 1216,
        hoehe: 810,
        text:
            'Der Tobasee auf Sumatra liegt im Krater des alten Vulkans.',
        herkunft: 'Bisajunisa, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Lake_Toba_and_the_surrou'
            'nding_hills.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'sulawesi',
    gruppe: 'Frühe Menschen',
    jahr: -51200.0,
    wann: 'vor mindestens 51.200 Jahren',
    titel: 'Die ältesten bekannten Bilder',
    kurz: 'Ein Wildschwein und drei Gestalten in einer Höhle in Indonesien.',
    text: 'Auf der Insel Sulawesi malten Menschen Hände und Tiere an '
        'Höhlenwände. In der Höhle Leang Karampuang steht ein Schwein neben '
        'drei Figuren, die halb Mensch und halb etwas anderes sind. Es wirkt '
        'wie eine Szene aus einer Geschichte.\n\nGemessen wurde der Kalk, '
        'der sich über das Bild gelegt hat. Er ist mindestens 51.200 Jahre '
        'alt. Das Foto zeigt Hände aus einer anderen Höhle der Gegend.',
    quellen: [
      AktenQuelle(
          'Oktaviana und andere 2024: Erzählende Höhlenkunst auf Sulawesi',
          'https://doi.org/10.1038/s41586-024-07541-7'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/sulawesi.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Hände in der Höhle Pettakere auf Sulawesi. Die Farbe wurde um '
            'die aufgelegte Hand gesprüht.',
        herkunft: 'Cahyo, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Hands_in_Pettakere_Cave.'
            'jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'australien',
    gruppe: 'Frühe Menschen',
    jahr: -50000.0,
    wann: 'vor mindestens 50.000 Jahren',
    titel: 'Menschen erreichen Australien',
    kurz: 'Sie mussten mit Booten über das offene Meer.',
    text: 'Auch in der Eiszeit, als das Meer viel tiefer lag, war Australien '
        'nie mit Asien verbunden. Die ersten Menschen dort waren also '
        'Seefahrer. Im Felsdach Madjedbebe fanden sich Werkzeuge und Farbe, '
        'deren Alter auf bis zu 65.000 Jahre bestimmt wurde. Über diese Zahl '
        'wird gestritten, 50.000 Jahre gelten als sicher.\n\nDie Nachkommen '
        'dieser Menschen leben bis heute dort. Sie sagen von sich selbst, '
        'dass sie schon immer da waren.',
    quellen: [
      AktenQuelle(
          'Clarkson und andere 2017: Madjedbebe',
          'https://doi.org/10.1038/nature22968'),
      AktenQuelle(
          'UNESCO: Die Willandra-Seen',
          'https://whc.unesco.org/en/list/167/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/mungo.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Der trockene Mungo-See in Australien. An seinem Ufer lebten '
            'schon vor über 40.000 Jahren Menschen.',
        herkunft: 'RegionVisitor90, CC0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Mungo_National_Park,_Mun'
            'go,_New_South_Wales,_2715_-_RV90_-_16_February_2025.jpg',
      ),
    ],
    verweise: [
      Verweis(
          'Die Yolngu',
          'volk',
          'yolngu'),
    ],
  ),
  ZeitEintrag(
    id: 'venus',
    gruppe: 'Frühe Menschen',
    jahr: -39500.0,
    wann: 'vor rund 40.000 Jahren',
    titel: 'Die Frau vom Hohle Fels',
    kurz: 'Die älteste bekannte Figur eines Menschen.',
    text: 'Sie ist nur sechs Zentimeter groß und aus Mammutzahn. Brüste und '
        'Becken sind stark betont, statt eines Kopfes hat sie eine Öse. '
        'Jemand trug sie wohl als Anhänger.\n\nIst sie eine Göttin, ein '
        'Glücksbringer, ein Selbstbild? Aus vielen späteren Jahrtausenden '
        'kennt man ähnliche Figuren in ganz Europa. Erklärt hat sie uns '
        'niemand.',
    quellen: [
      AktenQuelle(
          'Conard 2009: Eine Frauenfigur vom Hohle Fels',
          'https://doi.org/10.1038/nature07995'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/venus.webp',
        breite: 813,
        hoehe: 1216,
        text:
            'Die Frauenfigur vom Hohle Fels.',
        herkunft: 'Ramessos, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:VenusHohlefels2.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'floeten',
    gruppe: 'Frühe Menschen',
    jahr: -39000.0,
    wann: 'vor rund 40.000 Jahren',
    titel: 'Die ersten Flöten',
    kurz: 'In den Höhlen der Schwäbischen Alb wurde Musik gemacht.',
    text: 'Aus dem Flügelknochen eines Geiers schnitzte jemand eine Flöte mit '
        'fünf Löchern. Sie lag in der Höhle Hohle Fels bei Schelklingen, '
        'nicht weit von der ältesten bekannten Frauenfigur. Auch Flöten aus '
        'Schwan und Mammutzahn wurden gefunden.\n\nAuf Nachbauten lassen '
        'sich richtige Melodien spielen. Musik gehört also von Anfang an zu '
        'uns.',
    quellen: [
      AktenQuelle(
          'Conard und andere 2009: Neue Flöten aus der Eiszeit',
          'https://doi.org/10.1038/nature08169'),
      AktenQuelle(
          'Urgeschichtliches Museum Blaubeuren',
          'https://www.urmu.de/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/floete.webp',
        breite: 811,
        hoehe: 1216,
        text:
            'Die Flöte aus dem Flügelknochen eines Gänsegeiers.',
        herkunft: 'Marco Ciaramella, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Super_alte_Fl%C3%B6te.jp'
            'g',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'loewenmensch',
    gruppe: 'Frühe Menschen',
    jahr: -38000.0,
    wann: 'vor rund 40.000 Jahren',
    titel: 'Der Löwenmensch',
    kurz: 'Halb Tier, halb Mensch, geschnitzt aus Mammutzahn.',
    text: 'In einer Höhle bei Ulm lagen Hunderte Splitter aus Elfenbein. Es '
        'dauerte Jahrzehnte, sie zusammenzusetzen. Heraus kam eine Gestalt '
        'mit dem Kopf eines Löwen und dem Körper eines Menschen, 31 '
        'Zentimeter groß.\n\nSo ein Wesen gibt es in der Natur nicht. Jemand '
        'hat es sich vorgestellt und dann geschnitzt, wohl über 300 Stunden '
        'lang. Viele sehen darin ein frühes Zeichen für Glauben oder für die '
        'Reise eines Schamanen.',
    quellen: [
      AktenQuelle(
          'Museum Ulm',
          'https://museumulm.de/'),
      AktenQuelle(
          'UNESCO: Höhlen und Eiszeitkunst der Schwäbischen Alb',
          'https://whc.unesco.org/en/list/1527/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/loewenmensch.webp',
        breite: 684,
        hoehe: 1216,
        text:
            'Der Löwenmensch aus der Höhle Hohlenstein-Stadel.',
        herkunft: 'Dagmar Hollmann, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Loewenmensch1.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'hoehlenmalerei',
    gruppe: 'Frühe Menschen',
    jahr: -36000.0,
    wann: 'vor rund 36.000 bis 17.000 Jahren',
    titel: 'Chauvet und Lascaux',
    kurz: 'Pferde, Löwen und Stiere im Schein von Fackeln.',
    text: 'In der Höhle von Chauvet in Südfrankreich laufen Löwen und '
        'Nashörner über die Wände, gemalt mit Kohle und Schatten. Viel '
        'später entstand Lascaux mit seinen großen Stieren. Dazwischen liegt '
        'mehr Zeit als zwischen Lascaux und uns.\n\nGewohnt hat in diesen '
        'tiefen Gängen niemand. Man ging hinein, um zu malen. Beide Höhlen '
        'sind heute geschlossen, weil der Atem der Besucher den Bildern '
        'schadet. Du kannst aber genaue Nachbauten besuchen.',
    quellen: [
      AktenQuelle(
          'UNESCO: Die Höhle Chauvet',
          'https://whc.unesco.org/en/list/1426/'),
      AktenQuelle(
          'UNESCO: Höhlen im Tal der Vézère',
          'https://whc.unesco.org/en/list/85/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/chauvet.webp',
        breite: 1206,
        hoehe: 1216,
        text:
            'Pferde und Nashörner aus der Höhle von Chauvet, Nachbildung in '
            'einem Museum.',
        herkunft: 'HTO, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Paintings_from_the_Chauv'
            'et_cave_(museum_replica).jpg',
      ),
      AktenBild(
        datei: 'ursprung/zeit/lascaux.webp',
        breite: 720,
        hoehe: 472,
        text:
            'Stiere, Pferde und Hirsche in der Höhle von Lascaux.',
        herkunft: 'EU, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Lascaux_painting.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'white-sands',
    gruppe: 'Frühe Menschen',
    jahr: -22000.0,
    wann: 'vor rund 22.000 Jahren',
    titel: 'Fußspuren in Amerika',
    kurz: 'Kinder liefen hier am Ufer eines Sees.',
    text: 'Im Nationalpark White Sands in New Mexico sind Fußspuren im Boden '
        'erhalten, viele von Kindern und Jugendlichen. In derselben Schicht '
        'lagen Samen, die 21.000 bis 23.000 Jahre alt sind.\n\nFrüher hieß '
        'es, Menschen seien erst vor rund 13.000 Jahren nach Amerika '
        'gekommen. Nach einem Streit über die Samen wurde mit anderen '
        'Verfahren nachgemessen, und das Alter blieb.',
    quellen: [
      AktenQuelle(
          'Bennett und andere 2021: Menschen in Nordamerika während der '
          'Eiszeit',
          'https://doi.org/10.1126/science.abg7586'),
      AktenQuelle(
          'Pigati und andere 2023: Das Alter ist bestätigt',
          'https://doi.org/10.1126/science.adh5007'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/whitesands.webp',
        breite: 1000,
        hoehe: 666,
        text:
            'Menschliche Fußspuren im Nationalpark White Sands.',
        herkunft: 'NPS, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Footprints_of_Human_Adol'
            'escent_and_Teen_(b47488a1-0f52-4d94-9da3-b7b8fea91d0e).JPG',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'traumzeit',
    gruppe: 'Erzählte Vergangenheit',
    jahr: -12000.0,
    wann: 'seit Anbeginn, sagen die Völker Australiens',
    titel: 'Felsbilder und Traumzeit',
    kurz: 'Wie die Völker Australiens ihre Bilder verstehen und was andere '
        'darin sehen.',
    text: 'In Australien sind Felsbilder kein altes Museum. Viele Völker '
        'erzählen, dass Ahnenwesen am Anfang durch das Land zogen und '
        'Flüsse, Berge und Gesetze schufen. Das deutsche Wort Traumzeit '
        'trifft es schlecht, denn diese Zeit ist nicht vorbei. Im Norden der '
        'Kimberley sagen die Worrorra, Wunambal und Ngarinyin, dass die '
        'Wandjina Wolken und Regen bringen und sich selbst auf den Fels '
        'gelegt haben. Die Bilder werden von dafür Berechtigten immer wieder '
        'aufgefrischt.\n\nDie Wandjina haben große Augen und keinen Mund. Im '
        'Kanal der Weltenbibliothek und in vielen Büchern gelten sie deshalb '
        'als Beleg für Besucher aus dem All. Die Menschen, denen die Bilder '
        'gehören, sagen das nicht. Weil ihnen die Wandjina heilig sind, '
        'zeigen wir hier kein Bild davon, sondern die älteren Gwion-Figuren. '
        'Wespennester über solchen Bildern haben ein Alter von rund 12.000 '
        'Jahren ergeben.',
    quellen: [
      AktenQuelle(
          'Finch und andere 2020: Das Alter der Gwion-Bilder',
          'https://doi.org/10.1126/sciadv.aay3922'),
      AktenQuelle(
          'Mowanjum: Kunst und Kultur der Worrorra, Wunambal und Ngarinyin',
          'https://www.mowanjumarts.com/'),
      AktenQuelle(
          'Im Kanal: Höhlenzeichnungen in Australien',
          'https://t.me/weltenbibliothekbilder/1480'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/gwion.webp',
        breite: 1024,
        hoehe: 683,
        text:
            'Gwion-Figuren in der Kimberley in Westaustralien. Manche tragen '
            'hohen Kopfschmuck und Quasten.',
        herkunft: 'TimJN1, CC BY-SA 2.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Bradshaw_rock_paintings.'
            'jpg',
      ),
    ],
    verweise: [
      Verweis(
          'Die Yolngu',
          'volk',
          'yolngu'),
    ],
  ),
  ZeitEintrag(
    id: 'eiszeitende',
    gruppe: 'Weltall und Erde',
    jahr: -9700.0,
    wann: 'um 9.700 v. Chr.',
    titel: 'Das Ende der Eiszeit',
    kurz: 'Das Meer stieg um mehr als hundert Meter.',
    text: 'Als die großen Gletscher schmolzen, verschwanden ganze Landschaften '
        'im Wasser. Zwischen England und Dänemark lag das Doggerland, ein '
        'Land mit Flüssen, Wäldern und Menschen. Fischer holen dort bis '
        'heute Knochen und Werkzeuge aus der Nordsee. Um 6.200 v. Chr. traf '
        'eine Flutwelle aus Norwegen das letzte Stück Land.\n\nVielleicht '
        'leben Erinnerungen an solche Zeiten in den vielen Geschichten von '
        'der großen Flut weiter. Nachweisen lässt sich das nicht.',
    quellen: [
      AktenQuelle(
          'Walker und andere 2020: Doggerland und die große Flutwelle',
          'https://doi.org/10.15184/aqy.2020.49'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/doggerland.webp',
        breite: 1142,
        hoehe: 1216,
        text:
            'So schrumpfte das Doggerland in der heutigen Nordsee. Karte der '
            'Forschungsgruppe von James Walker.',
        herkunft: 'James Walker, Vincent Gaffney,Simon Fitch,Merle Muru, Andrew, '
            'CC BY 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Doggerland.png',
      ),
    ],
    verweise: [
      Verweis(
          'Sintflut-Erzählungen im Vergleich',
          'urzeit',
          'sintflut'),
      Verweis(
          'Versunkene Welten: Atlantis',
          'akte',
          'versunkene_welten/versunkene_welten_atlantis'),
    ],
  ),
  ZeitEintrag(
    id: 'goebekli-tepe',
    gruppe: 'Erste Siedlungen',
    jahr: -9500.0,
    wann: 'um 9.500 v. Chr.',
    titel: 'Göbekli Tepe',
    kurz: 'Riesige Pfeiler, gebaut von Jägern und Sammlern.',
    text: 'Auf einem Hügel im Südosten der Türkei stehen Kreise aus '
        'Steinpfeilern, bis zu fünfeinhalb Meter hoch. Füchse, Schlangen, '
        'Kraniche und Skorpione sind hineingemeißelt. Die Erbauer kannten '
        'weder Ackerbau noch Töpfe noch Metall.\n\nFrüher dachte man, erst '
        'kamen die Dörfer und dann die Tempel. Der Ausgräber Klaus Schmidt '
        'drehte das um: Vielleicht kamen Menschen für ein Fest oder einen '
        'Kult zusammen und wurden deshalb sesshaft. Inzwischen fand man dort '
        'auch Wohnhäuser. Erst ein kleiner Teil ist ausgegraben.',
    quellen: [
      AktenQuelle(
          'UNESCO: Göbekli Tepe',
          'https://whc.unesco.org/en/list/1572/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/goebekli.webp',
        breite: 1216,
        hoehe: 808,
        text:
            'Der Steinkreis von Göbekli Tepe während der Grabung.',
        herkunft: 'Teomancimit, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:G%C3%B6bekli_Tepe,_Urfa.'
            'jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'ackerbau',
    gruppe: 'Erste Siedlungen',
    jahr: -9000.0,
    wann: 'ab etwa 9.500 v. Chr.',
    titel: 'Der Ackerbau',
    kurz: 'Aus wildem Gras wurde Brot.',
    text: 'Im Bogen zwischen Jordan, Südosttürkei und Euphrat wuchs wildes '
        'Getreide wie Einkorn und Emmer. Menschen sammelten es lange, bevor '
        'sie es aussäten. Nach und nach wählten sie Ähren, deren Körner '
        'nicht von selbst abfallen. Das gelang unabhängig davon auch in '
        'China mit Reis und Hirse und in Mexiko mit Mais.\n\nDas neue Leben '
        'ernährte mehr Menschen. Es brachte aber auch mehr Arbeit, '
        'einseitiges Essen und neue Krankheiten.',
    quellen: [
      AktenQuelle(
          'Zeder 2011: Die Ursprünge des Ackerbaus im Nahen Osten',
          'https://doi.org/10.1086/659307'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/einkorn.webp',
        breite: 480,
        hoehe: 640,
        text:
            'Einkorn, eines der ersten Getreide.',
        herkunft: 'CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Triticum_monococcum0.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'jericho',
    gruppe: 'Erste Siedlungen',
    jahr: -8000.0,
    wann: 'um 8.000 v. Chr.',
    titel: 'Der Turm von Jericho',
    kurz: 'Neun Meter hoch und rund 10.000 Jahre alt.',
    text: 'An einer Quelle in der Nähe des Toten Meeres bauten Menschen eine '
        'Mauer und einen Turm aus Stein. Innen führt eine Treppe mit 22 '
        'Stufen nach oben. Es ist eines der ältesten hohen Bauwerke der '
        'Welt.\n\nWar er ein Schutz gegen Feinde oder gegen Überschwemmung, '
        'oder ein Ort, um die Sonne zu beobachten? Darüber gibt es '
        'verschiedene Meinungen.',
    quellen: [
      AktenQuelle(
          'UNESCO: Das alte Jericho',
          'https://whc.unesco.org/en/list/1687/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/jericho.webp',
        breite: 746,
        hoehe: 1000,
        text:
            'Der Turm von Jericho.',
        herkunft: 'Salamandra123, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Ziko.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'ain-ghazal',
    gruppe: 'Erste Siedlungen',
    jahr: -7200.0,
    wann: 'um 7.200 v. Chr.',
    titel: 'Die Gesichter von Ain Ghazal',
    kurz: 'Große Figuren aus Gips mit Augen aus Teer.',
    text: 'Bei Bauarbeiten in Amman kamen 1983 mehr als dreißig Figuren aus '
        'Gips zum Vorschein. Sie waren sorgfältig in Gruben gelegt worden. '
        'Ihre Augen aus schwarzem Bitumen schauen dich noch heute '
        'an.\n\nManche haben zwei Köpfe auf einem Körper. Ob sie Ahnen '
        'zeigen oder Götter, weiß niemand.',
    quellen: [
      AktenQuelle(
          'Smithsonian: Die Figuren von Ain Ghazal',
          'https://asia-archive.si.edu/exhibition/preserving-ancient-statues-'
          'from-jordan/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/ainghazal.webp',
        breite: 721,
        hoehe: 1216,
        text:
            'Eine Figur aus Ain Ghazal in Jordanien.',
        herkunft: 'ALFGRN, CC BY-SA 2.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Ain_Ghazal_statue.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'catalhoeyuek',
    gruppe: 'Erste Siedlungen',
    jahr: -7100.0,
    wann: 'um 7.100 bis 5.700 v. Chr.',
    titel: 'Çatalhöyük',
    kurz: 'Eine Stadt ohne Straßen, in die man durch das Dach stieg.',
    text: 'In Anatolien standen die Häuser Wand an Wand. Man lief über die '
        'Dächer und kletterte über Leitern hinein. Bis zu 8.000 Menschen '
        'lebten dort. Die Toten lagen unter dem Boden des Hauses, in dem die '
        'Familie weiterschlief.\n\nDie Häuser waren fast alle gleich groß. '
        'Einen Palast hat man nicht gefunden. Es sieht so aus, als hätte '
        'niemand über die anderen geherrscht.',
    quellen: [
      AktenQuelle(
          'UNESCO: Die Jungsteinzeitliche Stätte Çatalhöyük',
          'https://whc.unesco.org/en/list/1405/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/catal.webp',
        breite: 1216,
        hoehe: 560,
        text:
            'Die Ausgrabung von Çatalhöyük unter einem Schutzdach.',
        herkunft: 'Murat Özsoy 1958, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:%C3%87atalh%C3%B6y%C3%BC'
            'k,_7400_BC,_Konya,_Turkey_-_UNESCO_World_Heritage_Site,_08.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'nabta-playa',
    gruppe: 'Erste Siedlungen',
    jahr: -5000.0,
    wann: 'um 5.000 v. Chr.',
    titel: 'Nabta Playa',
    kurz: 'Ein Steinkreis in der Sahara, als sie noch grün war.',
    text: 'Im Süden Ägyptens stellten Hirten an einem See einen kleinen Kreis '
        'aus Steinen auf. Zwei Paare zeigen zum Sonnenaufgang im Sommer, '
        'wenn der Regen kam. Heute ist dort Wüste. Der Kreis steht '
        'nachgebaut in Assuan im Museum.\n\nAls die Sahara austrocknete, '
        'zogen viele an den Nil. Einige ihrer Bräuche könnten in das alte '
        'Ägypten eingegangen sein.',
    quellen: [
      AktenQuelle(
          'Malville und andere 1998: Megalithen in Nabta',
          'https://doi.org/10.1038/33131'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/nabta.webp',
        breite: 1216,
        hoehe: 808,
        text:
            'Der Steinkreis von Nabta Playa, wieder aufgebaut in Assuan.',
        herkunft: 'Raymbetz, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Calendar_aswan.JPG',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'goseck',
    gruppe: 'Erste Siedlungen',
    jahr: -4900.0,
    wann: 'um 4.900 v. Chr.',
    titel: 'Der Kreis von Goseck',
    kurz: 'Ein Sonnenkalender in Sachsen-Anhalt, 2.000 Jahre älter als '
        'Stonehenge.',
    text: 'Aus dem Flugzeug entdeckte man in einem Feld einen Ring aus Gräben. '
        'Zwei Tore liegen so, dass am kürzesten Tag des Jahres die Sonne '
        'darin auf- und untergeht. Wer Getreide anbaut, muss wissen, wann '
        'das Jahr sich wendet.\n\nDer Kreis ist mit Holzpfählen wieder '
        'aufgebaut. Zur Wintersonnenwende kannst du dort stehen und es '
        'selbst sehen.',
    quellen: [
      AktenQuelle(
          'Sonnenobservatorium Goseck',
          'https://www.sonnenobservatorium-goseck.info/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/goseck.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Der nachgebaute Kreis von Goseck.',
        herkunft: 'Kreuzschnabel, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:2013-Sonnenobservatorium'
            '-Goseck.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'carnac',
    gruppe: 'Erste Siedlungen',
    jahr: -4500.0,
    wann: 'ab etwa 4.600 v. Chr.',
    titel: 'Die Steinreihen von Carnac',
    kurz: 'Rund 3.000 Steine in langen Reihen.',
    text: 'In der Bretagne stehen Steine in Reihen von mehr als einem '
        'Kilometer Länge. Neue Messungen von 2025 sagen, dass die ersten '
        'schon um 4.600 v. Chr. aufgestellt wurden. Damit gehören sie zu den '
        'ältesten großen Steinanlagen Europas.\n\nDie Sage erzählt von einer '
        'römischen Legion, die zu Stein wurde. Wozu sie wirklich dienten, '
        'ist offen.',
    quellen: [
      AktenQuelle(
          'UNESCO: Die Megalithen von Carnac',
          'https://whc.unesco.org/en/list/1725/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/carnac.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Die Reihen von Le Ménec bei Carnac.',
        herkunft: 'Steffen Heilfort, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:4748.1099_Menhire,_bis_z'
            'u_4_Meter_hoch,_von_OstnachWest_in_1167_Meter_Langen_Alignements'
            '_(Granit-Steinreihen)_in_einem_Halbkreis_endend_Le_M%C3%A9nec,_C'
            'arnac,_Departement_Morbihan,_Bretagne_Steffen_Heilfort.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'varna',
    gruppe: 'Erste Siedlungen',
    jahr: -4500.0,
    wann: 'um 4.500 v. Chr.',
    titel: 'Das erste Gold',
    kurz: 'In Bulgarien lag ein Toter unter anderthalb Kilo Gold.',
    text: '1972 stieß ein Baggerfahrer bei Varna am Schwarzen Meer auf ein '
        'Gräberfeld. Es enthielt das älteste verarbeitete Gold der Welt. Ein '
        'einziges Grab war reicher als alle anderen zusammen.\n\nHier sieht '
        'man vielleicht zum ersten Mal, dass ein Mensch viel mehr besaß als '
        'die anderen. Um 4.200 v. Chr. endete diese Kultur. Warum, ist nicht '
        'geklärt.',
    quellen: [
      AktenQuelle(
          'Higham und andere 2007: Das Alter des Gräberfelds von Varna',
          'https://doi.org/10.1017/S0003598X00095636'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/varna.webp',
        breite: 667,
        hoehe: 1000,
        text:
            'Ein goldenes Amulett mit Perlen aus dem Gräberfeld von Varna.',
        herkunft: 'Zde, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Golden_amulet,_4600-4200'
            '_BC,_AM_Varna,_Varm22.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'malta',
    gruppe: 'Erste Siedlungen',
    jahr: -3600.0,
    wann: 'ab 3.600 v. Chr.',
    titel: 'Die Tempel von Malta',
    kurz: 'Älter als die Pyramiden und ohne Metall gebaut.',
    text: 'Auf den kleinen Inseln Malta und Gozo stehen Tempel aus '
        'Steinblöcken, von denen einige über 20 Tonnen wiegen. In Mnajdra '
        'fällt an den Tagen der Tagundnachtgleiche das erste Sonnenlicht '
        'genau durch das Tor.\n\nEine alte Sage erzählt, eine Riesin habe '
        'die Steine auf dem Kopf getragen. Um 2.500 v. Chr. endet die Kultur '
        'der Tempelbauer, und der Grund ist nicht sicher bekannt.',
    quellen: [
      AktenQuelle(
          'UNESCO: Die Megalithtempel von Malta',
          'https://whc.unesco.org/en/list/132/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/malta.webp',
        breite: 908,
        hoehe: 1024,
        text:
            'Ein Durchgang im Tempel von Mnajdra auf Malta.',
        herkunft: 'Sudika, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Sudika_Mnajdra_porthole.'
            'jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'sumer',
    gruppe: 'Hochkulturen',
    jahr: -3500.0,
    wann: 'ab etwa 3.500 v. Chr.',
    titel: 'Sumer',
    kurz: 'Die ersten großen Städte zwischen Euphrat und Tigris.',
    text: 'Uruk hatte um 3.200 v. Chr. vielleicht 40.000 Einwohner. Es gab '
        'Tempel, Werkstätten, Schreiber und Beamte. Die Sumerer teilten die '
        'Stunde in 60 Minuten, und das tun wir noch immer.\n\nDie Standarte '
        'von Ur ist ein mit Muscheln belegter Kasten. Eine Seite zeigt den '
        'Krieg, die andere ein Fest mit Musik. Ihre Götter hießen Anunna '
        'oder Anunnaki.',
    quellen: [
      AktenQuelle(
          'UNESCO: Uruk, Ur und Eridu',
          'https://whc.unesco.org/en/list/1481/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/standarte.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Die Standarte von Ur, Seite des Friedens.',
        herkunft: 'Denis Bourez, CC BY 2.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Denis_Bourez_-_British_M'
            'useum,_London_(8747049029)_(2).jpg',
      ),
    ],
    verweise: [
      Verweis(
          'Akte: Die Anunnaki',
          'akte',
          'verborgene_religion/verborgene_religion_anunnaki'),
    ],
  ),
  ZeitEintrag(
    id: 'schrift',
    gruppe: 'Schrift und Texte',
    jahr: -3300.0,
    wann: 'um 3.300 v. Chr.',
    titel: 'Die Schrift',
    kurz: 'Am Anfang standen keine Gedichte, sondern Rechnungen.',
    text: 'In Uruk drückte man Zeichen in feuchten Ton. Eine Schale neben '
        'einem Kopf bedeutet: eine Ration Essen. So wurde festgehalten, wer '
        'wie viel Getreide oder Bier bekam. Erst Jahrhunderte später schrieb '
        'man Geschichten auf.\n\nIn Ägypten entstanden fast gleichzeitig '
        'eigene Zeichen, in China und bei den Maya später noch einmal ganz '
        'unabhängig.',
    quellen: [
      AktenQuelle(
          'Cuneiform Digital Library: Frühe Keilschrift',
          'https://cdli.mpiwg-berlin.mpg.de/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/uruktafel.webp',
        breite: 1216,
        hoehe: 813,
        text:
            'Tontafel aus der Zeit von Uruk, eine Liste über ausgegebene '
            'Rationen.',
        herkunft: 'Osama Shukir Muhammed Amin FRCP(Glasg), CC BY-SA 4.0, Wikimedia '
            'Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Clay_tablet,_late_Uruk_p'
            'eriod,_3300-3100_BCE._Proto-cuneiform_signs,_food_issue_list_%22'
            '_rations%22_written_by_combining_a_human_head_and_a_bowl._Purcha'
            'sed_via_Christie%27s_in_1989,_with_contribution_from_the_British'
            '_Museum_Friends.jpg',
      ),
    ],
    verweise: [
      Verweis(
          'Alte Texte im Original',
          'werkzeug',
          'ursprung/Alte Texte im Original'),
    ],
  ),
  ZeitEintrag(
    id: 'oetzi',
    gruppe: 'Erste Siedlungen',
    jahr: -3250.0,
    wann: 'um 3.250 v. Chr.',
    titel: 'Der Mann aus dem Eis',
    kurz: 'Ötzi trug ein Kupferbeil und eine Reiseapotheke.',
    text: '1991 fanden zwei Wanderer in den Ötztaler Alpen einen Toten im Eis. '
        'Er war rund 5.300 Jahre alt. Bei sich hatte er ein Beil aus Kupfer, '
        'einen Bogen, Feuerzeug und zwei Stücke Birkenporling, einen Pilz, '
        'der als Heilmittel diente. Seine Haut trug 61 Tätowierungen, viele '
        'an schmerzenden Gelenken.\n\nEine Pfeilspitze steckte in seiner '
        'Schulter. Er wurde ermordet. Von wem, bleibt sein Geheimnis.',
    quellen: [
      AktenQuelle(
          'Südtiroler Archäologiemuseum: Ötzi',
          'https://www.iceman.it/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/oetzi.webp',
        breite: 633,
        hoehe: 1000,
        text:
            'Ötzis Kupferbeil, nachgebaut. Das Original liegt in Bozen.',
        herkunft: 'Bullenwächter, CC BY 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:ReconstructedOetziAxe.jp'
            'g',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'newgrange',
    gruppe: 'Erste Siedlungen',
    jahr: -3200.0,
    wann: 'um 3.200 v. Chr.',
    titel: 'Newgrange',
    kurz: 'Einmal im Jahr scheint die Sonne bis in die Kammer.',
    text: 'In Irland liegt ein Hügel mit einem 19 Meter langen Gang. Am Morgen '
        'der Wintersonnenwende fällt das Licht durch eine Öffnung über dem '
        'Tor und wandert bis in die Mitte. Nach 17 Minuten ist es wieder '
        'dunkel.\n\nDas Dach hält seit über 5.000 Jahren dicht. Auf dem '
        'Stein vor dem Eingang sind große Spiralen eingemeißelt.',
    quellen: [
      AktenQuelle(
          'UNESCO: Brú na Bóinne',
          'https://whc.unesco.org/en/list/659/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/newgrange.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Das Hügelgrab von Newgrange in Irland.',
        herkunft: 'Tjp finn, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Irelands_history.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'rad',
    gruppe: 'Erste Siedlungen',
    jahr: -3150.0,
    wann: 'um 3.200 v. Chr.',
    titel: 'Das Rad',
    kurz: 'Das älteste erhaltene Holzrad lag in einem Moor in Slowenien.',
    text: 'Das Rad aus den Mooren bei Laibach ist aus Esche und Eiche. Die '
        'Achse aus Holz drehte sich mit. Etwa zur gleichen Zeit tauchen '
        'Wagen auch in Mesopotamien, am Schwarzen Meer und auf einem Becher '
        'aus Polen auf.\n\nWer das Rad erfand, weiß niemand. Es verbreitete '
        'sich so schnell, dass man den Ort nicht mehr erkennen kann.',
    quellen: [
      AktenQuelle(
          'Stadtmuseum Laibach: Das Rad',
          'https://mgml.si/en/city-museum/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/rad.webp',
        breite: 1216,
        hoehe: 931,
        text:
            'Das Rad mit Achse aus dem Laibacher Moor.',
        herkunft: 'Petar Milošević, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Ljubljana_Marshes_Wheel_'
            'with_axle_(oldest_wooden_wheel_yet_discovered).jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'maya-zeitalter',
    gruppe: 'Erzählte Vergangenheit',
    jahr: -3114.0,
    wann: '11. August 3114 v. Chr. bis 21. Dezember 2012',
    titel: 'Die Weltzeitalter der Maya',
    kurz: 'Warum 2012 nicht die Welt unterging.',
    text: 'Auf der Stele C in Quiriguá steht, dass an einem bestimmten Tag '
        'drei Steine gesetzt wurden und das jetzige Zeitalter begann. '
        'Umgerechnet ist das der 11. August 3114 v. Chr. Vor dieser Welt '
        'soll es andere gegeben haben. Das Buch Popol Vuh erzählt, wie '
        'Menschen aus Lehm und aus Holz misslangen, bevor die Menschen aus '
        'Mais gelangen.\n\nEin solches Zeitalter dauert 13 Baktun, das sind '
        'rund 5.125 Jahre. Es lief am 21. Dezember 2012 ab. Von einem '
        'Weltuntergang steht in den alten Inschriften nichts. In Palenque '
        'wird sogar ein Fest im Jahr 4772 angekündigt. Zeit war für die Maya '
        'ein Kreis, der neu beginnt.',
    quellen: [
      AktenQuelle(
          'UNESCO: Archäologischer Park Quiriguá',
          'https://whc.unesco.org/en/list/149/'),
      AktenQuelle(
          'Smithsonian: Die Maya und ihre Zeit',
          'https://maya.nmai.si.edu/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/stelec.webp',
        breite: 480,
        hoehe: 640,
        text:
            'Die Stele C in Quiriguá, aufgestellt im Jahr 775.',
        herkunft: 'Renata Avila, CC BY 2.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Quirigua_Stela_C.jpg',
      ),
    ],
    verweise: [
      Verweis(
          'Atlantis in der Akte „Versunkene Welten“',
          'akte',
          'versunkene_welten/versunkene_welten_atlantis'),
    ],
  ),
  ZeitEintrag(
    id: 'aegypten',
    gruppe: 'Hochkulturen',
    jahr: -3100.0,
    wann: 'um 3.100 v. Chr.',
    titel: 'Das alte Ägypten',
    kurz: 'Ein König vereint das Land am Nil.',
    text: 'Die Palette des Narmer zeigt einen König mit der weißen Krone des '
        'Südens und auf der anderen Seite mit der roten Krone des Nordens. '
        'Sie gilt als Bild der Vereinigung des Landes. Danach hielt das '
        'Reich fast 3.000 Jahre.\n\nÜber den Anfang der Welt erzählten die '
        'Priester je nach Stadt verschieden: In Heliopolis stieg Atum aus '
        'dem Urwasser, in Memphis schuf Ptah die Welt durch Gedanken und '
        'Wort.',
    quellen: [
      AktenQuelle(
          'Ägyptisches Museum Kairo',
          'https://egyptianmuseumcairo.eg/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/narmer.webp',
        breite: 1216,
        hoehe: 857,
        text:
            'Die Palette des Königs Narmer, Vorder- und Rückseite.',
        herkunft: 'anonymous, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Narmer_Palette.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'indus',
    gruppe: 'Hochkulturen',
    jahr: -2600.0,
    wann: 'um 2.600 bis 1.900 v. Chr.',
    titel: 'Die Indus-Kultur',
    kurz: 'Saubere Städte, deren Schrift niemand lesen kann.',
    text: 'In Mohenjo-Daro im heutigen Pakistan verliefen die Straßen gerade. '
        'Fast jedes Haus hatte ein Bad und einen Anschluss an die Kanäle. '
        'Große Paläste oder Königsgräber fehlen.\n\nTausende kleine Siegel '
        'tragen kurze Zeichenreihen. Entziffert sind sie nicht. Auf einem '
        'sitzt eine Gestalt mit gekreuzten Beinen, in der manche einen '
        'frühen Yogi oder den Gott Shiva sehen. Sicher ist das nicht.',
    quellen: [
      AktenQuelle(
          'UNESCO: Mohenjo-Daro',
          'https://whc.unesco.org/en/list/138/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/mohenjodaro.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Mohenjo-Daro. Der runde Bau auf dem Hügel kam erst viele '
            'Jahrhunderte später dazu.',
        herkunft: 'Saqib Qayyum, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Mohenjodaro_-_view_of_th'
            'e_stupa_mound.JPG',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'caral',
    gruppe: 'Hochkulturen',
    jahr: -2600.0,
    wann: 'um 2.600 v. Chr.',
    titel: 'Caral',
    kurz: 'Pyramiden in Peru, zur gleichen Zeit wie in Ägypten.',
    text: 'Im trockenen Tal von Supe standen sechs große Stufenpyramiden und '
        'runde Plätze. Die Menschen dort kannten keine Töpfe und kein '
        'Metall. Sie bauten Baumwolle an und tauschten sie gegen Fisch von '
        'der Küste.\n\nWaffen oder Mauern fand man kaum, dafür 32 Flöten aus '
        'Knochen von Pelikan und Kondor.',
    quellen: [
      AktenQuelle(
          'UNESCO: Die heilige Stadt Caral-Supe',
          'https://whc.unesco.org/en/list/1269/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/caral.webp',
        breite: 1216,
        hoehe: 666,
        text:
            'Die große Pyramide von Caral mit dem runden Platz davor.',
        herkunft: 'Jon Gudorf Photography, CC BY-SA 2.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Mayor_Pyramid_and_circul'
            'ar_enclosure._Caral,_Peru.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'pyramiden',
    gruppe: 'Hochkulturen',
    jahr: -2560.0,
    wann: 'um 2.560 v. Chr.',
    titel: 'Die große Pyramide',
    kurz: 'Rund 2,3 Millionen Steine, gebaut in etwa 27 Jahren.',
    text: 'Die Pyramide des Cheops war fast 4.000 Jahre lang das höchste '
        'Bauwerk der Welt. 2013 fand man am Roten Meer das Tagebuch eines '
        'Mannes namens Merer. Er beschreibt, wie seine Mannschaft Kalksteine '
        'mit dem Schiff nach Gizeh brachte. Es sind die ältesten '
        'beschriebenen Papyri, die man kennt.\n\nNeben den Pyramiden liegt '
        'die Siedlung der Arbeiter mit Bäckereien und Gräbern. Wie genau die '
        'Blöcke nach oben kamen, ist noch nicht in allen Schritten geklärt.',
    quellen: [
      AktenQuelle(
          'UNESCO: Memphis und seine Totenstadt',
          'https://whc.unesco.org/en/list/86/'),
      AktenQuelle(
          'Ausgrabung der Arbeiterstadt in Gizeh',
          'https://aeraweb.org/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/cheops.webp',
        breite: 1216,
        hoehe: 684,
        text:
            'Die Pyramide des Cheops.',
        herkunft: 'Douwe C. van der Zee, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Great_Pyramid_of_Giza_-_'
            'Pyramid_of_Khufu.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'stonehenge',
    gruppe: 'Erste Siedlungen',
    jahr: -2500.0,
    wann: 'um 3.000 bis 2.000 v. Chr.',
    titel: 'Stonehenge',
    kurz: 'Der Altarstein kam aus Schottland, über 700 Kilometer weit.',
    text: 'Zuerst gab es nur einen Graben und einen Wall. Um 2.500 v. Chr. '
        'wurden die großen Blöcke aufgestellt. Die kleineren blauen Steine '
        'kommen aus Wales. 2024 fand man heraus, dass der Altarstein aus dem '
        'Norden Schottlands stammt.\n\nDie Achse zeigt zum Sonnenaufgang im '
        'Sommer und zum Sonnenuntergang im Winter. Druiden haben Stonehenge '
        'nicht gebaut, sie lebten mehr als tausend Jahre später.',
    quellen: [
      AktenQuelle(
          'Clarke und andere 2024: Der Altarstein aus Schottland',
          'https://doi.org/10.1038/s41586-024-07652-1'),
      AktenQuelle(
          'UNESCO: Stonehenge',
          'https://whc.unesco.org/en/list/373/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/stonehenge.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Stonehenge in Südengland.',
        herkunft: 'garethwiscombe, CC BY 2.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Stonehenge2007_07_30.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'pyramidentexte',
    gruppe: 'Schrift und Texte',
    jahr: -2350.0,
    wann: 'um 2.350 v. Chr.',
    titel: 'Die Pyramidentexte',
    kurz: 'Die ältesten religiösen Texte, die man kennt.',
    text: 'In der Kammer des Königs Unas in Sakkara sind die Wände über und '
        'über mit Zeichen bedeckt. Es sind Sprüche, die dem König helfen '
        'sollten, zum Himmel aufzusteigen und bei den Sternen '
        'weiterzuleben.\n\nAus ihnen entstand über viele Jahrhunderte das, '
        'was wir heute Totenbuch nennen. Später durften auch gewöhnliche '
        'Menschen solche Sprüche mit ins Grab nehmen.',
    quellen: [
      AktenQuelle(
          'University College London: Pyramid Texts Online',
          'https://www.ucl.ac.uk/museums-static/digitalegypt/literature/relig'
          'ious/pyramidtexts.html'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/pyramidentext.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Pyramidentexte in der Pyramide des Königs Teti.',
        herkunft: 'Chipdawes, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Hieroglyph_Text_from_Tet'
            'i_I_pyramid.jpg',
      ),
    ],
    verweise: [
      Verweis(
          'Alte Texte: Aus dem Totenbuch',
          'werkzeug',
          'ursprung/Alte Texte im Original'),
    ],
  ),
  ZeitEintrag(
    id: 'enheduanna',
    gruppe: 'Schrift und Texte',
    jahr: -2300.0,
    wann: 'um 2.300 v. Chr.',
    titel: 'Enheduanna',
    kurz: 'Der erste Mensch, der seinen Namen unter ein Gedicht setzte, war '
        'eine Frau.',
    text: 'Enheduanna war die Tochter des Königs Sargon und Hohepriesterin des '
        'Mondgottes in Ur. Ihr werden Lieder an die Göttin Inanna '
        'zugeschrieben. In einem erzählt sie, wie sie aus dem Tempel '
        'vertrieben wurde und wieder zurückkehrte.\n\nDie Scheibe aus '
        'Alabaster zeigt sie mit ihrem Namen auf der Rückseite. Die '
        'Abschriften der Lieder sind jünger, deshalb wird darüber '
        'gestritten, wie viel davon sie selbst schrieb.',
    quellen: [
      AktenQuelle(
          'The Morgan Library: Enheduanna und die Frauen Mesopotamiens',
          'https://www.themorgan.org/exhibitions/she-who-wrote'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/enheduanna.webp',
        breite: 677,
        hoehe: 1216,
        text:
            'Die Scheibe der Enheduanna. Sie ist die dritte Gestalt von '
            'rechts mit dem hohen Hut.',
        herkunft: 'Mefman00, CC0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Enheduanna,_daughter_of_'
            'Sargon_of_Akkad.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'sintflut',
    gruppe: 'Erzählte Vergangenheit',
    jahr: -2000.0,
    wann: 'erzählt seit etwa 4.000 Jahren',
    titel: 'Die große Flut',
    kurz: 'Fast dieselbe Geschichte, erzählt von vielen Völkern.',
    text: 'Mesopotamien: Der Gott Ea warnt Utnapischtim. Er baut ein Schiff, '
        'nimmt Tiere mit und schickt am Ende eine Taube, eine Schwalbe und '
        'einen Raben aus. 1872 las George Smith das im British Museum als '
        'Erster wieder. Er soll vor Aufregung durch den Raum gelaufen sein '
        'und angefangen haben, sich auszuziehen.\n\nBibel: Noah baut die '
        'Arche, weil die Menschen böse geworden sind. Er schickt einen Raben '
        'und eine Taube. Am Ende steht der Regenbogen.\n\nIndien: Ein '
        'kleiner Fisch bittet Manu um Schutz. Er wächst, warnt ihn vor der '
        'Flut und zieht sein Schiff zu einem Berg.\n\nGriechenland: '
        'Deukalion und Pyrrha überleben in einem Kasten. Aus Steinen, die '
        'sie hinter sich werfen, werden neue Menschen.\n\nMittelamerika: Im '
        'Popol Vuh vernichtet eine Flut die Menschen aus Holz, weil sie kein '
        'Herz hatten.\n\nDie babylonische und die biblische Geschichte sind '
        'eng verwandt. Bei den anderen ist das nicht so. Überschwemmungen '
        'hat fast jedes Volk erlebt, das am Wasser wohnte. In Schuruppak und '
        'Ur fand man dicke Schichten aus Schlamm, aber sie stammen nicht '
        'alle aus derselben Zeit. Spuren einer Flut, die die ganze Erde '
        'bedeckte, hat man nicht gefunden.',
    quellen: [
      AktenQuelle(
          'British Museum: Die Fluttafel K 3375',
          'https://www.britishmuseum.org/collection/object/W_K-3375'),
      AktenQuelle(
          'Electronic Babylonian Library: Gilgamesch',
          'https://www.ebl.lmu.de/corpus/L/1/4'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/fluttafel.webp',
        breite: 928,
        hoehe: 1000,
        text:
            'Die elfte Tafel des Gilgamesch-Epos aus Ninive mit der '
            'Erzählung von der Flut.',
        herkunft: 'Photograph by Mike Peel (www.mikepeel.net)., CC BY-SA 4.0, '
            'Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:British_Museum_Flood_Tab'
            'let_1.jpg',
      ),
    ],
    verweise: [
      Verweis(
          'Alte Texte: Die Fluttafel',
          'werkzeug',
          'ursprung/Alte Texte im Original'),
      Verweis(
          'Lehre: Das Gilgamesch-Epos',
          'lehre',
          'gilgamesch'),
    ],
  ),
  ZeitEintrag(
    id: 'minoer',
    gruppe: 'Hochkulturen',
    jahr: -1900.0,
    wann: 'ab etwa 1.900 v. Chr.',
    titel: 'Die Minoer auf Kreta',
    kurz: 'Paläste ohne Mauern und ein Sprung über den Stier.',
    text: 'In Knossos standen Paläste mit bunten Wänden, Bädern und '
        'Vorratsräumen. Auf einem Bild springt jemand über einen Stier. '
        'Wahrscheinlich war das ein gefährliches Fest. Aus solchen Bildern '
        'könnte die Sage vom Minotaurus im Labyrinth entstanden '
        'sein.\n\nIhre Schrift Linear A ist nicht entziffert. Auch der '
        'Diskos von Phaistos mit seinen eingestempelten Zeichen hat sein '
        'Geheimnis behalten.',
    quellen: [
      AktenQuelle(
          'UNESCO: Die Paläste der Minoer',
          'https://whc.unesco.org/en/list/1733/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/stiersprung.webp',
        breite: 1216,
        hoehe: 656,
        text:
            'Das Bild vom Stiersprung aus Knossos. Die helleren Teile sind '
            'ergänzt.',
        herkunft: 'Gleb Simonov, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Knossos_bull_leaping_fre'
            'sco.jpg',
      ),
      AktenBild(
        datei: 'ursprung/zeit/phaistos.webp',
        breite: 1216,
        hoehe: 811,
        text:
            'Der Diskos von Phaistos.',
        herkunft: 'Gleb Simonov, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Phaistos_Disc_%E2%80%94_'
            'Side_A.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'nebra',
    gruppe: 'Hochkulturen',
    jahr: -1800.0,
    wann: 'um 1.800 v. Chr.',
    titel: 'Die Himmelsscheibe von Nebra',
    kurz: 'Das älteste bekannte Bild des Himmels mit echten Sternen.',
    text: 'Bei Nebra in Sachsen-Anhalt gruben Raubgräber 1999 eine Scheibe aus '
        'Bronze mit Gold aus. Sie zeigt Mond, Sonne oder Vollmond und sieben '
        'Punkte, die das Siebengestirn darstellen. Zwei Bögen am Rand '
        'zeigen, wo die Sonne über das Jahr auf- und untergeht.\n\nMan '
        'konnte damit wohl erkennen, wann ein Schaltmonat nötig war. Um '
        '1.600 v. Chr. wurde sie mit Schwertern vergraben.',
    quellen: [
      AktenQuelle(
          'Landesmuseum für Vorgeschichte Halle',
          'https://www.landesmuseum-vorgeschichte.de/himmelsscheibe-von-nebra'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/nebra.webp',
        breite: 1216,
        hoehe: 985,
        text:
            'Die Himmelsscheibe von Nebra.',
        herkunft: 'Frank Vincentz, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Nebra_disc_1.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'alphabet',
    gruppe: 'Schrift und Texte',
    jahr: -1800.0,
    wann: 'um 1.800 v. Chr.',
    titel: 'Das Alphabet',
    kurz: 'Arbeiter in einem Bergwerk erfanden unsere Buchstaben.',
    text: 'Auf dem Sinai gruben Ägypter nach Türkis. Mit ihnen arbeiteten '
        'Menschen aus Kanaan. Sie kannten die Bilder der Ägypter, machten '
        'sich aber etwas Einfacheres daraus: ein Zeichen für jeden Laut. Der '
        'Kopf eines Stiers stand für A, ein Haus für B.\n\nDreh unser A auf '
        'den Kopf, dann siehst du den Stier noch. Fast alle Alphabete der '
        'Welt gehen auf diese Zeichen zurück.',
    quellen: [
      AktenQuelle(
          'Goldwasser 2010: Wie das Alphabet aus Hieroglyphen entstand',
          'https://www.baslibrary.org/biblical-archaeology-review/36/2/6'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/serabit.webp',
        breite: 600,
        hoehe: 398,
        text:
            'Kleine Sphinx aus Serabit el-Chadim. Die Zeichen an der Seite '
            'gehören zu den ältesten Buchstaben.',
        herkunft: 'unknown, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Ba%60alat.jpg',
      ),
    ],
    verweise: [
      Verweis(
          'Ursprungs-Linie: Woher ein Wort kommt',
          'werkzeug',
          'ursprung/Ursprungs-Linie'),
    ],
  ),
  ZeitEintrag(
    id: 'anunnaki',
    gruppe: 'Erzählte Vergangenheit',
    jahr: -1800.0,
    wann: 'aufgeschrieben um 1.800 v. Chr.',
    titel: 'Könige vom Himmel',
    kurz: 'Eine Liste mit Herrschern, die Zehntausende Jahre regierten.',
    text: 'Auf einem Tonprisma aus der Gegend von Larsa steht eine Liste aller '
        'Könige. Sie beginnt so: Nachdem das Königtum vom Himmel '
        'herabgekommen war, war es in Eridu. Der erste König soll 28.800 '
        'Jahre geherrscht haben. Dann kommt die Flut, und danach werden die '
        'Zahlen langsam menschlich.\n\nDer Schriftsteller Zecharia Sitchin '
        'las daraus Besucher von einem Planeten Nibiru. Keilschriftforscher '
        'verstehen die Liste als Werk der Politik: Sie sollte zeigen, dass '
        'immer nur eine Stadt zu Recht herrscht. Was es mit den Anunnaki auf '
        'sich hat, steht ausführlich in der Akte.',
    quellen: [
      AktenQuelle(
          'Ashmolean Museum Oxford: Die sumerische Königsliste',
          'https://www.ashmolean.org/sumerian-king-list'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/koenigsliste.webp',
        breite: 946,
        hoehe: 1000,
        text:
            'Das Prisma mit der Königsliste und die Abschrift von Stephen '
            'Langdon.',
        herkunft: 'Photograph: unknown> Transcription: Stephen Herbert Langdon, '
            'gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Weld-Blundell_Prism_with'
            '_transcription_by_Stephen_Herbert_Langdon_(1876-1937).jpg',
      ),
    ],
    verweise: [
      Verweis(
          'Akte: Die Anunnaki',
          'akte',
          'verborgene_religion/verborgene_religion_anunnaki'),
    ],
  ),
  ZeitEintrag(
    id: 'hammurabi',
    gruppe: 'Schrift und Texte',
    jahr: -1750.0,
    wann: 'um 1.750 v. Chr.',
    titel: 'Das Gesetz des Hammurabi',
    kurz: 'Auge um Auge stand schon auf diesem Stein.',
    text: 'Auf einer Säule aus schwarzem Stein stehen rund 280 Rechtssätze. '
        'Oben steht der König von Babylon vor dem Sonnengott Schamasch. Wer '
        'einem freien Mann ein Auge ausschlägt, verliert sein eigenes. Bei '
        'einem Sklaven genügte Geld. Vor dem Gesetz waren also nicht alle '
        'gleich.\n\nEs gibt noch ältere Sammlungen, zum Beispiel die des '
        'Königs Ur-Nammu aus Ur.',
    quellen: [
      AktenQuelle(
          'Louvre: Der Codex des Hammurabi',
          'https://collections.louvre.fr/en/ark:/53355/cl010174436'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/hammurabi.webp',
        breite: 739,
        hoehe: 1216,
        text:
            'Hammurabi steht vor dem Sonnengott Schamasch. Oberer Teil der '
            'Säule im Louvre.',
        herkunft: 'Mbzt, CC BY 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:P1050763_Louvre_code_Ham'
            'murabi_face_rwk.JPG',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'orakelknochen',
    gruppe: 'Schrift und Texte',
    jahr: -1250.0,
    wann: 'um 1.250 v. Chr.',
    titel: 'Die Orakelknochen',
    kurz: 'Chinas älteste Schrift sind Fragen an die Ahnen.',
    text: 'Am Hof der Könige von Shang ritzte man Fragen in Knochen und '
        'Schildkrötenpanzer: Wird es regnen? Wird die Geburt gut gehen? Dann '
        'hielt man ein heißes Metall daran und las die Antwort aus den '
        'Rissen.\n\n1899 wurden solche Knochen in Apotheken als '
        'Drachenknochen verkauft, bis jemand die Zeichen darauf bemerkte. '
        'Viele davon kann man noch heute lesen, weil die chinesische Schrift '
        'aus ihnen gewachsen ist.',
    quellen: [
      AktenQuelle(
          'UNESCO: Yin Xu',
          'https://whc.unesco.org/en/list/1114/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/orakel.webp',
        breite: 800,
        hoehe: 800,
        text:
            'Ein Orakelknochen aus der Zeit der Shang.',
        herkunft: 'CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Orakelknochen.JPG',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'olmeken',
    gruppe: 'Hochkulturen',
    jahr: -1200.0,
    wann: 'um 1.400 bis 400 v. Chr.',
    titel: 'Die Olmeken',
    kurz: 'Köpfe aus Stein, groß wie ein Auto.',
    text: 'An der Golfküste Mexikos stehen 17 Köpfe aus Basalt, bis zu drei '
        'Meter hoch. Jeder hat ein eigenes Gesicht. Vermutlich sind es '
        'Herrscher. Den Stein holte man aus bis zu 80 Kilometern Entfernung, '
        'ohne Rad und ohne Zugtiere.\n\nViele Dinge, die man später bei Maya '
        'und Azteken findet, tauchen hier früh auf, zum Beispiel das '
        'Ballspiel und der Jaguar als heiliges Tier.',
    quellen: [
      AktenQuelle(
          'The Met: Die Olmeken',
          'https://www.metmuseum.org/essays/olmec-art'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/olmeken.webp',
        breite: 807,
        hoehe: 1152,
        text:
            'Ein Kopf der Olmeken aus San Lorenzo.',
        herkunft: 'Marshall Astor (Life on the Edge), CC BY-SA 2.0, Wikimedia '
            'Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:San_Lorenzo_Monument_4_c'
            'rop.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'rigveda',
    gruppe: 'Schrift und Texte',
    jahr: -1200.0,
    wann: 'um 1.500 bis 1.000 v. Chr.',
    titel: 'Der Rigveda',
    kurz: 'Über tausend Lieder, jahrhundertelang nur im Gedächtnis bewahrt.',
    text: 'Die Lieder wurden von Lehrer zu Schüler weitergegeben, Silbe für '
        'Silbe, mit eigenen Merkhilfen gegen Fehler. Erst sehr viel später '
        'schrieb man sie auf. In einem davon wird gefragt, woher die Welt '
        'kommt, und am Ende heißt es, vielleicht wisse es nicht einmal der, '
        'der von oben zuschaut.\n\nDie UNESCO zählt die alten Handschriften '
        'zum Gedächtnis der Menschheit.',
    quellen: [
      AktenQuelle(
          'UNESCO: Rigveda, Gedächtnis der Menschheit',
          'https://www.unesco.org/en/memory-world/rigveda'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/rigveda.webp',
        breite: 960,
        hoehe: 922,
        text:
            'Eine Handschrift des Rigveda aus dem frühen 19. Jahrhundert.',
        herkunft: 'gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Rigveda_MS2097.jpg',
      ),
    ],
    verweise: [
      Verweis(
          'Alte Texte im Original',
          'werkzeug',
          'ursprung/Alte Texte im Original'),
    ],
  ),
  ZeitEintrag(
    id: 'enuma-elish',
    gruppe: 'Schrift und Texte',
    jahr: -1100.0,
    wann: 'um 1.100 v. Chr.',
    titel: 'Enuma Elisch',
    kurz: 'In Babylon entstand die Welt aus einem Kampf.',
    text: 'Als oben der Himmel noch keinen Namen hatte, gab es nur das süße '
        'Wasser Apsu und das salzige Wasser Tiamat. So beginnt das Lied. Der '
        'Gott Marduk besiegt Tiamat und macht aus ihrem Körper Himmel und '
        'Erde. Aus dem Blut eines anderen Gottes entsteht der '
        'Mensch.\n\nBeim Neujahrsfest in Babylon wurde es vorgetragen. Damit '
        'war auch gesagt, warum gerade Marduk und seine Stadt über allen '
        'stehen. Das Bild zeigt ein Relief aus Nimrud, das oft dazugestellt '
        'wird.',
    quellen: [
      AktenQuelle(
          'Electronic Babylonian Library: Enuma Elisch',
          'https://www.ebl.lmu.de/corpus/L/1/2'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/marduk.webp',
        breite: 1000,
        hoehe: 738,
        text:
            'Ein Gott kämpft mit einem Ungeheuer. Zeichnung von 1853 nach '
            'einem Relief aus Nimrud.',
        herkunft: 'editor Austen Henry Layard , drawing by L. Gruner, gemeinfrei, '
            'Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Chaos_Monster_and_Sun_Go'
            'd.png',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'himmelskarte',
    gruppe: 'Schrift und Texte',
    jahr: -650.0,
    wann: 'um 650 v. Chr.',
    titel: 'Die Himmelskarte aus Ninive',
    kurz: 'Eine runde Tontafel mit Sternbildern und Linien.',
    text: 'Im British Museum liegt eine runde Tafel mit der Nummer K 8538. Sie '
        'ist in acht Felder geteilt, in denen Sternbilder mit Linien und '
        'Namen stehen. Gefunden wurde sie in der Bibliothek des Königs '
        'Assurbanipal in Ninive. Das Museum datiert sie in die Zeit um 650 '
        'v. Chr.\n\nIm Kanal der Weltenbibliothek heißt sie 5.500 Jahre alte '
        'Sternenkarte. Das geht auf zwei Raketeningenieure zurück. Sie '
        'rechneten 2008 vor, die Tafel sei die Abschrift einer Beobachtung '
        'vom 29. Juni 3.123 v. Chr. und zeige den Einschlag eines Brockens '
        'bei Köfels in Tirol. Der Bergsturz von Köfels ist nach den '
        'Messungen aber mehrere tausend Jahre älter, und Fachleute für '
        'Keilschrift lesen auf der Tafel Sternbilder für Rituale und keinen '
        'Einschlag.',
    quellen: [
      AktenQuelle(
          'Nicolussi und andere 2015: Das genaue Alter des Bergsturzes von '
          'Köfels',
          'https://doi.org/10.1016/j.geomorph.2015.05.001'),
      AktenQuelle(
          'British Museum: Die Tafel K 8538',
          'https://www.britishmuseum.org/collection/object/W_K-8538'),
      AktenQuelle(
          'Im Kanal: 5.500 Jahre alte sumerische Sternenkarte',
          'https://t.me/weltenbibliothekbilder/1391'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/k8538.webp',
        breite: 960,
        hoehe: 976,
        text:
            'Die Himmelskarte K 8538 aus Ninive im Britischen Museum.',
        herkunft: 'CC0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:British_Museum_Cuneiform'
            '_planisphere_K8538.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'genesis',
    gruppe: 'Schrift und Texte',
    jahr: -550.0,
    wann: 'um 600 bis 400 v. Chr.',
    titel: 'Die Schöpfung in der Bibel',
    kurz: 'Sieben Tage und ein Mensch, der nach dem Bild Gottes gemacht ist.',
    text: 'Das erste Buch der Bibel erzählt gleich zwei Geschichten vom '
        'Anfang. In der ersten spricht Gott, und es wird. In der zweiten '
        'formt er den Menschen aus Erde. Viele Forscher nehmen an, dass die '
        'erste Fassung in der Zeit der Gefangenschaft in Babylon '
        'entstand.\n\nManches erinnert an das Enuma Elisch, aber hier gibt '
        'es keinen Kampf. Sonne und Mond sind keine Götter, sondern Lampen. '
        'Das Bild zeigt ein Stück der Schriftrollen vom Toten Meer, die zu '
        'den ältesten erhaltenen Bibeltexten gehören.',
    quellen: [
      AktenQuelle(
          'Israel Antiquities Authority: Die Schriftrollen vom Toten Meer',
          'https://www.deadseascrolls.org.il/'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/genesis.webp',
        breite: 1216,
        hoehe: 810,
        text:
            'Der Anfang der Schöpfungsgeschichte auf einem Stück der '
            'Schriftrollen vom Toten Meer.',
        herkunft: 'KetefHinnomFan, CC0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Genesis_1_Dead_Sea_Scrol'
            'l.jpg',
      ),
    ],
    verweise: [
      Verweis(
          'Alte Texte im Original',
          'werkzeug',
          'ursprung/Alte Texte im Original'),
    ],
  ),
  ZeitEintrag(
    id: 'maya',
    gruppe: 'Hochkulturen',
    jahr: 250.0,
    wann: 'um 250 bis 900 n. Chr.',
    titel: 'Die Städte der Maya',
    kurz: 'Pyramiden, Sternwarten und ein Zeichen für die Null.',
    text: 'In Tikal ragen Tempel über das Blätterdach des Regenwaldes. Mit '
        'Laser aus dem Flugzeug hat man in Guatemala Zehntausende Gebäude '
        'entdeckt, die unter Bäumen verborgen liegen. Die Maya hatten eine '
        'echte Schrift, rechneten mit der Null und kannten den Lauf der '
        'Venus auf den Tag genau.\n\nIm 9. Jahrhundert wurden viele Städte '
        'im Süden verlassen. Lange Dürren und Kriege trugen dazu bei. Die '
        'Maya selbst sind nicht verschwunden, heute sprechen rund sechs '
        'Millionen Menschen eine ihrer Sprachen.',
    quellen: [
      AktenQuelle(
          'UNESCO: Nationalpark Tikal',
          'https://whc.unesco.org/en/list/64/'),
      AktenQuelle(
          'Canuto und andere 2018: Die Maya-Städte unter dem Wald',
          'https://doi.org/10.1126/science.aau0137'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/tikal.webp',
        breite: 1216,
        hoehe: 810,
        text:
            'Ein Tempel in Tikal in Guatemala.',
        herkunft: 'Mundo Maya, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Tikal_3.jpg',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'osterinsel',
    gruppe: 'Hochkulturen',
    jahr: 1250.0,
    wann: 'um 1250 bis 1500 n. Chr.',
    titel: 'Die Osterinsel',
    kurz: 'Fast tausend Figuren auf einer einsamen Insel.',
    text: 'Die Menschen von Rapa Nui meißelten aus Vulkangestein ihre Ahnen. '
        'Mit dem Rücken zum Meer schauen die Moai auf das Dorf und '
        'beschützen es. Die Überlieferung sagt, sie seien gelaufen. Ein '
        'Versuch zeigte, dass man sie mit Seilen aufrecht schaukelnd '
        'vorwärtsbewegen kann.\n\nLange hieß es, die Bewohner hätten sich '
        'durch Raubbau selbst zugrunde gerichtet. Neue Untersuchungen des '
        'Erbguts finden keinen solchen Zusammenbruch. Der kam erst im 19. '
        'Jahrhundert, als Sklavenhändler und Krankheiten die Insel trafen.',
    quellen: [
      AktenQuelle(
          'UNESCO: Nationalpark Rapa Nui',
          'https://whc.unesco.org/en/list/715/'),
      AktenQuelle(
          'Moreno-Mayar und andere 2024: Erbgut aus Rapa Nui',
          'https://doi.org/10.1038/s41586-024-07881-4'),
    ],
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/moai.webp',
        breite: 800,
        hoehe: 600,
        text:
            'Die Moai von Ahu Tongariki.',
        herkunft: 'Ian Sewell, CC BY 2.5, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:AhuTongariki.JPG',
      ),
    ],
  ),
  ZeitEintrag(
    id: 'ursprung-sprache',
    gruppe: 'Offene Fragen',
    jahr: 9001.0,
    wann: 'unbekannt',
    titel: 'Woher kommt die Sprache?',
    kurz: 'Wörter hinterlassen keine Knochen.',
    text: 'Niemand weiß, wann Menschen zu sprechen begannen. Manche denken, es '
        'ging langsam über Hunderttausende Jahre, vielleicht über Gesten '
        'oder Gesang. Andere vermuten einen Sprung. Neandertaler hatten ein '
        'Zungenbein wie wir und dieselbe Form des Gens FOXP2, das beim '
        'Sprechen mitwirkt.\n\nAuch heute gibt es noch Überraschungen. In '
        'Nicaragua erfanden gehörlose Kinder in den 1980er Jahren eine '
        'eigene Gebärdensprache mit fester Grammatik, ohne dass es ihnen '
        'jemand beibrachte.',
    quellen: [
      AktenQuelle(
          'Krause und andere 2007: Das Sprachgen der Neandertaler',
          'https://doi.org/10.1016/j.cub.2007.10.008'),
      AktenQuelle(
          'Senghas und andere 2004: Kinder schaffen eine Sprache',
          'https://doi.org/10.1126/science.1100199'),
    ],
    verweise: [
      Verweis(
          'Ursprungs-Linie: Woher ein Wort kommt',
          'werkzeug',
          'ursprung/Ursprungs-Linie'),
    ],
  ),
  ZeitEintrag(
    id: 'ursprung-bewusstsein',
    gruppe: 'Offene Fragen',
    jahr: 9002.0,
    wann: 'unbekannt',
    titel: 'Woher kommt das Bewusstsein?',
    kurz: 'Warum fühlt es sich überhaupt nach etwas an, du zu sein?',
    text: 'Man kann heute sehen, welche Teile des Gehirns arbeiten, wenn du '
        'Rot siehst. Warum es sich dabei auf eine bestimmte Weise anfühlt, '
        'erklärt das nicht. Der Philosoph David Chalmers nannte das 1995 das '
        'schwierige Problem.\n\nEs gibt sehr verschiedene Antworten. Für '
        'viele Forscher bringt das Gehirn das Erleben hervor. Andere halten '
        'Bewusstsein für etwas Grundlegendes wie Raum und Zeit. Viele alte '
        'Lehren sagen, dass am Anfang nicht der Stoff war, sondern der '
        'Geist. Entscheiden lässt sich das bisher nicht.',
    quellen: [
      AktenQuelle(
          'Chalmers 1995: Das Problem des Bewusstseins',
          'https://consc.net/papers/facing.html'),
    ],
    verweise: [
      Verweis(
          'Tiefer gehen: Bewusstsein und Wirklichkeit',
          'werkzeug',
          'ursprung/Große Fragen'),
    ],
  ),
];
