// The five breathing tools side by side: what each one is for, and a way
// to the other four. Stands at the top of every breathing page.

import '../../screens/energie/wim_hof_screen.dart';
import '../spirit_for_you.dart';
import '../wb/wb_box_decoration.dart';
import '../wb/wb_material.dart';
import '../wb/wb_panel.dart';

class AtemWerkzeug {
  const AtemWerkzeug(this.name, this.wofuer, {this.kachel});

  final String name;

  /// One sentence: what it is for.
  final String wofuer;

  /// Title of the Spirit tool to open; null for the Wim-Hof page.
  final String? kachel;
}

const atemWerkzeuge = [
  AtemWerkzeug(
      'Atemmeister',
      'Einen ruhigen Rhythmus finden, mit Takt, Ton und Stimme. Für Ruhe '
          'zwischendurch und zum Einschlafen mit 4-7-8.',
      kachel: 'Atemmeister'),
  AtemWerkzeug(
      'Atem und Herz',
      'Langsam atmen und am Puls vorher und nachher sehen, was es dir '
          'bringt.',
      kachel: 'Atem und Herz'),
  AtemWerkzeug(
      'Atem anhalten',
      'Die Pause nach dem Ausatmen messen und mit Übungstabellen üben. Nur '
          'an Land, im Sitzen oder Liegen.',
      kachel: 'Atem anhalten'),
  AtemWerkzeug(
      'Wim-Hof-Atmung',
      'Viele tiefe Atemzüge, dann eine lange Pause. Macht eher wach, mit '
          'Rundenzähler.'),
  AtemWerkzeug(
      'Atemmeditation',
      'Den Atem nur beobachten, nicht lenken. Eine stille Meditation mit Gong.',
      kachel: 'Meditation'),
];

class AtemWegweiser extends StatelessWidget {
  const AtemWegweiser({super.key, required this.aktuell});

  /// Name in [atemWerkzeuge] of the page it stands on.
  final String aktuell;

  void _oeffnen(BuildContext context, AtemWerkzeug w) {
    final kachel = w.kachel;
    if (kachel == null) {
      Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const WimHofScreen()));
      return;
    }
    openSpiritTool?.call(context, kachel);
  }

  @override
  Widget build(BuildContext context) {
    final hier = atemWerkzeuge.where((w) => w.name == aktuell).firstOrNull;
    final andere = [
      for (final w in atemWerkzeuge)
        if (w.name != aktuell && (w.kachel == null || openSpiritTool != null))
          w,
    ];
    return WBPanel(
      world: WBWorld.energie,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hier != null)
            Text.rich(
              TextSpan(children: [
                const TextSpan(
                    text: 'Wofür: ',
                    style: TextStyle(
                        color: Color(0xFFBB85FF), fontWeight: FontWeight.w600)),
                TextSpan(text: hier.wofuer),
              ]),
              style: const TextStyle(
                  color: Colors.white, fontSize: 15, height: 1.5),
            ),
          if (andere.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text('Die anderen Atemübungen:',
                style: TextStyle(color: Colors.white60, fontSize: 14)),
            for (final w in andere)
              Semantics(
                button: true,
                label: '${w.name} öffnen. ${w.wofuer}',
                excludeSemantics: true,
                child: InkWell(
                  onTap: () => _oeffnen(context, w),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text.rich(
                              TextSpan(children: [
                                TextSpan(
                                    text: '${w.name}: ',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600)),
                                TextSpan(text: w.wofuer),
                              ]),
                              style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  height: 1.45),
                            ),
                          ),
                          const Icon(Icons.chevron_right,
                              color: Colors.white38, size: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
