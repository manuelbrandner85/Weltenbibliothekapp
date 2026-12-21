// The two doors on the start page of Vorhang and the shelves behind them, the
// protocols for the supernatural and the file page with the secret societies.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/akten_katalog.dart';
import '../../../data/akten/elitentreffen.dart';
import '../../../data/akten/geheimbuende.dart';
import '../../../data/akten/massenlenkung.dart';
import '../../../data/erklaert/netzwerke.dart';
import '../../../data/unseen_archive.dart';
import '../../../data/vorhang_wissen/geheimbund_originale.dart';
import '../../../data/vorhang_wissen/handbuecher.dart';
import '../../../data/vorhang_wissen/handschriften.dart';
import '../../../data/vorhang_wissen/protokolle.dart';
import '../../../data/vorhang_wissen/schriften.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_modul_intro.dart';
import '../../../widgets/wb/wb_photo_tile.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../shared/akten/akten_screen.dart';
import '../../shared/erklaert/erklaert_screen.dart';
import '../botschaften/botschaften_screen.dart';
import '../botschaften/cia_papier_screen.dart';
import '../see_through_screen.dart';
import '../vorhang_map_tab.dart';
import '../unseen/unseen_archive_screen.dart';
import '../versuche_screen.dart';
import 'app_tricks_screen.dart';
import 'gemaelde_screen.dart';
import 'geheimschrift_screen.dart';
import 'original_regal.dart';
import 'schrift_raetsel.dart';
import 'schwellen_screen.dart';

const _bilder = 'wissen_vorhang';

class GeheimeSchriftenScreen extends StatelessWidget {
  const GeheimeSchriftenScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Geheime Schriften',
        children: [
          const Text(
              'Bücher, die niemand lesen kann, und Zeichen, die nur Eingeweihte '
              'verstehen sollten. Hier blätterst du in den Originalen.',
              style: wissenText),
          const SizedBox(height: 8),
          WissenZeile(
            bild: '$_bilder/voynich.webp',
            titel: 'Ungelöste Schriften',
            kurz: 'Voynich, Rongorongo, Kryptos und andere zum Mitknobeln',
            onTap: () => wissenSeite(context, const SchriftenScreen()),
          ),
          WissenZeile(
            bild: '$_bilder/splendor.webp',
            titel: 'Kammer der Handschriften',
            kurz: 'Zauberbücher, Alchemie und Himmelskarten, Seite für Seite',
            onTap: () => wissenSeite(context, const HandschriftenScreen()),
          ),
          WissenZeile(
            bild: '$_bilder/enigma.webp',
            titel: 'Geheimschriften-Werkstatt',
            kurz: 'Selbst verschlüsseln, knacken und an Freunde schicken',
            onTap: () => wissenSeite(context, const GeheimschriftScreen()),
          ),
        ],
      );
}

class SelbstDurchschauenScreen extends StatelessWidget {
  const SelbstDurchschauenScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Selbst durchschauen',
        children: [
          const Text(
              'Wie wird gelenkt, versteckt und verführt? Probiere es an dir '
              'selbst aus.',
              style: wissenText),
          const SizedBox(height: 8),
          WissenZeile(
            bild: '$_bilder/gemaelde_gesandte.webp',
            titel: 'Verborgenes in Gemälden',
            kurz: 'Suche die versteckten Zeichen in berühmten Bildern',
            onTap: () => wissenSeite(context, const GemaeldeScreen()),
          ),
          WissenZeile(
            bild: wbToolPhoto('materie_manipulation'),
            titel: 'Tricks in Apps',
            kurz: 'Fünf nachgebaute Maschen zum Ausprobieren',
            onTap: () => wissenSeite(context, const AppTricksScreen()),
          ),
          WissenZeile(
            bild: wbToolPhoto('vorhang_detektor'),
            titel: 'Unterschwelliges im Test',
            kurz: 'Was bekommst du mit, ohne es zu merken?',
            onTap: () => wissenSeite(context, const SchwellenTestScreen()),
          ),
          WissenZeile(
            bild: '$_bilder/sabotage.webp',
            titel: 'Handbücher der Beeinflussung',
            kurz: 'Echte Anleitungen von Militär und Geheimdienst, erklärt',
            onTap: () => wissenSeite(context, const HandbuecherScreen()),
          ),
        ],
      );
}

class SchriftenScreen extends StatelessWidget {
  const SchriftenScreen({super.key});

  @override
  Widget build(BuildContext context) => OriginalRegalScreen(
        titel: 'Ungelöste Schriften',
        einleitung: 'An diesen Texten sind Generationen gescheitert. Einige '
            'sind bis heute stumm, andere wurden erst nach Jahrhunderten '
            'gelesen. Sieh dir die echten Zeichen an und versuche es selbst.',
        eintraege: schriften,
        extra: schriftRaetsel,
        verweise: [
          WissenVerweis(
            icon: Icons.edit_note,
            titel: 'Geheimschriften-Werkstatt',
            kurz: 'Buchstaben zählen und alte Verfahren ausprobieren',
            ziel: () => const GeheimschriftScreen(),
          ),
        ],
      );
}

class HandschriftenScreen extends StatelessWidget {
  const HandschriftenScreen({super.key});

  @override
  Widget build(BuildContext context) => OriginalRegalScreen(
        titel: 'Kammer der Handschriften',
        einleitung: 'Früher lagen diese Werke hinter verschlossenen Türen. '
            'Heute zeigen Bibliotheken ihre Scans frei. Du blätterst im '
            'Original, mit kurzen Erklärungen zu einzelnen Seiten. Die '
            'Zauberformeln sind Zeugnisse ihrer Zeit, keine Anleitungen.',
        eintraege: handschriften,
      );
}

class HandbuecherScreen extends StatelessWidget {
  const HandbuecherScreen({super.key});

  @override
  Widget build(BuildContext context) => OriginalRegalScreen(
        titel: 'Handbücher der Beeinflussung',
        einleitung: 'So haben Militär, Geheimdienst und Werbung es selbst '
            'aufgeschrieben. Wer die Tricks kennt, fällt schwerer darauf '
            'herein. Zu jedem Werk steht, woran du sie heute erkennst.',
        eintraege: handbuecher,
        verweise: [
          WissenVerweis(
            icon: Icons.article_outlined,
            titel: massenlenkungBereich.titel,
            kurz: massenlenkungBereich.kurz,
            ziel: () => const AktenBereichScreen(
                world: WBWorld.vorhang, bereich: massenlenkungBereich),
          ),
          WissenVerweis(
            icon: Icons.folder_open,
            titel: 'Das CIA-Papier zum Gateway-Verfahren',
            kurz: 'Originalseiten zum Blättern',
            ziel: () => const CiaPapierScreen(),
          ),
          WissenVerweis(
            icon: Icons.forum_outlined,
            titel: 'Durchschaut?',
            kurz: 'Tricks im Alltag erkennen und gut antworten',
            ziel: () => const SeeThroughScreen(),
          ),
          WissenVerweis(
            icon: Icons.psychology,
            titel: 'Versuche',
            kurz: 'Gehorsam und Gruppendruck am eigenen Beispiel',
            ziel: () => const VersucheScreen(),
          ),
        ],
      );
}

class ProtokolleScreen extends StatelessWidget {
  const ProtokolleScreen({super.key});

  @override
  Widget build(BuildContext context) => OriginalRegalScreen(
        titel: 'Protokolle des Übernatürlichen',
        einleitung: 'Forscher und Augenzeugen haben aufgeschrieben, was '
            'sie in Spukhäusern und Séancen erlebten. Hier liest du die '
            'Originale und erfährst, was man später herausfand.',
        eintraege: protokolle,
        verweise: [
          WissenVerweis(
            icon: Icons.menu_book_rounded,
            titel: 'Bücher alter Forscher',
            kurz: 'Weitere Werke im Original',
            ziel: () => const ArchiveItemsScreen(
                title: 'Bücher alter Forscher', items: archiveBooks),
          ),
        ],
      );
}

class GeheimbundOriginaleScreen extends StatelessWidget {
  const GeheimbundOriginaleScreen({super.key});

  @override
  Widget build(BuildContext context) => OriginalRegalScreen(
        titel: 'Geheimbünde von innen',
        einleitung: 'Keine Gerüchte, sondern die eigenen Regeln, Rituale und '
            'Briefe der Bünde. Vieles davon war nie für Fremde gedacht.',
        eintraege: geheimbundOriginale,
        verweise: [
          WissenVerweis(
            icon: Icons.article_outlined,
            titel: geheimbuendeBereich.titel,
            kurz: geheimbuendeBereich.kurz,
            ziel: () => const AktenBereichScreen(
                world: WBWorld.vorhang, bereich: geheimbuendeBereich),
          ),
          WissenVerweis(
            icon: Icons.movie_filter,
            titel: 'Versteckte Botschaften',
            kurz: 'Filme, Logen und Propaganda',
            ziel: () => const BotschaftenScreen(),
          ),
        ],
      );
}

/// Files of Vorhang with the originals of the secret societies.
class VorhangAktenScreen extends StatelessWidget {
  const VorhangAktenScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Akten',
        children: [
          for (final b in aktenVorhang) ...[
            WBPhotoRow(
              photo: b.foto,
              icon: Icons.article_outlined,
              label: b.titel,
              sub: b.kurz,
              onTap: () => wissenSeite(context,
                  AktenBereichScreen(world: WBWorld.vorhang, bereich: b)),
            ),
            if (b.id == elitentreffenBereich.id) ...[
              WBPhotoRow(
                photo: wbToolPhoto('vorhang_netzwerke'),
                icon: Icons.hub_outlined,
                label: 'Machtkarte',
                sub: 'Denkfabriken, Banken, Medien und ihre Verbindungen',
                onTap: () {
                  wissenSeite(context, const MachtkarteScreen());
                  WbModulIntro.show(context, 'vorhang:machtkarte');
                },
              ),
              WBPhotoRow(
                photo: wbToolPhoto('materie_power_network'),
                icon: Icons.groups,
                label: netzwerkeBereich.titel,
                sub: netzwerkeBereich.kurz,
                onTap: () {
                  wissenSeite(
                      context,
                      const ErklaertBereichScreen(
                          world: WBWorld.vorhang, bereich: netzwerkeBereich));
                  WbModulIntro.show(context, 'vorhang:netzwerke_der_macht');
                },
              ),
            ],
            if (b.id == geheimbuendeBereich.id)
              WBPhotoRow(
                photo: wbToolPhoto('vorhang_lobby'),
                icon: Icons.menu_book_rounded,
                label: 'Geheimbünde von innen',
                sub: 'Ihre eigenen Regeln und Rituale im Original',
                onTap: () =>
                    wissenSeite(context, const GeheimbundOriginaleScreen()),
              ),
          ],
        ],
      );
}
