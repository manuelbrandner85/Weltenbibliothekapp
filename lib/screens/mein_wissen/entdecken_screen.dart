// "Entdecken" (point 47, Intelligenter Entdeckungsmodus): chance with sense.
// Every day new pairs of entries from two different worlds that share a
// word in their titles, preferring the person's own themes. "Neu mischen"
// draws other pairs. Each side opens directly.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/mein_wissen/mein_wissen.dart';
import '../../services/mein_wissen/wissens_profil.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';
import 'mw_teile.dart';

class EntdeckenScreen extends StatefulWidget {
  const EntdeckenScreen({super.key, this.paare});

  /// Shown right away instead of computing (tests and pictures).
  final List<Verbindung>? paare;

  @override
  State<EntdeckenScreen> createState() => _EntdeckenScreenState();
}

class _EntdeckenScreenState extends State<EntdeckenScreen> {
  List<Verbindung>? _paare;
  int? _seed;
  bool _laedt = false;

  @override
  void initState() {
    super.initState();
    _paare = widget.paare;
    if (_paare == null)
      WidgetsBinding.instance.addPostFrameCallback((_) => _laden());
  }

  Future<void> _laden() async {
    setState(() => _laedt = true);
    try {
      final profil = await MeinWissen.profil();
      final p = await MeinWissen.verbindungenFuer(
          seed: _seed,
          bevorzugt: [for (final t in profil.themen.take(20)) t.norm]);
      if (mounted) setState(() => _paare = p);
    } catch (_) {
      if (mounted) setState(() => _paare ??= const []);
    } finally {
      if (mounted) setState(() => _laedt = false);
    }
  }

  void _mischen() {
    _seed = DateTime.now().microsecondsSinceEpoch & 0x7fffffff;
    _laden();
  }

  @override
  Widget build(BuildContext context) {
    final paare = _paare;
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Entdecken',
      children: [
        const Text(
          'Zufall mit Sinn: zwei Dinge aus verschiedenen Welten, die ein Wort '
          'teilen. Manchmal ist es nur ein Zufall, oft eine echte Spur. Prüfe selbst.',
          style: mwGrau,
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: MwKnopf('Neu mischen',
              icon: Icons.casino, busy: _laedt, onPressed: _mischen),
        ),
        const SizedBox(height: 12),
        if (paare == null)
          const LinearProgressIndicator()
        else if (paare.isEmpty)
          const MwHinweis(
              'Gerade fand sich kein passendes Paar. Bitte neu mischen.')
        else
          for (final v in paare) _paar(v),
      ],
    );
  }

  Widget _paar(Verbindung v) => MwKarte(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.link_rounded, color: mwGold, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(TextSpan(children: [
                    const TextSpan(
                        text: 'Verbunden durch ',
                        style: TextStyle(color: Colors.white70, fontSize: 14)),
                    TextSpan(
                        text: '„${v.wort}“',
                        style: const TextStyle(
                            color: mwGold,
                            fontSize: 15,
                            fontWeight: FontWeight.w600)),
                  ])),
                ),
                if (v.ausDeinenThemen)
                  const Text('dein Thema',
                      style: TextStyle(color: Colors.white54, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 10),
            _seite(v.a),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Divider(height: 1, color: mwLinie),
            ),
            _seite(v.b),
          ],
        ),
      );

  Widget _seite(Kandidat k) => InkWell(
        onTap: () => MeinWissen.oeffne(context, k.quelle, k.id),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                  width: 4,
                  height: 40,
                  decoration: BoxDecoration(
                      color: weltFarbe(k.welt),
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlainText(k.titel,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(
                        [
                          weltTitel(k.welt),
                          if (k.untertitel.isNotEmpty) k.untertitel
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 13)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ],
          ),
        ),
      );
}
