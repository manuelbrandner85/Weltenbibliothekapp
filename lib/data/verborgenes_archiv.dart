// "Das verborgene Archiv": rare public domain originals at the Internet
// Archive, each page as a scan. Every item was checked: the page scans load
// and the item carries a public domain mark or is far older than any
// copyright. Four of them also open early as world secrets.

import 'unseen_archive.dart';

class ArchivOriginal {
  const ArchivOriginal(this.item, this.jahr, this.ort, {this.welt});

  final ArchiveItem item;
  final String jahr;

  /// Where the scanned copy is kept.
  final String ort;

  /// World whose secret opens this original early, if any.
  final String? welt;
}

const verborgenesArchiv = <ArchivOriginal>[
  ArchivOriginal(
    ArchiveItem.akte(
      'bub_gb_OQ1-igA9LI4C',
      'Liber Floridus',
      'Lambert von Saint-Omer, um 1120',
      'Ein Domherr in Flandern sammelte alles, was er über die Welt wusste: '
          'Geschichte, Sterne, Tiere und Weltkarten. Das Original von etwa '
          '1120 liegt in der Universitätsbibliothek Gent. Es gehört zu den '
          'ältesten bebilderten Enzyklopädien des Mittelalters. Was als '
          'Wissen galt, mischt sich darin mit Legenden, etwa über Wunderwesen '
          'am Rand der Welt.',
      604,
    ),
    'um 1120',
    'Universitätsbibliothek Gent',
    welt: 'materie',
  ),
  ArchivOriginal(
    ArchiveItem.akte(
      'bub_gb_pRmoDybyIVEC',
      'Monas hieroglyphica',
      'John Dee, Antwerpen 1564',
      'Der englische Gelehrte John Dee entwarf ein einziges Zeichen, das Mond, '
          'Sonne, die Elemente und das Feuer verbinden sollte. In 24 Lehrsätzen '
          'erklärt er, wie er es aufbaut. Dee beriet Königin Elisabeth I. und '
          'beschäftigte sich mit Mathematik, Sternen und Magie zugleich. Das '
          'Zeichen findest du auch im Symbol-Lexikon.',
      56,
    ),
    '1564',
    'Nationale Zentralbibliothek Rom',
    welt: 'energie',
  ),
  ArchivOriginal(
    ArchiveItem.akte(
      'b14557551_0002',
      'Mutus liber, das stumme Buch',
      'La Rochelle 1677',
      'Fünfzehn Kupferstiche ohne erklärenden Text: Darum heißt es das stumme '
          'Buch. Die Bilder zeigen ein Paar bei alchemistischer Arbeit, Engel '
          'mit Leitern und Gefäße im Ofen. Wer es verfasst hat, ist bis heute '
          'nicht sicher geklärt. Alchemisten lasen die Bilder als Anleitung, '
          'die nur Eingeweihte verstehen.',
      44,
    ),
    '1677',
    'Wellcome Collection, London',
    welt: 'vorhang',
  ),
  ArchivOriginal(
    ArchiveItem.akte(
      'bub_gb_HNrzHpA-ADEC',
      'Utriusque cosmi historia',
      'Robert Fludd, Oppenheim 1617',
      'Der Arzt Robert Fludd beschreibt den großen Kosmos und den Menschen als '
          'kleinen Kosmos, der ihm in allem entspricht. Berühmt sind die '
          'Kupferstiche aus der Werkstatt de Bry, etwa die Musik der Sphären. '
          'Johannes Kepler stritt öffentlich mit Fludd, weil der Zahlen als '
          'Sinnbilder statt als Messwerte nutzte.',
      219,
    ),
    '1617',
    'Nationalbibliothek Neapel',
    welt: 'ursprung',
  ),
  ArchivOriginal(
    ArchiveItem.akte(
      'A027084',
      'Oedipus Aegyptiacus',
      'Athanasius Kircher, Rom 1652',
      'Der Jesuit Athanasius Kircher wollte die Hieroglyphen Ägyptens lesen und '
          'füllte damit dicke Bände voller Bilder. Heute weiß man: Fast alle '
          'seine Übersetzungen waren falsch. Entziffert hat die Hieroglyphen '
          'erst Jean-François Champollion im Jahr 1822. Kircher erkannte aber '
          'richtig, dass das Koptische mit dem alten Ägyptisch verwandt ist.',
      568,
    ),
    '1652',
    'Universitätsbibliothek Sevilla',
  ),
  ArchivOriginal(
    ArchiveItem.akte(
      'viae001105_to085_cor-26051_0000000',
      'Ars magna lucis et umbrae',
      'Athanasius Kircher, Amsterdam 1671',
      'Ein Buch über Licht und Schatten: Spiegel, Sonnenuhren, Brenngläser und '
          'Lichtbilder an der Wand. Die zweite Auflage von 1671 zeigt eine frühe '
          'Laterna magica, die gemalte Bilder in einen dunklen Raum wirft. '
          'Diese Ausgabe stammt aus der Bibliothek des Nationalen Filmmuseums '
          'in Turin.',
      768,
    ),
    '1671',
    'Museo Nazionale del Cinema, Turin',
  ),
  ArchivOriginal(
    ArchiveItem.akte(
      'bub_gb_1JucGqXnWb4C',
      'Musaeum hermeticum',
      'Frankfurt 1678',
      'Eine Sammlung von Schriften der Alchemisten, in Frankfurt neu gedruckt '
          'und erweitert. Darin stehen Texte wie das Buch der zwölf Schlüssel '
          'des Basilius Valentinus mit ihren rätselhaften Bildern. Heute liest '
          'man sie als Zeugnis, wie Menschen vor der modernen Chemie über '
          'Stoffe und Verwandlung dachten.',
      888,
    ),
    '1678',
    'Nationale Zentralbibliothek Rom',
  ),
];
