// Topics a person follows: the whole Tresor, a world or a section. A new
// entry then arrives as a notice in the bell of the app.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_interaktiv.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'tresor_bausteine.dart';
import 'tresor_raum.dart';

class TresorFolgenScreen extends StatefulWidget {
  const TresorFolgenScreen({super.key, this.akten, this.service, this.themen});
  final List<TresorAkte>? akten;
  final TresorService? service;

  /// Followed topics for preview pictures; switches then stay on the screen.
  final Set<String>? themen;

  @override
  State<TresorFolgenScreen> createState() => _TresorFolgenScreenState();
}

class _TresorFolgenScreenState extends State<TresorFolgenScreen> {
  TresorService get _service => widget.service ?? TresorService.instance;
  bool get _vorschau => widget.themen != null;
  List<TresorAkte>? _akten;
  Set<String> _an = {};
  final _laeuft = <String>{};
  String? _fehler;

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    try {
      final a = widget.akten ?? await _service.eintraege();
      final t = widget.themen ?? await _service.themen();
      if (mounted) {
        setState(() {
          _akten = a;
          _an = {...t};
        });
      }
    } on TresorFehler catch (e) {
      if (mounted) setState(() => _fehler = e.text);
    }
  }

  Future<void> _schalten(String thema, bool an) async {
    setState(() {
      _laeuft.add(thema);
      an ? _an.add(thema) : _an.remove(thema);
    });
    if (!_vorschau) {
      try {
        if (an) {
          await _service.folgen(thema);
        } else {
          await _service.entfolgen(thema);
        }
      } on TresorFehler catch (e) {
        if (mounted) {
          setState(() => an ? _an.remove(thema) : _an.add(thema));
          tresorMeldung(context, e.text);
        }
      }
    }
    if (mounted) setState(() => _laeuft.remove(thema));
  }

  Widget _schalter(String thema, String satz) => SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: _an.contains(thema),
        onChanged: _laeuft.contains(thema)
            ? null
            : (v) => unawaited(_schalten(thema, v)),
        title: Text(tresorThemaName(thema), style: verborgenName),
        subtitle: Text(satz, style: verborgenSub),
      );

  @override
  Widget build(BuildContext context) {
    final akten = _akten;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Hinweise auf Neues',
      grund: tresorGrund,
      children: [
        const Text(
            'Folge einem Thema, und die Glocke der App meldet sich, sobald dazu '
            'eine neue Akte in den Tresor kommt. Die Hinweise sieht nur, wer '
            'den Tresor öffnen darf.',
            style: verborgenSub),
        if (_fehler != null) ...[
          const SizedBox(height: 16),
          Text(_fehler!, style: verborgenText),
        ] else if (akten == null)
          tresorLaden
        else ...[
          const SizedBox(height: 8),
          _schalter(tresorThemaAlles, 'Jede neue Akte, egal wo'),
          const TresorTitel('Welten'),
          for (final w in tresorWelten.keys)
            _schalter(tresorThemaWelt(w),
                '${akten.where((a) => a.welt == w).length} Akten bisher'),
          const TresorTitel('Themen'),
          for (final r in {for (final a in akten) a.rubrik}.toList()..sort())
            _schalter(tresorThemaRubrik(r),
                '${akten.where((a) => a.rubrik == r).length} Akten bisher'),
        ],
      ],
    );
  }
}
