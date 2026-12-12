// Contents, search and bookmarks of an open book, and the sheet for the look
// of its pages. All of them return the place to go to.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/buecher/buch_katalog.dart';
import '../../../services/buecher_service.dart';
import 'buch_schrift.dart';
import 'papier.dart';

/// A sheet of the same paper with a heading and a way back.
class _PapierSeite extends StatelessWidget {
  const _PapierSeite({
    required this.titel,
    required this.farben,
    required this.struktur,
    required this.child,
  });

  final String titel;
  final Lesefarben farben;
  final ui.Image? struktur;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: farben.papier,
        body: Papier(
          farben: farben,
          struktur: struktur,
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 20, 4),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'Zurück zum Buch',
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: Icon(
                              Icons.arrow_back,
                              color: farben.tinte,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: PlainText(
                                titel,
                                style: BuchSchrift.druck(
                                  24,
                                  farben.tinte,
                                  fett: true,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Material(
                        type: MaterialType.transparency,
                        child: child,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

// ── Contents ────────────────────────────────────────────────────────────────

class InhaltSeite extends StatefulWidget {
  const InhaltSeite({
    super.key,
    required this.buch,
    required this.inhalt,
    required this.aktuell,
    required this.farben,
    this.struktur,
  });

  final Buch buch;
  final BuchInhalt inhalt;

  /// Chapter the reader is in, -1 for none.
  final int aktuell;
  final Lesefarben farben;
  final ui.Image? struktur;

  @override
  State<InhaltSeite> createState() => _InhaltSeiteState();
}

class _InhaltSeiteState extends State<InhaltSeite> {
  static const _hoehe = 52.0;

  late final ScrollController _rolle = ScrollController(
    // Three lines above the current chapter.
    initialScrollOffset: math.max(0, widget.aktuell - 3) * _hoehe,
  );

  @override
  void dispose() {
    _rolle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.farben;
    final kapitel = widget.inhalt.kapitel;
    return _PapierSeite(
      titel: 'Inhalt',
      farben: f,
      struktur: widget.struktur,
      child: ListView.builder(
        controller: _rolle,
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 32),
        itemCount: kapitel.length,
        itemBuilder: (context, i) {
          final k = kapitel[i];
          final hier = i == widget.aktuell;
          final stil = BuchSchrift.druck(
            18,
            f.tinte,
            fett: hier || k.ebene == 1,
            hoehe: 1.2,
          );
          final prozent = (widget.inhalt.anteil(i, 0) * 100).round();
          return Semantics(
            button: true,
            selected: hier,
            label: '${_name(i)}, bei $prozent Prozent',
            excludeSemantics: true,
            onTap: () => Navigator.of(context).pop(i),
            child: InkWell(
              onTap: () => Navigator.of(context).pop(i),
              child: Container(
                constraints: const BoxConstraints(minHeight: _hoehe),
                color: hier ? f.marke.withValues(alpha: 0.2) : null,
                padding: EdgeInsets.fromLTRB(
                  k.ebene == 1 ? 30 : 50,
                  8,
                  24,
                  8,
                ),
                child: Row(
                  children: [
                    Flexible(
                      flex: 5,
                      child: PlainText(
                        _name(i),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: stil,
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
                        child: CustomPaint(
                          size: const Size(double.infinity, 2),
                          painter: _Punkte(f.blass),
                        ),
                      ),
                    ),
                    PlainText(
                      '$prozent %',
                      style: BuchSchrift.druck(16, f.blass, hoehe: 1.2),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _name(int i) {
    final titel = widget.inhalt.kapitel[i].titel.replaceAll('\n', ' ');
    return titel.isEmpty ? 'Abschnitt ${i + 1}' : titel;
  }
}

/// Dots that lead the eye to the number.
class _Punkte extends CustomPainter {
  const _Punkte(this.farbe);

  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final stift = Paint()..color = farbe;
    for (var x = size.width - 1; x > 0; x -= 6) {
      canvas.drawCircle(Offset(x, size.height / 2), 0.8, stift);
    }
  }

  @override
  bool shouldRepaint(_Punkte old) => old.farbe != farbe;
}

// ── Search ──────────────────────────────────────────────────────────────────

class Fundstelle {
  const Fundstelle({
    required this.kapitel,
    required this.start,
    required this.ende,
    required this.davor,
    required this.wort,
    required this.danach,
  });

  final int kapitel;

  /// Characters within the chapter.
  final int start;
  final int ende;
  final String davor;
  final String wort;
  final String danach;
}

/// Finds [frage] in the whole book without blocking the screen. Null when
/// [abbruch] says that nobody waits any more.
Future<List<Fundstelle>?> sucheImBuch(
  BuchInhalt inhalt,
  String frage, {
  int hoechstens = 200,
  bool Function()? abbruch,
}) async {
  final ziel = frage.trim().toLowerCase();
  final funde = <Fundstelle>[];
  if (ziel.length < 2) return funde;
  final uhr = Stopwatch()..start();
  for (var k = 0; k < inhalt.kapitel.length; k++) {
    var basis = 0;
    for (final b in inhalt.kapitel[k].bloecke) {
      final text = b.text;
      final klein = text.toLowerCase();
      // A few letters change their length in lower case; then positions
      // would be off and the block is searched as written.
      final gleich = klein.length == text.length;
      final wo = gleich ? klein : text;
      final was = gleich ? ziel : frage.trim();
      for (var i = wo.indexOf(was); i >= 0; i = wo.indexOf(was, i + 1)) {
        final ende = i + was.length;
        funde.add(
          Fundstelle(
            kapitel: k,
            start: basis + i,
            ende: basis + ende,
            davor: _ausschnitt(text, math.max(0, i - 44), i, vorn: true),
            wort: text.substring(i, ende),
            danach: _ausschnitt(
              text,
              ende,
              math.min(text.length, ende + 70),
              vorn: false,
            ),
          ),
        );
        if (funde.length >= hoechstens) return funde;
      }
      basis += text.length + 1;
      if (uhr.elapsedMilliseconds > 8) {
        await Future<void>.delayed(const Duration(milliseconds: 1));
        if (abbruch?.call() ?? false) return null;
        uhr
          ..reset()
          ..start();
      }
    }
  }
  return funde;
}

/// Surroundings of a hit, cut between words.
String _ausschnitt(String text, int von, int bis, {required bool vorn}) {
  var s = text.substring(von, bis).replaceAll('\n', ' ');
  if (vorn && von > 0) {
    final leer = s.indexOf(' ');
    s = '… ${leer < 0 ? '' : s.substring(leer + 1)}';
  } else if (!vorn && bis < text.length) {
    final leer = s.lastIndexOf(' ');
    s = '${leer < 0 ? '' : s.substring(0, leer)} …';
  }
  return s;
}

class SuchSeite extends StatefulWidget {
  const SuchSeite({
    super.key,
    required this.inhalt,
    required this.farben,
    this.struktur,
    this.frage,
  });

  final BuchInhalt inhalt;
  final Lesefarben farben;
  final ui.Image? struktur;

  /// Searched for right away when given.
  final String? frage;

  @override
  State<SuchSeite> createState() => _SuchSeiteState();
}

class _SuchSeiteState extends State<SuchSeite> {
  late final _feld = TextEditingController(text: widget.frage);
  Timer? _warten;
  List<Fundstelle>? _funde;
  int _lauf = 0;

  @override
  void initState() {
    super.initState();
    if (widget.frage != null) _suche();
  }

  @override
  void dispose() {
    _warten?.cancel();
    _feld.dispose();
    super.dispose();
  }

  void _geaendert(String _) {
    _warten?.cancel();
    _warten = Timer(const Duration(milliseconds: 350), _suche);
  }

  Future<void> _suche() async {
    _warten?.cancel();
    final lauf = ++_lauf;
    final frage = _feld.text;
    final funde = await sucheImBuch(
      widget.inhalt,
      frage,
      abbruch: () => !mounted || lauf != _lauf,
    );
    if (!mounted || lauf != _lauf || funde == null) return;
    setState(() => _funde = frage.trim().length < 2 ? null : funde);
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.farben;
    final funde = _funde;
    final rand = OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: BorderSide(color: f.blass),
    );
    return _PapierSeite(
      titel: 'Im Buch suchen',
      farben: f,
      struktur: widget.struktur,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(30, 6, 24, 10),
            child: TextField(
              controller: _feld,
              autofocus: widget.frage == null,
              onChanged: _geaendert,
              onSubmitted: (_) => _suche(),
              textInputAction: TextInputAction.search,
              style: BuchSchrift.druck(19, f.tinte),
              cursorColor: f.tinte,
              decoration: InputDecoration(
                filled: false,
                labelText: 'Wort oder Satzteil',
                labelStyle: BuchSchrift.druck(17, f.blass),
                enabledBorder: rand,
                focusedBorder: rand.copyWith(
                  borderSide: BorderSide(color: f.tinte, width: 1.5),
                ),
              ),
            ),
          ),
          if (funde != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 24, 6),
              child: Semantics(
                liveRegion: true,
                child: PlainText(
                  switch (funde.length) {
                    0 => 'Nichts gefunden. Alte Bücher schreiben manches '
                        'anders, zum Beispiel „Theil“ oder „giebt“.',
                    1 => 'Eine Stelle',
                    >= 200 => 'Die ersten 200 Stellen',
                    final n => '$n Stellen',
                  },
                  style: BuchSchrift.druck(16, f.blass),
                ),
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 32),
              itemCount: funde?.length ?? 0,
              itemBuilder: (context, i) => _zeile(funde![i], f),
            ),
          ),
        ],
      ),
    );
  }

  Widget _zeile(Fundstelle s, Lesefarben f) {
    final titel =
        widget.inhalt.kapitel[s.kapitel].titel.replaceAll('\n', ' ');
    final prozent = (widget.inhalt.anteil(s.kapitel, s.start) * 100).round();
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => Navigator.of(context).pop(s),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(30, 10, 24, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PlainText.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: s.davor),
                      TextSpan(
                        text: s.wort,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          backgroundColor: f.marke,
                        ),
                      ),
                      TextSpan(text: s.danach),
                    ],
                  ),
                  style: BuchSchrift.druck(18, f.tinte, hoehe: 1.3),
                ),
                const SizedBox(height: 2),
                PlainText(
                  titel.isEmpty ? '$prozent %' : '$titel, $prozent %',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BuchSchrift.druck(15, f.blass),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Bookmarks ───────────────────────────────────────────────────────────────

class LesezeichenSeite extends StatefulWidget {
  const LesezeichenSeite({
    super.key,
    required this.inhalt,
    required this.marken,
    required this.farben,
    this.struktur,
    required this.onEntfernen,
  });

  final BuchInhalt inhalt;
  final List<BuchLesezeichen> marken;
  final Lesefarben farben;
  final ui.Image? struktur;
  final ValueChanged<BuchLesezeichen> onEntfernen;

  @override
  State<LesezeichenSeite> createState() => _LesezeichenSeiteState();
}

class _LesezeichenSeiteState extends State<LesezeichenSeite> {
  late final List<BuchLesezeichen> _marken = [...widget.marken];

  @override
  Widget build(BuildContext context) {
    final f = widget.farben;
    return _PapierSeite(
      titel: 'Lesezeichen',
      farben: f,
      struktur: widget.struktur,
      child: _marken.isEmpty
          ? Padding(
              padding: const EdgeInsets.fromLTRB(30, 12, 24, 0),
              child: PlainText(
                'Noch kein Lesezeichen. Tippe beim Lesen in die Mitte der '
                'Seite und dann oben auf das Lesezeichen.',
                style: BuchSchrift.druck(18, f.tinte),
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [for (final m in _marken) _zeile(m, f)],
            ),
    );
  }

  Widget _zeile(BuchLesezeichen m, Lesefarben f) {
    final k = m.stelle.kapitel.clamp(0, widget.inhalt.kapitel.length - 1);
    final titel = widget.inhalt.kapitel[k].titel.replaceAll('\n', ' ');
    final prozent = (widget.inhalt.anteil(k, m.stelle.zeichen) * 100).round();
    return Row(
      children: [
        Expanded(
          child: MergeSemantics(
            child: Semantics(
              button: true,
              child: InkWell(
                onTap: () =>
                    Navigator.of(context).pop(BuchStelle(k, m.stelle.zeichen)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(30, 10, 8, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PlainText(
                        m.text,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: BuchSchrift.druck(18, f.tinte, hoehe: 1.3),
                      ),
                      const SizedBox(height: 2),
                      PlainText(
                        titel.isEmpty ? '$prozent %' : '$titel, $prozent %',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BuchSchrift.druck(15, f.blass),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Lesezeichen entfernen',
          onPressed: () {
            setState(() => _marken.remove(m));
            widget.onEntfernen(m);
          },
          icon: Icon(Icons.close, color: f.blass),
        ),
        const SizedBox(width: 12),
      ],
    );
  }
}

// ── Look of the pages ───────────────────────────────────────────────────────

class AnsichtBlatt extends StatefulWidget {
  const AnsichtBlatt({super.key, required this.start, required this.onWahl});

  final LeseEinstellung start;
  final ValueChanged<LeseEinstellung> onWahl;

  @override
  State<AnsichtBlatt> createState() => _AnsichtBlattState();
}

class _AnsichtBlattState extends State<AnsichtBlatt> {
  late LeseEinstellung _e = widget.start;

  void _setze(LeseEinstellung e) {
    unawaited(HapticFeedback.selectionClick());
    setState(() => _e = e);
    widget.onWahl(e);
  }

  @override
  Widget build(BuildContext context) {
    const stil = TextStyle(color: Colors.white, fontSize: 16);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(child: Text('Schriftgröße', style: stil)),
                _groesse('A', 16, 'Kleinere Schrift', _e.stufe > 0, -1),
                Semantics(
                  label: 'Stufe ${_e.stufe + 1} von '
                      '${LeseEinstellung.groessen.length}',
                  excludeSemantics: true,
                  child: SizedBox(
                    width: 48,
                    child: Text(
                      '${_e.stufe + 1}',
                      textAlign: TextAlign.center,
                      style: stil,
                    ),
                  ),
                ),
                _groesse(
                  'A',
                  25,
                  'Größere Schrift',
                  _e.stufe < LeseEinstellung.groessen.length - 1,
                  1,
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text('Papier', style: stil),
            const SizedBox(height: 10),
            Row(
              children: [
                _papier('hell', 'Hell'),
                const SizedBox(width: 10),
                _papier('sepia', 'Sepia'),
                const SizedBox(width: 10),
                _papier('nacht', 'Nacht'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _groesse(
    String text,
    double groesse,
    String name,
    bool an,
    int schritt,
  ) =>
      Semantics(
        label: name,
        child: OutlinedButton(
          onPressed: an
              ? () => _setze(_e.copyWith(stufe: _e.stufe + schritt))
              : null,
          style: OutlinedButton.styleFrom(
            fixedSize: const Size(60, 48),
            padding: EdgeInsets.zero,
            foregroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFF8A8072)),
          ),
          child: ExcludeSemantics(
            child: PlainText(
              text,
              textScaler: TextScaler.noScaling,
              style: TextStyle(fontSize: groesse),
            ),
          ),
        ),
      );

  Widget _papier(String name, String text) {
    final f = Lesefarben.fuer(name);
    final an = _e.papier == name;
    return Expanded(
      child: Semantics(
        button: true,
        selected: an,
        child: InkWell(
          onTap: () => _setze(_e.copyWith(papier: name)),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: f.papier,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: an ? const Color(0xFFE3C477) : const Color(0xFF6B6255),
                width: an ? 3 : 1,
              ),
            ),
            child: PlainText(text, style: BuchSchrift.druck(18, f.tinte)),
          ),
        ),
      ),
    );
  }
}
