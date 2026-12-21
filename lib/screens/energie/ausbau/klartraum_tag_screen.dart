// One lesson of the lucid dreaming course and one technique for the night.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/klartraum_lektionen.dart';
import '../../../data/energie/klartraum_techniken.dart';
import '../../../services/energie/klartraum_kurs.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fruehere_leben_teile_screen.dart';

class KlartraumTagScreen extends StatefulWidget {
  const KlartraumTagScreen(this.tag, {super.key});

  /// 1 to 30.
  final int tag;

  @override
  State<KlartraumTagScreen> createState() => _KlartraumTagScreenState();
}

class _KlartraumTagScreenState extends State<KlartraumTagScreen> {
  KlartraumStand? _stand;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final s = await KlartraumStand.lade();
    if (mounted) setState(() => _stand = s);
  }

  Future<void> _fertig(KlartraumStand s) async {
    var ok = false;
    try {
      ok = await s.nach(widget.tag, DateTime.now()).speichere();
    } catch (e) {
      debugPrint('lesson not saved: $e');
    }
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      sagKurz(context, nichtGespeichert);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = klartraumTage[widget.tag - 1];
    final s = _stand;
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: 'Tag ${widget.tag}',
        children: [
          Text(l.titel,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  height: 1.3,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Text(l.text, style: geburtText),
          const WissenTitel('Tagsüber'),
          Text(l.tagsueber, style: geburtText),
          const WissenTitel('Am Abend'),
          Text(l.abends, style: geburtText),
          const SizedBox(height: 20),
          if (s != null && widget.tag <= s.fertig)
            const Text('Diese Lektion hast du schon geschafft.',
                style: geburtKlein)
          else if (s != null && widget.tag <= s.offenBis(DateTime.now()))
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                style: teilKnopf,
                onPressed: () => _fertig(s),
                child: const Text('Gelesen, das übe ich heute'),
              ),
            ),
        ],
      ),
    );
  }
}

class KlartraumTechnikScreen extends StatelessWidget {
  const KlartraumTechnikScreen(this.technik, {super.key});
  final KlartraumTechnik technik;

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: technik.name,
          children: [
            Text(technik.kurz, style: geburtText),
            const WissenTitel('So geht es'),
            for (final (i, s) in technik.schritte.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 30,
                      child: Text('${i + 1}.', style: teilTitel),
                    ),
                    Expanded(child: Text(s, style: geburtText)),
                  ],
                ),
              ),
            if (technik.achtung.isNotEmpty) ...[
              const SizedBox(height: 4),
              OffenHinweis(technik.achtung),
            ],
            const WissenTitel('Was bekannt ist'),
            Text(technik.belegt, style: geburtText),
            const SizedBox(height: 8),
            for (final q in technik.quellen) QuelleLink(q.name, q.url),
          ],
        ),
      );
}
