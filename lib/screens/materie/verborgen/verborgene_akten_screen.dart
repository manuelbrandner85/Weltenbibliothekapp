// Files one normally does not get to see: before and after, opening days,
// requests, families, inventions, recordings, places, people.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/verborgen/akten_offen.dart';
import '../../../data/verborgen/familie.dart';
import '../../../data/verborgen/forscher.dart';
import '../../../data/verborgen/patente.dart';
import '../../../data/verborgen/tonbaender.dart';
import '../../../data/verborgen/zahlensender.dart';
import '../../../services/original_werk.dart';
import '../../../widgets/cinematic/wb_remote_asset.dart';
import '../../../widgets/verborgen/schieber_vergleich.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_photo_tile.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/original/original_leser_screen.dart';
import 'antrag_screen.dart';
import 'fall_screen.dart';
import 'orte_oben_screen.dart';
import 'sperrfrist_screen.dart';

class VerborgeneAktenScreen extends StatelessWidget {
  const VerborgeneAktenScreen({super.key});

  @override
  Widget build(BuildContext context) => WBWayList(
        world: WBWorld.materie,
        title: 'Verborgene Akten',
        ways: (context) => [
          WBWay(
            photo: wbToolPhoto('materie_versionen'),
            icon: Icons.compare_rounded,
            label: 'Unter der Schwärzung',
            sub: 'Dieselbe Seite, erst schwarz, dann offen',
            onTap: () => verborgenGeh(context, const SchwaerzungScreen()),
          ),
          WBWay(
            photo: wbToolPhoto('materie_krypto'),
            icon: Icons.event_outlined,
            label: 'Die Sperre läuft ab',
            sub: 'Wann welche Akten öffnen, mit Erinnerung',
            onTap: () => verborgenGeh(context, const SperrfristScreen()),
          ),
          WBWay(
            photo: wbToolPhoto('vorhang_leaks'),
            icon: Icons.send_rounded,
            label: 'Akten freibekommen',
            sub: 'Antrag an eine Behörde, fertig vorbereitet',
            onTap: () => verborgenGeh(context, const AntragScreen()),
          ),
          WBWay(
            photo: wbToolPhoto('materie_faelle'),
            icon: Icons.family_restroom,
            label: 'Deine Familie in den Akten',
            sub: 'Stasi, Bundesarchiv, Arolsen, Kirchenbücher',
            onTap: () => verborgenGeh(context, const FamilieScreen()),
          ),
          WBWay(
            photo: wbToolPhoto('materie_programme'),
            icon: Icons.lightbulb_outline_rounded,
            label: 'Geheime Erfindungen',
            sub: 'Patente, die jahrzehntelang niemand sehen durfte',
            onTap: () => verborgenGeh(context, const ErfindungenScreen()),
          ),
          WBWay(
            photo: wbToolPhoto('materie_geo'),
            icon: Icons.satellite,
            label: 'Geheime Orte von oben',
            sub: 'Luftbild früher und heute übereinander',
            onTap: () => verborgenGeh(context, const OrteObenScreen()),
          ),
          WBWay(
            photo: wbToolPhoto('materie_ausfaelle'),
            icon: Icons.headphones,
            label: 'Zahlensender',
            sub: 'Stimmen, die nur Zahlen vorlesen',
            onTap: () => verborgenGeh(context, const ZahlensenderScreen()),
          ),
          WBWay(
            photo: wbToolPhoto('materie_schreibtisch'),
            icon: Icons.mic_none_rounded,
            label: 'Die Tonbänder',
            sub: 'Nixon, Kennedy und Apollo im Original',
            onTap: () => verborgenGeh(context, const TonbaenderScreen()),
          ),
          WBWay(
            photo: wbToolPhoto('materie_spurensuche'),
            icon: Icons.person_search_rounded,
            label: 'Verschwundene Forscher',
            sub: 'Diesel, Majorana, Le Prince und andere',
            onTap: () => verborgenGeh(context, const VerschwundeneScreen()),
          ),
        ],
      );
}

class ErfindungenScreen extends StatelessWidget {
  const ErfindungenScreen({super.key});

  @override
  Widget build(BuildContext context) => const VerborgenListeScreen(
        titel: 'Geheime Erfindungen',
        einleitung: 'Diese Patente wurden angemeldet und blieben unter '
            'Verschluss. Die Zeichnungen öffnen sich direkt.',
        faelle: geheimeErfindungen,
      );
}

class ZahlensenderScreen extends StatelessWidget {
  const ZahlensenderScreen({super.key});

  @override
  Widget build(BuildContext context) => const VerborgenListeScreen(
        titel: 'Zahlensender',
        einleitung: 'Auf Kurzwelle lesen Stimmen endlose Zahlen vor. Kein '
            'Sender stellt sich vor. Gerichte haben gezeigt, an wen sich '
            'einige richten.',
        faelle: zahlensender,
        mehr: [conetProjekt],
      );
}

class TonbaenderScreen extends StatelessWidget {
  const TonbaenderScreen({super.key});

  @override
  Widget build(BuildContext context) => const VerborgenListeScreen(
        titel: 'Die Tonbänder',
        einleitung: 'Aufnahmen, die nie für uns gedacht waren. Übersetzt ist '
            'nur, was in einer geprüften Abschrift steht.',
        faelle: tonbaender,
      );
}

class VerschwundeneScreen extends StatelessWidget {
  const VerschwundeneScreen({super.key});

  @override
  Widget build(BuildContext context) => const VerborgenListeScreen(
        titel: 'Verschwundene Forscher',
        einleitung: 'Erfinder und Gelehrte, die eines Tages einfach weg '
            'waren, mit Briefen, Suchanzeigen und Akten.',
        faelle: verschwundene,
      );
}

class FamilieScreen extends StatelessWidget {
  const FamilieScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.materie,
        title: 'Deine Familie in den Akten',
        children: [
          const Text('Jede Zeile öffnet die Suche oder den Antrag des Archivs.',
              style: verborgenText),
          const SizedBox(height: 8),
          for (final z in familieZiele) VerborgenZielZeile(z),
        ],
      );
}

class SchwaerzungScreen extends StatelessWidget {
  const SchwaerzungScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.materie,
        title: 'Unter der Schwärzung',
        children: [
          const Text(
              'Behörden geben manche Seite zweimal frei. Wer beide Fassungen '
              'übereinanderlegt, sieht, was verborgen werden sollte.',
              style: verborgenText),
          const SizedBox(height: 8),
          for (final p in schwaerzungsPaare)
            VerborgenZeile(
              titel: p.titel,
              satz: p.behoerde,
              onTap: () => verborgenGeh(context, SchwaerzungsPaarScreen(p)),
            ),
        ],
      );
}

class SchwaerzungsPaarScreen extends StatelessWidget {
  const SchwaerzungsPaarScreen(this.paar, {super.key});
  final SchwaerzungsPaar paar;

  static Widget _seite(String datei) => Image.network(
        '${WBRemoteAsset.pagesBase}/$datei',
        fit: BoxFit.fill,
        excludeFromSemantics: true,
        errorBuilder: (_, __, ___) => const ColoredBox(
          color: Color(0xFF15161A),
          child: Center(
            child: Icon(Icons.image_outlined, color: Colors.white38, size: 19),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.materie,
        title: paar.titel,
        children: [
          Text(paar.behoerde, style: verborgenSub),
          const SizedBox(height: 6),
          Text(paar.worum, style: verborgenText),
          const SizedBox(height: 14),
          SchieberVergleich(
            oben: _seite(paar.alt),
            unten: _seite(paar.neu),
            links: paar.altText,
            rechts: paar.neuText,
            verhaeltnis: paar.breite / paar.hoehe,
            beschreibung: 'Dieselbe Seite in zwei Fassungen: links '
                '${paar.altText}, rechts ${paar.neuText}.',
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => oeffneOriginal(
                context,
                WBWorld.materie,
                OriginalWerk(
                  titel: paar.titel,
                  herkunft: paar.quelle.name,
                  url: paar.quelle.url,
                  seiten: [
                    OriginalSeite('${WBRemoteAsset.pagesBase}/${paar.alt}',
                        label: paar.altText),
                    OriginalSeite('${WBRemoteAsset.pagesBase}/${paar.neu}',
                        label: paar.neuText),
                  ],
                )),
            style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
            child: const Text('Beide Seiten groß lesen'),
          ),
          const SizedBox(height: 14),
          VerborgenSeite('Der Unterschied', paar.unterschied),
          QuelleLink(paar.quelle.name, paar.quelle.url),
        ],
      );
}
