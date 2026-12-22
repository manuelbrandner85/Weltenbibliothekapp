// One "Erdung" exercise: choose the length, then follow the steps with
// clock, pause and gong. Mood before and after goes to "Deine Praxis".

import '../../data/erdung_schritte.dart';
import '../../data/spirit_practice.dart' show PracticeWords;
import '../../widgets/energie/geburt_seite.dart';
import '../../widgets/spirit/uebung_player.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_material.dart';
import '../../widgets/wb/wb_tabs.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import 'ausbau/kraftort_heute_teile_screen.dart';

class ErdungUebungScreen extends StatefulWidget {
  const ErdungUebungScreen({
    super.key,
    required this.uebung,
    required this.beschreibung,
    this.worte,
  });

  final ErdungUebung uebung;
  final String beschreibung;

  /// "Das heißt für dich" after the end.
  final PracticeWords? worte;

  @override
  State<ErdungUebungScreen> createState() => _ErdungUebungScreenState();
}

class _ErdungUebungScreenState extends State<ErdungUebungScreen> {
  late int _minuten = widget.uebung.startMinuten;
  bool _fertig = false;

  /// A run has begun: the length stays as it is until the end.
  bool _aktiv = false;

  @override
  Widget build(BuildContext context) {
    final u = widget.uebung;
    final w = widget.worte;
    final schritte = [
      for (final s in erdungSchritte(u, _minuten))
        UebungSchritt(s.titel, s.text, s.sekunden),
    ];
    return AusbauSeite(
      titel: u.name,
      children: [
        Text(widget.beschreibung, style: geburtText),
        if (u.minuten.length > 1 && !_aktiv) ...[
          const WissenTitel('So lange'),
          WBTabs(
            world: WBWorld.energie,
            labels: [for (final m in u.minuten) '$m Min'],
            selected: u.minuten.indexOf(_minuten),
            onSelected: (i) => setState(() => _minuten = u.minuten[i]),
          ),
          const SizedBox(height: 6),
          const Text(
              'Je länger, desto mehr Zeit bekommt die Mitte der Übung. '
              'Ankommen und Ausklang bleiben kurz.',
              style: geburtKlein),
        ],
        if (u.hinweis != null) AusbauHinweis(u.hinweis!),
        const WissenTitel('Ablauf'),
        UebungPlayer(
          key: const ValueKey('erdung_ablauf'),
          werkzeug: 'Erdung',
          schritte: schritte,
          onSchritt: (_) {
            if (!_aktiv) setState(() => _aktiv = true);
          },
          onFertig: () => setState(() {
            _fertig = true;
            _aktiv = false;
          }),
        ),
        if (_fertig && w != null) ...[
          const SizedBox(height: 16),
          SpiritForYou(
            meaning: w.meaning,
            today: w.today,
            question: w.question,
            source: 'Erdung',
          ),
        ],
      ],
    );
  }
}
