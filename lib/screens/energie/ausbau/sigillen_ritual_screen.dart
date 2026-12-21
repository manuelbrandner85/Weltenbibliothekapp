// Loading a sigil: looking at the sign until it fades away.

import 'dart:async';
import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/energie/sigillen.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import 'sigillen_bild_screen.dart';

/// Returns true when the sign was let go.
class SigilleRitualScreen extends StatefulWidget {
  const SigilleRitualScreen({super.key, required this.sigille, this.vergangen});
  final Sigille sigille;

  /// Seconds already gone, for pictures and tests.
  final int? vergangen;

  @override
  State<SigilleRitualScreen> createState() => _SigilleRitualScreenState();
}

class _SigilleRitualScreenState extends State<SigilleRitualScreen> {
  int _minuten = 2;
  Timer? _uhr;
  late int _sekunden = widget.vergangen ?? 0;
  late bool _laeuft = widget.vergangen != null;

  int get _ganz => _minuten * 60;
  bool get _fertig => _sekunden >= _ganz;

  static final _knopf = FilledButton.styleFrom(
    backgroundColor: geburtAkzent,
    foregroundColor: const Color(0xFF16121C),
    minimumSize: const Size.fromHeight(50),
  );

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }

  void _beginne() {
    final start = DateTime.now();
    setState(() => _laeuft = true);
    _uhr = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      // Counted by the clock, so a pause of the app does not stretch it.
      final s = DateTime.now().difference(start).inSeconds;
      setState(() => _sekunden = math.min(s, _ganz));
      if (_fertig) t.cancel();
    });
  }

  void _bereit() {
    _uhr?.cancel();
    setState(() => _sekunden = _ganz);
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBScaffold(
          world: WBWorld.energie,
          appBar:
              const WBGlassAppBar(world: WBWorld.energie, title: 'Aufladen'),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, c) => SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                      minHeight: math.max(0, c.maxHeight - 40)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _laeuft ? _schauen(c) : _vorher(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  List<Widget> _vorher() => [
        const Text(
            'Spare lud seine Zeichen auf, wenn der Körper müde und der Kopf '
            'leer war. Er nannte dafür auch ganz Alltägliches: Tennis, '
            'Patience oder einen Spaziergang.',
            style: geburtText),
        const SizedBox(height: 14),
        const Text(
            'Komm zur Ruhe. Dann schau nur auf dein Zeichen und denk nicht '
            'mehr an den Satz. Es verblasst langsam. Wenn es weg ist, bist du '
            'fertig.',
            style: geburtText),
        const SizedBox(height: 18),
        const Text('Wie lange möchtest du schauen?', style: geburtText),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          for (final m in const [1, 2, 5])
            ChoiceChip(
              label: Text(m == 1 ? '1 Minute' : '$m Minuten'),
              selected: _minuten == m,
              onSelected: (_) => setState(() => _minuten = m),
            ),
        ]),
        const SizedBox(height: 22),
        FilledButton(
            style: _knopf, onPressed: _beginne, child: const Text('Beginnen')),
      ];

  List<Widget> _schauen(BoxConstraints c) {
    final g = math.min(math.min(c.maxWidth - 40, c.maxHeight * .6), 420.0);
    // Clear for the first quarter, then it fades.
    final t = ((_sekunden / _ganz - .25) / .75).clamp(0.0, 1.0);
    final rest = _ganz - _sekunden;
    return [
      Center(
        child: AnimatedOpacity(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(seconds: 1),
          opacity: 1 - t,
          child: SigillenBild(
            striche: widget.sigille.striche,
            material: widget.sigille.material,
            vonHand: widget.sigille.vonHand,
            groesse: math.max(g, 160),
          ),
        ),
      ),
      const SizedBox(height: 24),
      Text(
          _fertig
              ? 'Es ist fort. Lass den Wunsch jetzt auch gehen.'
              : 'Schau einfach nur hin.',
          textAlign: TextAlign.center,
          style: geburtText),
      if (!_fertig)
        Text('Noch ${rest ~/ 60}:${(rest % 60).toString().padLeft(2, '0')}',
            textAlign: TextAlign.center, style: geburtKlein),
      const SizedBox(height: 20),
      if (_fertig)
        FilledButton(
            style: _knopf,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Loslassen'))
      else
        Center(
          child: TextButton(
            style: TextButton.styleFrom(
                foregroundColor: geburtAkzent, minimumSize: const Size(48, 48)),
            onPressed: _bereit,
            child: const Text('Ich bin schon so weit'),
          ),
        ),
    ];
  }
}
