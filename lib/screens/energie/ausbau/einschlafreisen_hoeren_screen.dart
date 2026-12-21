// Plays one bedtime story paragraph by paragraph.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/einschlafreisen_katalog.dart';
import '../../../services/energie/einschlafreisen_stand.dart';
import '../../../services/energie/einschlafreisen_stimme.dart';
import '../../../services/practice_audio.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_ambient.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_tabs.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fruehere_leben_teile_screen.dart';

class EinschlafHoerenScreen extends StatefulWidget {
  const EinschlafHoerenScreen(this.geschichte,
      {super.key, this.stimme, this.dunkel = false});

  final EinschlafGeschichte geschichte;

  /// Only for tests and pictures.
  final RuheStimme? stimme;
  final bool dunkel;

  @override
  State<EinschlafHoerenScreen> createState() => _EinschlafHoerenScreenState();
}

class _EinschlafHoerenScreenState extends State<EinschlafHoerenScreen> {
  late final RuheStimme _stimme = widget.stimme ?? RuheStimme(tempo: 0.38);
  late final List<String> _absaetze = widget.geschichte.absaetze;
  late WBSound _klang = widget.geschichte.klang;
  late bool _dunkel = widget.dunkel;
  EinschlafStand _stand = const EinschlafStand();
  SchlafTimer _timer = SchlafTimer.geschichte;
  int _absatz = 0;
  bool _laeuft = false;
  bool _ohneStimme = false;

  /// The time is up: the paragraph is read to its end, then all is quiet.
  bool _ausklang = false;
  PracticeClock? _uhr;
  Timer? _tick;
  Timer? _warte;
  int _runde = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  @override
  void dispose() {
    _runde++;
    _tick?.cancel();
    _warte?.cancel();
    if (_dunkel) _leisten(sichtbar: true);
    _stimme.dispose();
    super.dispose();
  }

  Future<void> _lade() async {
    try {
      final s = await EinschlafStand.laden();
      if (!mounted) return;
      setState(() {
        _stand = s;
        if (!_laeuft && _absatz == 0) {
          _absatz = s
              .stelle(widget.geschichte.id)
              .clamp(0, _absaetze.length - 1);
        }
      });
    } catch (e) {
      debugPrint('bedtime bookmark not loaded: $e');
    }
  }

  void _merke() {
    _stand = _stand.bei(widget.geschichte.id, _absatz, _absaetze.length);
    unawaited(_stand.speichern().catchError((Object e) {
      debugPrint('bedtime bookmark not saved: $e');
      return false;
    }));
  }

  void _leisten({required bool sichtbar}) =>
      unawaited(SystemChrome.setEnabledSystemUIMode(
          sichtbar ? SystemUiMode.edgeToEdge : SystemUiMode.immersive));

  void _stelleDunkel(bool an) {
    _leisten(sichtbar: !an);
    setState(() => _dunkel = an);
  }

  int? get _uebrig => _uhr?.secondsLeft();

  void _stelleTimer(SchlafTimer t) {
    setState(() {
      _timer = t;
      _ausklang = false;
      _uhr = t.minuten == 0 ? null : PracticeClock(Duration(minutes: t.minuten));
      if (_laeuft) _uhr?.start();
    });
    _stimme.anteil(1);
  }

  void _sekunde() {
    final uebrig = _uebrig;
    if (uebrig == null) return;
    _stimme.anteil(schlafAnteil(uebrig));
    if (uebrig <= 0 && !_ausklang) {
      _ausklang = true;
      // The story may be over already and only the sound still playing.
      if (_absatz >= _absaetze.length) _halt();
    }
    if (mounted) setState(() {});
  }

  void _spiele() {
    if (_absatz >= _absaetze.length || _uebrig == 0) _stelleTimer(_timer);
    if (_absatz >= _absaetze.length) _absatz = 0;
    setState(() {
      _laeuft = true;
      _ausklang = false;
    });
    _stimme
      ..anteil(schlafAnteil(_uebrig))
      ..wach();
    _uhr?.start();
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _sekunde());
    unawaited(_spieleKlang());
    unawaited(_laufe());
  }

  Future<void> _spieleKlang() async {
    if (!await _stimme.klang(_klang, laut: 0.3) && mounted) {
      sagKurz(context, 'Der Klang braucht beim ersten Mal Internet.');
    }
  }

  void _halt() {
    _runde++;
    _tick?.cancel();
    _warte?.cancel();
    _uhr?.pause();
    _stimme.ruhe();
    _merke();
    if (mounted) setState(() => _laeuft = false);
  }

  Future<void> _stille(int sekunden) {
    final c = Completer<void>();
    _warte?.cancel();
    _warte = Timer(Duration(seconds: sekunden), c.complete);
    return c.future;
  }

  Future<void> _laufe() async {
    final runde = ++_runde;
    while (_absatz < _absaetze.length) {
      final text = _absaetze[_absatz];
      final ende = await _stimme.lies(text);
      if (!mounted || runde != _runde) return;
      if (ende == LeseEnde.keineStimme) {
        if (!_ohneStimme) setState(() => _ohneStimme = true);
        await _stille(leseSekunden(text));
        if (!mounted || runde != _runde) return;
      }
      setState(() => _absatz++);
      _merke();
      if (_ausklang) {
        _halt();
        return;
      }
      await _stille(3);
      if (!mounted || runde != _runde) return;
      if (_ausklang) {
        _halt();
        return;
      }
    }
    // The end. Without a timer the sound fades within a minute, with one it
    // plays on until the time is up.
    if (_uhr == null) {
      _uhr = PracticeClock(const Duration(minutes: 1))..start();
      _timer = SchlafTimer.geschichte;
    }
  }

  void _springe(int zu) {
    _runde++;
    _warte?.cancel();
    _stimme.schweig();
    // Back from the end: the fading minute no longer counts.
    if (_absatz >= _absaetze.length) _stelleTimer(_timer);
    setState(() => _absatz = zu.clamp(0, _absaetze.length - 1));
    _merke();
    if (_laeuft) unawaited(_laufe());
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: PopScope<Object?>(
          canPop: !_dunkel,
          onPopInvokedWithResult: (weg, _) {
            if (!weg) _stelleDunkel(false);
          },
          child: _dunkel ? _nacht() : _seite(),
        ),
      );

  Widget _nacht() => Scaffold(
        backgroundColor: Colors.black,
        body: Semantics(
          button: true,
          label: 'Bildschirm wieder hell machen',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _stelleDunkel(false),
            child: const SizedBox.expand(
              child: SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: ExcludeSemantics(
                      child: Text('Tippen macht es wieder hell',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Color(0xFF3A3634), fontSize: 15)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _seite() {
    final g = widget.geschichte;
    final uebrig = _uebrig;
    final fertig = _absatz >= _absaetze.length;
    final nr = fertig ? _absaetze.length : _absatz + 1;
    return WBSubPage(
      world: WBWorld.energie,
      title: g.titel,
      children: [
        KopfFoto(g.bild, g.bildText),
        const SizedBox(height: 16),
        Text(g.land, style: teilMarke),
        const SizedBox(height: 6),
        Text(g.kurz, style: geburtText),
        const SizedBox(height: 16),
        Wrap(
          spacing: 6,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IconButton(
              tooltip: 'Einen Absatz zurück',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: _absatz > 0 ? () => _springe(_absatz - 1) : null,
              icon: const Icon(Icons.replay_rounded),
            ),
            FilledButton.icon(
              style: teilKnopf,
              onPressed: _laeuft ? _halt : _spiele,
              icon: Icon(
                  _laeuft ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  size: 22),
              label: Text(_laeuft
                  ? 'Pause'
                  : fertig
                      ? 'Noch einmal'
                      : _absatz > 0
                          ? 'Weiterhören'
                          : 'Vorlesen'),
            ),
            IconButton(
              tooltip: 'Einen Absatz weiter',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: _absatz < _absaetze.length - 1
                  ? () => _springe(_absatz + 1)
                  : null,
              icon: const Icon(Icons.skip_next),
            ),
            TextButton.icon(
              style: teilLeise,
              onPressed: () => _stelleDunkel(true),
              icon: const Icon(Icons.dark_mode_outlined, size: 20),
              label: const Text('Bildschirm dunkel'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
            'Absatz $nr von ${_absaetze.length}'
            '${uebrig == null ? '' : ', noch ${clockText(uebrig)}'}',
            style: geburtKlein),
        if (_absatz > 0)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: teilLeise,
              onPressed: () => _springe(0),
              child: const Text('Von vorn beginnen'),
            ),
          ),
        if (_ohneStimme) ...[
          const SizedBox(height: 8),
          const OffenHinweis('Auf diesem Gerät gibt es keine Vorlesestimme. '
              'Du kannst die Geschichte unten lesen.'),
        ],
        const SizedBox(height: 14),
        const Text('Wann soll es still werden?', style: geburtKlein),
        WBTabs(
          world: WBWorld.energie,
          labels: [for (final t in SchlafTimer.values) t.titel],
          selected: _timer.index,
          onSelected: (i) => _stelleTimer(SchlafTimer.values[i]),
        ),
        const SizedBox(height: 14),
        WBSoundPicker(
          world: WBWorld.energie,
          selected: _klang,
          onSelected: (k) {
            setState(() => _klang = k);
            if (_laeuft) unawaited(_spieleKlang());
          },
        ),
        const SizedBox(height: 10),
        const Text(
            'In der letzten Minute wird es langsam leiser. Der angefangene '
            'Absatz wird noch zu Ende gelesen.',
            style: geburtKlein),
        const WissenTitel('Zum Mitlesen'),
        for (final (i, a) in _absaetze.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(a,
                style: TextStyle(
                    color: i == _absatz && _laeuft
                        ? geburtAkzent
                        : const Color(0xFFF3ECE0),
                    fontSize: 17,
                    height: 1.6)),
          ),
        QuelleLink('Frei erzählt nach: ${g.vorlage.name}', g.vorlage.url),
        const SizedBox(height: 8),
        const Text('Gesprochen von einer KI-Stimme.', style: geburtKlein),
      ],
    );
  }
}
