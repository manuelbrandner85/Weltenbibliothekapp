// Earlier lives: a long guided journey, a private journal of what was seen
// and documented cases, each told from both sides.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/fruehere_leben_bilder.dart';
import '../../../data/energie/fruehere_leben_faelle.dart';
import '../../../data/energie/fruehere_leben_wege.dart';
import '../../../services/eigene_worte.dart';
import '../../../services/energie/fruehere_leben_ablage.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart';
import 'fruehere_leben_notiz_screen.dart';
import 'fruehere_leben_reise_screen.dart';
import 'fruehere_leben_teile_screen.dart';

const _felder = [
  NotizFeld('titel', 'Überschrift', 'Zum Beispiel: Das Haus am Fluss',
      zeilen: 1),
  NotizFeld('ort', 'Wo und wann war es?',
      'Landschaft, Haus, Jahreszeit, ungefähre Zeit'),
  NotizFeld('person', 'Wer warst du in dem Bild?',
      'Kleidung, Hände, Alter, ein Name, falls einer kam'),
  NotizFeld('erlebt', 'Was hast du gesehen und gespürt?',
      'Schreib es so auf, wie es kam. Es muss nicht zusammenpassen.',
      zeilen: 5),
  NotizFeld('botschaft', 'Welche Botschaft hast du mitgenommen?',
      'Ein Satz, ein Bild, ein Gegenstand'),
  NotizFeld('heute', 'Was hat das mit deinem Leben heute zu tun?',
      'Kennst du dieses Gefühl? Wo begegnet es dir gerade?',
      zeilen: 3),
];

class FruehereLebenScreen extends StatefulWidget {
  const FruehereLebenScreen({super.key});

  @override
  State<FruehereLebenScreen> createState() => _FruehereLebenScreenState();
}

class _FruehereLebenScreenState extends State<FruehereLebenScreen> {
  List<ReiseNotiz>? _notizen;
  bool _alle = false;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    try {
      final n = await fruehereLebenAblage.alle();
      if (mounted) setState(() => _notizen = n);
    } catch (e) {
      debugPrint('past life journal not loaded: $e');
      if (mounted) setState(() => _notizen = const []);
    }
  }

  Future<void> _reise() async {
    final weg = await oeffneTeil<List<String>>(
        context,
        const ReiseScreen(
            reise: frueheresLebenReise, aufschreiben: 'Aufschreiben'));
    if (weg != null && mounted) await _schreibe(weg: weg);
  }

  Future<void> _schreibe({List<String> weg = const [], ReiseNotiz? n}) async {
    final neu = await oeffneTeil<bool>(
        context,
        ReiseNotizScreen(
          titel: n == null ? 'Was du gesehen hast' : 'Dein Eintrag',
          einleitung: 'Schreib gleich auf, was noch da ist. Kurze Stichworte '
              'genügen. Leere Felder darfst du leer lassen.',
          ablage: fruehereLebenAblage,
          felder: _felder,
          reise: frueheresLebenReise.id,
          weg: weg,
          notiz: n,
        ));
    if (neu ?? false) await _lade();
  }

  @override
  Widget build(BuildContext context) {
    final notizen = _notizen;
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: 'Frühere Leben',
        children: [
          const KopfFoto('energie/fruehere_leben/kopf.webp',
              'Alte Steintreppe, die zu einer Holztür hinabführt'),
          const SizedBox(height: 16),
          const Text(
              'Hinduismus, Buddhismus und die Drusen lehren, dass ein Mensch '
              'schon einmal gelebt hat. Belegt ist das nicht. Diese Reise '
              'führt dich ruhig zu einem inneren Bild. Ob du es als '
              'Erinnerung, als Gleichnis deiner Seele oder als Fantasie '
              'verstehst, entscheidest du.',
              style: geburtText),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: teilKnopf,
            onPressed: _reise,
            icon: const Icon(Icons.play_arrow_rounded, size: 22),
            label: const Text('Zur geführten Reise'),
          ),
          const WissenTitel('Dein Reisetagebuch'),
          if (notizen == null)
            const WissenLaden('Dein Tagebuch wird geöffnet …')
          else ...[
            if (notizen.isEmpty)
              const Text(
                  'Noch leer. Nach der Reise kannst du hier festhalten, was du '
                  'gesehen hast.',
                  style: geburtKlein),
            for (final n in _alle ? notizen : notizen.take(5))
              TeilZeile(
                icon: Icons.auto_stories_outlined,
                titel: n.feld('titel').isEmpty
                    ? 'Reise vom ${datumLang(n.am)}'
                    : n.feld('titel'),
                text: _kurz(n),
                onTap: () => _schreibe(n: n),
              ),
            if (!_alle && notizen.length > 5)
              TextButton(
                style: teilLeise,
                onPressed: () => setState(() => _alle = true),
                child: Text('Alle ${notizen.length} zeigen'),
              ),
            TextButton.icon(
              style: teilLeise,
              onPressed: _schreibe,
              icon: const Icon(Icons.edit_note, size: 20),
              label: const Text('Ohne Reise etwas aufschreiben'),
            ),
          ],
          const WissenTitel('Menschen, die sich erinnerten'),
          const Text(
              'Du liest zuerst, was die Beteiligten erzählen. Danach, was '
              'Prüfer und Kritiker sagen, und was offen bleibt.',
              style: geburtKlein),
          for (final f in lebensFaelle)
            TeilZeile(
              titel: f.name,
              text: f.kurz,
              onTap: () => oeffneTeil<void>(context, LebensFallScreen(f)),
            ),
          const TeilAbschnitt('Wer forscht dazu?', lebensForschung,
              quellen: lebensForschungQuellen),
          if (lebensFallBilder['forschung'] case final foto?) ...[
            const SizedBox(height: 14),
            AktenBildKarte(WBWorld.energie, foto),
          ],
          const WissenTitel('Das heißt für dich'),
          if (_letzte(notizen) case (final feld, final zitat)) ...[
            Text(
                feld == 'heute'
                    ? 'Nach deiner letzten Reise hast du geschrieben, was das '
                        'mit heute zu tun hat: „$zitat“'
                    : 'Aus deiner letzten Reise hast du mitgenommen: „$zitat“',
                style: geburtText),
            const SizedBox(height: 8),
          ],
          const Text(
              'Nimm die Bilder ernst, aber nicht wörtlich. Sie sind kein Beweis '
              'für ein früheres Leben, wichtig ist, was sie in dir berühren. '
              'Triff wegen einer Rückführung keine großen Entscheidungen und '
              'gib niemandem die Schuld für ein altes Leben.',
              style: geburtText),
          const WissenTitel('Das kannst du heute tun'),
          Text(
              switch (_letzte(notizen)) {
                ('heute', final zitat) =>
                    'Achte heute darauf, wo dir das Gefühl aus „$zitat“ '
                        'begegnet. Schreib abends einen Satz dazu.',
                (_, final zitat) =>
                    'Frag dich heute: Was in meinem jetzigen Leben passt zu '
                        '„$zitat“? Schreib die Antwort in dein Tagebuch.',
                null =>
                  'Such ein Land oder eine Zeit aus, die dich schon immer '
                      'angezogen hat. Schreib drei Sätze: Was zieht mich '
                      'daran an? Lies sie in einer Woche noch einmal.',
              },
              style: geburtText),
          const SizedBox(height: 14),
          const OffenHinweis('Dein Tagebuch liegt nur auf diesem Handy. Die '
              'Reise ersetzt keine Therapie.'),
        ],
      ),
    );
  }

  /// Field and own words of the newest note that has some, else null.
  (String, String)? _letzte(List<ReiseNotiz>? notizen) {
    if (notizen == null || notizen.isEmpty) return null;
    final n = notizen.first;
    for (final k in const ['heute', 'botschaft', 'erlebt']) {
      final t = n.feld(k).trim();
      if (t.isNotEmpty) return (k, kuerzeZitat(t, max: 140));
    }
    return null;
  }

  String _kurz(ReiseNotiz n) {
    for (final k in const ['botschaft', 'erlebt', 'ort', 'person', 'heute']) {
      if (n.feld(k).isNotEmpty) {
        final t = n.feld(k).replaceAll('\n', ' ');
        return t.length > 90 ? '${t.substring(0, 88)} …' : t;
      }
    }
    return datumLang(n.am);
  }
}

/// One documented case.
class LebensFallScreen extends StatelessWidget {
  const LebensFallScreen(this.fall, {super.key});
  final LebensFall fall;

  @override
  Widget build(BuildContext context) {
    final bild = lebensFallBilder[fall.id];
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: fall.name,
        children: [
          Text(fall.wann, style: teilMarke),
          const SizedBox(height: 10),
          if (bild != null) ...[
            AktenBildKarte(WBWorld.energie, bild),
            const SizedBox(height: 14),
          ],
          TeilAbschnitt('Was die Beteiligten erzählen', fall.erzaehlt),
          TeilAbschnitt('Was Prüfer und Kritiker sagen', fall.offiziell),
          const WissenTitel('Was offen bleibt'),
          for (final o in fall.offen)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(o, style: geburtText),
            ),
          const SizedBox(height: 8),
          for (final q in fall.quellen) QuelleLink(q.name, q.url),
        ],
      ),
    );
  }
}
