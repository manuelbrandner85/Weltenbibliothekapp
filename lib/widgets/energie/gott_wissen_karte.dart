// Origin, story, signs, feasts, family and a real old picture of one deity.
// Used by the oracle, the chat profile and the series about the Olympians.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/goetter_bilder.dart';
import '../../data/goetter_wissen.dart';
import '../../screens/energie/goetter_stammbaum_screen.dart';
import '../../screens/shared/akten/akten_screen.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../cinematic/wb_glass_app_bar.dart';
import '../god_aura_avatar.dart';
import '../wb/wb_box_decoration.dart';
import '../wb/wb_panel.dart';
import '../welten/wissen_bausteine.dart';

class GottWissenKarte extends StatelessWidget {
  const GottWissenKarte(this.name, {super.key, this.stammbaum = true});

  final String name;

  /// False on the tree itself.
  final bool stammbaum;

  Widget _teil(String titel, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titel,
                style: const TextStyle(
                    color: Color(0xFFEBBE3A),
                    fontSize: 14,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(text,
                style: const TextStyle(
                    color: Colors.white, fontSize: 15, height: 1.5)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final w = goetterWissen[name];
    if (w == null) return const SizedBox.shrink();
    final bild = goetterBilder[name];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WBPanel(
          world: WBWorld.energie,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _teil('Herkunft', w.herkunft),
              _teil('Eine Geschichte', w.sage),
              _teil('Zeichen', w.zeichen),
              _teil('Feste', w.feste),
              if (stammbaum && goetterBaum.containsKey(name)) ...[
                _teil('Familie', familieInWorten(name)),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => GoetterStammbaumScreen(start: name))),
                  child: const Text('Im Stammbaum ansehen'),
                ),
              ],
            ],
          ),
        ),
        if (bild != null) ...[
          const SizedBox(height: 14),
          AktenBildKarte(WBWorld.energie, bild),
        ],
        QuelleLink('Mehr bei Wikipedia', w.url),
      ],
    );
  }
}

/// A deity on its own page, opened from the list of the oracle.
class GottSeite extends StatelessWidget {
  const GottSeite(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) => WBScaffold(
        world: WBWorld.energie,
        backgroundColor: const Color(0xFF080609),
        appBar: WBGlassAppBar(world: WBWorld.energie, title: name),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Center(
              child: ClipOval(
                child: GodPicture(name,
                    size: 160, fallback: const SizedBox.shrink()),
              ),
            ),
            const SizedBox(height: 8),
            Text(goetterWissen[name]?.kultur ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 15)),
            const SizedBox(height: 14),
            GottWissenKarte(name),
          ],
        ),
      );
}

/// Parents, partners and children in short sentences.
String familieInWorten(String name) {
  final k = goetterBaum[name]!;
  String und(List<String> l) => l.length < 2
      ? l.join()
      : '${l.sublist(0, l.length - 1).join(', ')} und ${l.last}';
  final kinder = kinderVon(name);
  return [
    if (k.eltern.isNotEmpty) 'Eltern: ${und(k.eltern)}.',
    if (k.partner.isNotEmpty) 'Verbunden mit ${und(k.partner)}.',
    if (kinder.isNotEmpty) 'Kinder: ${und(kinder)}.',
  ].join(' ');
}
