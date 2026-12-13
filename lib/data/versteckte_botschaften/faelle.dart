// Cases from films and series. Every page in [quellen] was opened and read in
// December 2026. The worker knows the same ids (workers/src/routes/botschaften.js).

import '../akten/akten_modell.dart';
import 'modelle.dart';

const _seattleRueckruf = BotschaftQuelle('Seattle Times, 9.1.1999',
    'https://archive.seattletimes.com/archive/19990109/2937805/disney-cartoon-bares-too-much----videos-recalled-for-eyeblink-of-nudity');
const _seattle1995 = BotschaftQuelle('Seattle Times, 2.9.1995',
    'https://archive.seattletimes.com/archive/19950902/2139428/group-claims-other-disney-cartoons-feature-risque-scenes');
const _deseret1995 = BotschaftQuelle('Deseret News, 2.9.1995',
    'https://www.deseret.com/1995/9/2/19190788/choke-gasp-does-s-e-x-rise-from-lion-king-dust/');
const _huffSito = BotschaftQuelle('HuffPost UK, Gespräch mit Tom Sito',
    'https://huffingtonpost.co.uk/entry/disney-sexual-messages_n_6452666');
const _huffRegie = BotschaftQuelle('HuffPost, Gespräch mit den Regisseuren',
    'https://www.huffpost.com/entry/the-little-mermaid-directors-debunk-notorious-hidden-message_us_5828ad9fe4b060adb56eebb9');

const filmFaelle = <BotschaftFall>[
  BotschaftFall(
    id: 'bernard_bianca',
    titel: 'Bernard und Bianca',
    jahr: '1977',
    kurz: 'Ein Foto in zwei Einzelbildern und ein Rückruf',
    sehen: 'Früh im Film fliegen die beiden Mäuse auf dem Rücken eines '
        'Albatros an Hochhäusern vorbei. Im Hintergrund, in einem Fenster, '
        'steht in zwei von rund 110.000 Einzelbildern das Foto einer '
        'unbekleideten Frau. Die beiden Bilder folgen nicht direkt '
        'aufeinander. Bei normalem Tempo ist davon nichts zu erkennen.',
    behauptung: 'Jemand habe das Foto absichtlich in den Kinderfilm gesetzt, '
        'als verstecktes Bild oder als Scherz.',
    stellungnahme: 'Disney nannte es 1999 ein anstößiges Bild im Hintergrund. '
        'Eine Sprecherin sagte, es sei nach dem Zeichnen eingefügt worden, '
        'vor mehr als 20 Jahren. Wer es war, behandle man als interne '
        'Angelegenheit. Der Trickfilmzeichner Tom Sito sagte später, in der '
        'Branche hätten alle davon gewusst.',
    danach: 'Am 8. Januar 1999 rief Disney 3,4 Millionen Kassetten zurück. '
        'Käufer bekamen ihr Geld oder eine bereinigte Fassung. Gemeldet hatte '
        'die Bilder ein Zeichner in einem Internetforum, der den Film Bild '
        'für Bild angesehen hatte. In den Kinos von 1977, 1983 und 1989 war '
        'nichts aufgefallen. Die Kassette von 1992 enthielt die Bilder nicht, '
        'sie stammte von einer anderen Vorlage.',
    originale: [
      AktenBild(
        datei: 'botschaften/bernard_flug.webp',
        breite: 480,
        hoehe: 256,
        text: 'Aus derselben Flugszene: Der Albatros fliegt zwischen den '
            'Häusern der Stadt. Die beiden zurückgerufenen Einzelbilder '
            'zeigen wir nicht.',
        herkunft: 'Bildzitat: „The Rescuers“, 1977, © Disney',
        url: 'https://www.youtube.com/watch?v=PDnA_l9k4aM',
      ),
    ],
    quellen: [
      BotschaftQuelle('Deseret News, 9.1.1999',
          'https://www.deseret.com/1999/1/9/19425841/disney-recalls-videos-after-objectionable-frames-discovered'),
      _seattleRueckruf,
      _huffSito,
      BotschaftQuelle('Wikipedia (englisch): The Rescuers',
          'https://en.wikipedia.org/wiki/The_Rescuers'),
    ],
    bilder: [BotschaftBild.rueckruf],
  ),
  BotschaftFall(
    id: 'arielle_cover',
    titel: 'Arielle: die Videohülle',
    jahr: '1990',
    kurz: 'Ein Turm im Schloss auf der US-Kassette',
    sehen: 'Auf der Hülle der ersten US-Kassette vom Mai 1990 steht im '
        'Hintergrund ein Schloss mit vielen schmalen Türmen. Einer davon ist '
        'anders geformt als die übrigen.',
    behauptung: 'Der Turm stelle ein männliches Glied dar. Ein verärgerter '
        'Zeichner habe sich damit an Disney gerächt.',
    stellungnahme: 'Der Maler Bill Morrison arbeitete für ein beauftragtes '
        'Studio, nie direkt bei Disney. Er nennt es einen reinen Zufall. Für '
        'das ganze Bild habe er etwa vier Tage gehabt, das Schloss sei '
        'zuletzt entstanden, nachts vor dem Drucktermin. Weder ihm noch '
        'seinem Chef noch der Bildleitung bei Disney sei etwas aufgefallen.',
    danach: 'Die Supermarktkette Bashas nahm die Kassette kurz aus dem Regal '
        'und verkaufte sie dann weiter. Spätere Ausgaben ab 1997/98 bekamen '
        'ein anderes Titelbild. Oft ist von einer verbotenen Hülle die Rede. '
        'Ein Verbot haben wir in den Quellen nicht gefunden.',
    originale: [
      AktenBild(
        datei: 'botschaften/arielle_huelle.webp',
        breite: 600,
        hoehe: 800,
        text: 'Die Hülle der US-Kassette von 1990, gemalt von Bill Morrison. '
            'Besprochen werden die Türme des Schlosses in der Mitte.',
        herkunft: 'Bildzitat: Hülle „The Little Mermaid“, 1990, © Disney',
        url:
            'https://scalar.usc.edu/works/diving-into-fishnet-stockings/media/closeup-of-movie-poster',
      ),
    ],
    quellen: [
      BotschaftQuelle('Lunchmeat VHS, Gespräch mit Bill Morrison',
          'https://lunchmeatvhs.com/blogs/blog/the-truth-about-the-banned-vhs-cover-for-the-little-mermaid-exclusive-interview-with-original-video-cover-artist-bill-morrison'),
      BotschaftQuelle('SlashFilm: Geschichte der Hülle',
          'https://www.slashfilm.com/1909001/the-little-mermaid-1990-vhs-cover-ban-explained'),
    ],
  ),
  BotschaftFall(
    id: 'arielle_hochzeit',
    titel: 'Arielle: der Geistliche',
    jahr: '1989',
    kurz: 'Eine Wölbung unter dem Gewand bei der Hochzeit',
    sehen: 'Bei der Hochzeit steht ein kleiner, älterer Geistlicher im '
        'Profil. Vorn unter seinem Gewand ist eine Wölbung zu sehen.',
    behauptung: 'Die Gruppe American Life League erklärte 1995, der '
        'Geistliche sei sichtbar erregt.',
    stellungnahme: 'Regisseur Ron Clements sagt, es seien die knubbeligen '
        'Knie der Figur. In anderen Einstellungen sind sie deutlich zu sehen. '
        'Sein Kollege John Musker nennt die Geschichte eine moderne Legende. '
        'Zeichner Tom Sito meint, die Leute sähen, was sie sehen wollten. Ein '
        'Disney-Sprecher sagte 1995, die Gruppe bilde sich das ein.',
    danach: 'Der Vorwurf ging im September 1995 durch die US-Presse, zusammen '
        'mit denen zu Aladdin und zum König der Löwen. Einen Verkaufsstopp '
        'verlangte die Gruppe nicht.',
    originale: [
      AktenBild(
        datei: 'botschaften/arielle_hochzeit.webp',
        breite: 480,
        hoehe: 360,
        text: 'Die Hochzeit im Film. Rechts steht der Geistliche im Profil '
            'auf einem Hocker.',
        herkunft: 'Bildzitat: „The Little Mermaid“, 1989, © Disney',
        url:
            'https://huffingtonpost.co.uk/entry/disney-sexual-messages_n_6452666',
      ),
    ],
    quellen: [_huffRegie, _seattle1995, _deseret1995, _huffSito],
  ),
  BotschaftFall(
    id: 'loewen_staub',
    titel: 'Der König der Löwen: der Staub',
    jahr: '1994',
    kurz: 'Buchstaben im Nachthimmel',
    sehen: 'Etwa in der Mitte des Films lässt sich der Löwe Simba fallen. '
        'Staub wirbelt in den Nachthimmel und bildet kurz Formen, die an '
        'Buchstaben erinnern.',
    behauptung: 'Im Staub stehe das Wort „SEX“. Die American Life League '
        'forderte 1995 eine Entschuldigung und eine geänderte Fassung.',
    stellungnahme: 'Disney sprach 1995 von wirbelndem Staub am Nachthimmel, '
        'alles andere sei reine Wahrnehmung. Die Zeichner Tom Sito und Tom '
        'Bancroft sagen, es seien die Buchstaben „SFX“. Das Kürzel steht für '
        'Spezialeffekte, also für die Abteilung, die den Staub zeichnete.',
    danach: 'Einen Rückruf gab es nicht. Nach Presseberichten wurde die '
        'Stelle in späteren Fassungen für IMAX (2002) und DVD (2003) '
        'verändert.',
    originale: [
      AktenBild(
        datei: 'botschaften/loewen_staub.webp',
        breite: 780,
        hoehe: 438,
        text: 'Das Filmbild: Simba liegt auf dem Felsen, links über ihm zieht '
            'der Staub durch den Himmel.',
        herkunft: 'Bildzitat: „The Lion King“, 1994, © Disney',
        url:
            'https://looper.com/1614418/disney-the-lion-king-poster-steamy-secret',
      ),
    ],
    quellen: [
      _seattle1995,
      _deseret1995,
      BotschaftQuelle('Spokesman-Review, 31.8.1995',
          'https://www.spokesman.com/stories/1995/aug/31/sex-scene-in-lion-king-upsets-group-conservatives/'),
      _huffSito,
      BotschaftQuelle('Inside the Magic: Tom Bancroft zur Szene',
          'https://insidethemagic.net/2022/11/disney-animator-debunks-obscene-hidden-message-ea1/'),
      BotschaftQuelle('Looper: spätere Fassungen',
          'https://looper.com/1614418/disney-the-lion-king-poster-steamy-secret'),
    ],
  ),
  BotschaftFall(
    id: 'aladdin_balkon',
    titel: 'Aladdin: der Satz auf dem Balkon',
    jahr: '1992',
    kurz: 'Ein gemurmelter Satz in der englischen Fassung',
    sehenTitel: 'Was zu hören ist',
    sehen: 'Auf dem Balkon wehrt Aladdin in der englischen Fassung den Tiger '
        'ab und murmelt dabei etwas. Der Satz ist undeutlich.',
    behauptung: 'Der Satz fordere junge Zuschauer auf, sich auszuziehen.',
    stellungnahme: 'Disney gab den Satz mit „Scat, good tiger, take off and '
        'go“ an, also: Husch, lieber Tiger, verschwinde. Die Regisseure '
        'sagen, der Sprecher habe im Studio frei gesprochen, gemeint sei nur '
        'der Tiger. Zeichner Tom Sito fügt hinzu, die beiden Zeichner der '
        'Szene seien sehr gläubig gewesen.',
    danach: 'Die Zeitschrift Movieguide verbreitete den Vorwurf im März 1995 '
        'und nahm ihn im Juli zurück. Der Herausgeber räumte ein, man hätte '
        'vorher selbst hinhören müssen. Das Wall Street Journal verfolgte den '
        'Weg der Geschichte zurück. Die Stationen zeigt die Zeichnung.',
    originale: [
      AktenBild(
        datei: 'botschaften/aladdin_balkon.webp',
        breite: 480,
        hoehe: 268,
        text: 'Aladdin als Prinz Ali in der Balkonszene, um deren Ton es geht.',
        herkunft: 'Bildzitat: „Aladdin“, 1992, © Disney',
        url: 'https://www.youtube.com/watch?v=-YYHfvTMcNk',
      ),
    ],
    quellen: [
      BotschaftQuelle(
          'Neatorama: Weg des Gerüchts, nach dem Wall Street Journal',
          'https://neatorama.com/2013/05/13/Sex-in-Aladdin-Anatomy-of-a-Rumor'),
      _huffRegie,
      _seattle1995,
      _huffSito,
    ],
    bilder: [BotschaftBild.geruecht],
  ),
  BotschaftFall(
    id: 'roger_rabbit',
    titel: 'Falsches Spiel mit Roger Rabbit',
    jahr: '1988',
    kurz: 'Drei Einzelbilder auf der Laserdisc',
    sehen: 'Die erwachsene Figur Jessica Rabbit wird aus einem Taxi '
        'geschleudert und dreht sich dabei. In drei Einzelbildern fehlt '
        'gemalte Unterwäsche. Sehen kann man das nur, wenn man Bild für Bild '
        'schaltet.',
    behauptung: 'Die Zeichner hätten das absichtlich gemacht. Außerdem stehe '
        'an einer Wand im Film die private Telefonnummer des damaligen '
        'Disney-Chefs.',
    stellungnahme: 'Ein Vertreter von Disney sagte der Zeitschrift Variety '
        'sinngemäß, wer so etwas bemerke, solle sich ein eigenes Leben '
        'suchen. Der Trickfilmhistoriker Mark Kausler hält es für einen '
        'Malfehler. Zeichner Tom Sito bestätigt die Szene nicht. Er sagt '
        'aber, Zeichner hätten früher kleine Scherze in Einzelbildern '
        'versteckt.',
    danach: 'Im März 1994 berichteten Variety und CNN, danach war die '
        'Laserdisc in Läden ausverkauft. Auf der DVD wurde die Stelle '
        'farblich korrigiert, 2002 noch einmal überarbeitet.',
    originale: [
      AktenBild(
        datei: 'botschaften/laserdisc.webp',
        breite: 1280,
        hoehe: 1108,
        text: 'Eine Laserdisc im Abspielgerät, um 1989. Auf solchen Scheiben '
            'ließ sich Bild für Bild schalten. Die Scheibe im Foto ist nicht '
            'die mit dem Film.',
        herkunft: 'Dillan Payne, CC BY-SA 4.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Pioneer_CLD-1030_Laserdisc_Player_(Open_tray_with_disc).jpg',
      ),
    ],
    quellen: [
      BotschaftQuelle('MousePlanet: Jessica Rabbit',
          'https://mouseplanet.com/jessica-rabbit-drawn-to-be-bad/6636'),
      BotschaftQuelle('Wikipedia (englisch): Jessica Rabbit',
          'https://en.wikipedia.org/wiki/Jessica_Rabbit'),
      _seattle1995,
      _huffSito,
    ],
  ),
  BotschaftFall(
    id: 'clock_cleaners',
    titel: 'Donald Duck in „Clock Cleaners“',
    jahr: '1937',
    kurz: 'Was Donald zur Uhrfeder sagt',
    sehenTitel: 'Was zu hören ist',
    sehen: 'Donald Duck streitet in einem Uhrturm mit einer Uhrfeder. Seine '
        'Stimme ist dabei schwer zu verstehen.',
    behauptung: 'Donald benutze derbe Schimpfwörter.',
    stellungnahme: 'Eine Stellungnahme von Disney haben wir nicht gefunden. '
        'Der englische Wikipedia-Artikel gibt die Stelle mit „Says who?“ und '
        '„snake in the grass“ wieder, also „Sagt wer?“ und „falsche '
        'Schlange“. Der Filmsender TCM nennt den Vorwurf abwegig.',
    danach: 'Die American Family Association beschwerte sich. Die Kette '
        'Wal-Mart nahm die Kassette „Fun on the Job!“ aus dem Verkauf, laut '
        'Wikipedia 1994. Später wurde der Ton nach Angaben von TCM überdeckt.',
    originale: [
      AktenBild(
        datei: 'botschaften/clock_cleaners.webp',
        breite: 480,
        hoehe: 360,
        text: 'Donald Duck auf der Uhrfeder, mit der er gleich streitet.',
        herkunft: 'Bildzitat: „Clock Cleaners“, 1937, © Disney',
        url: 'https://www.youtube.com/watch?v=PnQ3GcqjxcU',
      ),
    ],
    quellen: [
      BotschaftQuelle('Turner Classic Movies: Clock Cleaners',
          'https://www.tcm.com/articles/1222589/clock-cleaners'),
      BotschaftQuelle('Wikipedia (englisch): Clock Cleaners',
          'https://en.wikipedia.org/wiki/Clock_Cleaners'),
    ],
  ),
  BotschaftFall(
    id: 'toy_story_2',
    abstimmung: false,
    titel: 'Toy Story 2: der Abspann',
    jahr: '1999',
    kurz: 'Eine Szene, die 20 Jahre später verschwand',
    sehen: 'Im Abspann laufen erfundene Pannen vom Dreh. In einer davon '
        'stellt die Figur Stinke-Piet zwei Barbie-Puppen eine Filmrolle in '
        'Aussicht. Dann bemerkt er die Kamera.',
    behauptung: 'Die Szene mache sich darüber lustig, dass mächtige Leute der '
        'Filmbranche Schauspielerinnen ausnutzen.',
    stellungnahme: 'Auf die Anfrage von CBS News antwortete Disney zunächst '
        'nicht. Eine spätere Erklärung haben wir nicht gefunden.',
    danach: '2019 fehlte die Szene ohne Ankündigung auf der neuen Blu-ray und '
        'in der digitalen Fassung. Medien brachten das mit der MeToo-Bewegung '
        'in Verbindung.',
    originale: [
      AktenBild(
        datei: 'botschaften/toy_story_abspann.webp',
        breite: 367,
        hoehe: 268,
        text: 'Die entfernte Szene: Woody schaut in die Schachtel, in der '
            'Stinke-Piet mit den beiden Puppen spricht.',
        herkunft: 'Bildzitat: „Toy Story 2“, 1999, © Disney/Pixar',
        url: 'https://www.youtube.com/watch?v=zFwsJtqr9Ew',
      ),
    ],
    quellen: [
      BotschaftQuelle('CBS News, 2019',
          'https://www.cbsnews.com/news/disney-deletes-toy-story-2-scene-that-jokes-about-casting-couch-sex'),
    ],
  ),
  BotschaftFall(
    id: 'fantasia',
    abstimmung: false,
    titel: 'Fantasia: was herausgeschnitten wurde',
    jahr: '1940',
    kurz: 'Girlanden und fehlende Figuren',
    sehen: 'Im Teil mit den Zentauren tragen die weiblichen Figuren Girlanden '
        'aus Blumen. In der Fassung von 1940 kamen außerdem dunkelhäutige '
        'Dienerfiguren vor. In heutigen Fassungen fehlen sie.',
    behauptung: 'Die Zentaurinnen seien zuerst ohne Oberbekleidung gezeichnet '
        'worden, die Filmzensur habe die Girlanden verlangt. Und Disney habe '
        'die rassistisch gezeichneten Dienerfiguren still entfernt, statt '
        'offen darüber zu sprechen.',
    stellungnahme: 'Eine ausdrückliche Stellungnahme von Disney zu diesen '
        'Schnitten haben wir nicht gefunden. Die DVD von 2000 wurde als '
        'ungekürzt beworben, obwohl die Dienerfiguren durch Vergrößern des '
        'Bildes aus dem Ausschnitt gerückt waren.',
    danach: 'Im Fernsehen waren die alten Bilder 1963 noch einmal zu sehen. '
        'Für die Kinofassung von 1969 wurden sie herausgeschnitten.',
    originale: [
      AktenBild(
        datei: 'botschaften/ki_fantasia.webp',
        breite: 1216,
        hoehe: 832,
        text: 'Ein Filmstreifen am Schneidetisch. So wurden Szenen früher aus '
            'einer Kopie entfernt.',
        herkunft: 'Nachgestellt mit KI, kein freies Original',
        url: '',
      ),
    ],
    quellen: [
      BotschaftQuelle('Cartoon Research: die verschwundene Figur',
          'https://cartoonresearch.com/index.php/lost-fantasia-the-disappearance-of-sunflower/'),
      BotschaftQuelle('Wikipedia (englisch): Fantasia',
          'https://en.wikipedia.org/wiki/Fantasia_(1940_film)'),
    ],
  ),
  BotschaftFall(
    id: 'loewen_plakat',
    titel: 'Der König der Löwen: das Plakat',
    jahr: '2002',
    kurz: 'Ein Umriss im Gesicht des Löwen',
    sehen: 'Auf dem Plakat zur Wiederaufführung schaut ein großes '
        'Löwengesicht aus den Wolken auf Simba herab. Nase und Maul sind nur '
        'durch Licht und Schatten angedeutet.',
    behauptung: 'Im Gesicht sei der Rücken einer fast unbekleideten Frau '
        'versteckt. Die Nase werde dann zur Unterwäsche.',
    stellungnahme: 'Eine Aussage von Disney oder von den Gestaltern des '
        'Plakats haben wir nicht gefunden. Der Autor des Artikels bei Looper '
        'meint, die Deutung verrate mehr über die Betrachter als über die '
        'Gestalter.',
    danach: 'Über das Bild wird im Netz bis heute gesprochen. Dass es '
        'zurückgezogen worden wäre, steht in unserer Quelle nicht.',
    originale: [
      AktenBild(
        datei: 'botschaften/loewen_plakat.webp',
        breite: 541,
        hoehe: 800,
        text: 'Das Plakat zur Wiederaufführung im Dezember 2002. Besprochen '
            'werden Nase und Maul des Löwen in den Wolken.',
        herkunft: 'Bildzitat: Filmplakat „The Lion King“ (IMAX), 2002, © '
            'Disney',
        url: 'https://lionking.org/imgarchive/4',
      ),
    ],
    quellen: [
      BotschaftQuelle('Looper: das Plakat',
          'https://looper.com/1614418/disney-the-lion-king-poster-steamy-secret'),
    ],
  ),
  BotschaftFall(
    id: 'sehtafel',
    titel: 'DuckTales: die Sehtafel',
    jahr: '1989',
    kurz: 'Was beim Augenarzt an der Wand steht',
    sehen: 'In der Folge „Yuppy Ducks“, zuerst gesendet am 13. November 1989, '
        'liegt Dagobert Duck im Krankenhaus. An der Wand hängt eine Sehtafel. '
        'Ihre Buchstaben ergeben „ASK ABOUT ILLUMINATI“, also „Frag nach den '
        'Illuminaten“. In einer anderen Einstellung sind die Buchstaben etwas '
        'anders.',
    behauptung: 'Die Tafel sei ein Hinweis auf einen Geheimbund, der hinter '
        'der Serie stehe.',
    stellungnahme: 'Eine Erklärung von Disney oder von den Zeichnern haben '
        'wir nicht gefunden. Das Magazin Mental Floss schreibt, es sei '
        'unklar, ob mehr als ein Scherz dahintersteckt. Ein Blogger, dem die '
        'zwei Fassungen auffielen, hält Absicht für möglich, fragt sich aber '
        'auch, ob der Ausschnitt im Netz verändert wurde.',
    danach: 'Der Ausschnitt verbreitete sich 2015 im Netz, über 25 Jahre nach '
        'der Sendung.',
    originale: [
      AktenBild(
        datei: 'botschaften/sehtafel_1.webp',
        breite: 480,
        hoehe: 360,
        text: 'Dagobert Duck beim Arzt. Rechts hängt die Tafel mit den Zeilen '
            'A, SKA, BOUT, ILLUM, INATI.',
        herkunft: 'Bildzitat: „DuckTales“, Folge „Yuppy Ducks“, 1989, © Disney',
        url: 'https://www.youtube.com/watch?v=RNu-wBcL5CE',
      ),
      AktenBild(
        datei: 'botschaften/sehtafel_2.webp',
        breite: 480,
        hoehe: 360,
        text: 'Eine andere Einstellung derselben Folge. Hier fehlt die Zeile '
            'BOUT, und die unteren Zeilen lauten anders.',
        herkunft: 'Bildzitat: „DuckTales“, Folge „Yuppy Ducks“, 1989, © Disney',
        url: 'https://www.youtube.com/watch?v=RNu-wBcL5CE',
      ),
    ],
    quellen: [
      BotschaftQuelle('Mental Floss: Versteckte Bedeutungen',
          'https://www.mentalfloss.com/entertainment/disney/disney-movies-and-tv-shows-hidden-meanings'),
      BotschaftQuelle('Lazer Horse, 5.3.2015',
          'https://www.lazerhorse.org/2015/03/05/disney-show-1989-illuminati-written-wall/amp/'),
      BotschaftQuelle('Wikipedia (englisch): Folgen von DuckTales',
          'https://en.wikipedia.org/wiki/List_of_DuckTales_(1987_TV_series)_episodes'),
    ],
    bilder: [BotschaftBild.sehtafel],
  ),
];

/// The goodwill journey of 1941. Dates from the Walt Disney Family Museum.
const reiseStationen = <BotschaftStation>[
  BotschaftStation('17. August 1941',
      'Brasilien: Ankunft in Rio de Janeiro, die Reise beginnt.'),
  BotschaftStation('Danach',
      'Argentinien: Disney erfährt hier, wie der Streik zu Hause ausgeht.'),
  BotschaftStation('Unterwegs', 'Bolivien: ein Teil der Gruppe reist hierher.'),
  BotschaftStation('Unterwegs', 'Peru: auch hier sammeln sie Eindrücke.'),
  BotschaftStation('29. September 1941',
      'Chile: Die Gruppe trifft sich in Santiago wieder.'),
  BotschaftStation('4. Oktober 1941', 'Mit dem Schiff geht es nach Hause.'),
];

/// "Bernard und Bianca": from the cinema to the recall.
const rueckrufStationen = <BotschaftStation>[
  BotschaftStation('1977', 'Der Film kommt ins Kino. Es fällt nichts auf.'),
  BotschaftStation('1983', 'Zweiter Kinostart, wieder keine Meldung.'),
  BotschaftStation('1989', 'Dritter Kinostart, wieder keine Meldung.'),
  BotschaftStation('1992',
      'Eine Kassette aus einer anderen Vorlage erscheint. Die Bilder fehlen.'),
  BotschaftStation('5. Januar 1999', 'Die neue Kassette kommt in die Läden.'),
  BotschaftStation('8. Januar 1999',
      'Drei Tage später ruft Disney 3,4 Millionen Kassetten zurück.'),
];

/// The way of the Aladdin story, after the Wall Street Journal of 24.10.1995.
/// Private people are not named.
const geruechtStationen = <BotschaftStation>[
  BotschaftStation('Frühjahr 1994',
      'Colorado: Ein Jugendlicher meint, den Satz gehört zu haben.'),
  BotschaftStation(
      'Danach', 'Kentucky: Verwandte und Bekannte erzählen es weiter.'),
  BotschaftStation('Januar 1995',
      'Iowa: Ein Student spricht im Wohnheim und in der Familie darüber.'),
  BotschaftStation(
      'Kurz darauf', 'Iowa: Die Geschichte erreicht einen Kirchenkreis.'),
  BotschaftStation(
      'März 1995', 'Die Zeitschrift Movieguide druckt den Vorwurf.'),
  BotschaftStation('Mai 1995',
      'New York: Eine Theatergruppe hört davon, dann konservative Gruppen.'),
  BotschaftStation('Juli 1995',
      'Movieguide nimmt den Vorwurf zurück. Die Geschichte läuft weiter.'),
  BotschaftStation(
      'Ende August 1995', 'Virginia: Eine Tageszeitung berichtet.'),
  BotschaftStation('Anfang September 1995',
      'Die Nachrichtenagentur AP berichtet, nun steht es im ganzen Land.'),
];
