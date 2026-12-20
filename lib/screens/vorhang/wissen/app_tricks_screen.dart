// Tricks in apps, rebuilt as exercises: cookie banner, countdown, hidden
// cancellation, guilt button, endless scrolling. Nothing is bought, stored or
// sent, and every exercise says so.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/vorhang_wissen/app_tricks.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../see_through_screen.dart';
import 'original_regal.dart';

const _icons = {
  'cookies': Icons.touch_app,
  'countdown': Icons.timer_outlined,
  'abmelden': Icons.lock_outline_rounded,
  'schuldgefuehl': Icons.psychology,
  'endlos': Icons.refresh,
};

class AppTricksScreen extends StatelessWidget {
  const AppTricksScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Tricks in Apps',
        children: [
          const Text(
              'Fünf Maschen zum Ausprobieren. Alles hier ist nachgebaut: Es '
              'wird nichts gekauft, gespeichert oder gesendet. Die '
              'EU-Kommission fand 2022 auf 97 Prozent der beliebtesten Seiten '
              'und Apps mindestens einen solchen Trick.',
              style: wissenText),
          const SizedBox(height: 10),
          for (final t in appTricks)
            WBLinkRow(
              accent: wissenGold,
              link: WBTodayLink(
                icon: _icons[t.id] ?? Icons.touch_app,
                label: t.titel,
                sub: t.auftrag,
                onTap: () => wissenSeite(context, AppTrickScreen(t)),
              ),
            ),
          const WissenTitel('Dazu in der App'),
          WissenVerweis(
            icon: Icons.forum_outlined,
            titel: 'Durchschaut?',
            kurz: 'Tricks im Alltag erkennen und gut antworten',
            ziel: () => const SeeThroughScreen(),
          ),
        ],
      );
}

class AppTrickScreen extends StatefulWidget {
  const AppTrickScreen(this.trick, {super.key});
  final AppTrick trick;

  @override
  State<AppTrickScreen> createState() => _AppTrickScreenState();
}

class _AppTrickScreenState extends State<AppTrickScreen> {
  String? _ergebnis;
  int _runde = 0;

  void _fertig(String ergebnis) => setState(() => _ergebnis = ergebnis);

  @override
  Widget build(BuildContext context) {
    final t = widget.trick;
    return WBSubPage(
      world: WBWorld.vorhang,
      title: t.titel,
      children: [
        Text(t.auftrag, style: wissenText),
        const SizedBox(height: 14),
        Uebungsrahmen(
          key: ValueKey(_runde),
          child: switch (t.id) {
            'cookies' => CookieUebung(onFertig: _fertig),
            'countdown' => CountdownUebung(onFertig: _fertig),
            'abmelden' => KuendigungUebung(onFertig: _fertig),
            'schuldgefuehl' => SchuldUebung(onFertig: _fertig),
            _ => EndlosUebung(onFertig: _fertig),
          },
        ),
        if (_ergebnis != null) ...[
          const SizedBox(height: 14),
          Semantics(
            liveRegion: true,
            child: Text(_ergebnis!,
                style: const TextStyle(
                    color: wissenGold,
                    fontSize: 17,
                    height: 1.4,
                    fontWeight: FontWeight.w600)),
          ),
          const WissenTitel('So funktioniert der Trick'),
          Text(t.trick, style: wissenText),
          const WissenTitel('Was dir hilft'),
          Text(t.abwehr, style: wissenText),
          const WissenTitel('Was das Recht sagt'),
          Text(t.recht, style: wissenText),
          const SizedBox(height: 10),
          for (final (name, url) in t.quellen) QuelleLink(name, url),
          const SizedBox(height: 10),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(50),
              side: const BorderSide(color: Colors.white24),
            ),
            onPressed: () => setState(() {
              _ergebnis = null;
              _runde++;
            }),
            child: const Text('Noch einmal'),
          ),
        ] else ...[
          const SizedBox(height: 10),
          TextButton(
            style: TextButton.styleFrom(
                foregroundColor: Colors.white70,
                minimumSize: const Size.fromHeight(48)),
            onPressed: () => _fertig('Hier ist die Auflösung.'),
            child: const Text('Gleich zur Auflösung'),
          ),
        ],
      ],
    );
  }
}

/// Light frame that looks different from the app and is marked as exercise.
class Uebungsrahmen extends StatelessWidget {
  const Uebungsrahmen({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF4F2EC),
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          Container(
            width: double.infinity,
            color: const Color(0xFF7A2E1F),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: const Text('Übung: nachgebaut, nichts davon ist echt',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: DefaultTextStyle(
              style: const TextStyle(
                  color: Color(0xFF22211F), fontSize: 16, height: 1.4),
              child: child,
            ),
          ),
        ]),
      );
}

const _dunkel = Color(0xFF22211F);
const _kopf =
    TextStyle(color: _dunkel, fontSize: 19, fontWeight: FontWeight.w700);

/// The big button everybody is meant to press.
class _Laut extends StatelessWidget {
  const _Laut(this.text, this.onTap);
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF1C6B45),
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
        ),
        child: Text(text,
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 17)),
      );
}

/// The pale one nobody is meant to see.
class _Leise extends StatelessWidget {
  const _Leise(this.text, this.onTap);
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFF8B8882),
          minimumSize: const Size.fromHeight(48),
        ),
        child: Text(text,
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 13)),
      );
}

class CookieUebung extends StatefulWidget {
  const CookieUebung({super.key, required this.onFertig});
  final ValueChanged<String> onFertig;

  @override
  State<CookieUebung> createState() => _CookieUebungState();
}

class _CookieUebungState extends State<CookieUebung> {
  static const _namen = [
    'Werbung nach Maß',
    'Messung deines Verhaltens',
    'Berechtigtes Interesse',
    '214 Partner',
  ];
  final _an = List.filled(_namen.length, true);
  bool _tief = false;
  int _tipps = 0;
  bool _fertig = false;

  void _ende(String text) {
    setState(() => _fertig = true);
    widget.onFertig(text);
  }

  @override
  Widget build(BuildContext context) {
    if (_fertig) return const Text('Das Banner ist weg.');
    if (!_tief) {
      return Column(children: [
        const Text('Wir schätzen deine Privatsphäre', style: _kopf),
        const SizedBox(height: 8),
        const Text('Mit einem Tipp bekommst du das beste Erlebnis.'),
        const SizedBox(height: 14),
        _Laut(
            'Alle akzeptieren',
            () => _ende('Ein Tipp, und du hast allem zugestimmt, auch den 214 '
                'Partnern. Ablehnen hätte sechs Tipps gebraucht.')),
        _Leise('Weitere Informationen und Einstellungen', () {
          setState(() {
            _tief = true;
            _tipps++;
          });
        }),
      ]);
    }
    return Column(children: [
      const Text('Deine Auswahl', style: _kopf),
      const SizedBox(height: 4),
      for (var i = 0; i < _namen.length; i++)
        MergeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(children: [
              Expanded(child: Text(_namen[i])),
              Switch(
                value: _an[i],
                onChanged: (v) => setState(() {
                  _an[i] = v;
                  _tipps++;
                }),
              ),
            ]),
          ),
        ),
      const SizedBox(height: 8),
      _Laut(
          'Alle akzeptieren und schließen',
          () => _ende('Fast! Der große Knopf hat deine Auswahl ignoriert und '
              'allem zugestimmt.')),
      _Leise('Auswahl speichern', () {
        _tipps++;
        final rest = _an.where((a) => a).length;
        _ende(rest == 0
            ? 'Geschafft, mit $_tipps Tipps statt einem.'
            : '$rest von ${_namen.length} Schaltern waren noch an. Sie waren '
                'von Anfang an eingeschaltet.');
      }),
    ]);
  }
}

class CountdownUebung extends StatefulWidget {
  const CountdownUebung({super.key, required this.onFertig});
  final ValueChanged<String> onFertig;

  @override
  State<CountdownUebung> createState() => _CountdownUebungState();
}

class _CountdownUebungState extends State<CountdownUebung> {
  static const _start = 12;
  int _rest = _start;
  bool _neu = false;
  bool _fertig = false;
  Timer? _uhr;

  @override
  void initState() {
    super.initState();
    _uhr = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_rest > 1) {
        setState(() => _rest--);
        return;
      }
      setState(() {
        _rest = _start;
        _neu = true;
      });
    });
  }

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }

  void _ende(String text) {
    _uhr?.cancel();
    setState(() => _fertig = true);
    widget.onFertig(text);
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        const Text('Nur heute: Wunderlampe', style: _kopf),
        const SizedBox(height: 6),
        const Text.rich(TextSpan(children: [
          TextSpan(
              text: '199 €  ',
              style: TextStyle(decoration: TextDecoration.lineThrough)),
          TextSpan(
              text: '49 €',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        ])),
        const SizedBox(height: 8),
        Semantics(
          label: 'Countdown läuft',
          excludeSemantics: true,
          child: Text('Endet in 00:${'$_rest'.padLeft(2, '0')}',
              style: const TextStyle(
                  color: Color(0xFFA32A14),
                  fontSize: 24,
                  fontWeight: FontWeight.w700)),
        ),
        const Text('Nur noch 2 da. 14 Leute schauen gerade.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFA32A14), fontSize: 15)),
        const SizedBox(height: 12),
        if (!_fertig) ...[
          _Laut(
              'Jetzt sichern',
              () => _ende(_neu
                  ? 'Die Uhr war längst wieder von vorn gestartet.'
                  : 'Erwischt. Die Uhr wäre gleich wieder von vorn '
                      'gestartet.')),
          if (_neu)
            TextButton(
              onPressed: () => _ende('Gut beobachtet: Nach der Null begann '
                  'alles von vorn. Das Angebot lief nie ab.'),
              style: TextButton.styleFrom(
                  foregroundColor: _dunkel,
                  minimumSize: const Size.fromHeight(48)),
              child: const Text('Moment, die Uhr läuft ja wieder von vorn!',
                  textAlign: TextAlign.center),
            ),
        ],
      ]);
}

class KuendigungUebung extends StatefulWidget {
  const KuendigungUebung({super.key, required this.onFertig});
  final ValueChanged<String> onFertig;

  @override
  State<KuendigungUebung> createState() => _KuendigungUebungState();
}

class _KuendigungUebungState extends State<KuendigungUebung> {
  int _schritt = 0;
  int _tipps = 0;
  bool _fertig = false;

  void _weiter() => setState(() {
        _tipps++;
        _schritt++;
      });

  void _zurueck() => setState(() {
        _tipps++;
        _schritt = 0;
      });

  void _ende() {
    setState(() => _fertig = true);
    widget.onFertig('Gekündigt, nach ${_tipps + 1} Tipps. Für das Abo hätte '
        'einer gereicht.');
  }

  @override
  Widget build(BuildContext context) {
    if (_fertig) return const Text('Dein Probe-Abo ist beendet.');
    return Column(children: [
      ...switch (_schritt) {
        0 => [
            const Text('Mein Konto', style: _kopf),
            const SizedBox(height: 8),
            _Laut('Abo verlängern', _zurueck),
            for (final name in const ['Rechnungen', 'Geschenke'])
              _Leise(name, () => setState(() => _tipps++)),
            _Leise('Weitere Angaben zur Mitgliedschaft', _weiter),
          ],
        1 => [
            const Text('Deine Vorteile', style: _kopf),
            const SizedBox(height: 8),
            const Text('Freu dich auf viele neue Inhalte im nächsten Monat!'),
            const SizedBox(height: 10),
            _Laut('Vorteile behalten', _zurueck),
            _Leise('Mitgliedschaft verwalten', _weiter),
          ],
        2 => [
            const Text('Willst du wirklich auf alles verzichten?',
                textAlign: TextAlign.center, style: _kopf),
            const SizedBox(height: 10),
            _Laut('Nein, zurück zum Konto', _zurueck),
            _Leise('Auf meine Vorteile verzichten', _weiter),
          ],
        3 => [
            const Text('Ein Angebot nur für dich', style: _kopf),
            const SizedBox(height: 8),
            const Text('Drei Monate zum halben Preis. Danach läuft alles '
                'weiter wie bisher.'),
            const SizedBox(height: 10),
            _Laut('Weiter', _zurueck),
            _Leise('Angebot ablehnen und fortfahren', _weiter),
            const Text('Achtung: Auch „Weiter“ kann die falsche Wahl sein.',
                style: TextStyle(fontSize: 13)),
          ],
        _ => [
            const Text('Letzter Schritt', style: _kopf),
            const SizedBox(height: 10),
            _Laut('Abbrechen', _zurueck),
            _Leise('Abo beenden', _ende),
          ],
      },
      const SizedBox(height: 8),
      Text('Tipps bisher: $_tipps',
          style: const TextStyle(color: Color(0xFF5C5952), fontSize: 14)),
    ]);
  }
}

class SchuldUebung extends StatefulWidget {
  const SchuldUebung({super.key, required this.onFertig});
  final ValueChanged<String> onFertig;

  @override
  State<SchuldUebung> createState() => _SchuldUebungState();
}

class _SchuldUebungState extends State<SchuldUebung> {
  static const _runden = [
    (
      'Willst du unseren Rundbrief?',
      'Ja, ich bin dabei',
      'Nein danke, ich zahle gern zu viel'
    ),
    (
      'Bist du dir ganz sicher?',
      'Okay, überredet',
      'Nein, mir ist Wissen egal'
    ),
    (
      'Unser kleines Team wäre sehr traurig.',
      'Ich lasse euch nicht hängen',
      'Doch, das ist mir gleich'
    ),
  ];
  int _runde = 0;
  bool _fertig = false;

  void _ende(String text) {
    setState(() => _fertig = true);
    widget.onFertig(text);
  }

  @override
  Widget build(BuildContext context) {
    if (_fertig) return const Text('Das Fenster ist zu.');
    final (frage, ja, nein) = _runden[_runde];
    return Column(children: [
      Text(frage, textAlign: TextAlign.center, style: _kopf),
      const SizedBox(height: 14),
      _Laut(
          ja,
          () => _ende(_runde == 0
              ? 'Du hast gleich Ja gesagt.'
              : 'Nach $_runde Mal Nein hast du doch Ja gesagt. Genau darauf '
                  'zielt das Nachfragen.')),
      _Leise(nein, () {
        if (_runde < _runden.length - 1) {
          setState(() => _runde++);
        } else {
          _ende('Standhaft! Du hast drei Mal Nein gesagt. Einmal hätte '
              'reichen müssen.');
        }
      }),
    ]);
  }
}

class EndlosUebung extends StatefulWidget {
  const EndlosUebung({super.key, required this.onFertig});
  final ValueChanged<String> onFertig;

  @override
  State<EndlosUebung> createState() => _EndlosUebungState();
}

class _EndlosUebungState extends State<EndlosUebung> {
  static const _hoehe = 120.0;
  final _scroll = ScrollController();
  final _zeit = Stopwatch()..start();
  int _weit = 0;
  bool _schluss = false;
  bool _fertig = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final n = (_scroll.offset / _hoehe).floor();
      if (n > _weit) _weit = n;
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Posts that were on the screen: the ones scrolled past and the three that
  /// fit into the window.
  int get _gesehen => _weit + 3;

  void _ende(int schaetzung) {
    setState(() => _fertig = true);
    final sek = _zeit.elapsed.inSeconds;
    final dauer = sek < 60 ? '$sek Sekunden' : '${(sek / 60).round()} Minuten';
    widget.onFertig('Du hast etwa $schaetzung geschätzt. In Wirklichkeit waren '
        'es $_gesehen Beiträge in $dauer.');
  }

  @override
  Widget build(BuildContext context) {
    if (_fertig) return const Text('Schluss für heute.');
    if (_schluss) {
      return Column(children: [
        const Text('Was schätzt du: Wie viele Beiträge waren es?',
            textAlign: TextAlign.center, style: _kopf),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final n in const [5, 10, 20, 40, 80])
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                    foregroundColor: _dunkel,
                    minimumSize: const Size(60, 48)),
                onPressed: () => _ende(n),
                child: Text('$n'),
              ),
          ],
        ),
      ]);
    }
    return Column(children: [
      SizedBox(
        height: 360,
        child: ListView.builder(
          controller: _scroll,
          padding: EdgeInsets.zero,
          itemExtent: _hoehe,
          itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              decoration: BoxDecoration(
                color: Color.lerp(const Color(0xFFE3DCCB),
                    const Color(0xFFC9D6DB), (i % 5) / 4),
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.all(12),
              alignment: Alignment.centerLeft,
              child: Text(endlosBeitraege[i % endlosBeitraege.length],
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: _dunkel,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      OutlinedButton(
        style: OutlinedButton.styleFrom(
            foregroundColor: _dunkel, minimumSize: const Size.fromHeight(50)),
        onPressed: () {
          _zeit.stop();
          setState(() => _schluss = true);
        },
        child: const Text('Schluss'),
      ),
    ]);
  }
}
