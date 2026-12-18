// Signs around Walt Disney and in the parks. Same rules as faelle.dart: every
// page in [quellen] was opened and read in December 2026.

import '../akten/akten_modell.dart';
import 'modelle.dart';

const _freimaurerei = BotschaftQuelle(
    'Wikipedia: Freimaurerei', 'https://de.wikipedia.org/wiki/Freimaurerei');

const logenFaelle = <BotschaftFall>[
  BotschaftFall(
    id: 'handschuhe',
    titel: 'Die weißen Handschuhe',
    jahr: '1929',
    kurz: 'Warum Micky Maus Handschuhe trägt',
    sehen: 'In den ersten Filmen hat Micky Maus schwarze Hände. Seit 1929 '
        'trägt er weiße Handschuhe. Viele andere Trickfiguren der Zeit '
        'tragen ebenfalls welche.',
    behauptung: 'Manche sehen darin ein Zeichen der Freimaurer. Dort bekommt '
        'jeder neue Lehrling bei der Aufnahme weiße Handschuhe. Andere '
        'sehen die Herkunft in den Minstrel-Shows, in denen weiße Darsteller '
        'mit schwarz bemaltem Gesicht und weißen Handschuhen auftraten.',
    stellungnahme: 'Walt Disney sagte, man habe ihm keine Mäusehände geben '
        'wollen, weil er menschlicher wirken sollte. Das Disney-Archiv nennt '
        'noch einen Grund: Im Schwarz-Weiß-Film verschwanden schwarze Hände '
        'vor dem schwarzen Körper, weiße sah man.',
    danach: 'Die Handschuhe blieben. Auch Minnie und viele spätere Figuren '
        'tragen sie. Die Verbindung zu den Minstrel-Shows wird in der '
        'Filmgeschichte bis heute besprochen.',
    originale: [
      AktenBild(
        datei: 'botschaften/micky_1928.webp',
        breite: 800,
        hoehe: 697,
        text: '1928, „Steamboat Willie“: Micky hat noch schwarze Hände ohne '
            'Handschuhe.',
        herkunft: 'Bildzitat: „Steamboat Willie“, 1928, © Disney, in den USA '
            'gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Mickey_Mouse_-_Steamboat_Willie_(1928).jpg',
      ),
      AktenBild(
        datei: 'botschaften/micky_1929.webp',
        breite: 500,
        hoehe: 389,
        text: '1929, „The Opry House“: Micky spielt Klavier und trägt weiße '
            'Handschuhe.',
        herkunft: 'Bildzitat: „The Opry House“, 1929, © Disney, in den USA '
            'gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Opry_house_mickey_mouse.jpg',
      ),
      AktenBild(
        datei: 'botschaften/logen_handschuhe.webp',
        breite: 1152,
        hoehe: 864,
        text: 'Weiße Baumwollhandschuhe einer Freimaurerloge in Straßburg, '
            'getragen bei Zeremonien.',
        herkunft: 'Ji-Elle, CC BY-SA 3.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Franc-ma%C3%A7onnerie_%C3%A0_Strasbourg-Gants_blancs.jpg',
      ),
    ],
    quellen: [
      BotschaftQuelle('D23, Fanclub von Disney: Frage an das Archiv',
          'https://d23.com/?p=37565'),
      BotschaftQuelle('Open Culture: Warum Trickfiguren Handschuhe tragen',
          'https://www.openculture.com/2017/06/why-cartoon-characters-wear-gloves-a-curious-trip-through-the-history-of-animation.html'),
      BotschaftQuelle('Wikipedia (englisch): Mickey Mouse',
          'https://en.wikipedia.org/wiki/Mickey_Mouse'),
      _freimaurerei,
    ],
  ),
  BotschaftFall(
    id: 'drei_kreise',
    titel: 'Drei Kreise überall',
    jahr: 'ab 1955',
    kurz: 'Versteckte Mickys in Parks und Filmen',
    sehen: 'Ein großer Kreis und zwei kleine darüber: In den Parks und in '
        'Filmen taucht diese Form in Mustern, Teppichen, Felsen und Tellern '
        'auf. Fans suchen gezielt danach.',
    behauptung: 'Die drei Kreise seien nicht nur ein Mauskopf, sondern ein '
        'altes Logenzeichen. Manche vergleichen sie mit drei Punkten im '
        'Dreieck.',
    stellungnahme: 'Disney bestätigt, dass die Formen absichtlich versteckt '
        'wurden. Der Fanclub D23 nennt sie einen Insiderscherz der '
        'Parkgestalter aus den 1980er Jahren. Deren Chef Marty Sklar sagte '
        '1989, das Entdecken sei eine Belohnung für treue Fans. Zu einer '
        'Bedeutung in Logen haben wir keine Aussage gefunden.',
    danach: 'Im November 1989 erschien in der Zeitung für Mitarbeitende eine '
        'erste Liste, 1991 erfuhr es die Öffentlichkeit. D23 schreibt, '
        'Besucher sähen die Form inzwischen auch dort, wo niemand sie geplant '
        'hat.',
    originale: [
      AktenBild(
        datei: 'botschaften/kreise_epcot.webp',
        breite: 1280,
        hoehe: 960,
        text: 'Drei Teller an einer Ladentür im marokkanischen Pavillon von '
            'Epcot, Florida.',
        herkunft: 'UpstateNYer, CC BY-SA 3.0',
        url: 'https://commons.wikimedia.org/wiki/File:HiddenMickeyEpcot.JPG',
      ),
      AktenBild(
        datei: 'botschaften/kreise_teppich.webp',
        breite: 864,
        hoehe: 1152,
        text: 'Kreise im Teppich eines Disney-Hotels in Florida. Einige '
            'bilden die bekannte Form.',
        herkunft: 'zannaland, CC BY-SA 2.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Disney%27s_Art_of_Animation_Resort_-_Hidden_Mickey_in_hallway_carpet_(7135534121).jpg',
      ),
    ],
    quellen: [
      BotschaftQuelle(
          'D23: Hidden Mickeys', 'https://d23.com/a-to-z/hidden-mickeys/'),
      BotschaftQuelle('MousePlanet: Ursprung der Hidden Mickeys',
          'https://mouseplanet.com/the-secret-origins-of-hidden-mickeys/3619/'),
      BotschaftQuelle('Wikipedia (englisch): Hidden Mickey',
          'https://en.wikipedia.org/wiki/Hidden_Mickey'),
    ],
  ),
  BotschaftFall(
    id: 'schriftzug_666',
    titel: 'Die 666 im Schriftzug',
    jahr: 'Logo',
    kurz: 'Drei Schnörkel, drei Sechsen?',
    sehen: 'Der Schriftzug „Walt Disney“ hat geschwungene Buchstaben. Am W, '
        'am Punkt über dem i und am Bogen des y sitzen Schleifen.',
    behauptung: 'Jede der drei Schleifen sei eine 6, zusammen ergäben sie 666, '
        'in der Bibel die Zahl des Tieres.',
    stellungnahme: 'Eine Aussage von Disney dazu haben wir nicht gefunden. '
        'Das Magazin Mental Floss nennt die Deutung weit hergeholt. Es '
        'berichtet auch, dass Walt Disneys eigene Unterschrift anders aussah. '
        'Einige Angestellte durften für ihn Autogramme schreiben, und der '
        'Schriftzug wirke wie eine verzierte Form davon.',
    danach: 'Der geschwungene Schriftzug blieb das Zeichen des Unternehmens.',
    originale: [
      AktenBild(
        datei: 'botschaften/schriftzug.webp',
        breite: 330,
        hoehe: 185,
        text: 'Der Schriftzug, wie ihn das Unternehmen 2024 verwendet. Achte '
            'auf das W, den Punkt über dem i und das y.',
        herkunft: 'Bildzitat: Wortmarke The Walt Disney Studios, 2024, © '
            'Disney',
        url:
            'https://commons.wikimedia.org/wiki/File:The_Walt_Disney_Studios_stacked_logo_(2024).png',
      ),
      AktenBild(
        datei: 'botschaften/brief_1921.webp',
        breite: 1280,
        hoehe: 882,
        text: 'Ein Briefumschlag von Walt Disney aus Kansas City, um 1921. '
            'Sein Name ist hier anders geschrieben.',
        herkunft: 'Walt Disney, in den USA gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Walt_Disney_envelope_ca._1921.jpg',
      ),
    ],
    quellen: [
      BotschaftQuelle('Mental Floss: Versteckte Bedeutungen',
          'https://www.mentalfloss.com/entertainment/disney/disney-movies-and-tv-shows-hidden-meanings'),
      BotschaftQuelle('Mental Floss: Irrtümer über Disney',
          'https://www.mentalfloss.com/entertainment/disney/10-misconceptions-about-disney'),
    ],
  ),
];

const parkFaelle = <BotschaftFall>[
  BotschaftFall(
    id: 'club_33',
    titel: 'Club 33',
    jahr: '1967',
    kurz: 'Ein verschlossener Club mitten in Disneyland',
    sehen: 'Im Disneyland in Kalifornien gibt es einen Club nur für '
        'Mitglieder. An der Adresse 33 Royal Street hing neben der Tür nur '
        'ein kleines Schild. 1967 war er der einzige Ort im Park, an dem es '
        'Alkohol gab. Ähnliche Clubs gibt es in Tokio, Schanghai und '
        'Florida.',
    behauptung: 'Die 33 stehe für den höchsten Grad im Schottischen Ritus der '
        'Freimaurer. Der Club sei ein Treffpunkt für Eingeweihte.',
    stellungnahme: 'Disneys Fanclub D23 schreibt, der Name komme allein von '
        'der Adresse, alle anderen Geschichten seien unwahr. Das Restaurant '
        'nebenan hat die Nummer 31. Andere Autoren nennen als Ursprung die '
        'Lounges für Geldgeber auf der Weltausstellung 1964 in New York. '
        'Der 33. Grad im Schottischen Ritus ist eine Ehrung für langjährige '
        'Mitarbeit und kein Rang mit Macht über andere Logen.',
    danach: 'Der Club öffnete am 15. Juni 1967, ein halbes Jahr nach Walt '
        'Disneys Tod. 2014 wurde er stark vergrößert. Preise veröffentlicht '
        'Disney nicht. Berichtet wurden für 2025 rund 65.000 Dollar Aufnahme '
        'und gut 20.000 Dollar im Jahr.',
    originale: [
      AktenBild(
        datei: 'botschaften/club_33_tuer.webp',
        breite: 1280,
        hoehe: 960,
        text: 'Die alte Tür in der Royal Street. Rechts das Schild mit der '
            '33, links das des Restaurants Blue Bayou.',
        herkunft: 'Mxreb0, CC BY-SA 3.0',
        url: 'https://commons.wikimedia.org/wiki/File:Club_33,_Disney_Land.jpg',
      ),
      AktenBild(
        datei: 'botschaften/club_33_innen.webp',
        breite: 960,
        hoehe: 1280,
        text: 'Innen im Eingang, 2013: das Treppenhaus mit dem alten Aufzug.',
        herkunft: 'Patrick Pelletier, CC BY-SA 3.0',
        url: 'https://commons.wikimedia.org/wiki/File:Club_33_2013_01.jpg',
      ),
    ],
    quellen: [
      BotschaftQuelle('D23: Club 33', 'https://d23.com/?p=962'),
      BotschaftQuelle('Wikipedia (englisch): Club 33',
          'https://en.wikipedia.org/wiki/Club_33'),
      BotschaftQuelle('CinemaBlend: Geschichte des Clubs',
          'https://cinemablend.com/news/2547475/disneylands-club-33-the-fascinating-history-of-walt-disneys-exclusive-lounge'),
      BotschaftQuelle('WDW Magazine: Club 33',
          'https://www.wdw-magazine.com/club-33-restaurant/'),
      BotschaftQuelle('Wikipedia (englisch): Scottish Rite',
          'https://en.wikipedia.org/wiki/Scottish_Rite'),
    ],
  ),
  BotschaftFall(
    id: 'kiste_abiff',
    titel: 'Die Kiste des Hiram Abiff',
    jahr: 'Park',
    kurz: 'Eine Requisite am Ufer, nur vom Dampfer aus zu sehen',
    sehen: 'Im Magic Kingdom in Florida steht auf einem Steg gegenüber von '
        'Tom Sawyer Island eine alte Holzkiste. Auf ihr stehen der Name '
        'Abiff und die Wörter „Working Tools“, dazu Zeichen von Werkzeugen.',
    behauptung: 'Hiram Abiff ist in der Legende der Freimaurer der Baumeister '
        'von Salomos Tempel. Die Kiste zeige, dass Freimaurer sich im Park '
        'verewigt haben.',
    stellungnahme: 'Eine Erklärung von Disney haben wir nicht gefunden. Das '
        'Magazin Inside the Magic nennt sie einen der Insiderscherze des '
        'Parks. Der Autor vermutet, dass ein Gestalter persönlich mit den '
        'Freimaurern zu tun hatte, den Grund kenne er nicht.',
    danach: 'Besucher fotografieren die Kiste bis heute. Wer sie '
        'aufgestellt hat und wann, haben wir nicht herausgefunden.',
    originale: [
      AktenBild(
        datei: 'botschaften/kiste_abiff.webp',
        breite: 800,
        hoehe: 533,
        text: 'Die Kiste auf dem Steg. Vorn steht „H. Abiff’s Working Tools“, '
            'auf der Seite sind Werkzeuge aufgemalt.',
        herkunft: 'Bildzitat: Foto der Kiste im Magic Kingdom, 2011, © Inside '
            'the Magic',
        url:
            'https://insidethemagic.net/2016/01/d-tales-14-hidden-disney-history-at-big-thunder-mountain-railroad/',
      ),
      AktenBild(
        datei: 'botschaften/zirkel_winkel.webp',
        breite: 1280,
        hoehe: 854,
        text: 'Zum Vergleich: Winkel und Zirkel der Freimaurer, eingeritzt in '
            'einen alten Pfosten der Green Tree Tavern, USA.',
        herkunft: 'National Park Service, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Square_and_compass_carving_(57e2eeb4-3ea6-4067-b2ef-f5136979b5b2).jpg',
      ),
    ],
    quellen: [
      BotschaftQuelle('Inside the Magic: versteckte Geschichten im Park',
          'https://insidethemagic.net/2016/01/d-tales-14-hidden-disney-history-at-big-thunder-mountain-railroad/'),
      BotschaftQuelle('Wikipedia (englisch): Hiram Abiff',
          'https://en.wikipedia.org/wiki/Hiram_Abiff'),
      _freimaurerei,
    ],
  ),
  BotschaftFall(
    id: 'zwei_finger',
    titel: 'Mit zwei Fingern zeigen',
    jahr: 'Park',
    kurz: 'Eine Geste, die alle im Park lernen',
    sehen: 'Wer in einem Disney-Park arbeitet, zeigt den Weg nie mit dem '
        'Zeigefinger allein. Zeige- und Mittelfinger gehen zusammen.',
    behauptung: 'Wer überall nach Zeichen sucht, liest auch diese Geste als '
        'Erkennungszeichen. Oft heißt es außerdem, sie erinnere heimlich an '
        'Walt Disney, der beim Zeigen eine Zigarette zwischen den Fingern '
        'hielt.',
    stellungnahme: 'Angestellte sagen, die Geste gehöre zur Einarbeitung. Ein '
        'einzelner Finger gelte in vielen Ländern als unhöflich. Die '
        'Geschichte mit der Zigarette erzählte auch Tom Hanks, der Walt '
        'Disney im Film spielte. Eine Erklärung von Disney selbst nennt '
        'unsere Quelle nicht.',
    danach: 'Die Regel gilt weiter. Zum Rauchen hält das Unternehmen heute '
        'Abstand.',
    originale: [
      AktenBild(
        datei: 'botschaften/zwei_finger.webp',
        breite: 853,
        hoehe: 1280,
        text: 'Ein Angestellter in Disneyland lenkt 2015 die Besucher mit '
            'zwei Fingern.',
        herkunft: 'Anna Fox, CC BY 2.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Disney_cast_member_directs_crowd_during_Pixar_Play_Parade.jpg',
      ),
    ],
    quellen: [
      BotschaftQuelle('Fox News: Warum mit zwei Fingern?',
          'https://www.foxnews.com/travel/why-disney-staffers-reportedly-point-with-two-fingers'),
      BotschaftQuelle('Mental Floss: Regeln für Darsteller',
          'https://www.mentalfloss.com/entertainment/disney/one-phrase-disney-theme-park-characters-arent-allowed-say'),
    ],
  ),
];
