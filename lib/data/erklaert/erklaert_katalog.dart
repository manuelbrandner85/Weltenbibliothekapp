// All areas that explain something. The search reads this list too.

import 'erklaert_modell.dart';
import 'geld.dart';
import 'netzwerke.dart';
import 'reden.dart';
import 'weltpolitik.dart';
import 'wissenschaft.dart';

/// Areas on the page "Verstehen" of the world Materie.
const verstehenBereiche = <ErklaertBereich>[
  geldBereich,
  weltpolitikBereich,
  redenBereich,
  wissenschaftBereich,
];

const alleErklaertBereiche = <ErklaertBereich>[
  ...verstehenBereiche,
  netzwerkeBereich,
];
