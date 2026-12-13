// Symbol-Lexikon, Gruppe „Hinduismus und Indien“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleHinduismus = <Symbolzeichen>[
  Symbolzeichen(
    id: 'om',
    name: 'Om',
    weitere: ['Aum'],
    gruppe: 'hinduismus',
    kultur: SymbolKultur.indien,
    herkunft: 'Indien, Upanishaden, 1. Jahrtausend v. Chr.',
    zeichen: '🕉',
    asset: 'assets/images/icons3d/om.webp',
    bedeutung:
        'Die Silbe gilt als Urklang, aus dem alles entstand. Hinduisten, '
        'Buddhisten, Jainas und Sikhs sprechen sie zu Beginn von Gebeten.',
    heute: 'In Andacht, Yoga und Meditation.',
    wo: 'In Tempeln, auf Schmuck und Yogamatten',
    erzaehlt: 'Die Erde soll mit 136,1 Hertz genau in diesem Ton schwingen.',
    bekannt:
        'Der Wert ist eine rechnerische Umlegung der Jahreslänge auf einen '
        'Ton durch Hans Cousto. Hörbar schwingt die Erde so nicht.',
    aehnlich: ['lotus', 'sri_yantra', 'mantra_mani'],
    such: ['klang', 'yoga', 'mantra'],
    wiki: 'Om',
    wikidata: 'Q184128',
    bild: Symbolbild(
      '1 Om symbol at 11th-century Hindu temple in Chitradurga fort Karnataka India.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fb/1_Om_symbol_at_11th-century_Hindu_temple_in_Chitradurga_fort_Karnataka_India.jpg/500px-1_Om_symbol_at_11th-century_Hindu_temple_in_Chitradurga_fort_Karnataka_India.jpg',
      urheber: 'Ms Sarah Welch',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Zeichen an einem Tempel in der Festung Chitradurga, Südindien',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Aum.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4d/Aum.svg/500px-Aum.svg.png',
      urheber: 'Original: Unknown Vector: Melian',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'swastika',
    name: 'Swastika',
    weitere: ['Sanskrit: Glückszeichen'],
    gruppe: 'hinduismus',
    kultur: SymbolKultur.indien,
    herkunft: 'Über 5000 Jahre alt, Industal, Vorderasien und Europa',
    bedeutung: 'Das Sanskrit-Wort bedeutet etwa „das Heilbringende“. Für '
        'Hinduisten, Buddhisten und Jainas ist das Zeichen bis heute ein '
        'Glückssymbol.',
    heute: 'An Türen, Tempeln und bei Hochzeiten in Asien, in Japan auf Karten '
        'für Tempel.',
    wo: 'In Tempeln Indiens, Chinas und Japans',
    erzaehlt: 'Nur die Drehrichtung soll das gute vom bösen Zeichen '
        'unterscheiden.',
    bekannt: 'Beide Richtungen kommen in Asien vor. Der Nationalsozialismus '
        'machte es zum Zeichen von Massenmord. In Deutschland ist das '
        'Hakenkreuz nach § 86a StGB verboten; religiöse Verwendung und '
        'Aufklärung sind davon ausgenommen.',
    aehnlich: ['extrem_hakenkreuz', 'radkreuz', 'maeander'],
    such: ['glück', 'indien', 'hakenkreuz'],
    wiki: 'Swastika',
    wikidata: 'Q45513',
    bild: Symbolbild(
      'Samarra bowl.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1d/Samarra_bowl.jpg/500px-Samarra_bowl.jpg',
      urheber: 'Dbachmann',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Schale aus Samarra im heutigen Irak, um 4000 v. Chr., '
          'Vorderasiatisches Museum Berlin',
      foto: true,
    ),
    rechtshinweis: true,
  ),
  Symbolzeichen(
    id: 'lotus',
    name: 'Lotos',
    weitere: ['Padma'],
    gruppe: 'hinduismus',
    kultur: SymbolKultur.indien,
    herkunft: 'Indien, hinduistisch und buddhistisch',
    zeichen: '🪷',
    asset: 'assets/images/icons3d/lotus.webp',
    bedeutung:
        'Die Blüte wächst aus dem Schlamm und bleibt rein. Sie steht für '
        'Reinheit, Erkenntnis und den Sitz der Götter.',
    heute: 'Nationalblume Indiens und Zeichen im Yoga.',
    wo: 'Unter Buddhafiguren und in Chakra-Bildern',
    bekannt:
        'Wasser perlt am Blatt ab, weil feine Wachsnoppen es abweisen. Die '
        'Technik nennt das Lotoseffekt.',
    aehnlich: ['lotus_aegypten', 'chakra', 'om'],
    such: ['blüte', 'reinheit', 'erleuchtung'],
    wiki: 'Lotosblumen',
    wikidata: 'Q207427',
    bild: Symbolbild(
      'Nelumbo nucifera1.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/31/Nelumbo_nucifera1.jpg/500px-Nelumbo_nucifera1.jpg',
      urheber: 'Shin-改',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'trishula',
    name: 'Trishula',
    weitere: ['Dreizack Shivas'],
    gruppe: 'hinduismus',
    kultur: SymbolKultur.indien,
    herkunft: 'Indien',
    zeichen: '🔱',
    asset: 'assets/images/icons3d/trident.webp',
    bedeutung:
        'Die drei Zacken stehen für Schöpfen, Erhalten und Zerstören oder '
        'für drei Grundkräfte der Natur. Shiva trägt ihn.',
    heute: 'An Shiva-Tempeln und bei Pilgern.',
    wo: 'In Tempeln und am Ganges',
    aehnlich: ['dreizack', 'om', 'damaru'],
    such: ['shiva', 'dreiheit'],
    wiki: 'Trishula',
    wikidata: 'Q3539698',
    bild: Symbolbild(
      '11th century Trishul with Shaivism Ardhanarishvara, Cleveland Museum of Art.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e2/11th_century_Trishul_with_Shaivism_Ardhanarishvara%2C_Cleveland_Museum_of_Art.jpg/500px-11th_century_Trishul_with_Shaivism_Ardhanarishvara%2C_Cleveland_Museum_of_Art.jpg',
      urheber: 'Gary Kirchenbauer (photographer)',
      lizenz: 'CC0',
      zeigt: 'Indischer Dreizack, 11. Jahrhundert, Cleveland Museum of Art',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'damaru',
    name: 'Damaru',
    weitere: ['Sanduhrtrommel'],
    gruppe: 'hinduismus',
    kultur: SymbolKultur.indien,
    herkunft: 'Indien und Tibet',
    zeichen: '🥁',
    asset: 'assets/images/icons3d/drum.webp',
    bedeutung: 'Mit der kleinen Trommel gibt Shiva beim Tanz den Takt der '
        'Schöpfung.',
    heute: 'In Andacht und tibetischem Ritual.',
    wo: 'In der Hand des tanzenden Shiva',
    aehnlich: ['trishula', 'vajra'],
    such: ['trommel', 'shiva', 'tanz'],
    wiki: 'Damaru',
    wikidata: 'Q1158229',
    bild: Symbolbild(
      'Tibetan - Hand Drum - Walters 73144.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/69/Tibetan_-_Hand_Drum_-_Walters_73144.jpg/500px-Tibetan_-_Hand_Drum_-_Walters_73144.jpg',
      urheber: 'Walters Art Museum',
      lizenz: 'Public domain',
      zeigt: 'Tibetische Handtrommel, Walters Art Museum',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'chakra',
    name: 'Chakra-Symbole',
    weitere: ['Sieben Chakren'],
    gruppe: 'hinduismus',
    kultur: SymbolKultur.indien,
    herkunft: 'Indisches Tantra, 1. und 2. Jahrtausend',
    bedeutung:
        'Das Wort bedeutet „Rad“. Gemeint sind Punkte im Körper, die man '
        'sich bei der Meditation vorstellt, jeder mit eigener Lotosblüte.',
    heute: 'In Yoga und Esoterik.',
    wo: 'In Yogastudios',
    erzaehlt: 'Jedes Chakra soll seit jeher eine Regenbogenfarbe haben.',
    bekannt: 'Die Regenbogenfolge entstand im Westen im 20. Jahrhundert. Alte '
        'Texte nennen andere Farben und unterschiedlich viele Chakren. '
        'Messen lassen sie sich nicht.',
    aehnlich: ['lotus', 'om', 'sri_yantra'],
    such: ['energie', 'yoga', 'kundalini'],
    wiki: 'Chakra',
    wikidata: 'Q180720',
    bild: Symbolbild(
      'Yogin in meditation chakras kundalini snake.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d4/Yogin_in_meditation_chakras_kundalini_snake.jpg/500px-Yogin_in_meditation_chakras_kundalini_snake.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      zeigt: 'Indische Malerei eines Yogi mit den Chakren',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'drittes_auge',
    name: 'Tilaka und Bindi',
    weitere: ['Stirnzeichen', 'Drittes Auge'],
    gruppe: 'hinduismus',
    kultur: SymbolKultur.indien,
    herkunft: 'Indien',
    bedeutung:
        'Der Punkt zwischen den Brauen betont den Sitz der inneren Schau. '
        'Das Tilaka zeigt, welcher Richtung ein Gläubiger angehört.',
    heute: 'Als religiöses Zeichen und Schmuck.',
    wo: 'In Indien und auf Festen',
    erzaehlt: 'Die Zirbeldrüse soll das echte dritte Auge sein.',
    bekannt: 'Die Zirbeldrüse bildet das Schlafhormon Melatonin. Bei manchen '
        'Reptilien gibt es tatsächlich ein lichtempfindliches Scheitelauge, '
        'beim Menschen nicht.',
    aehnlich: ['auge_vorsehung', 'chakra', 'horusauge'],
    such: ['stirn', 'zirbeldrüse', 'punkt'],
    wiki: 'Bindi',
    wikidata: 'Q747901',
    bild: Symbolbild(
      'Indian Woman with bindi.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/38/Indian_Woman_with_bindi.jpg/500px-Indian_Woman_with_bindi.jpg',
      urheber: 'Steve Evans aka "babasteve',
      lizenz: 'CC BY 2.0',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'ganesha',
    name: 'Ganesha',
    weitere: ['Elefantengott'],
    gruppe: 'hinduismus',
    kultur: SymbolKultur.indien,
    herkunft: 'Indien, seit etwa 5. Jahrhundert',
    zeichen: '🐘',
    asset: 'assets/images/icons3d/cab_elephant.webp',
    bedeutung:
        'Der Gott mit Elefantenkopf räumt Hindernisse weg. Man ruft ihn an, '
        'bevor man etwas beginnt.',
    heute: 'An Eingängen, in Autos und Geschäften.',
    wo: 'In Tempeln und auf Hochzeitskarten',
    aehnlich: ['elefant', 'om'],
    such: ['glück', 'anfang', 'indien'],
    wiki: 'Ganesha',
    wikidata: 'Q1579',
    bild: Symbolbild(
      'Stele of Ganesha, India, 700s-1200s AD, stone - Dallas Museum of Art - DSC05018.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1e/Stele_of_Ganesha%2C_India%2C_700s-1200s_AD%2C_stone_-_Dallas_Museum_of_Art_-_DSC05018.jpg/500px-Stele_of_Ganesha%2C_India%2C_700s-1200s_AD%2C_stone_-_Dallas_Museum_of_Art_-_DSC05018.jpg',
      urheber: 'Daderot',
      lizenz: 'Public domain',
      zeigt:
          'Indische Steinplatte, 8. bis 13. Jahrhundert, Dallas Museum of Art',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'kuh_indien',
    name: 'Heilige Kuh',
    gruppe: 'hinduismus',
    kultur: SymbolKultur.indien,
    herkunft: 'Indien',
    bedeutung: 'Die Kuh gibt Milch und Dünger und steht für Mutterschaft und '
        'Gewaltlosigkeit. Sie wird geehrt, aber nicht als Gott angebetet.',
    heute: 'Im Alltag Indiens, in vielen Bundesstaaten gesetzlich geschützt.',
    wo: 'Auf Straßen und in Tempelbildern',
    aehnlich: ['stier_tier', 'lotus'],
    such: ['indien', 'mutter'],
    wiki: 'Heilige Kuh',
    wikidata: 'Q1178242',
    bild: Symbolbild(
      'Mahimsyat.sarva.bhutani(veda).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/62/Mahimsyat.sarva.bhutani%28veda%29.jpg/500px-Mahimsyat.sarva.bhutani%28veda%29.jpg',
      urheber: 'Abdel Sinoctou',
      lizenz: 'Public domain',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'mehndi',
    name: 'Mehndi',
    weitere: ['Hennamuster'],
    gruppe: 'hinduismus',
    kultur: SymbolKultur.indien,
    herkunft: 'Indien, Naher Osten und Nordafrika',
    bedeutung: 'Feine Muster aus Henna schmücken Hände und Füße, vor allem bei '
        'Hochzeiten. Sie stehen für Freude und Segen.',
    heute: 'Bei Hochzeiten und Festen.',
    wo: 'Auf Händen von Bräuten',
    erzaehlt: 'Je dunkler die Farbe, desto stärker die Liebe, heißt es.',
    bekannt: 'Wie dunkel das Muster wird, hängt vom Henna, von der Einwirkzeit '
        'und von der Haut ab.',
    aehnlich: ['hamsa', 'lotus'],
    such: ['henna', 'hochzeit', 'hand'],
    wiki: 'Mehndi',
    wikidata: 'Q769843',
    bild: Symbolbild(
      'Henna tattoo (Mehndi) at a wedding in India 01.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/00/Henna_tattoo_%28Mehndi%29_at_a_wedding_in_India_01.jpg/500px-Henna_tattoo_%28Mehndi%29_at_a_wedding_in_India_01.jpg',
      urheber: 'Kritzolina',
      lizenz: 'CC BY-SA 4.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'garuda',
    name: 'Garuda',
    gruppe: 'hinduismus',
    kultur: SymbolKultur.indien,
    herkunft: 'Indien und Südostasien',
    zeichen: '🦅',
    asset: 'assets/images/icons3d/cab_eagle.webp',
    bedeutung:
        'Das Vogelwesen ist das Reittier Vishnus und Feind der Schlangen. '
        'Es steht für Kraft und Freiheit.',
    heute: 'Wappen Indonesiens und Thailands.',
    wo: 'Auf Pässen, Geld und Tempeln',
    aehnlich: ['adler', 'simurgh', 'schlange'],
    such: ['vogel', 'vishnu', 'indonesien'],
    wiki: 'Garuda',
    wikidata: 'Q188676',
    bild: Symbolbild(
      'Wat Ratchaburana 2012-12-29 (002).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/69/Wat_Ratchaburana_2012-12-29_%28002%29.jpg/500px-Wat_Ratchaburana_2012-12-29_%28002%29.jpg',
      urheber: 'oft-quoted Mandrake Silvertongue',
      lizenz: 'CC BY 2.0',
      zeigt: 'Stuckfigur am Wat Ratchaburana in Ayutthaya, Thailand',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Emblem of Thailand.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8f/Emblem_of_Thailand.svg/500px-Emblem_of_Thailand.svg.png',
      urheber: 'Sodacan',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'khanda',
    name: 'Khanda',
    weitere: ['Zeichen der Sikhs'],
    gruppe: 'hinduismus',
    kultur: SymbolKultur.indien,
    herkunft: 'Punjab, heutige Form aus dem 20. Jahrhundert',
    bedeutung:
        'Ein zweischneidiges Schwert steht in einem Ring, umgeben von zwei '
        'Säbeln. Der Ring steht für den einen Gott, die Säbel für '
        'geistliche und weltliche Verantwortung.',
    heute: 'Zeichen des Sikhismus.',
    wo: 'An Gurdwaras und auf Fahnen',
    aehnlich: ['schwert', 'om'],
    such: ['sikh', 'punjab'],
    wikidata: 'Q1570211',
    bild: Symbolbild(
      'Punjabi (Gurmukhi) promotional flyer advertising the upcoming birthday celebration of Guru Gobind Singh on 27 December 1911, Vancouver, Canada, circa December 1911 (detail of khanda symbol).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/76/Punjabi_%28Gurmukhi%29_promotional_flyer_advertising_the_upcoming_birthday_celebration_of_Guru_Gobind_Singh_on_27_December_1911%2C_Vancouver%2C_Canada%2C_circa_December_1911_%28detail_of_khanda_symbol%29.jpg/500px-thumbnail.jpg',
      urheber: 'Khalsa Diwan Society of Vancouver',
      lizenz: 'Public domain',
      zeigt: 'Zeichen auf einem Flugblatt der Sikhs in Vancouver, 1911',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Khanda emblem.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7c/Khanda_emblem.svg/500px-Khanda_emblem.svg.png',
      urheber: 'Fred the Oyster',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'ahimsa_hand',
    name: 'Ahimsa-Hand',
    weitere: ['Jaina-Hand'],
    gruppe: 'hinduismus',
    kultur: SymbolKultur.indien,
    herkunft: 'Jainismus',
    bedeutung: 'In der Handfläche steht ein Rad mit dem Wort Ahimsa, '
        'Gewaltlosigkeit. Die Hand sagt: Halte ein, bevor du jemandem '
        'schadest.',
    heute: 'Zeichen des Jainismus.',
    wo: 'In Jaina-Tempeln',
    aehnlich: ['dharmachakra', 'hamsa'],
    such: ['jaina', 'gewaltlosigkeit', 'hand'],
    wiki: 'Ahimsa',
    wikidata: 'Q178498',
    bild: Symbolbild(
      'Ahimsa Jainism.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fc/Ahimsa_Jainism.svg/500px-Ahimsa_Jainism.svg.png',
      urheber: 'Chainwit.',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
];
