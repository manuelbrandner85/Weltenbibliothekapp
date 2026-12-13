// Akten: which areas belong to which world. The search reads this list too.

import 'akten_modell.dart';
import 'geheimbuende.dart';
import 'geheime_orte.dart';
import 'massenlenkung.dart';

const aktenMaterie = <AktenBereich>[geheimeOrteBereich];
const aktenVorhang = <AktenBereich>[massenlenkungBereich, geheimbuendeBereich];

const alleAktenBereiche = <AktenBereich>[...aktenMaterie, ...aktenVorhang];
