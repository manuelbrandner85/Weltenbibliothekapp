// Page to write down what was seen on a journey, also to read, change and
// delete it later.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/energie/fruehere_leben_ablage.dart';
import '../../../utils/entwurf.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fruehere_leben_teile_screen.dart';

class NotizFeld {
  const NotizFeld(this.key, this.label, this.hint, {this.zeilen = 2});
  final String key;
  final String label;
  final String hint;
  final int zeilen;
}

/// Pops with true when something was saved or deleted.
class ReiseNotizScreen extends StatefulWidget {
  const ReiseNotizScreen({
    super.key,
    required this.titel,
    required this.einleitung,
    required this.ablage,
    required this.felder,
    required this.reise,
    this.weg = const [],
    this.notiz,
  });

  final String titel;
  final String einleitung;
  final Ablage<ReiseNotiz> ablage;
  final List<NotizFeld> felder;

  /// Id of the journey for a new note.
  final String reise;
  final List<String> weg;

  /// The note to change, null for a new one.
  final ReiseNotiz? notiz;

  @override
  State<ReiseNotizScreen> createState() => _ReiseNotizScreenState();
}

class _ReiseNotizScreenState extends State<ReiseNotizScreen> {
  late final Map<String, TextEditingController> _texte = {
    for (final f in widget.felder)
      f.key: widget.notiz == null
          ? EntwurfController('${widget.ablage.schluessel}_${f.key}')
          : TextEditingController(text: widget.notiz!.feld(f.key)),
  };
  bool _speichert = false;

  @override
  void initState() {
    super.initState();
    for (final c in _texte.values) {
      if (c is EntwurfController) unawaited(c.laden());
    }
  }

  @override
  void dispose() {
    for (final c in _texte.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _speichere() async {
    final felder = {
      for (final e in _texte.entries)
        if (e.value.text.trim().isNotEmpty) e.key: e.value.text.trim(),
    };
    if (felder.isEmpty) {
      sagKurz(context, 'Schreib zuerst etwas auf. Ein Wort genügt.');
      return;
    }
    setState(() => _speichert = true);
    final alt = widget.notiz;
    var ok = false;
    try {
      ok = await widget.ablage.speichere(ReiseNotiz(
        id: alt?.id ?? neueId(),
        am: alt?.am ?? DateTime.now(),
        reise: alt?.reise ?? widget.reise,
        weg: alt?.weg ?? widget.weg,
        felder: felder,
      ));
      if (ok) {
        for (final c in _texte.values) {
          if (c is EntwurfController) await c.fertig();
        }
      }
    } catch (e) {
      debugPrint('journey note not saved: $e');
    }
    if (!mounted) return;
    setState(() => _speichert = false);
    if (ok) {
      Navigator.pop(context, true);
    } else {
      sagKurz(context, nichtGespeichert);
    }
  }

  Future<void> _loesche(ReiseNotiz n) async {
    if (!await frageLoeschen(context, 'Eintrag löschen?',
        'Er verschwindet für immer von diesem Handy.')) {
      return;
    }
    var ok = false;
    try {
      ok = await widget.ablage.loesche(n.id);
    } catch (e) {
      debugPrint('journey note not deleted: $e');
    }
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      sagKurz(context, 'Das Löschen hat nicht geklappt.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final notiz = widget.notiz;
    final weg = notiz?.weg ?? widget.weg;
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: widget.titel,
        children: [
          Text(
              notiz == null
                  ? widget.einleitung
                  : 'Aufgeschrieben am ${datumLang(notiz.am)}.',
              style: geburtText),
          const SizedBox(height: 16),
          for (final f in widget.felder)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: TextField(
                controller: _texte[f.key],
                minLines: f.zeilen,
                maxLines: f.zeilen + 6,
                maxLength: 4000,
                textCapitalization: TextCapitalization.sentences,
                style: geburtText,
                decoration: teilFeld(f.label, hint: f.hint),
              ),
            ),
          if (weg.isNotEmpty) ...[
            const WissenTitel('Dein Weg auf der Reise'),
            for (final w in weg) Text(w, style: geburtText),
            const SizedBox(height: 14),
          ],
          Wrap(spacing: 12, runSpacing: 8, children: [
            FilledButton(
              style: teilKnopf,
              onPressed: _speichert ? null : _speichere,
              child: const Text('Speichern'),
            ),
            if (notiz != null)
              TextButton(
                style: teilLeise,
                onPressed: () => _loesche(notiz),
                child: const Text('Löschen'),
              ),
          ]),
          const SizedBox(height: 14),
          const OffenHinweis('Was du hier schreibst, liegt nur auf diesem '
              'Handy. Niemand sonst kann es lesen.'),
        ],
      ),
    );
  }
}
