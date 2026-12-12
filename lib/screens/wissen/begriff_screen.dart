// "Alles dazu in der Bibliothek": one term of the knowledge graph with every
// place it appears in, across all four worlds, and the terms it goes with.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/wissen_service.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/wissen/lese_begleiter.dart';
import 'wissen_ort.dart';

class BegriffScreen extends StatefulWidget {
  const BegriffScreen({
    super.key,
    required this.name,
    this.welt = '',
    this.laden,
  });

  final String name;
  final String welt;

  /// For tests and pictures: replaces the call to the worker.
  final Future<WissenBegriffDetails> Function()? laden;

  @override
  State<BegriffScreen> createState() => _BegriffScreenState();
}

class _BegriffScreenState extends State<BegriffScreen> {
  WissenBegriffDetails? _d;
  String? _fehler;

  @override
  void initState() {
    super.initState();
    _laden();
  }

  Future<void> _laden() async {
    setState(() => _fehler = null);
    try {
      final d = await (widget.laden?.call() ??
          WissenService.instance.begriff(widget.name));
      if (mounted) setState(() => _d = d);
    } catch (e) {
      if (mounted) {
        setState(() => _fehler = e is WissenFehler
            ? e.text
            : 'Das ließ sich gerade nicht laden. Bitte versuche es noch einmal.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const quiet = TextStyle(color: Colors.white60, fontSize: 14, height: 1.4);
    const head = TextStyle(
        color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600);
    final d = _d;
    final b = d?.begriff;
    final welten =
        b?.welten.map(weltName).where((w) => w.isNotEmpty).join(', ');
    return WBSubPage(
      world: weltAus(widget.welt),
      title: b?.name ?? widget.name,
      onRefresh: _laden,
      children: [
        if (_fehler != null) ...[
          const SizedBox(height: 24),
          Text(_fehler!,
              style: const TextStyle(color: Colors.white, fontSize: 16)),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: _laden, child: const Text('Noch einmal')),
        ] else if (d == null)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          if (b != null) ...[
            Text(b.artName,
                style: const TextStyle(color: kWissenGold, fontSize: 14)),
            const SizedBox(height: 6),
            if (b.beschreibung.isNotEmpty)
              Text(b.beschreibung,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 16, height: 1.45)),
            const SizedBox(height: 6),
            Text(
              'Kommt ${b.anzahl == 1 ? 'an einer Stelle' : 'an ${b.anzahl} Stellen'} vor'
              '${welten == null || welten.isEmpty ? '' : ', in $welten'}.',
              style: quiet,
            ),
          ] else
            const Text(
              'Dieses Wort ist noch nicht im Verzeichnis. Hier sind die Stellen, '
              'die inhaltlich am nächsten liegen.',
              style: quiet,
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.translate, color: kWissenGold),
            label: const Text('Wort erklären lassen'),
            onPressed: () => zeigeErklaerung(context,
                begriff: b?.name ?? widget.name, welt: widget.welt),
          ),
          const SizedBox(height: 22),
          const Text('Fundstellen', style: head),
          if (d.fundstellen.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Dazu steht in der Bibliothek noch nichts.',
                  style: quiet),
            ),
          for (final t in d.fundstellen) ...[
            const Divider(height: 1, color: Color(0x14FFFFFF)),
            WissenTrefferZeile(treffer: t),
          ],
          if (d.verbunden.isNotEmpty) ...[
            const SizedBox(height: 22),
            const Text('Hängt zusammen mit', style: head),
            const SizedBox(height: 4),
            const Text('Wörter, die oft an denselben Stellen stehen.',
                style: quiet),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final v in d.verbunden)
                  ActionChip(
                    label: Text(v.name),
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) =>
                            BegriffScreen(name: v.name, welt: widget.welt),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}
