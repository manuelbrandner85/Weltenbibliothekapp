// Symbol-Lexikon, Gruppe „Geld und Banknoten“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleGeld = <Symbolzeichen>[
  Symbolzeichen(
    id: 'pyramide_dollar',
    name: 'Pyramide auf dem Dollar',
    weitere: ['Unvollendete Pyramide', 'Siegel der USA'],
    gruppe: 'geld',
    kultur: SymbolKultur.amerika,
    herkunft: 'USA, Siegel von 1782, auf dem Schein seit 1935',
    zeichen: '🔺',
    asset: 'assets/images/icons3d/cab_pyramid.webp',
    bedeutung: 'Die Pyramide mit 13 Stufen steht laut Charles Thomson, der das '
        'Siegel ausarbeitete, für Stärke und Dauer. Die 13 Stufen sind die '
        'Gründerstaaten, das Auge darüber die göttliche Vorsehung. Unten '
        'steht die Jahreszahl 1776 in römischen Ziffern.',
    heute: 'Auf der Rückseite der Ein-Dollar-Note.',
    wo: 'Auf dem Dollar und in amtlichen Siegeln',
    erzaehlt:
        '„Novus ordo seclorum“ soll „Neue Weltordnung“ heißen und von den '
        'Illuminaten stammen.',
    bekannt: 'Der Satz geht auf Vergil zurück und heißt „eine neue Ordnung der '
        'Zeitalter“. 1776 ist das Jahr der Unabhängigkeitserklärung. Dass '
        'im selben Jahr in Bayern der Illuminatenorden entstand, ist ein '
        'Zufall, für eine Verbindung gibt es keinen Beleg.',
    aehnlich: ['auge_vorsehung', 'illuminaten_eule', 'pyramide', 'zahl_13'],
    such: ['dollar', 'siegel', 'neue weltordnung', 'illuminaten'],
    wiki: 'Großes Siegel der Vereinigten Staaten',
    wikidata: 'Q171663',
    bild: Symbolbild(
      'Dollarnote siegel hq.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3d/Dollarnote_siegel_hq.jpg/500px-Dollarnote_siegel_hq.jpg',
      urheber: 'de:Benutzer:Verwüstung',
      lizenz: 'Public domain',
      zeigt: 'Rückseite der Ein-Dollar-Note',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Great Seal of the United States (reverse).svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/45/Great_Seal_of_the_United_States_%28reverse%29.svg/500px-Great_Seal_of_the_United_States_%28reverse%29.svg.png',
      urheber: 'Ipankonin',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'dollarzeichen',
    name: 'Dollarzeichen',
    weitere: ['Dollar'],
    gruppe: 'geld',
    kultur: SymbolKultur.amerika,
    herkunft: 'Spanisch-Amerika und USA, spätes 18. Jahrhundert',
    zeichen: '\$',
    bedeutung:
        'Das Zeichen entstand sehr wahrscheinlich aus der Abkürzung „Ps“ '
        'für den spanischen Peso, deren Buchstaben ineinander geschrieben '
        'wurden.',
    heute: 'Für viele Dollar- und Pesowährungen.',
    wo: 'Auf Preisen und Tastaturen',
    erzaehlt: 'Es soll aus U und S für „United States“ oder aus den Säulen des '
        'Herkules entstanden sein.',
    bekannt: 'Handschriften von Kaufleuten zeigen den Übergang von Ps zum '
        'heutigen Zeichen.',
    aehnlich: ['euro_zeichen', 'pfund'],
    such: ['geld', 'peso', 'usa'],
    wiki: '\$',
    wikidata: 'Q11110',
    bild: Symbolbild(
      'Dollar sign in letter from 1778 by Oliver Pollock to George Roger Clark.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0c/Dollar_sign_in_letter_from_1778_by_Oliver_Pollock_to_George_Roger_Clark.jpg/500px-Dollar_sign_in_letter_from_1778_by_Oliver_Pollock_to_George_Roger_Clark.jpg',
      urheber: 'Oliver Pollock, reproduced by Florian Cajori',
      lizenz: 'Public domain',
      zeigt: 'Brief von Oliver Pollock, 1778, mit einem frühen Dollarzeichen',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Cifrão symbol.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7a/Cifr%C3%A3o_symbol.svg/500px-Cifr%C3%A3o_symbol.svg.png',
      urheber: 'Patcre',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'euro_zeichen',
    name: 'Eurozeichen',
    weitere: ['Euro'],
    gruppe: 'geld',
    kultur: SymbolKultur.europa,
    herkunft: 'Europäische Kommission, 1996',
    zeichen: '€',
    asset: 'assets/images/icons3d/coin.webp',
    bedeutung:
        'Es erinnert an das griechische Epsilon und den ersten Buchstaben '
        'Europas. Die zwei Striche stehen für Stabilität.',
    heute: 'Währungszeichen von 350 Millionen Menschen.',
    wo: 'Auf Preisen, Scheinen und Tastaturen',
    aehnlich: ['dollarzeichen', 'euro_bruecken'],
    such: ['geld', 'europa', 'epsilon'],
    wiki: '€',
    wikidata: 'Q18100',
    bild: Symbolbild(
      '20230103 Euro-Skulptur Ottmar Hörl.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0d/20230103_Euro-Skulptur_Ottmar_H%C3%B6rl.jpg/500px-20230103_Euro-Skulptur_Ottmar_H%C3%B6rl.jpg',
      urheber: 'Flocci Nivis',
      lizenz: 'CC BY 4.0',
      zeigt: 'Euro-Skulptur in Frankfurt am Main',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'euro_bruecken',
    name: 'Brücken auf den Euroscheinen',
    weitere: ['Fenster und Tore'],
    gruppe: 'geld',
    kultur: SymbolKultur.europa,
    herkunft: 'Entwurf von Robert Kalina, 1996',
    asset: 'assets/images/icons3d/coin.webp',
    bedeutung:
        'Fenster und Tore auf der Vorderseite stehen für Offenheit, Brücken '
        'auf der Rückseite für Verbindung. Jeder Schein zeigt einen '
        'Baustil.',
    heute: 'Auf allen Euroscheinen.',
    wo: 'In jedem Portemonnaie',
    bekannt: 'Die Bauwerke gab es absichtlich nicht wirklich, damit kein Land '
        'bevorzugt wird. In Spijkenisse in den Niederlanden baute man sie '
        'später nach.',
    aehnlich: ['euro_zeichen', 'eu_sterne'],
    such: ['geldschein', 'brücke', 'europa'],
    wiki: 'Eurobanknoten',
    wikidata: 'Q338071',
    bild: Symbolbild(
      'Spijkenisse 10€ Eurobrug 2015.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7d/Spijkenisse_10%E2%82%AC_Eurobrug_2015.jpg/500px-Spijkenisse_10%E2%82%AC_Eurobrug_2015.jpg',
      urheber: 'Roel van Deursen',
      lizenz: 'CC BY 2.0',
      zeigt: 'Brücke in Spijkenisse, Niederlande, nach dem Entwurf vom '
          'Zehn-Euro-Schein gebaut',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'eurion',
    name: 'EURion-Konstellation',
    weitere: ['Omron-Ringe'],
    gruppe: 'geld',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Banknoten seit 1996',
    bedeutung:
        'Fünf kleine Ringe liegen in einem festen Muster. Viele Kopierer '
        'und Programme erkennen daran Geldscheine und verweigern die '
        'Arbeit.',
    heute: 'Auf Banknoten in aller Welt.',
    wo: 'Auf Euroscheinen als gelbliche Ringe',
    bekannt: 'Entdeckt hat das Muster 2002 der Informatiker Markus Kuhn. Die '
        'Notenbanken äußern sich kaum dazu.',
    aehnlich: ['euro_bruecken', 'maschinenpunkte'],
    such: ['kopierschutz', 'ringe', 'sicherheit'],
    wiki: 'EURion-Konstellation',
    wikidata: 'Q282208',
    bild: Symbolbild(
      'EURion twenty.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dd/EURion_twenty.jpg/500px-EURion_twenty.jpg',
      urheber: 'w:en:user:Dunnce',
      lizenz: 'Public domain',
      zeigt: 'Rückseite eines 20-Dollar-Scheins. Die blauen Linien wurden '
          'nachträglich eingezeichnet',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'EURion.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ac/EURion.svg/500px-EURion.svg.png',
      urheber: 'Ed g2s , simplified by Metrónomo',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'maschinenpunkte',
    name: 'Gelbe Druckerpunkte',
    weitere: ['Machine Identification Code'],
    gruppe: 'geld',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Farblaserdrucker seit den 1980er Jahren',
    bedeutung: 'Winzige gelbe Punkte verraten Seriennummer und Druckzeit eines '
        'Farblaserdrucks. Mit bloßem Auge sieht man sie kaum.',
    heute: 'In vielen Farblaserdruckern.',
    wo: 'Unter blauem Licht und mit der Lupe',
    erzaehlt:
        'Es klang lange wie eine Verschwörungserzählung, dass Drucker ihre '
        'Besitzer verraten.',
    bekannt: 'Es stimmt. Die Bürgerrechtsgruppe EFF entschlüsselte 2005 ein '
        'solches Muster.',
    aehnlich: ['eurion', 'strichcode'],
    such: ['drucker', 'überwachung', 'punkte'],
    wiki: 'Machine Identification Code',
    wikidata: 'Q1692554',
    bild: Symbolbild(
      'Printermarkrp.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/90/Printermarkrp.jpg/500px-Printermarkrp.jpg',
      urheber: 'Anton',
      lizenz: 'CC BY-SA 2.5',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'pfund',
    name: 'Pfundzeichen',
    weitere: ['Pound'],
    gruppe: 'geld',
    kultur: SymbolKultur.europa,
    herkunft: 'England, aus lateinisch libra',
    zeichen: '£',
    bedeutung: 'Das geschwungene L kommt vom lateinischen libra, „Waage“ und '
        '„Pfund“. Der Querstrich zeigt die Abkürzung an.',
    heute: 'Währungszeichen des Vereinigten Königreichs.',
    wo: 'Auf Preisen und Tastaturen',
    aehnlich: ['waage', 'dollarzeichen'],
    such: ['geld', 'england', 'libra'],
    wiki: '£',
    wikidata: 'Q249306',
    bild: Symbolbild(
      '15 BoE issue I400.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bd/15_BoE_issue_I400.jpg/500px-15_BoE_issue_I400.jpg',
      urheber: 'Bank of England',
      lizenz: 'Public domain',
      zeigt: 'Banknote der Bank of England über 15 Pfund, 1804',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Pound sign fonts.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4e/Pound_sign_fonts.svg/500px-Pound_sign_fonts.svg.png',
      urheber: 'Kes47',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'bitcoin',
    name: 'Bitcoin-Zeichen',
    weitere: ['₿'],
    gruppe: 'geld',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Internet, 2009 und 2010',
    zeichen: '₿',
    bedeutung: 'Ein B mit zwei angedeuteten Strichen steht für die erste '
        'dezentrale Digitalwährung.',
    heute: 'Bei Börsen und Händlern.',
    wo: 'An Automaten und im Netz',
    erzaehlt: 'Geheimdienste sollen Bitcoin erfunden haben.',
    bekannt: 'Wer hinter dem Namen Satoshi Nakamoto steckt, ist bis heute '
        'unbekannt. Für eine bestimmte Behörde gibt es keinen Beleg.',
    aehnlich: ['dollarzeichen', 'muenze_china'],
    such: ['kryptowährung', 'satoshi', 'digital'],
    wiki: 'Bitcoin',
    wikidata: 'Q131723',
    bild: Symbolbild(
      'Bitcoin ATM Sign (48206534512).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c7/Bitcoin_ATM_Sign_%2848206534512%29.jpg/500px-Bitcoin_ATM_Sign_%2848206534512%29.jpg',
      urheber: 'Ajay Suresh from New York, NY, USA',
      lizenz: 'CC BY 2.0',
      zeigt: 'Schild an einem Geldautomaten in New York',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'BitcoinSign.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/ba/BitcoinSign.svg/500px-BitcoinSign.svg.png',
      urheber: 'Satoshi Nakamoto',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'glueckscent',
    name: 'Glückscent',
    weitere: ['Glückspfennig'],
    gruppe: 'geld',
    kultur: SymbolKultur.europa,
    herkunft: 'Europäisches Brauchtum',
    zeichen: '🪙',
    asset: 'assets/images/icons3d/coin.webp',
    bedeutung:
        'Wer eine kleine Münze findet, soll Glück haben. Metall galt als '
        'Schutz, und ein gefundener Pfennig war ein Geschenk des Zufalls.',
    heute: 'Zu Neujahr und Hochzeiten.',
    wo: 'In Geldbörsen und Brautschuhen',
    aehnlich: ['muenze_china', 'hufeisen', 'kleeblatt'],
    such: ['glück', 'münze', 'neujahr'],
    wiki: 'Pfennig',
    wikidata: 'Q165717',
    bild: Symbolbild(
      'Nürnberger Silberpfennig 1683.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9d/N%C3%BCrnberger_Silberpfennig_1683.JPG/500px-N%C3%BCrnberger_Silberpfennig_1683.JPG',
      urheber: 'HJunghans',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Nürnberger Silberpfennig, 1683',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'bulle_baer',
    name: 'Bulle und Bär',
    weitere: ['Börsentiere'],
    gruppe: 'geld',
    kultur: SymbolKultur.europa,
    herkunft: 'Börsensprache, seit dem 18. Jahrhundert',
    bedeutung:
        'Der Bulle stößt mit den Hörnern nach oben und steht für steigende '
        'Kurse. Der Bär schlägt mit der Tatze nach unten und steht für '
        'fallende.',
    heute: 'In Wirtschaftsnachrichten.',
    wo: 'Vor der Frankfurter Börse',
    bekannt:
        'Die Erklärung mit Hörnern und Tatze ist anschaulich, entstand aber '
        'wohl nachträglich. Der Ausdruck „Bär“ geht vermutlich auf Händler '
        'zurück, die das Fell verkauften, bevor sie es hatten.',
    aehnlich: ['stier_tier', 'baer'],
    such: ['börse', 'aktien', 'frankfurt'],
    wiki: 'Bullen- und Bärenmarkt',
    wikidata: 'Q1004322',
    bild: Symbolbild(
      'Bulle und Bär Frankfurt.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/45/Bulle_und_B%C3%A4r_Frankfurt.jpg/500px-Bulle_und_B%C3%A4r_Frankfurt.jpg',
      urheber: 'Eva K.',
      lizenz: 'CC BY-SA 2.5',
      zeigt: 'Bulle und Bär in Frankfurt am Main',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'waage_bank',
    name: 'Waage und Schlüssel',
    weitere: ['Zeichen der Banken'],
    gruppe: 'geld',
    kultur: SymbolKultur.europa,
    herkunft: 'Italienische Städte, Spätmittelalter',
    zeichen: '⚖',
    asset: 'assets/images/icons3d/scales.webp',
    bedeutung: 'Geldwechsler wogen Münzen, deshalb war die Waage ihr Werkzeug. '
        'Schlüssel standen für sichere Aufbewahrung.',
    heute: 'In alten Bankwappen; die UBS führt drei Schlüssel.',
    wo: 'An Bankgebäuden und Schlusssteinen',
    bekannt: 'Die drei Schlüssel der UBS stehen für Vertrauen, Sicherheit und '
        'Verschwiegenheit.',
    aehnlich: ['waage_gerechtigkeit', 'schluessel'],
    such: ['bank', 'wechsler', 'ubs'],
    wiki: 'Waage',
    wikidata: 'Q134566',
    bild: Symbolbild(
      'Marinus van Reymerswale-el cambista y su mujer-dresde.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/67/Marinus_van_Reymerswale-el_cambista_y_su_mujer-dresde.jpg/500px-Marinus_van_Reymerswale-el_cambista_y_su_mujer-dresde.jpg',
      urheber: 'Marinus van Reymerswaele',
      lizenz: 'Public domain',
      zeigt: 'Marinus van Reymerswaele: Der Geldwechsler und seine Frau',
      foto: true,
      gross: true,
    ),
  ),
];
