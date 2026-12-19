// "Lesebegleiter" (point 43): the start of reading with companion. Books in
// progress with how far, due learning cards, and what the companion does.
// The companion itself sits in every complete book ("Begleiter" button).

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/buecher/buch_katalog.dart';
import '../../services/buecher_service.dart';
import '../../services/wissen_service.dart' show Lernkarten;
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../wissen/buecher/leser.dart';
import '../wissen/lernkarten_screen.dart';
import 'mw_teile.dart';
import 'tresor_screen.dart';

class LesebegleiterScreen extends StatefulWidget {
  const LesebegleiterScreen({super.key, this.start, this.karten});

  /// Shown right away (tests and pictures).
  final List<BuchStand>? start;
  final int? karten;

  @override
  State<LesebegleiterScreen> createState() => _LesebegleiterScreenState();
}

class _LesebegleiterScreenState extends State<LesebegleiterScreen> {
  List<BuchStand>? _stand;
  int _karten = 0;

  @override
  void initState() {
    super.initState();
    _stand = widget.start;
    _karten = widget.karten ?? 0;
    if (_stand == null)
      WidgetsBinding.instance.addPostFrameCallback((_) => _laden());
  }

  Future<void> _laden() async {
    final s = await BuecherService.instance.zuletzt();
    final k = (await Lernkarten.faellige()).length;
    if (mounted) {
      setState(() {
        _stand = s;
        _karten = k;
      });
    }
  }

  Future<void> _seite(Widget w) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));
    await _laden();
  }

  @override
  Widget build(BuildContext context) {
    final s = _stand;
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Lesebegleiter',
      onRefresh: _laden,
      children: [
        const MwTitel('So hilft der Begleiter'),
        const MwHinweis(
            'Erklärt die Seite, die du gerade liest, in einfachen Worten.',
            icon: Icons.lightbulb_outline_rounded),
        const MwHinweis('Erklärt einzelne alte oder schwere Wörter.',
            icon: Icons.translate),
        const MwHinweis('Zieht die Kernaussagen eines Kapitels heraus.',
            icon: Icons.notes_rounded),
        const MwHinweis('Macht aus einem Kapitel Lernkarten, die wiederkommen.',
            icon: Icons.quiz_outlined),
        const MwHinweis('Legt eine Seite in deinen Wissenstresor.',
            icon: Icons.lock_outline_rounded),
        const MwHinweis(
            'Im Buch unten auf „Begleiter“ tippen. Die Erklärungen macht eine KI; im Zweifel gilt der Text.'),
        const MwTitel('Weiterlesen'),
        if (s == null)
          const LinearProgressIndicator()
        else if (s.isEmpty)
          const MwHinweis(
              'Du hast noch kein Buch angefangen. Die Bücher findest du in jeder Welt unter „Bibliothek“.')
        else
          for (final st in s.take(6))
            if (buchMitId(st.id) case final b?)
              MwKarte(
                onTap: () => _seite(Leser(b)),
                child: Row(
                  children: [
                    Container(
                        width: 4,
                        height: 44,
                        decoration: BoxDecoration(
                            color: weltFarbe(b.welt),
                            borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PlainText(b.titel,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 16)),
                          Text('${b.autor} · ${st.prozent} gelesen',
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 13)),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: st.anteil.clamp(0.0, 1.0),
                              minHeight: 4,
                              backgroundColor: Colors.white12,
                              color: weltFarbe(b.welt),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded,
                        color: Colors.white38),
                  ],
                ),
              ),
        const MwTitel('Wiederholen und behalten'),
        WBLinkRow(
          link: WBTodayLink(
            icon: Icons.quiz_outlined,
            label: _karten == 0
                ? 'Lernkarten'
                : _karten == 1
                    ? 'Lernkarten: eine wartet'
                    : 'Lernkarten: $_karten warten',
            sub:
                'Fragen aus deinen Kapiteln, die zur richtigen Zeit wiederkommen.',
            onTap: () => _seite(const LernkartenScreen()),
          ),
          accent: mwGold,
        ),
        WBLinkRow(
          link: WBTodayLink(
            icon: Icons.lock_outline_rounded,
            label: 'Wissenstresor',
            sub: 'Deine markierten Seiten und Notizen.',
            onTap: () => _seite(const TresorScreen()),
          ),
          accent: mwGold,
        ),
      ],
    );
  }
}
