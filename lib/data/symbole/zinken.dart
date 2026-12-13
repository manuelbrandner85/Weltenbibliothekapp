// Symbol-Lexikon, Gruppe „Zinken und Geheimzeichen“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleZinken = <Symbolzeichen>[
  Symbolzeichen(
    id: 'gaunerzinken',
    name: 'Gaunerzinken',
    weitere: ['Zinken'],
    gruppe: 'zinken',
    kultur: SymbolKultur.europa,
    herkunft: 'Mitteleuropa, seit dem 16. Jahrhundert',
    bedeutung:
        'Kleine Zeichen an Häusern sagten Fahrenden, ob es Essen gab oder '
        'einen bissigen Hund.',
    heute: 'Heute vor allem in Polizeiwarnungen und Museen.',
    wo: 'An Türpfosten und Zäunen',
    erzaehlt:
        'Einbrecherbanden sollen so Häuser markieren, Listen dazu kursieren '
        'jedes Jahr.',
    bekannt:
        'Alte Zinken sind belegt. Die Polizei findet heute nur selten echte '
        'Markierungen und rät, Auffälliges zu melden und wegzuwischen.',
    aehnlich: ['zinken_essen', 'zinken_hund', 'kreidezeichen'],
    such: ['einbruch', 'hausierer', 'polizei'],
    wiki: 'Zinken (Geheimzeichen)',
    wikidata: 'Q204731',
    bild: Symbolbild(
      'Hobo signs and symbols.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/31/Hobo_signs_and_symbols.jpg/500px-Hobo_signs_and_symbols.jpg',
      urheber: 'Ryan Somma',
      lizenz: 'CC BY 2.0',
      zeigt: 'Tafel mit Zeichen amerikanischer Wanderarbeiter, National '
          'Cryptologic Museum',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Gaunerzinken 3a.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c6/Gaunerzinken_3a.png/500px-Gaunerzinken_3a.png',
      urheber: 'Manfred Brückels',
      lizenz: 'CC BY-SA 3.0',
    ),
  ),
  Symbolzeichen(
    id: 'zinken_essen',
    name: 'Zinken: Hier gibt es etwas',
    weitere: ['Kreis oder Kreuz'],
    gruppe: 'zinken',
    kultur: SymbolKultur.europa,
    herkunft: 'Mitteleuropa, 19. und frühes 20. Jahrhundert',
    asset: 'assets/images/icons3d/bowl.webp',
    bedeutung:
        'Ein Kreis oder ein Kreuz im Kreis konnte bedeuten, dass man hier '
        'Geld oder Brot bekam.',
    heute: 'In Sammlungen.',
    wo: 'In alten Polizeibüchern',
    bekannt:
        'Die Zeichen waren nie einheitlich. Derselbe Kreis konnte anderswo '
        'etwas anderes heißen.',
    aehnlich: ['gaunerzinken', 'zinken_hund'],
    such: ['brot', 'bettler', 'kreis'],
    wiki: 'Zinken (Geheimzeichen)',
    wikidata: 'Q204731',
    bild: Symbolbild(
      'Hobo signs and symbols.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/31/Hobo_signs_and_symbols.jpg/500px-Hobo_signs_and_symbols.jpg',
      urheber: 'Ryan Somma',
      lizenz: 'CC BY 2.0',
      zeigt: 'Tafel mit Zeichen amerikanischer Wanderarbeiter, National '
          'Cryptologic Museum',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zinken_hund',
    name: 'Zinken: Bissiger Hund',
    weitere: ['Zickzacklinie'],
    gruppe: 'zinken',
    kultur: SymbolKultur.europa,
    herkunft: 'Mitteleuropa, 19. und frühes 20. Jahrhundert',
    asset: 'assets/images/icons3d/cab_dog.webp',
    bedeutung: 'Eine gezackte Linie warnte vor Zähnen. Ein Gitter konnte für '
        'Gefängnis oder Polizei stehen.',
    heute: 'In Sammlungen.',
    wo: 'In alten Polizeibüchern',
    aehnlich: ['gaunerzinken', 'zinken_essen'],
    such: ['hund', 'warnung'],
    wiki: 'Zinken (Geheimzeichen)',
    wikidata: 'Q204731',
    bild: Symbolbild(
      'Museumsnacht frankfurt main 2018 049.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cb/Museumsnacht_frankfurt_main_2018_049.jpg/500px-Museumsnacht_frankfurt_main_2018_049.jpg',
      urheber: 'Klaus Graf',
      lizenz: 'CC0',
      zeigt: 'Tafel mit Bettlerzinken, Kriminalmuseum Frankfurt am Main',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'hobo',
    name: 'Hobo-Zeichen',
    weitere: ['Hobo code'],
    gruppe: 'zinken',
    kultur: SymbolKultur.amerika,
    herkunft: 'USA, spätes 19. und frühes 20. Jahrhundert',
    bedeutung: 'Wanderarbeiter sollen mit Kreidezeichen gewarnt und geholfen '
        'haben. Eine Katze bedeutete: Hier wohnt eine freundliche Frau.',
    heute: 'In Museen und Büchern.',
    wo: 'In der Serie „Mad Men“',
    erzaehlt: 'Jeder Hobo soll die Zeichen gekannt haben.',
    bekannt: 'Die Listen stammen meist aus Zeitungen und von wenigen Autoren. '
        'Wie verbreitet sie waren, ist unklar.',
    aehnlich: ['gaunerzinken', 'katze'],
    such: ['wanderarbeiter', 'eisenbahn', 'kreide'],
    wiki: 'Hobo',
    wikidata: 'Q843281',
    bild: Symbolbild(
      'Hobo signs and symbols.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/31/Hobo_signs_and_symbols.jpg/500px-Hobo_signs_and_symbols.jpg',
      urheber: 'Ryan Somma',
      lizenz: 'CC BY 2.0',
      zeigt: 'Tafel im National Cryptologic Museum',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'kreidezeichen',
    name: 'Markierungen am Haus',
    weitere: ['Baustellen- und Vermessungszeichen'],
    gruppe: 'zinken',
    kultur: SymbolKultur.europa,
    herkunft: 'Gegenwart',
    bedeutung:
        'Farbige Pfeile, Striche und Zahlen auf Gehwegen zeigen Leitungen. '
        'Rot steht meist für Strom, Blau für Wasser, Gelb für Gas.',
    heute: 'Vor Bauarbeiten.',
    wo: 'Auf Straßen und Gehwegen',
    erzaehlt: 'Oft werden sie für Zeichen von Einbrechern gehalten.',
    bekannt: 'Meist stammen sie von Vermessern und Stadtwerken. Die genauen '
        'Farben unterscheiden sich je nach Ort.',
    aehnlich: ['gaunerzinken'],
    such: ['baustelle', 'leitung', 'straße'],
    wiki: 'Straßenmarkierung',
    wikidata: 'Q1579049',
    bild: Symbolbild(
      'Utility company road markings.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/67/Utility_company_road_markings.jpg/500px-Utility_company_road_markings.jpg',
      urheber: 'fotologic',
      lizenz: 'CC BY 2.0',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'steinmetzzeichen',
    name: 'Steinmetzzeichen',
    gruppe: 'zinken',
    kultur: SymbolKultur.europa,
    herkunft: 'Europa, vor allem 12. bis 16. Jahrhundert',
    bedeutung:
        'Jeder Steinmetz ritzte sein eigenes Zeichen in fertige Steine. So '
        'konnte man abrechnen und die Güte prüfen.',
    heute: 'In der Bauforschung.',
    wo: 'An Domen in Köln, Straßburg und Ulm',
    erzaehlt: 'Sie sollen eine geheime Botschaft der Baumeister enthalten.',
    bekannt:
        'Es sind persönliche Marken, oft vom Meister auf den Sohn vererbt.',
    aehnlich: ['zirkel_winkel', 'hausmarke'],
    such: ['dom', 'handwerk', 'abrechnung'],
    wiki: 'Steinmetzzeichen',
    wikidata: 'Q2142686',
    bild: Symbolbild(
      'Marque de tacheron - Château de Coucy.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/74/Marque_de_tacheron_-_Ch%C3%A2teau_de_Coucy.JPG/500px-Marque_de_tacheron_-_Ch%C3%A2teau_de_Coucy.JPG',
      urheber: 'So Leblanc',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Zeichen am Schloss Coucy, Frankreich',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'hausmarke',
    name: 'Hausmarke',
    weitere: ['Hofmarke'],
    gruppe: 'zinken',
    kultur: SymbolKultur.europa,
    herkunft: 'Nord- und Mitteleuropa, Mittelalter bis 19. Jahrhundert',
    bedeutung:
        'Einfache Striche kennzeichneten Tiere, Geräte und Grabsteine einer '
        'Familie. Man brauchte dafür keine Schrift.',
    heute: 'In Wappen und Museen.',
    wo: 'Auf Hiddensee bis heute',
    erzaehlt: 'Es sollen alte Runen sein.',
    bekannt:
        'Manche sehen ähnlich aus, weil beide aus geraden Kerben bestehen. '
        'Einen direkten Ursprung in den Runen weist die Forschung nicht '
        'nach.',
    aehnlich: ['steinmetzzeichen', 'mon'],
    such: ['bauernhof', 'eigentum', 'hiddensee'],
    wiki: 'Hausmarke',
    wikidata: 'Q1591278',
    bild: Symbolbild(
      'Vitt-Rügen-110510-051.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6c/Vitt-R%C3%BCgen-110510-051.JPG/500px-Vitt-R%C3%BCgen-110510-051.JPG',
      urheber: 'Chron-Paul',
      lizenz: 'CC BY-SA 4.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'freimaurer_chiffre',
    name: 'Freimaurer-Chiffre',
    weitere: ['Winkelschrift', 'Pigpen'],
    gruppe: 'zinken',
    kultur: SymbolKultur.europa,
    herkunft: 'Europa, gedruckt seit dem 16. Jahrhundert',
    bedeutung:
        'Buchstaben stehen in Gittern und Kreuzen. Man schreibt statt des '
        'Buchstabens nur die Linien um ihn herum.',
    heute: 'In Rätseln und Schatzsuchen.',
    wo: 'Auf Grabsteinen, etwa in New York',
    bekannt: 'Die Verschlüsselung ist leicht zu knacken. Logen nutzten sie im '
        '18. Jahrhundert für Notizen.',
    aehnlich: ['zirkel_winkel', 'steinmetzzeichen'],
    such: ['geheimschrift', 'rätsel', 'code'],
    wiki: 'Freimaurer-Alphabet',
    wikidata: 'Q682772',
    bild: Symbolbild(
      'Edward Larsson 1885 I.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4d/Edward_Larsson_1885_I.jpg/500px-Edward_Larsson_1885_I.jpg',
      urheber: 'Edward Larsson',
      lizenz: 'Public domain',
      zeigt: 'Notizblatt von Edward Larsson, 1885. Die eckigen Zeichen stehen '
          'über der Zahlenreihe',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Pigpen cipher key.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/36/Pigpen_cipher_key.svg/500px-Pigpen_cipher_key.svg.png',
      urheber: 'Anomie',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'strichliste',
    name: 'Strichliste',
    weitere: ['Kerbholz'],
    gruppe: 'zinken',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Steinzeit bis heute',
    bedeutung:
        'Striche zählen, der fünfte geht quer. Auf dem Kerbholz ritzte man '
        'Schulden ein und spaltete es, damit beide Seiten denselben Beweis '
        'hatten.',
    heute: 'Auf Bierdeckeln und in Spielen.',
    wo: 'In Gaststätten und Museen',
    bekannt: 'Daher kommt die Redensart „etwas auf dem Kerbholz haben“.',
    aehnlich: ['ishango', 'null'],
    such: ['zählen', 'schulden', 'kerbe'],
    wiki: 'Strichliste',
    wikidata: 'Q1860391',
    bild: Symbolbild(
      'Turven 23 (cropped).jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/4/4c/Turven_23_%28cropped%29.jpg',
      urheber: 'Serassot at Dutch Wikipedia',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
    ),
  ),
];
