// Image workshop (Weltenbibliothek 7.0): edit like Photopea (item 11),
// shrink like Squoosh (12), cut out like remove.bg (13) and paint away like
// Cleanup.pictures (14). All on the phone, see services/frei/bild_werkzeuge.

import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../../services/frei/bild_werkzeuge.dart';
import 'frei_ui.dart';

// ---------------------------------------------------------------------------
// Shared display
// ---------------------------------------------------------------------------

Future<ui.Image> _alsUiBild(Rgba b) {
  final c = Completer<ui.Image>();
  ui.decodeImageFromPixels(
      b.daten, b.breite, b.hoehe, ui.PixelFormat.rgba8888, c.complete);
  return c.future;
}

/// Shows an [Rgba] picture; taps and strokes come back in its pixels.
class RgbaAnsicht extends StatefulWidget {
  const RgbaAnsicht({
    super.key,
    required this.bild,
    this.schachbrett = false,
    this.onTipp,
    this.onStrich,
    this.onStrichEnde,
    this.ueber,
  });

  final Rgba bild;

  /// Grey squares behind transparent parts.
  final bool schachbrett;
  final void Function(int x, int y)? onTipp;
  final void Function(int x, int y)? onStrich;
  final VoidCallback? onStrichEnde;

  /// Painter on top (e.g. the brush marks), in widget coordinates.
  final CustomPainter Function(double skala)? ueber;

  @override
  State<RgbaAnsicht> createState() => _RgbaAnsichtState();
}

class _RgbaAnsichtState extends State<RgbaAnsicht> {
  ui.Image? _ui;

  @override
  void initState() {
    super.initState();
    _wandeln();
  }

  @override
  void didUpdateWidget(RgbaAnsicht old) {
    super.didUpdateWidget(old);
    if (!identical(old.bild, widget.bild)) _wandeln();
  }

  Future<void> _wandeln() async {
    final b = widget.bild;
    final i = await _alsUiBild(b);
    if (!mounted || !identical(b, widget.bild)) {
      i.dispose();
      return;
    }
    final alt = _ui;
    setState(() => _ui = i);
    alt?.dispose();
  }

  @override
  void dispose() {
    _ui?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.bild;
    return AspectRatio(
      aspectRatio: b.breite / b.hoehe,
      child: LayoutBuilder(builder: (context, box) {
        final skala = box.maxWidth / b.breite;
        (int, int) pixel(Offset p) => (
              (p.dx / skala).floor().clamp(0, b.breite - 1),
              (p.dy / skala).floor().clamp(0, b.hoehe - 1),
            );
        return GestureDetector(
          onTapUp: widget.onTipp == null
              ? null
              : (d) {
                  final p = pixel(d.localPosition);
                  widget.onTipp!(p.$1, p.$2);
                },
          onPanStart: widget.onStrich == null
              ? null
              : (d) {
                  final p = pixel(d.localPosition);
                  widget.onStrich!(p.$1, p.$2);
                },
          onPanUpdate: widget.onStrich == null
              ? null
              : (d) {
                  final p = pixel(d.localPosition);
                  widget.onStrich!(p.$1, p.$2);
                },
          onPanEnd: widget.onStrichEnde == null
              ? null
              : (_) => widget.onStrichEnde!(),
          child: CustomPaint(
            painter: widget.schachbrett ? const _Schachbrett() : null,
            foregroundPainter: widget.ueber?.call(skala),
            child: _ui == null
                ? const Center(child: CircularProgressIndicator())
                : RawImage(image: _ui, fit: BoxFit.fill),
          ),
        );
      }),
    );
  }
}

class _Schachbrett extends CustomPainter {
  const _Schachbrett();

  @override
  void paint(Canvas canvas, Size size) {
    const k = 12.0;
    final hell = Paint()..color = const Color(0xFF3A3A3E);
    final dunkel = Paint()..color = const Color(0xFF26262A);
    for (var y = 0.0; y < size.height; y += k) {
      for (var x = 0.0; x < size.width; x += k) {
        final gerade = ((x / k).floor() + (y / k).floor()).isEven;
        canvas.drawRect(Rect.fromLTWH(x, y, k, k), gerade ? hell : dunkel);
      }
    }
  }

  @override
  bool shouldRepaint(_Schachbrett old) => false;
}

String _bildFehlerText(Object e) => e is BildFehler
    ? e.meldung
    : 'Das hat nicht geklappt. Bitte versuch es mit einem anderen Bild.';

/// Loads a picked photo in the background.
Future<Rgba?> _ladeFoto(BuildContext context) async {
  final bytes = await freiBildWaehlen(context);
  if (bytes == null) return null;
  return compute(bildLadenAuftrag, bytes);
}

Widget _regler(String name, double wert, ValueChanged<double> neu,
        {ValueChanged<double>? fertig, double min = -100, double max = 100}) =>
    Row(
      children: [
        SizedBox(
          width: 104,
          child: Text(name,
              style: const TextStyle(color: kFreiLeise, fontSize: 14)),
        ),
        Expanded(
          child: Slider(
            value: wert,
            min: min,
            max: max,
            label: wert.round().toString(),
            onChanged: neu,
            onChangeEnd: fertig,
          ),
        ),
        SizedBox(
          width: 40,
          child: Text(wert.round().toString(),
              textAlign: TextAlign.right,
              style: const TextStyle(color: kFreiText, fontSize: 14)),
        ),
      ],
    );

// ---------------------------------------------------------------------------
// Item 11: edit
// ---------------------------------------------------------------------------

class BildBearbeitenTool extends StatefulWidget {
  const BildBearbeitenTool({super.key, this.start});

  /// Picture to start with (tests and screenshots).
  final Rgba? start;

  @override
  State<BildBearbeitenTool> createState() => _BildBearbeitenToolState();
}

class _BildBearbeitenToolState extends State<BildBearbeitenTool> {
  Rgba? _basis;
  Rgba? _vorschauBasis;
  Rgba? _vorschau;
  Anpassung _a = const Anpassung();
  BildFilter _filter = BildFilter.keiner;
  bool _busy = false;
  String? _fehler;
  int _lauf = 0;

  @override
  void initState() {
    super.initState();
    if (widget.start != null) _setzen(widget.start!);
  }

  void _setzen(Rgba b) {
    _basis = b;
    _vorschauBasis = verkleinernRgba(b, 900);
    _vorschau = _vorschauBasis;
    _aktualisieren();
  }

  Future<void> _waehlen() async {
    setState(() {
      _busy = true;
      _fehler = null;
    });
    try {
      final b = await _ladeFoto(context);
      if (b != null && mounted) {
        setState(() {
          _a = const Anpassung();
          _filter = BildFilter.keiner;
          _setzen(b);
        });
      }
    } catch (e) {
      if (mounted) setState(() => _fehler = _bildFehlerText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Applies sliders and filter to the small preview; the newest call wins.
  Future<void> _aktualisieren() async {
    final vb = _vorschauBasis;
    if (vb == null) return;
    final lauf = ++_lauf;
    final r = await compute(bearbeiten, BearbeitAuftrag(vb, _a, _filter));
    if (mounted && lauf == _lauf) setState(() => _vorschau = r);
  }

  void _geometrie(Rgba Function(Rgba) schritt) {
    final b = _basis;
    if (b == null) return;
    setState(() => _setzen(schritt(b)));
  }

  Future<void> _teilen() async {
    final b = _basis;
    if (b == null) return;
    setState(() => _busy = true);
    try {
      final fertig = await compute(bearbeiten, BearbeitAuftrag(b, _a, _filter));
      final png = await compute(alsPngAuftrag, fertig);
      if (!mounted) return;
      await freiTeilen(
          context, png, 'bild_${DateTime.now().millisecondsSinceEpoch}.png');
    } catch (e) {
      if (mounted) setState(() => _fehler = _bildFehlerText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = _vorschau;
    return FreiSeite(
      titel: 'Bild bearbeiten',
      aktionen: [
        if (v != null)
          IconButton(
            tooltip: 'Anderes Foto',
            icon: const Icon(Icons.photo_library_outlined),
            onPressed: _busy ? null : _waehlen,
          ),
      ],
      kinder: [
        if (v == null) ...[
          const FreiErklaerung(
            'Helligkeit, Kontrast, Farben, Filter, Drehen und Zuschneiden. '
            'Das Foto bleibt auf deinem Handy, das Original wird nicht '
            'verändert.',
          ),
          FreiBildLeer(
            text: 'Wähle ein Foto aus deiner Galerie.',
            onWaehlen: _waehlen,
          ),
        ] else ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: RgbaAnsicht(bild: v),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            children: [
              IconButton(
                tooltip: 'Nach rechts drehen',
                icon: const Icon(Icons.rotate_right),
                onPressed: () => _geometrie(drehen),
              ),
              IconButton(
                tooltip: 'Spiegeln',
                icon: const Icon(Icons.swap_horiz_rounded),
                onPressed: () => _geometrie(spiegeln),
              ),
              PopupMenuButton<(int, int)>(
                tooltip: 'Zuschneiden',
                icon: const Icon(Icons.crop_portrait_outlined),
                onSelected: (r) =>
                    _geometrie((b) => zuschneiden(b, r.$1, r.$2)),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: (1, 1), child: Text('Quadrat 1:1')),
                  PopupMenuItem(value: (4, 5), child: Text('Hochformat 4:5')),
                  PopupMenuItem(value: (9, 16), child: Text('Handy 9:16')),
                  PopupMenuItem(value: (16, 9), child: Text('Breit 16:9')),
                  PopupMenuItem(value: (3, 2), child: Text('Foto 3:2')),
                ],
              ),
              IconButton(
                tooltip: 'Regler zurücksetzen',
                icon: const Icon(Icons.restart_alt_rounded),
                onPressed: () {
                  setState(() {
                    _a = const Anpassung();
                    _filter = BildFilter.keiner;
                  });
                  _aktualisieren();
                },
              ),
            ],
          ),
          FreiKarte(
            child: Column(
              children: [
                _regler('Helligkeit', _a.helligkeit, (x) {
                  setState(() => _a = Anpassung(
                      helligkeit: x,
                      kontrast: _a.kontrast,
                      saettigung: _a.saettigung,
                      waerme: _a.waerme));
                  _aktualisieren();
                }),
                _regler('Kontrast', _a.kontrast, (x) {
                  setState(() => _a = Anpassung(
                      helligkeit: _a.helligkeit,
                      kontrast: x,
                      saettigung: _a.saettigung,
                      waerme: _a.waerme));
                  _aktualisieren();
                }),
                _regler('Farbe', _a.saettigung, (x) {
                  setState(() => _a = Anpassung(
                      helligkeit: _a.helligkeit,
                      kontrast: _a.kontrast,
                      saettigung: x,
                      waerme: _a.waerme));
                  _aktualisieren();
                }),
                _regler('Wärme', _a.waerme, (x) {
                  setState(() => _a = Anpassung(
                      helligkeit: _a.helligkeit,
                      kontrast: _a.kontrast,
                      saettigung: _a.saettigung,
                      waerme: x));
                  _aktualisieren();
                }),
              ],
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in BildFilter.values)
                ChoiceChip(
                  label: Text(kFilterNamen[f]!),
                  selected: _filter == f,
                  onSelected: (_) {
                    setState(() => _filter = f);
                    _aktualisieren();
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          FreiKnopf(
            text: 'Fertig: Teilen oder speichern',
            icon: Icons.ios_share_rounded,
            busy: _busy,
            onPressed: _teilen,
          ),
        ],
        if (_fehler != null) ...[
          const SizedBox(height: 12),
          FreiMeldung(_fehler!),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Item 12: shrink
// ---------------------------------------------------------------------------

class BildVerkleinernTool extends StatefulWidget {
  const BildVerkleinernTool({super.key});

  @override
  State<BildVerkleinernTool> createState() => _BildVerkleinernToolState();
}

class _BildVerkleinernToolState extends State<BildVerkleinernTool> {
  Uint8List? _original;
  Verkleinert? _ergebnis;
  double _qualitaet = 75;
  int _seite = 1920;
  BildFormat _format = BildFormat.jpg;
  bool _busy = false;
  String? _fehler;

  static const _seiten = {
    100000: 'Wie das Original',
    2560: '2560 px',
    1920: '1920 px',
    1280: '1280 px',
    800: '800 px',
  };

  Future<void> _waehlen() async {
    final b = await freiBildWaehlen(context);
    if (b == null || !mounted) return;
    setState(() {
      _original = b;
      _ergebnis = null;
      _fehler = null;
    });
    await _rechnen();
  }

  Future<void> _rechnen() async {
    final o = _original;
    if (o == null) return;
    setState(() {
      _busy = true;
      _fehler = null;
    });
    try {
      final r = await compute(verkleinern,
          VerkleinerAuftrag(o, _seite, _qualitaet.round(), _format));
      if (mounted) setState(() => _ergebnis = r);
    } catch (e) {
      if (mounted) setState(() => _fehler = _bildFehlerText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = _original;
    final r = _ergebnis;
    final ersparnis = o != null && r != null
        ? ((1 - r.bytes.length / o.length) * 100).round()
        : 0;
    return FreiSeite(
      titel: 'Bild verkleinern',
      kinder: [
        const FreiErklaerung(
          'Macht Fotos kleiner, damit sie schneller verschickt sind und '
          'weniger Platz brauchen. Du siehst vorher, wie groß die Datei wird.',
        ),
        if (o == null)
          FreiBildLeer(
              text: 'Wähle ein Foto aus deiner Galerie.', onWaehlen: _waehlen)
        else ...[
          if (r != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.memory(r.bytes, gaplessPlayback: true),
            ),
          const SizedBox(height: 12),
          FreiKarte(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r == null
                      ? 'Vorher: ${groesseText(o.length)}'
                      : 'Vorher: ${groesseText(o.length)}   Nachher: '
                          '${groesseText(r.bytes.length)}',
                  style: const TextStyle(
                      color: kFreiText,
                      fontSize: 16,
                      fontWeight: FontWeight.w600),
                ),
                if (r != null)
                  Text(
                    '${r.breite} × ${r.hoehe} Pixel · '
                    '${ersparnis >= 0 ? '$ersparnis % kleiner' : '${-ersparnis} % größer'}',
                    style: TextStyle(
                        color: ersparnis >= 0 ? kFreiGut : kFreiWarn,
                        fontSize: 14),
                  ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('JPG (Fotos)'),
                      selected: _format == BildFormat.jpg,
                      onSelected: (_) {
                        setState(() => _format = BildFormat.jpg);
                        _rechnen();
                      },
                    ),
                    ChoiceChip(
                      label: const Text('PNG (Grafiken)'),
                      selected: _format == BildFormat.png,
                      onSelected: (_) {
                        setState(() => _format = BildFormat.png);
                        _rechnen();
                      },
                    ),
                  ],
                ),
                if (_format == BildFormat.jpg)
                  _regler('Qualität', _qualitaet,
                      (x) => setState(() => _qualitaet = x),
                      fertig: (_) => _rechnen(), min: 10, max: 100),
                const SizedBox(height: 4),
                const Text('Längste Seite',
                    style: TextStyle(color: kFreiLeise, fontSize: 14)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in _seiten.entries)
                      ChoiceChip(
                        label: Text(e.value),
                        selected: _seite == e.key,
                        onSelected: (_) {
                          setState(() => _seite = e.key);
                          _rechnen();
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          FreiKnopf(
            text: 'Fertig: Teilen oder speichern',
            icon: Icons.ios_share_rounded,
            busy: _busy,
            onPressed: r == null
                ? null
                : () => freiTeilen(
                    context,
                    r.bytes,
                    'klein_${DateTime.now().millisecondsSinceEpoch}.'
                    '${r.format == BildFormat.png ? 'png' : 'jpg'}',
                    mime: r.format == BildFormat.png
                        ? 'image/png'
                        : 'image/jpeg'),
          ),
          const SizedBox(height: 8),
          TextButton(
              onPressed: _waehlen, child: const Text('Anderes Foto wählen')),
        ],
        if (_fehler != null) FreiMeldung(_fehler!),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Item 13: cut out
// ---------------------------------------------------------------------------

class FreistellenTool extends StatefulWidget {
  const FreistellenTool({super.key, this.start});
  final Rgba? start;

  @override
  State<FreistellenTool> createState() => _FreistellenToolState();
}

class _FreistellenToolState extends State<FreistellenTool> {
  Rgba? _original;
  Rgba? _bild;
  final List<Rgba> _schritte = [];
  double _toleranz = 30;
  bool _busy = false;
  String? _fehler;

  @override
  void initState() {
    super.initState();
    if (widget.start != null) {
      _original = widget.start;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _automatisch();
      });
    }
  }

  Future<void> _waehlen() async {
    setState(() {
      _busy = true;
      _fehler = null;
    });
    try {
      final b = await _ladeFoto(context);
      if (b != null && mounted) {
        _original = b;
        _schritte.clear();
        await _automatisch();
      }
    } catch (e) {
      if (mounted) setState(() => _fehler = _bildFehlerText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _automatisch() async {
    final o = _original;
    if (o == null) return;
    setState(() => _busy = true);
    final r =
        await compute(freistellen, FreistellAuftrag(o, _toleranz.round()));
    if (!mounted) return;
    setState(() {
      _schritte.clear();
      _bild = r;
      _busy = false;
      final anteil = durchsichtigAnteil(r);
      _fehler = anteil < 0.02
          ? 'Ich habe keinen gleichmäßigen Hintergrund gefunden. Stell die '
              'Genauigkeit höher oder tippe auf den Hintergrund.'
          : anteil > 0.97
              ? 'Fast alles wurde entfernt. Stell die Genauigkeit niedriger.'
              : null;
    });
  }

  Future<void> _tipp(int x, int y) async {
    final b = _bild;
    if (b == null || _busy) return;
    setState(() => _busy = true);
    final r = await compute(freistellen,
        FreistellAuftrag(b, _toleranz.round(), punktX: x, punktY: y));
    if (!mounted) return;
    setState(() {
      _schritte.add(b);
      _bild = r;
      _busy = false;
      _fehler = null;
    });
  }

  Future<void> _teilen() async {
    final b = _bild;
    if (b == null) return;
    setState(() => _busy = true);
    try {
      final png = await compute(alsPngAuftrag, b);
      if (mounted) {
        await freiTeilen(context, png,
            'freigestellt_${DateTime.now().millisecondsSinceEpoch}.png');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = _bild;
    return FreiSeite(
      titel: 'Hintergrund entfernen',
      kinder: [
        const FreiErklaerung(
          'Entfernt einen ruhigen, gleichmäßigen Hintergrund, zum Beispiel '
          'eine Wand oder einen Himmel. Tippe danach auf Reste, um sie auch '
          'zu entfernen. Bei bunten, unruhigen Hintergründen klappt es '
          'nicht gut.',
        ),
        if (b == null)
          _original == null
              ? FreiBildLeer(
                  text: 'Wähle ein Foto mit ruhigem Hintergrund.',
                  onWaehlen: _waehlen)
              : const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()))
        else ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: RgbaAnsicht(bild: b, schachbrett: true, onTipp: _tipp),
          ),
          const SizedBox(height: 6),
          const Text('Tippe auf eine Stelle, die auch weg soll.',
              textAlign: TextAlign.center,
              style: TextStyle(color: kFreiLeise, fontSize: 14)),
          const SizedBox(height: 8),
          FreiKarte(
            child: Column(
              children: [
                _regler('Genauigkeit', _toleranz,
                    (x) => setState(() => _toleranz = x),
                    fertig: (_) => _automatisch(), min: 5, max: 80),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton.icon(
                      onPressed: _schritte.isEmpty || _busy
                          ? null
                          : () =>
                              setState(() => _bild = _schritte.removeLast()),
                      icon: const Icon(Icons.undo_rounded, size: 18),
                      label: const Text('Zurück'),
                    ),
                    TextButton.icon(
                      onPressed: _busy ? null : _automatisch,
                      icon: const Icon(Icons.restart_alt_rounded, size: 18),
                      label: const Text('Neu'),
                    ),
                    TextButton.icon(
                      onPressed: _busy ? null : _waehlen,
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const Text('Anderes Foto'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          FreiKnopf(
            text: 'Fertig: als PNG teilen',
            icon: Icons.ios_share_rounded,
            busy: _busy,
            onPressed: _teilen,
          ),
        ],
        if (_fehler != null) ...[
          const SizedBox(height: 12),
          FreiMeldung(_fehler!, farbe: kFreiWarn, icon: Icons.info_outline),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Item 14: paint away
// ---------------------------------------------------------------------------

class WegmalenTool extends StatefulWidget {
  const WegmalenTool({super.key, this.start});
  final Rgba? start;

  @override
  State<WegmalenTool> createState() => _WegmalenToolState();
}

class _Pinsel extends CustomPainter {
  _Pinsel(this.punkte, this.radius, this.skala);
  final List<int> punkte;
  final int radius;
  final double skala;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0x99EB6965);
    for (var k = 0; k + 1 < punkte.length; k += 2) {
      canvas.drawCircle(
          Offset(punkte[k] * skala, punkte[k + 1] * skala), radius * skala, p);
    }
  }

  @override
  bool shouldRepaint(_Pinsel old) => true;
}

class _WegmalenToolState extends State<WegmalenTool> {
  Rgba? _bild;
  final List<Rgba> _schritte = [];
  final List<int> _punkte = [];
  double _pinsel = 3;
  bool _busy = false;
  String? _fehler;

  @override
  void initState() {
    super.initState();
    _bild = widget.start;
  }

  /// Brush radius in image pixels: 1..10 % of the short side / 4.
  int get _radius {
    final b = _bild;
    if (b == null) return 10;
    final kurz = b.breite < b.hoehe ? b.breite : b.hoehe;
    return (kurz * _pinsel / 100).round().clamp(2, 400);
  }

  Future<void> _waehlen() async {
    setState(() {
      _busy = true;
      _fehler = null;
    });
    try {
      final b = await _ladeFoto(context);
      if (b != null && mounted) {
        setState(() {
          _bild = b;
          _schritte.clear();
          _punkte.clear();
        });
      }
    } catch (e) {
      if (mounted) setState(() => _fehler = _bildFehlerText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _strich(int x, int y) {
    if (_busy) return;
    final n = _punkte.length;
    // Fill gaps of fast strokes so the mark has no holes.
    if (n >= 2) {
      final lx = _punkte[n - 2], ly = _punkte[n - 1];
      final dx = x - lx, dy = y - ly;
      final schritte =
          ((dx.abs() > dy.abs() ? dx.abs() : dy.abs()) / (_radius / 2)).ceil();
      for (var s = 1; s < schritte; s++) {
        _punkte
          ..add(lx + dx * s ~/ schritte)
          ..add(ly + dy * s ~/ schritte);
      }
    }
    setState(() => _punkte
      ..add(x)
      ..add(y));
  }

  Future<void> _anwenden() async {
    final b = _bild;
    if (b == null || _punkte.isEmpty) return;
    setState(() {
      _busy = true;
      _fehler = null;
    });
    try {
      final maske = maskeAusPunkten(b.breite, b.hoehe, _punkte, _radius);
      final r = await compute(wegmalen, WegmalAuftrag(b, maske));
      if (!mounted) return;
      setState(() {
        _schritte.add(b);
        _bild = r;
        _punkte.clear();
      });
    } catch (e) {
      if (mounted) setState(() => _fehler = _bildFehlerText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _teilen() async {
    final b = _bild;
    if (b == null) return;
    setState(() => _busy = true);
    try {
      final png = await compute(alsPngAuftrag, b);
      if (mounted) {
        await freiTeilen(context, png,
            'bereinigt_${DateTime.now().millisecondsSinceEpoch}.png');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = _bild;
    return FreiSeite(
      titel: 'Störendes wegmalen',
      kinder: [
        const FreiErklaerung(
          'Male über einen Fleck, ein Kabel oder eine Person im Hintergrund. '
          'Die Stelle wird aus ihrer Umgebung aufgefüllt. Am besten klappt '
          'es bei kleinen Dingen auf ruhigem Grund.',
        ),
        if (b == null)
          FreiBildLeer(
              text: 'Wähle ein Foto aus deiner Galerie.', onWaehlen: _waehlen)
        else ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: RgbaAnsicht(
              bild: b,
              onStrich: _strich,
              ueber: (skala) => _Pinsel(List.of(_punkte), _radius, skala),
            ),
          ),
          const SizedBox(height: 8),
          FreiKarte(
            child: Column(
              children: [
                _regler('Pinsel', _pinsel, (x) => setState(() => _pinsel = x),
                    min: 1, max: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton.icon(
                      onPressed: _punkte.isEmpty || _busy
                          ? null
                          : () => setState(_punkte.clear),
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      label: const Text('Markierung weg'),
                    ),
                    TextButton.icon(
                      onPressed: _schritte.isEmpty || _busy
                          ? null
                          : () =>
                              setState(() => _bild = _schritte.removeLast()),
                      icon: const Icon(Icons.undo_rounded, size: 18),
                      label: const Text('Zurück'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          FreiKnopf(
            text: 'Markiertes wegmalen',
            icon: Icons.auto_fix_high_rounded,
            busy: _busy,
            onPressed: _punkte.isEmpty ? null : _anwenden,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: _busy ? null : _waehlen,
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('Anderes Foto'),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  onPressed: _busy ? null : _teilen,
                  icon: const Icon(Icons.ios_share_rounded, size: 18),
                  label: const Text('Teilen'),
                ),
              ),
            ],
          ),
        ],
        if (_fehler != null) ...[
          const SizedBox(height: 12),
          FreiMeldung(_fehler!),
        ],
      ],
    );
  }
}
