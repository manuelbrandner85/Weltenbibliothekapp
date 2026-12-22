// Hand gestures: a photo of each one, where it comes from and how to do it.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/practice_audio.dart';
import '../../services/spirit_praxis.dart';
import '../../widgets/spirit/stimmung_check.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_tabs.dart';

import '../../data/mudras.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../shared/akten/akten_screen.dart';
import 'jahreslauf/jahreslauf_teile.dart';
import '../../widgets/restriction_gate.dart';

class MudrasScreen extends StatelessWidget {
  const MudrasScreen({super.key});

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) => WBSubPage(
        world: WBWorld.energie,
        title: 'Mudras',
        children: [
          const AktenBildKarte(WBWorld.energie, mudraRolle),
          const Text(
            'Mudras sind Gesten mit den Händen. Du kennst sie von '
            'Buddha-Figuren, aus dem indischen Tanz und aus dem Yoga. Such dir '
            'eine aus und probier sie ein paar Atemzüge lang.',
            style: jlText,
          ),
          const SizedBox(height: 12),
          for (final m in mudras)
            JlBildZeile(
              bild: m.bild,
              titel: m.name,
              text: '${m.kurz}. ${m.sinn}',
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => MudraScreen(mudra: m)),
              ),
            ),
          const WissenTitel('Quellen'),
          for (final q in mudraQuellen) QuelleLink(q.name, q.url),
        ],
      );
}

class MudraScreen extends StatelessWidget {
  const MudraScreen({super.key, required this.mudra});
  final Mudra mudra;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.energie,
        title: mudra.name,
        children: [
          AktenBildKarte(WBWorld.energie, mudra.bild),
          Text(
            mudra.sinn,
            style: const TextStyle(
              color: jlGold,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(mudra.herkunft, style: jlSub),
          const WissenTitel('So geht es'),
          for (final (i, s) in mudra.schritte.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 28,
                    child: Text('${i + 1}.',
                        style: jlText.copyWith(color: jlGold)),
                  ),
                  Expanded(child: Text(s, style: jlText)),
                ],
              ),
            ),
          const WissenTitel('Halten mit Uhr'),
          MudraUhr(key: ValueKey('uhr_${mudra.name}'), mudra: mudra),
          JlAbschnitt('Wann sie passt', mudra.wann),
          JlAbschnitt('Woher sie kommt', mudra.geschichte),
          const SizedBox(height: 16),
          const Text(
            'Tut etwas weh, lass die Hände einfach offen liegen.',
            style: jlSub,
          ),
        ],
      );
}

/// Holding a mudra: a clock, a calm breath rhythm to follow and a gong at
/// the end.
class MudraUhr extends StatefulWidget {
  const MudraUhr({super.key, required this.mudra});
  final Mudra mudra;

  @override
  State<MudraUhr> createState() => _MudraUhrState();
}

class _MudraUhrState extends State<MudraUhr>
    with AutomaticKeepAliveClientMixin {
  static const _minuten = [3, 5, 10, 15];

  /// Seconds in and out.
  static const _ein = 4, _aus = 6;

  final _audio = PracticeAudio();
  int _wahl = 1;
  PracticeClock? _uhr;
  Timer? _takt;
  bool _einatmen = true;
  bool _fertig = false;
  int? _vorher;
  int? _nachher;
  int _gehalten = 0;

  @override
  bool get wantKeepAlive => _uhr != null;

  @override
  void dispose() {
    _takt?.cancel();
    _audio.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final v = await frageStimmung(context, vorher: true);
    if (!mounted) return;
    setState(() {
      _vorher = v;
      _nachher = null;
      _fertig = false;
      _uhr = PracticeClock(Duration(minutes: _minuten[_wahl]))..start();
    });
    updateKeepAlive();
    _audio.begin();
    _audio.strike().ignore();
    _takt?.cancel();
    _takt = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  void _tick() {
    final uhr = _uhr;
    if (!mounted || uhr == null || !uhr.running) return;
    if (uhr.secondsLeft() <= 0) {
      _ende();
      return;
    }
    final ein = uhr.elapsed() % (_ein + _aus) < _ein;
    if (ein != _einatmen) HapticFeedback.selectionClick();
    setState(() => _einatmen = ein);
  }

  void _pause() {
    final uhr = _uhr;
    if (uhr == null) return;
    setState(() {
      if (uhr.running) {
        uhr.pause();
        _audio.hush();
      } else {
        uhr.start();
        _audio.begin();
      }
    });
  }

  Future<void> _ende() async {
    _takt?.cancel();
    final uhr = _uhr;
    final sek = uhr == null ? 0 : uhr.elapsed();
    uhr?.pause();
    _audio.finish().ignore();
    HapticFeedback.heavyImpact();
    setState(() {
      _fertig = true;
      _gehalten = sek;
      _uhr = null;
    });
    updateKeepAlive();
    final n = await frageStimmung(context, vorher: false);
    if (sek >= 30) {
      await SpiritPraxis.eintragen(
        werkzeug: 'Mudras',
        minuten: (sek / 60).round().clamp(1, 120),
        stimmungVorher: _vorher,
        stimmungNachher: n,
      );
    }
    if (mounted) setState(() => _nachher = n);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final uhr = _uhr;
    if (uhr != null) {
      final laeuft = uhr.running;
      return WBPanel(
        world: WBWorld.energie,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.mudra.name, style: jlSub),
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(
                laeuft
                    ? (_einatmen ? 'Einatmen' : 'Ausatmen')
                    : 'Pause',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: jlGold, fontSize: 24, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Noch ${clockText(uhr.secondsLeft())}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 40),
            ),
            const SizedBox(height: 4),
            const Text(
              'Hände ruhig halten. $_ein Sekunden ein, $_aus aus, ohne Druck.',
              textAlign: TextAlign.center,
              style: jlSub,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _pause,
                    child: Text(laeuft ? 'Pause' : 'Weiter'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _ende,
                    child: const Text('Beenden'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_fertig) ...[
          if (_vorher != null && _nachher != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                  'Stimmung vorher: ${stimmungName(_vorher)}. Jetzt: '
                  '${stimmungName(_nachher)}.',
                  style: jlSub),
            ),
          SpiritForYou(
            meaning: 'Du hast ${minutenText((_gehalten / 60).round().clamp(1, 120))} lang die Geste '
                '${widget.mudra.name} gehalten und ruhig geatmet. Sie steht '
                'für ${widget.mudra.sinn}.',
            today: 'Halte sie heute noch einmal ein paar Atemzüge lang. '
                'Passend: ${widget.mudra.wann}',
            question: 'Was hat sich in deinen Händen verändert?',
            source: 'Mudras',
          ),
          const SizedBox(height: 12),
        ],
        const Text(
          'Wähle, wie lange du die Geste hältst. Die App zeigt dir einen '
          'ruhigen Atem und schlägt am Ende den Gong.',
          style: jlText,
        ),
        const SizedBox(height: 10),
        WBTabs(
          world: WBWorld.energie,
          labels: [for (final m in _minuten) '$m Min'],
          selected: _wahl,
          onSelected: (i) => setState(() => _wahl = i),
        ),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: _start,
          child: Text(_fertig ? 'Noch einmal halten' : 'Halten starten'),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
