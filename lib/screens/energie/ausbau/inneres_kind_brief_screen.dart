// A letter to the younger self, and what that child might write back.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/inneres_kind_sitzungen.dart';
import '../../../services/energie/fruehere_leben_ablage.dart';
import '../../../services/energie/inneres_kind_gespraech.dart';
import '../../../utils/entwurf.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fruehere_leben_teile_screen.dart';

class KindBriefScreen extends StatefulWidget {
  const KindBriefScreen({super.key, this.brief});

  /// The letter to change, null for a new one.
  final KindBrief? brief;

  @override
  State<KindBriefScreen> createState() => _KindBriefScreenState();
}

class _KindBriefScreenState extends State<KindBriefScreen> {
  late final TextEditingController _text = widget.brief == null
      ? EntwurfController('inneres_kind_brief')
      : TextEditingController(text: widget.brief!.text);
  late final TextEditingController _antwort =
      TextEditingController(text: widget.brief?.antwort ?? '');
  late int _alter = widget.brief?.alter ?? 7;
  bool _speichert = false;

  @override
  void initState() {
    super.initState();
    final t = _text;
    if (t is EntwurfController) unawaited(t.laden());
  }

  @override
  void dispose() {
    _text.dispose();
    _antwort.dispose();
    super.dispose();
  }

  void _anfang(String s) {
    final t = _text.text.isEmpty ? s : '${_text.text}\n$s';
    _text.value = TextEditingValue(
        text: t, selection: TextSelection.collapsed(offset: t.length));
  }

  Future<void> _speichere() async {
    if (_text.text.trim().isEmpty) {
      sagKurz(context, 'Schreib zuerst ein paar Worte.');
      return;
    }
    setState(() => _speichert = true);
    final alt = widget.brief;
    var ok = false;
    try {
      ok = await briefeAblage.speichere(KindBrief(
        id: alt?.id ?? neueId(),
        am: alt?.am ?? DateTime.now(),
        alter: _alter,
        text: _text.text.trim(),
        antwort: _antwort.text.trim(),
      ));
      final t = _text;
      if (ok && t is EntwurfController) await t.fertig();
    } catch (e) {
      debugPrint('letter not saved: $e');
    }
    if (!mounted) return;
    setState(() => _speichert = false);
    if (ok) {
      Navigator.pop(context);
    } else {
      sagKurz(context, nichtGespeichert);
    }
  }

  Future<void> _loesche(KindBrief b) async {
    if (!await frageLoeschen(context, 'Brief löschen?',
        'Er verschwindet für immer von diesem Handy.')) {
      return;
    }
    var ok = false;
    try {
      ok = await briefeAblage.loesche(b.id);
    } catch (e) {
      debugPrint('letter not deleted: $e');
    }
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      sagKurz(context, 'Das Löschen hat nicht geklappt.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final brief = widget.brief;
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: brief == null ? 'Brief an mich' : 'Dein Brief',
        children: [
          if (brief != null) ...[
            Text('Geschrieben am ${datumLang(brief.am)}', style: teilMarke),
            const SizedBox(height: 10),
          ],
          Text('An mich mit $_alter Jahren', style: teilTitel),
          Slider(
            value: _alter.toDouble(),
            min: 3,
            max: 25,
            divisions: 22,
            activeColor: geburtAkzent,
            label: '$_alter',
            semanticFormatterCallback: (v) => '${v.round()} Jahre',
            onChanged: (v) => setState(() => _alter = v.round()),
          ),
          TextField(
            controller: _text,
            minLines: 8,
            maxLines: 24,
            maxLength: 8000,
            textCapitalization: TextCapitalization.sentences,
            style: geburtText,
            decoration: teilFeld('Dein Brief',
                hint: 'Schreib, wie du mit einem Kind sprechen würdest, das du '
                    'gern hast.'),
          ),
          if (brief == null) ...[
            const WissenTitel('Wenn dir der Anfang fehlt'),
            for (final a in briefAnfaenge)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: teilLeise,
                  onPressed: () => _anfang(a),
                  child: Text('${a.trim()} …'),
                ),
              ),
          ],
          const WissenTitel('Was antwortet das Kind?'),
          const Text(
              'Lies deinen Brief noch einmal mit den Augen des Kindes. Schreib '
              'dann mit der anderen Hand auf Papier oder hier ein paar Worte '
              'zurück.',
              style: geburtKlein),
          const SizedBox(height: 10),
          TextField(
            controller: _antwort,
            minLines: 3,
            maxLines: 12,
            maxLength: 4000,
            textCapitalization: TextCapitalization.sentences,
            style: geburtText,
            decoration: teilFeld('Antwort, wenn du magst'),
          ),
          const SizedBox(height: 14),
          Wrap(spacing: 12, runSpacing: 8, children: [
            FilledButton(
              style: teilKnopf,
              onPressed: _speichert ? null : _speichere,
              child: const Text('Speichern'),
            ),
            if (brief != null)
              TextButton(
                style: teilLeise,
                onPressed: () => _loesche(brief),
                child: const Text('Löschen'),
              ),
          ]),
          const SizedBox(height: 14),
          const OffenHinweis(
              'Der Brief liegt nur auf diesem Handy. Niemand sonst kann ihn '
              'lesen.'),
        ],
      ),
    );
  }
}
