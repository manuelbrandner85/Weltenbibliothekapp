// One player for every guided practice of the Spirit tools: steps with
// their own time, pause and go on, step back and forward, time left, mood
// before and after, and a note in "Deine Praxis".

import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';

import '../../services/practice_audio.dart';
import '../../services/spirit_praxis.dart';
import '../wb/wb_ambient.dart';
import '../wb/wb_box_decoration.dart';
import '../wb/wb_material.dart';
import '../wb/wb_panel.dart';
import 'stimmung_check.dart';

class UebungSchritt {
  const UebungSchritt(this.titel, this.text, this.sekunden);

  final String titel;
  final String text;

  /// Time of this step; at least one second counts.
  final int sekunden;
}

/// Clock of a list of steps, without any widget. Times by end time, so a
/// phone that sleeps for a moment never stretches a step.
class UebungAblauf {
  UebungAblauf(List<int> sekunden)
      : sekunden = [for (final s in sekunden) s < 1 ? 1 : s] {
    if (this.sekunden.isEmpty) {
      throw ArgumentError('Eine Übung braucht mindestens einen Schritt.');
    }
    _uhr = PracticeClock(Duration(seconds: this.sekunden.first));
  }

  final List<int> sekunden;
  late PracticeClock _uhr;
  int _index = 0;
  bool _fertig = false;

  /// Seconds of the steps already left behind.
  int _geuebt = 0;

  int get index => _index;
  bool get fertig => _fertig;
  bool get laeuft => _uhr.running;
  int get anzahl => sekunden.length;
  int get gesamt => sekunden.fold(0, (a, b) => a + b);

  void start([DateTime? jetzt]) {
    if (!_fertig) _uhr.start(jetzt);
  }

  void pause([DateTime? jetzt]) => _uhr.pause(jetzt);

  /// Seconds left in this step.
  int restSchritt([DateTime? jetzt]) => _fertig ? 0 : _uhr.secondsLeft(jetzt);

  /// Seconds left of the whole practice.
  int restGesamt([DateTime? jetzt]) {
    if (_fertig) return 0;
    var rest = restSchritt(jetzt);
    for (var i = _index + 1; i < sekunden.length; i++) {
      rest += sekunden[i];
    }
    return rest;
  }

  /// Seconds really practised, skipped time not counted.
  int geuebt([DateTime? jetzt]) =>
      _geuebt + (_fertig ? 0 : _uhr.elapsed(jetzt));

  /// 0 to 1 within this step.
  double fortschrittSchritt([DateTime? jetzt]) =>
      _fertig ? 1 : _uhr.progress(jetzt);

  /// 0 to 1 of the whole practice, by position in the list.
  double fortschrittGesamt([DateTime? jetzt]) {
    if (_fertig) return 1;
    final g = gesamt;
    var vorbei = 0;
    for (var i = 0; i < _index; i++) {
      vorbei += sekunden[i];
    }
    return g == 0 ? 1 : (vorbei + sekunden[_index] - restSchritt(jetzt)) / g;
  }

  /// True when the step changed or the practice ended.
  bool tick([DateTime? jetzt]) {
    if (_fertig || !_uhr.running) return false;
    if (_uhr.secondsLeft(jetzt) > 0) return false;
    _wechsel(_index + 1, jetzt);
    return true;
  }

  void vor([DateTime? jetzt]) => _wechsel(_index + 1, jetzt);

  /// Back to the start of this step; within its first three seconds back to
  /// the step before.
  void zurueck([DateTime? jetzt]) {
    if (_fertig) return;
    final neu = _uhr.elapsed(jetzt) > 3 || _index == 0 ? _index : _index - 1;
    _wechsel(neu, jetzt);
  }

  void springen(int i, [DateTime? jetzt]) {
    if (i < 0 || i >= sekunden.length) return;
    _wechsel(i, jetzt);
  }

  /// Ends now; the time practised so far stays.
  void beenden([DateTime? jetzt]) {
    if (_fertig) return;
    _geuebt += _uhr.elapsed(jetzt);
    _uhr.pause(jetzt);
    _fertig = true;
  }

  void _wechsel(int neu, DateTime? jetzt) {
    if (_fertig) return;
    final lief = _uhr.running;
    _geuebt += _uhr.elapsed(jetzt);
    _uhr.pause(jetzt);
    if (neu >= sekunden.length) {
      _fertig = true;
      return;
    }
    _index = neu;
    _uhr = PracticeClock(Duration(seconds: sekunden[neu]));
    if (lief) _uhr.start(jetzt);
  }
}

/// Minutes for "Deine Praxis": under half a minute is no practice.
int praxisMinuten(int sekunden) =>
    sekunden < 30 ? 0 : (sekunden / 60).round().clamp(1, 24 * 60);

/// "12 Minuten" or "45 Sekunden" for a whole practice.
String dauerText(int sekunden) {
  if (sekunden < 60) return '$sekunden Sekunden';
  final m = (sekunden / 60).round();
  return m == 1 ? '1 Minute' : '$m Minuten';
}

enum _Stand { bereit, laeuft, fertig }

class UebungPlayer extends StatefulWidget {
  const UebungPlayer({
    super.key,
    required this.werkzeug,
    required this.schritte,
    this.onFertig,
    this.onSchritt,
    this.onLaeuft,
    this.vorleseSchalter = true,
    this.klangWahl = true,
    this.fragen = true,
    this.startText = 'Starten',
    this.farbe = const Color(0xFFBB85FF),
    this.vorschauPausiert,
  });

  /// Name in "Deine Praxis", usually the title of the tool.
  final String werkzeug;
  final List<UebungSchritt> schritte;

  /// After the practice ended and was noted.
  final VoidCallback? onFertig;

  /// A step began (also after a jump), with its index.
  final ValueChanged<int>? onSchritt;

  /// True when the time runs, false on pause and at the end.
  final ValueChanged<bool>? onLaeuft;

  /// Offers "Anleitung vorlesen" with the voice of the device.
  final bool vorleseSchalter;

  /// Offers a quiet background sound.
  final bool klangWahl;

  /// Asks the mood before and after.
  final bool fragen;

  final String startText;
  final Color farbe;

  /// Opens paused at this step, for preview pictures.
  final int? vorschauPausiert;

  @override
  State<UebungPlayer> createState() => _UebungPlayerState();
}

class _UebungPlayerState extends State<UebungPlayer>
    with AutomaticKeepAliveClientMixin {
  final _audio = PracticeAudio();
  late UebungAblauf _ablauf = _neu();
  _Stand _stand = _Stand.bereit;
  Timer? _tick;
  bool _vorlesen = false;
  WBSound _klang = WBSound.stille;
  int? _vorher;
  int? _nachher;
  int _minuten = 0;
  bool _ablaufOffen = false;

  UebungAblauf _neu() =>
      UebungAblauf([for (final s in widget.schritte) s.sekunden]);

  @override
  void initState() {
    super.initState();
    final p = widget.vorschauPausiert;
    if (p != null && widget.schritte.isNotEmpty) {
      _ablauf.springen(p.clamp(0, widget.schritte.length - 1));
      _stand = _Stand.laeuft;
    }
  }

  @override
  void didUpdateWidget(UebungPlayer old) {
    super.didUpdateWidget(old);
    // Other steps (another length chosen) while nothing runs.
    if (_stand == _Stand.bereit &&
        !listEquals([for (final s in old.schritte) s.sekunden],
            [for (final s in widget.schritte) s.sekunden])) {
      _ablauf = _neu();
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    _audio.dispose();
    super.dispose();
  }

  UebungSchritt get _schritt => widget.schritte[_ablauf.index];

  Future<void> _starten() async {
    if (widget.schritte.isEmpty) return;
    int? vorher;
    if (widget.fragen) {
      vorher = await frageStimmung(context, vorher: true);
      if (!mounted) return;
    }
    setState(() {
      _vorher = vorher;
      _nachher = null;
      _ablauf = _neu();
      _stand = _Stand.laeuft;
    });
    _weiter();
    _schrittBeginnt();
  }

  void _weiter() {
    _ablauf.start();
    _audio.begin();
    _audio.loop(_klang).ignore();
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(milliseconds: 250), (_) => _ticken());
    widget.onLaeuft?.call(true);
    setState(() {});
  }

  void _pause() {
    _tick?.cancel();
    _tick = null;
    _ablauf.pause();
    _audio.hush();
    widget.onLaeuft?.call(false);
    setState(() {});
  }

  void _pauseOderWeiter() {
    HapticFeedback.selectionClick();
    _ablauf.laeuft ? _pause() : _weiter();
  }

  void _ticken() {
    if (!mounted) return;
    if (_ablauf.tick()) {
      if (_ablauf.fertig) {
        unawaited(_ende());
        return;
      }
      HapticFeedback.mediumImpact();
      _schrittBeginnt();
    }
    setState(() {});
  }

  void _schrittBeginnt() {
    widget.onSchritt?.call(_ablauf.index);
    if (_vorlesen) _sprechen();
  }

  Future<void> _sprechen() async {
    final s = _schritt;
    final ok = await _audio.speak('${s.titel}. ${s.text}');
    if (ok || !mounted) return;
    setState(() => _vorlesen = false);
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
        content: Text('Auf diesem Gerät gibt es keine Vorlesestimme.')));
  }

  void _gehe(void Function() schritt) {
    HapticFeedback.selectionClick();
    schritt();
    if (_ablauf.fertig) {
      unawaited(_ende());
      return;
    }
    _audio.silenceVoice();
    setState(() {});
    _schrittBeginnt();
  }

  Future<void> _ende() async {
    _tick?.cancel();
    _tick = null;
    _ablauf.beenden();
    widget.onLaeuft?.call(false);
    unawaited(_audio.finish());
    HapticFeedback.heavyImpact().ignore();
    final minuten = praxisMinuten(_ablauf.geuebt());
    setState(() {
      _stand = _Stand.fertig;
      _minuten = minuten;
    });
    int? nachher;
    if (widget.fragen) {
      nachher = await frageStimmung(context, vorher: false);
    }
    if (minuten > 0) {
      await SpiritPraxis.eintragen(
        werkzeug: widget.werkzeug,
        minuten: minuten,
        stimmungVorher: _vorher,
        stimmungNachher: nachher,
      );
    }
    if (!mounted) return;
    setState(() => _nachher = nachher);
    widget.onFertig?.call();
  }

  Future<void> _frueherBeenden() async {
    final ja = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF19151D),
        title: const Text('Übung beenden?'),
        content: const Text(
            'Die Zeit, die du schon geübt hast, kommt in „Deine Praxis“.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Weiter üben')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Beenden')),
        ],
      ),
    );
    if (ja == true && mounted) await _ende();
  }

  void _nochEinmal() => setState(() {
        _ablauf = _neu();
        _stand = _Stand.bereit;
        _vorher = null;
        _nachher = null;
      });

  // ── Seiten ───────────────────────────────────────────────────────────────

  static const _klein =
      TextStyle(color: Colors.white70, fontSize: 14, height: 1.5);
  static const _text =
      TextStyle(color: Colors.white, fontSize: 16, height: 1.55);

  /// A running practice survives being scrolled out of sight.
  @override
  bool get wantKeepAlive => _stand == _Stand.laeuft;

  @override
  void setState(VoidCallback fn) {
    final vorher = wantKeepAlive;
    super.setState(fn);
    if (vorher != wantKeepAlive) updateKeepAlive();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (widget.schritte.isEmpty) {
      return const Text('Für diese Übung fehlen die Schritte.', style: _klein);
    }
    return switch (_stand) {
      _Stand.bereit => _bereit(),
      _Stand.laeuft => _laeuft(),
      _Stand.fertig => _fertig(),
    };
  }

  Widget _bereit() {
    final s = widget.schritte;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
            '${dauerText(_ablauf.gesamt)}, '
            '${s.length == 1 ? '1 Schritt' : '${s.length} Schritte'}. '
            'Du kannst jederzeit anhalten, zurück- oder weitergehen.',
            style: _klein),
        const SizedBox(height: 10),
        for (var i = 0; i < s.length; i++) _zeile(i, aktiv: false),
        if (widget.vorleseSchalter)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Anleitung vorlesen',
                style: TextStyle(color: Colors.white, fontSize: 16)),
            value: _vorlesen,
            onChanged: (v) => setState(() => _vorlesen = v),
          ),
        if (widget.klangWahl) ...[
          const SizedBox(height: 6),
          WBSoundPicker(
            world: WBWorld.energie,
            selected: _klang,
            onSelected: (k) => setState(() => _klang = k),
          ),
        ],
        const SizedBox(height: 14),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: widget.farbe,
            foregroundColor: const Color(0xFF16121C),
            minimumSize: const Size(0, 52),
          ),
          onPressed: _starten,
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(widget.startText),
        ),
      ],
    );
  }

  Widget _zeile(int i, {required bool aktiv}) {
    final s = widget.schritte[i];
    final vorbei = aktiv && i < _ablauf.index;
    final jetzt = aktiv && i == _ablauf.index;
    return Semantics(
      button: aktiv,
      label: '${aktiv ? 'Zu Schritt ${i + 1} springen: ' : 'Schritt ${i + 1}: '}'
          '${s.titel}, ${dauerText(s.sekunden)}',
      excludeSemantics: true,
      child: InkWell(
        onTap: aktiv ? () => _gehe(() => _ablauf.springen(i)) : null,
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: aktiv ? 48 : 40),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: jetzt
                      ? widget.farbe
                      : widget.farbe.withValues(alpha: vorbei ? 0.35 : 0.12),
                ),
                child: vorbei
                    ? const Icon(Icons.check, size: 15, color: Colors.white)
                    : Text('${i + 1}',
                        style: TextStyle(
                            color:
                                jetzt ? const Color(0xFF16121C) : widget.farbe,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(s.titel,
                    style: TextStyle(
                        color: jetzt ? Colors.white : Colors.white70,
                        fontSize: 15,
                        fontWeight: jetzt ? FontWeight.w600 : FontWeight.w400)),
              ),
              Text(clockText(s.sekunden), style: _klein),
            ],
          ),
        ),
      ),
    );
  }

  Widget _laeuft() {
    final a = _ablauf;
    final s = _schritt;
    final pausiert = !a.laeuft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WBPanel(
          world: WBWorld.energie,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  pausiert
                      ? 'Pause · Schritt ${a.index + 1} von ${a.anzahl}'
                      : 'Schritt ${a.index + 1} von ${a.anzahl}',
                  style: TextStyle(
                      color: widget.farbe,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(s.titel,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(s.text, style: _text),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: a.fortschrittSchritt(),
                color: widget.farbe,
                backgroundColor: Colors.white12,
              ),
              const SizedBox(height: 8),
              Text(
                  'Noch ${clockText(a.restSchritt())} in diesem Schritt · '
                  'insgesamt noch ${clockText(a.restGesamt())}',
                  style: _klein),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            IconButton(
              tooltip: 'Zurück',
              iconSize: 30,
              constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
              color: Colors.white,
              onPressed: () => _gehe(a.zurueck),
              icon: const Icon(Icons.chevron_left),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: widget.farbe,
                  foregroundColor: const Color(0xFF16121C),
                  minimumSize: const Size(0, 56),
                ),
                onPressed: _pauseOderWeiter,
                icon: Icon(
                    pausiert ? Icons.play_arrow_rounded : Icons.pause_rounded),
                label: Text(pausiert ? 'Weiter' : 'Pause'),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: a.index == a.anzahl - 1
                  ? 'Abschließen'
                  : 'Nächster Schritt',
              iconSize: 30,
              constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
              color: Colors.white,
              onPressed: () => _gehe(a.vor),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: a.fortschrittGesamt(),
          color: widget.farbe.withValues(alpha: 0.6),
          backgroundColor: Colors.white10,
        ),
        TextButton(
          style: TextButton.styleFrom(
              foregroundColor: Colors.white70, minimumSize: const Size(0, 48)),
          onPressed: () => setState(() => _ablaufOffen = !_ablaufOffen),
          child: Text(_ablaufOffen ? 'Ablauf ausblenden' : 'Ganzer Ablauf'),
        ),
        if (_ablaufOffen)
          for (var i = 0; i < widget.schritte.length; i++)
            _zeile(i, aktiv: true),
        TextButton(
          style: TextButton.styleFrom(
              foregroundColor: widget.farbe, minimumSize: const Size(0, 48)),
          onPressed: _frueherBeenden,
          child: const Text('Früher beenden'),
        ),
      ],
    );
  }

  Widget _fertig() {
    final v = _vorher, n = _nachher;
    final stimmung = v != null && n != null
        ? 'Vorher: ${stimmungName(v)}. Jetzt: ${stimmungName(n)}.'
        : null;
    return WBPanel(
      world: WBWorld.energie,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Geschafft',
              style: TextStyle(
                  color: widget.farbe,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(
              _minuten > 0
                  ? 'Du hast ${minutenText(_minuten)} geübt. Das steht jetzt '
                      'in „Deine Praxis“.'
                  : 'Das war sehr kurz, darum zählt es nicht in „Deine Praxis“.',
              style: _text),
          if (stimmung != null) ...[
            const SizedBox(height: 6),
            Text(stimmung, style: _klein),
          ],
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: widget.farbe,
              minimumSize: const Size(0, 48),
            ),
            onPressed: _nochEinmal,
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Noch einmal'),
          ),
        ],
      ),
    );
  }
}
