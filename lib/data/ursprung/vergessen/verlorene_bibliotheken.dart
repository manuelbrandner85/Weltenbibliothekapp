// Verlorene Bibliotheken: what was lost, what was saved.

import '../../../services/original_werk.dart';
import 'fund.dart';
import 'fund_bilder.dart';

final List<Fund> verloreneBibliotheken = [
  Fund(
    id: 'alexandria',
    titel: 'Alexandria',
    zeit: 'um 280 v. Chr. bis 391',
    kurz: 'Die berühmteste Bibliothek der Antike. Wie sie unterging, ist '
        'komplizierter als die Sage.',
    bilder: const [
      fbAlexandriaSerapeum,
      fbAlexandriaInschrift,
      fbAlexandriaChronik
    ],
    abschnitte: const [
      FundAbschnitt(
          'Was verloren ging',
          'Schätzungen reichen von 40.000 bis 700.000 Rollen. Kallimachos '
              'schrieb allein für den Katalog 120 Bücher. Davon gibt es nur '
              'Bruchstücke.'),
      FundAbschnitt(
          'Was erzählt wird',
          'Ein einziges großes Feuer habe alles vernichtet. Belegt ist: '
              '48 v. Chr. brannte beim Krieg Caesars ein Teil der Bücher. '
              'Danach arbeitete die Bibliothek weiter und verlor über '
              'Jahrhunderte Geld und Gelehrte. 391 wurde das Serapeum '
              'zerstört, der Ort der Tochterbibliothek. Ob dort noch Bücher '
              'lagen, ist nicht sicher.'),
      FundAbschnitt(
          'Was gerettet wurde',
          'Was in Alexandria berechnet wurde, überlebte in Abschriften. '
              'Das hier sind die Handlichen Tafeln des Ptolemaios, der in der '
              'Stadt den Himmel beobachtete, abgeschrieben im frühen '
              'Mittelalter.'),
    ],
    originale: [
      const OriginalWerk(
          titel: 'Die Sterntafeln des Ptolemaios',
          herkunft: 'Biblioteca Apostolica Vaticana',
          url: 'https://digi.vatlib.it/view/MSS_Vat.gr.1291',
          manifest: 'https://digi.vatlib.it/iiif/MSS_Vat.gr.1291/manifest.json',
          satz: 'Mit dem Sonnengott und dem Tierkreis im Bild.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Library of Alexandria',
          'https://en.wikipedia.org/wiki/Library_of_Alexandria'),
    ],
  ),
  Fund(
    id: 'ninive',
    titel: 'Die Bibliothek von Ninive',
    zeit: '7. Jahrhundert v. Chr.',
    kurz: 'Das Feuer, das den Palast zerstörte, brannte die Bücher hart.',
    bilder: const [fbNiniveTafeln, fbNiniveFlut, fbNiniveVenus],
    abschnitte: const [
      FundAbschnitt(
          'Was da war',
          'König Assurbanipal ließ im ganzen Reich Tafeln sammeln und '
              'abschreiben. Über 30.000 Tafeln und Bruchstücke kamen ans '
              'Licht, gefunden ab 1849 von Austen Henry Layard und Hormuzd '
              'Rassam.'),
      FundAbschnitt(
          'Was verloren ging',
          'Auch Schreibbretter aus Holz und Wachs standen dort, geschätzt '
              'etwa dreihundert. Sie sind verbrannt. Niemand schrieb beim '
              'Ausgraben auf, was wo lag.'),
      FundAbschnitt(
          'Was gerettet wurde',
          'Unter den Tafeln waren das Gilgamesch-Epos und die '
              'Sintflutgeschichte. George Smith machte sie im 19. Jahrhundert '
              'bekannt.'),
    ],
    originale: [
      archivWerk(
          'chaldeanaccounto00smit',
          'Smith: Der chaldäische Schöpfungsbericht, 1876',
          'Das Buch, mit dem die Sintfluttafel bekannt wurde.'),
      archivWerk(
          'discoveriesamong00laya',
          'Layard: Entdeckungen in Ninive, 1853',
          'Der Bericht des Ausgräbers.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Library of Ashurbanipal',
          'https://en.wikipedia.org/wiki/Library_of_Ashurbanipal'),
    ],
  ),
  Fund(
    id: 'herculaneum',
    titel: 'Die Papyri von Herculaneum',
    zeit: 'verschüttet 79, gefunden 1752',
    kurz: 'Die einzige Bibliothek der Antike, die ganz erhalten ist. Nur '
        'kann man sie kaum öffnen.',
    bilder: const [fbHerculaneumRollen, fbHerculaneumMaschine],
    abschnitte: const [
      FundAbschnitt(
          'Was geschah',
          'Der Vesuv verkohlte über 1800 Rollen in einer Villa. Arbeiter '
              'hielten sie zuerst für Holzkohle. Antonio Piaggio baute 1756 '
              'eine Maschine zum Abrollen. Für die erste Rolle brauchte er '
              'vier Jahre.'),
      FundAbschnitt(
          'Was gerade gerettet wird',
          'Seit 2023 lesen Forscher geschlossene Rollen mit '
              'Röntgenbildern und Rechnern. Das erste Wort fand ein Student: '
              '„porphyras“, Purpur. 2025 wurde erstmals ein Titel gelesen, '
              '„Über die Laster“ von Philodemos. 2026 folgte der erste '
              'vollständig gewonnene Text einer Rolle.'),
      FundAbschnitt(
          'Was noch fehlt',
          'Der untere Teil der Villa ist vielleicht noch nicht '
              'ausgegraben.'),
    ],
    originale: [
      archivWerk('gri_33125008560068', 'Herculanensium voluminum, 1793',
          'Die ersten abgezeichneten Rollen.'),
      archivWerk('herculanensiumvo01oxonuoft', 'Herculaneum-Rollen, Oxford',
          'Zeichnungen der Schrift, Zeile für Zeile.'),
      archivWerk(
          'fragmentahercula00scot',
          'Scott: Fragmenta Herculanensia, 1885',
          'Verzeichnis der Rollen in Oxford mit Abbildungen.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Herculaneum papyri',
          'https://en.wikipedia.org/wiki/Herculaneum_papyri'),
      FundQuelle('Wikipedia: Vesuvius Challenge',
          'https://en.wikipedia.org/wiki/Vesuvius_Challenge'),
    ],
  ),
  Fund(
    id: 'nalanda',
    titel: 'Nalanda',
    zeit: '427 bis um 1400',
    kurz: 'Ein Kloster in Indien mit Tausenden Schülern, Jahrhunderte vor '
        'Oxford.',
    bilder: const [fbNalandaTempel, fbNalandaRuinen, fbNalandaPalmblatt],
    abschnitte: const [
      FundAbschnitt(
          'Was verloren ging',
          'Um 1200 brannten Truppen des Bachtiyar Chaldschi das Kloster '
              'nieder. Der tibetische Mönch Dharmasvamin fand es kurz darauf '
              'schwer beschädigt und fast leer, aber es wurde noch '
              'unterrichtet. Eine Inschrift nennt schon einen früheren Brand '
              'der Bibliothek.'),
      FundAbschnitt(
          'Was gerettet wurde',
          'Der Chinese Xuanzang nahm im 7. Jahrhundert 657 Schriften mit, '
              'verpackt in 520 Kisten auf 20 Pferden. Vieles gibt es heute '
              'nur noch auf Chinesisch oder Tibetisch.'),
    ],
    originale: [
      archivWerk(
          'siyukibuddhistre02hsuoft',
          'Xuanzang: Reise in den Westen, zweiter Band',
          'Sein Bericht, mit der Beschreibung von Nalanda, auf Englisch.'),
      archivWerk('india.history.resource.88902', 'Yijing: Bericht aus Indien',
          'Alltag der Mönche, aufgeschrieben von einem, der dort lebte.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Nalanda mahavihara',
          'https://en.wikipedia.org/wiki/Nalanda_mahavihara'),
    ],
  ),
  Fund(
    id: 'bagdad',
    titel: 'Das Haus der Weisheit in Bagdad',
    zeit: '8. Jahrhundert bis 1258',
    kurz: 'Hier wurden griechische Bücher arabisch und kamen später so '
        'nach Europa zurück.',
    bilder: const [fbBagdadBibliothek, fbBagdadAlgebra, fbBagdadLampe],
    abschnitte: const [
      FundAbschnitt(
          'Was verloren ging',
          'Am 13. Februar 1258 eroberten die Mongolen die Stadt. Der '
              'Tigris soll schwarz von Tinte gewesen sein. Das ist eine '
              'spätere Erzählung. Die Zerstörung der Bibliotheken ist belegt.'),
      FundAbschnitt(
          'Was umstritten ist',
          'Der Forscher Dimitri Gutas bezweifelt, dass es ein einzelnes '
              'Haus mit dieser Aufgabe gab. Die Übersetzungen selbst erwähnen '
              'es nie. Vielleicht meint der Name die ganze gelehrte Welt der '
              'Stadt.'),
      FundAbschnitt(
          'Was gerettet wurde',
          'Hunain ibn Ishaq übersetzte 116 Werke. Nasir ad-Din at-Tusi '
              'soll Hunderttausende Handschriften vor der Belagerung nach '
              'Maragha gebracht haben.'),
    ],
    originale: [
      archivWerk(
          'algebraofmohamme00khuwrich',
          'Al-Chwarizmi: Algebra',
          'Arabisch und englisch, Ausgabe von 1831. Aus dem Titel wurde '
              'unser Wort Algebra.'),
      archivWerk(
          'KitabAlFihrist',
          'Ibn an-Nadim: Der Katalog',
          'Ein Buchhändler aus Bagdad verzeichnete 987 alle Bücher, die '
              'er kannte. Viele davon gibt es nicht mehr.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: House of Wisdom',
          'https://en.wikipedia.org/wiki/House_of_Wisdom'),
    ],
  ),
  Fund(
    id: 'maya',
    titel: 'Die Bücher der Maya',
    zeit: 'verbrannt im Juli 1562',
    kurz: 'Ein Mönch verbrannte sie alle. Vier blieben übrig, und hier '
        'blätterst du darin.',
    bilder: const [
      fbMayaDresden9,
      fbMayaDresdenFinster,
      fbMayaMadrid,
      fbMayaMexiko
    ],
    abschnitte: const [
      FundAbschnitt(
          'Was geschah',
          'In Maní in Yucatán ließ der Franziskaner Diego de Landa die '
              'Bücher verbrennen. Er schrieb selbst, sie hätten nichts '
              'enthalten als Aberglauben und Lügen des Teufels, und die Maya '
              'habe es sehr geschmerzt.'),
      FundAbschnitt(
          'Was gerettet wurde',
          'Vier Bücher: in Dresden, Madrid, Paris und Mexiko. Der '
              'Dresdner Codex enthält Tafeln für die Venus und für '
              'Finsternisse. Die Dresdner Bibliothek kaufte ihn 1739 in Wien. '
              'Im Februar 1945 bekam er im Keller Wasserschäden.'),
      FundAbschnitt(
          'Der Täter als Zeuge',
          'Derselbe Landa notierte 29 Zeichen der Maya. Er verstand sie '
              'falsch. Trotzdem half seine Liste Jahrhunderte später beim '
              'Entziffern.'),
    ],
    originale: [
      const OriginalWerk(
          titel: 'Der Dresdner Codex',
          herkunft: 'SLUB Dresden, gemeinfrei',
          url: 'https://digital.slub-dresden.de/id280742827',
          manifest:
              'https://iiif.slub-dresden.de/iiif/2/280742827/manifest.json',
          satz: 'Alle 78 Seiten, fotografiert vom Original.'),
      archivWerk('codex-tro-cortesianus-o-codex-madrid', 'Der Codex von Madrid',
          'Das längste erhaltene Buch der Maya, 112 Seiten.'),
      archivWerk(
          'vuesdescordille00humb',
          'Humboldt: Ansichten der Kordilleren, 1810',
          'Hier wurden zum ersten Mal Seiten des Dresdner Codex gedruckt.'),
      archivWerk(
          'relationdeschose00land',
          'Landa: Bericht aus Yucatán',
          'Der Mann, der sie verbrannte, beschreibt die Maya und ihre '
              'Schrift.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Maya codices',
          'https://en.wikipedia.org/wiki/Maya_codices'),
      FundQuelle('Wikipedia: Dresden Codex',
          'https://en.wikipedia.org/wiki/Dresden_Codex'),
    ],
  ),
  Fund(
    id: 'dunhuang',
    titel: 'Die Höhle von Dunhuang',
    zeit: 'zugemauert im 11. Jahrhundert, geöffnet 1900',
    kurz: 'Hinter einer Wand lagen Zehntausende Schriften, und niemand '
        'weiß, warum.',
    bilder: const [fbDunhuangDiamant, fbDunhuangHoehle, fbDunhuangPelliot],
    abschnitte: const [
      FundAbschnitt(
          'Was geschah',
          'Der Mönch Wang Yuanlu fand am 25. Juni 1900 eine vermauerte '
              'Kammer. Darin lagen Schriften auf Chinesisch, Tibetisch, '
              'Sanskrit, Sogdisch, Khotanesisch, Hebräisch und in weiteren '
              'Sprachen. Warum sie versteckt wurden, ist nicht geklärt.'),
      FundAbschnitt(
          'Was umstritten ist',
          'Aurel Stein kaufte 1907 rund 7000 Rollen und 6000 Bruchstücke '
              'für 130 Pfund, Paul Pelliot ein Jahr später rund 10.000 Stücke '
              'für 90 Pfund. In China gilt das vielen als Raub.'),
      FundAbschnitt(
          'Was gerettet wurde',
          'Die Diamant-Sutra vom 11. Mai 868 ist das älteste gedruckte '
              'Buch mit festem Datum. Am Schluss steht, es sei zum freien '
              'Verteilen an alle gemacht.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Dunhuang manuscripts',
          'https://en.wikipedia.org/wiki/Dunhuang_manuscripts'),
      FundQuelle('Wikipedia: Diamond Sutra',
          'https://en.wikipedia.org/wiki/Diamond_Sutra'),
    ],
  ),
  Fund(
    id: 'timbuktu',
    titel: 'Timbuktu',
    zeit: '13. Jahrhundert bis heute',
    kurz: '2012 schmuggelten Familien ihre Bücher in Blechkisten an den '
        'Besatzern vorbei.',
    bilder: const [fbTimbuktuSterne, fbTimbuktuTafeln, fbTimbuktuBlatt],
    abschnitte: const [
      FundAbschnitt(
          'Was verloren ging',
          'Während der Besetzung 2012 und 2013 wurden 4203 Handschriften '
              'verbrannt oder gestohlen.'),
      FundAbschnitt(
          'Was gerettet wurde',
          'Rund 350.000 wurden in Sicherheit gebracht, geleitet von Abdel '
              'Kader Haidara. 300.000 lagen 2022 noch in Bamako. Über 150.000 '
              'sind inzwischen fotografiert und frei zu sehen.'),
    ],
    originale: [
      archivWerk(
          '32882019262941-tarikhelfettach',
          'Tarikh al-Fattasch',
          'Eine Chronik aus Timbuktu über das Reich Songhai, arabisch und '
              'französisch.'),
    ],
    quellen: const [
      FundQuelle(
          'Lesesaal des HMML mit den Handschriften', 'https://www.vhmml.org/'),
      FundQuelle('Wikipedia: Timbuktu Manuscripts',
          'https://en.wikipedia.org/wiki/Timbuktu_Manuscripts'),
    ],
  ),
  Fund(
    id: 'corvina',
    titel: 'Die Bibliothek des Königs Corvinus',
    zeit: '1460 bis 1526',
    kurz: 'Nördlich der Alpen die größte ihrer Zeit. Von 3000 Büchern '
        'sind 216 bekannt.',
    bilder: const [fbCorvinaPhilostrat, fbCorvinaMatthias],
    abschnitte: const [
      FundAbschnitt(
          'Was verloren ging',
          'Matthias Corvinus sammelte in Buda rund 3000 Handschriften. '
              'Nach der Schlacht von Mohács 1526 kamen sie nach Istanbul und '
              'verstreuten sich. Von manchen Werken lag hier das einzige '
              'Stück der Welt, so die gesammelten Reden des Hypereides.'),
      FundAbschnitt(
          'Was gerettet wurde',
          'Etwa 216 Bände in vielen Bibliotheken. Das Zeremonienbuch des '
              'byzantinischen Kaisers Konstantin kennen wir nur aus einem '
              'Band von dort.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Bibliotheca Corviniana',
          'https://en.wikipedia.org/wiki/Bibliotheca_Corviniana'),
    ],
  ),
];
