// The nine cases of "Unterdrückte Heilmethoden" in the order of their time.

import 'heilmethoden_faelle1.dart';
import 'heilmethoden_faelle2.dart';
import 'heilmethoden_modell.dart';

const heilFaelle = <HeilFall>[
  heilTesla,
  heilSchauberger,
  heilLakhovsky,
  heilHoxsey,
  heilGerson,
  heilRife,
  heilReich,
  heilPriore,
  heilHamer,
];

HeilFall? heilFallMitId(String id) {
  for (final f in heilFaelle) {
    if (f.id == id) return f;
  }
  return null;
}

/// Stands on the overview and at the end of every case.
const heilArztSatz =
    'Bei ernster Krankheit gehörst du in ärztliche Hände, denn wer eine '
    'wirksame Behandlung verschob, hat dafür oft mit dem Leben bezahlt.';

/// How often a question is answered with [antwort] over all cases.
int heilZahl(int frage, HeilAntwort antwort) =>
    heilFaelle.where((f) => f.befunde[frage].antwort == antwort).length;
