// Signs in everyday life: note them quickly, look up what traditions say and
// see the patterns in the own entries.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/akten_modell.dart';
import '../../../data/energie/zeichen_lexikon.dart';
import '../../../services/energie/zeichen_muster.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fruehere_leben_teile_screen.dart';
import 'zeichen_eintrag_screen.dart';
import 'zeichen_lexikon_screen.dart';

class ZeichenScreen extends StatefulWidget {
  const ZeichenScreen({super.key});

  @override
  State<ZeichenScreen> createState() => _ZeichenScreenState();
}

class _ZeichenScreenState extends State<ZeichenScreen> {
  List<ZeichenEintrag>? _eintraege;
  List<ZeichenEintrag> _alte = const [];
  bool _alle = false;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    try {
      final e = await zeichenAblage.alle()
        ..sort((a, b) => b.am.compareTo(a.am));
      final da = {for (final x in e) x.id};
      final alte = [
        for (final x in await alteZufaelle())
          if (!da.contains(x.id)) x,
      ];
      if (!mounted) return;
      setState(() {
        _eintraege = e;
        _alte = alte;
      });
    } catch (e) {
      debugPrint('signs not loaded: $e');
      if (mounted) setState(() => _eintraege ??= const []);
    }
  }

  Future<void> _eintrag({ZeichenEintrag? e, ZeichenArt? art}) async {
    await oeffneTeil<void>(context, ZeichenEintragScreen(eintrag: e, art: art));
    await _lade();
  }

  Future<void> _uebernimm() async {
    var neu = -1;
    try {
      neu = await zeichenAblage.uebernimm(_alte);
    } catch (e) {
      debugPrint('old signs not taken over: $e');
    }
    if (!mounted) return;
    sagKurz(
        context, neu < 0 ? nichtGespeichert : '$neu Einträge übernommen.');
    await _lade();
  }

  @override
  Widget build(BuildContext context) {
    final e = _eintraege;
    final muster = zeichenMuster(e ?? const []);
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: 'Zeichen im Alltag',
        children: [
          const KopfFoto('energie/zeichen/kopf.webp',
              'Weiße Feder auf einem Waldweg im Morgenlicht'),
          const SizedBox(height: 16),
          const Text(
              'Eine Feder auf dem Weg, dieselbe Zahl auf der Uhr, ein Lied im '
              'richtigen Moment. Halte es fest, bevor es verfliegt. Mit der Zeit '
              'siehst du, was sich wiederholt.',
              style: geburtText),
          const WissenTitel('Was ist dir begegnet?'),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (final a in ZeichenArt.values)
              OutlinedButton(
                style: teilRahmen,
                onPressed: () => _eintrag(art: a),
                child: Text(a.titel, style: const TextStyle(fontSize: 16)),
              ),
          ]),
          const WissenTitel('Deine Zeichen'),
          if (e == null)
            const WissenLaden('Deine Zeichen werden geöffnet …')
          else if (e.isEmpty)
            const Text(
                'Noch nichts notiert. Tippe oben auf eine Art und schreib zwei '
                'Worte dazu.',
                style: geburtKlein)
          else ...[
            for (final x in _alle ? e : e.take(5))
              TeilZeile(
                icon: Icons.star_rounded,
                titel: x.was,
                text: '${x.art.titel}, ${datumLang(x.am)} um ${uhrzeit(x.am)}',
                onTap: () => _eintrag(e: x),
              ),
            if (!_alle && e.length > 5)
              TextButton(
                style: teilLeise,
                onPressed: () => setState(() => _alle = true),
                child: Text('Alle ${e.length} zeigen'),
              ),
          ],
          if (_alte.isNotEmpty)
            TextButton.icon(
              style: teilLeise,
              onPressed: _uebernimm,
              icon: const Icon(Icons.history, size: 20),
              label: Text(
                  '${_alte.length} Einträge aus dem Zufalls-Tagebuch '
                  'übernehmen'),
            ),
          const WissenTitel('Dein Muster'),
          if (muster.isEmpty)
            Text(
                'Ab $zeichenMindestens Einträgen zählt die App für dich aus: '
                'Tageszeit, Wochentag, Mond und Wiederholungen. Du hast '
                '${e?.length ?? 0}.',
                style: geburtKlein)
          else ...[
            for (final m in muster)
              TeilKarte(children: [
                Text(m.titel, style: teilMarke),
                const SizedBox(height: 4),
                Text(m.text, style: geburtText),
              ]),
            const Text(
                'Gerechnet wird nur mit deinen Einträgen. Die Zahlen sagen, was '
                'sich häuft. Was es bedeutet, weißt nur du.',
                style: geburtKlein),
          ],
          const WissenTitel('Was sagen die Überlieferungen?'),
          TeilZeile(
            icon: Icons.menu_book,
            titel: 'Zeichen-Lexikon',
            text: '${zeichenLexikon.length} Zeichen und wer was darin sieht',
            onTap: () =>
                oeffneTeil<void>(context, const ZeichenLexikonScreen()),
          ),
          const TeilAbschnitt(
            'Zufall oder Fügung?',
            'C. G. Jung fand für solche Momente das Wort Synchronizität. Zwei '
                'Dinge treffen zusammen, keines ist die Ursache des anderen, '
                'und doch spürst du einen Sinn. Mit dem Physiker Wolfgang Pauli '
                'dachte er jahrelang darüber nach.\n\n'
                'Die Psychologie kennt dazu die Häufigkeitstäuschung: Was dir '
                'einmal aufgefallen ist, siehst du danach überall. Beides '
                'schließt sich nicht aus. Auch wenn dein Blick das Zeichen '
                'findet, sagt es etwas über dich.',
            quellen: [
              AktenQuelle('Wikipedia: Synchronicity',
                  'https://en.wikipedia.org/wiki/Synchronicity'),
              AktenQuelle('Wikipedia: Frequency illusion',
                  'https://en.wikipedia.org/wiki/Frequency_illusion'),
            ],
          ),
          const WissenTitel('Das heißt für dich'),
          const Text(
              'Ein Zeichen ist eine Einladung, kurz stehen zu bleiben. Es nimmt '
              'dir keine Entscheidung ab.',
              style: geburtText),
          const WissenTitel('Das kannst du heute tun'),
          const Text(
              'Geh zehn Minuten ohne Handy nach draußen. Notiere danach das '
              'Erste, das dir aufgefallen ist.',
              style: geburtText),
          const SizedBox(height: 14),
          const OffenHinweis('Deine Zeichen liegen nur auf diesem Handy. Machen '
              'dir Zeichen Angst oder scheinen sie dir Befehle zu geben, sprich '
              'bitte mit einer Ärztin oder einem Arzt.'),
        ],
      ),
    );
  }
}
