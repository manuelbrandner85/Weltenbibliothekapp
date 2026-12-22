// "Wünsche-Rückblick": new moon wishes, sigils and bind runes in one list,
// with their state (open, fulfilled, let go). Every entry can be marked
// here; the three tools stay where they are and are linked below.

import 'dart:async';

import '../../services/wuensche_rueckblick.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/energie/geburt_seite.dart';
import '../../widgets/restriction_gate.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_material.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import 'ausbau/sigillen_screen.dart';
import 'calculators/bind_rune_screen.dart';
import 'neumond_wuensche_screen.dart';

class WuenscheRueckblickScreen extends StatefulWidget {
  const WuenscheRueckblickScreen({super.key});

  @override
  State<WuenscheRueckblickScreen> createState() =>
      _WuenscheRueckblickScreenState();
}

class _WuenscheRueckblickScreenState extends State<WuenscheRueckblickScreen> {
  List<RueckblickEintrag>? _alle;
  bool _fehler = false;

  /// Null shows all.
  RueckblickStand? _filter;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    try {
      final alle = await WuenscheRueckblick.alle();
      if (mounted) {
        setState(() {
          _alle = alle;
          _fehler = false;
        });
      }
    } catch (e) {
      debugPrint('Wünsche-Rückblick: $e');
      if (mounted) setState(() => _fehler = true);
    }
  }

  Future<void> _markiere(RueckblickEintrag e, RueckblickStand s) async {
    bool ok;
    try {
      ok = await WuenscheRueckblick.markiere(e, s);
    } catch (err) {
      debugPrint('Wünsche-Rückblick: $err');
      ok = false;
    }
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Das Speichern hat nicht geklappt. Bitte versuch es '
              'noch einmal.')));
    }
    await _lade();
  }

  Future<void> _oeffne(Widget seite) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => seite));
    if (mounted) await _lade();
  }

  static const _monate = [
    'Jan.', 'Feb.', 'März', 'Apr.', 'Mai', 'Juni', 'Juli', //
    'Aug.', 'Sep.', 'Okt.', 'Nov.', 'Dez.',
  ];

  static String _datum(DateTime d) =>
      '${d.day}. ${_monate[d.month - 1]} ${d.year}';

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _seite(context),
      );

  Widget _seite(BuildContext context) {
    final alle = _alle;
    final zahl = {
      for (final s in RueckblickStand.values)
        s: alle?.where((e) => e.stand == s).length ?? 0,
    };
    final sichtbar = [
      for (final e in alle ?? const <RueckblickEintrag>[])
        if (_filter == null || e.stand == _filter) e,
    ];
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Wünsche-Rückblick',
      onRefresh: _lade,
      children: [
        const Text(
            'Hier stehen alle deine Wünsche zusammen: die vom Neumond, deine '
            'Sigillen und deine Binderunen. Schau, was offen ist, was sich '
            'erfüllt hat und was du losgelassen hast.',
            style: geburtText),
        const SizedBox(height: 14),
        if (_fehler)
          WissenFehler('Deine Wünsche ließen sich nicht laden.',
              onRetry: () => unawaited(_lade()))
        else if (alle == null)
          const WissenLaden('Ich sammle deine Wünsche …')
        else ...[
          Wrap(spacing: 8, runSpacing: 4, children: [
            ChoiceChip(
              label: Text('Alle (${alle.length})'),
              selected: _filter == null,
              onSelected: (_) => setState(() => _filter = null),
            ),
            for (final s in RueckblickStand.values)
              ChoiceChip(
                label: Text('${s.titel} (${zahl[s]})'),
                selected: _filter == s,
                onSelected: (_) => setState(() => _filter = s),
              ),
          ]),
          const SizedBox(height: 12),
          if (alle.isEmpty)
            const Text(
                'Noch hast du keinen Wunsch aufgeschrieben. Fang unten mit '
                'einem der drei Werkzeuge an.',
                style: geburtKlein)
          else if (sichtbar.isEmpty)
            const Text('Hier ist gerade nichts.', style: geburtKlein)
          else
            for (final e in sichtbar) _karte(e),
          const WissenTitel('Zu den Werkzeugen'),
          _werkzeug(
              'Neumond-Wünsche',
              'Wünsche aufschreiben und am Vollmond '
                  'zurückschauen',
              () => _oeffne(const NeumondWuenscheScreen())),
          _werkzeug('Sigillen', 'Einen Wunsch in ein Zeichen verwandeln',
              () => _oeffne(const SigillenScreen())),
          _werkzeug('Binderune', 'Zwei oder drei Runen eine Woche lang tragen',
              () => _oeffne(const BindRuneScreen())),
          const SizedBox(height: 16),
          SpiritForYou(
            meaning: alle.isEmpty
                ? 'Ein Wunsch, den du aufschreibst, wird klarer. Hier siehst du '
                    'später, was daraus geworden ist.'
                : 'Von ${alle.length} Wünschen sind ${zahl[RueckblickStand.erfuellt]} '
                    'erfüllt, ${zahl[RueckblickStand.offen]} offen und '
                    '${zahl[RueckblickStand.losgelassen]} losgelassen. Auch '
                    'Loslassen ist ein Ergebnis.',
            today: zahl[RueckblickStand.offen]! > 0
                ? 'Nimm dir einen offenen Wunsch und schreib einen kleinen '
                    'Schritt auf, den du heute dafür tun kannst.'
                : 'Schreib heute einen neuen Wunsch auf, klein und konkret.',
            question:
                'Welcher Wunsch hat sich anders erfüllt, als du dachtest?',
            source: 'Wünsche-Rückblick',
          ),
        ],
      ],
    );
  }

  Widget _karte(RueckblickEintrag e) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: WBPanel(
          world: WBWorld.energie,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${e.quelle.titel} · ${_datum(e.am)}',
                  style: geburtKlein.copyWith(color: geburtAkzent)),
              const SizedBox(height: 4),
              Text(e.text, style: geburtText),
              if (e.hinweis.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(e.hinweis, style: geburtKlein),
              ],
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 4, children: [
                for (final s in RueckblickStand.values)
                  ChoiceChip(
                    label: Text(s.titel),
                    selected: e.stand == s,
                    onSelected: (_) {
                      if (e.stand != s) unawaited(_markiere(e, s));
                    },
                  ),
              ]),
            ],
          ),
        ),
      );

  Widget _werkzeug(String titel, String text, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: WBPanel(
          world: WBWorld.energie,
          padding: const EdgeInsets.all(14),
          onTap: onTap,
          child: Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titel,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                  Text(text, style: geburtKlein),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white54),
          ]),
        ),
      );
}

/// A small link to the look back, for the three wish tools.
class WuenscheRueckblickLink extends StatelessWidget {
  const WuenscheRueckblickLink({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const WuenscheRueckblickScreen())),
          icon: const Icon(Icons.history_rounded, size: 18),
          label: const Text('Alle Wünsche im Rückblick'),
        ),
      );
}
