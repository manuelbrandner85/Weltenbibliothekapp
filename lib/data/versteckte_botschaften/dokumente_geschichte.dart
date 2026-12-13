// Topics about Walt Disney himself, the parks, child stars, nature films and
// fairy tales. Pages under [quellen] were opened and read in December 2026.

import '../akten/akten_modell.dart';
import 'modelle.dart';

const _mouseplanetDemolay = BotschaftQuelle('MousePlanet: Walt und DeMolay',
    'https://mouseplanet.com/walt-and-demolay/1877/');
const _arizona = BotschaftQuelle('University of Arizona: Forschung zum Film',
    'https://news.arizona.edu/news/new-research-examines-impact-disneys-living-desert');

const themaLogen = DokumentThema(
  id: 'logen',
  titel: 'War Walt Disney Freimaurer?',
  kurz: 'Ein Jugendorden, ein Comic und eine Ehrung',
  foto: 'assets/images/tools/vorhang_lobby.webp',
  abschnitte: [
    DokumentAbschnitt(
      'DeMolay, der Jugendorden',
      'DeMolay ist eine Jugendorganisation für junge Männer, 1919 in Kansas '
          'City gegründet. Jede Gruppe braucht Freimaurer als Träger. Walt '
          'Disney, geboren 1901, trat 1920 in die allererste Gruppe ein, als '
          'Mitglied Nummer 107. Seinen DeMolay-Ring trug er bis in die späten '
          '1940er Jahre. 1931 bekam er eine hohe Auszeichnung des Ordens, 1986 '
          'wurde er in dessen Ruhmeshalle aufgenommen.',
      [
        _mouseplanetDemolay,
        BotschaftQuelle('DeMolay: Ruhmeshalle, Walt Disney',
            'https://beademolay.org/hall_of_fame/walt-disney/'),
        BotschaftQuelle('Wikipedia (englisch): DeMolay',
            'https://en.wikipedia.org/wiki/DeMolay'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/disney_1931.webp',
          breite: 1280,
          hoehe: 968,
          text: 'Walt Disney zeichnet 1931 Micky Maus, in dem Jahr, in dem '
              'ihn der Orden ehrte.',
          herkunft: 'Harris & Ewing, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:Walt_Disney_with_Mickey_Mouse_drawing.jpg',
        ),
        AktenBild(
          datei: 'botschaften/demolay_betreuer.webp',
          breite: 1280,
          hoehe: 898,
          text: 'Betreuer von DeMolay-Gruppen beim ersten nationalen Lager '
              'für Leiter. Walt Disney ist nicht dabei.',
          herkunft: 'F. W. Byerly, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:De_Molay_Advisers_-_DPLA_-_45768695cc83e6fbb2bfa0d1dbc4d33f.jpg',
        ),
      ],
    ),
    DokumentAbschnitt(
      'Micky gründet eine Ordensgruppe',
      'In den 1930er Jahren erschien in der Zeitung des Ordens ein eigener '
          'Comic. Micky ruft die Tiere vom Bauernhof in der Scheune zusammen, '
          'sie stimmen über eine eigene DeMolay-Gruppe ab. Gezeichnet hat ihn '
          'Fred Spencer, der bei Disney arbeitete und selbst im Orden war. '
          'Unterschrieben ist er mit „Walt Disney“. Das Disney-Archiv hat '
          'keine Unterlagen dazu.',
      [_mouseplanetDemolay],
      originale: [
        AktenBild(
          datei: 'botschaften/demolay_comic.webp',
          breite: 800,
          hoehe: 357,
          text: 'Zwei Bilder aus dem Comic: Micky lässt über eine Gruppe des '
              'Ordens auf dem Bauernhof abstimmen. Unten steht „By Fred '
              'Spencer of Walt Disney Studio“.',
          herkunft: 'Bildzitat: Comic für DeMolay, 1930er Jahre, © Disney',
          url: 'https://www.lambiek.net/artists/s/spencer_fred.htm',
        ),
      ],
    ),
    DokumentAbschnitt(
      'Und die Freimaurer?',
      'Das Freimaurer-Wiki schreibt, Disney sei kein Freimaurer gewesen, wohl '
          'aber Mitglied bei DeMolay. Als Beleg nennt es eine Sammlung von '
          'Freimaurern in Phoenix. Eine Aufnahme in eine Loge haben wir in '
          'keiner unserer Quellen gefunden. Andere halten den Jugendorden '
          'selbst schon für eine Verbindung, die ihn geprägt habe.',
      [
        BotschaftQuelle('Freimaurer-Wiki: Walt Disney',
            'https://www.freimaurer-wiki.de/index.php/En:Walt_Disney'),
      ],
    ),
    DokumentAbschnitt(
      'Mann des Jahres 1955',
      'Die Gruppe Beverly Hills der jüdischen Organisation B’nai B’rith '
          'ehrte Walt Disney 1955 als Mann des Jahres. Auf der Tafel steht, '
          'die Ehrung gelte seinem Beitrag zur Verständigung zwischen '
          'Gruppen.',
      [
        BotschaftQuelle('Wikipedia (englisch): Walt Disney',
            'https://en.wikipedia.org/wiki/Walt_Disney'),
      ],
    ),
    DokumentAbschnitt(
      'Die Geste mit den Hörnern',
      'In Standbildern aus Filmen fällt manchen eine Hand mit gestrecktem '
          'Zeige- und kleinem Finger auf. In Italien wehrt die Geste den '
          'bösen Blick ab. Satanisten nach LaVey grüßen damit. Im Heavy Metal '
          'machte sie der Sänger Ronnie James Dio ab 1979 bekannt, er hatte '
          'sie von seiner italienischen Großmutter. Eine Aussage der '
          'Zeichner, was sie meinten, haben wir nicht gefunden.',
      [
        BotschaftQuelle('Wikipedia (englisch): Sign of the horns',
            'https://en.wikipedia.org/wiki/Sign_of_the_horns'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/geste_hoerner.webp',
          breite: 1279,
          hoehe: 1280,
          text: 'Die Geste: Zeigefinger und kleiner Finger gestreckt.',
          herkunft: 'Pogrebnoj-Alexandroff, CC BY-SA 3.0',
          url:
              'https://commons.wikimedia.org/wiki/File:Index_and_little_fingers_open.JPG',
        ),
      ],
    ),
  ],
);

const themaParks = DokumentThema(
  id: 'parks',
  titel: 'Hinter den Kulissen der Parks',
  kurz: 'Regeln für Darsteller, Unfälle und ihre Folgen',
  foto: 'assets/images/tools/vorhang_netzwerke.webp',
  abschnitte: [
    DokumentAbschnitt(
      'Nie aus der Rolle fallen',
      'Wer im Park arbeitet, soll Gästen nicht mit „Das weiß ich nicht“ '
          'antworten, sondern die Antwort suchen. Auch die Geste beim Zeigen '
          'ist vorgeschrieben. Für die einen ist das guter Service. Andere '
          'fragen, wie viel Platz dem Menschen hinter der Rolle bleibt.',
      [
        BotschaftQuelle('Mental Floss: Regeln für Darsteller',
            'https://www.mentalfloss.com/entertainment/disney/one-phrase-disney-theme-park-characters-arent-allowed-say'),
      ],
    ),
    DokumentAbschnitt(
      'Unfälle',
      'In den Parks sind Menschen gestorben. 1998 löste sich in Disneyland '
          'ein Metallteil von einem Segelschiff, ein Gast starb. Die Behörde '
          'verhängte eine Strafe. 2003 entgleiste eine Achterbahn, ein Gast '
          'starb, zehn wurden verletzt. Als Ursache gilt schlechte Wartung. '
          'Kritiker machten Sparmaßnahmen dafür verantwortlich.',
      [
        BotschaftQuelle('Wikipedia (englisch): Vorfälle in Disneyland',
            'https://en.wikipedia.org/wiki/List_of_incidents_at_Disneyland_Resort'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/columbia_1959.webp',
          breite: 1152,
          hoehe: 1128,
          text: 'Das Segelschiff Columbia in Disneyland, fotografiert im '
              'November 1959. Hier geschah der Unfall von 1998.',
          herkunft: 'Orange County Archives, CC BY 2.0',
          url:
              'https://commons.wikimedia.org/wiki/File:Sailing_Ship_Columbia,_Disneyland,_11-26-1959.jpg',
        ),
      ],
    ),
    DokumentAbschnitt(
      'Was daraus folgte',
      'Nach den Unfällen gab es Auflagen, neue Sicherungen und geänderte '
          'Abläufe bei Notrufen. 2005 entschied das oberste Gericht '
          'Kaliforniens, dass Vergnügungsparks für ihre Fahrgeschäfte '
          'besonders sorgfältig sein müssen, so wie Verkehrsbetriebe.',
      [
        BotschaftQuelle('Wikipedia (englisch): Vorfälle in Disneyland',
            'https://en.wikipedia.org/wiki/List_of_incidents_at_Disneyland_Resort'),
      ],
    ),
  ],
);

const themaKinderstars = DokumentThema(
  id: 'kinderstars',
  titel: 'Der Mickey Mouse Club',
  kurz: 'Aus Kindern im Fernsehen werden Weltstars',
  foto: 'assets/images/tools/materie_bild.webp',
  abschnitte: [
    DokumentAbschnitt(
      'Eine Sendung, viele Karrieren',
      'Die Show mit Kindern und Jugendlichen lief zuerst von 1955 bis 1959. '
          'Die Neuauflage von 1989 bis 1996 entstand in Florida. Darin '
          'traten Ryan Gosling, Justin Timberlake, JC Chasez, Britney Spears, '
          'Christina Aguilera und Keri Russell auf, lange bevor sie berühmt '
          'wurden. Manche halten so viele Stars aus einer Gruppe für Planung, '
          'andere für das Ergebnis einer guten Auswahl und früher Übung.',
      [
        BotschaftQuelle('Wikipedia (englisch): The Mickey Mouse Club',
            'https://en.wikipedia.org/wiki/The_All-New_Mickey_Mouse_Club'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/mouseketeers.webp',
          breite: 1095,
          hoehe: 1280,
          text: 'Die Mouseketeers der ersten Staffeln, um 1956.',
          herkunft: 'Macfadden Publications, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:Mickey_Mouse_Club_Mouseketeers_1957.jpg',
        ),
      ],
    ),
    DokumentAbschnitt(
      'Was sie selbst sagen',
      'Christina Aguilera sagte, junge Darsteller würden gegeneinander '
          'ausgespielt, und wer langsamer mache, fühle sich schuldig. Nikki '
          'DeLoach erzählte, wie schwer es war, als alle um sie herum berühmt '
          'wurden. Die Branche gebe einem nur das Gefühl, wichtig zu sein, '
          'solange man arbeite. Keri Russell erinnert sich anders: Mit 19 '
          'Kindern in der Gruppe sei man nie allein unter Erwachsenen '
          'gewesen, und das habe ihr geholfen.',
      [
        BotschaftQuelle('Yahoo UK: Frühere Kinderstars erzählen',
            'https://uk.style.yahoo.com/10-former-child-stars-said-154949555.html'),
        BotschaftQuelle('AOL / People: Gespräch mit Nikki DeLoach',
            'https://www.aol.com/former-mickey-mouse-club-star-110000530.html'),
        BotschaftQuelle('Yahoo: Keri Russell über die Show',
            'https://sg.news.yahoo.com/keri-russell-mickey-mouse-club-163805482.html'),
      ],
    ),
    DokumentAbschnitt(
      'Welche Gesetze Kinder schützen',
      'In Kalifornien gilt seit 1939 ein Gesetz, das nach dem Kinderstar '
          'Jackie Coogan benannt ist. Seine Mutter und sein Stiefvater hatten '
          'fast alles ausgegeben, was er verdient hatte. Heute müssen 15 '
          'Prozent der Gage auf ein gesperrtes Konto. Seit 2025 schützt das '
          'Gesetz auch Kinder in sozialen Medien. In Deutschland braucht jeder '
          'Auftritt eines Kindes eine Genehmigung. Für Filmaufnahmen sind ab '
          'sechs Jahren höchstens drei Stunden am Tag erlaubt, danach müssen '
          '14 Stunden Freizeit folgen.',
      [
        BotschaftQuelle('Wikipedia (englisch): California Child Actor’s Bill',
            'https://en.wikipedia.org/wiki/California_Child_Actor%27s_Bill'),
        BotschaftQuelle('Jugendarbeitsschutzgesetz, Paragraf 6',
            'https://www.gesetze-im-internet.de/jarbschg/__6.html'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/coogan.webp',
          breite: 947,
          hoehe: 1280,
          text: 'Jackie Coogan mit Charlie Chaplin im Film „The Kid“ von 1921.',
          herkunft: 'Unbekannt, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:Chaplin_The_Kid_edit.jpg',
        ),
      ],
    ),
  ],
);

const themaNatur = DokumentThema(
  id: 'natur',
  titel: 'Die Wüste lebt und die Lemminge',
  kurz: 'Naturfilme, in denen nicht alles Natur war',
  foto: 'assets/images/tools/ursprung_natur.webp',
  abschnitte: [
    DokumentAbschnitt(
      '„Die Wüste lebt“ (1953)',
      'Der Film bekam einen Oscar als bester Dokumentarfilm. Eine Forscherin '
          'der Universität von Arizona hat nachgesehen, wie er entstand: '
          'Viele Tiere waren geliehene Haustiere, viele Orte gebaute '
          'Kulissen. Für die Katze auf dem Kaktus, das bekannte Plakatbild, '
          'jagten Hunde das Tier nach oben.',
      [
        _arizona,
        BotschaftQuelle('Wikipedia (englisch): The Living Desert',
            'https://en.wikipedia.org/wiki/The_Living_Desert'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/rotluchs.webp',
          breite: 866,
          hoehe: 1280,
          text: 'Ein Rotluchs im Saguaro-Nationalpark in Arizona. Eine solche '
              'Katze sitzt im Film auf dem Kaktus.',
          herkunft: 'Saguaro National Park, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:Bobcat_(7)_(50615257951).jpg',
        ),
      ],
    ),
    DokumentAbschnitt(
      'Tiere mit menschlichen Gefühlen',
      'Skorpione tanzen zu Volksmusik, der Sprecher gibt Tieren menschliche '
          'Gründe. Schon 1953 störte das den Kritiker der New York Times. '
          'Die Forscherin sieht darin das größte Problem des Films. Sie sagt '
          'aber auch, er habe vielen Menschen die Wüste nähergebracht. Walt '
          'Disney sagte 1954, belehren sei nicht seine Absicht gewesen.',
      [
        _arizona,
        BotschaftQuelle('Turner Classic Movies: The Living Desert',
            'https://www.tcm.com/articles/1091953/the-living-desert'),
        BotschaftQuelle('Wikipedia (englisch): The Living Desert',
            'https://en.wikipedia.org/wiki/The_Living_Desert'),
      ],
    ),
    DokumentAbschnitt(
      'Die Lemminge in „White Wilderness“ (1958)',
      'Der Naturfilm zeigt, wie sich Lemminge scheinbar von selbst ins '
          'Wasser stürzen. Gedreht wurde in Alberta, mit Tieren, die man aus '
          'Manitoba geholt hatte. Eine Drehscheibe und enge Bildausschnitte '
          'ließen sie wie einen großen Zug aussehen. Am Ende wurden sie von '
          'einer Klippe gestoßen. Der kanadische Sender CBC machte das 1983 '
          'bekannt.',
      [
        BotschaftQuelle('Fisch- und Wildbehörde von Alaska',
            'https://www.adfg.alaska.gov/index.cfm?adfg=wildlifenews.view_article&articles_id=56'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/lemming.webp',
          breite: 1036,
          hoehe: 777,
          text: 'Ein Brauner Lemming in Fort Ross im Norden Kanadas.',
          herkunft: 'Robert McLeod, CC0',
          url:
              'https://commons.wikimedia.org/wiki/File:Lemmus_trimucronatus_85585318.jpg',
        ),
      ],
    ),
  ],
);

const themaMaerchen = DokumentThema(
  id: 'maerchen',
  titel: 'Was aus den Märchen wurde',
  kurz: 'Das Original neben der Fassung von Disney',
  foto: 'assets/images/tools/vorhang_lernen.webp',
  abschnitte: [
    DokumentAbschnitt(
      'Pinocchio',
      'Im Buch von Carlo Collodi (1881 bis 1883) erschlägt Pinocchio die '
          'sprechende Grille mit einem Hammer. Die Geschichte sollte damit '
          'enden, dass er erhängt wird. Erst als die Leser protestierten, '
          'schrieb Collodi weiter. Bei Disney wird die Grille zum besten '
          'Freund.',
      [
        BotschaftQuelle('Wikipedia (englisch): The Adventures of Pinocchio',
            'https://en.wikipedia.org/wiki/The_Adventures_of_Pinocchio'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/grille_1883.webp',
          breite: 256,
          hoehe: 352,
          text: 'Die sprechende Grille in der ersten Buchausgabe von 1883.',
          herkunft: 'Enrico Mazzanti, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:File-Grillo_parlante.jpg',
        ),
      ],
    ),
    DokumentAbschnitt(
      'Das Land, in dem Kinder zu Eseln werden',
      'Bei Collodi heißt es Spielzeugland. Kinder müssen dort nie wieder zur '
          'Schule, dann werden sie zu Eseln und verkauft. Sein Freund stirbt '
          'als Esel bei einem Bauern. Disney macht daraus 1940 einen '
          'Vergnügungspark mit Rauchen, Trinken und Glücksspiel. Manche sehen '
          'darin einen Hinweis auf die eigenen Parks, die 15 Jahre später '
          'kamen. Die Idee selbst steht aber schon im Buch.',
      [
        BotschaftQuelle('Wikipedia (englisch): Land of Toys',
            'https://en.wikipedia.org/wiki/Land_of_Toys'),
        BotschaftQuelle('Wikipedia (englisch): The Adventures of Pinocchio',
            'https://en.wikipedia.org/wiki/The_Adventures_of_Pinocchio'),
      ],
    ),
    DokumentAbschnitt(
      'Schneewittchen',
      'Bei den Brüdern Grimm ist das Mädchen sieben Jahre alt, als die '
          'Königin es töten lassen will. Die Königin kommt dreimal selbst: '
          'mit Schnürriemen, Kamm und Apfel. Kein Kuss weckt Schneewittchen, '
          'sondern ein Stolpern der Diener, bei dem das Apfelstück '
          'herausfällt. Zur Strafe muss die Königin in glühenden Schuhen '
          'tanzen, bis sie stirbt. Bei Disney (1937) bekommen die Zwerge '
          'Namen, der Prinz küsst, und die Königin stürzt von einem Felsen.',
      [
        BotschaftQuelle('Brüder Grimm: Sneewittchen im Wortlaut',
            'https://www.grimmstories.com/de/grimm_maerchen/sneewittchen_schneewittchen'),
        BotschaftQuelle(
            'Wikipedia: Schneewittchen und die sieben Zwerge (1937)',
            'https://de.wikipedia.org/wiki/Schneewittchen_und_die_sieben_Zwerge_(1937)'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/schneewittchen_apfel.webp',
          breite: 960,
          hoehe: 742,
          text: 'Die verkleidete Königin hat Schneewittchen vergiftet. '
              'Buchbild, um 1905.',
          herkunft: 'Franz Jüttner, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:Franz_J%C3%BCttner_Schneewittchen_6.jpg',
        ),
        AktenBild(
          datei: 'botschaften/schneewittchen_sarg.webp',
          breite: 960,
          hoehe: 742,
          text: 'Der gläserne Sarg und der Königssohn. Buchbild, um 1905.',
          herkunft: 'Franz Jüttner, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:Franz_J%C3%BCttner_Schneewittchen_7.jpg',
        ),
      ],
    ),
    DokumentAbschnitt(
      'Pocahontas',
      'Die echte Pocahontas war etwa elf Jahre alt, als sie 1607 den '
          'Engländer John Smith traf. Für eine Liebe zwischen beiden gibt es '
          'keinen Beleg. 1613 wurde sie von Engländern entführt, 1614 '
          'heiratete sie John Rolfe, 1617 starb sie mit etwa 21 in England. '
          'Der Film von 1995 macht sie zur jungen Frau. Zeichner Glen Keane '
          'sagte, man habe sich zwischen historisch genau und '
          'verantwortungsvoll entscheiden müssen. Eine Beraterin vom Volk der '
          'Powhatan wünschte sich später, ihr Name stünde nicht im Film.',
      [
        BotschaftQuelle('National Park Service: Leben und Legende',
            'https://www.nps.gov/jame/learn/historyculture/pocahontas-her-life-and-legend.htm'),
        BotschaftQuelle('Wikipedia (englisch): Pocahontas (Film)',
            'https://en.wikipedia.org/wiki/Pocahontas_(1995_film)'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/pocahontas_1616.webp',
          breite: 640,
          hoehe: 932,
          text: 'Pocahontas in London, 1616. Das Bild entstand zu ihren '
              'Lebzeiten.',
          herkunft: 'Simon van de Passe, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:Pocahontas_by_Simon_van_de_Passe_(1616).png',
        ),
      ],
    ),
    DokumentAbschnitt(
      'Peter Pan',
      'Der Autor J. M. Barrie nahm den Namen von einem Jungen aus seinem '
          'Bekanntenkreis und vom griechischen Waldgott Pan. In seinem Roman '
          'ist Peter vergesslich und hart. Werden die verlorenen Jungen '
          'größer, lichtet er ihre Reihen. Disney ließ 1953 solche dunklen '
          'Stellen weg. Dafür zeigt der Film Ureinwohner Amerikas als '
          'Karikatur. Disney selbst nennt das heute stereotyp und hat den '
          'Film im eigenen Dienst für jüngere Kinder gesperrt.',
      [
        BotschaftQuelle('Wikipedia (englisch): Peter and Wendy',
            'https://en.wikipedia.org/wiki/Peter_and_Wendy'),
        BotschaftQuelle('Wikipedia (englisch): Peter Pan (Film)',
            'https://en.wikipedia.org/wiki/Peter_Pan_(1953_film)'),
      ],
      originale: [
        AktenBild(
          datei: 'botschaften/peter_pan_1911.webp',
          breite: 500,
          hoehe: 715,
          text: 'Peter Pan kämpft gegen Hook. Bild aus der Romanausgabe von '
              '1911.',
          herkunft: 'Francis Donkin Bedford, gemeinfrei',
          url:
              'https://commons.wikimedia.org/wiki/File:This_Man_is_Mine.jpg',
        ),
      ],
    ),
  ],
);
