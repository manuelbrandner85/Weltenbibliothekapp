// Signs around Walt Disney and in the parks. Same rules as faelle.dart: every
// page in [quellen] was opened and read in December 2026.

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
    danach: 'Der geschwungene Schriftzug blieb das Zeichen des Unternehmens. '
        'Wir zeigen ihn hier nicht, weil er eine geschützte Marke ist.',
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
        'Lounges für Geldgeber auf der Weltausstellung 1964 in New York.',
    danach: 'Der Club öffnete am 15. Juni 1967, ein halbes Jahr nach Walt '
        'Disneys Tod. 2014 wurde er stark vergrößert. Preise veröffentlicht '
        'Disney nicht. Berichtet wurden für 2025 rund 65.000 Dollar Aufnahme '
        'und gut 20.000 Dollar im Jahr.',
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
    bilder: [BotschaftBild.tuerschild],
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
    quellen: [
      BotschaftQuelle('Inside the Magic: versteckte Geschichten im Park',
          'https://insidethemagic.net/2016/01/d-tales-14-hidden-disney-history-at-big-thunder-mountain-railroad/'),
      BotschaftQuelle('Wikipedia (englisch): Hiram Abiff',
          'https://en.wikipedia.org/wiki/Hiram_Abiff'),
      _freimaurerei,
    ],
    bilder: [BotschaftBild.kiste],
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
    quellen: [
      BotschaftQuelle('Fox News: Warum mit zwei Fingern?',
          'https://www.foxnews.com/travel/why-disney-staffers-reportedly-point-with-two-fingers'),
      BotschaftQuelle('Mental Floss: Regeln für Darsteller',
          'https://www.mentalfloss.com/entertainment/disney/one-phrase-disney-theme-park-characters-arent-allowed-say'),
    ],
  ),
];
