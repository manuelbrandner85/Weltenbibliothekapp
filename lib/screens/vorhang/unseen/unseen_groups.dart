// The groups of "Übernatürliches". Every way stands here exactly once, so the
// start page shows it directly under a simple heading (one tap to the way, a
// second one to a single entry). test/unseen_groups_test.dart guards that
// nothing is lost or doubled.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/akten_katalog.dart';
import '../../../data/akten/akten_modell.dart';
import '../../../data/unseen.dart';
import '../../../data/unseen_archive.dart';
import '../../../data/vorhang/raetsel.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/karten/karten_ort_seite.dart';
import '../../energie/verborgene_lehren/nahtod_screen.dart';
import '../../materie/ufo_sightings_screen.dart';
import '../../shared/akten/akten_screen.dart';
import 'unseen_archive_screen.dart';
import 'unseen_checker_screen.dart';
import 'unseen_people_screen.dart';
import 'unseen_screen.dart';
import 'unseen_world_screen.dart';
import '../wissen/wissen_seiten.dart';

/// One way: a row with a photo, or with a quiet icon when there is none.
class UnseenWeg {
  const UnseenWeg({
    this.foto,
    this.thema,
    required this.icon,
    required this.label,
    required this.sub,
    required this.oeffnen,
  });

  final String? foto;

  /// Set for a dossier: the row then shows its own picture.
  final AktenThema? thema;
  final IconData icon;
  final String label;
  final String sub;
  final void Function(BuildContext context) oeffnen;
}

class UnseenGruppe {
  const UnseenGruppe(this.titel, this.satz, this.wege);

  final String titel;

  /// One quiet sentence below the heading.
  final String satz;
  final List<UnseenWeg> wege;
}

/// Cases that have their page on the map of Materie: name, title, line.
const _materieFaelle = [
  (
    'Roswell UFO Crash - New Mexico',
    'Roswell',
    'Der bekannteste Fall steht in der Welt Materie',
  ),
  (
    'Betty & Barney Hill UFO-Entführung - New Hampshire',
    'Betty und Barney Hill',
    'Zwei verlorene Stunden, ebenfalls in Materie',
  ),
  (
    'Area 51 Gründung - Nevada',
    'Area 51',
    'Das geheime Gelände in der Wüste, ebenfalls in Materie',
  ),
];

List<UnseenGruppe> unseenGruppen() {
  UnseenWeg seite(IconData icon, String label, String sub, Widget screen,
          {String? foto}) =>
      UnseenWeg(
        foto: foto,
        icon: icon,
        label: label,
        sub: sub,
        oeffnen: (context) => Navigator.push<void>(
          context,
          MaterialPageRoute(builder: (_) => screen),
        ),
      );
  // Photo below assets/ghosts.
  UnseenWeg way(String photo, IconData icon, String label, String sub,
          Widget screen) =>
      seite(icon, label, sub, screen, foto: 'assets/ghosts/$photo.webp');
  UnseenWeg list(String photo, IconData icon, String label, String sub,
          List<UnseenEntry> entries,
          {Map<String, List<String>> arten = const {}}) =>
      way(photo, icon, label, sub,
          UnseenListScreen(title: label, entries: entries, arten: arten));
  List<UnseenWeg> akte(String id) => [
        if (aktenThema(id) case final AktenThema t)
          UnseenWeg(
            thema: t,
            icon: Icons.article_outlined,
            label: t.titel,
            sub: t.kurz,
            oeffnen: (context) => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    AktenThemaScreen(world: WBWorld.vorhang, thema: t),
              ),
            ),
          ),
      ];
  final fabelwesen = aktenUebernatuerlich.first;

  return [
    UnseenGruppe('Wesen und Geister', 'Wer soll da umgehen?', [
      list('yurei', Icons.public, 'Lexikon der Wesen',
          '${unseenBeings.length} Wesen aus aller Welt', unseenBeings,
          arten: unseenArten),
      seite(
          Icons.article_outlined,
          'Fabelwesen',
          'Meerjungfrau, Drache, Einhorn und ihre Funde',
          AktenBereichScreen(world: WBWorld.vorhang, bereich: fabelwesen),
          foto: fabelwesen.foto),
      way('banshee', Icons.hub, 'Wesen im Vergleich',
          'Ferne Völker, dieselbe Gestalt', const SameBeingsScreen()),
    ]),
    UnseenGruppe('Orte und Sagen', 'Wo soll es geschehen sein?', [
      list('weissefrau', Icons.place, 'Spukorte',
          '${unseenPlaces.length} Orte mit Geschichte', unseenPlaces),
      way('wildejagd', Icons.map, 'Sagen aus deiner Gegend',
          'Mit Karte und Entfernung', const LegendsScreen()),
      way(
          'llorona',
          Icons.public,
          'Weltkarte',
          'Spukorte, Sagen und Rätsel auf einer Karte',
          const HauntedWorldScreen()),
    ]),
    UnseenGruppe('Rätsel und Fälle', 'Was bis heute Fragen offen lässt.', [
      list('poltergeist', Icons.history_edu, 'Berühmte Fälle',
          'Was geschah und welche Versionen es gibt', unseenCases,
          arten: unseenFallArten),
      for (final b in raetselBereiche)
        // The sightings belong to Materie, from here a way leads there.
        seite(
            Icons.article_outlined,
            b.titel,
            b.id == raetselUfo.id ? '${b.kurz}, in Materie' : b.kurz,
            AktenBereichScreen(
                world:
                    b.id == raetselUfo.id ? WBWorld.materie : WBWorld.vorhang,
                bereich: b),
            foto: b.foto),
      for (final (name, label, sub) in _materieFaelle)
        UnseenWeg(
          icon: Icons.location_on,
          label: label,
          sub: sub,
          oeffnen: (context) => kartenOrtOeffnen(context, 'materie', name),
        ),
      ...akte('bewusstsein_mandela'),
    ]),
    UnseenGruppe('Tod und Bewusstsein', 'Ist da mehr als der Körper?', [
      list('irrlicht', Icons.nights_stay, 'Nahtod',
          'Berichte und große Studien', unseenNearDeath),
      way(
          'irrlicht',
          Icons.auto_stories,
          'Nahtod-Archiv',
          'Alte Berichte von Platon bis zu den Kliniken von heute',
          const NahtodArchivScreen()),
      seite(
          Icons.article,
          'Neue Nahtod-Studien',
          'Frisch aus der Datenbank der Forscher',
          const NearDeathStudiesScreen()),
      list('lemuren', Icons.explore, 'Sind wir mehr?',
          'Energie des Menschen und starke Hinweise', unseenMore),
      seite(
          Icons.sensors,
          'Aura und Kirlian',
          'Fotos mit Hochspannung',
          ArchivePicturesScreen(
            title: 'Aura und Kirlian',
            pictures: archivePictures.where((p) => p.kirlian).toList(),
          )),
      ...akte('bewusstsein_tonband'),
      ...akte('bewusstsein_radiaesthesie'),
    ]),
    UnseenGruppe('Echte Aufnahmen und Akten', archivHinweis, archivWege()),
    UnseenGruppe('Selbst erlebt', 'Prüfen, messen und mit anderen reden.', [
      way(
          'kopfloser',
          Icons.help_outline,
          'Spuk-Prüfer',
          'Etwas erlebt? Mögliche Ursachen finden',
          const UnseenCheckerScreen()),
      seite(
          Icons.radar,
          'Etwas am Himmel gesehen?',
          'Melden und mit Flugzeugen und Feuerbällen vergleichen',
          const UfoSightingsScreen(),
          foto: 'assets/images/tools/materie_fluege.webp'),
      way('blackdog', Icons.sensors, 'Magnetfeld messen',
          'Mit dem Sensor im Handy', const MagnetScreen()),
      way('rusalka', Icons.brightness_3, 'Energie der Erde heute',
          'Magnetfeld, Mond und Tagebuch', const EarthTodayScreen()),
      way('greyfriar', Icons.forum, 'Frag das Archiv',
          'Antworten nur aus dieser Sammlung', const AskArchiveScreen()),
      way('zashiki', Icons.forum, 'Eigene Erlebnisse',
          'Erzählen, auch ohne Namen', const UnseenStoriesScreen()),
      way('klabautermann', Icons.nights_stay, 'Geisterstunde',
          'Jeden Freitag um 22 Uhr live', const GhostHourScreen()),
      list('domovoi', Icons.shield, 'Schutz und Ruhe',
          'Bräuche und Hilfe bei Angst in der Nacht', unseenCalm),
    ]),
  ];
}

const archivHinweis = 'Hier ist nichts nachgestellt. Bei jedem Stück steht, '
    'woher es kommt und was man darüber weiß.';

/// Pictures, films, sounds, files and books in the original.
List<UnseenWeg> archivWege() {
  UnseenWeg w(IconData icon, String label, String sub, Widget screen) =>
      UnseenWeg(
        icon: icon,
        label: label,
        sub: sub,
        oeffnen: (context) => Navigator.push<void>(
          context,
          MaterialPageRoute(builder: (_) => screen),
        ),
      );
  final photos = archivePictures.where((p) => !p.kirlian).toList();
  return [
    w(
      Icons.photo_library,
      'Alte Aufnahmen',
      '${photos.length} echte Fotos und Bilder seit 1852',
      ArchivePicturesScreen(title: 'Alte Aufnahmen', pictures: photos),
    ),
    w(
      Icons.fact_check,
      'Echt oder gefälscht?',
      'Schau hin und entscheide, dann kommt die Lösung',
      const ArchiveQuizScreen(),
    ),
    w(
      Icons.movie,
      'Filme',
      'Zeugen, Vorträge und frühe Gruselfilme',
      const ArchiveItemsScreen(title: 'Filme', items: archiveFilms),
    ),
    w(
      Icons.graphic_eq,
      'Rätselhafte Töne',
      'Klänge, die Menschen erschreckt haben',
      const ArchiveSoundsScreen(),
    ),
    w(
      Icons.headphones,
      'Gruselgeschichten hören',
      'Auf Deutsch, von Menschen vorgelesen',
      const ArchiveItemsScreen(
        title: 'Gruselgeschichten hören',
        items: archiveAudiobooks,
      ),
    ),
    w(
      Icons.folder_open,
      'Geheimakten',
      '${archiveFiles.length} freigegebene US-Akten, Seite für Seite',
      const ArchiveItemsScreen(title: 'Geheimakten', items: archiveFiles),
    ),
    w(
      Icons.history_edu,
      'Protokolle des Übernatürlichen',
      'Séancen und Spukhäuser, Seite für Seite',
      const ProtokolleScreen(),
    ),
    w(
      Icons.menu_book,
      'Bücher alter Forscher',
      'Im Original, mit kurzer Erklärung',
      const ArchiveItemsScreen(
        title: 'Bücher alter Forscher',
        items: archiveBooks,
      ),
    ),
  ];
}
