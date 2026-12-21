// The marker pen: text of a file that can be marked in colour and given a
// note. Hold a word, drag the handles, then „Markieren“ or „Notiz“. A tap on
// a mark opens it again. Everything lands in the investigation notebook.

import 'dart:async';

import 'package:flutter/material.dart' as m;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_heft.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../services/tresor_heft_service.dart';

/// The file being read, for everything inside its folder.
class TresorAkteBezug extends InheritedWidget {
  const TresorAkteBezug({super.key, required this.akte, required super.child});
  final TresorAkte akte;

  static TresorAkte? von(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TresorAkteBezug>()?.akte;

  @override
  bool updateShouldNotify(TresorAkteBezug old) => old.akte.id != akte.id;
}

/// A place the notebook wants to show next, taken by the page that holds it.
class TresorSprungZiel {
  const TresorSprungZiel(this.akteId, this.ort, this.start);
  final String akteId;
  final String ort;
  final int start;
}

TresorSprungZiel? tresorSprung;

Color tresorMarkFarbe(String farbe) =>
    Color(tresorMarkFarbWerte[farbe] ?? tresorMarkFarbWerte['gelb']!);

/// [text] that can be marked. [quelle] is the whole text the positions
/// refer to and [text] stands at [versatz] in it; both default to [text].
/// Without a file around it, it is plain text.
class TresorMarkierText extends StatefulWidget {
  const TresorMarkierText(this.text,
      {super.key,
      required this.stil,
      required this.ort,
      required this.ortTitel,
      this.quelle,
      this.versatz = 0,
      this.akte});
  final String text;
  final TextStyle stil;
  final String ort;
  final String ortTitel;
  final String? quelle;
  final int versatz;
  final TresorAkte? akte;

  @override
  State<TresorMarkierText> createState() => _TresorMarkierTextState();
}

class _TresorMarkierTextState extends State<TresorMarkierText> {
  TresorHeftService get _dienst => TresorHeftService.instance;
  List<TresorTextLauf> _laeufe = const [];
  TextSelection? _auswahl;

  @override
  void initState() {
    super.initState();
    unawaited(_dienst.bereit());
  }

  Future<void> _neu(TresorAkte akte, EditableTextState st, bool notiz) async {
    final sel = st.textEditingValue.selection;
    st.hideToolbar();
    if (!sel.isValid || sel.isCollapsed) return;
    var von = sel.start.clamp(0, widget.text.length);
    var bis = sel.end.clamp(0, widget.text.length);
    while (von < bis && widget.text[von].trim().isEmpty) {
      von++;
    }
    while (bis > von && widget.text[bis - 1].trim().isEmpty) {
      bis--;
    }
    if (bis <= von) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (bis - von > 5000) {
      messenger?.showSnackBar(const SnackBar(
          content: Text('Das ist zu viel auf einmal. Markiere bitte ein '
              'kürzeres Stück.')));
      return;
    }
    st.userUpdateTextEditingValue(
        st.textEditingValue
            .copyWith(selection: TextSelection.collapsed(offset: bis)),
        SelectionChangedCause.toolbar);
    final marke = TresorMarke(
      id: _dienst.neueId(),
      akteId: akte.id,
      akteTitel: akte.titel,
      ort: widget.ort,
      ortTitel: widget.ortTitel,
      start: widget.versatz + von,
      ende: widget.versatz + bis,
      zitat: widget.text.substring(von, bis),
    );
    if (notiz) {
      await zeigeTresorMarke(context, marke, neu: true);
      return;
    }
    await _dienst.setzen(marke);
    messenger?.showSnackBar(const SnackBar(
        content: Text('Markiert. Du findest es in deinem Ermittlungsheft.')));
  }

  Widget _menu(BuildContext context, EditableTextState st, TresorAkte akte) {
    final sel = st.textEditingValue.selection;
    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: st.contextMenuAnchors,
      buttonItems: [
        if (sel.isValid && !sel.isCollapsed) ...[
          ContextMenuButtonItem(
              label: 'Markieren',
              onPressed: () => unawaited(_neu(akte, st, false))),
          ContextMenuButtonItem(
              label: 'Notiz', onPressed: () => unawaited(_neu(akte, st, true))),
        ],
        ...st.contextMenuButtonItems,
      ],
    );
  }

  void _tipp() {
    final sel = _auswahl;
    if (sel == null || !sel.isCollapsed) return;
    final marke = tresorMarkeBei(_laeufe, sel.baseOffset);
    if (marke != null) unawaited(zeigeTresorMarke(context, marke));
  }

  @override
  Widget build(BuildContext context) {
    final akte = widget.akte ?? TresorAkteBezug.von(context);
    if (akte == null) return Text(widget.text, style: widget.stil);
    return ListenableBuilder(
      listenable: _dienst,
      builder: (context, _) {
        final laeufe = _laeufe = tresorTextLaeufe(
            widget.text, _dienst.an(akte.id, widget.ort),
            quelle: widget.quelle, versatz: widget.versatz);
        return m.SelectableText.rich(
          TextSpan(children: [
            for (final l in laeufe)
              TextSpan(
                text: l.text,
                style: l.marke == null
                    ? null
                    : TextStyle(
                        backgroundColor: tresorMarkFarbe(l.marke!.farbe),
                        decoration:
                            l.marke!.hatNotiz ? TextDecoration.underline : null,
                        decorationStyle: TextDecorationStyle.dotted,
                      ),
              ),
          ]),
          style: widget.stil,
          onSelectionChanged: (sel, _) => _auswahl = sel,
          onTap: _tipp,
          contextMenuBuilder: (c, st) => _menu(c, st, akte),
        );
      },
    );
  }
}

/// Opens a mark: colour, note, delete. With [neu] it is stored only when
/// saved.
Future<void> zeigeTresorMarke(BuildContext context, TresorMarke marke,
    {bool neu = false}) {
  final dienst = TresorHeftService.instance;
  // Not disposed by hand: the sheet still shows it while it slides away.
  final notiz = TextEditingController(text: marke.notiz);
  var farbe = marke.farbe;
  final messenger = ScaffoldMessenger.maybeOf(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: const Color(0xFF1A140D),
    builder: (sheet) => Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 20 + MediaQuery.viewInsetsOf(sheet).bottom),
      child: StatefulBuilder(
        builder: (sheet, setSheet) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(neu ? 'Notiz zur Stelle' : 'Deine Markierung',
                  style: const TextStyle(
                      color: Color(0xFFEBBE3A),
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
              if (marke.ortTitel.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(marke.ortTitel,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 14)),
              ],
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tresorMarkFarbe(farbe).withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(10),
                  border: Border(
                      left: BorderSide(
                          color: tresorMarkFarbe(farbe).withValues(alpha: 1),
                          width: 4)),
                ),
                child: Text('„${marke.zitat}“',
                    maxLines: 8,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 16, height: 1.45)),
              ),
              const SizedBox(height: 14),
              const Text('Farbe',
                  style: TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 6),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final f in tresorMarkFarben.entries)
                  ChoiceChip(
                    avatar: CircleAvatar(
                        backgroundColor:
                            tresorMarkFarbe(f.key).withValues(alpha: 1)),
                    label: Text(f.value),
                    selected: farbe == f.key,
                    onSelected: (_) => setSheet(() => farbe = f.key),
                  ),
              ]),
              const SizedBox(height: 14),
              TextField(
                controller: notiz,
                maxLines: 5,
                minLines: 2,
                maxLength: 4000,
                autofocus: neu,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Notiz',
                  hintText: 'Was fällt dir hier auf?',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Row(children: [
                if (!neu)
                  TextButton.icon(
                    onPressed: () {
                      Navigator.of(sheet).pop();
                      unawaited(dienst.loeschen(marke.id));
                      messenger?.showSnackBar(SnackBar(
                        content: const Text('Markierung gelöscht.'),
                        action: SnackBarAction(
                            label: 'Rückgängig',
                            onPressed: () => unawaited(dienst.setzen(marke))),
                      ));
                    },
                    style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFE57373),
                        minimumSize: const Size(48, 48)),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Löschen'),
                  ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(sheet).pop();
                    unawaited(dienst.setzen(
                        marke.mit(farbe: farbe, notiz: notiz.text.trim())));
                  },
                  style:
                      FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Speichern'),
                ),
              ]),
            ],
          ),
        ),
      ),
    ),
  );
}
