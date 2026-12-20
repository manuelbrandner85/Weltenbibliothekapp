// Search entries of the hidden knowledge in the world Materie: cases, pages
// in two releases, places from above, checked onion pages, opening days.

import '../../data/verborgen/akten_offen.dart';
import '../../data/verborgen/darknet.dart';
import '../../data/verborgen/darknet_akten.dart';
import '../../data/verborgen/familie.dart';
import '../../data/verborgen/forscher.dart';
import '../../data/verborgen/orte_oben.dart';
import '../../data/verborgen/patente.dart';
import '../../data/verborgen/sperrfristen.dart';
import '../../data/verborgen/tonbaender.dart';
import '../../data/verborgen/verborgen_modell.dart';
import '../../data/verborgen/zahlensender.dart';
import '../../screens/materie/verborgen/darknet_screen.dart';
import '../../screens/materie/verborgen/fall_screen.dart';
import '../../screens/materie/verborgen/orte_oben_screen.dart';
import '../../screens/materie/verborgen/sperrfrist_screen.dart';
import '../../screens/materie/verborgen/verborgene_akten_screen.dart';
import 'app_suche.dart';
import 'app_suche_quellen.dart';

SuchTreffer _v(String id, String titel, String unter, SuchOeffner oeffnen,
        [String worte = '']) =>
    SuchTreffer(
      id: id,
      titel: titel,
      untertitel: 'Materie · $unter',
      welt: 'materie',
      worte: worte,
      oeffnen: oeffnen,
    );

Iterable<SuchTreffer> _faelle(
        List<VerborgenFall> faelle, String art, String worte) =>
    faelle.map((f) => _v(
        f.id,
        f.titel,
        '$art · ${f.kurz}',
        suchSeite(() => VerborgenFallScreen(fall: f)),
        '$worte ${f.zeit} ${f.erzaehlt} ${f.belegt}'));

List<SuchTreffer> verborgenTreffer() => [
      ..._faelle(darknetAkten, 'Darknet-Akte', 'Darknet Tor Markt Polizei'),
      ..._faelle(darknetLegenden, 'Legende', 'Darknet Rätsel Mythos'),
      ..._faelle(geheimeErfindungen, 'Geheime Erfindung', 'Patent geheim'),
      ..._faelle(
          zahlensender, 'Zahlensender', 'Kurzwelle Spion Agent Radio Zahlen'),
      ..._faelle(tonbaender, 'Tonband', 'Aufnahme anhören Original'),
      ..._faelle(verschwundene, 'Verschwunden', 'Forscher Erfinder vermisst'),
      for (final p in schwaerzungsPaare)
        _v(
            'schwarz_${p.id}',
            p.titel,
            'Unter der Schwärzung',
            suchSeite(() => SchwaerzungsPaarScreen(p)),
            'geschwärzt freigegeben ${p.behoerde} ${p.worum}'),
      for (final o in orteVonOben)
        _v('oben_${o.id}', o.titel, 'Von oben · ${o.land}',
            suchSeite(() => OrtObenScreen(o)), 'Luftbild Satellit ${o.text}'),
      for (final t in gepruefteTueren)
        _v('tuer_${t.id}', '${t.name} im Darknet', 'Geprüfte Tür',
            suchSeite(() => const TuerenScreen()), 'Onion Tor ${t.satz}'),
      for (final f in kommendeFristen(DateTime.now()))
        _v(
            'frist_${f.frist.id}',
            f.frist.titelFuer(f.am),
            'Die Sperre läuft ab · ${fristDatum(f)}',
            suchSeite(() => const SperrfristScreen()),
            f.frist.textFuer(f.am)),
      for (final (i, z) in familieZiele.indexed)
        _v(
            'familie_$i',
            z.name,
            'Deine Familie in den Akten',
            suchSeite(() => const FamilieScreen()),
            'Ahnen Vorfahren Großvater ${z.satz}'),
    ];
