// Bedtime stories: old myths told slowly, with nature sounds, a sleep timer,
// a dark screen and a bookmark.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/einschlafreisen_katalog.dart';
import '../../../services/energie/einschlafreisen_stand.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'einschlafreisen_hoeren_screen.dart';
import 'fruehere_leben_teile_screen.dart';
import '../../../services/spirit_praxis.dart';

class EinschlafreisenScreen extends StatefulWidget {
  const EinschlafreisenScreen({super.key});

  @override
  State<EinschlafreisenScreen> createState() => _EinschlafreisenScreenState();
}

class _EinschlafreisenScreenState extends State<EinschlafreisenScreen> {
  EinschlafStand _stand = const EinschlafStand();

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    try {
      final s = await EinschlafStand.laden();
      if (mounted) setState(() => _stand = s);
    } catch (e) {
      debugPrint('bedtime bookmark not loaded: $e');
    }
  }

  Future<void> _oeffne(EinschlafGeschichte g) async {
    final seit = DateTime.now();
    await oeffneTeil<void>(context, EinschlafHoerenScreen(g));
    // Time on the listening page counts in "Deine Praxis". No mood question:
    // it is bedtime.
    final sekunden = DateTime.now().difference(seit).inSeconds;
    if (sekunden >= 60) {
      await SpiritPraxis.eintragen(
        werkzeug: 'Einschlafreisen',
        minuten: (sekunden / 60).round().clamp(1, 600),
      );
    }
    await _lade();
  }

  @override
  Widget build(BuildContext context) {
    final zuletzt =
        einschlafGeschichten.where((g) => g.id == _stand.zuletzt).firstOrNull;
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: 'Einschlafreisen',
        children: [
          const KopfFoto('energie/einschlafreisen/kopf.webp',
              'Bett am Fenster, dahinter der Nachthimmel'),
          const SizedBox(height: 16),
          const Text(
              'Acht sehr alte Geschichten, neu und langsam erzählt. Du musst '
              'nicht bis zum Ende zuhören. Wo du einschläfst, legt die App ein '
              'Lesezeichen hinein.',
              style: geburtText),
          if (zuletzt != null) ...[
            const SizedBox(height: 14),
            FilledButton.icon(
              style: teilKnopf,
              onPressed: () => _oeffne(zuletzt),
              icon: const Icon(Icons.play_arrow_rounded, size: 22),
              label: Text('Weiter: ${zuletzt.titel}'),
            ),
          ],
          const WissenTitel('Geschichten'),
          for (final g in einschlafGeschichten)
            TeilZeile(
              bild: g.bild,
              titel: g.titel,
              text: '${g.land}. ${g.kurz} Etwa ${g.minuten} Minuten'
                  '${_stand.stelle(g.id) > 0 ? ', angefangen' : ''}.',
              onTap: () => _oeffne(g),
            ),
          const WissenTitel('Das kannst du heute tun'),
          const Text(
              'Leg das Handy mit dem Bildschirm nach unten neben das Bett, '
              'nicht unter das Kissen. Stell den Timer auf 30 Minuten. Wenn du '
              'nachts aufwachst, hör einfach an derselben Stelle weiter.',
              style: geburtText),
        ],
      ),
    );
  }
}
