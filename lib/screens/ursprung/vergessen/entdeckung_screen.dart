// Verworfene Entdeckungen: first guess whether a claim was confirmed or
// disproved, then read the story and the original papers.

import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/ursprung/vergessen/fund.dart';
import '../../../data/ursprung/vergessen/verworfene_entdeckungen.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fund_screen.dart';
import 'fund_teile.dart';

class EntdeckungRatenScreen extends StatefulWidget {
  const EntdeckungRatenScreen({super.key, this.zufall});

  /// Fixed order for tests.
  final math.Random? zufall;

  @override
  State<EntdeckungRatenScreen> createState() => _EntdeckungRatenScreenState();
}

class _EntdeckungRatenScreenState extends State<EntdeckungRatenScreen> {
  late final math.Random _zufall = widget.zufall ?? math.Random();
  late List<Fund> _stapel = [...verworfeneEntdeckungen]..shuffle(_zufall);
  int _i = 0;
  int _richtig = 0;

  /// The guess for the current claim, null while it is open.
  bool? _wahl;

  void _rate(bool bestaetigtGetippt) => setState(() {
        _wahl = bestaetigtGetippt;
        if (bestaetigtGetippt == bestaetigt.contains(_stapel[_i].id)) {
          _richtig++;
        }
      });

  void _weiter() => setState(() {
        _i++;
        _wahl = null;
      });

  void _neu() => setState(() {
        _stapel = [...verworfeneEntdeckungen]..shuffle(_zufall);
        _i = 0;
        _richtig = 0;
        _wahl = null;
      });

  void _lies(Fund f) => Navigator.push<void>(
      context, MaterialPageRoute(builder: (_) => FundScreen(f)));

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: 'Verworfene Entdeckungen',
        children: [
          if (_i < _stapel.length) ..._frage(_stapel[_i]) else ..._ende(),
          const SizedBox(height: 12),
          const WissenTitel('Nach dem Raten alles nachlesen'),
          WBLinkRow(
            accent: fundAkzent(context),
            link: WBTodayLink(
              icon: Icons.menu_book_rounded,
              label: 'Alle ${verworfeneEntdeckungen.length} Geschichten',
              sub: 'Mit den Arbeiten von damals im Original',
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                    builder: (_) => const EntdeckungListeScreen()),
              ),
            ),
          ),
        ],
      );

  List<Widget> _frage(Fund f) {
    final akzent = fundAkzent(context);
    final wahl = _wahl;
    final wahr = bestaetigt.contains(f.id);
    return [
      Text('Behauptung ${_i + 1} von ${_stapel.length}, $_richtig richtig',
          style: fundLeise),
      const SizedBox(height: 8),
      Text(f.titel,
          style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              height: 1.25,
              fontWeight: FontWeight.w600)),
      Text(f.zeit, style: TextStyle(color: akzent, fontSize: 15)),
      const SizedBox(height: 8),
      Text(f.kurz, style: fundText),
      const SizedBox(height: 16),
      if (wahl == null) ...[
        const Text('Was wurde daraus?', style: fundLeise),
        const SizedBox(height: 8),
        Wrap(spacing: 10, runSpacing: 10, children: [
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(140, 52)),
            onPressed: () => _rate(true),
            icon: const Icon(Icons.check_circle_outline, size: 19),
            label: const Text('Bestätigt'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(140, 52)),
            onPressed: () => _rate(false),
            icon: const Icon(Icons.cancel_outlined, size: 19),
            label: const Text('Verworfen'),
          ),
        ]),
      ] else ...[
        Semantics(
          liveRegion: true,
          child: Text(
            '${wahl == wahr ? 'Richtig.' : 'Nein.'} '
            'Spätere Nachprüfungen haben sie '
            '${wahr ? '' : 'nicht '}bestätigt.',
            style: TextStyle(
                color: akzent, fontSize: 20, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 6),
        Text(f.abschnitte.last.text, style: fundText),
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 10, children: [
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(140, 52)),
            onPressed: _weiter,
            child: Text(
                _i == _stapel.length - 1 ? 'Ergebnis' : 'Nächste Behauptung'),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(140, 52)),
            onPressed: () => _lies(f),
            child: const Text('Ganze Geschichte'),
          ),
        ]),
      ],
    ];
  }

  List<Widget> _ende() => [
        Text('$_richtig von ${_stapel.length} richtig',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        const Text(
            'Spott war nie ein Beweis, in keine Richtung. Entschieden haben '
            'am Ende immer neue Messungen, die andere wiederholen konnten.',
            style: fundText),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(140, 52)),
          onPressed: _neu,
          child: const Text('Noch einmal'),
        ),
      ];
}

class EntdeckungListeScreen extends StatelessWidget {
  const EntdeckungListeScreen({super.key});

  @override
  Widget build(BuildContext context) => FundListeScreen(
        titel: 'Bestätigt oder verworfen',
        einleitung: 'Erst die Ideen, die verlacht wurden und stimmten. '
            'Danach die, an die viele glaubten und die der Nachprüfung '
            'nicht standhielten.',
        funde: verworfeneEntdeckungen,
      );
}
