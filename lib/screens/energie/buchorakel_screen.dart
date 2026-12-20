// Book oracle: think of a question, get a real passage from one of the
// complete books in the app.

import 'dart:async';
import 'dart:math';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/buecher/buch_katalog.dart';
import '../../services/buchorakel.dart';
import '../../services/buecher_service.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/energie/geburt_seite.dart';
import '../../widgets/restriction_gate.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../wissen/buecher/leser.dart';
import 'spirit_diary_screen.dart';

const _titel = 'Buchorakel';

class BuchorakelScreen extends StatefulWidget {
  const BuchorakelScreen({super.key, this.zufall});

  /// Fixed chance for pictures and tests.
  final Random? zufall;

  @override
  State<BuchorakelScreen> createState() => _BuchorakelScreenState();
}

class _BuchorakelScreenState extends State<BuchorakelScreen> {
  late final _orakel = Buchorakel(zufall: widget.zufall);
  final _frage = TextEditingController();

  /// Empty for all books.
  String _buch = '';

  /// Book that is being opened, null while nothing is drawn.
  String? _oeffnet;
  OrakelZug? _zug;
  String? _fehler;

  @override
  void dispose() {
    _frage.dispose();
    super.dispose();
  }

  Future<void> _ziehe() async {
    if (_oeffnet != null) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _fehler = null;
      _oeffnet = _buch;
    });
    try {
      final zug = await _orakel.ziehe(
        buchId: _buch.isEmpty ? null : _buch,
        nicht: _zug?.stelle,
        waehlt: (id) {
          if (mounted) setState(() => _oeffnet = id);
        },
      );
      if (!mounted) return;
      setState(() {
        _zug = zug;
        _oeffnet = null;
      });
    } catch (e) {
      debugPrint('Buchorakel: $e');
      if (!mounted) return;
      setState(() {
        _oeffnet = null;
        _fehler = e is BuchFehler
            ? e.meldung
            : 'Gerade ließ sich keine Stelle ziehen. Bitte versuch es noch '
                'einmal.';
      });
    }
  }

  Future<void> _lies(OrakelStelle s) async {
    final dienst = BuecherService.instance;
    // Looking up a passage must not move the user's own place in the book.
    final stand = await dienst.stand(s.buchId);
    if (!mounted) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => Leser(s.buch, start: s.stelle)),
    );
    if (stand != null) {
      await dienst.merkeStand(s.buchId, stand.stelle, stand.anteil);
    }
  }

  Future<void> _merke(OrakelStelle s) async {
    final frage = _frage.text.trim();
    final saved = await showSpiritNoteSheet(
      context,
      title: 'Stelle ins Spirit-Tagebuch',
      tool: _titel,
      result: [
        if (frage.isNotEmpty) 'Meine Frage: $frage',
        s.text,
        'Aus: ${s.herkunft}',
      ].join('\n\n'),
    );
    if (!saved || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Die Stelle steht jetzt in deinem Tagebuch.')));
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _seite(context),
      );

  Widget _seite(BuildContext context) {
    final zug = _zug;
    final oeffnet = _oeffnet;
    final fehler = _fehler;
    return WBSubPage(
      world: WBWorld.energie,
      title: _titel,
      children: [
        const WerkzeugFoto(_titel),
        const SizedBox(height: 14),
        const Text(
            'Denk an eine Frage und lass den Zufall eine Stelle aufschlagen. '
            'Jeder Satz steht wirklich so in einem der alten Bücher dieser '
            'App. Was er mit deiner Frage zu tun hat, entscheidest du. Es ist '
            'keine bewiesene Vorhersage.',
            style: geburtText),
        const SizedBox(height: 16),
        TextField(
          controller: _frage,
          minLines: 1,
          maxLines: 4,
          maxLength: 300,
          textCapitalization: TextCapitalization.sentences,
          style: geburtText,
          decoration: _feld('Deine Frage, wenn du magst'),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _buch,
          isExpanded: true,
          dropdownColor: const Color(0xFF15161A),
          iconEnabledColor: geburtAkzent,
          style: geburtText,
          decoration: _feld('Aus welchem Buch?'),
          items: [
            const DropdownMenuItem(value: '', child: Text('Alle Bücher')),
            for (final id in orakelBuecher)
              DropdownMenuItem(
                value: id,
                child: Text(buchMitId(id)!.titel,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged:
              oeffnet != null ? null : (id) => setState(() => _buch = id ?? ''),
        ),
        const SizedBox(height: 14),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: geburtAkzent,
            foregroundColor: const Color(0xFF16121C),
            disabledBackgroundColor: const Color(0xFF3A3144),
            disabledForegroundColor: Colors.white70,
            minimumSize: const Size(0, 52),
          ),
          onPressed: oeffnet != null ? null : _ziehe,
          child: Text(oeffnet != null
              ? 'Das Buch wird geöffnet …'
              : zug == null
                  ? 'Buch aufschlagen'
                  : 'Noch einmal aufschlagen'),
        ),
        if (oeffnet != null) _laden(oeffnet),
        if (zug == null && oeffnet == null && fehler == null)
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text(
                'Beim ersten Mal lädt die App das Buch. Danach liegt es auf '
                'deinem Handy und geht auch ohne Internet.',
                style: geburtKlein),
          ),
        if (fehler != null)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Semantics(liveRegion: true, child: OffenHinweis(fehler)),
          ),
        const SizedBox(height: 18),
        if (zug != null) ..._ergebnis(zug),
      ],
    );
  }

  Widget _laden(String id) {
    final buch = buchMitId(id);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (buch != null) Text(buch.titel, style: geburtKlein),
          const SizedBox(height: 6),
          ValueListenableBuilder<double>(
            valueListenable: BuecherService.instance.fortschritt(id),
            builder: (_, wert, __) => LinearProgressIndicator(
              value: wert,
              color: geburtAkzent,
              backgroundColor: Colors.white12,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _ergebnis(OrakelZug zug) {
    final s = zug.stelle;
    return [
      if (zug.vomHandy)
        const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: OffenHinweis(
              'Ein neues Buch ließ sich gerade nicht laden. Diese Stelle kommt '
              'aus einem Buch, das schon auf deinem Handy liegt.'),
        ),
      ZeichenKarte(
        titel: s.buch.autor,
        wert: s.buch.titel,
        children: [
          if (s.kapitel.isNotEmpty) Text(s.kapitel, style: geburtKlein),
          Semantics(
            liveRegion: true,
            child: Text(s.text,
                style: const TextStyle(
                    color: Color(0xFFF3ECE0), fontSize: 18, height: 1.6)),
          ),
          Wrap(
            spacing: 8,
            children: [
              _knopf('Im Buch weiterlesen', Icons.menu_book_rounded,
                  () => unawaited(_lies(s))),
              _knopf('Ins Tagebuch', Icons.edit, () => unawaited(_merke(s))),
            ],
          ),
        ],
      ),
      const SpiritForYou(
        meaning: 'Die Stelle kam durch Zufall zu dir. Wenn dir beim Lesen '
            'sofort etwas einfällt, dann ist das der Teil, der zu dir gehört. '
            'Wenn nicht, schlag das Buch noch einmal auf.',
        today: 'Lies die Stelle zweimal, einmal davon laut. Merk dir das Wort, '
            'das hängen bleibt.',
      ),
    ];
  }

  static InputDecoration _feld(String label) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        counterText: '',
        filled: true,
        fillColor: const Color(0xFF15161A),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      );

  static Widget _knopf(String text, IconData bild, VoidCallback tun) =>
      TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: geburtAkzent,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.only(right: 12),
        ),
        onPressed: tun,
        icon: Icon(bild, size: 20),
        label: Text(text),
      );
}
