// Church and Vatican: archive, money and what came to light.

import 'akten_modell.dart';
import 'akten_schrank.dart';

const kircheBereich = AktenBereich(
  id: 'kirche',
  titel: 'Kirche und Vatikan',
  kurz: 'Das Archiv, das Geld und was lange verschwiegen wurde',
  einleitung:
      'Kaum eine Einrichtung bewahrt so viele Papiere auf wie die katholische Kirche, und kaum eine gibt sie so zögernd heraus. Hier liest du, was im Vatikanischen Archiv liegt, wie die Bank des Vatikans arbeitete und was Untersuchungen über Missbrauch ans Licht brachten.',
  foto: 'assets/images/tools/vorhang_leaks.webp',
  hinweis:
      'Ein Text handelt von sexuellem Missbrauch. Wenn dich das belastet: Das Hilfe-Telefon Sexueller Missbrauch ist unter 0800 22 55 530 kostenlos da.',
  themen: [
    akteVatikanArchiv,
    akteVatikanFinanzen,
    akteMutterTeresa,
    akteMissbrauch,
  ],
);
