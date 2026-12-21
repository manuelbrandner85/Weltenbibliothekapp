// Network of people: one person in the middle, everybody linked around.
// Every line has a proof; a tap on a line shows it, a tap on a person puts
// that person in the middle.

import 'dart:async';
import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_interaktiv.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'tresor_bausteine.dart';
import 'tresor_raum.dart';
import 'tresor_screen.dart';

class TresorNetzScreen extends StatefulWidget {
  const TresorNetzScreen({
    super.key,
    this.akten,
    this.personen,
    this.verbindungen,
    this.start,
    this.service,
  });

  /// Fixed data for preview pictures; without it all comes from the server.
  final List<TresorAkte>? akten;
  final List<TresorPerson>? personen;
  final List<TresorVerbindung>? verbindungen;

  /// Person in the middle at the start.
  final String? start;
  final TresorService? service;

  @override
  State<TresorNetzScreen> createState() => _TresorNetzScreenState();
}

class _TresorNetzScreenState extends State<TresorNetzScreen> {
  TresorService get _service => widget.service ?? TresorService.instance;
  List<TresorAkte> _akten = const [];
  List<TresorVerbindung> _verbindungen = const [];
  Map<String, TresorPerson> _verzeichnis = const {};
  String? _mitte;
  String? _fehler;
  bool _fertig = false;

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    try {
      final akten = widget.akten ?? await _service.eintraege();
      final personen = widget.personen ?? await _service.personen();
      final verbindungen = widget.verbindungen ?? await _service.verbindungen();
      if (!mounted) return;
      final verzeichnis = tresorPersonenVerzeichnis(personen, akten);
      final imNetz = tresorPersonenImNetz(verzeichnis, verbindungen, akten);
      setState(() {
        _akten = akten;
        _verbindungen = verbindungen;
        _verzeichnis = verzeichnis;
        _mitte = widget.start != null && verzeichnis.containsKey(widget.start)
            ? widget.start
            : imNetz.isEmpty
                ? null
                : imNetz.first.id;
        _fertig = true;
      });
    } on TresorFehler catch (e) {
      if (mounted) setState(() => _fehler = e.text);
    }
  }

  void _zeigeKante(TresorKante k) {
    final p = _verzeichnis[k.zu];
    final akten = {for (final a in _akten) a.id: a};
    unawaited(showModalBottomSheet<void>(
      context: context,
      backgroundColor: tresorFlaeche,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  '${_verzeichnis[k.von]?.name ?? k.von} und ${p?.name ?? k.zu}',
                  style: verborgenName.copyWith(
                      color: verborgenGold, fontSize: 18)),
              const SizedBox(height: 6),
              Text(
                  k.belege.length == 1
                      ? 'Ein Beleg für diese Verbindung:'
                      : '${k.belege.length} Belege für diese Verbindung:',
                  style: verborgenSub),
              for (final b in k.belege)
                VerborgenZeile(
                  titel: b.art,
                  satz: b.text,
                  draussen: b.akteId == null,
                  onTap: () {
                    final a = b.akteId == null ? null : akten[b.akteId];
                    if (a != null) {
                      Navigator.pop(c);
                      verborgenGeh(context,
                          TresorAkteScreen(a, service: widget.service));
                    } else {
                      unawaited(oeffneQuelle(c, b.url));
                    }
                  },
                ),
              if (p != null) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(c);
                    setState(() => _mitte = p.id);
                  },
                  style:
                      OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
                  icon: const Icon(Icons.hub_rounded, size: 18),
                  label: Text('${p.name} in die Mitte'),
                ),
              ],
            ],
          ),
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final imNetz = _fertig
        ? tresorPersonenImNetz(_verzeichnis, _verbindungen, _akten)
        : const <TresorPerson>[];
    final mitte = _mitte;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Personennetz',
      grund: tresorGrund,
      children: [
        if (_fehler != null)
          Text(_fehler!, style: verborgenText)
        else if (!_fertig)
          tresorLaden
        else if (mitte == null)
          const Text('Noch keine Verbindungen im Tresor.', style: verborgenText)
        else ...[
          const Text(
              'Tippe auf eine Person, um sie in die Mitte zu holen. Tippe auf '
              'eine Linie für den Beleg.',
              style: verborgenSub),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final p in imNetz)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(p.name),
                      selected: p.id == mitte,
                      onSelected: (_) => setState(() => _mitte = p.id),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(builder: (context, c) {
            final breite = c.maxWidth;
            final hoehe = math.min(520.0, math.max(340.0, breite));
            final netz = tresorNetzBauen(
                mitte, _verzeichnis, _verbindungen, _akten,
                breite: breite, hoehe: hoehe);
            return GestureDetector(
              onTapUp: (d) {
                final k = tresorKnotenBei(
                    netz, d.localPosition.dx, d.localPosition.dy);
                if (k != null) {
                  if (!k.mitte) setState(() => _mitte = k.person.id);
                  return;
                }
                final kante = tresorKanteBei(
                    netz, d.localPosition.dx, d.localPosition.dy);
                if (kante != null) _zeigeKante(kante);
              },
              child: Semantics(
                label: 'Netz um ${_verzeichnis[mitte]?.name}: '
                    '${netz.kanten.length} Verbindungen. Die Liste darunter '
                    'zeigt sie einzeln.',
                child: CustomPaint(
                  size: Size(breite, hoehe),
                  painter: _NetzMaler(netz),
                ),
              ),
            );
          }),
          TresorTitel('Verbindungen von ${_verzeichnis[mitte]?.name ?? ''}'),
          for (final k
              in tresorNetzBauen(mitte, _verzeichnis, _verbindungen, _akten)
                  .kanten)
            VerborgenZeile(
              titel: _verzeichnis[k.zu]?.name ?? k.zu,
              satz: k.belege.length == 1
                  ? k.art
                  : '${k.art} und ${k.belege.length - 1} weitere Belege',
              onTap: () => _zeigeKante(k),
            ),
        ],
      ],
    );
  }
}

class _NetzMaler extends CustomPainter {
  _NetzMaler(this.netz);
  final TresorNetz netz;

  @override
  void paint(Canvas canvas, Size size) {
    final direkt = Paint()
      ..color = verborgenGold.withValues(alpha: 0.85)
      ..strokeWidth = 2.2;
    final akte = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 1.4;
    for (final k in netz.kanten) {
      final a = netz.knotenVon(k.von);
      final b = netz.knotenVon(k.zu);
      if (a == null || b == null) continue;
      final istDirekt = k.belege.any((x) => x.akteId == null);
      canvas.drawLine(
          Offset(a.x, a.y), Offset(b.x, b.y), istDirekt ? direkt : akte);
      if (k.belege.length > 1) {
        _text(canvas, '${k.belege.length}', (a.x + b.x) / 2, (a.y + b.y) / 2,
            11, Colors.white70);
      }
    }
    for (final k in netz.knoten) {
      final r = k.mitte ? 30.0 : 22.0;
      final org = k.person.art == 'organisation';
      final fill = Paint()
        ..color = k.mitte ? verborgenGold : const Color(0xFF2A241B);
      final rand = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = verborgenGold;
      final o = Offset(k.x, k.y);
      if (org) {
        final rr = RRect.fromRectAndRadius(
            Rect.fromCircle(center: o, radius: r), const Radius.circular(8));
        canvas.drawRRect(rr, fill);
        canvas.drawRRect(rr, rand);
      } else {
        canvas.drawCircle(o, r, fill);
        canvas.drawCircle(o, r, rand);
      }
      _text(canvas, _kurz(k.person.name), k.x, k.y, k.mitte ? 13 : 11,
          k.mitte ? const Color(0xFF15120E) : Colors.white,
          fett: true);
      _text(canvas, k.person.name, k.x, k.y + r + 12, 12, Colors.white,
          breite: 120);
    }
  }

  String _kurz(String name) {
    final teile = name.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
    return teile.take(2).map((t) => t[0].toUpperCase()).join();
  }

  void _text(
      Canvas c, String t, double x, double y, double groesse, Color farbe,
      {bool fett = false, double breite = 80}) {
    final tp = TextPainter(
      text: TextSpan(
          text: t,
          style: TextStyle(
              fontFamily: 'Roboto',
              color: farbe,
              fontSize: groesse,
              fontWeight: fett ? FontWeight.w700 : FontWeight.w500,
              shadows: const [Shadow(blurRadius: 4)])),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: breite);
    tp.paint(c, Offset(x - tp.width / 2, y - tp.height / 2));
  }

  @override
  bool shouldRepaint(_NetzMaler old) => old.netz != netz;
}
