// Inner child and shadow: written dialogues with branching questions and
// letters to the younger self. Everything stays on this phone.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/akten_modell.dart';
import '../../../data/energie/inneres_kind_sitzungen.dart';
import '../../../services/energie/inneres_kind_gespraech.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fruehere_leben_teile_screen.dart';
import 'inneres_kind_brief_screen.dart';
import 'inneres_kind_sitzung_screen.dart';

class InneresKindScreen extends StatefulWidget {
  const InneresKindScreen({super.key});

  @override
  State<InneresKindScreen> createState() => _InneresKindScreenState();
}

class _InneresKindScreenState extends State<InneresKindScreen> {
  List<Gespraech>? _gespraeche;
  List<KindBrief> _briefe = const [];
  bool _alle = false;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    try {
      final g = await gespraecheAblage.alle();
      final b = await briefeAblage.alle();
      if (!mounted) return;
      setState(() {
        _gespraeche = g;
        _briefe = b;
      });
    } catch (e) {
      debugPrint('inner child pages not loaded: $e');
      if (mounted) setState(() => _gespraeche ??= const []);
    }
  }

  Future<void> _beginne(Sitzung s) async {
    final offen = (_gespraeche ?? const <Gespraech>[])
        .where((g) => g.sitzung == s.id && !g.fertig)
        .firstOrNull;
    await oeffneTeil<void>(context, SitzungScreen(s, offen: offen));
    await _lade();
  }

  Future<void> _lies(Gespraech g) async {
    await oeffneTeil<void>(context, GespraechLesenScreen(g));
    await _lade();
  }

  Future<void> _brief([KindBrief? b]) async {
    await oeffneTeil<void>(context, KindBriefScreen(brief: b));
    await _lade();
  }

  Future<void> _loescheAlles() async {
    if (!await frageLoeschen(
        context,
        'Wirklich alles löschen?',
        'Alle Gespräche und Briefe dieses Bereichs verschwinden für immer von '
            'diesem Handy.')) {
      return;
    }
    var ok = false;
    try {
      final a = await gespraecheAblage.loescheAlles();
      final b = await briefeAblage.loescheAlles();
      await loescheKindEntwuerfe();
      ok = a && b;
    } catch (e) {
      debugPrint('inner child pages not deleted: $e');
    }
    if (!mounted) return;
    sagKurz(context,
        ok ? 'Alles ist gelöscht.' : 'Das Löschen hat nicht geklappt.');
    await _lade();
  }

  Widget _zeile(Sitzung s) {
    final eigene = (_gespraeche ?? const <Gespraech>[])
        .where((g) => g.sitzung == s.id)
        .toList();
    final offen = eigene.any((g) => !g.fertig);
    final fertig = eigene.where((g) => g.fertig).length;
    return TeilZeile(
      icon: fertig > 0 ? Icons.check_circle_outline : Icons.edit_note,
      titel: s.titel,
      text: [
        s.kurz,
        if (offen) 'Angefangen, du kannst weiterschreiben.',
        if (fertig > 0) 'Schon $fertig-mal gemacht.',
      ].join('\n'),
      onTap: () => _beginne(s),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fertige = (_gespraeche ?? const <Gespraech>[])
        .where((g) => g.fertig)
        .toList();
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: 'Inneres Kind und Schatten',
        children: [
          const KopfFoto('energie/inneres_kind/kopf.webp',
              'Holztisch am Fenster mit Heft, Stift und altem Teddybär'),
          const SizedBox(height: 16),
          const Text(
              'In dir lebt noch das Kind, das du warst. Und es gibt Seiten, die '
              'du lieber nicht zeigst. Hier schreibst du mit beiden. Du '
              'bestimmst das Tempo und kannst jederzeit aufhören.',
              style: geburtText),
          const WissenTitel('Gespräche mit deinem inneren Kind'),
          for (final s in inneresKindSitzungen)
            if (!s.schatten) _zeile(s),
          const WissenTitel('Briefe an dein jüngeres Ich'),
          if (_briefe.isEmpty)
            const Text(
                'Noch kein Brief. Schreib dem Kind, was du heute weißt und was '
                'es damals gern gehört hätte.',
                style: geburtKlein),
          for (final b in _briefe)
            TeilZeile(
              icon: Icons.drafts_rounded,
              titel: 'An mich mit ${b.alter} Jahren',
              text: '${datumLang(b.am)}\n${_kurz(b.text)}',
              onTap: () => _brief(b),
            ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              style: teilKnopf,
              onPressed: _brief,
              child: const Text('Brief schreiben'),
            ),
          ),
          const WissenTitel('Arbeit mit dem Schatten'),
          const Text(
              'C. G. Jung nannte so den blinden Fleck der Seele: alles, was '
              'nicht zu dem Bild passt, das wir von uns haben. Dort liegt '
              'Schweres, aber auch Kraft, die darauf wartet, gebraucht zu '
              'werden.',
              style: geburtText),
          for (final s in inneresKindSitzungen)
            if (s.schatten) _zeile(s),
          if (fertige.isNotEmpty) ...[
            const WissenTitel('Zum Nachlesen'),
            for (final g in _alle ? fertige : fertige.take(5))
              TeilZeile(
                icon: Icons.auto_stories_outlined,
                titel: _titel(g),
                text: datumLang(g.am),
                onTap: () => _lies(g),
              ),
            if (!_alle && fertige.length > 5)
              TextButton(
                style: teilLeise,
                onPressed: () => setState(() => _alle = true),
                child: Text('Alle ${fertige.length} zeigen'),
              ),
          ],
          const TeilAbschnitt(
            'Woher kommt das?',
            'Das Bild vom inneren Kind tauchte zuerst in der Transaktionsanalyse '
                'von Eric Berne auf. John Bradshaw, Erika Chopich und Margaret '
                'Paul machten es bekannt, im deutschen Sprachraum vor allem '
                'Stefanie Stahl. Es ist ein Gleichnis für alles, was wir als '
                'Kind über uns und die Welt gelernt haben. In der Forschung '
                'spielt der Begriff kaum eine Rolle, die Schematherapie '
                'arbeitet aber mit ähnlichen Bildern.\n\n'
                'Jung beschrieb, dass wir unseren Schatten gern an anderen '
                'entdecken. Er sprach mit solchen Gestalten in der „aktiven '
                'Imagination“: wach, schreibend oder malend.',
            quellen: [
              AktenQuelle('Wikipedia: Inneres Kind',
                  'https://de.wikipedia.org/wiki/Inneres_Kind'),
              AktenQuelle('Wikipedia: Schatten (Archetyp)',
                  'https://de.wikipedia.org/wiki/Schatten_(Archetyp)'),
              AktenQuelle('Wikipedia: Shadow (psychology)',
                  'https://en.wikipedia.org/wiki/Shadow_(psychology)'),
            ],
          ),
          const SizedBox(height: 16),
          const JemandDa(),
          const SizedBox(height: 10),
          const OffenHinweis('Was du hier schreibst, liegt nur auf diesem '
              'Handy. Niemand sonst kann es lesen. Es ersetzt keine Therapie.'),
          if (_briefe.isNotEmpty || (_gespraeche ?? const []).isNotEmpty)
            TextButton.icon(
              style: teilLeise,
              onPressed: _loescheAlles,
              icon: const Icon(Icons.delete_outline, size: 20),
              label: const Text('Alles in diesem Bereich löschen'),
            ),
        ],
      ),
    );
  }

  static String _titel(Gespraech g) =>
      inneresKindSitzungen
          .where((s) => s.id == g.sitzung)
          .map((s) => s.titel)
          .firstOrNull ??
      'Gespräch';

  static String _kurz(String s) {
    final t = s.replaceAll('\n', ' ');
    return t.length > 90 ? '${t.substring(0, 88)} …' : t;
  }
}
