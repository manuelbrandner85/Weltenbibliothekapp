// The history of a card of the day: one row per day with the card, the
// question and a note that can be written later. Used by the Tarot day card,
// the rune of the day and the deity of the day.

import 'dart:async';

import '../../services/tageskarte.dart';
import '../wb/wb_material.dart';
import 'geburt_seite.dart';

class TageskartenVerlauf extends StatefulWidget {
  const TageskartenVerlauf({
    super.key,
    required this.art,
    this.hoechstens = 7,
    this.neu = 0,
  });

  final TageskartenArt art;

  /// Rows shown before "Alle zeigen".
  final int hoechstens;

  /// Change it to load again, e.g. after today's card was drawn.
  final int neu;

  @override
  State<TageskartenVerlauf> createState() => _TageskartenVerlaufState();
}

class _TageskartenVerlaufState extends State<TageskartenVerlauf> {
  List<TageskartenZug>? _liste;
  bool _alle = false;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  @override
  void didUpdateWidget(TageskartenVerlauf old) {
    super.didUpdateWidget(old);
    if (old.neu != widget.neu || old.art != widget.art) unawaited(_lade());
  }

  Future<void> _lade() async {
    try {
      final l = await Tageskarte.verlauf(widget.art);
      if (mounted) setState(() => _liste = l);
    } catch (e) {
      debugPrint('Tageskarten-Verlauf: $e');
      if (mounted) setState(() => _liste = const []);
    }
  }

  Future<void> _bearbeite(TageskartenZug z) async {
    final frage = TextEditingController(text: z.frage);
    final notiz = TextEditingController(text: z.notiz);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${z.karte}, ${_datum(z.tag)}'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: frage,
              maxLength: 200,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Deine Frage'),
            ),
            TextField(
              controller: notiz,
              minLines: 2,
              maxLines: 6,
              maxLength: 1000,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                  labelText: 'Deine Notiz',
                  hintText: 'Was ist an diesem Tag passiert?'),
            ),
          ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Speichern')),
        ],
      ),
    );
    final f = frage.text, n = notiz.text;
    frage.dispose();
    notiz.dispose();
    if (ok != true || !mounted) return;
    final gespeichert =
        await Tageskarte.notiere(widget.art, z.tag, frage: f, notiz: n);
    if (!mounted) return;
    if (!gespeichert) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Die Notiz ließ sich nicht speichern. Bitte versuch '
              'es noch einmal.')));
    }
    await _lade();
  }

  static String _datum(String tag) {
    final d = DateTime.tryParse(tag);
    if (d == null) return tag;
    return '${d.day}.${d.month}.${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l = _liste;
    if (l == null || l.isEmpty) return const SizedBox.shrink();
    final zeige = _alle ? l : l.take(widget.hoechstens).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Deine Tageskarten (${widget.art.titel})',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        const Text(
            'Eine Karte pro Tag, sie gilt bis Mitternacht. Tipp auf einen Tag, '
            'um Frage und Notiz einzutragen.',
            style: geburtKlein),
        const SizedBox(height: 6),
        for (final z in zeige)
          ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: () => unawaited(_bearbeite(z)),
            title: Text(
                '${_datum(z.tag)}: ${z.karte}${z.umgekehrt ? ', umgekehrt' : ''}',
                style: const TextStyle(color: Colors.white, fontSize: 15)),
            subtitle: Text(
                [
                  if (z.frage.isNotEmpty) 'Frage: ${z.frage}',
                  if (z.notiz.isNotEmpty) 'Notiz: ${z.notiz}',
                  if (z.frage.isEmpty && z.notiz.isEmpty)
                    'Noch keine Notiz. Tippen zum Schreiben.',
                ].join('\n'),
                style: geburtKlein),
            trailing: const Icon(Icons.edit_note, color: Colors.white54),
          ),
        if (l.length > widget.hoechstens)
          TextButton(
            onPressed: () => setState(() => _alle = !_alle),
            child:
                Text(_alle ? 'Weniger zeigen' : 'Alle ${l.length} Tage zeigen'),
          ),
      ],
    );
  }
}
