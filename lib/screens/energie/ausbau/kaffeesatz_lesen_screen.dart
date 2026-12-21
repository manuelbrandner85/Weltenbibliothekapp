// One photo of a cup or of wax: lay the circle on the cup, mark the shapes,
// read them.

import 'dart:async';
import 'dart:io' if (dart.library.html) '../../../stubs/dart_io_stub.dart';
import 'dart:math' as math;

import 'package:image_picker/image_picker.dart' show XFile;
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/kaffeesatz.dart';
import '../../../services/energie/kaffeesatz.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../utils/wb_error_text.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/local_file_image.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'kaffeesatz_lexikon_screen.dart';

enum KaffeesatzSchritt { tasse, marken, deutung }

class KaffeesatzLesenScreen extends StatefulWidget {
  const KaffeesatzLesenScreen(this.lesung,
      {super.key, required this.start, this.neu = false});

  final TassenLesung lesung;
  final KaffeesatzSchritt start;

  /// The photo still lies where the camera left it.
  final bool neu;

  @override
  State<KaffeesatzLesenScreen> createState() => _KaffeesatzLesenScreenState();
}

class _KaffeesatzLesenScreenState extends State<KaffeesatzLesenScreen> {
  late KaffeesatzSchritt _schritt = widget.start;
  late Tasse _tasse = widget.lesung.tasse;
  late List<TassenMarke> _marken = widget.lesung.marken;
  late String _foto = widget.lesung.foto;
  late final _frage = TextEditingController(text: widget.lesung.frage);
  late bool _neu = widget.neu;
  bool _hilft = false;
  bool _speichert = false;

  bool get _kaffee => widget.lesung.art == SatzArt.kaffeesatz;
  double get _seiten => widget.lesung.seiten;

  static final _knopf = FilledButton.styleFrom(
    backgroundColor: geburtAkzent,
    foregroundColor: const Color(0xFF16121C),
    minimumSize: const Size.fromHeight(50),
  );
  static final _leise = TextButton.styleFrom(
      foregroundColor: geburtAkzent, minimumSize: const Size(48, 48));

  @override
  void dispose() {
    _frage.dispose();
    super.dispose();
  }

  void _sag(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _tipp(Offset p) async {
    if (_schritt == KaffeesatzSchritt.tasse) {
      setState(() => _tasse = _tasse.mit(x: p.dx, y: p.dy));
      return;
    }
    if (_schritt != KaffeesatzSchritt.marken) return;
    if (_marken.length >= 12) {
      _sag('Zwölf Zeichen sind genug für eine Tasse.');
      return;
    }
    final f = await Navigator.push<TassenForm>(
        context,
        MaterialPageRoute<TassenForm>(
            builder: (_) => const KaffeesatzLexikonScreen(waehlen: true)));
    if (f == null || !mounted) return;
    setState(() => _marken = [..._marken, TassenMarke(f, p.dx, p.dy)]);
  }

  Future<void> _helfen() async {
    if (_hilft) return;
    setState(() => _hilft = true);
    String sag;
    try {
      final bild = await XFile(_foto).readAsBytes();
      var token = '';
      try {
        token = Supabase.instance.client.auth.currentSession?.accessToken ?? '';
      } catch (_) {
        // Without a login the server still helps, only with its general limit.
      }
      final h = await BildHilfe.frage(widget.lesung.art, bild, token);
      if (!mounted) return;
      final dazu = [
        for (final m in h.marken)
          if (!_marken.any((x) => x.form == m.form)) m,
      ].take(12 - math.min(12, _marken.length)).toList();
      setState(() => _marken = [..._marken, ...dazu]);
      sag = [
        if (dazu.isEmpty && h.unbekannt.isEmpty)
          'Die Bildhilfe hat nichts Neues erkannt. Schau selbst noch einmal.'
        else if (dazu.isNotEmpty)
          'Vorgeschlagen: ${dazu.map((m) => m.form.name).join(', ')}. Behalte '
              'nur, was du auch siehst.',
        if (h.unbekannt.isNotEmpty)
          'Nicht im Lexikon: ${h.unbekannt.join(', ')}.',
      ].join(' ');
    } on BildHilfeFehler catch (e) {
      sag = e.text;
    } catch (e) {
      debugPrint('Kaffeesatz: $e');
      sag = wbErrorText(e);
    }
    if (!mounted) return;
    setState(() => _hilft = false);
    _sag(sag);
  }

  Future<void> _deute() async {
    if (_speichert) return;
    _speichert = true;
    FocusScope.of(context).unfocus();
    var ok = false;
    try {
      if (_neu) {
        final dir = await getApplicationDocumentsDirectory();
        final ziel = '${dir.path}/tasse_${widget.lesung.id}.jpg';
        await File(_foto).copy(ziel);
        _foto = ziel;
        _neu = false;
      }
      ok = await TassenBuch.sichere(TassenLesung(
        id: widget.lesung.id,
        am: widget.lesung.am,
        art: widget.lesung.art,
        foto: _foto,
        seiten: _seiten,
        tasse: _tasse,
        marken: _marken,
        frage: _frage.text.trim(),
      ));
    } catch (e) {
      debugPrint('Kaffeesatz: $e');
    }
    _speichert = false;
    if (!mounted) return;
    setState(() => _schritt = KaffeesatzSchritt.deutung);
    if (!ok) {
      _sag('Die Deutung ließ sich nicht aufheben, du siehst sie nur jetzt.');
    }
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: switch (_schritt) {
            KaffeesatzSchritt.tasse => 'Wo ist die Tasse?',
            KaffeesatzSchritt.marken => 'Was siehst du?',
            KaffeesatzSchritt.deutung => 'Deine Deutung',
          },
          children: [
            _bild(),
            const SizedBox(height: 14),
            ...switch (_schritt) {
              KaffeesatzSchritt.tasse => _tasseTeil(),
              KaffeesatzSchritt.marken => _markenTeil(),
              KaffeesatzSchritt.deutung => _deutungTeil(),
            },
          ],
        ),
      );

  Widget _bild() => LayoutBuilder(builder: (context, c) {
        // Tall photos stay on one screen.
        final b = math.min(c.maxWidth, 460 / _seiten);
        final h = b * _seiten;
        return Center(
          child: Semantics(
            label: _schritt == KaffeesatzSchritt.marken
                ? 'Dein Foto. Tippe auf eine Form, um sie zu benennen.'
                : 'Dein Foto',
            image: true,
            child: GestureDetector(
              onTapUp: _schritt == KaffeesatzSchritt.deutung
                  ? null
                  : (d) => unawaited(_tipp(Offset(
                      (d.localPosition.dx / b).clamp(0.0, 1.0),
                      (d.localPosition.dy / h).clamp(0.0, 1.0)))),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: b,
                  height: h,
                  child: Stack(fit: StackFit.expand, children: [
                    if (_foto.isEmpty)
                      const ColoredBox(color: Color(0xFF15161A))
                    else
                      localFileImage(
                        _foto,
                        errorWidget: const ColoredBox(
                          color: Color(0xFF15161A),
                          child: Center(
                              child: Text('Das Foto ist nicht mehr da.',
                                  style: geburtKlein)),
                        ),
                      ),
                    if (_kaffee && _schritt != KaffeesatzSchritt.deutung)
                      CustomPaint(painter: _TassenKreis(_tasse)),
                    if (_schritt != KaffeesatzSchritt.tasse)
                      for (var i = 0; i < _marken.length; i++)
                        Positioned(
                          left: _marken[i].x * b - 24,
                          top: _marken[i].y * h - 24,
                          child: _Nummer(
                            i + 1,
                            _marken[i],
                            _schritt == KaffeesatzSchritt.marken
                                ? () => _bearbeite(i)
                                : null,
                          ),
                        ),
                  ]),
                ),
              ),
            ),
          ),
        );
      });

  // ── The cup ─────────────────────────────────────────────────────────────

  List<Widget> _tasseTeil() => [
        const Text(
            'Tippe in die Mitte der Tasse. Stell den Kreis so ein, dass er auf '
            'dem Rand liegt, und dreh den Punkt dorthin, wo der Henkel ist.',
            style: geburtText),
        const SizedBox(height: 10),
        const Text('Größe', style: geburtKlein),
        Slider(
          value: _tasse.r,
          min: .12,
          max: .9,
          activeColor: geburtAkzent,
          semanticFormatterCallback: (v) => '${(v * 100).round()} Prozent',
          onChanged: (v) => setState(() => _tasse = _tasse.mit(r: v)),
        ),
        const Text('Henkel', style: geburtKlein),
        Slider(
          value: _tasse.henkel,
          max: 2 * math.pi,
          activeColor: geburtAkzent,
          semanticFormatterCallback: (v) =>
              '${(v * 180 / math.pi).round()} Grad',
          onChanged: (v) => setState(() => _tasse = _tasse.mit(henkel: v)),
        ),
        const SizedBox(height: 10),
        FilledButton(
          style: _knopf,
          onPressed: () =>
              setState(() => _schritt = KaffeesatzSchritt.marken),
          child: const Text('Weiter zu den Formen'),
        ),
      ];

  // ── The marks ───────────────────────────────────────────────────────────

  Future<void> _bearbeite(int i) async {
    final m = _marken[i];
    final was = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF16121C),
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(m.form.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(tassenSinn(m.form), style: geburtText),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(m.deutlich ? Icons.star : Icons.star_border,
                    color: geburtAkzent),
                title: Text(
                    m.deutlich
                        ? 'Doch nicht so deutlich'
                        : 'Groß oder sehr deutlich',
                    style: geburtText),
                subtitle: const Text('Klare Zeichen zählen doppelt.',
                    style: geburtKlein),
                onTap: () => Navigator.pop(c, 'deutlich'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.delete_outline_rounded,
                    color: Colors.white70),
                title: const Text('Zeichen entfernen', style: geburtText),
                onTap: () => Navigator.pop(c, 'weg'),
              ),
            ],
          ),
        ),
      ),
    );
    if (was == null || !mounted) return;
    setState(() => _marken = [
          for (var j = 0; j < _marken.length; j++)
            if (j != i)
              _marken[j]
            else if (was == 'deutlich')
              m.mit(deutlich: !m.deutlich),
        ]);
  }

  List<Widget> _markenTeil() => [
        const Text(
            'Schau das Bild in Ruhe an, wie Wolken am Himmel. Tippe auf eine '
            'Form und sag, was du siehst. Es gibt kein Falsch.',
            style: geburtText),
        const SizedBox(height: 10),
        for (var i = 0; i < _marken.length; i++)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Text('${i + 1}',
                style: geburtText.copyWith(color: geburtAkzent)),
            title: Text(_marken[i].form.name, style: geburtText),
            subtitle: _marken[i].deutlich
                ? const Text('sehr deutlich', style: geburtKlein)
                : null,
            trailing: const Icon(Icons.edit, color: Colors.white54, size: 20),
            onTap: () => _bearbeite(i),
          ),
        if (_marken.isEmpty)
          const Text('Noch ist nichts markiert.', style: geburtKlein),
        const SizedBox(height: 6),
        TextButton.icon(
          style: _leise,
          onPressed: _hilft ? null : _helfen,
          icon: _hilft
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.auto_awesome, size: 20),
          label: Text(_hilft ? 'Einen Moment …' : 'Die KI mitschauen lassen'),
        ),
        const Text(
            'Dafür geht dein Foto über das Internet an eine KI. Sie schlägt '
            'Formen vor und kann sich irren.',
            style: geburtKlein),
        const SizedBox(height: 14),
        TextField(
          controller: _frage,
          maxLength: 200,
          minLines: 1,
          maxLines: 3,
          style: geburtText,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'Deine Frage, wenn du magst',
            hintStyle: const TextStyle(color: Colors.white54),
            counterText: '',
            filled: true,
            fillColor: const Color(0xFF15161A),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          style: _knopf,
          onPressed: _marken.isEmpty ? null : _deute,
          child: const Text('Deuten'),
        ),
        if (_kaffee)
          TextButton(
            style: _leise,
            onPressed: () =>
                setState(() => _schritt = KaffeesatzSchritt.tasse),
            child: const Text('Tasse noch einmal einstellen'),
          ),
      ];

  // ── The reading ─────────────────────────────────────────────────────────

  List<Widget> _deutungTeil() {
    if (_marken.isEmpty) {
      return [
        const Text('In diesem Bild ist noch nichts markiert.',
            style: geburtText),
        const SizedBox(height: 10),
        FilledButton(
          style: _knopf,
          onPressed: () => setState(() => _schritt = KaffeesatzSchritt.marken),
          child: const Text('Formen markieren'),
        ),
      ];
    }
    final d =
        TassenDeutung.von(widget.lesung.art, _marken, _tasse, _seiten);
    return [
      if (_frage.text.trim().isNotEmpty) ...[
        Text('Deine Frage: ${_frage.text.trim()}', style: geburtKlein),
        const SizedBox(height: 8),
      ],
      Text(d.ganzes, style: geburtText),
      const SizedBox(height: 12),
      for (final s in d.saetze)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: WBPanel(
            world: WBWorld.energie,
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${_marken.indexOf(s.marke) + 1}. ${s.marke.form.name}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w700)),
                  if (s.wo.isNotEmpty)
                    Text(s.wo,
                        style: geburtKlein.copyWith(color: geburtAkzent)),
                  const SizedBox(height: 6),
                  Text(s.text, style: geburtText),
                ],
              ),
            ),
          ),
        ),
      SpiritForYou(meaning: d.heisst, today: d.heute),
      const SizedBox(height: 10),
      TextButton.icon(
        style: _leise,
        onPressed: () => setState(() => _schritt = KaffeesatzSchritt.marken),
        icon: const Icon(Icons.edit, size: 20),
        label: const Text('Formen ändern'),
      ),
      const OffenHinweis(
          'Dass der Satz etwas über die Zukunft weiß, ist nie gezeigt worden. '
          'Unser Gehirn sieht gern Bilder im Zufall. Was du siehst, erzählt '
          'viel darüber, was dich gerade beschäftigt.'),
      const SizedBox(height: 8),
      for (final q in tassenQuellen.entries) QuelleLink(q.key, q.value),
    ];
  }
}

class _Nummer extends StatelessWidget {
  const _Nummer(this.nr, this.marke, this.onTap);
  final int nr;
  final TassenMarke marke;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: onTap != null,
        label: 'Zeichen $nr, ${marke.form.name}',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: Container(
                width: marke.deutlich ? 34 : 28,
                height: marke.deutlich ? 34 : 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xCC16121C),
                  border: Border.all(color: geburtAkzent, width: 2),
                ),
                child: Text('$nr',
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ),
      );
}

/// Rim, the two inner rings and the handle.
class _TassenKreis extends CustomPainter {
  const _TassenKreis(this.tasse);
  final Tasse tasse;

  @override
  bool shouldRepaint(_TassenKreis alt) => alt.tasse != tasse;

  @override
  void paint(Canvas canvas, Size size) {
    final m = Offset(tasse.x * size.width, tasse.y * size.height);
    final r = tasse.r * size.width;
    void ring(double radius, double breite, Color farbe) => canvas
      ..drawCircle(
          m,
          radius,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = breite + 2
            ..color = const Color(0x66000000))
      ..drawCircle(
          m,
          radius,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = breite
            ..color = farbe);
    ring(r, 2.5, geburtAkzent);
    ring(r * .75, 1, Colors.white54);
    ring(r * .4, 1, Colors.white54);
    final h = m + Offset.fromDirection(tasse.henkel, r);
    canvas
      ..drawCircle(h, 11, Paint()..color = const Color(0x99000000))
      ..drawCircle(h, 9, Paint()..color = geburtAkzent);
  }
}
