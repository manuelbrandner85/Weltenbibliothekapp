// Self test on subliminal perception. One short picture per trial, started by
// the user, never a flicker. Without the flash (or with reduced motion) very
// pale pictures stand still instead.

import 'dart:async';
import 'dart:math';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/vorhang/schwellentest.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../botschaften/botschaften_screen.dart';
import 'original_regal.dart';

enum _Phase { start, bereit, warten, reiz, bemerkt, wahl, ergebnis }

class SchwellenTestScreen extends StatefulWidget {
  const SchwellenTestScreen({super.key, this.zufall});
  final Random? zufall;

  @override
  State<SchwellenTestScreen> createState() => _SchwellenTestScreenState();
}

class _SchwellenTestScreenState extends State<SchwellenTestScreen> {
  late final _zufall = widget.zufall ?? Random();
  var _plan = <SchwellenVersuch>[];
  var _phase = _Phase.start;
  int _nr = 0;

  /// Pale pictures that stand still instead of a short one.
  bool _ruhig = false;
  Timer? _uhr;

  SchwellenVersuch get _v => _plan[_nr];

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }

  void _los({required bool ruhig}) => setState(() {
        _ruhig = ruhig;
        _plan = schwellenPlan(_zufall);
        _nr = 0;
        _phase = _Phase.bereit;
      });

  void _zeigen() {
    if (_ruhig) {
      setState(() => _phase = _Phase.reiz);
      return;
    }
    setState(() => _phase = _Phase.warten);
    // The pause before keeps two flashes more than a second apart.
    _uhr = Timer(Duration(milliseconds: 1000 + _zufall.nextInt(700)), _blitz);
  }

  void _blitz() {
    if (!mounted) return;
    setState(() => _phase = _Phase.reiz);
    WidgetsBinding.instance.addPostFrameCallback((an) {
      if (!mounted) return;
      if (_v.leicht) {
        _uhr = Timer(const Duration(milliseconds: 300), () => _weg(an));
      } else {
        _weg(an);
      }
    });
  }

  /// Covers the picture with the next frame and notes how long it stood.
  void _weg(Duration an) {
    if (!mounted) return;
    final versuch = _v;
    setState(() => _phase = _Phase.bemerkt);
    WidgetsBinding.instance
        .addPostFrameCallback((aus) => versuch.gezeigt = aus - an);
  }

  void _antwort(int i) => setState(() {
        _v.antwort = i;
        if (_nr == _plan.length - 1) {
          _phase = _Phase.ergebnis;
        } else {
          _nr++;
          _phase = _Phase.bereit;
        }
      });

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Unterschwelliges im Test',
        children: switch (_phase) {
          _Phase.start => _anfang(context),
          _Phase.ergebnis => _ergebnis(context),
          _ => _durchgang(context),
        },
      );

  List<Widget> _anfang(BuildContext context) {
    final ruhe = MediaQuery.disableAnimationsOf(context);
    return [
      const Text(
          'Können Bilder wirken, die du gar nicht bemerkst? Finde heraus, wo '
          'deine eigene Grenze liegt. 15 Durchgänge, etwa drei Minuten.',
          style: wissenText),
      const SizedBox(height: 14),
      const WBPanel(
        world: WBWorld.vorhang,
        child: Text(
            'Bitte vorher lesen: Im Test erscheint je Durchgang ein einziges '
            'Bild für einen kurzen Moment, nie mehr als eines pro Sekunde. Es '
            'flackert nichts. Wenn du Epilepsie hast oder empfindlich auf '
            'Lichtreize reagierst, nimm trotzdem den Test ohne Einblendung.',
            style: wissenText),
      ),
      const SizedBox(height: 14),
      if (!ruhe) ...[
        _Haupt('Test mit kurzer Einblendung', () => _los(ruhig: false)),
        const SizedBox(height: 10),
        _Neben('Test ohne Einblendung', () => _los(ruhig: true)),
      ] else ...[
        const Text(
            'Dein Handy ist auf reduzierte Bewegungen gestellt. Deshalb '
            'bekommst du den Test ohne Einblendung.',
            style: wissenSub),
        const SizedBox(height: 10),
        _Haupt('Test ohne Einblendung', () => _los(ruhig: true)),
      ],
      ..._wissen(),
    ];
  }

  List<Widget> _durchgang(BuildContext context) => [
        Text('Durchgang ${_nr + 1} von ${_plan.length}', style: wissenSub),
        const SizedBox(height: 10),
        Semantics(
          image: true,
          label: 'Feld, in dem das Bild erscheint',
          excludeSemantics: true,
          child: Container(
            height: 220,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF0B0B0D),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white12),
            ),
            alignment: Alignment.center,
            child: _feld(),
          ),
        ),
        const SizedBox(height: 16),
        ...switch (_phase) {
          _Phase.bereit => [
              Text(
                  _ruhig
                      ? 'Das Bild ist sehr blass. Schau in die Mitte.'
                      : 'Schau auf das Kreuz in der Mitte.',
                  style: wissenText),
              const SizedBox(height: 12),
              _Haupt('Zeigen', _zeigen),
            ],
          _Phase.reiz when _ruhig => [
              const Text('Nimm dir Zeit.', style: wissenText),
              const SizedBox(height: 12),
              _Haupt('Weiter',
                  () => setState(() => _phase = _Phase.bemerkt)),
            ],
          _Phase.bemerkt => [
              const Text('Hast du etwas erkannt?', style: wissenText),
              const SizedBox(height: 12),
              for (final (text, ja) in const [
                ('Ja, etwas erkannt', true),
                ('Nein, nichts', false),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _Neben(text, () {
                    setState(() {
                      _v.bemerkt = ja;
                      _phase = _Phase.wahl;
                    });
                  }),
                ),
            ],
          _Phase.wahl => [
              Text(
                  _v.bemerkt == false
                      ? 'Rate trotzdem. Genau darauf kommt es an.'
                      : 'Was war es?',
                  style: wissenText),
              const SizedBox(height: 12),
              for (var i = 0; i < schwellenAntworten; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _Neben(
                      (_v.form ? schwellenFormen : schwellenWoerter)[i],
                      () => _antwort(i)),
                ),
            ],
          _ => [const Text('Gleich …', style: wissenText)],
        },
      ];

  Widget _feld() => switch (_phase) {
        _Phase.reiz => Opacity(
            opacity: !_ruhig ? .75 : (_v.leicht ? .35 : .022),
            child: _v.form
                ? CustomPaint(
                    size: const Size.square(90), painter: _Form(_v.loesung))
                : Text(schwellenWoerter[_v.loesung],
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w600)),
          ),
        // The pattern covers the after-image, as in the laboratory.
        _Phase.bemerkt || _Phase.wahl => const CustomPaint(
            size: Size(230, 100), painter: _Muster()),
        _ => const CustomPaint(size: Size.square(24), painter: _Form(3)),
      };

  List<Widget> _ergebnis(BuildContext context) {
    final e = SchwellenErgebnis(_plan);
    final prozent = (e.zufall * 100).round();
    final dauer = e.mittlereDauer;
    return [
      Text(
          '${e.trefferSchwer} von ${e.schwer.length} schweren Bildern richtig',
          style: const TextStyle(
              color: wissenGold, fontSize: 22, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      const Text(
          'Wer nur rät, trifft bei vier Antworten im Schnitt eines von vieren. '
          'Bei zehn Bildern sind das zwei bis drei Treffer.',
          style: wissenText),
      const SizedBox(height: 12),
      if (!e.brauchbar)
        Text(
            'Auch die leichten Bilder waren oft falsch '
            '(${e.trefferLeicht} von ${e.leicht.length} richtig). Damit sagt '
            'der Durchlauf wenig aus. Mach ihn gern noch einmal in Ruhe.',
            style: wissenText)
      else if (e.zufall < .05)
        Text(
            'Das ist mehr als Raten: So viele Treffer hätte man durch reinen '
            'Zufall nur in etwa ${max(1, prozent)} von 100 Durchläufen.',
            style: wissenText)
      else
        Text(
            'Das passt zu bloßem Raten: So viele Treffer oder mehr gibt es '
            'durch Zufall in etwa $prozent von 100 Durchläufen.',
            style: wissenText),
      const WissenTitel('Und was du nicht bemerkt hast?'),
      if (e.unbemerkt.isEmpty)
        const Text(
            'Du hast bei jedem schweren Bild etwas erkannt. Unter deiner '
            'Schwelle lag also keines. Deine Augen waren schneller als '
            'gedacht.',
            style: wissenText)
      else
        Text(
            'Bei ${e.unbemerkt.length} Bildern hast du „Nein, nichts“ gesagt. '
            'Davon waren trotzdem ${e.trefferUnbemerkt} richtig. '
            '${e.zufallUnbemerkt < .05 ? 'Das ist mehr als Zufall. Etwas kam offenbar an, ohne dass du es bemerkt hast.' : 'Das liegt im Bereich des Zufalls.'}',
            style: wissenText),
      if (dauer != null) ...[
        const WissenTitel('Wie kurz war es wirklich?'),
        Text(
            'Dein Handy hat die schweren Bilder im Mittel etwa '
            '${dauer.round()} Millisekunden gezeigt. Kürzer als ein '
            'Bildwechsel geht nicht: Bei 60 Bildern pro Sekunde sind das rund '
            '17 Millisekunden. Eine Dreitausendstelsekunde wie in der '
            'berühmten Kino-Geschichte schafft kein Handy.',
            style: wissenText),
      ],
      const SizedBox(height: 14),
      _Haupt('Noch einmal', () => setState(() => _phase = _Phase.start)),
      ..._wissen(),
      const SizedBox(height: 10),
      const Text(
          'Ein einzelner Durchlauf mit zehn Bildern ist kein Beweis, weder für '
          'noch gegen. Deine Antworten bleiben auf deinem Handy und werden '
          'nicht gespeichert.',
          style: wissenSub),
    ];
  }

  List<Widget> _wissen() => [
        const WissenTitel('Was erzählt wird'),
        const Text(
            '1957 behauptete der Werber James Vicary, er habe in einem Kino bei '
            'New York „Iss Popcorn“ und „Trink Coca-Cola“ für eine '
            'Dreitausendstelsekunde eingeblendet. 45.699 Besucher, 57,5 Prozent mehr Popcorn, '
            '18,1 Prozent mehr Cola.',
            style: wissenText),
        const WissenTitel('Was belegt ist'),
        const Text(
            'Vicary konnte den Versuch nicht wiederholen. 1962 gab er in der '
            'Zeitschrift Advertising Age zu, dass es eine Masche war, um '
            'Kunden zu gewinnen. Der Kinoleiter sagte später, den Versuch habe '
            'es nie gegeben.\n\n'
            'Ganz ohne Wirkung ist Unterschwelliges aber nicht. 2006 zeigten '
            'Johan Karremans und Kollegen Versuchspersonen unbemerkt den Namen '
            'eines Eistees. Danach wählten ihn mehr Leute, aber nur die, die '
            'schon durstig waren. Ein Wunsch, der nicht da ist, lässt sich so '
            'nicht einpflanzen.\n\n'
            'In der Werbung ist es in Deutschland trotzdem verboten: Paragraf '
            '8 des Medienstaatsvertrags untersagt Techniken der '
            'unterschwelligen Beeinflussung.',
            style: wissenText),
        const SizedBox(height: 10),
        const QuelleLink('Wikipedia, James Vicary (englisch)',
            'https://en.wikipedia.org/wiki/James_Vicary'),
        const QuelleLink('Wikipedia, Unterschwellige Werbung',
            'https://de.wikipedia.org/wiki/Unterschwellige_Werbung'),
        const QuelleLink('Medienstaatsvertrag, § 8',
            'https://www.gesetze-bayern.de/Content/Document/MStV-8'),
        const WissenTitel('Dazu in der App'),
        WissenVerweis(
          icon: Icons.movie_filter,
          titel: 'Versteckte Botschaften',
          kurz: 'Echte und erfundene Botschaften in Filmen',
          ziel: () => const BotschaftenScreen(),
        ),
      ];
}

class _Haupt extends StatelessWidget {
  const _Haupt(this.text, this.onTap);
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: wissenGold,
          foregroundColor: const Color(0xFF15161A),
        ),
        child: Text(text, textAlign: TextAlign.center),
      );
}

class _Neben extends StatelessWidget {
  const _Neben(this.text, this.onTap);
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(50),
          side: const BorderSide(color: Colors.white24),
        ),
        child: Text(text, textAlign: TextAlign.center),
      );
}

/// Circle, triangle, square or cross.
class _Form extends CustomPainter {
  const _Form(this.art);
  final int art;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(2, size.width / 14);
    final r = Offset.zero & size;
    switch (art) {
      case 0:
        canvas.drawOval(r, p);
      case 1:
        canvas.drawPath(
            Path()
              ..moveTo(r.center.dx, r.top)
              ..lineTo(r.right, r.bottom)
              ..lineTo(r.left, r.bottom)
              ..close(),
            p);
      case 2:
        canvas.drawRect(r, p);
      default:
        canvas.drawLine(r.topCenter, r.bottomCenter, p);
        canvas.drawLine(r.centerLeft, r.centerRight, p);
    }
  }

  @override
  bool shouldRepaint(_Form old) => old.art != art;
}

/// Still pattern of strokes that hides where the picture was.
class _Muster extends CustomPainter {
  const _Muster();

  @override
  void paint(Canvas canvas, Size size) {
    final z = Random(7);
    final p = Paint()
      ..color = const Color(0x66FFFFFF)
      ..strokeWidth = 4;
    for (var i = 0; i < 110; i++) {
      final a =
          Offset(z.nextDouble() * size.width, z.nextDouble() * size.height);
      canvas.drawLine(
          a, a + Offset.fromDirection(z.nextDouble() * pi, 22), p);
    }
  }

  @override
  bool shouldRepaint(_Muster old) => false;
}
