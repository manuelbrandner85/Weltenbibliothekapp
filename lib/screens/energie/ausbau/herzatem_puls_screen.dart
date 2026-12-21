// The three ways to a pulse for "Atem und Herz": phone on the chest, tapping
// along with the finger on the wrist, or typing in the value of a watch.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../services/energie/herzatem_puls.dart';
import '../../../services/energie/herzatem_uebung.dart';
import '../../../services/practice_audio.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_material.dart';
import '../../../widgets/wb/wb_tabs.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'kraftort_heute_teile_screen.dart';

class HerzatemPulsMesser extends StatefulWidget {
  const HerzatemPulsMesser(
      {super.key, required this.audio, required this.onFertig});

  final PracticeAudio audio;
  final void Function(int wert, PulsArt art) onFertig;

  @override
  State<HerzatemPulsMesser> createState() => _HerzatemPulsMesserState();
}

class _HerzatemPulsMesserState extends State<HerzatemPulsMesser> {
  /// Seconds to lie down, then seconds of measuring.
  static const _vorlauf = 12;
  static const _messung = 32;
  static const _tippZiel = 16;

  int _weg = 0;

  StreamSubscription<AccelerometerEvent>? _sensor;
  Timer? _timer;
  int? _sekunde;
  DateTime? _erste;
  final _zeiten = <double>[];
  final _achsen = [<double>[], <double>[], <double>[]];

  final _getippt = <int>[];
  final _stoppuhr = Stopwatch();

  final _eingabe = TextEditingController();
  PulsErgebnis? _ergebnis;
  String? _fehler;

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_sensor?.cancel());
    _eingabe.dispose();
    super.dispose();
  }

  void _starten() {
    setState(() {
      _ergebnis = null;
      _fehler = null;
      _sekunde = 0;
    });
    widget.audio.begin();
    unawaited(widget.audio.speak(
        'Leg dich auf den Rücken und das Handy flach auf dein Brustbein. '
        'Atme ruhig und beweg dich nicht.'));
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final s = (_sekunde ?? 0) + 1;
    if (s == _vorlauf) {
      // The loudspeaker would shake the sensor.
      widget.audio.silenceVoice();
      _aufnehmen();
      if (_sekunde == null) return;
    }
    if (s >= _vorlauf + _messung) {
      _auswerten();
      return;
    }
    setState(() => _sekunde = s);
  }

  void _aufnehmen() {
    _zeiten.clear();
    for (final a in _achsen) {
      a.clear();
    }
    _erste = null;
    unawaited(_sensor?.cancel());
    try {
      _sensor = accelerometerEventStream(
              samplingPeriod: const Duration(milliseconds: 10))
          .listen((e) {
        final erste = _erste ??= e.timestamp;
        _zeiten.add(e.timestamp.difference(erste).inMicroseconds / 1e6);
        _achsen[0].add(e.x);
        _achsen[1].add(e.y);
        _achsen[2].add(e.z);
      }, onError: (Object _) => _abbruch(), cancelOnError: true);
    } catch (e) {
      debugPrint('Herzatem: $e');
      _abbruch();
    }
  }

  void _abbruch([String? text]) {
    _timer?.cancel();
    unawaited(_sensor?.cancel());
    _sensor = null;
    widget.audio.hush();
    if (!mounted) return;
    setState(() {
      _sekunde = null;
      _fehler = text ??
          'Der Bewegungssensor antwortet nicht. Miss deinen Puls mit '
              '„Mittippen“.';
    });
  }

  void _auswerten() {
    _timer?.cancel();
    unawaited(_sensor?.cancel());
    _sensor = null;
    widget.audio.hush();
    if (_zeiten.isEmpty) {
      _abbruch();
      return;
    }
    unawaited(HapticFeedback.heavyImpact());
    final e = pulsAusBewegung(_zeiten, _achsen);
    setState(() {
      _sekunde = null;
      _ergebnis = e;
    });
  }

  void _tippen() {
    if (!_stoppuhr.isRunning) _stoppuhr.start();
    unawaited(HapticFeedback.selectionClick());
    final jetzt = _stoppuhr.elapsedMilliseconds;
    // A long break starts over.
    if (_getippt.isNotEmpty && jetzt - _getippt.last > 3000) _getippt.clear();
    _getippt.add(jetzt);
    PulsErgebnis? e;
    if (_getippt.length >= _tippZiel) {
      e = pulsAusTippen(_getippt);
      _getippt.clear();
    }
    setState(() {
      _ergebnis = e;
      _fehler = null;
    });
  }

  void _eintragen() {
    final v = int.tryParse(_eingabe.text.trim());
    if (v == null || v < 30 || v > 220) {
      setState(() => _fehler = 'Gib eine Zahl zwischen 30 und 220 ein.');
      return;
    }
    FocusScope.of(context).unfocus();
    widget.onFertig(v, PulsArt.eingabe);
  }

  @override
  Widget build(BuildContext context) {
    final e = _ergebnis;
    final fehler = _fehler;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IgnorePointer(
          ignoring: _sekunde != null,
          child: WBTabs(
            world: WBWorld.energie,
            labels: const ['Handy auf die Brust', 'Mittippen', 'Eintragen'],
            selected: _weg,
            onSelected: (i) => setState(() {
              _weg = i;
              _ergebnis = null;
              _fehler = null;
              _getippt.clear();
            }),
          ),
        ),
        const SizedBox(height: 14),
        if (_weg == 0) _brust(),
        if (_weg == 1) _tippFeld(),
        if (_weg == 2) _eingabeFeld(),
        if (fehler != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(fehler, style: geburtText),
          ),
        if (e != null) _antwort(e),
      ],
    );
  }

  Widget _antwort(PulsErgebnis e) {
    final wert = e.schlaege;
    if (e.grund != PulsGrund.ok || wert == null) {
      return Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Text(
            _weg == 1
                ? 'Die Abstände waren zu verschieden. Such den Puls noch '
                    'einmal in Ruhe und tipp genau mit.'
                : e.grund.text,
            style: geburtText),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('$wert Schläge in der Minute',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          FilledButton(
            style: ausbauKnopf,
            onPressed: () => widget.onFertig(
                wert, _weg == 0 ? PulsArt.brust : PulsArt.tippen),
            child: const Text('Mit diesem Wert weiter'),
          ),
        ],
      ),
    );
  }

  Widget _brust() {
    final s = _sekunde;
    if (s != null) {
      final vor = s < _vorlauf;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
              vor
                  ? 'Leg dich hin. Die Messung beginnt in ${_vorlauf - s}.'
                  : 'Bleib still liegen. Noch ${_vorlauf + _messung - s} '
                      'Sekunden.',
              style: ausbauStark),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: vor ? 0 : (s - _vorlauf) / _messung,
            color: geburtAkzent,
            backgroundColor: Colors.white12,
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            style: ausbauLeise,
            onPressed: () => _abbruch('Messung abgebrochen.'),
            child: const Text('Abbrechen'),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AusbauFoto('herzatem',
            name: 'brust',
            verhaeltnis: 16 / 9,
            label: 'Ein Mensch liegt auf dem Rücken, das Handy flach auf dem '
                'Brustbein'),
        const SizedBox(height: 12),
        const Text(
            'Dein Herz stößt bei jedem Schlag leicht gegen den Brustkorb. '
            'Der Bewegungssensor im Handy kann das spüren. Leg dich auf den '
            'Rücken, das Handy flach auf das Brustbein. Wenn es nach gut '
            '40 Sekunden vibriert, ist die Messung fertig.',
            style: geburtText),
        const SizedBox(height: 12),
        FilledButton.icon(
          style: ausbauKnopf,
          onPressed: _starten,
          icon: const Icon(Icons.sensors, size: 20),
          label: Text(_ergebnis == null ? 'Messung starten' : 'Neu messen'),
        ),
        const AusbauHinweis(
            'Mit Herzschrittmacher oder Defibrillator leg das Handy nicht '
            'auf die Brust. Nimm dann „Mittippen“. Ist dein Herzschlag '
            'unregelmäßig, kommt hier meist kein Wert heraus.'),
        const QuelleLink('Landreani und Caiani 2017: Puls mit dem Handysensor',
            'https://pubmed.ncbi.nlm.nih.gov/29161916/'),
      ],
    );
  }

  Widget _tippFeld() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
              'Leg zwei Finger an die Innenseite deines Handgelenks, unter '
              'den Daumen. Tipp bei jedem Schlag auf das Feld, $_tippZiel '
              'Mal.',
              style: geburtText),
          const SizedBox(height: 12),
          Semantics(
            button: true,
            label:
                'Bei jedem Herzschlag tippen, ${_getippt.length} von $_tippZiel',
            excludeSemantics: true,
            onTap: _tippen,
            // The first touch counts, not the lifted finger.
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (_) => _tippen(),
              child: Container(
                height: 170,
                decoration: BoxDecoration(
                  color: ausbauFlaeche,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.favorite,
                        size: 44,
                        color: geburtAkzent.withValues(
                            alpha: _getippt.length.isOdd ? 1 : 0.6)),
                    const SizedBox(height: 10),
                    Text(
                        _getippt.isEmpty
                            ? 'Hier tippen'
                            : '${_getippt.length} von $_tippZiel',
                        style: ausbauStark),
                  ],
                ),
              ),
            ),
          ),
        ],
      );

  Widget _eingabeFeld() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
              'Zeigt deine Uhr oder dein Blutdruckgerät den Puls an? Trag '
              'ihn hier ein. Oder zähl 30 Sekunden am Handgelenk und nimm die '
              'Zahl mal zwei.',
              style: geburtText),
          const SizedBox(height: 12),
          TextField(
            controller: _eingabe,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            style: const TextStyle(color: Colors.white, fontSize: 20),
            decoration: const InputDecoration(
              labelText: 'Schläge in der Minute',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _eintragen(),
          ),
          const SizedBox(height: 12),
          FilledButton(
            style: ausbauKnopf,
            onPressed: _eintragen,
            child: const Text('Übernehmen'),
          ),
        ],
      );
}
