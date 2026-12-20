// Search entries of the world Ursprung: explained areas and the timeline.

import '../../data/ursprung/alte_texte.dart';
import '../../data/ursprung/grosse_fragen.dart';
import '../../data/ursprung/ursprung_erklaert.dart';
import '../../data/ursprung/vergessen/fund.dart';
import '../../data/ursprung/vergessen/raetsel_geraete.dart';
import '../../data/ursprung/vergessen/sprachen.dart';
import '../../data/ursprung/vergessen/tafeln.dart';
import '../../data/ursprung/vergessen/urhimmel_orte.dart';
import '../../data/ursprung/vergessen/verbotene_buecher.dart';
import '../../data/ursprung/vergessen/verlorene_bibliotheken.dart';
import '../../data/ursprung/vergessen/versunkene_orte.dart';
import '../../data/ursprung/vergessen/verworfene_entdeckungen.dart';
import '../../data/ursprung/zeitleiste.dart';
import '../../screens/shared/erklaert/erklaert_screen.dart';
import '../../screens/ursprung/alte_texte_screen.dart';
import '../../screens/ursprung/grosse_fragen_screen.dart';
import '../../screens/ursprung/ursprung_timeline_screen.dart';
import '../../screens/ursprung/vergessen/fund_screen.dart';
import '../../screens/ursprung/vergessen/kuesten_screen.dart';
import '../../screens/ursprung/vergessen/sprachen_screen.dart';
import '../../screens/ursprung/vergessen/tafel_screen.dart';
import '../../screens/ursprung/vergessen/urhimmel_screen.dart';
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

/// Forbidden books, lost libraries, devices, discoveries, sunken places,
/// tablets, languages and the old sky.
List<SuchTreffer> vergessenTreffer() {
  SuchTreffer fund(String art, Fund f, {bool karte = false}) => SuchTreffer(
        id: '$art/${f.id}',
        titel: f.titel,
        untertitel: mitWelt('ursprung', f.kurz),
        welt: 'ursprung',
        worte: f.worte,
        oeffnen: suchSeite(
            () => karte ? VersunkeneOrteScreen.seite(f) : FundScreen(f)),
      );
  return [
    for (final f in verboteneBuecher) fund('verboten', f),
    for (final f in verloreneBibliotheken) fund('bibliothek', f),
    for (final f in raetselGeraete) fund('geraet', f),
    for (final f in verworfeneEntdeckungen) fund('entdeckung', f),
    for (final f in versunkeneOrte) fund('versunken', f, karte: true),
    for (final t in keilschriftTafeln)
      SuchTreffer(
        id: 'tafel/${t.id}',
        titel: t.titel,
        untertitel: mitWelt('ursprung', t.kurz),
        welt: 'ursprung',
        worte: 'Keilschrift Tafel ${t.zeit} ${t.gesamt} ${t.mehr}',
        oeffnen: suchSeite(() => TafelScreen(t)),
      ),
    for (final s in sterbendeSprachen)
      SuchTreffer(
        id: 'sprache/${s.id}',
        titel: s.name,
        untertitel: mitWelt('ursprung', 'Sterbende Sprache, ${s.ort}'),
        welt: 'ursprung',
        worte: '${s.wort} ${s.bedeutung} ${s.text}',
        oeffnen: suchSeite(() => const SterbendeSprachenScreen()),
      ),
    for (final o in urOrte)
      SuchTreffer(
        id: 'urhimmel/${o.id}',
        titel: 'Der alte Himmel über ${o.name}',
        untertitel: mitWelt('ursprung', o.land),
        welt: 'ursprung',
        worte: [
          o.satz,
          for (final a in o.augenblicke) '${a.titel} ${a.text}',
        ].join(' '),
        oeffnen: suchSeite(() => UrhimmelScreen(ort: o.id)),
      ),
  ];
}
