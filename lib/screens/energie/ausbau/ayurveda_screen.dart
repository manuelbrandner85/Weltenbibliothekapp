// Ayurveda type: questionnaire, result with food, spices, day and season,
// earlier results and the sources.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/ayurveda_bilder.dart';
import '../../../data/energie/ayurveda_daten.dart';
import '../../../data/energie/ayurveda_fragen.dart';
import '../../../data/heilkunde/traditionen.dart';
import '../../../services/energie/ayurveda_ablage.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../utils/wb_toast.dart';
import '../../../widgets/energie/rechenweg_box.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_tabs.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart';
import '../../ursprung/heilkunde/wissen_screens.dart';
import '../jahreslauf/jahreslauf_teile.dart';
import 'ayurveda_fragen_screen.dart';
import 'reiki_sitzung_screen.dart';

const _gross =
    TextStyle(color: jlGold, fontSize: 20, fontWeight: FontWeight.w600);

String _datum(DateTime d) => '${d.day}.${d.month}.${d.year}';

class AyurvedaScreen extends StatefulWidget {
  const AyurvedaScreen({super.key, this.reiter = 0, this.jetzt});

  /// Opened tab and day, for previews.
  final int reiter;
  final DateTime? jetzt;

  @override
  State<AyurvedaScreen> createState() => _AyurvedaScreenState();
}

class _AyurvedaScreenState extends State<AyurvedaScreen> {
  late int _reiter = widget.reiter;
  List<AyurvedaEintrag> _alle = const [];
  int _offen = 0;
  Dosha _dosha = Dosha.vata;
  bool _gewaehlt = false;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final alle = await AyurvedaAblage.alle();
    final offen = await AyurvedaAblage.offen();
    if (!mounted) return;
    setState(() {
      _alle = alle;
      _offen = offen.length;
      if (alle.isNotEmpty && !_gewaehlt) {
        _dosha = alle.first.ergebnis.folge.first;
      }
    });
  }

  Future<void> _frage() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const AyurvedaFragenScreen()),
    );
    _gewaehlt = false;
    await _lade();
  }

  Future<void> _loesche(AyurvedaEintrag e) async {
    final ja = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Ergebnis löschen?'),
        content: Text('Das Ergebnis vom ${_datum(e.am)} ist dann weg.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Behalten')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Löschen')),
        ],
      ),
    );
    if (ja != true) return;
    final ok = await AyurvedaAblage.loesche(e);
    if (!mounted) return;
    if (!ok) WBToast.error(context, 'Das hat nicht geklappt.');
    await _lade();
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: 'Ayurveda-Typ',
          children: [
            const UebungsBild('energie/ayurveda/kopf.webp',
                label: 'Gewürze in kleinen Schalen auf einem Holztisch.'),
            const SizedBox(height: 16),
            WBTabs(
              world: WBWorld.energie,
              labels: const ['Dein Typ', 'Essen', 'Tag und Jahr', 'Wissen'],
              selected: _reiter,
              onSelected: (i) => setState(() => _reiter = i),
            ),
            const SizedBox(height: 16),
            ...switch (_reiter) {
              0 => _typ(),
              1 => _essen(),
              2 => _tag(),
              _ => _wissen(),
            },
          ],
        ),
      );

  List<Widget> _typ() {
    final knopf = UebungsKnopf(
      _offen > 0
          ? 'Weiter bei Frage ${_offen + 1} von ${doshaFragen.length}'
          : _alle.isEmpty
              ? 'Fragebogen starten'
              : 'Noch einmal beantworten',
      icon: Icons.quiz,
      onTap: () => unawaited(_frage()),
    );
    if (_alle.isEmpty) {
      return [
        Text(
          'Ayurveda kennt drei Kräfte: Vata, Pitta und Kapha. Jeder Mensch '
          'trägt alle drei in sich, nur verschieden stark. '
          '${doshaFragen.length} kurze Fragen zeigen dir deine Mischung.',
          style: jlText,
        ),
        const SizedBox(height: 16),
        knopf,
        const SizedBox(height: 12),
        const Text('Deine Antworten bleiben auf diesem Handy.', style: jlSub),
        for (final d in Dosha.values) ...[
          WissenTitel('${d.label}: ${d.bild}'),
          Text(doshaRat[d]!.wesen, style: jlText),
        ],
      ];
    }
    return [
      AyurvedaErgebnis(eintrag: _alle.first),
      const SizedBox(height: 18),
      knopf,
      if (_alle.length > 1) ...[
        const WissenTitel('Deine früheren Ergebnisse'),
        const Text(
          'Die Lehre sagt, deine Grundnatur bleibt gleich. Ändert sich das '
          'Ergebnis, zeigt es eher, wie es dir gerade geht.',
          style: jlText,
        ),
        const SizedBox(height: 12),
        AyurvedaVerlauf(eintraege: _alle),
        const SizedBox(height: 8),
      ],
      for (final e in _alle)
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.ergebnis.titel, style: jlText),
                  Text(
                    '${_datum(e.am)}, ${[
                      for (final d in Dosha.values)
                        '${d.label} ${e.ergebnis.anteile[d]} %',
                    ].join(', ')}',
                    style: jlSub,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Ergebnis vom ${_datum(e.am)} löschen',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: const Icon(Icons.delete_outline, color: Colors.white70),
              onPressed: () => unawaited(_loesche(e)),
            ),
          ],
        ),
    ];
  }

  Widget _wahl() => UebungsWahl<Dosha>(
        frage: 'Für welche Kraft?',
        antworten: {for (final d in Dosha.values) d: d.label},
        gewaehlt: _dosha,
        onWahl: (d) => setState(() {
          _dosha = d;
          _gewaehlt = true;
        }),
      );

  List<Widget> _liste(String titel, List<String> zeilen) => [
        WissenTitel(titel),
        for (final z in zeilen)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(z, style: jlText),
          ),
      ];

  List<Widget> _essen() {
    final r = doshaRat[_dosha]!;
    return [
      _wahl(),
      Text(r.geschmack, style: jlText),
      ..._liste('Das passt gut', r.gut),
      ..._liste('Davon eher wenig', r.wenig),
      const WissenTitel('Gewürze'),
      Text(r.gewuerze.join(', '), style: jlText),
      const SizedBox(height: 18),
      const JlKarte(children: [
        Text('Gut zu wissen', style: uebungFett),
        SizedBox(height: 6),
        Text(
          'Die Listen sind Beispiele nach den sechs Geschmäckern der Charaka '
          'Samhita. Sie sind keine Diät. Bei Allergien, Diabetes oder '
          'Nierenkrankheit gilt, was dein Arzt sagt.',
          style: jlText,
        ),
      ]),
      const SizedBox(height: 8),
      for (final q in ayurvedaEssenQuellen) QuelleLink(q.name, q.url),
    ];
  }

  List<Widget> _tag() {
    final heute = widget.jetzt ?? DateTime.now();
    final zeit = jahreszeitIm(heute.month);
    return [
      _wahl(),
      ..._liste('Dein Tag mit viel ${_dosha.label}', doshaRat[_dosha]!.tag),
      const Text(
        'Diese Tipps haben wir aus den Eigenschaften der drei Kräfte '
        'abgeleitet: Gegensätze gleichen sich aus.',
        style: jlSub,
      ),
      const WissenTitel('Der Morgen für alle'),
      for (final (i, s) in ayurvedaMorgen.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text('${i + 1}. $s', style: jlText),
        ),
      for (final q in ayurvedaTagQuellen) QuelleLink(q.name, q.url),
      WissenTitel('Jetzt im ${zeit.name}'),
      JlKarte(children: [
        Text(zeit.rat, style: jlText),
        const SizedBox(height: 8),
        Text('Lieber nicht: ${zeit.meiden}', style: jlText),
      ]),
      const SizedBox(height: 12),
      for (final j in ayurvedaJahreszeiten)
        if (j != zeit)
          JlAufklappen(j.name, children: [
            Text(j.rat, style: jlText),
            const SizedBox(height: 8),
            Text('Lieber nicht: ${j.meiden}', style: jlText),
          ]),
      const SizedBox(height: 8),
      const Text(
        'Die alten Texte kennen in Indien sechs Jahreszeiten, auch eine '
        'Regenzeit. Hier stehen die vier, die zu uns passen.',
        style: jlSub,
      ),
      for (final q in ayurvedaJahrQuellen) QuelleLink(q.name, q.url),
    ];
  }

  List<Widget> _wissen() {
    final mehr = heiltraditionen.where((t) => t.id == 'ayurveda').firstOrNull;
    return [
      for (final k in ayurvedaWissen) ...[
        if (ayurvedaBilder[k.bild] case final b?)
          AktenBildKarte(WBWorld.energie, b),
        JlAbschnitt(k.titel, k.text, quellen: k.quellen),
      ],
      if (mehr != null) ...[
        const WissenTitel('Weiterlesen'),
        WBLinkRow(
          accent: jlGold,
          link: WBTodayLink(
            icon: Icons.menu_book,
            label: 'Ayurveda als Heilkunde',
            sub: 'Im Ursprung, mit Bildern und Quellen',
            onTap: () => unawaited(Navigator.push<void>(
              context,
              MaterialPageRoute(
                  builder: (_) => TraditionScreen(tradition: mehr)),
            )),
          ),
        ),
      ],
    ];
  }
}

/// The three shares and what they mean.
class AyurvedaErgebnis extends StatelessWidget {
  const AyurvedaErgebnis({super.key, required this.eintrag});
  final AyurvedaEintrag eintrag;

  @override
  Widget build(BuildContext context) {
    final e = eintrag.ergebnis;
    final anteile = e.anteile;
    final erste = doshaRat[e.folge.first]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(e.titel, style: _gross),
        const SizedBox(height: 12),
        for (final d in Dosha.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Semantics(
              label: '${d.label} ${anteile[d]} Prozent',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${d.label} ${anteile[d]} %', style: jlText),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: anteile[d]! / 100,
                    minHeight: 6,
                    color: e.typ.contains(d) ? jlGold : Colors.white38,
                    backgroundColor: Colors.white12,
                  ),
                ],
              ),
            ),
          ),
        for (final d in e.typ) ...[
          WissenTitel('${d.label}: ${d.worte}'),
          Text(doshaRat[d]!.wesen, style: jlText),
          const SizedBox(height: 6),
          Text('Zu viel davon zeigt sich so: ${doshaRat[d]!.zuviel}',
              style: jlText),
        ],
        if (e.art == TypArt.doppel) ...[
          const SizedBox(height: 10),
          const Text(
            'Du bist ein Mischtyp. Schau, welche Kraft sich gerade stärker '
            'zeigt, und richte dich nach ihr.',
            style: jlText,
          ),
        ],
        if (e.art == TypArt.ausgeglichen) ...[
          const SizedBox(height: 10),
          const Text(
            'Bei dir liegen alle drei nah beieinander. Richte dich nach der '
            'Jahreszeit und nach dem, was sich gerade zu stark anfühlt.',
            style: jlText,
          ),
        ],
        const SizedBox(height: 16),
        SpiritForYou(
          meaning: e.art == TypArt.ausgeglichen
              ? 'Deine Kräfte halten sich die Waage. Du kannst dich auf vieles '
                  'einstellen und merkst schnell, wenn etwas kippt.'
              : e.typ.map((d) => doshaRat[d]!.fuerDich).join(' '),
          today: erste.heute,
          question: 'Woran merkst du, dass dir etwas zu viel wird?',
          source: 'Ayurveda-Typ',
        ),
        const SizedBox(height: 6),
        RechenwegBox(
          tool: 'Ayurveda-Typ',
          ueberlieferung: 'ayurveda',
          accent: jlGold,
          schritte: [
            RechenSchritt(
              'Antworten',
              [
                for (final d in Dosha.values) '${d.label} ${e.punkte[d]}',
              ].join(', '),
              merken: false,
              rechnung: 'Jede deiner ${e.summe} Antworten zählt für eine der '
                  'drei Kräfte. Gezählt wird, wie oft du welche gewählt hast.',
            ),
            RechenSchritt(
              'Anteile',
              [
                for (final d in Dosha.values) '${d.label} ${anteile[d]} %',
              ].join(', '),
              merken: false,
              rechnung: [
                for (final d in Dosha.values)
                  '${e.punkte[d]} von ${e.summe} sind ${anteile[d]} %',
              ].join(', '),
            ),
            RechenSchritt(
              'Typ',
              e.titel,
              rechnung: 'Liegen zwei Kräfte höchstens 14 von 100 Teilen '
                  'auseinander, zählen beide: Das ist ein Mischtyp. Liegen '
                  'alle drei so nah, sind sie im Gleichgewicht. Sonst bestimmt '
                  'die stärkste Kraft allein den Typ.',
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Das ist ein Bild aus einer alten Lehre und keine Diagnose. Mit '
          'Beschwerden gehst du zum Arzt.',
          style: jlSub,
        ),
        QuelleLink(ayurvedaMerkmale.name, ayurvedaMerkmale.url),
      ],
    );
  }
}

/// The three shares over time, oldest on the left, as lines.
class AyurvedaVerlauf extends StatelessWidget {
  const AyurvedaVerlauf({super.key, required this.eintraege});

  /// Newest first, as [AyurvedaAblage.alle] gives them.
  final List<AyurvedaEintrag> eintraege;

  static const farben = {
    Dosha.vata: Color(0xFF9EC9F0),
    Dosha.pitta: Color(0xFFF08A5D),
    Dosha.kapha: Color(0xFF8FD19E),
  };

  @override
  Widget build(BuildContext context) {
    final alt = eintraege.reversed.toList();
    final erste = alt.first;
    final letzte = alt.last;
    return Semantics(
      label: 'Verlauf deiner Ergebnisse: ${[
        for (final d in Dosha.values)
          '${d.label} von ${erste.ergebnis.anteile[d]} auf '
              '${letzte.ergebnis.anteile[d]} Prozent',
      ].join(', ')}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 150,
            width: double.infinity,
            child: CustomPaint(painter: _VerlaufMaler(alt)),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              for (final d in Dosha.values)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 14, height: 4, color: farben[d]),
                    const SizedBox(width: 6),
                    Text(
                        '${d.label} ${erste.ergebnis.anteile[d]} → '
                        '${letzte.ergebnis.anteile[d]} %',
                        style: jlSub),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VerlaufMaler extends CustomPainter {
  _VerlaufMaler(this.alt);

  /// Oldest first.
  final List<AyurvedaEintrag> alt;

  @override
  void paint(Canvas canvas, Size size) {
    const oben = 8.0;
    const unten = 8.0;
    final hoehe = size.height - oben - unten;
    final raster = Paint()
      ..color = Colors.white12
      ..strokeWidth = 1;
    for (final p in [0, 50, 100]) {
      final y = oben + hoehe * (1 - p / 100);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), raster);
    }
    final n = alt.length;
    double x(int i) => n == 1 ? size.width / 2 : size.width * i / (n - 1);
    for (final d in Dosha.values) {
      final pfad = Path();
      final linie = Paint()
        ..color = AyurvedaVerlauf.farben[d]!
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      final punkt = Paint()..color = AyurvedaVerlauf.farben[d]!;
      for (var i = 0; i < n; i++) {
        final y = oben + hoehe * (1 - alt[i].ergebnis.anteile[d]! / 100);
        if (i == 0) {
          pfad.moveTo(x(i), y);
        } else {
          pfad.lineTo(x(i), y);
        }
        canvas.drawCircle(Offset(x(i), y), 3.5, punkt);
      }
      canvas.drawPath(pfad, linie);
    }
  }

  @override
  bool shouldRepaint(_VerlaufMaler old) => old.alt != alt;
}
