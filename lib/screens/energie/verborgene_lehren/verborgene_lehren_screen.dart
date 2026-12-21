// The door "Verborgene Lehren" in the world Energie.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/energie_wege.dart';
import '../../../data/verborgene_lehren/bilder.dart';
import '../../shared/akten/akten_screen.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../shared/erklaert/erklaert_screen.dart' show BildZeile;
import '../../ursprung/tools/rv_trainer_screen.dart';
import 'geheimlehren_screen.dart';
import 'lehr_bausteine.dart';
import 'meister_screen.dart';
import 'mysterien_screen.dart';
import 'traumwissen_screen.dart';

class VerborgeneLehrenScreen extends StatelessWidget {
  const VerborgeneLehrenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void go(Widget page) =>
        Navigator.push<void>(context, MaterialPageRoute(builder: (_) => page));
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Verborgene Lehren',
      children: [
        const Text(
          'Schriften, die lange geheim, verboten oder vergessen waren. Du '
          'liest sie hier im alten Druck.',
          style: lehrText,
        ),
        const SizedBox(height: 8),
        BildZeile(
          titel: 'Geheimlehren im Original',
          unter: 'Mystiker, Sufis und Hermes, Zeile für Zeile erklärt',
          bild: bildBuchHermes.datei,
          onTap: () => go(const GeheimlehrenScreen()),
        ),
        BildZeile(
          titel: 'Mysterienschulen',
          unter: 'Eleusis, Mithras und Isis Schritt für Schritt',
          bild: bildIsisTempel.datei,
          onTap: () => go(const MysterienScreen()),
        ),
        BildZeile(
          titel: 'Selbstversuch nach Geheimakte',
          unter: 'Fernwahrnehmung blind testen, in der Welt Ursprung',
          bild: 'verborgen/ziele/z01.webp',
          onTap: () => go(const RvTrainerScreen()),
        ),
        BildZeile(
          titel: 'Traumwissen der Völker',
          unter: 'Was alte Traumbücher zu deinem Traum sagen',
          bild: bildTraumArabisch.datei,
          onTap: () => go(const TraumwissenScreen()),
        ),
        BildZeile(
          titel: 'Vergessene Meister',
          unter: 'Mystikerinnen und Mystiker in eigenen Worten',
          bild: bildMeisterHalladsch.datei,
          onTap: () => go(const MeisterListeScreen()),
        ),
        BildZeile(
          titel: energieWegeBereich.titel,
          unter: energieWegeBereich.kurz,
          bild: energieWegeBereich.themen.first.titelbild?.datei ?? '',
          onTap: () => go(const AktenBereichScreen(
              world: WBWorld.energie, bereich: energieWegeBereich)),
        ),
      ],
    );
  }
}
