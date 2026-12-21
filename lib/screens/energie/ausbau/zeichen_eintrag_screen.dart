// Notes one sign with time, mood and a few words, and shows what traditions
// say about it.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/zeichen_lexikon.dart';
import '../../../services/energie/fruehere_leben_ablage.dart';
import '../../../services/energie/zeichen_muster.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fruehere_leben_teile_screen.dart';
import 'zeichen_lexikon_screen.dart';

const _schnell = {
  ZeichenArt.zahl: ['11:11', '22:22', '333', '7', '13', '8'],
  ZeichenArt.tier: ['Rabe', 'Elster', 'Schmetterling', 'Marienkäfer', 'Eule'],
  ZeichenArt.feder: ['Weiße Feder', 'Schwarze Feder', 'Bunte Feder'],
  ZeichenArt.lied: ['Das Lied im richtigen Moment'],
  ZeichenArt.begegnung: [
    'Der Mensch, an den du gerade dachtest',
    'Ein Satz im Vorbeigehen',
  ],
  ZeichenArt.traum: ['Traum, der wahr wurde'],
  ZeichenArt.fund: ['Münze', 'Vierblättriges Kleeblatt', 'Hufeisen'],
  ZeichenArt.himmel: ['Regenbogen', 'Sternschnuppe'],
  ZeichenArt.anderes: ['Déjà-vu', 'Niesen'],
};

class ZeichenEintragScreen extends StatefulWidget {
  const ZeichenEintragScreen({super.key, this.eintrag, this.art});

  /// The entry to change, null for a new one.
  final ZeichenEintrag? eintrag;

  /// Kind of a new entry.
  final ZeichenArt? art;

  @override
  State<ZeichenEintragScreen> createState() => _ZeichenEintragScreenState();
}

class _ZeichenEintragScreenState extends State<ZeichenEintragScreen> {
  late final _was = TextEditingController(text: widget.eintrag?.was ?? '');
  late final _notiz = TextEditingController(text: widget.eintrag?.notiz ?? '');
  late ZeichenArt _art =
      widget.eintrag?.art ?? widget.art ?? ZeichenArt.anderes;
  late DateTime _am = widget.eintrag?.am ?? DateTime.now();
  late String _stimmung = widget.eintrag?.stimmung ?? '';
  bool _speichert = false;

  @override
  void initState() {
    super.initState();
    _was.addListener(_neu);
  }

  void _neu() => setState(() {});

  @override
  void dispose() {
    _was.dispose();
    _notiz.dispose();
    super.dispose();
  }

  Future<void> _zeit() async {
    final jetzt = DateTime.now();
    final tag = await showDatePicker(
      context: context,
      initialDate: _am.isAfter(jetzt) ? jetzt : _am,
      firstDate: DateTime(1950),
      lastDate: jetzt,
      cancelText: 'Abbrechen',
      confirmText: 'Weiter',
      helpText: 'An welchem Tag?',
    );
    if (tag == null || !mounted) return;
    final uhr = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_am),
      cancelText: 'Abbrechen',
      confirmText: 'Übernehmen',
      helpText: 'Um wie viel Uhr?',
    );
    if (uhr == null || !mounted) return;
    setState(() =>
        _am = DateTime(tag.year, tag.month, tag.day, uhr.hour, uhr.minute));
  }

  Future<void> _speichere() async {
    final was = _was.text.trim();
    if (was.isEmpty) {
      sagKurz(context, 'Schreib kurz, was es war.');
      return;
    }
    setState(() => _speichert = true);
    var ok = false;
    try {
      ok = await zeichenAblage.speichere(ZeichenEintrag(
        id: widget.eintrag?.id ?? neueId(),
        am: _am,
        art: _art,
        was: was,
        stimmung: _stimmung,
        notiz: _notiz.text.trim(),
      ));
    } catch (e) {
      debugPrint('sign not saved: $e');
    }
    if (!mounted) return;
    setState(() => _speichert = false);
    if (ok) {
      Navigator.pop(context);
    } else {
      sagKurz(context, nichtGespeichert);
    }
  }

  Future<void> _loesche(ZeichenEintrag e) async {
    if (!await frageLoeschen(context, 'Zeichen löschen?',
        'Es verschwindet für immer von diesem Handy.')) {
      return;
    }
    var ok = false;
    try {
      ok = await zeichenAblage.loesche(e.id);
    } catch (e) {
      debugPrint('sign not deleted: $e');
    }
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      sagKurz(context, 'Das Löschen hat nicht geklappt.');
    }
  }

  Widget _chip(String text, bool an, VoidCallback tun) => ChoiceChip(
        label: Text(text),
        selected: an,
        onSelected: (_) => tun(),
        showCheckmark: false,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        labelStyle: TextStyle(
            color: an ? const Color(0xFF16121C) : Colors.white, fontSize: 15),
        selectedColor: geburtAkzent,
        backgroundColor: const Color(0xFF15161A),
        side: const BorderSide(color: Colors.white24),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      );

  @override
  Widget build(BuildContext context) {
    final alt = widget.eintrag;
    final deutung = deutungZu(_was.text, art: _art);
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: alt == null ? 'Neues Zeichen' : 'Dein Zeichen',
        children: [
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final a in ZeichenArt.values)
              _chip(a.titel, a == _art, () => setState(() => _art = a)),
          ]),
          const SizedBox(height: 18),
          TextField(
            controller: _was,
            maxLength: 60,
            textCapitalization: TextCapitalization.sentences,
            style: geburtText,
            decoration: teilFeld('Was war es?'),
          ),
          if (alt == null) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final s in _schnell[_art] ?? const <String>[])
                _chip(s, _was.text == s, () => _was.text = s),
            ]),
          ],
          const SizedBox(height: 8),
          TextButton.icon(
            style: teilLeise,
            onPressed: _zeit,
            icon: const Icon(Icons.schedule, size: 20),
            label: Text('${datumLang(_am)}, ${uhrzeit(_am)}'),
          ),
          const WissenTitel('Wie war dir zumute?'),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final s in zeichenStimmungen.entries)
              _chip(
                  s.value,
                  s.key == _stimmung,
                  () => setState(
                      () => _stimmung = s.key == _stimmung ? '' : s.key)),
          ]),
          const SizedBox(height: 18),
          TextField(
            controller: _notiz,
            minLines: 3,
            maxLines: 10,
            maxLength: 2000,
            textCapitalization: TextCapitalization.sentences,
            style: geburtText,
            decoration: teilFeld('Notiz',
                hint: 'Wo warst du? Woran hast du gerade gedacht?'),
          ),
          const SizedBox(height: 14),
          Wrap(spacing: 12, runSpacing: 8, children: [
            FilledButton(
              style: teilKnopf,
              onPressed: _speichert ? null : _speichere,
              child: const Text('Speichern'),
            ),
            if (alt != null)
              TextButton(
                style: teilLeise,
                onPressed: () => _loesche(alt),
                child: const Text('Löschen'),
              ),
          ]),
          if (deutung != null) ...[
            const SizedBox(height: 20),
            ZeichenDeutungKarte(deutung),
          ],
        ],
      ),
    );
  }
}
