// Akten: which areas belong to which world. The search reads this list too.

import 'akten_modell.dart';
import 'bewusstsein.dart';
import 'fabelwesen.dart';
import 'geheimbuende.dart';
import 'geheime_orte.dart';
import 'massenlenkung.dart';
import 'verborgene_religion.dart';
import 'versunkene_welten.dart';
import 'vorsorge.dart';

const aktenMaterie = <AktenBereich>[geheimeOrteBereich];
const aktenVorhang = <AktenBereich>[massenlenkungBereich, geheimbuendeBereich];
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
