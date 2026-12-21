// Akten: which areas belong to which world. The search reads this list too.

import '../vorhang/mappen.dart';
import '../vorhang/raetsel.dart';
import 'akten_modell.dart';
import 'akten_schrank.dart';
import 'bewusstsein.dart';
import 'deutschland.dart';
import 'elfter_september.dart';
import 'elitentreffen.dart';
import 'fabelwesen.dart';
import 'gedankenkontrolle.dart';
import 'geheimbuende.dart';
import 'geheime_orte.dart';
import 'geheimtechnik.dart';
import 'geleugnet.dart';
import 'massenlenkung.dart';
import 'mondlandung.dart';
import 'pharma.dart';
import 'recht.dart';
import 'schattenregierung.dart';
import 'tesla.dart';
import 'ufo_bergungen.dart';
import 'verborgene_religion.dart';
import 'verbotene_archaeologie.dart';
import 'versunkene_welten.dart';
import 'vorsorge.dart';

const aktenMaterie = <AktenBereich>[
  geheimeOrteBereich,
  pharmaBereich,
  teslaBereich,
  geheimtechnikBereich,
  mondlandungBereich,
  ufoBergungenBereich,
  deutschlandBereich,
];
const aktenVorhang = <AktenBereich>[
  geleugnetBereich,
  schattenregierungBereich,
  elitentreffenBereich,
  gedankenkontrolleBereich,
  elfterSeptemberBereich,
  massenlenkungBereich,
  geheimbuendeBereich,
  rechtBereich,
  aktenSchrankBereich,
];
const aktenUebernatuerlich = <AktenBereich>[
  fabelwesenBereich,
  ...raetselBereiche,
];
const aktenEnergie = <AktenBereich>[bewusstseinBereich];
const aktenUrsprung = <AktenBereich>[
  versunkeneWeltenBereich,
  verboteneArchaeologieBereich,
  verborgeneReligionBereich,
  vorsorgeBereich,
];

const alleAktenBereiche = <AktenBereich>[
  ...aktenMaterie,
  ...aktenVorhang,
  ...aktenUebernatuerlich,
  vorhangMappen,
  ...aktenEnergie,
  ...aktenUrsprung,
];
