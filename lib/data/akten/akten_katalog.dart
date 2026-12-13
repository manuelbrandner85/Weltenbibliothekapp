// Akten: which areas belong to which world. The search reads this list too.

import 'akten_modell.dart';
import 'akten_schrank.dart';
import 'bewusstsein.dart';
import 'deutschland.dart';
import 'fabelwesen.dart';
import 'geheimbuende.dart';
import 'geheime_orte.dart';
import 'massenlenkung.dart';
import 'pharma.dart';
import 'recht.dart';
import 'tesla.dart';
import 'verborgene_religion.dart';
import 'versunkene_welten.dart';
import 'vorsorge.dart';

const aktenMaterie = <AktenBereich>[
  geheimeOrteBereich,
  pharmaBereich,
  teslaBereich,
  deutschlandBereich,
];
const aktenVorhang = <AktenBereich>[
  massenlenkungBereich,
  geheimbuendeBereich,
  rechtBereich,
  aktenSchrankBereich,
];
const aktenUebernatuerlich = <AktenBereich>[fabelwesenBereich];
const aktenEnergie = <AktenBereich>[bewusstseinBereich];
const aktenUrsprung = <AktenBereich>[
  versunkeneWeltenBereich,
  verborgeneReligionBereich,
  vorsorgeBereich,
];

const alleAktenBereiche = <AktenBereich>[
  ...aktenMaterie,
  ...aktenVorhang,
  ...aktenUebernatuerlich,
  ...aktenEnergie,
  ...aktenUrsprung,
];
