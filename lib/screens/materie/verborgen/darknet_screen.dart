// The way down: normal net, deep web, darknet, and what files say about it.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/verborgen/darknet.dart';
import '../../../data/verborgen/darknet_akten.dart';
import '../../../services/door_service.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_photo_tile.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fall_screen.dart';
import 'verborgene_recherche_screen.dart';

class DarknetScreen extends StatelessWidget {
  const DarknetScreen({super.key});

  @override
  Widget build(BuildContext context) => WBWayList(
        world: WBWorld.materie,
        title: 'Darknet und Deep Web',
        ways: (context) => [
          WBWay(
            photo: wbToolPhoto('materie_netz'),
            icon: Icons.layers_outlined,
            label: 'Unter der Oberfläche',
            sub: 'Drei Ebenen des Netzes, jede mit echten Zielen',
            onTap: () => verborgenGeh(context, const OberflaecheScreen()),
          ),
          WBWay(
            photo: wbToolPhoto('materie_domain'),
            icon: Icons.door_sliding_outlined,
            label: 'Geprüfte Türen',
            sub: 'Seriöse Seiten im Tor-Netz, direkt zu öffnen',
            onTap: () => verborgenGeh(context, const TuerenScreen()),
          ),
          WBWay(
            photo: wbToolPhoto('materie_recherche'),
            icon: Icons.search_rounded,
            label: 'Nur Verborgenes suchen',
            sub: 'Sieben Archive, die Suchmaschinen kaum zeigen',
            onTap: () =>
                verborgenGeh(context, const VerborgeneRechercheScreen()),
          ),
          WBWay(
            photo: wbToolPhoto('materie_cyber'),
            icon: Icons.article_outlined,
            label: 'Darknet-Akten',
            sub: 'Silk Road, AlphaBay, Cyberbunker in Gerichtsakten',
            onTap: () => verborgenGeh(context, const DarknetAktenScreen()),
          ),
          WBWay(
            photo: wbToolPhoto('vorhang_decoder'),
            icon: Icons.psychology_alt_rounded,
            label: 'Legenden des Darknets',
            sub: 'Cicada 3301, Red Rooms, Marianas Web',
            onTap: () => verborgenGeh(context, const DarknetLegendenScreen()),
          ),
        ],
      );
}

class DarknetAktenScreen extends StatelessWidget {
  const DarknetAktenScreen({super.key});

  @override
  Widget build(BuildContext context) => const VerborgenListeScreen(
        titel: 'Darknet-Akten',
        einleitung: 'Was Ermittler und Gerichte aufgeschrieben haben. Die '
            'Originale liest du direkt hier.',
        faelle: darknetAkten,
      );
}

class DarknetLegendenScreen extends StatelessWidget {
  const DarknetLegendenScreen({super.key});

  @override
  Widget build(BuildContext context) => const VerborgenListeScreen(
        titel: 'Legenden des Darknets',
        einleitung: 'Drei Geschichten, die fast jeder schon gehört hat. Eine '
            'davon ist wahr.',
        faelle: darknetLegenden,
      );
}

/// Three levels, one under the other. The page gets darker on the way down.
class OberflaecheScreen extends StatefulWidget {
  const OberflaecheScreen({super.key});

  @override
  State<OberflaecheScreen> createState() => _OberflaecheScreenState();
}

class _OberflaecheScreenState extends State<OberflaecheScreen> {
  int _ebene = 0;

  static const _toene = [
    Color(0xFF2C4A63),
    Color(0xFF16293A),
    Color(0xFF07090D),
  ];

  @override
  Widget build(BuildContext context) {
    final e = netzEbenen[_ebene];
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Unter der Oberfläche',
      children: [
        for (final (i, x) in netzEbenen.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Semantics(
              button: true,
              selected: i == _ebene,
              child: InkWell(
                onTap: () => setState(() => _ebene = i),
                borderRadius: BorderRadius.circular(10),
                child: AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 280),
                  width: double.infinity,
                  constraints: BoxConstraints(minHeight: i == _ebene ? 96 : 62),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: _toene[i],
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: i == _ebene
                            ? verborgenGold
                            : const Color(0x1FFFFFFF)),
                  ),
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(x.titel, style: verborgenName),
                        Text(x.kurz, style: verborgenSub),
                      ]),
                ),
              ),
            ),
          ),
        const SizedBox(height: 16),
        Text(e.text, style: verborgenText),
        const SizedBox(height: 10),
        for (final z in e.ziele) VerborgenZielZeile(z),
        if (e.id == 'deepweb') ...[
          const SizedBox(height: 14),
          const QuelleLink('Wikipedia, Deep web (englisch)', deepWebQuelle),
        ],
        if (e.id == 'darknet')
          VerborgenZeile(
            titel: 'Geprüfte Türen',
            satz: '${gepruefteTueren.length} seriöse Seiten im Tor-Netz',
            onTap: () => verborgenGeh(context, const TuerenScreen()),
          ),
        const SizedBox(height: 18),
        if (_ebene < netzEbenen.length - 1)
          OutlinedButton(
            onPressed: () => setState(() => _ebene++),
            style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
            child: const Text('Eine Ebene tiefer'),
          ),
      ],
    );
  }
}

/// Checked onion pages. On older versions of the app the window does not
/// exist yet, then the normal address of the same page opens.
class TuerenScreen extends StatefulWidget {
  const TuerenScreen({super.key});

  @override
  State<TuerenScreen> createState() => _TuerenScreenState();
}

class _TuerenScreenState extends State<TuerenScreen> {
  bool? _offen;

  @override
  void initState() {
    super.initState();
    unawaited(DoorService.available().then((v) {
      if (mounted) setState(() => _offen = v);
    }));
  }

  Future<void> _oeffne(VerborgenTuer t) async {
    final ok = await DoorService.open(t.onion, t.name, moreHosts: t.moreHosts);
    if (ok || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${t.name} ließ sich im Tor-Netz nicht öffnen. Versuch '
            'es noch einmal oder nimm die normale Adresse.')));
  }

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.materie,
        title: 'Geprüfte Türen',
        children: [
          const Text(
              'Diese Seiten betreiben ihre Adresse im Tor-Netz selbst. Jede '
              'stammt von der offiziellen Website, geprüft am 20. Dezember '
              '2026.',
              style: verborgenText),
          if (_offen == false)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                  'Öffnet sich mit der neuen App-Version 5.82.0 direkt hier. '
                  'Bis dahin führt der Knopf zur normalen Adresse derselben '
                  'Seite.',
                  style: TextStyle(
                      color: verborgenGold, fontSize: 16, height: 1.5)),
            ),
          const SizedBox(height: 8),
          for (final t in gepruefteTueren)
            if (!t.briefkasten) _tuer(t),
          const SizedBox(height: 24),
          const Text('Briefkästen für Hinweisgeber', style: verborgenName),
          const SizedBox(height: 6),
          const Text(
              'Über SecureDrop erreichen Hinweisgeber Redaktionen, ohne Spuren '
              'zu hinterlassen. Die Redaktion sieht weder Namen noch Adresse. '
              'Am sichersten ist der Tor-Browser auf einem eigenen Gerät, nicht '
              'das Handy der Arbeit.',
              style: verborgenText),
          const SizedBox(height: 8),
          for (final t in gepruefteTueren)
            if (t.briefkasten) _tuer(t),
        ],
      );

  Widget _tuer(VerborgenTuer t) => Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0x1FFFFFFF))),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.name, style: verborgenName),
          const SizedBox(height: 3),
          Text(t.satz, style: verborgenSub),
          const SizedBox(height: 10),
          Wrap(spacing: 10, runSpacing: 4, children: [
            if (_offen ?? false)
              FilledButton(
                onPressed: () => unawaited(_oeffne(t)),
                style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Semantics(
                    label: '${t.name} im Tor-Netz öffnen',
                    excludeSemantics: true,
                    child: const Text('Tür öffnen')),
              ),
            if (_offen != null)
              OutlinedButton(
                onPressed: () => oeffneQuelle(context, t.normal),
                style:
                    OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Semantics(
                    label: '${t.name}, normale Adresse',
                    excludeSemantics: true,
                    child: const Text('Normale Adresse')),
              ),
          ]),
          QuelleLink(t.belegText, t.beleg),
        ]),
      );
}
