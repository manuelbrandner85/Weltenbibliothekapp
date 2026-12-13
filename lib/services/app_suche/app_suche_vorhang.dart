// Search entries of the world Vorhang that live inside its interactive pages:
// experiments, conversations, signs of the body, doctored photos and tricks.

import '../../data/everyday_tricks.dart';
import '../../data/vorhang/bilder_luegen.dart';
import '../../data/vorhang/gespraeche.dart';
import '../../data/vorhang/koerpersprache.dart';
import '../../data/vorhang/verhandlungen.dart';
import '../../data/vorhang/versuche.dart';
import '../../screens/vorhang/bilder_luegen_screen.dart';
import '../../screens/vorhang/botschaften/cia_papier_screen.dart';
import '../../screens/vorhang/gespraech_screen.dart';
import '../../screens/vorhang/see_through_screen.dart';
import '../../screens/vorhang/tools/koerpersprache_decoder_screen.dart';
import '../../screens/vorhang/unseen/unseen_people_screen.dart';
import '../../screens/vorhang/verhandlung_screen.dart';
import '../../screens/vorhang/versuche_screen.dart';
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
    ];
