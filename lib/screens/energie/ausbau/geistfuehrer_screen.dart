// Meeting a spirit guide: five spoken landscapes, an own gallery of
// encounters and what traditions say.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/geistfuehrer_lehre.dart';
import '../../../data/energie/geistfuehrer_wege.dart';
import '../../../services/energie/fruehere_leben_ablage.dart';
import '../../../services/energie/fruehere_leben_reise.dart';
import '../../../services/energie/geistfuehrer_galerie.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/spirit_for_you.dart' show openSpiritTool;
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fruehere_leben_notiz_screen.dart';
import 'fruehere_leben_reise_screen.dart';
import 'fruehere_leben_teile_screen.dart';

const _felder = [
  NotizFeld('name', 'Name', 'Ein Name, ein Klang oder dein eigenes Wort dafür',
      zeilen: 1),
  NotizFeld('gestalt', 'Wie sah er oder sie aus?',
      'Mensch, Tier, Licht. Alter, Kleidung, Farben, Augen',
      zeilen: 3),
  NotizFeld('gefuehl', 'Wie hat sich die Nähe angefühlt?',
      'Warm, still, vertraut, fremd'),
  NotizFeld('botschaft', 'Was wurde dir gesagt oder gegeben?',
      'Satz, Bild, Gegenstand, Bewegung',
      zeilen: 3),
  NotizFeld('zeichen', 'Woran erkennst du ihn oder sie wieder?',
      'Ein Zeichen, ein Gefühl, ein Ort'),
  NotizFeld('schritt', 'Was machst du daraus?',
      'Ein kleiner Schritt für diese Woche'),
];

class GeistfuehrerScreen extends StatefulWidget {
  const GeistfuehrerScreen({super.key});

  @override
  State<GeistfuehrerScreen> createState() => _GeistfuehrerScreenState();
}

class _GeistfuehrerScreenState extends State<GeistfuehrerScreen> {
  List<ReiseNotiz>? _notizen;
  bool _alle = false;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    try {
      final n = await geistfuehrerAblage.alle();
      if (mounted) setState(() => _notizen = n);
    } catch (e) {
      debugPrint('guide gallery not loaded: $e');
      if (mounted) setState(() => _notizen = const []);
    }
  }

  Future<void> _reise(Reise r) async {
    final weg = await oeffneTeil<List<String>>(
        context, ReiseScreen(reise: r, aufschreiben: 'Begegnung festhalten'));
    if (weg != null && mounted) await _schreibe(r.id, weg: weg);
  }

  Future<void> _schreibe(String reise,
      {List<String> weg = const [], ReiseNotiz? n}) async {
    final neu = await oeffneTeil<bool>(
        context,
        ReiseNotizScreen(
          titel: n == null ? 'Deine Begegnung' : _name(n),
          einleitung: 'Halte fest, wer dir begegnet ist. War niemand da? Auch '
              'das darfst du aufschreiben. Oft zeigt sich beim zweiten oder '
              'dritten Mal etwas.',
          ablage: geistfuehrerAblage,
          felder: _felder,
          reise: reise,
          weg: weg,
          notiz: n,
        ));
    if (neu ?? false) await _lade();
  }

  static String _name(ReiseNotiz n) =>
      n.feld('name').isEmpty ? 'Ohne Namen' : n.feld('name');

  static Reise? _landschaft(ReiseNotiz n) =>
      geistfuehrerReisen.where((r) => r.id == n.reise).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final notizen = _notizen;
    final wieder = wiederkehrende(notizen ?? const []);
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: 'Geistführer treffen',
        children: [
          const KopfFoto('energie/geistfuehrer/kopf.webp',
              'Lichtung im Nebel, auf die ein schmaler Weg führt'),
          const SizedBox(height: 16),
          const Text(
              'Engel, Ahne, Krafttier oder innere Stimme: Fast überall kennen '
              'Menschen einen Begleiter, den man in der Stille treffen kann. '
              'Such dir eine Landschaft aus und schau, wer kommt.',
              style: geburtText),
          const WissenTitel('Wohin möchtest du gehen?'),
          for (final r in geistfuehrerReisen)
            TeilZeile(
              bild: r.bild,
              titel: r.titel,
              text: '${r.kurz} Etwa ${r.minuten} Minuten.',
              onTap: () => _reise(r),
            ),
          const WissenTitel('Deine Begegnungen'),
          if (notizen == null)
            const WissenLaden('Deine Galerie wird geöffnet …')
          else ...[
            if (notizen.isEmpty)
              const Text(
                  'Noch ist niemand hier. Nach einer Reise kannst du festhalten, '
                  'wer dir begegnet ist.',
                  style: geburtKlein),
            for (final w in wieder)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('${w.key} ist dir schon ${w.value}-mal begegnet.',
                    style: geburtText),
              ),
            for (final n in _alle ? notizen : notizen.take(6))
              TeilZeile(
                bild: _landschaft(n)?.bild,
                icon: Icons.person_outline,
                titel: _name(n),
                text: [
                  datumLang(n.am),
                  if (n.feld('gestalt').isNotEmpty) _kurz(n.feld('gestalt')),
                  if (n.feld('botschaft').isNotEmpty)
                    '„${_kurz(n.feld('botschaft'))}“',
                ].join('\n'),
                onTap: () => _schreibe(n.reise, n: n),
              ),
            if (!_alle && notizen.length > 6)
              TextButton(
                style: teilLeise,
                onPressed: () => setState(() => _alle = true),
                child: Text('Alle ${notizen.length} zeigen'),
              ),
            TextButton.icon(
              style: teilLeise,
              onPressed: () => _schreibe(''),
              icon: const Icon(Icons.edit_note, size: 20),
              label: const Text('Begegnung aus Traum oder Alltag'),
            ),
          ],
          const WissenTitel('Was die Überlieferungen sagen'),
          for (final l in fuehrerLehren)
            TeilZeile(
              titel: l.titel,
              text: l.quellen.first.name,
              onTap: () => oeffneTeil<void>(context, FuehrerLehreScreen(l)),
            ),
          const WissenTitel('Verwandte Reisen'),
          TeilZeile(
            icon: Icons.landscape,
            titel: 'Schamanen-Reise',
            text: 'Mit der Trommel in die untere oder obere Welt',
            onTap: () => openSpiritTool?.call(context, 'Schamanen-Reise'),
          ),
          TeilZeile(
            icon: Icons.pets_outlined,
            titel: 'Krafttiere',
            text: 'Wenn dir ein Tier begegnet ist: Wofür steht es?',
            onTap: () => openSpiritTool?.call(context, 'Krafttiere'),
          ),
          const WissenTitel('Das heißt für dich'),
          const Text(
              'Ein guter Begleiter macht dich freier, nicht kleiner. Er droht '
              'nicht, drängt nicht und verlangt kein Geld. Prüf jede Botschaft: '
              'Tut sie dir und anderen gut? Wenn nicht, lass sie stehen.',
              style: geburtText),
          const WissenTitel('Das kannst du heute tun'),
          const Text(
              'Stell dir vor dem Einschlafen eine Frage und leg Stift und Papier '
              'bereit. Schreib morgens das erste Bild auf, das dir einfällt.',
              style: geburtText),
          const SizedBox(height: 14),
          const OffenHinweis('Deine Begegnungen liegen nur auf diesem Handy. '
              'Hörst du auch im Alltag Stimmen, die dir Befehle geben oder '
              'Angst machen, sprich bitte bald mit einer Ärztin oder einem '
              'Arzt.'),
        ],
      ),
    );
  }

  static String _kurz(String s) {
    final t = s.replaceAll('\n', ' ');
    return t.length > 80 ? '${t.substring(0, 78)} …' : t;
  }
}

class FuehrerLehreScreen extends StatelessWidget {
  const FuehrerLehreScreen(this.lehre, {super.key});
  final FuehrerLehre lehre;

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: lehre.titel,
          children: [
            Text(lehre.text, style: geburtText),
            const SizedBox(height: 14),
            for (final q in lehre.quellen) QuelleLink(q.name, q.url),
          ],
        ),
      );
}
