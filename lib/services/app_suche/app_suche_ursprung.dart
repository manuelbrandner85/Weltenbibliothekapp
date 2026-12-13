// Search entries of the world Ursprung: explained areas and the timeline.

import '../../data/ursprung/alte_texte.dart';
import '../../data/ursprung/grosse_fragen.dart';
import '../../data/ursprung/ursprung_erklaert.dart';
import '../../data/ursprung/zeitleiste.dart';
import '../../screens/shared/erklaert/erklaert_screen.dart';
import '../../screens/ursprung/alte_texte_screen.dart';
import '../../screens/ursprung/grosse_fragen_screen.dart';
import '../../screens/ursprung/ursprung_timeline_screen.dart';
import '../../widgets/wb/wb_box_decoration.dart' show WBWorld;
import 'app_suche.dart';
import 'app_suche_quellen.dart';

List<SuchTreffer> ursprungErklaert() => [
      for (final b in ursprungBereiche) ...[
        SuchTreffer(
          id: b.id,
          titel: b.titel,
          untertitel: mitWelt('ursprung', b.kurz),
          welt: 'ursprung',
          worte: b.einleitung,
          oeffnen: suchSeite(
              () => ErklaertBereichScreen(world: WBWorld.ursprung, bereich: b)),
        ),
        for (final t in b.themen)
          SuchTreffer(
            id: '${b.id}/${t.id}',
            titel: t.titel,
            untertitel: mitWelt('ursprung', t.kurz),
            welt: 'ursprung',
            worte: [
              b.titel,
              for (final a in t.abschnitte) '${a.titel} ${a.text}',
              for (final s in t.stationen) '${s.wann} ${s.text}',
            ].join(' '),
            oeffnen: suchSeite(() => ErklaertThemaScreen(
                world: WBWorld.ursprung, bereich: b, thema: t)),
          ),
      ],
    ];

List<SuchTreffer> fragenTreffer() => [
      for (final f in grosseFragen)
        SuchTreffer(
          id: f.id,
          titel: f.titel,
          untertitel: mitWelt('ursprung', f.kurz),
          welt: 'ursprung',
          worte: [
            for (final e in f.ebenen) '${e.titel} ${e.text}',
          ].join(' '),
          oeffnen: suchSeite(() => GrosseFrageScreen(frage: f)),
        ),
    ];

List<SuchTreffer> alteTexteTreffer() => [
      for (final w in alteWerke)
        SuchTreffer(
          id: w.text.info.id,
          titel: w.text.info.titel,
          untertitel: mitWelt(
              'ursprung', '${w.text.info.sprachName}, ${w.text.info.stelle}'),
          welt: 'ursprung',
          worte: '${w.text.info.kultur} ${w.kurz} '
              '${w.text.uebersetzung.join(' ')}',
          oeffnen: suchSeite(() => AltTextScreen(werk: w)),
        ),
    ];

List<SuchTreffer> urzeitTreffer() => [
      for (final e in zeitleiste)
        SuchTreffer(
          id: e.id,
          titel: e.titel,
          untertitel: mitWelt('ursprung', 'Zeitleiste, ${e.wann}'),
          welt: 'ursprung',
          worte: '${e.gruppe} ${e.kurz} ${e.text}',
          oeffnen: suchSeite(() => ZeitEintragScreen(eintrag: e)),
        ),
    ];
