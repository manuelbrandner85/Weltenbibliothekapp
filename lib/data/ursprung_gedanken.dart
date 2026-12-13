// Thoughts of the day for Ursprung: nature, peoples, old texts. Facts carry a
// source, the others are plain invitations to think.

import '../widgets/daily_revelation_card.dart';

const List<Principle> ursprungGedanken = [
  Principle(
    title: 'Acht Minuten altes Licht',
    body: 'Das Sonnenlicht auf deiner Haut war rund acht Minuten unterwegs, '
        'bevor es bei dir ankam.',
    quelle: 'https://de.wikipedia.org/wiki/Sonne',
  ),
  Principle(
    title: 'Sechs Arme',
    body: 'Schneekristalle wachsen mit sechs Armen, weil sich Wasserteilchen '
        'im Eis zu Sechsecken ordnen. Das Große folgt hier dem ganz '
        'Kleinen.',
    quelle: 'https://de.wikipedia.org/wiki/Schneeflocke',
  ),
  Principle(
    title: 'Ich bin, weil wir sind',
    body: 'Im südlichen Afrika heißt eine alte Haltung Ubuntu. Sie besagt, '
        'dass ein Mensch erst durch andere Menschen ganz Mensch wird.',
    quelle: 'https://de.wikipedia.org/wiki/Ubuntu_(Philosophie)',
  ),
  Principle(
    title: 'Nicht wissen',
    body: 'Ein ehrliches Ich weiß es nicht ist kein Ende, sondern ein Anfang.',
  ),
  Principle(
    title: 'Dein eigener Regenbogen',
    body: 'Zwei Menschen sehen nie genau denselben Regenbogen. Das Licht '
        'kommt bei jedem aus anderen Tropfen.',
    quelle: 'https://en.wikipedia.org/wiki/Rainbow',
  ),
  Principle(
    title: 'Ein Lied, das jemand ist',
    body: 'Die Samen im hohen Norden singen den Joik. Viele sagen, man singt '
        'ihn nicht über einen Freund, sondern man joikt den Freund selbst.',
    quelle: 'https://en.wikipedia.org/wiki/Joik',
  ),
  Principle(
    title: 'Alles hat seine Zeit',
    body: 'Das Buch Kohelet in der Bibel zählt auf, wofür es Zeiten gibt: zum '
        'Pflanzen und zum Ernten, zum Weinen und zum Lachen.',
    quelle: 'https://en.wikipedia.org/wiki/Ecclesiastes_3',
  ),
  Principle(
    title: 'Ebbe und Flut',
    body: 'Wenn das Meer steigt und fällt, spürst du den Mond und die Sonne. '
        'Ihre Anziehung und die Drehung der Erde bewegen das Wasser.',
    quelle: 'https://de.wikipedia.org/wiki/Gezeiten',
  ),
  Principle(
    title: 'Ein Kompass im Vogel',
    body: 'Rotkehlchen finden ihre Zugrichtung auch mit Hilfe des '
        'Erdmagnetfelds. Wolfgang Wiltschko hat das in Frankfurt gezeigt.',
    quelle: 'https://de.wikipedia.org/wiki/Magnetsinn',
  ),
  Principle(
    title: 'Mehr als dein Körper?',
    body: 'Robert Monroe war überzeugt, dass das Bewusstsein nicht an den '
        'Körper gebunden ist. Ob das stimmt, ist bis heute eine offene '
        'Frage. Wie siehst du es?',
  ),
  Principle(
    title: 'Atem und Herz',
    body: 'Beim Einatmen schlägt dein Herz etwas schneller, beim Ausatmen '
        'etwas langsamer. Beim ruhigen Atmen kannst du das am Puls spüren.',
    quelle: 'https://de.wikipedia.org/wiki/Respiratorische_Sinusarrhythmie',
  ),
  Principle(
    title: 'Das Netz unter deinen Füßen',
    body: 'Die meisten Landpflanzen leben mit Pilzen an ihren Wurzeln '
        'zusammen. Der Pilz bringt Wasser und Nährsalze, die Pflanze gibt '
        'Zucker.',
    quelle: 'https://de.wikipedia.org/wiki/Mykorrhiza',
  ),
  Principle(
    title: 'Karten aus Stäben',
    body: 'Auf den Marshallinseln bauten Seefahrer Karten aus Holzstäben und '
        'Muscheln. Sie prägten sich damit vor der Fahrt ein, wie die Wellen '
        'um die Inseln laufen.',
    quelle: 'https://de.wikipedia.org/wiki/Stabkarte',
  ),
  Principle(
    title: 'Ein Kaiser schreibt an sich selbst',
    body: 'Marc Aurel herrschte über Rom und schrieb Ermahnungen an sich '
        'selbst auf. Vermutlich sollten sie nie veröffentlicht werden.',
    quelle: 'https://de.wikipedia.org/wiki/Selbstbetrachtungen',
  ),
  Principle(
    title: 'Der verborgene Riese',
    body: 'Der Mauna Kea auf Hawaii ragt gut 4.200 Meter aus dem Meer. Von '
        'seinem Fuß am Meeresgrund aus gemessen ist er höher als der Mount '
        'Everest.',
    quelle: 'https://de.wikipedia.org/wiki/Mauna_Kea',
  ),
  Principle(
    title: 'Du bemerkst deine Gedanken',
    body: 'Ein Gedanke kommt, bleibt kurz und geht wieder. Du musst nicht '
        'jedem glauben und nicht jedem folgen.',
  ),
  Principle(
    title: 'Steine für den längsten Tag',
    body: 'Stonehenge ist so ausgerichtet, dass die Sonne zur '
        'Sommersonnenwende in der Achse der Anlage aufgeht.',
    quelle: 'https://de.wikipedia.org/wiki/Stonehenge',
  ),
  Principle(
    title: 'Das bist du',
    body: 'In den Upanishaden lehrt ein Vater seinen Sohn, dass sein '
        'Innerstes und der Grund der Welt dasselbe sind. Der Satz dazu '
        'heißt Tat tvam asi.',
    quelle: 'https://en.wikipedia.org/wiki/Tat_Tvam_Asi',
  ),
  Principle(
    title: 'Zwei, die eins wurden',
    body: 'Eine Flechte ist kein einzelnes Lebewesen. Ein Pilz und eine Alge '
        'oder ein Bakterium bilden zusammen etwas, das keiner von beiden '
        'allein kann.',
    quelle: 'https://de.wikipedia.org/wiki/Flechte',
  ),
  Principle(
    title: 'Ohne Kompass über den Pazifik',
    body: 'Seefahrer in Polynesien fanden kleine Inseln mit Hilfe von '
        'Sternen, Wellen, Wind und Vögeln. Ihr Wissen gaben sie mündlich '
        'weiter.',
    quelle: 'https://en.wikipedia.org/wiki/Polynesian_navigation',
  ),
  Principle(
    title: 'Der Fluss',
    body: 'Heraklit verglich das Leben mit einem Fluss. Wer wieder '
        'hineinsteigt, den umströmt immer neues Wasser.',
    quelle: 'https://de.wikipedia.org/wiki/Panta_rhei',
  ),
  Principle(
    title: 'Wirken ohne Drängen',
    body: 'Das Tao Te King rät dem Weisen, zu wirken, ohne zu drängen, und zu '
        'lehren, ohne viele Worte zu machen.',
    quelle: 'https://de.wikipedia.org/wiki/Daodejing',
  ),
  Principle(
    title: 'Klein und kaum zu erschüttern',
    body: 'Bärtierchen sind kaum größer als ein Sandkorn. Trocknet ihr Moos '
        'aus, ziehen sie sich zusammen und warten, bis wieder Wasser kommt.',
    quelle: 'https://de.wikipedia.org/wiki/B%C3%A4rtierchen',
  ),
  Principle(
    title: 'Ein Strahl im Winter',
    body: 'Im irischen Newgrange fällt das Licht der aufgehenden Sonne um die '
        'Wintersonnenwende durch eine kleine Öffnung bis in die innerste '
        'Kammer.',
    quelle: 'https://en.wikipedia.org/wiki/Newgrange',
  ),
  Principle(
    title: 'Bruder Sonne, Schwester Mond',
    body: 'Franz von Assisi lobte in seinem Sonnengesang Sonne, Wind, Wasser '
        'und Feuer wie Geschwister.',
    quelle: 'https://de.wikipedia.org/wiki/Sonnengesang_(Franz_von_Assisi)',
  ),
  Principle(
    title: 'Älter als die Pyramiden',
    body: 'In den Bergen Kaliforniens wächst eine Kiefer, die rund 4.850 '
        'Jahre alt ist. Solche Bäume leben langsam, auf kargem Boden und im '
        'Wind.',
    quelle: 'https://de.wikipedia.org/wiki/Langlebige_Kiefer',
  ),
  Principle(
    title: 'Wege aus Liedern',
    body: 'Für die Aborigines Australiens ist das Land von Liedwegen '
        'durchzogen. Die Lieder beschreiben Felsen, Wasserstellen und '
        'andere Wegmarken.',
    quelle: 'https://en.wikipedia.org/wiki/Songline',
  ),
  Principle(
    title: 'Staunen',
    body: 'Kinder fragen warum, bis niemand mehr antworten kann. Genau dort '
        'fangen die guten Fragen an.',
  ),
  Principle(
    title: 'Resonanz',
    body: 'Schlägst du eine Stimmgabel an, beginnt eine zweite mit demselben '
        'Ton leise mitzuschwingen. Bei Menschen ist das nur ein Bild, aber '
        'gute Laune steckt oft an.',
    quelle: 'https://en.wikipedia.org/wiki/Sympathetic_resonance',
  ),
  Principle(
    title: 'Der weiteste Blick',
    body: 'Die Andromedagalaxie ist rund 2,5 Millionen Lichtjahre entfernt. '
        'In einer dunklen Herbstnacht kannst du sie ohne Fernglas als '
        'blassen Fleck sehen.',
    quelle: 'https://de.wikipedia.org/wiki/Andromedagalaxie',
  ),
  Principle(
    title: 'Der Himmel auf Bronze',
    body: 'Die Himmelsscheibe von Nebra zeigt Sonne oder Vollmond, Mondsichel '
        'und Sterne. Sie wurde vor etwa 3.600 Jahren vergraben.',
    quelle: 'https://de.wikipedia.org/wiki/Himmelsscheibe_von_Nebra',
  ),
  Principle(
    title: 'So leicht wie eine Feder',
    body: 'Im alten Ägypten glaubte man, dass nach dem Tod das Herz gegen die '
        'Feder der Maat gewogen wird. Sie stand für Wahrheit und Ordnung.',
    quelle: 'https://de.wikipedia.org/wiki/Maat_(%C3%A4gyptische_Mythologie)',
  ),
  Principle(
    title: 'Von Pol zu Pol',
    body: 'Die Küstenseeschwalbe brütet im hohen Norden und verbringt unseren '
        'Winter am Rand der Antarktis. Kaum ein Tier zieht weiter.',
    quelle: 'https://de.wikipedia.org/wiki/K%C3%BCstenseeschwalbe',
  ),
  Principle(
    title: 'Die Lücke zwischen zwei Gedanken',
    body: 'Manchmal ist es für einen Moment ganz still im Kopf. Du kannst '
        'diese Stille nicht erzwingen, aber du kannst sie bemerken.',
  ),
  Principle(
    title: 'An der Tempelwand',
    body: 'Am Apollontempel von Delphi stand der Rat: Erkenne dich selbst. '
        'Gleich daneben stand ein zweiter: Nichts im Übermaß.',
    quelle: 'https://de.wikipedia.org/wiki/Gnothi_seauton',
  ),
  Principle(
    title: 'Träume und schnelle Augen',
    body: 'Wenn du lebhaft träumst, bewegen sich oft deine Augen unter den '
        'Lidern. Das fiel Forschern erst 1953 auf.',
    quelle: 'https://de.wikipedia.org/wiki/REM-Schlaf',
  ),
  Principle(
    title: 'Ein langsamer Abschied',
    body: 'Der Mond entfernt sich jedes Jahr um knapp vier Zentimeter von der '
        'Erde.',
    quelle: 'https://de.wikipedia.org/wiki/Mond',
  ),
  Principle(
    title: 'Bilder im Dunkel',
    body: 'In der Höhle von Chauvet malten Menschen schon vor mehr als 30.000 '
        'Jahren Löwen, Pferde und Nashörner.',
    quelle: 'https://de.wikipedia.org/wiki/Chauvet-H%C3%B6hle',
  ),
  Principle(
    title: 'Die Weltenesche',
    body: 'In der nordischen Edda trägt der Baum Yggdrasil die ganze Welt. '
        'Drei Wurzeln halten ihn, und an jeder liegt eine Quelle.',
    quelle: 'https://de.wikipedia.org/wiki/Yggdrasil',
  ),
  Principle(
    title: 'Worauf du achtest',
    body: 'Was du beachtest, bestimmt, was du vom Tag mitbekommst. Such dir '
        'heute eine Sache aus, die du wirklich sehen willst.',
  ),
  Principle(
    title: 'Sternenstoff',
    body: 'Der Kohlenstoff in deinem Körper und das Eisen in deinem Blut sind '
        'einst in Sternen entstanden.',
    quelle: 'https://de.wikipedia.org/wiki/Stellare_Nukleosynthese',
  ),
  Principle(
    title: 'Ein Hymnus, der fragt',
    body: 'Ein Schöpfungslied im indischen Rigveda endet mit einer offenen '
        'Frage: Vielleicht weiß selbst der höchste Wächter nicht, woher '
        'alles kam.',
    quelle: 'https://en.wikipedia.org/wiki/Nasadiya_Sukta',
  ),
  Principle(
    title: 'Der blinde Fleck',
    body: 'In jedem Auge gibt es eine Stelle, an der du nichts siehst. Dein '
        'Gehirn füllt sie so geschickt auf, dass sie dir nie auffällt.',
    quelle: 'https://de.wikipedia.org/wiki/Blinder_Fleck_(Auge)',
  ),
  Principle(
    title: 'Immer dasselbe Gesicht',
    body: 'Der Mond dreht sich in derselben Zeit um sich selbst, in der er '
        'die Erde umkreist. Deshalb sehen alle Menschen seit jeher dieselbe '
        'Seite.',
    quelle: 'https://de.wikipedia.org/wiki/Gebundene_Rotation',
  ),
  Principle(
    title: 'Schrift aus Knoten',
    body: 'Die Inka verwalteten ein riesiges Reich mit Knotenschnüren. Farbe, '
        'Lage und Art der Knoten trugen die Nachricht.',
    quelle: 'https://de.wikipedia.org/wiki/Quipu',
  ),
  Principle(
    title: 'Langsam gehen',
    body: 'Wer langsam geht, sieht mehr. Das gilt im Wald genauso wie beim '
        'Nachdenken.',
  ),
  Principle(
    title: 'Der Tanz der Bienen',
    body: 'Eine Honigbiene zeigt ihren Schwestern mit einem Tanz, in welcher '
        'Richtung und wie weit entfernt Futter zu finden ist. Karl von '
        'Frisch hat diese Sprache entschlüsselt.',
    quelle: 'https://de.wikipedia.org/wiki/Tanzsprache',
  ),
  Principle(
    title: 'Spiralen in der Sonnenblume',
    body: 'Die Kerne einer Sonnenblume liegen in Spiralen. Zählst du sie, '
        'kommst du oft auf Zahlen wie 34 und 55 aus der Fibonacci-Folge.',
    quelle: 'https://de.wikipedia.org/wiki/Fibonacci-Folge',
  ),
  Principle(
    title: 'Die älteste Frage',
    body: 'Im Gilgamesch-Epos sucht ein König nach dem ewigen Leben. Am Ende '
        'muss er einsehen, dass Leben und Sterben zusammengehören.',
    quelle: 'https://de.wikipedia.org/wiki/Gilgamesch-Epos',
  ),
  Principle(
    title: 'Verbunden, aber ohne Botschaft',
    body: 'Misst du eines von zwei verschränkten Teilchen, passt das Ergebnis '
        'am anderen dazu, egal wie weit es weg ist. Eine Nachricht lässt '
        'sich damit nicht schneller als das Licht schicken.',
    quelle: 'https://de.wikipedia.org/wiki/Quantenverschr%C3%A4nkung',
  ),
  Principle(
    title: 'Unzählbar viele Sonnen',
    body: 'In unserer Milchstraße stehen mindestens hundert Milliarden '
        'Sterne. Mit bloßem Auge siehst du in einer dunklen Nacht nur ein '
        'paar Tausend davon.',
    quelle: 'https://de.wikipedia.org/wiki/Milchstra%C3%9Fe',
  ),
  Principle(
    title: 'Ein klarer Vorsatz',
    body: 'Ein Ziel, das du in einem Satz aufschreiben kannst, behältst du '
        'leichter im Blick. Den Weg dorthin gehst du mit kleinen Schritten.',
  ),
  Principle(
    title: 'Die erste Stimme mit Namen',
    body: 'Enheduanna war Priesterin in der Stadt Ur und schrieb Hymnen. Sie '
        'gilt als die älteste Dichterin, deren Namen wir kennen.',
    quelle: 'https://de.wikipedia.org/wiki/En-hedu-anna',
  ),
  Principle(
    title: 'Der Kalender im Holz',
    body: 'Bäume legen in unseren Breiten jedes Jahr einen Ring an. Forscher '
        'haben viele Hölzer aneinandergereiht und können so über 12.000 '
        'Jahre zurückzählen.',
    quelle: 'https://de.wikipedia.org/wiki/Dendrochronologie',
  ),
  Principle(
    title: 'Ein Lied für alle',
    body: 'Alle männlichen Buckelwale einer Gegend singen dasselbe Lied, und '
        'es verändert sich von Jahr zu Jahr.',
    quelle: 'https://en.wikipedia.org/wiki/Whale_vocalization',
  ),
  Principle(
    title: 'Wer bin ich, von wem komme ich',
    body: 'Māori stellen sich mit ihren Vorfahren, ihrem Berg und ihrem Fluss '
        'vor. Herkunft und Land gehören für sie zusammen.',
    quelle: 'https://en.wikipedia.org/wiki/Pepeha',
  ),
  Principle(
    title: 'Kurz vor dem Schlaf',
    body: 'Beim Dösen und im leichten Schlaf zeigt die Hirnstrommessung viele '
        'langsame Thetawellen mit vier bis acht Schwingungen in der '
        'Sekunde. Es ist ein natürlicher Übergang, keine Heilkraft.',
    quelle: 'https://de.wikipedia.org/wiki/Elektroenzephalografie',
  ),
  Principle(
    title: 'Kopf wach, Körper schläft',
    body: 'So beschreibt Robert Monroe die erste Stufe seines '
        'Übungsprogramms. Dein Körper wird schwer und ruhig, und du bleibst '
        'trotzdem wach.',
  ),
  Principle(
    title: 'Worte vor allen anderen',
    body: 'Die Haudenosaunee in Nordamerika kennen eine lange Dankrede. Sie '
        'dankt den Menschen, der Erde, dem Wasser, den Pflanzen, den Tieren '
        'und den Sternen.',
    quelle: 'https://en.wikipedia.org/wiki/Thanksgiving_Address',
  ),
  Principle(
    title: 'Menschen aus Mais',
    body: 'Im Popol Vuh der Maya formen die Schöpfer die ersten Menschen nach '
        'zwei Fehlversuchen aus Mais.',
    quelle: 'https://en.wikipedia.org/wiki/Popol_Vuh',
  ),
];
