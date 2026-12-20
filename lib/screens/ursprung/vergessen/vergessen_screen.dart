// The two doors of the world Ursprung: "Vergessenes Wissen" and
// "Versunkene Zeiten".

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/hidden_facts.dart';
import '../../../data/ursprung/vergessen/raetsel_geraete.dart';
import '../../../data/ursprung/vergessen/verbotene_buecher.dart';
import '../../../data/ursprung/vergessen/verlorene_bibliotheken.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart';
import 'entdeckung_screen.dart';
import 'fund_screen.dart';
import 'fund_teile.dart';
import 'kuesten_screen.dart';
import 'sprachen_screen.dart';
import 'tafel_screen.dart';
import 'urhimmel_screen.dart';

void _geh(BuildContext context, Widget seite) => Navigator.push<void>(
    context, MaterialPageRoute(builder: (_) => seite));

class VergessenesWissenScreen extends StatelessWidget {
  const VergessenesWissenScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: 'Vergessenes Wissen',
        children: [
          BildZeile(
            bild: 'vergessen/t_galilei.webp',
            titel: 'Verbotene Bücher',
            kurz: 'Was verboten und verbrannt wurde, direkt zum Lesen',
            onTap: () => _geh(context, const VerboteneBuecherScreen()),
          ),
          BildZeile(
            bild: 'vergessen/maya_dresden9.webp',
            titel: 'Verlorene Bibliotheken',
            kurz: 'Was verbrannte und was gerettet wurde',
            onTap: () => _geh(context, const VerloreneBibliothekenScreen()),
          ),
          BildZeile(
            bild: 'vergessen/tafel_urnammu.webp',
            titel: 'Keilschrift selbst lesen',
            kurz: 'Sieben echte Tafeln, Wort für Wort',
            onTap: () => _geh(context, const TafelListeScreen()),
          ),
          BildZeile(
            bild: 'vergessen/antikythera_a_vorn.webp',
            titel: 'Rätselhafte Geräte',
            kurz: 'Antikythera, Bagdad-Batterie, Dodekaeder',
            onTap: () => _geh(context, const RaetselGeraeteScreen()),
          ),
          BildZeile(
            bild: 'vergessen/fanny.webp',
            titel: 'Sterbende Sprachen',
            kurz: 'Hör Stimmen, die es bald nicht mehr gibt',
            onTap: () => _geh(context, const SterbendeSprachenScreen()),
          ),
          BildZeile(
            bild: 'vergessen/t_wegener.webp',
            titel: 'Verworfene Entdeckungen',
            kurz: 'Verlacht und wahr, oder gefeiert und falsch? Rate selbst.',
            onTap: () => _geh(context, const EntdeckungRatenScreen()),
          ),
        ],
      );
}

class VersunkeneZeitenScreen extends StatelessWidget {
  const VersunkeneZeitenScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: 'Versunkene Zeiten',
        children: [
          BildZeile(
            bild: 'versunken/dogger_10.webp',
            titel: 'Versunkene Orte',
            kurz: 'Schieb die Küste durch 20.000 Jahre',
            onTap: () => _geh(context, const VersunkeneOrteScreen()),
          ),
          BildZeile(
            bild: 'vergessen/timbuktu_sterne.webp',
            titel: 'Himmelswissen der Alten',
            kurz: 'Der Sternenhimmel bis 10.000 v. Chr.',
            onTap: () => _geh(context, const UrhimmelScreen()),
          ),
        ],
      );
}

class VerboteneBuecherScreen extends StatelessWidget {
  const VerboteneBuecherScreen({super.key});

  @override
  Widget build(BuildContext context) => FundListeScreen(
        titel: 'Verbotene Bücher',
        einleitung: 'Kirchen, Könige und Diktaturen haben diese Bücher '
            'verboten oder verbrannt. Hier kannst du sie lesen.',
        funde: verboteneBuecher,
      );
}

class VerloreneBibliothekenScreen extends StatelessWidget {
  const VerloreneBibliothekenScreen({super.key});

  @override
  Widget build(BuildContext context) => FundListeScreen(
        titel: 'Verlorene Bibliotheken',
        einleitung: 'Was verloren ging, was gerettet wurde, und die '
            'geretteten Stücke zum Blättern.',
        funde: verloreneBibliotheken,
      );
}

class RaetselGeraeteScreen extends StatelessWidget {
  const RaetselGeraeteScreen({super.key});

  @override
  Widget build(BuildContext context) => FundListeScreen(
        titel: 'Rätselhafte Geräte',
        einleitung: 'Zu jedem Fund alle Erklärungen, und was für und gegen '
            'sie spricht.',
        funde: raetselGeraete,
        fuss: [
          for (final f in fakten.where((f) => f.id == 'phaistos'))
            BildZeile(
              bild: f.bild?.datei ?? '',
              titel: f.titel,
              kurz: 'Steht schon unter „Schon gewusst?“',
              onTap: () => _geh(
                context,
                WBSubPage(
                  world: WBWorld.ursprung,
                  title: f.titel,
                  children: [
                    if (f.bild case final bild?)
                      AktenBildKarte(WBWorld.ursprung, bild),
                    Text(f.text, style: fundText),
                    QuelleLink(f.quelle.name, f.quelle.url),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          const Text(
              'Drehen lässt sich das Getriebe von Antikythera. Für die '
              'anderen Funde gibt es keinen freien Scan in 3D. Dort siehst du '
              'echte Fotos, und wo es geht von mehreren Seiten.',
              style: fundLeise),
        ],
      );
}
