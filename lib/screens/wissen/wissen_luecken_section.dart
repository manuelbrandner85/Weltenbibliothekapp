// Admin area "Wissenslücken": questions the library could not answer,
// counted without any user data, most asked first. Plus the size of the
// library memory and a button to run the indexer once.

import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/wissen_service.dart';

class WissenLueckenSection extends StatefulWidget {
  const WissenLueckenSection({
    super.key,
    required this.accent,
    this.laden,
    this.standLaden,
  });

  final Color accent;

  /// For tests: replace the calls to the worker.
  final Future<List<WissenLuecke>> Function()? laden;
  final Future<Map<String, int>> Function()? standLaden;

  @override
  State<WissenLueckenSection> createState() => _WissenLueckenSectionState();
}

class _WissenLueckenSectionState extends State<WissenLueckenSection> {
  List<WissenLuecke>? _luecken;
  Map<String, int>? _stand;
  String? _fehler;
  bool _indexiert = false;

  @override
  void initState() {
    super.initState();
    _laden();
  }

  Future<void> _laden() async {
    setState(() => _fehler = null);
    try {
      final l =
          await (widget.laden?.call() ?? WissenService.instance.luecken());
      Map<String, int>? st;
      try {
        st =
            await (widget.standLaden?.call() ?? WissenService.instance.stand());
      } catch (_) {
        st = null;
      }
      if (!mounted) return;
      setState(() {
        _luecken = l;
        _stand = st;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _fehler =
            'Die Liste ließ sich nicht laden. Bitte prüfe deine Admin-Anmeldung und das Internet.');
      }
    }
  }

  Future<void> _indexieren() async {
    final m = ScaffoldMessenger.maybeOf(context);
    setState(() => _indexiert = true);
    try {
      await WissenService.instance.jetztIndexieren();
      m?.showSnackBar(const SnackBar(
          content: Text(
              'Ein Schritt ist erledigt. Der Rest läuft alle 15 Minuten von selbst.')));
      await _laden();
    } catch (_) {
      m?.showSnackBar(const SnackBar(
          content:
              Text('Das ging nicht. Dafür braucht es volle Admin-Rechte.')));
    } finally {
      if (mounted) setState(() => _indexiert = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const quiet = TextStyle(color: Colors.white60, fontSize: 14, height: 1.4);
    final l = _luecken;
    final st = _stand;
    return RefreshIndicator(
      onRefresh: _laden,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          const Text('Wissenslücken',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          const Text(
            'Fragen, zu denen die Bibliothek nichts fand. Gezählt ohne Namen '
            'oder Konto, die häufigsten oben.',
            style: quiet,
          ),
          if (st != null) ...[
            const SizedBox(height: 12),
            Text(
              'Im Gedächtnis: ${st['abschnitte']} Abschnitte, davon '
              '${st['eingebettet']} nach Bedeutung durchsuchbar, '
              '${st['begriffe']} Begriffe.',
              style: quiet,
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _indexiert ? null : _indexieren,
              icon: Icon(Icons.refresh, color: widget.accent),
              label: Text(_indexiert ? 'Läuft …' : 'Jetzt weiter einlesen',
                  style: TextStyle(color: widget.accent)),
            ),
          ),
          const SizedBox(height: 8),
          if (_fehler != null)
            Text(_fehler!,
                style: const TextStyle(color: Colors.white, fontSize: 16))
          else if (l == null)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: WBListLoading(),
            )
          else if (l.isEmpty)
            const Text('Noch keine offenen Fragen.', style: quiet)
          else
            for (final x in l) ...[
              const Divider(height: 1, color: Color(0x14FFFFFF)),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 44,
                      child: Text('${x.anzahl}×',
                          style: TextStyle(
                              color: widget.accent,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(x.frage,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 16)),
                          Text(
                            [
                              if (weltName(x.welt).isNotEmpty) weltName(x.welt),
                              if (x.letzte != null)
                                'zuletzt ${x.letzte!.day}.${x.letzte!.month}.${x.letzte!.year}',
                            ].join(' · '),
                            style: quiet,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }
}
