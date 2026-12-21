// Akten: which areas belong to which world. The search reads this list too.
//
// The rule: Materie tells what really happened, Vorhang who steers in secret,
// Ursprung where everything comes from, Energie what you practise yourself.

import '../vorhang/mappen.dart';
import '../vorhang/raetsel.dart';
import 'akten_modell.dart';
import 'akten_schrank.dart';
import 'bewusstsein.dart';
import 'deutschland.dart';
import 'elfter_september.dart';
import 'elitentreffen.dart';
import 'energie_wege.dart';
import 'fabelwesen.dart';
import 'gedankenkontrolle.dart';
import 'geheimbuende.dart';
import 'geheime_orte.dart';
import 'geheimtechnik.dart';
import 'geleugnet.dart';
import 'kirche.dart';
import 'massenlenkung.dart';
import 'mondlandung.dart';
import 'pharma.dart';
import 'recht.dart';
import 'schattenregierung.dart';
import 'sinne.dart';
import 'tesla.dart';
import 'ufo_bergungen.dart';
import 'verborgene_religion.dart';
import 'verbotene_archaeologie.dart';
import 'versunkene_welten.dart';
import 'vorsorge.dart';

const aktenMaterie = <AktenBereich>[
  geleugnetBereich,
  elfterSeptemberBereich,
  deutschlandBereich,
  rechtBereich,
  aktenSchrankBereich,
  pharmaBereich,
  geheimeOrteBereich,
  geheimtechnikBereich,
  teslaBereich,
  mondlandungBereich,
  ufoBergungenBereich,
  raetselUfo,
  vorsorgeBereich,
];
const aktenVorhang = <AktenBereich>[
  schattenregierungBereich,
  elitentreffenBereich,
  gedankenkontrolleBereich,
  massenlenkungBereich,
  geheimbuendeBereich,
  kircheBereich,
];
const aktenUebernatuerlich = <AktenBereich>[
  fabelwesenBereich,
  raetselBegegnung,
  raetselZeit,
  raetselWelten,
  raetselWunder,
  raetselStjoseph,
  sinneBereich,
];
const aktenEnergie = <AktenBereich>[energieWegeBereich];
const aktenUrsprung = <AktenBereich>[
  bewusstseinBereich,
  versunkeneWeltenBereich,
  verboteneArchaeologieBereich,
  verborgeneReligionBereich,
];

/// Areas of the way "Alte Kulturen"; the mind has its own way.
const aktenAlteKulturen = <AktenBereich>[
  versunkeneWeltenBereich,
  verboteneArchaeologieBereich,
  verborgeneReligionBereich,
];

const alleAktenBereiche = <AktenBereich>[
  ...aktenMaterie,
  ...aktenVorhang,
  ...aktenUebernatuerlich,
  vorhangMappen,
  ...aktenEnergie,
  ...aktenUrsprung,
];

/// Themes that moved to another area, with the area they came from. Their id
/// in the search keeps the old area, so nothing saved or read is lost and
/// nothing old counts as new.
const _frueherIn = {
  'geheime_orte_flugscheiben': 'geheime_orte',
  'geheime_orte_wetterwaffe': 'geheime_orte',
  'massenlenkung_mkultra': 'massenlenkung',
  'geheimbuende_panik': 'geheimbuende',
  'geheimbuende_weltordnung': 'geheimbuende',
  'akten_schrank_vatikanarchiv': 'akten_schrank',
  'akten_schrank_vatikanfinanzen': 'akten_schrank',
  'akten_schrank_mutter_teresa': 'akten_schrank',
  'akten_schrank_missbrauch': 'akten_schrank',
  'bewusstsein_samadhi': 'bewusstsein',
  'bewusstsein_qigong': 'bewusstsein',
  'bewusstsein_tonband': 'bewusstsein',
  'bewusstsein_radiaesthesie': 'bewusstsein',
  'bewusstsein_mandela': 'bewusstsein',
};

/// Themes that were told twice: old id and the theme that holds both now.
const zusammengelegteAkten = {
  'akten_schrank_bilderberg': 'elitentreffen_bilderberg',
  'recht_grundgesetz': 'deutschland_grundgesetz',
};

/// Id of a theme in the search register.
String aktenKennung(AktenBereich b, AktenThema t) =>
    '${_frueherIn[t.id] ?? b.id}/${t.id}';

/// Theme with this id, also with the id of a merged one. Null when unknown.
AktenThema? akteMitId(String id) {
  final gesucht = zusammengelegteAkten[id] ?? id;
  for (final b in alleAktenBereiche) {
    for (final t in b.themen) {
      if (t.id == gesucht) return t;
    }
  }
  return null;
}
