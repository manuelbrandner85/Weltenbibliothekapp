// Steering chance, after the model of the laboratory in Princeton: first the
// wish, then two thousand coins. Every run counts, also a broken off one.

import 'dart:async';
import 'dart:math';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/energie/geistversuche_speicher.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_craft.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../verborgene_lehren/lehr_bausteine.dart';
import 'reiki_sitzung_screen.dart' show UebungsKnopf, UebungsWahl;

class ZufallScreen extends StatefulWidget {
  const ZufallScreen(
      {super.key, this.zufall, this.takt = const Duration(seconds: 3)});

  /// Source of chance; tests hand in a fixed one.
  final Random? zufall;

  /// Time for one series.
  final Duration takt;

  @override
  State<ZufallScreen> createState() => _ZufallScreenState();
}

class _ZufallScreenState extends State<ZufallScreen> {
  late final Random _zufall = widget.zufall ?? Random.secure();
  bool? _hoch;
  ZufallsLauf? _lauf;
  Timer? _uhr;
  List<ZufallsLauf> _alle = const [];

  bool get _laeuft => _uhr != null;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  @override
  void dispose() {
    final offen = _uhr != null ? _lauf : null;
    _uhr?.cancel();
    // Leaving when it goes badly must not make the numbers prettier.
    if (offen != null) unawaited(GeistSpeicher.merkeLauf(offen));
    super.dispose();
  }

  Future<void> _lade() async {
    final alle = await GeistSpeicher.laeufe();
    if (mounted) setState(() => _alle = alle);
  }

  void _start() {
    final hoch = _hoch;
    if (hoch == null || _laeuft) return;
    setState(() {
      _lauf = ZufallsLauf(wann: DateTime.now(), hoch: hoch, reihen: const []);
      _uhr = Timer.periodic(widget.takt, (_) => _naechste());
    });
  }

  void _naechste() {
    final l = _lauf;
    if (l == null) return;
    final neu = ZufallsLauf(
        wann: l.wann, hoch: l.hoch, reihen: [...l.reihen, gvReihe(_zufall)]);
    if (neu.fertig) {
      _uhr?.cancel();
      _uhr = null;
      unawaited(_sichere(neu));
    }
    setState(() => _lauf = neu);
  }

  Future<void> _sichere(ZufallsLauf l) async {
    bool ok;
    try {
      ok = await GeistSpeicher.merkeLauf(l);
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Dieser Lauf ließ sich nicht speichern. Er zählt '
              'deshalb nicht mit.')));
      return;
    }
    await _lade();
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.ursprung,
          title: 'Den Zufall lenken',
          children: [
            const Text(
              'Dein Handy wirft zehn Mal zweihundert Münzen. Du legst vorher '
              'fest, was du dir wünschst: viele Einsen oder viele Nullen. Dann '
              'sitzt du eine halbe Minute lang still da und wünschst es dir.',
              style: lehrText,
            ),
            const SizedBox(height: 16),
            if (_laeuft) ..._waehrend() else ..._vorher(),
            const WissenTitel('Alle deine Läufe'),
            ..._bilanz(),
          ],
        ),
      );

  List<Widget> _vorher() {
    final fertig = _lauf;
    return [
      if (fertig != null) ...[
        _ergebnis(fertig),
        const SizedBox(height: 18),
      ],
      UebungsWahl<bool?>(
        frage: 'Was wünschst du dir?',
        antworten: const {true: 'Viele Einsen', false: 'Viele Nullen'},
        gewaehlt: _hoch,
        onWahl: (h) => setState(() => _hoch = h),
      ),
      UebungsKnopf(fertig == null ? 'Lauf beginnen' : 'Noch ein Lauf',
          onTap: _hoch == null ? null : _start),
      const SizedBox(height: 8),
      const Text(
          'Auch ein abgebrochener Lauf zählt. Sonst würde man nur die guten '
          'behalten.',
          style: lehrSoft),
    ];
  }

  List<Widget> _waehrend() {
    final l = _lauf!;
    return [
      Text(l.hoch ? 'Wünsch dir Einsen' : 'Wünsch dir Nullen',
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: lehrGold, fontSize: 20, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      const Text('Kein Druck, nur ein ruhiger Wunsch.',
          textAlign: TextAlign.center, style: lehrText),
      const SizedBox(height: 14),
      ZufallsLinie(l),
      const SizedBox(height: 10),
      Semantics(
        liveRegion: true,
        child: Text('Reihe ${l.reihen.length} von $gvReihen',
            textAlign: TextAlign.center, style: lehrText),
      ),
    ];
  }

  Widget _ergebnis(ZufallsLauf l) {
    final b = ZufallsBilanz.aus([l]);
    return WBPanel(
      world: WBWorld.ursprung,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
              '${b.treffer} von ${b.muenzen} Münzen fielen, wie du es dir '
              'gewünscht hast.',
              style: lehrOriginal),
          const SizedBox(height: 12),
          ZufallsLinie(l),
          const SizedBox(height: 10),
          Text(b.erklaerung, style: lehrText),
          const SizedBox(height: 14),
          const Text('Das heißt für dich', style: _kopf),
          const SizedBox(height: 4),
          const Text(
              'Ein einzelner Lauf sagt wenig. Erst wenn die Linie über viele '
              'Tage auf deiner Seite bleibt, wird es spannend.',
              style: lehrText),
          const SizedBox(height: 12),
          const Text('Das kannst du heute tun', style: _kopf),
          const SizedBox(height: 4),
          const Text(
              'Mach den nächsten Lauf mit dem Gegenteil. So merkst du, ob '
              'wirklich dein Wunsch den Unterschied macht.',
              style: lehrText),
        ],
      ),
    );
  }

  List<Widget> _bilanz() {
    final b = ZufallsBilanz.aus(_alle);
    return [
      if (_alle.isNotEmpty) ...[
        Text(
            '${_alle.length} ${_alle.length == 1 ? 'Lauf' : 'Läufe'}, '
            '${b.muenzen} Münzen, ${gvKomma(b.prozent)} Prozent in deine '
            'Richtung.',
            style: lehrOriginal),
        const SizedBox(height: 8),
      ],
      Text(b.erklaerung, style: lehrText),
      if (_alle.isNotEmpty) ...[
        const SizedBox(height: 8),
        const Text(
            'In Princeton suchte man nach einer Abweichung von etwa 0,1 '
            'Prozent. Dafür braucht es Millionen Münzen.',
            style: lehrSoft),
      ],
    ];
  }

  static const _kopf =
      TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600);
}

/// The running sum of a run, with the range chance usually keeps to.
class ZufallsLinie extends StatelessWidget {
  const ZufallsLinie(this.lauf, {super.key});
  final ZufallsLauf lauf;

  @override
  Widget build(BuildContext context) {
    final stand = lauf.verlauf.last;
    final wo = stand == 0
        ? 'genau in der Mitte'
        : '${stand.abs()} ${stand > 0 ? 'über' : 'unter'} der Mitte';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('In deine Richtung', style: lehrSoft),
        Semantics(
          label: 'Verlauf des Laufs, zuletzt $wo',
          // A glowing trace on the screen of an old measuring device.
          child: SizedBox(
            height: 150,
            child: WBBoard.scope(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: CustomPaint(
                    painter: _LinienMaler(lauf.verlauf),
                    child: const SizedBox.expand()),
              ),
            ),
          ),
        ),
        const Text('Dagegen', style: lehrSoft),
        const SizedBox(height: 4),
        const Text('Im hellen Bereich bleibt der reine Zufall meistens.',
            style: lehrSoft),
      ],
    );
  }
}

class _LinienMaler extends CustomPainter {
  const _LinienMaler(this.werte);
  final List<int> werte;

  /// Two standard deviations of the sum: sqrt(n) for n coins.
  static double _grenze(int reihe) => sqrt(reihe * gvMuenzen);

  @override
  void paint(Canvas canvas, Size size) {
    final hoechst = werte.fold<double>(
        _grenze(gvReihen), (a, b) => max(a, b.abs().toDouble()));
    double x(int i) => size.width * i / gvReihen;
    double y(double w) => size.height / 2 * (1 - w / (hoechst * 1.1));

    final band = Path()..moveTo(0, y(0));
    for (var i = 0; i <= gvReihen; i++) {
      band.lineTo(x(i), y(_grenze(i)));
    }
    for (var i = gvReihen; i >= 0; i--) {
      band.lineTo(x(i), y(-_grenze(i)));
    }
    band.close();
    canvas.drawPath(band, Paint()..color = const Color(0x1FFFFFFF));
    canvas.drawLine(Offset(0, y(0)), Offset(size.width, y(0)),
        Paint()..color = Colors.white38);

    final linie = Path()..moveTo(0, y(0));
    for (var i = 1; i < werte.length; i++) {
      linie.lineTo(x(i), y(werte[i].toDouble()));
    }
    craftTrace(canvas, linie, lehrGold);
    canvas.drawCircle(Offset(x(werte.length - 1), y(werte.last.toDouble())), 4,
        Paint()..color = lehrGold);
  }

  @override
  bool shouldRepaint(_LinienMaler oldDelegate) => oldDelegate.werte != werte;
}
