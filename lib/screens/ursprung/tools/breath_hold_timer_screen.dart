import 'package:weltenbibliothek/widgets/loeschen.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';
import 'dart:convert';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

import '../../../data/atem_tabellen.dart';
import '../../../services/practice_audio.dart';
import '../../../services/spirit_praxis.dart';
import '../../../widgets/spirit/atem_wegweiser.dart';
import '../../../widgets/spirit/stimmung_check.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_tabs.dart';

/// U-X6 -- CO2-Toleranz / Atemhalte-Timer
///
/// Freitauch-/Wim-Hof-Stil Atemhalte-Training. Tap startet/stoppt den
/// Halte-Timer, jede Session wird lokal gespeichert (persoenliche Bestzeit,
/// Durchschnitt, Verlauf). Keine Server-Anbindung -- reines On-Device-Tool.
class BreathHoldTimerScreen extends StatefulWidget {
  const BreathHoldTimerScreen({super.key, this.vorschauBest, this.vorschauArt});

  /// Best time for preview pictures instead of the saved times.
  final int? vorschauBest;

  /// Tab at the start for preview pictures: 0 free, 1 CO2, 2 O2.
  final int? vorschauArt;

  @override
  State<BreathHoldTimerScreen> createState() => _BreathHoldTimerScreenState();
}

class _BreathHoldTimerScreenState extends State<BreathHoldTimerScreen> {
  static const _cyan = Color(0xFF00E9BB);
  static const _bgDeep = Color(0xFF090705);
  static const _surface = Color(0xFF130F0B);
  static const _prefsKey = 'breath_hold_records_v1';

  Timer? _ticker;
  Stopwatch? _watch;
  bool _running = false;
  int _elapsedMs = 0;

  List<_HoldRecord> _records = const [];
  bool _loaded = false;

  /// 0 free holding, 1 CO2 table, 2 O2 table.
  late int _art = (widget.vorschauArt ?? 0).clamp(0, 2);

  // A running table.
  List<AtemRunde>? _tabelle;
  int _runde = 0;
  bool _haeltGerade = false;
  PracticeClock? _phase;
  Timer? _tabellenTicker;
  int _geschafft = 0;
  bool _tabelleFertig = false;
  DateTime? _tabelleSeit;
  int? _vorher;
  int? _nachher;
  final _audio = PracticeAudio();

  @override
  void initState() {
    super.initState();
    final v = widget.vorschauBest;
    if (v != null) {
      _records = [_HoldRecord(seconds: v, timestamp: DateTime(2026, 12, 20))];
      _loaded = true;
    } else {
      _loadRecords();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _tabellenTicker?.cancel();
    _audio.dispose();
    super.dispose();
  }

  // ── Tables ───────────────────────────────────────────────────────────────

  List<AtemRunde> get _gewaehlteTabelle =>
      _art == 1 ? co2Tabelle(_bestSeconds) : o2Tabelle(_bestSeconds);

  Future<void> _tabelleStarten() async {
    final vorher = await frageStimmung(context, vorher: true);
    if (!mounted) return;
    final t = _gewaehlteTabelle;
    setState(() {
      _vorher = vorher;
      _nachher = null;
      _tabelle = t;
      _runde = 0;
      _geschafft = 0;
      _tabelleFertig = false;
      _tabelleSeit = DateTime.now();
      _haeltGerade = false;
      _phase = PracticeClock(Duration(seconds: t[0].atmen))..start();
    });
    _audio.begin();
    _tabellenTicker?.cancel();
    _tabellenTicker = Timer.periodic(
        const Duration(milliseconds: 200), (_) => _tabellenTick());
  }

  void _tabellenTick() {
    final uhr = _phase;
    final t = _tabelle;
    if (!mounted || uhr == null || t == null) return;
    if (uhr.secondsLeft() > 0) {
      setState(() {});
      return;
    }
    if (!_haeltGerade) {
      // Breathing is over: breathe in and hold.
      HapticFeedback.heavyImpact();
      _audio.speak('Einatmen und halten').ignore();
      setState(() {
        _haeltGerade = true;
        _phase = PracticeClock(Duration(seconds: t[_runde].halten))..start();
      });
    } else {
      _geschafft++;
      _naechsteRunde();
    }
  }

  void _naechsteRunde() {
    final t = _tabelle!;
    HapticFeedback.mediumImpact();
    if (_runde + 1 >= t.length) {
      _tabelleEnde();
      return;
    }
    _audio.speak('Ausatmen und ruhig atmen').ignore();
    setState(() {
      _runde++;
      _haeltGerade = false;
      _phase = PracticeClock(Duration(seconds: t[_runde].atmen))..start();
    });
  }

  /// "Ich muss atmen": the hold ends early, the table goes on.
  void _frueherAtmen() {
    if (!_haeltGerade) return;
    _naechsteRunde();
  }

  Future<void> _tabelleEnde() async {
    _tabellenTicker?.cancel();
    _tabellenTicker = null;
    _audio.finish().ignore();
    final seit = _tabelleSeit;
    final sek = seit == null ? 0 : DateTime.now().difference(seit).inSeconds;
    setState(() {
      _tabelleFertig = true;
      _phase = null;
    });
    final nachher = await frageStimmung(context, vorher: false);
    if (sek >= 30) {
      await SpiritPraxis.eintragen(
        werkzeug: 'Atem anhalten',
        minuten: (sek / 60).round().clamp(1, 120),
        stimmungVorher: _vorher,
        stimmungNachher: nachher,
      );
    }
    if (mounted) setState(() => _nachher = nachher);
  }

  void _tabelleAbbrechen() {
    if (_tabelle == null || _tabelleFertig) {
      setState(() => _tabelle = null);
      return;
    }
    _tabelleEnde();
  }

  Future<void> _loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    final list = <_HoldRecord>[];
    if (raw != null) {
      try {
        for (final e in (jsonDecode(raw) as List)) {
          final m = e as Map<String, dynamic>;
          list.add(_HoldRecord(
            seconds: (m['sec'] as num).toInt(),
            timestamp:
                DateTime.fromMillisecondsSinceEpoch((m['ts'] as num).toInt()),
          ));
        }
      } catch (_) {
        // corrupt -> ignore
      }
    }
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    if (mounted) {
      setState(() {
        _records = list;
        _loaded = true;
      });
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final data = _records
        .map(
            (r) => {'sec': r.seconds, 'ts': r.timestamp.millisecondsSinceEpoch})
        .toList();
    await prefs.setString(_prefsKey, jsonEncode(data));
  }

  void _toggle() {
    if (_running) {
      _stop();
    } else {
      _start();
    }
  }

  void _start() {
    _watch = Stopwatch()..start();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (mounted)
        setState(() => _elapsedMs = _watch?.elapsedMilliseconds ?? 0);
    });
    setState(() {
      _running = true;
      _elapsedMs = 0;
    });
  }

  Future<void> _stop() async {
    _ticker?.cancel();
    _watch?.stop();
    final secs = ((_watch?.elapsedMilliseconds ?? 0) / 1000).round();
    setState(() {
      _running = false;
      _elapsedMs = _watch?.elapsedMilliseconds ?? 0;
    });
    if (secs >= 3) {
      final prev = _bestSeconds;
      final updated = [
        _HoldRecord(seconds: secs, timestamp: DateTime.now()),
        ..._records,
      ];
      // Cap auf 50 Eintraege.
      setState(() => _records = updated.take(50).toList());
      await _persist();
      if (mounted && secs > prev && prev > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Neue Bestzeit!'),
            backgroundColor: _cyan,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _clear() async {
    if (!await fragLoeschen(context,
        titel: 'Alle Zeiten löschen?',
        text: 'Deine gemessenen Zeiten lassen sich nicht zurückholen.')) {
      return;
    }
    if (!mounted) return;
    setState(() => _records = const []);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
  }

  int get _bestSeconds => _records.isEmpty
      ? 0
      : _records.map((r) => r.seconds).reduce((a, b) => a > b ? a : b);

  int get _avgSeconds => _records.isEmpty
      ? 0
      : (_records.map((r) => r.seconds).reduce((a, b) => a + b) /
              _records.length)
          .round();

  String _fmt(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return m > 0 ? '$m:${s.toString().padLeft(2, '0')}' : '${s}s';
  }

  String _fmtLive(int ms) {
    final totalS = ms ~/ 1000;
    final m = totalS ~/ 60;
    final s = totalS % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final tabelle = _tabelle;
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bgDeep,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _cyan),
        title: const Text('Atem anhalten',
            maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (_records.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined, color: _cyan),
              tooltip: 'Verlauf leeren',
              onPressed: _clear,
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: tabelle != null
                ? _tabellenSeite(tabelle)
                : [
                    const AtemWegweiser(aktuell: 'Atem anhalten'),
                    const SizedBox(height: 16),
                    WBTabs(
                      world: WBWorld.energie,
                      labels: const ['Frei', 'CO2-Tabelle', 'O2-Tabelle'],
                      selected: _art,
                      onSelected:
                          _running ? (_) {} : (i) => setState(() => _art = i),
                    ),
                    const SizedBox(height: 16),
                    if (_art != 0)
                      ..._tabellenAuswahl()
                    else ...[
                      const Text(
                        'Tief einatmen, dann tippen zum Starten. Erneut tippen, '
                        'sobald du Luft holen musst.',
                        style: TextStyle(
                            color: Colors.white70, fontSize: 14, height: 1.5),
                      ),
                      const SizedBox(height: 24),
                      GestureDetector(
                        onTap: _toggle,
                        child: Center(
                            child: WBStoneBall(
                          size: 230,
                          color: _running
                              ? _cyan
                              : Color.lerp(_cyan, Colors.black, 0.45)!,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _fmtLive(_elapsedMs),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 48,
                                    fontWeight: FontWeight.w200,
                                    fontFeatures: [
                                      FontFeature.tabularFigures()
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _running
                                      ? 'TIPPEN ZUM STOPPEN'
                                      : 'TIPPEN ZUM STARTEN',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.95),
                                    fontSize: 14,
                                    letterSpacing: 0,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
                      ),
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          Expanded(
                            child: _statCard(
                              'Bestzeit',
                              _bestSeconds > 0 ? _fmt(_bestSeconds) : '--',
                              Icons.emoji_events_outlined,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _statCard(
                              'Durchschnitt',
                              _avgSeconds > 0 ? _fmt(_avgSeconds) : '--',
                              Icons.timeline_rounded,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _statCard(
                              'Sessions',
                              '${_records.length}',
                              Icons.repeat_rounded,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      if (_loaded && _records.isNotEmpty) ...[
                        const Text('Verlauf',
                            style: TextStyle(
                                color: Colors.white54,
                                fontSize: 14,
                                letterSpacing: 0,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        for (final r in _records.take(20))
                          Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: WBBoxDecoration(
                              world: WBWorld.energie,
                              color: _surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: _cyan.withValues(alpha: 0.15)),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  r.seconds == _bestSeconds
                                      ? Icons.emoji_events
                                      : Icons.air_rounded,
                                  size: 16,
                                  color: r.seconds == _bestSeconds
                                      ? const Color(0xFFFFD700)
                                      : _cyan,
                                ),
                                const SizedBox(width: 10),
                                Text(_fmt(r.seconds),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600)),
                                const Spacer(),
                                Text(_relTime(r.timestamp),
                                    style: const TextStyle(
                                        color: Colors.white60, fontSize: 14)),
                              ],
                            ),
                          ),
                      ],
                      if (_loaded && _records.isNotEmpty && !_running) ...[
                        const SizedBox(height: 16),
                        _freiFuerDich(),
                      ],
                    ],
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: WBBoxDecoration(
                        world: WBWorld.energie,
                        color: const Color(0xFFFFB300).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color:
                                const Color(0xFFFFB300).withValues(alpha: 0.3)),
                      ),
                      child: const Text(
                        'Sicherheit: niemals im oder am Wasser üben. Bei '
                        'Schwindel sofort normal weiteratmen. Kein Hyperventilieren.',
                        style: TextStyle(
                            color: Color(0xFFFFD08A),
                            fontSize: 14,
                            height: 1.5),
                      ),
                    ),
                  ],
          ),
        ),
      ),
    );
  }

  Widget _freiFuerDich() {
    final letzte = _records.first.seconds;
    final best = _bestSeconds;
    final avg = _avgSeconds;
    return SpiritForYou(
      meaning: letzte >= best && _records.length > 1
          ? 'Deine letzte Zeit, ${_fmt(letzte)}, ist deine Bestzeit. Dein '
              'Körper hat sich an das Gefühl ohne Luft ein Stück gewöhnt.'
          : 'Deine letzte Zeit war ${_fmt(letzte)}, dein Schnitt liegt bei '
              '${_fmt(avg)}. Die Zahl schwankt mit Tagesform, Essen und Schlaf.',
      today: best >= tabelleMindestBest
          ? 'Probier statt immer längerer Versuche einmal die CO2-Tabelle: '
              'acht ruhige Runden mit halber Bestzeit.'
          : 'Übe heute drei ruhige Versuche mit zwei Minuten normalem Atmen '
              'dazwischen. Nie im Wasser.',
      question: 'Was hast du gespürt, kurz bevor du Luft holen musstest?',
      source: 'Atem anhalten',
    );
  }

  static const _sicher =
      'Nur an Land, im Sitzen oder Liegen. Nie im oder am Wasser, nie in der '
      'Badewanne, nie beim Autofahren. Höchstens eine Tabelle am Tag. Kein '
      'Hyperventilieren vor dem Halten. Wird dir schwindlig, atme sofort '
      'normal weiter.';

  List<Widget> _tabellenAuswahl() {
    final best = _bestSeconds;
    final co2 = _art == 1;
    const t = TextStyle(color: Colors.white70, fontSize: 14, height: 1.5);
    if (best < tabelleMindestBest) {
      return [
        Text(
            co2
                ? 'Die CO2-Tabelle baut auf deiner Bestzeit auf. Miss zuerst '
                    'unter „Frei“ ein paar ruhige Versuche.'
                : 'Die O2-Tabelle baut auf deiner Bestzeit auf. Miss zuerst '
                    'unter „Frei“ ein paar ruhige Versuche.',
            style: t),
        const SizedBox(height: 6),
        Text(
            'Nötig sind mindestens ${_fmt(tabelleMindestBest)}. Deine '
            'Bestzeit: ${best > 0 ? _fmt(best) : 'noch keine'}.',
            style: t),
      ];
    }
    final tab = _gewaehlteTabelle;
    return [
      Text(
          co2
              ? 'Du hältst jedes Mal gleich lang, halb so lang wie deine '
                  'Bestzeit. Die Pause zum Atmen davor wird jede Runde kürzer. '
                  'So gewöhnst du dich an den Drang zu atmen.'
              : 'Die Pause zum Atmen bleibt immer zwei Minuten. Das Halten '
                  'wird jede Runde etwas länger, bis vier Fünftel deiner '
                  'Bestzeit. So übst du längere Pausen.',
          style: t),
      const SizedBox(height: 6),
      Text(
          'Aus deiner Bestzeit ${_fmt(best)}. Dauer etwa '
          '${(tabellenDauer(tab) / 60).round()} Minuten.',
          style: t),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: _surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _cyan.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            const Row(children: [
              Expanded(
                  child: Text('Runde',
                      style: TextStyle(color: Colors.white60, fontSize: 14))),
              Expanded(
                  child: Text('Atmen',
                      style: TextStyle(color: Colors.white60, fontSize: 14))),
              Expanded(
                  child: Text('Halten',
                      style: TextStyle(color: Colors.white60, fontSize: 14))),
            ]),
            for (var i = 0; i < tab.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(children: [
                  Expanded(
                      child: Text('${i + 1}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 15))),
                  Expanded(
                      child: Text(clockText(tab[i].atmen),
                          style: const TextStyle(
                              color: Colors.white, fontSize: 15))),
                  Expanded(
                      child: Text(clockText(tab[i].halten),
                          style: const TextStyle(
                              color: _cyan,
                              fontSize: 15,
                              fontWeight: FontWeight.w600))),
                ]),
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: const Color(0xFFFFB300).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border:
              Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.3)),
        ),
        child: const Text(_sicher,
            style:
                TextStyle(color: Color(0xFFFFD08A), fontSize: 14, height: 1.5)),
      ),
      const SizedBox(height: 12),
      ElevatedButton.icon(
        onPressed: _tabelleStarten,
        style: ElevatedButton.styleFrom(
          backgroundColor: _cyan,
          foregroundColor: _bgDeep,
          minimumSize: const Size(0, 52),
        ),
        icon: const Icon(Icons.play_arrow_rounded),
        label: const Text('Ich sitze sicher. Tabelle starten',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    ];
  }

  List<Widget> _tabellenSeite(List<AtemRunde> t) {
    const text = TextStyle(color: Colors.white70, fontSize: 15, height: 1.5);
    if (_tabelleFertig) {
      final v = _vorher, n = _nachher;
      return [
        const Text('Tabelle geschafft',
            style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text(
            '$_geschafft von ${t.length} Runden ganz gehalten. Eine kürzere '
            'Runde ist kein Fehler: Du hast auf deinen Körper gehört.',
            style: text),
        if (v != null && n != null) ...[
          const SizedBox(height: 6),
          Text(
              'Stimmung vorher: ${stimmungName(v)}. Jetzt: ${stimmungName(n)}.',
              style: text),
        ],
        const SizedBox(height: 16),
        SpiritForYou(
          meaning: _geschafft == t.length
              ? 'Du hast alle Runden geschafft. Beim nächsten Mal darf die '
                  'Tabelle aus einer neuen Bestzeit entstehen.'
              : 'Du hast $_geschafft Runden ganz gehalten. Bleib bei dieser '
                  'Tabelle, bis alle Runden ruhig gehen.',
          today: 'Mach heute keine zweite Tabelle. Atme stattdessen am Abend '
              'fünf Minuten ruhig mit dem Atemmeister.',
          question: 'In welcher Runde wurde es schwer, und wie hast du es '
              'gemerkt?',
          source: 'Atem anhalten',
          tool: 'Atemmeister',
          toolLabel: 'Zum Atemmeister',
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _tabelleAbbrechen,
          style: OutlinedButton.styleFrom(
              foregroundColor: _cyan, minimumSize: const Size(0, 48)),
          child: const Text('Zurück'),
        ),
      ];
    }
    final uhr = _phase;
    final rest = uhr?.secondsLeft() ?? 0;
    final r = t[_runde];
    return [
      Text('Runde ${_runde + 1} von ${t.length}',
          style: const TextStyle(color: _cyan, fontSize: 15)),
      const SizedBox(height: 6),
      Text(_haeltGerade ? 'Halten' : 'Ruhig atmen',
          style: const TextStyle(
              color: Colors.white, fontSize: 24, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      Text(
          _haeltGerade
              ? 'Luft anhalten, Schultern locker. Musst du atmen, tippe unten.'
              : 'Atme ruhig und normal, nicht tiefer als sonst. Danach '
                  'atmest du ein und hältst ${clockText(r.halten)}.',
          style: text),
      const SizedBox(height: 24),
      Center(
        child: WBStoneBall(
          size: 220,
          color: _haeltGerade ? _cyan : Color.lerp(_cyan, Colors.black, 0.45)!,
          child: Center(
            child: Text(clockText(rest),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.w200,
                    fontFeatures: [FontFeature.tabularFigures()])),
          ),
        ),
      ),
      const SizedBox(height: 24),
      if (_haeltGerade)
        ElevatedButton(
          onPressed: _frueherAtmen,
          style: ElevatedButton.styleFrom(
            backgroundColor: _cyan,
            foregroundColor: _bgDeep,
            minimumSize: const Size(0, 52),
          ),
          child: const Text('Ich muss atmen',
              style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      const SizedBox(height: 8),
      TextButton(
        onPressed: _tabelleAbbrechen,
        style: TextButton.styleFrom(
            foregroundColor: Colors.white70, minimumSize: const Size(0, 48)),
        child: const Text('Tabelle beenden'),
      ),
      const SizedBox(height: 12),
      const Text(_sicher,
          style:
              TextStyle(color: Color(0xFFFFD08A), fontSize: 14, height: 1.5)),
    ];
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _cyan.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: _cyan, size: 18),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ],
      ),
    );
  }

  String _relTime(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'jetzt';
    if (d.inMinutes < 60) return 'vor ${d.inMinutes}m';
    if (d.inHours < 24) return 'vor ${d.inHours}h';
    return 'vor ${d.inDays}d';
  }
}

class _HoldRecord {
  final int seconds;
  final DateTime timestamp;
  const _HoldRecord({required this.seconds, required this.timestamp});
}
