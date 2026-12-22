// Lines of the palm: find each line, pick what yours looks like, read what
// Cheiro made of it, and keep it in the diary.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/handlinien.dart';
import '../../data/werkzeug_bilder.dart';
import '../../services/selbst_ergebnisse.dart';
import '../../services/spirit_diary.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../shared/akten/akten_screen.dart';
import '../../widgets/restriction_gate.dart';
import '../../widgets/spirit_for_you.dart';

const _gold = Color(0xFFEBBE3A);
const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const _klein = TextStyle(color: Colors.white70, fontSize: 14, height: 1.5);

class HandlinienScreen extends StatefulWidget {
  const HandlinienScreen({super.key});

  @override
  State<HandlinienScreen> createState() => _HandlinienScreenState();
}

class _HandlinienScreenState extends State<HandlinienScreen> {
  /// Line to the chosen look.
  final _wahl = <String, int>{};
  bool _laeuft = false;

  @override
  void initState() {
    super.initState();
    ladeSelbst(handlinienSchluessel).then((alt) {
      if (!mounted || alt == null || _wahl.isNotEmpty) return;
      setState(() {
        for (final l in handlinien) {
          final i = l.merkmale.indexWhere((m) => m.form == alt.werte[l.id]);
          if (i >= 0) _wahl[l.id] = i;
        }
      });
    });
  }

  Future<void> _speichern() async {
    final melden = ScaffoldMessenger.of(context);
    setState(() => _laeuft = true);
    try {
      await speichereSelbst(handlinienSchluessel, {
        for (final l in handlinien)
          if (_wahl[l.id] case final i?) l.id: l.merkmale[i].form,
      });
      await SpiritDiary.saveNote(
        tool: 'Handlinien',
        result: [
          for (final l in handlinien)
            if (_wahl[l.id] case final i?)
              '${l.name}: ${l.merkmale[i].form}. ${l.merkmale[i].deutung}',
        ].join('\n\n'),
        note: '',
      );
      melden.showSnackBar(const SnackBar(
          content: Text('Deine Linien stehen jetzt in deinem Tagebuch.')));
    } catch (_) {
      melden.showSnackBar(const SnackBar(
          content: Text('Das Speichern hat nicht geklappt. Versuch es bitte '
              'noch einmal.')));
    } finally {
      if (mounted) setState(() => _laeuft = false);
    }
  }

  Widget _linie(Handlinie l) {
    final wahl = _wahl[l.id];
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: WBPanel(
        world: WBWorld.energie,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.name,
                style: const TextStyle(
                    color: _gold, fontSize: 19, fontWeight: FontWeight.w700)),
            Text(l.thema, style: _klein),
            const SizedBox(height: 8),
            Text(l.verlauf, style: _text),
            const SizedBox(height: 10),
            for (final (i, m) in l.merkmale.indexed)
              Semantics(
                button: true,
                selected: wahl == i,
                child: InkWell(
                  onTap: () => setState(() => _wahl[l.id] = i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                            wahl == i
                                ? Icons.check_circle
                                : Icons.circle_outlined,
                            size: 22,
                            color: wahl == i ? _gold : Colors.white54),
                        const SizedBox(width: 10),
                        Expanded(child: Text(m.form, style: _text)),
                      ],
                    ),
                  ),
                ),
              ),
            if (wahl != null) ...[
              const SizedBox(height: 8),
              const Text('So las es Cheiro', style: _klein),
              Text(l.merkmale[wahl].deutung, style: _text),
              const SizedBox(height: 10),
              const Text('Frage an dich', style: _klein),
              Text(l.frage, style: _text),
            ],
          ],
        ),
      ),
    );
  }

  /// What the chosen lines say to you, once at least one is chosen.
  Widget? _fuerDich() {
    final gewaehlt = [
      for (final l in handlinien)
        if (_wahl[l.id] case final i?) (l, l.merkmale[i]),
    ];
    if (gewaehlt.isEmpty) return null;
    final (linie, merkmal) = gewaehlt.last;
    return SpiritForYou(
      meaning: '${linie.name}: ${merkmal.form}. ${merkmal.deutung}',
      today: 'Schau heute noch einmal in Ruhe auf deine Hand und schreib '
          'einen Satz dazu auf, was davon zu dir passt und was nicht.',
      question: linie.frage,
      source: 'Handlinien nach Cheiro',
    );
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) => WBScaffold(
        world: WBWorld.energie,
        backgroundColor: const Color(0xFF080609),
        appBar:
            const WBGlassAppBar(world: WBWorld.energie, title: 'Handlinien'),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            const Text(
              'Nimm die Hand, mit der du schreibst, und halte sie ins Licht. '
              'Such eine Linie nach der anderen und tippe an, wie sie bei dir '
              'aussieht. Die Deutungen hat der Ire Cheiro um 1900 '
              'aufgeschrieben.',
              style: _text,
            ),
            const SizedBox(height: 14),
            const AktenBildKarte(WBWorld.energie, handkarteBild),
            for (final l in handlinien) _linie(l),
            const Text(
              'Manche lesen aus der Hand auch Krankheiten. Das lassen wir weg, '
              'denn dafür gibt es keinen Nachweis. Wenn dir etwas Sorgen '
              'macht, frag deine Ärztin oder deinen Arzt.',
              style: _klein,
            ),
            if (_fuerDich() case final f?) ...[
              const SizedBox(height: 14),
              f,
            ],
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _wahl.isEmpty || _laeuft ? null : _speichern,
              child: const Text('Ins Tagebuch speichern'),
            ),
            const QuelleLink('Cheiro: Palmistry for All (englisch)', cheiroUrl),
          ],
        ),
      );
}
