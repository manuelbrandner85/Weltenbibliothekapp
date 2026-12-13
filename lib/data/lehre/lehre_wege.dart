// Where a teaching and the sources outside the app lead inside the app.

import '../erklaert/erklaert_modell.dart';
import 'lehre_katalog.dart';

/// Pages that go on with the subject of a teaching.
const lehreWege = <String, List<Verweis>>{
  'freud_massen_ich': [
    Verweis('Das ganze Buch lesen', 'buch', 'freud_massen'),
    Verweis('Psychologie der Massen von Le Bon', 'lehre', 'le_bon_massen'),
    Verweis('Wie Menschenmengen gelenkt werden', 'akte', 'massenlenkung'),
  ],
  'toennies_meinung': [
    Verweis('Wie Menschenmengen gelenkt werden', 'akte', 'massenlenkung'),
    Verweis('Behauptungen prüfen', 'lehre', 'behauptungen_pruefen'),
  ],
  'le_bon_massen': [
    Verweis('Freuds Antwort darauf', 'lehre', 'freud_massen_ich'),
    Verweis('Freuds Buch lesen', 'buch', 'freud_massen'),
  ],
  'sunzi': [
    Verweis('Clausewitz: Vom Kriege', 'lehre', 'clausewitz_vom_kriege'),
    Verweis('Der Fürst von Machiavelli', 'lehre', 'machiavelli_fuerst'),
  ],
  'rhetorik_aristoteles': [
    Verweis('Schopenhauer: Die Kunst, Recht zu behalten', 'lehre',
        'schopenhauer_recht'),
  ],
  'schopenhauer_recht': [
    Verweis('Schopenhauers Lebensweisheit als ganzes Buch', 'buch',
        'schopenhauer_aphorismen'),
    Verweis('Rhetorik nach Aristoteles', 'lehre', 'rhetorik_aristoteles'),
  ],
  'machiavelli_fuerst': [
    Verweis('Nietzsche über Macht als ganzes Buch', 'buch',
        'nietzsche_macht'),
    Verweis('Sunzi: Die Kunst des Krieges', 'lehre', 'sunzi'),
  ],
  'geldwissen': [
    Verweis('Geld einfach verstehen', 'erklaert', 'geld'),
  ],
  'clausewitz_vom_kriege': [
    Verweis('Sunzi: Die Kunst des Krieges', 'lehre', 'sunzi'),
  ],
  'einstein_planck': [
    Verweis('Einsteins Relativitätstheorie als ganzes Buch', 'buch',
        'einstein_relativitaet'),
    Verweis('Wissenschaft zum Staunen', 'erklaert', 'wissenschaft'),
  ],
  'gilgamesch': [
    Verweis('Die Sintfluttafel im Original', 'alter_text', 'sintflut'),
    Verweis('Als droben der Himmel', 'alter_text', 'enuma'),
  ],
  'humboldt_kosmos': [
    Verweis('Humboldts große Reise als ganzes Buch', 'buch',
        'humboldt_reise_1'),
  ],
  'mark_aurel': [
    Verweis('Stoische Tagesübungen', 'lehre', 'stoische_uebungen'),
  ],
  'behauptungen_pruefen': [
    Verweis('Eine Behauptung prüfen: So geht es', 'artikel', 'mat_050'),
    Verweis('Denkfehler erkennen', 'lehre', 'denkfehler'),
  ],
  'chaos_ordnung': [
    Verweis('Das Doppelpendel ausprobieren', 'erklaert', 'wissenschaft/chaos'),
  ],
  'gehirn_lernen': [
    Verweis('Gedächtnis der Gelehrten', 'lehre', 'gedaechtnis'),
    Verweis('Entscheiden unter Druck', 'lehre', 'entscheiden'),
  ],
  'platon_staat': [
    Verweis('Atlantis bei Platon', 'lehre', 'platon_atlantis'),
    Verweis('Die Höhle und die Frage, was wirklich ist', 'akte',
        'bewusstsein/bewusstsein_hoehle'),
  ],
};

/// Teachings that point to a book, for the page of that book.
List<Verweis> lehrenZumBuch(String buchId) => [
      for (final l in alleLehren)
        if ((lehreWege[l.id] ?? const [])
            .any((v) => v.quelle == 'buch' && v.id == buchId))
          Verweis(l.title, 'lehre', l.id),
    ];

/// Works of the source collection that stand complete and in German in the
/// app, by the address of the original.
const deutschInDerApp = <String, Verweis>{
  'https://de.wikisource.org/wiki/'
          'Ueber_das_Gesetz_der_Energieverteilung_im_Normalspectrum':
      Verweis('Plancks Arbeit hier lesen', 'lehre', 'einstein_planck'),
  'https://www.gutenberg.org/ebooks/2680':
      Verweis('Auf Deutsch hier lesen', 'lehre', 'mark_aurel'),
  'https://www.gutenberg.org/ebooks/1497':
      Verweis('Auf Deutsch hier lesen', 'lehre', 'platon_staat'),
  'https://www.gutenberg.org/ebooks/45109':
      Verweis('Auf Deutsch hier lesen', 'lehre', 'stoische_uebungen'),
  'https://www.gutenberg.org/ebooks/7205':
      Verweis('Das ganze Buch hier lesen', 'buch', 'nietzsche_zarathustra'),
  'https://www.gutenberg.org/ebooks/216':
      Verweis('Auf Deutsch hier lesen', 'lehre', 'tao_te_king'),
  'https://www.gutenberg.org/ebooks/2388':
      Verweis('Auf Deutsch hier lesen', 'buch', 'bhagavadgita'),
};

/// Pages that go on with one lesson, by teaching and index of the lesson.
const lektionWege = <String, List<Verweis>>{
  'weisheit_urvoelker/0': [Verweis('Die Lakota', 'volk', 'lakota')],
  'weisheit_urvoelker/1': [
    Verweis('Was wirklich überliefert ist', 'erklaert', 'voelkerwissen'),
  ],
  'weisheit_urvoelker/2': [
    Verweis('Alle Völker ansehen', 'werkzeug', 'ursprung/Völker der Erde'),
  ],
  'weisheit_urvoelker/3': [
    Verweis('Die Māori und ihre Vorfahren', 'volk', 'maori'),
  ],
  'weisheit_urvoelker/4': [Verweis('Die Massai', 'volk', 'massai')],
  'weisheit_urvoelker/5': [
    Verweis('Die Yolŋu in Australien', 'volk', 'yolngu'),
    Verweis('Die Warlpiri in Australien', 'volk', 'warlpiri'),
  ],
  'weisheit_urvoelker/6': [
    Verweis('Die Cree', 'volk', 'cree'),
    Verweis('Die Samen und ihre Rentiere', 'volk', 'samen'),
  ],
  'weisheit_urvoelker/7': [
    Verweis('Die Yolŋu in Australien', 'volk', 'yolngu'),
    Verweis('Naturorte zum Hören', 'werkzeug', 'ursprung/Naturorte'),
  ],
};
