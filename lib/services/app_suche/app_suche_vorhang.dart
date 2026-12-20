// Search entries of the world Vorhang that live inside its interactive pages:
// experiments, conversations, signs of the body, doctored photos and tricks.

import '../../data/everyday_tricks.dart';
import '../../data/vorhang/bilder_luegen.dart';
import '../../data/vorhang/gespraeche.dart';
import '../../data/vorhang/koerpersprache.dart';
import '../../data/vorhang/verhandlungen.dart';
import '../../data/vorhang/versuche.dart';
import '../../data/vorhang_wissen/app_tricks.dart';
import '../../data/vorhang_wissen/gemaelde.dart';
import '../../data/vorhang_wissen/geheimbund_originale.dart';
import '../../data/vorhang_wissen/geheimschriften.dart';
import '../../data/vorhang_wissen/handbuecher.dart';
import '../../data/vorhang_wissen/handschriften.dart';
import '../../data/vorhang_wissen/original_eintrag.dart';
import '../../data/vorhang_wissen/protokolle.dart';
import '../../data/vorhang_wissen/schriften.dart';
import '../../screens/vorhang/bilder_luegen_screen.dart';
import '../../screens/vorhang/botschaften/cia_papier_screen.dart';
import '../../screens/vorhang/gespraech_screen.dart';
import '../../screens/vorhang/see_through_screen.dart';
import '../../screens/vorhang/tools/koerpersprache_decoder_screen.dart';
import '../../screens/vorhang/unseen/unseen_people_screen.dart';
import '../../screens/vorhang/verhandlung_screen.dart';
import '../../screens/vorhang/versuche_screen.dart';
import '../../screens/vorhang/wissen/app_tricks_screen.dart';
import '../../screens/vorhang/wissen/gemaelde_screen.dart';
import '../../screens/vorhang/wissen/geheimschrift_screen.dart';
import '../../screens/vorhang/wissen/original_regal.dart';
import '../../screens/vorhang/wissen/schrift_raetsel.dart';
import '../../screens/vorhang/wissen/schwellen_screen.dart';
import '../../screens/vorhang/wissen/wissen_seiten.dart';
import 'app_suche.dart';
import 'app_suche_quellen.dart';

SuchTreffer _v(String id, String titel, String unter, SuchOeffner oeffnen,
        [String worte = '']) =>
    SuchTreffer(
      id: id,
      titel: titel,
      untertitel: 'Vorhang · $unter',
      welt: 'vorhang',
      worte: worte,
      oeffnen: oeffnen,
    );

List<SuchTreffer> vorhangTreffer() => [
      _v(
          'versuch/milgram',
          'Wann hättest du aufgehört?',
          'Versuch von Stanley Milgram',
          suchSeite(() => const MilgramScreen()),
          'Milgram-Experiment Gehorsam Stromschlag Autorität Psychologie'),
      _v(
          'versuch/asch',
          'Welche Linie ist gleich lang?',
          'Versuch von Solomon Asch',
          suchSeite(() => const AschScreen()),
          'Asch-Experiment Gruppendruck Linien Konformität Psychologie'),
      for (final g in [versuchZuschauer, versuchRollen])
        _v(
            'versuch/${g.id}',
            g.titel,
            'Versuch zum Mitmachen',
            suchSeite(() => const VersucheScreen()),
            '${g.lage} ${g.merke} Stanford-Experiment Zuschauereffekt'),
      _v(
          'quiz/gesichter',
          'Gesichter lesen',
          'Quiz mit alten Fotos',
          suchSeite(() => const GesichterQuizScreen()),
          'Lächeln echt Duchenne Gefühle Mimik'),
      _v(
          'cia/gateway',
          'Das CIA-Papier zum Gateway-Verfahren',
          'Originalseiten zum Blättern',
          suchSeite(() => const CiaPapierScreen()),
          'Bewusstsein Monroe Hemi-Sync Geheimakte'),
      _v(
          'unseen/erlebnisse',
          'Was andere erlebt haben',
          'Berichte lesen und selbst erzählen',
          suchSeite(() => const UnseenStoriesScreen()),
          'Geist Spuk Erlebnis Erfahrung'),
      _v(
          'unseen/geisterstunde',
          'Geisterstunde',
          'Übernatürliches',
          suchSeite(() => const GhostHourScreen()),
          'Mitternacht Spuk Geschichte'),
      for (final p in bildPaare)
        _v(
            'bild/${p.id}',
            p.titel,
            'Gefälschtes Foto, zwei Fassungen',
            suchSeite(() => const BilderLuegenScreen()),
            '${p.vorher.text} ${p.nachher.text} ${p.loesung} Retusche'),
      for (final g in vorhangGespraeche)
        _v('gespraech/${g.id}', g.titel, 'Gespräch zum Durchspielen',
            suchSeite(() => GespraechScreen(g)), '${g.lage} ${g.merke}'),
      for (final v in verhandlungen)
        _v(
            'verhandlung/${v.id}',
            'Verhandeln: ${v.titel}',
            'Verhandlung zum Üben',
            suchSeite(() => VerhandlungScreen(v)),
            '${v.lage} ${v.taktik} Verhandlung Plan B'),
      for (final z in koerperZeichen)
        _v(
            'koerper/${z.id}',
            z.name,
            'Körpersprache, ${z.gruppe}',
            suchSeite(() => KoerperZeichenScreen(z)),
            '${z.kurz} ${z.kann.join(' ')}'),
      for (final t in tricks.values)
        _v('trick/${t.name}', t.name, 'Trick aus dem Alltag',
            suchSeite(() => const SeeThroughScreen()), t.explain),
      ..._wissenTreffer(),
    ];

List<SuchTreffer> _originale(
        String regal, String unter, List<OriginalEintrag> liste) =>
    [
      for (final e in liste)
        _v(
            '$regal/${e.id}',
            e.titel,
            unter,
            suchSeite(() => OriginalEintragScreen(e,
                extra: regal == 'schrift' ? schriftRaetsel(e.id) : null)),
            '${e.kurz} ${e.belegt} ${e.erzaehlt}'),
    ];

/// The shelves behind "Geheime Schriften" and "Selbst durchschauen".
List<SuchTreffer> _wissenTreffer() => [
      _v(
          'wissen/schriften',
          'Ungelöste Schriften',
          'Geheime Schriften',
          suchSeite(() => const SchriftenScreen()),
          'Rätsel entziffern Voynich unentziffert'),
      _v(
          'wissen/handschriften',
          'Kammer der Handschriften',
          'Geheime Schriften',
          suchSeite(() => const HandschriftenScreen()),
          'Zauberbücher Grimoire Alchemie Himmelskarten'),
      _v(
          'wissen/werkstatt',
          'Geheimschriften-Werkstatt',
          'Geheime Schriften',
          suchSeite(() => const GeheimschriftScreen()),
          'verschlüsseln entschlüsseln Code Chiffre Geheimcode'),
      _v(
          'wissen/handbuecher',
          'Handbücher der Beeinflussung',
          'Selbst durchschauen',
          suchSeite(() => const HandbuecherScreen()),
          'Propaganda PSYOP CIA Manipulation'),
      _v(
          'wissen/apptricks',
          'Tricks in Apps',
          'Selbst durchschauen',
          suchSeite(() => const AppTricksScreen()),
          'Dark Patterns Cookie-Banner Countdown Abo kündigen'),
      _v(
          'wissen/schwelle',
          'Unterschwelliges im Test',
          'Selbst durchschauen',
          suchSeite(() => const SchwellenTestScreen()),
          'subliminal unterschwellige Werbung Vicary Popcorn Wahrnehmung'),
      _v(
          'wissen/gemaelde',
          'Verborgenes in Gemälden',
          'Selbst durchschauen',
          suchSeite(() => const GemaeldeScreen()),
          'Kunst versteckte Zeichen Symbole Maler'),
      _v(
          'wissen/protokolle',
          'Protokolle des Übernatürlichen',
          'Übernatürliches',
          suchSeite(() => const ProtokolleScreen()),
          'Séance Spuk Medium Geisterforscher Originale'),
      _v(
          'wissen/geheimbuende',
          'Geheimbünde von innen',
          'Akten',
          suchSeite(() => const GeheimbundOriginaleScreen()),
          'Illuminaten Rosenkreuzer Rituale Statuten Originale'),
      ..._originale('schrift', 'Ungelöste Schriften', schriften),
      ..._originale('handschrift', 'Kammer der Handschriften', handschriften),
      ..._originale('handbuch', 'Handbücher der Beeinflussung', handbuecher),
      ..._originale('protokoll', 'Protokolle des Übernatürlichen', protokolle),
      ..._originale('bund', 'Geheimbünde von innen', geheimbundOriginale),
      for (final g in geheimschriften)
        _v('chiffre/${g.art.name}', g.titel, 'Geheimschriften-Werkstatt',
            suchSeite(() => WerkbankScreen(g)), '${g.kurz} ${g.geschichte}'),
      for (final t in appTricks)
        _v('apptrick/${t.id}', t.titel, 'Tricks in Apps',
            suchSeite(() => AppTrickScreen(t)), '${t.auftrag} ${t.trick}'),
      for (final g in gemaelde)
        // The finds stay out: the search must not give the answer away.
        _v('gemaelde/${g.id}', g.titel, 'Verborgenes in Gemälden',
            suchSeite(() => GemaeldeSuche(g)), '${g.maler} ${g.ort}'),
    ];
