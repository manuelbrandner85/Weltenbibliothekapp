// "Wer spricht zu dir?": one question after the other, then the voice that
// fits best with the points of the next ones.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/mystiker.dart';
import '../../../data/energie/mystiker_quiz.dart';
import '../../../services/energie/mystiker_speicher.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/erklaert/erklaert_screen.dart' show BildZeile;
import '../verborgene_lehren/lehr_bausteine.dart';
import 'mystiker_mensch_screen.dart';

class MystikerQuizScreen extends StatefulWidget {
  const MystikerQuizScreen({super.key, this.wahl});

  /// Answers of an earlier quiz: shows its result at once.
  final List<int>? wahl;

  @override
  State<MystikerQuizScreen> createState() => _MystikerQuizScreenState();
}

class _MystikerQuizScreenState extends State<MystikerQuizScreen> {
  late final List<int> _wahl = [...?widget.wahl];

  bool get _fertig => _wahl.length == mystikFragen.length;

  Future<void> _antworte(int n) async {
    setState(() => _wahl.add(n));
    if (!_fertig) return;
    bool ok;
    try {
      ok = await MystikerSpeicher.sichereQuiz(_wahl);
    } catch (_) {
      ok = false;
    }
    if (ok || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Das Ergebnis ließ sich nicht aufheben, du siehst es '
            'nur jetzt.')));
  }

  @override
  Widget build(BuildContext context) => PopScope(
        // Back goes to the question before, not out of the quiz.
        canPop: _fertig || _wahl.isEmpty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) setState(_wahl.removeLast);
        },
        child: WBSubPage(
          world: WBWorld.energie,
          title: 'Wer spricht zu dir?',
          children: _fertig ? _ergebnis() : _frage(),
        ),
      );

  List<Widget> _frage() {
    final nr = _wahl.length;
    final f = mystikFragen[nr];
    return [
      Text('Frage ${nr + 1} von ${mystikFragen.length}', style: lehrSoft),
      const SizedBox(height: 8),
      LinearProgressIndicator(
        value: nr / mystikFragen.length,
        color: lehrGold,
        backgroundColor: Colors.white12,
      ),
      const SizedBox(height: 20),
      Text(f.text,
          style: const TextStyle(
              color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600)),
      const SizedBox(height: 16),
      for (var i = 0; i < f.antworten.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white24),
              minimumSize: const Size.fromHeight(56),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => unawaited(_antworte(i)),
            child: Text(f.antworten[i].text,
                style: const TextStyle(fontSize: 16, height: 1.35)),
          ),
        ),
      if (nr > 0)
        TextButton(
          style: TextButton.styleFrom(
              foregroundColor: Colors.white70, minimumSize: const Size(0, 48)),
          onPressed: () => setState(_wahl.removeLast),
          child: const Text('Eine Frage zurück'),
        ),
    ];
  }

  List<Widget> _ergebnis() {
    final e = mystikAuswertung(_wahl);
    final m = mystikerMitId(e.erste)!;
    void oeffne(String id) => Navigator.push<void>(
          context,
          MaterialPageRoute<void>(
              builder: (_) => MystikerMenschScreen(mensch: mystikerMitId(id)!)),
        );
    return [
      const Text('Zu dir spricht gerade', style: lehrSoft),
      BildZeile(
        titel: m.name,
        unter: m.wann,
        bild: m.bild.datei,
        onTap: () => oeffne(m.id),
      ),
      const SizedBox(height: 14),
      Text('„${m.worte.first.text}“', style: lehrOriginal),
      const SizedBox(height: 16),
      SpiritForYou(
        meaning: m.stimme,
        today: m.uebung.heute,
        question: 'Was möchtest du ${m.name} fragen?',
        source: 'Wer spricht zu dir?',
      ),
      const SizedBox(height: 14),
      LehrKnopf('Leben und Übung öffnen', onTap: () => oeffne(m.id)),
      const WissenTitel('Auch diese Stimmen sind dir nah'),
      for (final id in e.reihe.skip(1).take(3))
        BildZeile(
          oben: 'Passt zu ${e.prozent(id)} Prozent',
          titel: mystikerMitId(id)!.name,
          unter: mystikerMitId(id)!.kurz,
          bild: mystikerMitId(id)!.bild.datei,
          onTap: () => oeffne(id),
        ),
      const SizedBox(height: 12),
      Text(
          'So wird gezählt: Jede Antwort gibt einer Stimme 3 Punkte und einer '
          'zweiten 2. ${m.name} hat ${e.prozent(m.id)} Prozent der möglichen '
          'Punkte. Das ist ein Spiel mit Sinn, kein Test deiner Seele.',
          style: lehrSoft),
      TextButton(
        style: TextButton.styleFrom(
            foregroundColor: Colors.white70, minimumSize: const Size(0, 48)),
        onPressed: () => setState(_wahl.clear),
        child: const Text('Noch einmal antworten'),
      ),
    ];
  }
}
