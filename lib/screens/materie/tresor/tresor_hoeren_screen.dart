// Listening to a whole file: what it is about, the chapters and the
// exhibits, read one after the other by the voice the bedtime stories use.
// Goes on when the screen turns dark; parts can be skipped, the speed set.

import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_hoeren.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../data/tresor/tresor_stuecke.dart';
import '../../../services/energie/einschlafreisen_stimme.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'tresor_bausteine.dart';
import 'tresor_raum.dart';

class TresorHoerenScreen extends StatefulWidget {
  const TresorHoerenScreen(this.akte,
      {super.key, this.service, this.stuecke, this.start = 0});
  final TresorAkte akte;
  final TresorService? service;

  /// Fixed exhibits for preview pictures; skips the database and the voice.
  final List<TresorStueck>? stuecke;
  final int start;

  bool get vorschau => stuecke != null;

  @override
  State<TresorHoerenScreen> createState() => _TresorHoerenScreenState();
}

class _TresorHoerenScreenState extends State<TresorHoerenScreen> {
  RuheStimme? _stimme;
  List<TresorHoerTeil> _teile = const [];
  bool _laedt = true;
  String? _hinweis;
  late int _teil = widget.start;
  int _stueck = 0;
  bool _spielt = false;
  double _tempo = 1.0;
  int _runde = 0;

  String get _merkSchluessel => 'tresor_hoeren_${widget.akte.id}';

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    var stuecke = widget.stuecke ?? const <TresorStueck>[];
    if (!widget.vorschau) {
      try {
        stuecke = await (widget.service ?? TresorService.instance)
            .stuecke(widget.akte.id);
      } on TresorFehler {
        _hinweis = 'Die Beweisstücke laden gerade nicht. Du hörst die Akte '
            'ohne sie.';
      }
      try {
        final prefs = await SharedPreferences.getInstance();
        final g = prefs.getStringList(_merkSchluessel);
        if (g != null && g.length == 3) {
          _teil = int.tryParse(g[0]) ?? 0;
          _stueck = int.tryParse(g[1]) ?? 0;
          _tempo = double.tryParse(g[2]) ?? 1.0;
        }
      } catch (_) {
        // Starts at the beginning.
      }
    }
    if (!mounted) return;
    final teile = tresorHoerfassung(widget.akte, stuecke);
    setState(() {
      _teile = teile;
      _laedt = false;
      if (_teil >= teile.length) {
        _teil = 0;
        _stueck = 0;
      }
    });
  }

  Future<void> _merken() async {
    if (widget.vorschau) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
          _merkSchluessel, ['$_teil', '$_stueck', '$_tempo']);
    } catch (_) {
      // Only the place to go on from is lost.
    }
  }

  RuheStimme get _s =>
      _stimme ??= RuheStimme(tempo: tresorStimmTempo(_tempo));

  Future<void> _lauf() async {
    final runde = ++_runde;
    final stimme = _s..tempo = tresorStimmTempo(_tempo);
    stimme.wach();
    while (mounted && runde == _runde && _teil < _teile.length) {
      final stuecke = tresorSprechStuecke(_teile[_teil].text);
      while (_stueck < stuecke.length) {
        final ende = await stimme.lies(stuecke[_stueck]);
        if (!mounted || runde != _runde) return;
        if (ende == LeseEnde.keineStimme) {
          stimme.ruhe();
          setState(() {
            _spielt = false;
            _hinweis = 'Dein Handy hat gerade keine deutsche Stimme. Du '
                'findest sie in den Einstellungen unter Sprachausgabe.';
          });
          return;
        }
        if (ende == LeseEnde.abgebrochen) return;
        setState(() => _stueck++);
        unawaited(_merken());
      }
      setState(() {
        _teil++;
        _stueck = 0;
      });
      unawaited(_merken());
    }
    if (!mounted || runde != _runde) return;
    stimme.ruhe();
    setState(() {
      _spielt = false;
      _teil = 0;
      _stueck = 0;
    });
    unawaited(_merken());
  }

  void _spielen() {
    if (_teile.isEmpty || widget.vorschau) return;
    setState(() {
      _spielt = true;
      _hinweis = null;
    });
    unawaited(_lauf());
  }

  void _pause() {
    _runde++;
    _stimme?.ruhe();
    setState(() => _spielt = false);
    unawaited(_merken());
  }

  void _gehe(int teil) {
    if (teil < 0 || teil >= _teile.length) return;
    _runde++;
    _stimme?.schweig();
    setState(() {
      _teil = teil;
      _stueck = 0;
    });
    unawaited(_merken());
    if (_spielt) unawaited(_lauf());
  }

  void _setzeTempo(double t) {
    setState(() => _tempo = t);
    unawaited(_merken());
    // The new speed counts from the sentence being read.
    if (_spielt) {
      _runde++;
      _stimme?.schweig();
      unawaited(_lauf());
    }
  }

  @override
  void dispose() {
    _runde++;
    _stimme?.dispose();
    super.dispose();
  }

  String _tempoText(double t) {
    final s = '$t';
    return '${(s.endsWith('.0') ? s.substring(0, s.length - 2) : s).replaceAll('.', ',')}×';
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.akte;
    final teil = _teil < _teile.length ? _teile[_teil] : null;
    final minuten = (_teile.fold<double>(
                0, (a, t) => a + tresorSprechDauer(t.text)) /
            60 /
            _tempo)
        .ceil();
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Akte anhören',
      grund: tresorGrund,
      children: [
        Text(e.titel, style: verborgenName.copyWith(fontSize: 21, height: 1.3)),
        const SizedBox(height: 6),
        Text(
            _laedt
                ? 'Die Akte wird vorbereitet …'
                : '${_teile.length} Teile, etwa $minuten Minuten. Gelesen von '
                    'der Stimme deines Handys. Läuft weiter, wenn der '
                    'Bildschirm dunkel wird.',
            style: verborgenSub),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xCC120D08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x55EBBE3A)),
          ),
          child: Column(children: [
            Semantics(
              liveRegion: true,
              child: Text(
                  teil == null
                      ? 'Bereit'
                      : 'Teil ${_teil + 1} von ${_teile.length}: ${teil.titel}',
                  textAlign: TextAlign.center,
                  style: verborgenName.copyWith(color: verborgenGold)),
            ),
            const SizedBox(height: 10),
            if (teil != null)
              LinearProgressIndicator(
                value: _teile.isEmpty ? 0 : (_teil + 0.0) / _teile.length,
                color: verborgenGold,
                backgroundColor: const Color(0x33FFFFFF),
              ),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconButton(
                tooltip: 'Teil zurück',
                iconSize: 34,
                color: Colors.white,
                onPressed: _teil > 0 ? () => _gehe(_teil - 1) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 72,
                height: 72,
                child: FilledButton(
                  onPressed: _laedt || _teile.isEmpty
                      ? null
                      : (_spielt ? _pause : _spielen),
                  style: FilledButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: EdgeInsets.zero,
                      backgroundColor: verborgenGold,
                      foregroundColor: const Color(0xFF1A140D)),
                  child: Icon(
                      _spielt ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      size: 40,
                      semanticLabel: _spielt ? 'Pause' : 'Abspielen'),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                tooltip: 'Nächster Teil',
                iconSize: 34,
                color: Colors.white,
                onPressed:
                    _teil + 1 < _teile.length ? () => _gehe(_teil + 1) : null,
                icon: const Icon(Icons.skip_next),
              ),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              const Icon(Icons.speed_rounded, color: Colors.white70, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final t in tresorHoerTempi)
                    ChoiceChip(
                      label: Text(_tempoText(t)),
                      tooltip: 'Tempo ${_tempoText(t)}',
                      selected: _tempo == t,
                      onSelected: (_) => _setzeTempo(t),
                    ),
                ]),
              ),
            ]),
          ]),
        ),
        if (_hinweis != null) ...[
          const SizedBox(height: 12),
          Text(_hinweis!, style: verborgenText.copyWith(color: tresorGelb)),
        ],
        const SizedBox(height: 18),
        Text('Inhalt', style: verborgenName.copyWith(color: verborgenGold)),
        const SizedBox(height: 6),
        for (var i = 0; i < _teile.length; i++) _zeile(i),
      ],
    );
  }

  Widget _zeile(int i) {
    final t = _teile[i];
    final an = i == _teil;
    final min = (tresorSprechDauer(t.text) / 60 / _tempo).ceil();
    return Semantics(
      button: true,
      selected: an,
      label: 'Teil ${i + 1}: ${t.titel}, etwa $min Minuten',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _gehe(i),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            color: an ? const Color(0x26EBBE3A) : const Color(0x99120D08),
            borderRadius: BorderRadius.circular(10),
            border: Border(
                left: BorderSide(
                    color: an ? verborgenGold : Colors.transparent, width: 3)),
          ),
          child: Row(children: [
            SizedBox(
              width: 30,
              child: Text('${i + 1}',
                  style: verborgenSub.copyWith(
                      color: an ? verborgenGold : null,
                      fontWeight: FontWeight.w700)),
            ),
            Expanded(
              child: Text(t.titel,
                  style: verborgenText.copyWith(
                      fontWeight: an ? FontWeight.w700 : FontWeight.w400)),
            ),
            Text('$min Min.', style: verborgenSub),
            if (an && _spielt) ...[
              const SizedBox(width: 8),
              const Icon(Icons.graphic_eq_rounded,
                  color: verborgenGold, size: 20),
            ],
          ]),
        ),
      ),
    );
  }
}
