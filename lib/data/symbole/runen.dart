// Symbol-Lexikon, Gruppe „Nordische Zeichen und Runen“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleRunen = <Symbolzeichen>[
  Symbolzeichen(
    id: 'fehu',
    name: 'Fehu',
    weitere: ['F-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark, etwa 2. bis 8. Jahrhundert',
    zeichen: 'ᚠ',
    asset: 'assets/images/icons3d/futhark_fehu.webp',
    bedeutung:
        'Die Rune steht für den Laut F und den Namen „Vieh“. Vieh war der '
        'Besitz der Bauern, daher die Deutung als Reichtum, der geteilt '
        'werden will.',
    heute: 'In Esoterik, Schmuck und Spielen.',
    wo: 'Auf Brakteaten und Runensteinen',
    bekannt: 'Runen waren zuerst eine Schrift. Die Namen sind aus '
        'mittelalterlichen Runengedichten erschlossen, die heutigen '
        'Orakelbücher stammen aus dem 20. Jahrhundert.',
    aehnlich: ['uruz', 'othala'],
    such: ['rune', 'besitz', 'vieh'],
    wiki: 'Fehu',
    wikidata: 'Q1401388',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Runenreihe auf dem Stein von Kylver, Gotland. Fehu ist die erste '
          'Rune',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'uruz',
    name: 'Uruz',
    weitere: ['U-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᚢ',
    asset: 'assets/images/icons3d/futhark_uruz.webp',
    bedeutung: 'Laut U, Name „Auerochse“. Das wilde Rind steht für Kraft und '
        'Gesundheit.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    bekannt: 'Der letzte Auerochse starb 1627 in Polen.',
    aehnlich: ['fehu', 'stier_tier'],
    such: ['rune', 'kraft', 'auerochse'],
    wiki: 'Uruz',
    wikidata: 'Q1399086',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland. Uruz ist die zweite '
          'Rune',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'thurisaz',
    name: 'Thurisaz',
    weitere: ['Th-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᚦ',
    asset: 'assets/images/icons3d/futhark_thurisaz.webp',
    bedeutung: 'Laut wie das englische th. Der Name bedeutet „Riese“, im '
        'angelsächsischen Gedicht „Dorn“. Gedeutet wird sie als Gefahr, '
        'Schutz und Grenze.',
    heute: 'Im Isländischen bis heute Buchstabe Þ.',
    wo: 'Auf Runensteinen und in isländischer Schrift',
    aehnlich: ['thorshammer', 'ansuz'],
    such: ['rune', 'dorn', 'riese'],
    wiki: 'Thurisaz',
    wikidata: 'Q1399068',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Runenreihe auf dem Stein von Kylver, Gotland. Thurisaz ist die '
          'dritte Rune',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'ansuz',
    name: 'Ansuz',
    weitere: ['A-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᚨ',
    asset: 'assets/images/icons3d/futhark_ansuz.webp',
    bedeutung: 'Laut A, Name „Gott“ oder „Ase“. Sie wird mit Odin, Sprache und '
        'Eingebung verbunden.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    aehnlich: ['thurisaz', 'valknut'],
    such: ['rune', 'odin', 'sprache'],
    wiki: 'Ansuz',
    wikidata: 'Q570438',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland. Ansuz ist die vierte '
          'Rune',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'raido',
    name: 'Raido',
    weitere: ['R-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᚱ',
    asset: 'assets/images/icons3d/futhark_raido.webp',
    bedeutung: 'Laut R, Name „Ritt“ oder „Wagen“. Sie steht für Reise und den '
        'richtigen Weg.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    aehnlich: ['ehwaz', 'radkreuz'],
    such: ['rune', 'reise', 'wagen'],
    wiki: 'Raidho',
    wikidata: 'Q1399093',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland. Raido ist die fünfte '
          'Rune',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'kenaz',
    name: 'Kenaz',
    weitere: ['K-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᚲ',
    asset: 'assets/images/icons3d/futhark_kenaz.webp',
    bedeutung: 'Laut K. Das angelsächsische Gedicht nennt sie „Fackel“, die '
        'nordischen „Geschwür“. Heute wird sie meist als Licht und Wissen '
        'gelesen.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    bekannt: 'Welcher Name der ältere ist, wissen Forscher nicht sicher.',
    aehnlich: ['feuer_element', 'sowilo'],
    such: ['rune', 'fackel', 'licht'],
    wiki: 'Kenaz',
    wikidata: 'Q1399039',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Runenreihe auf dem Stein von Kylver, Gotland. Kenaz ist die '
          'sechste Rune',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Runic letter kauna.png',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/a/a3/Runic_letter_kauna.png',
      urheber: 'BK',
      lizenz: 'Public domain',
    ),
  ),
  Symbolzeichen(
    id: 'gebo',
    name: 'Gebo',
    weitere: ['G-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᚷ',
    asset: 'assets/images/icons3d/futhark_gebo.webp',
    bedeutung:
        'Laut G, Name „Gabe“. Das Kreuz aus zwei gleichen Strichen steht '
        'für Geben und Nehmen.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    bekannt: 'Das X für einen Kuss am Briefende hat eine eigene Geschichte und '
        'kommt nicht nachweislich von der Rune.',
    aehnlich: ['wunjo', 'handschlag'],
    such: ['rune', 'geschenk', 'gabe'],
    wiki: 'Gebo',
    wikidata: 'Q371339',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland. Gebo ist das siebte '
          'Zeichen, ein Kreuz wie ein X',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'wunjo',
    name: 'Wunjo',
    weitere: ['W-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᚹ',
    asset: 'assets/images/icons3d/futhark_wunjo.webp',
    bedeutung: 'Laut W, Name „Wonne“ oder „Freude“. Sie steht für Glück in der '
        'Gemeinschaft.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    aehnlich: ['gebo', 'fehu'],
    such: ['rune', 'freude'],
    wiki: 'Wunjo',
    wikidata: 'Q1398644',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland, mit allen 24 Zeichen '
          'des älteren Futhark',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'hagalaz',
    name: 'Hagalaz',
    weitere: ['H-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᚺ',
    asset: 'assets/images/icons3d/futhark_hagalaz.webp',
    bedeutung: 'Laut H, Name „Hagel“. Sie steht für plötzliche Zerstörung, die '
        'Neues möglich macht. Das angelsächsische Gedicht nennt Hagel „das '
        'weißeste aller Körner“.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    bekannt: 'Eine jüngere, sternförmige Hagalrune benutzten im '
        'Nationalsozialismus SS-Einheiten.',
    aehnlich: ['isa', 'nauthiz'],
    such: ['rune', 'hagel', 'umbruch'],
    wiki: 'Hagalaz',
    wikidata: 'Q1399096',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland, mit allen 24 Zeichen '
          'des älteren Futhark',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'nauthiz',
    name: 'Nauthiz',
    weitere: ['N-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᚾ',
    asset: 'assets/images/icons3d/futhark_nauthiz.webp',
    bedeutung:
        'Laut N, Name „Not“. Sie steht für Mangel, Zwang und die Kraft, die '
        'daraus wächst.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    bekannt: 'Im eddischen Lied Sigrdrífumál wird empfohlen, „Not“ auf den '
        'Fingernagel zu ritzen.',
    aehnlich: ['hagalaz', 'isa'],
    such: ['rune', 'not', 'mangel'],
    wiki: 'Naudiz',
    wikidata: 'Q657539',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland, mit allen 24 Zeichen '
          'des älteren Futhark',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'isa',
    name: 'Isa',
    weitere: ['I-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᛁ',
    asset: 'assets/images/icons3d/futhark_isa.webp',
    bedeutung:
        'Laut I, Name „Eis“. Der einzelne Strich steht für Stillstand, Ruhe '
        'und Sammlung.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    aehnlich: ['hagalaz', 'jera'],
    such: ['rune', 'eis', 'stillstand'],
    wiki: 'Isa (Rune)',
    wikidata: 'Q953750',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland, mit allen 24 Zeichen '
          'des älteren Futhark',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'jera',
    name: 'Jera',
    weitere: ['J-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᛃ',
    asset: 'assets/images/icons3d/futhark_jera.webp',
    bedeutung:
        'Laut J, Name „Jahr“, gemeint ist das gute Erntejahr. Sie steht für '
        'den Lohn geduldiger Arbeit.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    aehnlich: ['isa', 'ingwaz'],
    such: ['rune', 'jahr', 'ernte'],
    wiki: 'Jera',
    wikidata: 'Q178392',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland, mit allen 24 Zeichen '
          'des älteren Futhark',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'eihwaz',
    name: 'Eihwaz',
    weitere: ['Eibenrune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᛇ',
    asset: 'assets/images/icons3d/futhark_eihwaz.webp',
    bedeutung:
        'Der Name bedeutet „Eibe“. Der giftige, immergrüne Baum steht für '
        'Tod und Dauer, aus seinem Holz machte man Bögen.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    bekannt: 'Welchen Laut sie genau bezeichnete, ist umstritten.',
    aehnlich: ['yggdrasil', 'wolfsangel'],
    such: ['rune', 'eibe', 'tod'],
    wiki: 'Ihwa',
    wikidata: 'Q1398023',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland, mit allen 24 Zeichen '
          'des älteren Futhark',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'perthro',
    name: 'Perthro',
    weitere: ['P-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᛈ',
    asset: 'assets/images/icons3d/futhark_perthro.webp',
    bedeutung:
        'Laut P. Das angelsächsische Gedicht spricht von Spiel und Lachen '
        'in der Halle. Heute deutet man sie als Würfelbecher, Schicksal und '
        'Geheimnis.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    bekannt: 'Die Bedeutung des Namens ist bis heute ungeklärt.',
    aehnlich: ['kenaz', 'wuerfel_zahl'],
    such: ['rune', 'schicksal', 'spiel'],
    wiki: 'Perthro',
    wikidata: 'Q203993',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland, mit allen 24 Zeichen '
          'des älteren Futhark',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'algiz',
    name: 'Algiz',
    weitere: ['Elhaz', 'Lebensrune', 'Yr'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᛉ',
    asset: 'assets/images/icons3d/futhark_algiz.webp',
    bedeutung:
        'Der Laut war ein z, das zu r wurde. Der Name wird mit „Elch“ oder '
        '„Schutz“ verbunden. Heute gilt sie als Schutzrune.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    erzaehlt: 'Sie soll seit jeher „Lebensrune“ heißen, umgedreht „Todesrune“.',
    bekannt: 'Beide Namen erfanden völkische Autoren um 1900. Im '
        'Nationalsozialismus verwendete man sie für Geburts- und '
        'Todesanzeigen. Das Peace-Zeichen hat mit ihr nichts zu tun.',
    aehnlich: ['peace', 'schutz_hand', 'tiwaz'],
    such: ['rune', 'schutz', 'elch'],
    wiki: 'Elhaz',
    wikidata: 'Q1328812',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland, mit allen 24 Zeichen '
          'des älteren Futhark',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'sowilo',
    name: 'Sowilo',
    weitere: ['S-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᛊ',
    asset: 'assets/images/icons3d/futhark_sowilo.webp',
    bedeutung:
        'Laut S, Name „Sonne“. Sie steht für Licht, Erfolg und Orientierung '
        'auf See.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    bekannt: 'Die SS machte aus zwei gezackten S-Runen ihr Abzeichen. Diese '
        'Doppelrune ist in Deutschland nach § 86a StGB verboten.',
    aehnlich: ['sonne', 'extrem_ss'],
    such: ['rune', 'sonne', 'licht'],
    wiki: 'Sowilo',
    wikidata: 'Q1398029',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland, mit allen 24 Zeichen '
          'des älteren Futhark',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Long-branch Sol.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d2/Long-branch_Sol.svg/500px-Long-branch_Sol.svg.png',
      urheber:
          'File:Long-branch_Sol.png : User:Skadinaujo vectorization: Own work',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'tiwaz',
    name: 'Tiwaz',
    weitere: ['T-Rune', 'Tyr-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᛏ',
    asset: 'assets/images/icons3d/futhark_tiwaz.webp',
    bedeutung:
        'Laut T, Name des Gottes Tyr, der für Recht und Kampf steht. Der '
        'Pfeil wird als Mut und Opferbereitschaft gedeutet.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Waffen und Runeninschriften',
    bekannt: 'Im Nationalsozialismus war sie Abzeichen von SA-Schulen. Heute '
        'nutzen auch rechtsextreme Gruppen sie, deshalb kommt es auf den '
        'Zusammenhang an.',
    aehnlich: ['algiz', 'mars'],
    such: ['rune', 'tyr', 'pfeil'],
    wiki: 'Tiwaz',
    wikidata: 'Q1398014',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland, mit allen 24 Zeichen '
          'des älteren Futhark',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Runic letter tiwaz.png',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/a/a3/Runic_letter_tiwaz.png',
      urheber: 'BK',
      lizenz: 'Public domain',
    ),
  ),
  Symbolzeichen(
    id: 'berkano',
    name: 'Berkano',
    weitere: ['B-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᛒ',
    asset: 'assets/images/icons3d/futhark_berkano.webp',
    bedeutung: 'Laut B, Name „Birke“. Der Baum, der im Frühling zuerst grünt, '
        'steht für Geburt und Wachstum.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    erzaehlt: 'Aus Berkana und Hagall soll das Bluetooth-Zeichen bestehen.',
    bekannt: 'Das stimmt: Es verbindet die jüngeren Runen für H und B, die '
        'Anfangsbuchstaben von Harald Blauzahn.',
    aehnlich: ['bluetooth', 'lebensbaum'],
    such: ['rune', 'birke', 'geburt'],
    wiki: 'Berkano',
    wikidata: 'Q820808',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland, mit allen 24 Zeichen '
          'des älteren Futhark',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'ehwaz',
    name: 'Ehwaz',
    weitere: ['E-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᛖ',
    asset: 'assets/images/icons3d/futhark_ehwaz.webp',
    bedeutung:
        'Laut E, Name „Pferd“. Sie steht für Vertrauen, Bewegung und das '
        'Zusammenspiel von Ross und Reiter.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    aehnlich: ['raido', 'pferd'],
    such: ['rune', 'pferd', 'vertrauen'],
    wiki: 'Ehwaz',
    wikidata: 'Q1301022',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland, mit allen 24 Zeichen '
          'des älteren Futhark',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'mannaz',
    name: 'Mannaz',
    weitere: ['M-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᛗ',
    asset: 'assets/images/icons3d/futhark_mannaz.webp',
    bedeutung: 'Laut M, Name „Mensch“. Sie steht für den Einzelnen und die '
        'Menschheit.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    aehnlich: ['ehwaz', 'laguz'],
    such: ['rune', 'mensch'],
    wiki: 'Mannaz',
    wikidata: 'Q1595801',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland, mit allen 24 Zeichen '
          'des älteren Futhark',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Long-branch m rune.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f3/Long-branch_m_rune.svg/500px-Long-branch_m_rune.svg.png',
      urheber:
          'File:Long-branch_m_rune.png : User:Skadinaujo vectorization: Own work',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'laguz',
    name: 'Laguz',
    weitere: ['L-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᛚ',
    asset: 'assets/images/icons3d/futhark_laguz.webp',
    bedeutung:
        'Laut L, Name „Wasser“ oder „See“. Sie steht für Gefühl, Fluss und '
        'das Unbekannte.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    bekannt:
        'Eine andere Überlieferung liest „Lauch“. Das Wort laukaz steht auf '
        'vielen Goldanhängern der Völkerwanderungszeit.',
    aehnlich: ['wasser_element', 'mannaz'],
    such: ['rune', 'wasser', 'lauch'],
    wiki: 'Laguz',
    wikidata: 'Q1238803',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland, mit allen 24 Zeichen '
          'des älteren Futhark',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Runic letter laukaz.png',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/a/a9/Runic_letter_laukaz.png',
      urheber: 'BK',
      lizenz: 'Public domain',
    ),
  ),
  Symbolzeichen(
    id: 'ingwaz',
    name: 'Ingwaz',
    weitere: ['Ng-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᛜ',
    asset: 'assets/images/icons3d/futhark_ingwaz.webp',
    bedeutung:
        'Laut ng, Name des Gottes Ing, der mit Freyr gleichgesetzt wird. '
        'Sie steht für Fruchtbarkeit und Ruhe vor dem Neubeginn.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    aehnlich: ['jera', 'berkano'],
    such: ['rune', 'freyr', 'fruchtbarkeit'],
    wiki: 'Ingwaz',
    wikidata: 'Q1398073',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland, mit allen 24 Zeichen '
          'des älteren Futhark',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Runic letter ingwaz variant2.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b3/Runic_letter_ingwaz_variant2.svg/500px-Runic_letter_ingwaz_variant2.svg.png',
      urheber:
          'File:Runic_letter_ingwaz_variant.png : User:Dbachmann vectorization: Own work',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'dagaz',
    name: 'Dagaz',
    weitere: ['D-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᛞ',
    asset: 'assets/images/icons3d/futhark_dagaz.webp',
    bedeutung:
        'Laut D, Name „Tag“. Sie steht für Durchbruch und den Wechsel vom '
        'Dunkel zum Licht.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    aehnlich: ['othala', 'sowilo'],
    such: ['rune', 'tag', 'licht'],
    wiki: 'Dagaz',
    wikidata: 'Q1157187',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Runenreihe auf dem Stein von Kylver, Gotland, mit allen 24 Zeichen '
          'des älteren Futhark',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'othala',
    name: 'Othala',
    weitere: ['Odal-Rune'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Älteres Futhark',
    zeichen: 'ᛟ',
    asset: 'assets/images/icons3d/futhark_othala.webp',
    bedeutung:
        'Laut O, Name „Erbbesitz“ oder „Stammgut“. Sie steht für Herkunft, '
        'Familie und Haus.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'Auf Runeninschriften',
    bekannt: 'Eine Form mit verlängerten Füßen führten eine Division der '
        'Waffen-SS und die später verbotene Wiking-Jugend. Als deren '
        'Kennzeichen ist sie in Deutschland strafbar.',
    aehnlich: ['fehu', 'extrem_odal'],
    such: ['rune', 'erbe', 'heimat'],
    wiki: 'Othala',
    wikidata: 'Q1401643',
    bild: Symbolbild(
      'Kylverstenens futhark-inskrift 1384-1385.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kylverstenens_futhark-inskrift_1384-1385.jpg/500px-Kylverstenens_futhark-inskrift_1384-1385.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Runenreihe auf dem Stein von Kylver, Gotland. Othala ist das '
          'letzte Zeichen der Reihe vor dem Baum aus Strichen',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'thorshammer',
    name: 'Thorshammer',
    weitere: ['Mjölnir'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Skandinavien, Anhänger vor allem aus dem 10. Jahrhundert',
    zeichen: '🔨',
    asset: 'assets/images/icons3d/cab_hammer.webp',
    bedeutung:
        'Der Hammer des Donnergottes Thor schützt Götter und Menschen und '
        'weiht Ehen und Verstorbene. Anhänger wurden in Wikingergräbern '
        'gefunden.',
    heute: 'Schmuck bei Neuheiden, Metal-Fans und Geschichtsfreunden.',
    wo: 'In Museen von Kopenhagen und Stockholm',
    erzaehlt: 'Ob die Anhänger wirklich Thors Hammer zeigen, wurde lange '
        'bezweifelt.',
    bekannt:
        'Ein Fund von der Insel Lolland trägt die Runeninschrift „Dies ist '
        'ein Hammer“. Auch Rechtsextreme tragen das Zeichen, es ist deshalb '
        'nicht von sich aus extremistisch.',
    aehnlich: ['blitz', 'valknut', 'thurisaz'],
    such: ['thor', 'wikinger', 'schutz'],
    wiki: 'Mjölnir',
    wikidata: 'Q193813',
    bild: Symbolbild(
      'Torshammer fra Mandemark (Muller, Vor oldtid (1897)).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/12/Torshammer_fra_Mandemark_%28Muller%2C_Vor_oldtid_%281897%29%29.jpg/500px-Torshammer_fra_Mandemark_%28Muller%2C_Vor_oldtid_%281897%29%29.jpg',
      urheber: 'Sophus Müller',
      lizenz: 'Public domain',
      zeigt: 'Anhänger aus Mandemark, Dänemark, Aufnahme von 1897',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Mjollnir.png',
      klein: 'https://upload.wikimedia.org/wikipedia/commons/b/b7/Mjollnir.png',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
    ),
  ),
  Symbolzeichen(
    id: 'valknut',
    name: 'Valknut',
    weitere: ['Wotansknoten'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Skandinavien, Bildsteine auf Gotland, 8. bis 9. Jahrhundert',
    bedeutung: 'Drei Dreiecke greifen ineinander. Sie stehen auf Bildern neben '
        'Toten und Reitern, deshalb verbindet man sie mit Odin und den '
        'Gefallenen.',
    heute: 'Auf Schmuck und Tätowierungen.',
    wo: 'Auf dem Bildstein von Stora Hammars und im Osebergschiff',
    erzaehlt: 'Es soll der alte Name eines Odinzeichens sein.',
    bekannt: 'Der Name ist neuzeitlich, kein alter Text erklärt das Zeichen. '
        'Teile der rechtsextremen Szene verwenden es ebenfalls.',
    aehnlich: ['triquetra', 'thorshammer', 'ansuz'],
    such: ['odin', 'dreiecke', 'walhall'],
    wiki: 'Valknut',
    wikidata: 'Q1515477',
    bild: Symbolbild(
      'Sacrificial scene on Hammars - Valknut.png',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/9/9c/Sacrificial_scene_on_Hammars_-_Valknut.png',
      urheber: 'Wikimedia Commons, siehe Bildseite',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Ausschnitt eines Bildsteins aus Stora Hammars, Gotland',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Valknut variations.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ac/Valknut_variations.svg/500px-Valknut_variations.svg.png',
      urheber: 'Enyavar',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'vegvisir',
    name: 'Vegvísir',
    weitere: ['Wikinger-Kompass'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Island, Huld-Handschrift, 1860',
    bedeutung: 'Acht unterschiedliche Stäbe gehen von einer Mitte aus. Wer das '
        'Zeichen trägt, soll sich laut Handschrift auch bei schlechtem '
        'Wetter nicht verirren.',
    heute: 'Auf Tätowierungen und Schmuck.',
    wo: 'In Island-Andenken und Serien',
    erzaehlt: 'Es gilt als Kompass der Wikinger.',
    bekannt:
        'Der älteste Beleg ist eine isländische Sammlung von 1860, rund 800 '
        'Jahre nach der Wikingerzeit.',
    aehnlich: ['aegishjalmur', 'kompassrose'],
    such: ['island', 'magie', 'weg'],
    wiki: 'Vegvísir',
    wikidata: 'Q3491729',
    bild: Symbolbild(
      'Vegvisir-huld-p60.png',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/8/8f/Vegvisir-huld-p60.png',
      urheber: 'Geir Vigfússon',
      lizenz: 'Public domain',
      zeigt: 'Seite 60 der isländischen Huld-Handschrift',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'aegishjalmur',
    name: 'Ægishjálmur',
    weitere: ['Schreckenshelm'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Island, Zauberbücher seit dem 17. Jahrhundert',
    bedeutung:
        'Acht Arme mit Querstrichen gehen von einem Punkt aus. Das Zeichen '
        'soll Feinde in Furcht versetzen und den Träger schützen.',
    heute: 'Auf Tätowierungen und Schmuck.',
    wo: 'Im isländischen Galdrabók',
    erzaehlt: 'Krieger der Wikinger sollen es auf der Stirn getragen haben.',
    bekannt: 'Die Edda kennt einen „Schreckenshelm“ des Drachen Fafnir, '
        'beschreibt aber kein solches Zeichen. Die Zeichnung ist erst '
        'neuzeitlich.',
    aehnlich: ['vegvisir', 'salomonsiegel'],
    such: ['island', 'schutz', 'fafnir'],
    wiki: 'Oegishjalmr',
    wikidata: 'Q3481008',
    bild: Symbolbild(
      'Kat nr 062 Svartkonstbok, från Island - KMB - 16000300015520.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dd/Kat_nr_062_Svartkonstbok%2C_fr%C3%A5n_Island_-_KMB_-_16000300015520.jpg/500px-Kat_nr_062_Svartkonstbok%2C_fr%C3%A5n_Island_-_KMB_-_16000300015520.jpg',
      urheber: 'Bengt A. Lundberg',
      lizenz: 'CC BY 2.5',
      zeigt: 'Seite aus einem isländischen Zauberbuch',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Aegishjalmr.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/57/Aegishjalmr.svg/500px-Aegishjalmr.svg.png',
      urheber: 'Dbh2ppa',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'yggdrasil',
    name: 'Yggdrasil',
    weitere: ['Weltenbaum'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Nordische Mythologie, aufgeschrieben im 13. Jahrhundert',
    zeichen: '🌳',
    asset: 'assets/images/icons3d/tree.webp',
    bedeutung: 'Die Weltesche verbindet neun Welten, von den Göttern bis zur '
        'Unterwelt. Odin hing neun Nächte an ihr, um die Runen zu gewinnen.',
    heute: 'Auf Schmuck, in Spielen und Romanen.',
    wo: 'In der Edda',
    bekannt: 'Die meisten heutigen Bilder mit Knotenrahmen sind moderne '
        'Entwürfe.',
    aehnlich: ['lebensbaum', 'eihwaz', 'valknut'],
    such: ['baum', 'esche', 'odin'],
    wiki: 'Yggdrasil',
    wikidata: 'Q131135',
    bild: Symbolbild(
      'Yggdrasil AM 738 4to.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/32/Yggdrasil_AM_738_4to.jpg/500px-Yggdrasil_AM_738_4to.jpg',
      urheber: 'Wikimedia Commons, hochgeladen von Cornischong',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Isländische Handschrift AM 738 4to',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'irminsul',
    name: 'Irminsul',
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Sachsen, 772 von Karl dem Großen zerstört',
    bedeutung: 'Ein hölzerner Pfahl oder Baumstamm war Heiligtum der Sachsen. '
        'Rudolf von Fulda nannte sie eine Säule, die gleichsam alles trägt.',
    heute: 'In Neuheidentum und Regionalgeschichte.',
    wo: 'In Ortsnamen und auf Anhängern',
    erzaehlt: 'Ein Relief an den Externsteinen soll die geknickte Irminsul '
        'zeigen.',
    bekannt: 'Wilhelm Teudt verbreitete das in den 1920er Jahren. '
        'Kunsthistoriker sehen im gebogenen Gegenstand einen Stuhl oder '
        'eine Palme. Das SS-Ahnenerbe machte daraus sein Zeichen, auch '
        'heutige Rechtsextreme nutzen es.',
    aehnlich: ['yggdrasil', 'djed'],
    such: ['sachsen', 'säule', 'externsteine'],
    wiki: 'Irminsul',
    wikidata: 'Q76386',
    bild: Symbolbild(
      'Externsteine Reliëf Kruisafname van Christus (37246942191).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/76/Externsteine_Reli%C3%ABf_Kruisafname_van_Christus_%2837246942191%29.jpg/500px-Externsteine_Reli%C3%ABf_Kruisafname_van_Christus_%2837246942191%29.jpg',
      urheber: 'm66roepers from Nederland',
      lizenz: 'CC BY 2.0',
      zeigt: 'Relief an den Externsteinen. Der gebogene Gegenstand steht links '
          'unter dem Kreuz',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'midgardschlange',
    name: 'Midgardschlange',
    weitere: ['Jörmungandr'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Nordische Mythologie',
    zeichen: '🐍',
    asset: 'assets/images/icons3d/cab_snake.webp',
    bedeutung:
        'Die Riesenschlange liegt im Meer um die ganze Welt und beißt sich '
        'in den Schwanz. Am Ende der Zeiten kämpft sie gegen Thor, beide '
        'sterben.',
    heute: 'In Spielen, Filmen und Schmuck.',
    wo: 'Auf dem Runenstein von Altuna',
    aehnlich: ['ouroboros', 'thorshammer', 'drache'],
    such: ['schlange', 'meer', 'ragnarök'],
    wiki: 'Midgardschlange',
    wikidata: 'Q181227',
    bild: Symbolbild(
      'Altunastenen U 1161 (Raä-nr Altuna 42-1) Tors fiskafänge 0646.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bd/Altunastenen_U_1161_%28Ra%C3%A4-nr_Altuna_42-1%29_Tors_fiskaf%C3%A4nge_0646.jpg/500px-Altunastenen_U_1161_%28Ra%C3%A4-nr_Altuna_42-1%29_Tors_fiskaf%C3%A4nge_0646.jpg',
      urheber: 'Gunnar Creutz',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Runenstein von Altuna, Schweden: Thor beim Fischfang',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'odins_raben',
    name: 'Hugin und Munin',
    weitere: ['Odins Raben'],
    gruppe: 'runen',
    kultur: SymbolKultur.nordeuropa,
    herkunft: 'Nordische Mythologie, Bilder seit der Vendelzeit',
    zeichen: '🐦',
    asset: 'assets/images/icons3d/cab_raven.webp',
    bedeutung:
        'Zwei Raben fliegen jeden Tag um die Welt und berichten Odin. Ihre '
        'Namen werden als „Gedanke“ und „Erinnerung“ übersetzt.',
    heute: 'Auf Schmuck und in Spielen.',
    wo: 'Auf Helmen und Goldanhängern',
    aehnlich: ['rabe', 'valknut'],
    such: ['odin', 'gedächtnis'],
    wiki: 'Hugin und Munin',
    wikidata: 'Q207041',
    bild: Symbolbild(
      'Germanic bracteate from Funen, Denmark (DR BR42).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c3/Germanic_bracteate_from_Funen%2C_Denmark_%28DR_BR42%29.jpg/500px-Germanic_bracteate_from_Funen%2C_Denmark_%28DR_BR42%29.jpg',
      urheber: ':bloodofox:',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Goldanhänger aus Fünen, Dänemark, Völkerwanderungszeit',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'radkreuz',
    name: 'Radkreuz',
    weitere: ['Sonnenkreuz'],
    gruppe: 'runen',
    kultur: SymbolKultur.europa,
    herkunft: 'Bronzezeit, Felsbilder in Skandinavien',
    bedeutung: 'Ein Kreuz steht in einem Kreis. Es wird als Rad, Sonne oder '
        'Jahreslauf gelesen.',
    heute: 'In der Archäologie und bei Neuheiden.',
    wo: 'Auf Felsbildern in Tanum',
    bekannt: 'Was die Menschen der Bronzezeit damit meinten, ist nicht '
        'überliefert.',
    aehnlich: ['keltenkreuz', 'swastika', 'sonne'],
    such: ['sonne', 'bronzezeit', 'rad'],
    wiki: 'Radkreuz',
    wikidata: 'Q1756136',
    bild: Symbolbild(
      'Ekenberg i Norrköping juni 2009 (2).JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ec/Ekenberg_i_Norrk%C3%B6ping_juni_2009_%282%29.JPG/500px-Ekenberg_i_Norrk%C3%B6ping_juni_2009_%282%29.JPG',
      urheber: 'Phlanx',
      lizenz: 'CC BY 3.0',
      zeigt: 'Felsbild von Ekenberg in Norrköping, Schweden, mit Farbe '
          'nachgezogen',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Crossed circle.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/98/Crossed_circle.svg/500px-Crossed_circle.svg.png',
      urheber: 'Silsor',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
];
