// Search entries of the area Heilkunde.

import '../../data/heilkunde/entheogene.dart';
import '../../data/heilkunde/ernaehrung.dart';
import '../../data/heilkunde/hausmittel.dart';
import '../../data/heilkunde/heilkunde_modell.dart';
import '../../data/heilkunde/pflanzen.dart';
import '../../data/heilkunde/traditionen.dart';
import '../../screens/ursprung/heilkunde/hausmittel_screen.dart';
import '../../screens/ursprung/heilkunde/pflanzen_screen.dart';
import '../../screens/ursprung/heilkunde/visionen_screen.dart';
import '../../screens/ursprung/heilkunde/wissen_screens.dart';
import 'app_suche.dart';
import 'app_suche_quellen.dart';

List<SuchTreffer> heilkundeTreffer() => [
      for (final p in heilPflanzen)
        SuchTreffer(
          id: 'pflanze/${p.id}',
          titel: p.name,
          untertitel: 'Ursprung · Heilpflanze, ${p.lat}',
          welt: 'ursprung',
          worte: '${p.weitere.join(' ')} ${p.familie} ${p.nutzen} '
              '${p.hilft.map((h) => beschwerden[h]).join(' ')} '
              '${p.doppel.map((d) => d.name).join(' ')}',
          oeffnen: suchSeite(() => PflanzeScreen(pflanze: p)),
        ),
      for (final h in hausmittelThemen)
        SuchTreffer(
          id: 'hausmittel/${h.id}',
          titel: h.name,
          untertitel: 'Ursprung · Hausmittel',
          welt: 'ursprung',
          worte: '${h.kurz} ${h.mittel.map((m) => m.name).join(' ')}',
          oeffnen: suchSeite(() => HausmittelThemaScreen(thema: h)),
        ),
      for (final t in heiltraditionen)
        SuchTreffer(
          id: 'tradition/${t.id}',
          titel: t.name,
          untertitel: 'Ursprung · Heilkunde der Völker, ${t.zeit}',
          welt: 'ursprung',
          worte: '${t.ort} ${t.text.join(' ')} ${t.heute}',
          oeffnen: suchSeite(() => TraditionScreen(tradition: t)),
        ),
      for (final e in ernaehrungThemen)
        SuchTreffer(
          id: 'ernaehrung/${e.id}',
          titel: e.name,
          untertitel: 'Ursprung · Natürlich essen',
          welt: 'ursprung',
          worte: '${e.kurz} ${e.text.join(' ')}',
          oeffnen: suchSeite(() => ErnaehrungThemaScreen(thema: e)),
        ),
      for (final v in visionsPflanzen)
        SuchTreffer(
          id: 'vision/${v.id}',
          titel: v.name,
          untertitel: 'Ursprung · Pflanzen der Visionen, ${v.lat}',
          welt: 'ursprung',
          worte: 'entheogen rauschpflanze schamane ritual ${v.kurz} '
              '${v.herkunft} ${v.geschichte.join(' ')}',
          oeffnen: suchSeite(() => VisionsPflanzeScreen(pflanze: v)),
        ),
    ];
