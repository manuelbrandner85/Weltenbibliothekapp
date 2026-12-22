// Wim-Hof breathing with a round counter: the app counts the deep breaths,
// times the pause after the last breath out, leads the recovery breath and
// keeps the result of every round.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/practice_audio.dart';
import '../../services/spirit_praxis.dart';
import '../../widgets/energie/geburt_seite.dart';
import '../../widgets/spirit/atem_wegweiser.dart';
import '../../widgets/spirit/stimmung_check.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_material.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_tabs.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import 'ausbau/kraftort_heute_teile_screen.dart';

/// Result of one practice: the pause of every round in seconds.
class WimHofSitzung {
  const WimHofSitzung(this.wann, this.pausen);

  final DateTime wann;
  final List<int> pausen;

  int get laengste =>
      pausen.isEmpty ? 0 : pausen.reduce((a, b) => a > b ? a : b);

  Map<String, dynamic> toJson() => {'t': wann.toIso8601String(), 'p': pausen};

  static WimHofSitzung? fromJson(Object? j) {
    if (j is! Map) return null;
    final t = DateTime.tryParse('${j['t']}');
    final p = j['p'];
    if (t == null || p is! List) return null;
    return WimHofSitzung(t, [
      for (final x in p)
        if (x is int && x >= 0) x
    ]);
  }
}

class WimHofSpeicher {
  WimHofSpeicher._();

  /// SharedPreferences key. Never rename it.
  static const schluessel = 'wim_hof_runden_v1';

  static Future<List<WimHofSitzung>> laden() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final roh = prefs.getString(schluessel);
      if (roh == null) return [];
      final j = jsonDecode(roh);
      if (j is! List) return [];
      return [
        for (final x in j)
          if (WimHofSitzung.fromJson(x) case final s?) s,
      ]..sort((a, b) => b.wann.compareTo(a.wann));
    } catch (_) {
      return [];
    }
  }

  /// Saves [s] first in the list, keeps the last 100.
  static Future<List<WimHofSitzung>> dazu(WimHofSitzung s) async {
    final alle = [s, ...await laden()].take(100).toList();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          schluessel, jsonEncode([for (final x in alle) x.toJson()]));
    } catch (_) {
      // Shown anyway; only the history misses it.
    }
    return alle;
  }
}

/// "1:05" for 65 seconds.
String pausenText(int sekunden) =>
    '${sekunden ~/ 60}:${(sekunden % 60).toString().padLeft(2, '0')}';

enum _Phase { start, atmen, halten, erholen, ergebnis }

class WimHofScreen extends StatefulWidget {
  const WimHofScreen({super.key});

  @override
  State<WimHofScreen> createState() => _WimHofScreenState();
}

class _WimHofScreenState extends State<WimHofScreen> {
  static const _rundenWahl = [3, 4];
  static const _atemzugWahl = [30, 35, 40];

  /// Seconds of one deep breath in and out.
  static const _taktWahl = [3.0, 2.5, 2.0];
  static const _taktNamen = ['Ruhig', 'Mittel', 'Zügig'];
  static const _erholSekunden = 15;

  final _audio = PracticeAudio();
  _Phase _phase = _Phase.start;
  int _runden = 3;
  int _atemzuege = 30;
  int _takt = 0;

  int _runde = 1;
  DateTime? _seit;
  Timer? _uhr;
  int _letzterZug = -1;
  final List<int> _pausen = [];
  int? _vorher;
  int? _nachher;
  DateTime? _beginn;
  List<WimHofSitzung> _verlauf = [];
  WimHofSitzung? _aktuell;

  @override
  void initState() {
    super.initState();
    WimHofSpeicher.laden().then((v) {
      if (mounted) setState(() => _verlauf = v);
    });
  }

  @override
  void dispose() {
    _uhr?.cancel();
    _audio.dispose();
    super.dispose();
  }

  double get _zug => _taktWahl[_takt];

  int get _vergangenMs =>
      _seit == null ? 0 : DateTime.now().difference(_seit!).inMilliseconds;

  void _laufen() {
    _uhr?.cancel();
    _uhr = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  Future<void> _starten() async {
    final v = await frageStimmung(context, vorher: true);
    if (!mounted) return;
    _vorher = v;
    _pausen.clear();
    _runde = 1;
    _beginn = DateTime.now();
    _audio.begin();
    _atmenBeginnen();
  }

  void _atmenBeginnen() {
    _letzterZug = -1;
    setState(() {
      _phase = _Phase.atmen;
      _seit = DateTime.now();
    });
    _laufen();
  }

  void _tick() {
    if (!mounted) return;
    switch (_phase) {
      case _Phase.atmen:
        final zug = _vergangenMs ~/ (_zug * 1000);
        if (zug != _letzterZug) {
          _letzterZug = zug;
          HapticFeedback.lightImpact();
        }
        if (zug >= _atemzuege) {
          _haltenBeginnen();
          return;
        }
      case _Phase.erholen:
        if (_vergangenMs >= _erholSekunden * 1000) {
          _erholenFertig();
          return;
        }
      case _Phase.halten:
      case _Phase.start:
      case _Phase.ergebnis:
        break;
    }
    setState(() {});
  }

  void _haltenBeginnen() {
    HapticFeedback.heavyImpact();
    _audio.speak('Ausatmen und halten').ignore();
    setState(() {
      _phase = _Phase.halten;
      _seit = DateTime.now();
    });
  }

  void _einatmen() {
    final s = _vergangenMs ~/ 1000;
    _pausen.add(s);
    HapticFeedback.mediumImpact();
    _audio.speak('Tief einatmen und halten').ignore();
    setState(() {
      _phase = _Phase.erholen;
      _seit = DateTime.now();
    });
  }

  void _erholenFertig() {
    HapticFeedback.mediumImpact();
    if (_runde >= _runden) {
      unawaited(_ende());
      return;
    }
    _runde++;
    _atmenBeginnen();
  }

  Future<void> _ende() async {
    _uhr?.cancel();
    _uhr = null;
    _audio.finish().ignore();
    final sitzung = WimHofSitzung(DateTime.now(), List.of(_pausen));
    setState(() {
      _phase = _Phase.ergebnis;
      _aktuell = sitzung;
    });
    final n = await frageStimmung(context, vorher: false);
    final beginn = _beginn;
    final sek =
        beginn == null ? 0 : DateTime.now().difference(beginn).inSeconds;
    if (_pausen.isNotEmpty) {
      await SpiritPraxis.eintragen(
        werkzeug: 'Wim-Hof-Atmung',
        minuten: sek < 30 ? 1 : (sek / 60).round(),
        stimmungVorher: _vorher,
        stimmungNachher: n,
      );
    }
    final alle =
        _pausen.isEmpty ? _verlauf : await WimHofSpeicher.dazu(sitzung);
    if (!mounted) return;
    setState(() {
      _nachher = n;
      _verlauf = alle;
    });
  }

  void _abbrechen() {
    _uhr?.cancel();
    _uhr = null;
    _audio.hush();
    if (_pausen.isNotEmpty) {
      unawaited(_ende());
    } else {
      setState(() => _phase = _Phase.start);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: _phase == _Phase.start || _phase == _Phase.ergebnis,
        onPopInvokedWithResult: (weg, _) {
          if (!weg) _abbrechen();
        },
        child: AusbauSeite(
          titel: 'Wim-Hof-Atmung',
          children: switch (_phase) {
            _Phase.start => _start(),
            _Phase.atmen => _atmen(),
            _Phase.halten => _halten(),
            _Phase.erholen => _erholen(),
            _Phase.ergebnis => _ergebnis(),
          },
        ),
      );

  static const _gross =
      TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w700);
  static const _titel =
      TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600);

  List<Widget> _start() => [
        const AtemWegweiser(aktuell: 'Wim-Hof-Atmung'),
        const SizedBox(height: 14),
        const Text(
            'Viele tiefe Atemzüge, dann eine Pause ohne Luft, dann ein tiefer '
            'Erholungsatemzug. Das ist eine Runde. Die App zählt mit und '
            'misst deine Pause.',
            style: geburtText),
        const AusbauHinweis(
            'Nur im Sitzen oder Liegen. Nie im Wasser, in der Badewanne, beim '
            'Autofahren oder im Stehen: Du kannst ohnmächtig werden. Nicht bei '
            'Schwangerschaft, Epilepsie oder Herzproblemen.',
            icon: Icons.warning_amber_rounded),
        const AusbauHinweis(
            'Kribbeln und leichter Schwindel kommen vor. Wird es dir '
            'unangenehm, atme einfach normal weiter und brich ab.'),
        const WissenTitel('Runden'),
        WBTabs(
          world: WBWorld.energie,
          labels: [for (final r in _rundenWahl) '$r Runden'],
          selected: _rundenWahl.indexOf(_runden),
          onSelected: (i) => setState(() => _runden = _rundenWahl[i]),
        ),
        const WissenTitel('Atemzüge je Runde'),
        WBTabs(
          world: WBWorld.energie,
          labels: [for (final a in _atemzugWahl) '$a'],
          selected: _atemzugWahl.indexOf(_atemzuege),
          onSelected: (i) => setState(() => _atemzuege = _atemzugWahl[i]),
        ),
        const WissenTitel('Tempo'),
        WBTabs(
          world: WBWorld.energie,
          labels: _taktNamen,
          selected: _takt,
          onSelected: (i) => setState(() => _takt = i),
        ),
        const SizedBox(height: 6),
        Text(
            'Ein Atemzug dauert ${_zug.toStringAsFixed(1).replaceAll('.', ',')} '
            'Sekunden. Das Handy vibriert bei jedem.',
            style: geburtKlein),
        const SizedBox(height: 18),
        FilledButton(
          style: ausbauKnopf,
          onPressed: _starten,
          child: const Text('Ich sitze oder liege. Starten'),
        ),
        ..._verlaufTeil(),
      ];

  List<Widget> _kopf() => [
        Text('Runde $_runde von $_runden',
            style: const TextStyle(color: geburtAkzent, fontSize: 15)),
        const SizedBox(height: 6),
      ];

  List<Widget> _atmen() {
    final ms = _vergangenMs;
    final zugMs = (_zug * 1000).round();
    final zug = (ms ~/ zugMs).clamp(0, _atemzuege - 1);
    final ein = ms % zugMs < zugMs / 2;
    return [
      ..._kopf(),
      Text(ein ? 'Tief einatmen' : 'Locker ausatmen', style: _titel),
      const SizedBox(height: 24),
      Center(
        child: Semantics(
          label: 'Atemzug ${zug + 1} von $_atemzuege',
          excludeSemantics: true,
          child: AnimatedContainer(
            duration: Duration(milliseconds: zugMs ~/ 2),
            width: ein ? 220 : 150,
            height: ein ? 220 : 150,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: geburtAkzent.withValues(alpha: ein ? 0.35 : 0.18),
              border: Border.all(color: geburtAkzent),
            ),
            child: Text('${zug + 1}', style: _gross),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Text(
          'von $_atemzuege Atemzügen. Bauch und Brust füllen, ohne Druck '
          'loslassen.',
          textAlign: TextAlign.center,
          style: geburtKlein),
      const SizedBox(height: 20),
      OutlinedButton(
        style: ausbauLeise,
        onPressed: _haltenBeginnen,
        child: const Text('Jetzt schon ausatmen und halten'),
      ),
      const SizedBox(height: 8),
      TextButton(onPressed: _abbrechen, child: const Text('Abbrechen')),
    ];
  }

  List<Widget> _halten() {
    final s = _vergangenMs ~/ 1000;
    return [
      ..._kopf(),
      const Text('Ausgeatmet halten', style: _titel),
      const SizedBox(height: 8),
      const Text(
          'Lass die Luft raus und halte, solange es angenehm ist. Kein '
          'Wettkampf: Sobald dein Körper atmen will, tippe unten.',
          style: geburtText),
      const SizedBox(height: 24),
      Center(
        child: Semantics(
          label: 'Pause ${pausenText(s)}',
          excludeSemantics: true,
          child: Text(pausenText(s), style: _gross.copyWith(fontSize: 56)),
        ),
      ),
      if (_pausen.isNotEmpty)
        Center(
          child: Text('Runde davor: ${pausenText(_pausen.last)}',
              style: geburtKlein),
        ),
      const SizedBox(height: 24),
      FilledButton(
        style: ausbauKnopf,
        onPressed: _einatmen,
        child: const Text('Ich atme ein'),
      ),
      const SizedBox(height: 8),
      TextButton(onPressed: _abbrechen, child: const Text('Abbrechen')),
    ];
  }

  List<Widget> _erholen() {
    final rest = (_erholSekunden - _vergangenMs / 1000).ceil().clamp(0, 15);
    return [
      ..._kopf(),
      const Text('Erholungsatem', style: _titel),
      const SizedBox(height: 8),
      const Text(
          'Atme ganz tief ein und halte die Luft sanft an. Danach lässt du '
          'los und die nächste Runde beginnt.',
          style: geburtText),
      const SizedBox(height: 24),
      Center(child: Text('$rest', style: _gross.copyWith(fontSize: 56))),
      Center(
          child: Text(
              'Sekunden halten, Pause eben: '
              '${pausenText(_pausen.isEmpty ? 0 : _pausen.last)}',
              style: geburtKlein)),
      const SizedBox(height: 16),
      TextButton(onPressed: _abbrechen, child: const Text('Abbrechen')),
    ];
  }

  List<Widget> _ergebnis() {
    final laengste =
        _pausen.isEmpty ? 0 : _pausen.reduce((a, b) => a > b ? a : b);
    final frueher = [
      for (final s in _verlauf)
        if (!identical(s, _aktuell)) s.laengste,
    ];
    final beste =
        frueher.isEmpty ? null : frueher.reduce((a, b) => a > b ? a : b);
    final v = _vorher, n = _nachher;
    return [
      const Text('Deine Runden', style: _titel),
      const SizedBox(height: 10),
      for (var i = 0; i < _pausen.length; i++)
        WBPanel(
          world: WBWorld.energie,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Row(
            children: [
              Expanded(child: Text('Runde ${i + 1}', style: geburtText)),
              Text(pausenText(_pausen[i]),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      if (_pausen.isEmpty)
        const Text('Keine Runde ganz geschafft. Das ist in Ordnung.',
            style: geburtText),
      if (v != null && n != null) ...[
        const SizedBox(height: 10),
        Text('Stimmung vorher: ${stimmungName(v)}. Jetzt: ${stimmungName(n)}.',
            style: geburtKlein),
      ],
      const SizedBox(height: 14),
      SpiritForYou(
        meaning: _pausen.isEmpty
            ? 'Du hast es ausprobiert und auf deinen Körper gehört. Das ist '
                'bei dieser Übung das Wichtigste.'
            : 'Deine längste Pause war ${pausenText(laengste)}'
                '${beste != null && laengste > beste ? ', so lang wie noch nie' : ''}'
                '. Die Zahl ist nur für dich: Sie schwankt mit Tageszeit, '
                'Schlaf und Essen.',
        today: 'Sitz nach der Übung noch eine Minute still und spür nach. '
            'Mach sie nicht direkt vor dem Schlafen, sie macht eher wach.',
        question: 'Wie fühlt sich dein Körper jetzt an?',
        source: 'Wim-Hof-Atmung',
      ),
      const SizedBox(height: 14),
      FilledButton(
        style: ausbauKnopf,
        onPressed: () => setState(() {
          _phase = _Phase.start;
          _nachher = null;
          _vorher = null;
        }),
        child: const Text('Zurück zum Anfang'),
      ),
      ..._verlaufTeil(),
    ];
  }

  List<Widget> _verlaufTeil() => [
        const WissenTitel('Dein Verlauf'),
        if (_verlauf.isEmpty)
          const Text(
              'Nach deiner ersten Übung steht hier die längste Pause jeder '
              'Sitzung. Deine Runden bleiben auf deinem Handy. Was du unten '
              'ins Tagebuch schreibst, wird bei Anmeldung mit deinem Konto '
              'gesichert.',
              style: geburtKlein),
        for (final s in _verlauf.take(20))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
                '${datumLang(s.wann)}: ${s.pausen.length} '
                '${s.pausen.length == 1 ? 'Runde' : 'Runden'}, längste Pause '
                '${pausenText(s.laengste)}',
                style: geburtText),
          ),
      ];
}
