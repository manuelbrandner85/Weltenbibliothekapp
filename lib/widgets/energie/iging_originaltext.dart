// The old words for one throw: judgement, image and the lines that fell.

import 'package:flutter/material.dart';

import '../../data/buecher/buch_katalog.dart';
import '../../screens/wissen/buecher/buchseite.dart';
import '../../services/iging_text.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../wb/wb_panel.dart';
import '../welten/wissen_bausteine.dart';

class IGingOriginaltext extends StatefulWidget {
  const IGingOriginaltext({
    super.key,
    required this.zeichen,
    required this.wurf,
    this.danach,
    this.inhalt,
  });

  /// Number of the sign, 1 to 64.
  final int zeichen;
  final int? danach;

  /// The six sums of the coins, bottom line first.
  final List<int> wurf;

  /// Only for tests.
  final Future<List<IGingZeichen>>? inhalt;

  @override
  State<IGingOriginaltext> createState() => _IGingOriginaltextState();
}

class _IGingOriginaltextState extends State<IGingOriginaltext> {
  late final Future<List<IGingZeichen>> _alle = widget.inhalt ?? ladeIGing();

  static const _heute =
      TextStyle(color: Colors.white70, fontSize: 14, height: 1.5);

  Widget _alt(String text) => Padding(
        padding: const EdgeInsets.only(top: 2, bottom: 8),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                height: 1.5,
                fontStyle: FontStyle.italic)),
      );

  @override
  Widget build(BuildContext context) => FutureBuilder<List<IGingZeichen>>(
        future: _alle,
        builder: (context, snap) {
          if (snap.hasError) {
            return const WBPanel(
              world: WBWorld.energie,
              child: Text(
                  'Der alte Text ließ sich gerade nicht öffnen. Öffne die '
                  'Seite bitte noch einmal.',
                  style: _heute),
            );
          }
          final alle = snap.data;
          if (alle == null || widget.zeichen > alle.length) {
            return const SizedBox.shrink();
          }
          final z = alle[widget.zeichen - 1];
          final linien = z.gefallene(widget.wurf);
          final danach = widget.danach;
          return WBPanel(
            world: WBWorld.energie,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const WissenTitel('Der alte Text'),
                const Text('Übersetzt von Richard Wilhelm, 1924',
                    style: _heute),
                const WissenTitel('Das Urteil'),
                _alt(z.urteil),
                const Text('So wird die ganze Lage beschrieben.',
                    style: _heute),
                const WissenTitel('Das Bild'),
                _alt(z.bild),
                const Text(
                    'So würde sich ein weiser Mensch in dieser Lage verhalten.',
                    style: _heute),
                if (linien.isNotEmpty) ...[
                  WissenTitel(linien.length == 1
                      ? 'Deine Linie, die sich wandelt'
                      : 'Deine Linien, die sich wandeln'),
                  for (final l in linien) ...[
                    _alt(l.text),
                    Text(
                        l.stelle == null
                            ? 'Alle sechs Linien wandeln sich. Nur für die '
                                'ersten beiden Zeichen gibt es dafür einen '
                                'eigenen Spruch.'
                            : igingStellen[l.stelle!],
                        style: _heute),
                    const SizedBox(height: 10),
                  ],
                ] else
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text(
                        'Keine Linie wandelt sich. Dann gelten nur Urteil und '
                        'Bild.',
                        style: _heute),
                  ),
                if (danach != null) ...[
                  const WissenTitel('Das Urteil für das Zeichen danach'),
                  _alt(alle[danach - 1].urteil),
                ],
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => BuchAnsicht(buchMitId('i_ging')!))),
                  child: const Text('Das ganze Buch im Regal'),
                ),
              ],
            ),
          );
        },
      );
}
