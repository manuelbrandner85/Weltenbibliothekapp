// Symbol-Lexikon, Gruppe „Heilige Geometrie“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleGeometrie = <Symbolzeichen>[
  Symbolzeichen(
    id: 'blume_des_lebens',
    name: 'Blume des Lebens',
    weitere: ['Flower of Life'],
    gruppe: 'geometrie',
    kultur: SymbolKultur.orient,
    herkunft: 'Muster aus Kreisen, bekannt aus Assyrien im 7. Jahrhundert v. '
        'Chr., der Name ist aus den 1990er Jahren',
    bedeutung:
        'Sich überschneidende Kreise bilden ein endloses Blütenmuster. In '
        'der Esoterik steht es für den Bauplan der Schöpfung und die '
        'Verbindung von allem.',
    heute: 'Auf Schmuck, Wasserflaschen und Yogamatten.',
    wo: 'An Säulen des Osiris-Tempels in Abydos, in Moscheen, Synagogen und '
        'Kirchen',
    erzaehlt: 'Das Muster soll tausende Jahre alte Geheimlehre sein, Wasser '
        'verbessern und in Abydos in den Stein gebrannt worden sein.',
    bekannt: 'Die Zeichen in Abydos sind mit roter Farbe aufgetragen und '
        'deutlich jünger als der Tempel. Bekannt wurde der Name durch '
        'Drunvalo Melchizedek. Eine Wirkung auf Wasser ist nicht '
        'nachgewiesen.',
    aehnlich: ['samen_des_lebens', 'metatrons_wuerfel', 'vesica_piscis'],
    such: ['kreise', 'esoterik', 'muster'],
    wiki: 'Blume des Lebens',
    wikidata: 'Q913238',
    bild: Symbolbild(
      'Temple-of-Osiris Flower-of-Life 02.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f5/Temple-of-Osiris_Flower-of-Life_02.jpg/500px-Temple-of-Osiris_Flower-of-Life_02.jpg',
      urheber: 'Ray Flowers',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Muster auf einer Säule im Osiris-Tempel von Abydos, Ägypten',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Flower-of-Life-small.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/08/Flower-of-Life-small.svg/500px-Flower-of-Life-small.svg.png',
      urheber: 'User:Life of Riley',
      lizenz: 'CC BY-SA 3.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'samen_des_lebens',
    name: 'Samen des Lebens',
    weitere: ['Seed of Life'],
    gruppe: 'geometrie',
    kultur: SymbolKultur.europa,
    herkunft:
        'Sechs Kreise um einen siebten, als Rosette seit der Antike, Name '
        'modern',
    bedeutung:
        'Sieben gleich große Kreise ergeben eine sechsblättrige Blüte. In '
        'der Esoterik steht sie für die sieben Schöpfungstage.',
    heute: 'Auf Schmuck und in Meditationsbildern.',
    wo: 'An alten Möbeln, Fachwerkhäusern und Grabsteinen',
    bekannt: 'Als Zirkelschlag-Rosette ist die Figur uralt und kommt in vielen '
        'Kulturen vor, weil sie mit dem Zirkel leicht entsteht.',
    aehnlich: ['blume_des_lebens', 'sechsstern_rosette'],
    such: ['kreise', 'blüte', 'sieben'],
    wiki: 'Blume des Lebens',
    wikidata: 'Q913238',
    bild: Symbolbild(
      'Leonardo da Vinci - Codex Atlanticus folio 459r detail1.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/84/Leonardo_da_Vinci_-_Codex_Atlanticus_folio_459r_detail1.png/500px-Leonardo_da_Vinci_-_Codex_Atlanticus_folio_459r_detail1.png',
      urheber: 'Leonardo da Vinci',
      lizenz: 'Public domain',
      zeigt: 'Zeichnung von Leonardo da Vinci im Codex Atlanticus',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Seed-of-Life.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/65/Seed-of-Life.svg/500px-Seed-of-Life.svg.png',
      urheber: 'Sfoulkes at English Wikipedia',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'metatrons_wuerfel',
    name: 'Metatrons Würfel',
    weitere: ['Metatron\'s Cube'],
    gruppe: 'geometrie',
    kultur: SymbolKultur.europa,
    herkunft: 'Esoterik des späten 20. Jahrhunderts',
    bedeutung:
        'Dreizehn Kreise werden durch Linien verbunden. Darin lassen sich '
        'Umrisse der platonischen Körper finden. Der Name verweist auf den '
        'Engel Metatron der jüdischen Mystik.',
    heute: 'Auf Schmuck und in der Esoterik.',
    wo: 'In Büchern zur heiligen Geometrie',
    erzaehlt: 'Es heißt, die Figur stamme aus der alten Kabbala.',
    bekannt: 'Der Engel Metatron ist alt, die Figur unter diesem Namen taucht '
        'erst in Büchern des 20. Jahrhunderts auf.',
    aehnlich: ['blume_des_lebens', 'platonische_koerper'],
    such: ['würfel', 'engel', 'kreise'],
    wiki: 'Metatron',
    wikidata: 'Q6823289',
    bild: Symbolbild(
      'Metatrons cube.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ee/Metatrons_cube.svg/500px-Metatrons_cube.svg.png',
      urheber: 'Deathlime (at en:)',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'platonische_koerper',
    name: 'Platonische Körper',
    weitere: ['Fünf regelmäßige Körper'],
    gruppe: 'geometrie',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechenland, Platons Timaios, 4. Jahrhundert v. Chr.',
    bedeutung:
        'Nur fünf Körper haben lauter gleiche, regelmäßige Flächen. Platon '
        'ordnete Tetraeder, Würfel, Oktaeder und Ikosaeder Feuer, Erde, '
        'Luft und Wasser zu und das Dodekaeder dem All.',
    heute: 'In Mathematik, Spielwürfeln und Esoterik.',
    wo: 'In Keplers Weltmodell von 1596',
    bekannt:
        'Dass es genau fünf sind, steht bewiesen am Ende der „Elemente“ des '
        'Euklid.',
    aehnlich: ['metatrons_wuerfel', 'feuer_element'],
    such: ['würfel', 'tetraeder', 'platon'],
    wiki: 'Platonischer Körper',
    wikidata: 'Q188745',
    bild: Symbolbild(
      'Platonische Koerper im Bagno.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2a/Platonische_Koerper_im_Bagno.jpg/500px-Platonische_Koerper_im_Bagno.jpg',
      urheber: 'Zumthie at German Wikipedia',
      lizenz: 'Public domain',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'goldener_schnitt',
    name: 'Goldener Schnitt',
    weitere: ['Phi'],
    gruppe: 'geometrie',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechische Mathematik, Euklid um 300 v. Chr.',
    zeichen: 'φ',
    bedeutung:
        'Eine Strecke wird so geteilt, dass das Ganze zum großen Teil steht '
        'wie der große zum kleinen. Das Verhältnis beträgt etwa 1,618.',
    heute: 'In Gestaltung, Fotografie und Mathematik.',
    wo: 'Im Pentagramm, an Sonnenblumen und Ananas',
    erzaehlt:
        'Die Pyramiden, der Parthenon und das schönste Gesicht sollen nach '
        'dem Goldenen Schnitt gebaut sein.',
    bekannt:
        'In Pflanzen und im Pentagramm steckt das Verhältnis wirklich. Für '
        'Parthenon und Pyramiden fehlen Belege, dass die Erbauer es '
        'planten.',
    aehnlich: ['pentagramm', 'fibonacci'],
    such: ['phi', 'verhältnis', 'schönheit'],
    wiki: 'Goldener Schnitt',
    wikidata: 'Q41690',
    bild: Symbolbild(
      'De divina proportione - Vigintisex Basium Planum Vacuum.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/12/De_divina_proportione_-_Vigintisex_Basium_Planum_Vacuum.jpg/500px-De_divina_proportione_-_Vigintisex_Basium_Planum_Vacuum.jpg',
      urheber: 'Leonardo da Vinci',
      lizenz: 'Public domain',
      zeigt: 'Zeichnung von Leonardo da Vinci in Luca Paciolis Buch „De divina '
          'proportione“, 1509',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Golden ratio line percentages.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/50/Golden_ratio_line_percentages.svg/500px-Golden_ratio_line_percentages.svg.png',
      urheber:
          'Golden ratio line.svg : Traced by User:Stannered derivative work: Kmhkmh',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'fibonacci',
    name: 'Fibonacci-Spirale',
    weitere: ['Goldene Spirale'],
    gruppe: 'geometrie',
    kultur: SymbolKultur.europa,
    herkunft: 'Zahlenfolge bei Leonardo von Pisa, 1202, vorher in Indien',
    zeichen: '🌀',
    asset: 'assets/images/icons3d/spiral.webp',
    bedeutung:
        'Jede Zahl ist die Summe der beiden vorigen: 1, 1, 2, 3, 5, 8, 13. '
        'Zeichnet man Quadrate dieser Größe aneinander, entsteht eine '
        'Spirale. Sie steht für natürliches Wachstum.',
    heute: 'In Gestaltung und Mathematik.',
    wo: 'Bei Sonnenblumenkernen und Kiefernzapfen',
    erzaehlt: 'Das Gehäuse des Nautilus soll eine goldene Spirale sein.',
    bekannt: 'Der Nautilus wächst in einer regelmäßigen Spirale, sie ist aber '
        'meist enger als die goldene.',
    aehnlich: ['goldener_schnitt', 'spirale'],
    such: ['zahlen', 'wachstum', 'nautilus'],
    wiki: 'Fibonacci-Folge',
    wikidata: 'Q23835349',
    bild: Symbolbild(
      'Romanesco broccoli (Brassica oleracea).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5e/Romanesco_broccoli_%28Brassica_oleracea%29.jpg/500px-Romanesco_broccoli_%28Brassica_oleracea%29.jpg',
      urheber: 'Ivar Leidus',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Romanesco. Seine Türmchen folgen Spiralen aus der Zahlenreihe',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'FibonacciBlocks.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/95/FibonacciBlocks.svg/500px-FibonacciBlocks.svg.png',
      urheber: 'Borb',
      lizenz: 'CC BY-SA 3.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'vesica_piscis',
    name: 'Vesica Piscis',
    weitere: ['Fischblase'],
    gruppe: 'geometrie',
    kultur: SymbolKultur.antike,
    herkunft: 'Antike Geometrie, christliche Kunst des Mittelalters',
    bedeutung:
        'Zwei gleich große Kreise schneiden sich so, dass jeder durch den '
        'Mittelpunkt des anderen geht. Die mandelförmige Mitte umrahmt als '
        'Mandorla Christus oder Maria.',
    heute: 'In Kirchenkunst und Schmuck.',
    wo: 'Am Deckel des Chalice Well in Glastonbury und an gotischen '
        'Portalen',
    aehnlich: ['blume_des_lebens', 'ichthys', 'heiligenschein'],
    such: ['mandorla', 'kreise', 'mandel'],
    wiki: 'Vesica piscis',
    wikidata: 'Q3111368',
    bild: Symbolbild(
      'Chalice Well Cover.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8a/Chalice_Well_Cover.jpg/500px-Chalice_Well_Cover.jpg',
      urheber: 'Theangryblackwoman',
      lizenz: 'CC BY 2.5',
      zeigt: 'Brunnendeckel der Chalice Well in Glastonbury, England',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Vesica piscis circles.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a7/Vesica_piscis_circles.svg/500px-Vesica_piscis_circles.svg.png',
      urheber: 'Tomruen',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'sri_yantra',
    name: 'Sri Yantra',
    weitere: ['Shri Chakra'],
    gruppe: 'geometrie',
    kultur: SymbolKultur.indien,
    herkunft: 'Hinduistisches Tantra, Südindien und Kaschmir',
    bedeutung: 'Neun ineinander verschränkte Dreiecke umgeben einen Punkt. '
        'Aufwärts zeigende stehen für Shiva, abwärts zeigende für Shakti. '
        'Zusammen bilden sie ein Bild des Kosmos, das der Meditation dient.',
    heute: 'In hinduistischer Andacht und Meditation.',
    wo: 'In Tempeln, auf Kupferplatten und Hausaltären',
    bekannt: 'Die genaue Zeichnung ist schwierig, weil sich viele Linien in '
        'einem Punkt treffen müssen.',
    aehnlich: ['lotus', 'mandala', 'hexagramm'],
    such: ['yantra', 'dreieck', 'shakti'],
    wikidata: 'Q395018',
    bild: Symbolbild(
      'A Sri Yantra copper relief.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f5/A_Sri_Yantra_copper_relief.jpg/500px-A_Sri_Yantra_copper_relief.jpg',
      urheber: 'Ms Sarah Welch',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Kupferrelief',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Sri Yantra 256bw.gif',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a2/Sri_Yantra_256bw.gif/500px-Sri_Yantra_256bw.gif',
      urheber: 'N.Manytchkine',
      lizenz: 'CC BY-SA 3.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'mandala',
    name: 'Mandala',
    gruppe: 'geometrie',
    kultur: SymbolKultur.indien,
    herkunft: 'Hinduismus und Buddhismus',
    bedeutung:
        'Ein kreisförmiges Bild mit Mittelpunkt stellt die Welt oder den '
        'Palast einer Gottheit dar. Es führt den Blick von außen nach '
        'innen.',
    heute: 'In Meditation, Kunst und Ausmalbüchern.',
    wo: 'In tibetischen Klöstern, dort auch aus farbigem Sand',
    bekannt: 'Tibetische Mönche fegen ihr Sandmandala nach der Fertigstellung '
        'zusammen. Das erinnert daran, dass nichts bleibt.',
    aehnlich: ['sri_yantra', 'dharmachakra', 'medizinrad'],
    such: ['kreis', 'meditation', 'tibet'],
    wiki: 'Mandala',
    wikidata: 'Q191431',
    bild: Symbolbild(
      'Mandala1 detail.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c7/Mandala1_detail.jpg/500px-Mandala1_detail.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'labyrinth',
    name: 'Labyrinth',
    weitere: ['Kretisches Labyrinth'],
    gruppe: 'geometrie',
    kultur: SymbolKultur.antike,
    herkunft:
        'Mittelmeerraum, ältestes sicher datiertes Bild auf einer Tontafel '
        'aus Pylos, um 1200 v. Chr.',
    bedeutung:
        'Ein einziger gewundener Weg führt zur Mitte und wieder zurück. Er '
        'steht für den Lebensweg, für Prüfung und Umkehr.',
    heute: 'In Gärten, Kirchen und Therapie zum Begehen.',
    wo: 'Im Boden der Kathedrale von Chartres',
    bekannt: 'Im Labyrinth kann man sich nicht verlaufen. Verzweigte Wege mit '
        'Sackgassen heißen Irrgarten.',
    aehnlich: ['spirale', 'maeander', 'mann_im_labyrinth'],
    such: ['weg', 'chartres', 'minotaurus'],
    wiki: 'Labyrinth',
    wikidata: 'Q48963',
    bild: Symbolbild(
      'Duomo Lucca cathedrale Lucques labyrinthe.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/82/Duomo_Lucca_cathedrale_Lucques_labyrinthe.jpg/500px-Duomo_Lucca_cathedrale_Lucques_labyrinthe.jpg',
      urheber: 'Myrabella',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'torus',
    name: 'Torus',
    weitere: ['Ringform'],
    gruppe: 'geometrie',
    kultur: SymbolKultur.weltweit,
    herkunft:
        'Mathematische Form, esoterische Deutung seit dem 20. Jahrhundert',
    bedeutung:
        'Der Torus hat die Form eines Rings. In der Esoterik steht er für '
        'einen Energiefluss, der sich selbst speist.',
    heute: 'In Mathematik, Technik und Esoterik.',
    wo: 'In Fusionsanlagen und Rettungsringen',
    erzaehlt:
        'Um Herz und Erde soll ein „torusförmiges Energiefeld“ liegen, aus '
        'dem sich freie Energie gewinnen lasse.',
    bekannt:
        'Magnetfelder haben tatsächlich ähnliche Formen. Eine Maschine, die '
        'daraus mehr Energie gewinnt, als sie braucht, gibt es nicht.',
    aehnlich: ['blume_des_lebens', 'lemniskate'],
    such: ['ring', 'energie', 'magnetfeld'],
    wiki: 'Torus',
    wikidata: 'Q12510',
    bild: Symbolbild(
      'Etna Smoke Ring.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3b/Etna_Smoke_Ring.jpg/500px-Etna_Smoke_Ring.jpg',
      urheber: 'Jpakkala',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Rauchring über dem Ätna, 2023',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Torus.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/47/Torus.svg/500px-Torus.svg.png',
      urheber: 'Leonid_2',
      lizenz: 'CC BY-SA 3.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'quadratur',
    name: 'Quadratur des Kreises',
    gruppe: 'geometrie',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechische Mathematik, 5. Jahrhundert v. Chr.',
    bedeutung:
        'Gesucht war ein Quadrat mit genau der Fläche eines Kreises, nur '
        'mit Zirkel und Lineal. Als Bild steht es für das Verbinden von '
        'Himmel und Erde oder für das Unmögliche.',
    heute: 'Redensart für eine unlösbare Aufgabe.',
    wo: 'In Alchemiebildern',
    bekannt: 'Ferdinand von Lindemann bewies 1882, dass Pi transzendent ist. '
        'Damit ist die Aufgabe unlösbar.',
    aehnlich: ['stein_der_weisen', 'goldener_schnitt'],
    such: ['kreis', 'quadrat', 'pi'],
    wiki: 'Quadratur des Kreises',
    wikidata: 'Q193394',
    bild: Symbolbild(
      'A page from Archimedes\' Measurement of a Circle.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5f/A_page_from_Archimedes%27_Measurement_of_a_Circle.jpg/500px-A_page_from_Archimedes%27_Measurement_of_a_Circle.jpg',
      urheber: 'Paulus Manutius and Aldi F.',
      lizenz: 'Public domain',
      zeigt: 'Seite aus der Kreismessung des Archimedes, Druck von 1558',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      '01 Quadratur des Kreises-Einleitungsbild.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0d/01_Quadratur_des_Kreises-Einleitungsbild.svg/500px-01_Quadratur_des_Kreises-Einleitungsbild.svg.png',
      urheber:
          'Alexei Kouprianov , File:Squaring the circle.svg derivative work: Petrus3743 , n',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'lemniskate',
    name: 'Unendlichkeitszeichen',
    weitere: ['Lemniskate', 'Liegende Acht'],
    gruppe: 'geometrie',
    kultur: SymbolKultur.europa,
    herkunft: 'Mathematik, John Wallis, 1655',
    zeichen: '♾',
    asset: 'assets/images/icons3d/infinity.webp',
    bedeutung:
        'Die liegende Acht bezeichnet das Unendliche. Im Alltag steht sie '
        'für etwas, das nicht endet, etwa Liebe oder Freundschaft.',
    heute: 'In Mathematik, Schmuck und Tätowierungen.',
    wo: 'In Formeln, auf säurefreiem Papier und im Tarot',
    bekannt: 'Wallis erklärte nicht, warum er diese Form wählte. Vermutet wird '
        'eine alte römische Schreibweise für Tausend.',
    aehnlich: ['ouroboros', 'torus', 'endlosknoten'],
    such: ['acht', 'ewigkeit', 'mathematik'],
    wiki: 'Unendlichkeit',
    wikidata: 'Q6030066',
    bild: Symbolbild(
      'Wallis Arithmetica Infinitorum.png',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/3/30/Wallis_Arithmetica_Infinitorum.png',
      urheber: 'John Wallis (1616-1703)',
      lizenz: 'Public domain',
      zeigt:
          'Titelblatt der „Arithmetica Infinitorum“ von John Wallis, 1656. In '
          'dem Buch benutzt er das Zeichen',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Unicode 0x221E.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e4/Unicode_0x221E.svg/500px-Unicode_0x221E.svg.png',
      urheber: 'Kwamikagami',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
];
