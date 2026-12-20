// Final test of a branch, the same for Vorhang and Ursprung.

import 'dart:math';

import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

import '../../services/branch_boss_test_service.dart';
import '../../services/gamification_service.dart';
import '../../services/lektion_fragen.dart';
import '../../services/xp_retry_queue.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/lektion/frage_karte.dart';
import '../../widgets/lektion/lektion_sperre.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_material.dart';
import '../../widgets/wb/wb_panel.dart';

/// Loads the final test of [branch] and opens it.
Future<void> oeffneAbschluss(
  BuildContext context, {
  required WBWorld world,
  required String branch,
  required String titel,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  BossTest? test;
  var fehler = false;
  try {
    test = await BranchBossTestService.instance.forBranch(branch);
  } catch (e) {
    if (kDebugMode) debugPrint('abschluss: $e');
    fehler = true;
  }
  if (!messenger.mounted) return;
  if (test == null) {
    messenger.showSnackBar(SnackBar(
      content: Text(fehler
          ? 'Der Abschluss konnte nicht geladen werden. Prüfe deine '
              'Verbindung und versuche es noch einmal.'
          : 'Für „$titel“ gibt es noch keinen Abschluss.'),
    ));
    return;
  }
  final geladen = test;
  await navigator.push<void>(
    MaterialPageRoute(
      builder: (_) => AbschlussPruefungScreen(
        world: world,
        test: geladen,
        titel: titel,
      ),
    ),
  );
}

/// The final test below the lessons of a branch. It opens when every lesson is
/// done; before that it says which ones are missing, also on tap.
class AbschlussKarte extends StatelessWidget {
  const AbschlussKarte({
    super.key,
    required this.world,
    required this.branch,
    required this.titel,
    required this.lektionen,
    this.fehlend = const [],
    this.oeffnen,
  });

  /// Card for all lessons [module] of a branch.
  AbschlussKarte.fuer({
    super.key,
    required this.world,
    required this.branch,
    required this.titel,
    required List<Map<String, dynamic>> module,
    required this.oeffnen,
  })  : lektionen = module.length,
        fehlend = [
          for (final m in module)
            if (!lektionFertig(m)) m,
        ];

  final WBWorld world;
  final String branch;
  final String titel;
  final int lektionen;

  /// Lessons that are not done yet, and how to open one of them.
  final List<Map<String, dynamic>> fehlend;
  final ValueChanged<Map<String, dynamic>>? oeffnen;

  @override
  Widget build(BuildContext context) {
    final zu = fehlend.isNotEmpty;
    final farbe = zu ? Colors.white70 : context.wb.palette(world).primary;
    return WBPanel(
      world: world,
      onTap: () => zu
          ? zeigePruefungFehlt(
              context,
              titel: titel,
              fehlend: fehlend,
              oeffnen: (m) => oeffnen?.call(m),
            )
          : oeffneAbschluss(context,
              world: world, branch: branch, titel: titel),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Abschlussprüfung',
                  style: TextStyle(
                    color: farbe,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  zu
                      ? pruefungFehlt(fehlend, lektionen)
                      : 'Du hast alle $lektionen Lektionen geschafft. Hier '
                          'prüfst du, was hängen geblieben ist.',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            zu ? Icons.lock_outline_rounded : Icons.arrow_forward_rounded,
            color: farbe,
          ),
        ],
      ),
    );
  }
}

class AbschlussPruefungScreen extends StatefulWidget {
  const AbschlussPruefungScreen({
    super.key,
    required this.world,
    required this.test,
    required this.titel,
    this.zufall,
    this.speichern,
  });

  final WBWorld world;
  final BossTest test;
  final String titel;

  /// Both only set in tests.
  final Random? zufall;
  final Future<void> Function(BossAttemptResult)? speichern;

  @override
  State<AbschlussPruefungScreen> createState() =>
      _AbschlussPruefungScreenState();
}

class _AbschlussPruefungScreenState extends State<AbschlussPruefungScreen> {
  late final Random _zufall = widget.zufall ?? Random();
  final _rolle = ScrollController();
  final Map<int, int> _wahl = {};
  late BossTest _test = _neu();
  BossAttemptResult? _ergebnis;

  /// Passed on an earlier visit: no points this time.
  bool _schonBestanden = false;
  Future<void>? _frueher;

  @override
  void initState() {
    super.initState();
    if (widget.speichern == null) _frueher = _pruefeFrueher();
  }

  String? get _userId => Supabase.instance.client.auth.currentUser?.id;

  Future<void> _pruefeFrueher() async {
    try {
      final userId = _userId;
      if (userId == null) return;
      _schonBestanden = await BranchBossTestService.instance
          .schonBestanden(userId, widget.test.branch)
          .timeout(const Duration(seconds: 10));
      if (mounted) setState(() {});
    } catch (e) {
      if (kDebugMode) debugPrint('abschluss: earlier result unknown: $e');
    }
  }

  BossTest _neu() => widget.test.mitFragen(
      mischeFragen(widget.test.questions, _zufall)..shuffle(_zufall));

  @override
  void dispose() {
    _rolle.dispose();
    super.dispose();
  }

  void _nachOben() {
    if (_rolle.hasClients) _rolle.jumpTo(0);
  }

  Future<void> _abgeben() async {
    final n = _test.questions.length;
    if (_wahl.length < n) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(n - _wahl.length == 1
            ? 'Eine Frage ist noch offen.'
            : '${n - _wahl.length} Fragen sind noch offen.'),
      ));
      return;
    }
    final ergebnis = BranchBossTestService.instance
        .evaluate(_test, [for (var i = 0; i < n; i++) _wahl[i]!]);
    setState(() => _ergebnis = ergebnis);
    _nachOben();
    await (widget.speichern ?? _speichern)(ergebnis);
  }

  Future<void> _speichern(BossAttemptResult ergebnis) async {
    // Before the new result is stored, else every pass looks like a repeat.
    await _frueher;
    final userId = _userId;
    final gemerkt = userId != null &&
        await BranchBossTestService.instance.recordAttempt(
          userId: userId,
          branch: _test.branch,
          result: ergebnis,
        );
    if (!gemerkt) {
      _melde('Dein Ergebnis konnte nicht gespeichert werden.');
    }
    if (!ergebnis.passed) return;
    final welt = widget.world.name;
    GamificationService().checkAndUpdateStreak(welt).ignore();
    if (_schonBestanden) return;
    if (userId != null) {
      await BranchBossTestService.instance.merkeBestanden(userId, _test.branch);
    }
    final grund = 'boss_test_${_test.branch}';
    try {
      await GamificationService().addXp(welt, _test.xpReward, reason: grund);
    } catch (e) {
      if (kDebugMode) debugPrint('abschluss: points not synced: $e');
      await XpRetryQueue.enqueue(
          world: welt, xp: _test.xpReward, reason: grund);
      _melde('Deine Punkte werden beim nächsten Anmelden nachgetragen.');
    }
  }

  void _melde(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _nochmal() {
    setState(() {
      _wahl.clear();
      _ergebnis = null;
      _test = _neu();
    });
    _nachOben();
  }

  @override
  Widget build(BuildContext context) {
    final farbe = context.wb.palette(widget.world).primary;
    final ergebnis = _ergebnis;
    final fragen = _test.questions;
    final noetig = (fragen.length * _test.passPct / 100).ceil();
    return WBScaffold(
      world: widget.world,
      appBar: WBGlassAppBar(
        world: widget.world,
        title: 'Abschluss: ${widget.titel}',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _rolle,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (ergebnis == null)
                Text(
                  [
                    if ((_test.description ?? '').isNotEmpty)
                      _test.description!,
                    '${fragen.length} Fragen. Mit $noetig richtigen Antworten '
                        'hast du bestanden.',
                  ].join('\n\n'),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.45,
                  ),
                )
              else ...[
                Text(
                  ergebnis.passed ? 'Bestanden' : 'Noch nicht bestanden',
                  style: TextStyle(
                    color: farbe,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${ergebnis.correctCount} von ${ergebnis.totalCount} '
                  'Antworten sind richtig.'
                  '${!ergebnis.passed ? ' Du brauchst $noetig.' : _schonBestanden ? ' Die Punkte dafür hast du schon bekommen.' : ' Dafür gibt es ${_test.xpReward} Punkte.'}'
                  ' Unter jeder Frage steht, warum die Antwort stimmt.',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              for (var i = 0; i < fragen.length; i++)
                FrageKarte(
                  world: widget.world,
                  farbe: farbe,
                  nummer: i + 1,
                  frage: fragen[i],
                  gewaehlt: _wahl[i],
                  ausgewertet: ergebnis != null,
                  onWahl: (a) => setState(() => _wahl[i] = a),
                ),
              const SizedBox(height: 8),
              if (ergebnis == null)
                FilledButton(
                  onPressed: _abgeben,
                  child: const Text('Abgeben'),
                )
              else if (ergebnis.passed)
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Fertig'),
                )
              else
                FilledButton(
                  onPressed: _nochmal,
                  child: const Text('Noch einmal versuchen'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
