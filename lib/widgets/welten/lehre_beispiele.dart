// "Lehren angewandt": real, sourced examples for one lesson, loaded on
// request. Each example names its source and how well it is backed.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/welten_wissen_service.dart';
import '../wb/wb_box_decoration.dart';
import '../wb/wb_panel.dart';
import 'wissen_bausteine.dart';

class LehreBeispiele extends StatefulWidget {
  const LehreBeispiele({
    super.key,
    required this.world,
    required this.titel,
    required this.kern,
    this.initial,
    this.service,
  });

  final WBWorld world;
  final String titel;
  final String kern;

  /// Examples to show without loading (pictures, tests).
  final List<LehreBeispiel>? initial;
  final WeltenWissenService? service;

  @override
  State<LehreBeispiele> createState() => _LehreBeispieleState();
}

class _LehreBeispieleState extends State<LehreBeispiele> {
  late final WeltenWissenService _svc =
      widget.service ?? WeltenWissenService();
  List<LehreBeispiel>? _list;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _list = widget.initial;
  }

  Future<void> _load() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final l = await _svc.lehreBeispiele(widget.titel, widget.kern);
      if (mounted) setState(() => _list = l);
    } on WissenNetError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.wb.palette(widget.world).primary;
    final list = _list;
    if (list == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Wo hat sich das wirklich gezeigt? Lass dir belegte Beispiele aus '
            'Geschichte und Gegenwart suchen, jedes mit Quelle.',
            style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.45),
          ),
          const SizedBox(height: 10),
          if (_busy) const WissenLaden('Ich suche Beispiele …'),
          if (_error != null) WissenFehler(_error!, onRetry: _load),
          if (!_busy)
            OutlinedButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.history_edu),
              label: const Text('Beispiele mit Quelle zeigen'),
            ),
        ],
      );
    }
    if (list.isEmpty) {
      return const Text(
        'Für diese Lektion fand sich kein Beispiel, das eine Quelle trägt. '
        'Lieber keins als ein erfundenes.',
        style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.45),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final b in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: WBPanel(
              world: widget.world,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(b.titel,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                    ),
                    BelegKurz(b.beleg),
                  ]),
                  if (b.jahr != null || b.gegenwart)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                          b.gegenwart ? 'Gegenwart' : jahrText(b.jahr!),
                          style: TextStyle(color: accent, fontSize: 13)),
                    ),
                  const SizedBox(height: 6),
                  Text(b.was,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 15, height: 1.45)),
                  if (b.bezug.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text('Bezug zur Lektion: ${b.bezug}',
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 14, height: 1.4)),
                  ],
                  const SizedBox(height: 6),
                  QuelleLink(b.quelle, b.url),
                ],
              ),
            ),
          ),
        const Text(
          'Die Beispiele sucht eine KI aus, geprüft wird jedes an einem '
          'Wikipedia-Artikel. Ohne passenden Artikel fällt es weg.',
          style: TextStyle(color: Colors.white38, fontSize: 13, height: 1.4),
        ),
      ],
    );
  }
}
