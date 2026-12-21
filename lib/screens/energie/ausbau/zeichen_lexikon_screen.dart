// Lexicon of signs: what which tradition says, with search.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/zeichen_lexikon.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fruehere_leben_teile_screen.dart';

/// One meaning with its tradition, a question and the source.
class ZeichenDeutungKarte extends StatelessWidget {
  const ZeichenDeutungKarte(this.deutung, {super.key});
  final ZeichenDeutung deutung;

  @override
  Widget build(BuildContext context) => TeilKarte(children: [
        Text(deutung.woher, style: teilMarke),
        const SizedBox(height: 2),
        Text(deutung.name, style: teilTitel),
        const SizedBox(height: 6),
        Text(deutung.text, style: geburtText),
        const SizedBox(height: 10),
        Text('Frage an dich: ${deutung.frage}', style: geburtText),
        QuelleLink(deutung.quelle.name, deutung.quelle.url),
      ]);
}

class ZeichenLexikonScreen extends StatefulWidget {
  const ZeichenLexikonScreen({super.key});

  @override
  State<ZeichenLexikonScreen> createState() => _ZeichenLexikonScreenState();
}

class _ZeichenLexikonScreenState extends State<ZeichenLexikonScreen> {
  final _suche = TextEditingController();

  @override
  void initState() {
    super.initState();
    _suche.addListener(_neu);
  }

  void _neu() => setState(() {});

  @override
  void dispose() {
    _suche.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = _suche.text.trim().toLowerCase();
    final treffer = [
      for (final d in zeichenLexikon)
        if (t.isEmpty ||
            '${d.name} ${d.woher} ${d.text}'.toLowerCase().contains(t) ||
            deutungZu(t) == d)
          d,
    ];
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: 'Zeichen-Lexikon',
        children: [
          TextField(
            controller: _suche,
            style: geburtText,
            decoration: teilFeld('Suchen', hint: 'Rabe, 11:11, Japan'),
          ),
          if (treffer.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: Text(
                  'Dazu haben wir keine alte Deutung gefunden. Dann zählt deine '
                  'eigene: Was war dein erster Gedanke?',
                  style: geburtText),
            ),
          for (final a in ZeichenArt.values)
            if (treffer.any((d) => d.art == a)) ...[
              WissenTitel(a.titel),
              for (final d in treffer)
                if (d.art == a) ZeichenDeutungKarte(d),
            ],
        ],
      ),
    );
  }
}
