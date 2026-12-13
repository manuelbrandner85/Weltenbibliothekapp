// One Raunacht: custom, thought, exercise and the diary of this phone.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/jahreslauf.dart';
import '../../../services/raunacht_tagebuch.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart';
import '../../vorhang/unseen/unseen_screen.dart';
import 'jahreslauf_teile.dart';

class RaunachtScreen extends StatefulWidget {
  const RaunachtScreen({super.key, required this.nacht, required this.saison});
  final Raunacht nacht;

  /// Year in which the season began.
  final int saison;

  @override
  State<RaunachtScreen> createState() => _RaunachtScreenState();
}

class _RaunachtScreenState extends State<RaunachtScreen> {
  final _traum = TextEditingController();
  final _wichtig = TextEditingController();
  Timer? _warten;
  bool _geladen = false;
  bool _offen = false;
  String _stand = '';

  Raunacht get _n => widget.nacht;

  @override
  void initState() {
    super.initState();
    _lade();
  }

  Future<void> _lade() async {
    final e = await RaunachtTagebuch.lies(widget.saison, _n.nacht);
    if (!mounted) return;
    setState(() {
      _traum.text = e.traum;
      _wichtig.text = e.wichtig;
      _geladen = true;
    });
  }

  @override
  void dispose() {
    _warten?.cancel();
    // Leaving the page within the short pause must not lose the last words.
    if (_offen) unawaited(_sichere());
    _traum.dispose();
    _wichtig.dispose();
    super.dispose();
  }

  void _geaendert(String _) {
    _offen = true;
    _warten?.cancel();
    _warten = Timer(const Duration(milliseconds: 600), _sichere);
  }

  Future<void> _sichere() async {
    _offen = false;
    final eintrag = RaunachtEintrag(traum: _traum.text, wichtig: _wichtig.text);
    bool ok;
    try {
      ok = await RaunachtTagebuch.schreibe(widget.saison, _n.nacht, eintrag);
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() => _stand = ok
        ? 'Auf diesem Handy gespeichert.'
        : 'Das Speichern hat nicht geklappt. Kopiere deinen Text bitte und '
            'versuch es noch einmal.');
  }

  Future<void> _loesche() async {
    final ja = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Eintrag löschen?'),
        content: const Text('Dein Text zu dieser Nacht ist dann weg. Das lässt '
            'sich nicht rückgängig machen.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Behalten')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Löschen')),
        ],
      ),
    );
    if (ja != true || !mounted) return;
    _warten?.cancel();
    _traum.clear();
    _wichtig.clear();
    await _sichere();
    if (mounted && _stand.startsWith('Auf')) {
      setState(() => _stand = 'Der Eintrag ist gelöscht.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final nacht = _n.nacht;
    final monat = _n.monat;
    final bild = nacht.bild;
    return WBSubPage(
      world: WBWorld.energie,
      title: '${_n.nummer}. Raunacht',
      children: [
        Text(nacht.name,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text('Vom ${nachtText(_n)}. Steht für den Monat ${monat.monat}.',
            style: jlSub),
        if (nacht.gross) ...[
          const SizedBox(height: 4),
          const Text('Eine der vier alten großen Rauchnächte.', style: jlSub),
        ],
        const SizedBox(height: 16),
        if (bild != null) AktenBildKarte(WBWorld.energie, bild),
        Text(nacht.brauch, style: jlText),
        const SizedBox(height: 6),
        for (final q in nacht.quellen) QuelleLink(q.name, q.url),
        if (nacht.id == '12-28')
          WBLinkRow(
            accent: jlGold,
            link: WBTodayLink(
              icon: Icons.menu_book_rounded,
              label: 'Die Sage von der Wilden Jagd',
              sub: 'In der Welt Vorhang',
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(builder: (_) => const UnseenScreen()),
              ),
            ),
          ),
        const SizedBox(height: 16),
        JlKarte(children: [
          const Text('Gedanke für diese Nacht',
              style: TextStyle(
                  color: jlGold, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(monat.gedanke, style: jlText),
          const SizedBox(height: 14),
          const Text('Kleine Übung',
              style: TextStyle(
                  color: jlGold, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(monat.uebung, style: jlText),
        ]),
        const WissenTitel('Dein Nacht-Tagebuch'),
        Text(monat.frage, style: jlText),
        const SizedBox(height: 12),
        _feld(_wichtig, 'Was mir dazu einfällt'),
        const SizedBox(height: 12),
        _feld(_traum, 'Was ich geträumt habe'),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Text(
            _stand.isEmpty
                ? 'Dein Text wird beim Schreiben gespeichert, nur auf diesem '
                    'Handy.'
                : _stand,
            style: jlSub,
          ),
        ),
        if (_traum.text.isNotEmpty || _wichtig.text.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _loesche,
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Eintrag löschen'),
            ),
          ),
      ],
    );
  }

  Widget _feld(TextEditingController c, String label) => TextField(
        controller: c,
        enabled: _geladen,
        onChanged: _geaendert,
        minLines: 3,
        maxLines: null,
        maxLength: 4000,
        textCapitalization: TextCapitalization.sentences,
        style: jlText,
        decoration: InputDecoration(
          labelText: label,
          alignLabelWithHint: true,
          counterText: '',
          filled: true,
          fillColor: const Color(0xFF15161A),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
}
