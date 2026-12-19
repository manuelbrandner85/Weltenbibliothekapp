// Pictures to share (Weltenbibliothek 7.0): code as a picture like Carbon
// and Ray.so (items 16, 17) and screenshots in a device or frame like
// Shots.so and Smartmockups (items 18, 19). Drawn by the app itself and
// saved as PNG, nothing is uploaded.

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../../services/frei/code_farben.dart';
import 'frei_ui.dart';

/// Renders the child of [key] (a RepaintBoundary) as PNG.
Future<Uint8List?> bildVonRahmen(GlobalKey key, {double pixelRatio = 3}) async {
  final box = key.currentContext?.findRenderObject();
  if (box is! RenderRepaintBoundary) return null;
  final image = await box.toImage(pixelRatio: pixelRatio);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data?.buffer.asUint8List();
}

Future<void> _exportieren(
    BuildContext context, GlobalKey key, String name) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final png = await bildVonRahmen(key);
  if (!context.mounted) return;
  if (png == null) {
    messenger?.showSnackBar(const SnackBar(
        content:
            Text('Das Bild ließ sich nicht erstellen. Bitte noch einmal.')));
    return;
  }
  await freiTeilen(
      context, png, '${name}_${DateTime.now().millisecondsSinceEpoch}.png');
}

Widget _abschnitt(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(2, 6, 2, 8),
      child:
          Text(text, style: const TextStyle(color: kFreiLeise, fontSize: 14)),
    );

// ---------------------------------------------------------------------------
// Code picture
// ---------------------------------------------------------------------------

class CodeStil {
  const CodeStil(this.name, this.hintergrund, this.fenster, this.farben,
      {this.hell = false});
  final String name;
  final List<Color> hintergrund;
  final Color fenster;
  final Map<CodeArt, Color> farben;
  final bool hell;
}

const _dunkleFarben = {
  CodeArt.normal: Color(0xFFE6E6E6),
  CodeArt.wort: Color(0xFFC792EA),
  CodeArt.text: Color(0xFFC3E88D),
  CodeArt.kommentar: Color(0xFF7F8C98),
  CodeArt.zahl: Color(0xFFF78C6C),
  CodeArt.typ: Color(0xFFFFCB6B),
  CodeArt.zeichen: Color(0xFF89DDFF),
};

const kCodeStile = <CodeStil>[
  CodeStil('Nacht', [Color(0xFF4C2A85), Color(0xFF1B6FD8)], Color(0xF0151821),
      _dunkleFarben),
  CodeStil('Abendrot', [Color(0xFFFF7A59), Color(0xFFD9327B)],
      Color(0xF0191317), _dunkleFarben),
  CodeStil('Wald', [Color(0xFF1E5631), Color(0xFF6DB37E)], Color(0xF0121A15),
      _dunkleFarben),
  CodeStil('Schlicht', [Color(0xFF202124), Color(0xFF202124)],
      Color(0xFF111214), _dunkleFarben),
  CodeStil(
    'Papier',
    [Color(0xFFE9E4DA), Color(0xFFCFC6B6)],
    Color(0xFFFFFDF8),
    {
      CodeArt.normal: Color(0xFF24292E),
      CodeArt.wort: Color(0xFFD73A49),
      CodeArt.text: Color(0xFF22863A),
      CodeArt.kommentar: Color(0xFF6A737D),
      CodeArt.zahl: Color(0xFF005CC5),
      CodeArt.typ: Color(0xFF6F42C1),
      CodeArt.zeichen: Color(0xFF24292E),
    },
    hell: true,
  ),
];

const _beispielCode = '''// Wer zählt die Sterne?
int sterne(List<int> himmel) {
  var summe = 0;
  for (final s in himmel) {
    summe += s; // jeder zählt
  }
  return summe;
}''';

/// The picture itself, also used by tests.
class CodeBild extends StatelessWidget {
  const CodeBild({
    super.key,
    required this.code,
    required this.stil,
    this.sprache = CodeSprache.automatisch,
    this.titel = '',
    this.knoepfe = true,
    this.nummern = false,
    this.abstand = 32,
    this.schrift = 14,
  });

  final String code;
  final CodeStil stil;
  final CodeSprache sprache;
  final String titel;
  final bool knoepfe;
  final bool nummern;
  final double abstand;
  final double schrift;

  @override
  Widget build(BuildContext context) {
    final teile = codeZerlegen(code, sprache);
    final zeilen = '\n'.allMatches(code).length + 1;
    final stilText =
        TextStyle(fontFamily: 'monospace', fontSize: schrift, height: 1.5);
    return Container(
      padding: EdgeInsets.all(abstand),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: stil.hintergrund,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: stil.fenster,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(
                color: Color(0x66000000),
                blurRadius: 24,
                offset: Offset(0, 10)),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(16, 14, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (knoepfe || titel.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  children: [
                    if (knoepfe)
                      for (final c in const [
                        Color(0xFFFF5F57),
                        Color(0xFFFEBC2E),
                        Color(0xFF28C840),
                      ])
                        Container(
                          width: 12,
                          height: 12,
                          margin: const EdgeInsets.only(right: 8),
                          decoration:
                              BoxDecoration(color: c, shape: BoxShape.circle),
                        ),
                    Expanded(
                      child: Text(
                        titel,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: stil.farben[CodeArt.kommentar],
                            fontSize: schrift - 1),
                      ),
                    ),
                    if (knoepfe) const SizedBox(width: 60),
                  ],
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (nummern)
                  Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: Text(
                      [for (var i = 1; i <= zeilen; i++) '$i'].join('\n'),
                      textAlign: TextAlign.right,
                      style: stilText.copyWith(
                          color: stil.farben[CodeArt.kommentar]!
                              .withValues(alpha: 0.6)),
                    ),
                  ),
                Flexible(
                  child: Text.rich(
                    TextSpan(
                      style:
                          stilText.copyWith(color: stil.farben[CodeArt.normal]),
                      children: [
                        for (final t in teile)
                          TextSpan(
                            text: t.text,
                            style: TextStyle(
                              color: stil.farben[t.art],
                              fontStyle: t.art == CodeArt.kommentar
                                  ? FontStyle.italic
                                  : FontStyle.normal,
                            ),
                          ),
                      ],
                    ),
                    softWrap: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CodeBildTool extends StatefulWidget {
  const CodeBildTool({super.key});

  @override
  State<CodeBildTool> createState() => _CodeBildToolState();
}

class _CodeBildToolState extends State<CodeBildTool> {
  final _code = TextEditingController(text: _beispielCode);
  final _titel = TextEditingController(text: 'sterne.dart');
  final _rahmen = GlobalKey();
  CodeStil _stil = kCodeStile.first;
  CodeSprache _sprache = CodeSprache.automatisch;
  bool _knoepfe = true;
  bool _nummern = false;
  double _abstand = 32;
  double _schrift = 14;

  @override
  void initState() {
    super.initState();
    _code.addListener(() => setState(() {}));
    _titel.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _code.dispose();
    _titel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final erkannt = _sprache == CodeSprache.automatisch
        ? kSprachNamen[spracheErkennen(_code.text)]
        : null;
    return FreiSeite(
      titel: 'Code als Bild',
      kinder: [
        const FreiErklaerung(
          'Füge Programmcode ein und mach daraus ein schönes Bild zum Teilen, '
          'mit Farben je nach Sprache.',
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: RepaintBoundary(
            key: _rahmen,
            child: CodeBild(
              code: _code.text.isEmpty ? ' ' : _code.text,
              stil: _stil,
              sprache: _sprache,
              titel: _titel.text,
              knoepfe: _knoepfe,
              nummern: _nummern,
              abstand: _abstand,
              schrift: _schrift,
            ),
          ),
        ),
        const SizedBox(height: 12),
        FreiKnopf(
          text: 'Als Bild teilen oder speichern',
          icon: Icons.ios_share_rounded,
          onPressed: () => _exportieren(context, _rahmen, 'code'),
        ),
        const SizedBox(height: 12),
        FreiKarte(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _code,
                maxLines: 10,
                minLines: 4,
                style: const TextStyle(
                    color: kFreiText, fontFamily: 'monospace', fontSize: 14),
                decoration: freiFeld('Code hier einfügen'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _titel,
                style: const TextStyle(color: kFreiText, fontSize: 15),
                decoration: freiFeld('Dateiname (frei lassen für keinen)'),
              ),
            ],
          ),
        ),
        _abschnitt('Stil'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in kCodeStile)
              ChoiceChip(
                label: Text(s.name),
                selected: _stil == s,
                onSelected: (_) => setState(() => _stil = s),
              ),
          ],
        ),
        _abschnitt(erkannt == null ? 'Sprache' : 'Sprache (erkannt: $erkannt)'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in kSprachNamen.entries)
              ChoiceChip(
                label: Text(e.value),
                selected: _sprache == e.key,
                onSelected: (_) => setState(() => _sprache = e.key),
              ),
          ],
        ),
        const SizedBox(height: 8),
        FreiKarte(
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Fensterknöpfe',
                    style: TextStyle(color: kFreiText, fontSize: 15)),
                value: _knoepfe,
                onChanged: (v) => setState(() => _knoepfe = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Zeilennummern',
                    style: TextStyle(color: kFreiText, fontSize: 15)),
                value: _nummern,
                onChanged: (v) => setState(() => _nummern = v),
              ),
              _Schieber(
                  'Rand', _abstand, 8, 64, (v) => setState(() => _abstand = v)),
              _Schieber('Schrift', _schrift, 10, 22,
                  (v) => setState(() => _schrift = v)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Schieber extends StatelessWidget {
  const _Schieber(this.name, this.wert, this.min, this.max, this.neu);
  final String name;
  final double wert;
  final double min;
  final double max;
  final ValueChanged<double> neu;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(name,
                style: const TextStyle(color: kFreiLeise, fontSize: 14)),
          ),
          Expanded(
              child: Slider(value: wert, min: min, max: max, onChanged: neu)),
        ],
      );
}

// ---------------------------------------------------------------------------
// Mockup
// ---------------------------------------------------------------------------

enum MockupRahmen { handy, tablet, laptop, browser, bilderrahmen, poster }

const kRahmenNamen = {
  MockupRahmen.handy: 'Handy',
  MockupRahmen.tablet: 'Tablet',
  MockupRahmen.laptop: 'Laptop',
  MockupRahmen.browser: 'Browser',
  MockupRahmen.bilderrahmen: 'Bilderrahmen',
  MockupRahmen.poster: 'Poster an der Wand',
};

const kMockupHintergruende = <String, List<Color>>{
  'Nacht': [Color(0xFF1B2A4A), Color(0xFF4C2A85)],
  'Abendrot': [Color(0xFFFF9A62), Color(0xFFD9327B)],
  'Minze': [Color(0xFFB8F1D9), Color(0xFF5FB8A8)],
  'Sand': [Color(0xFFEDE3D1), Color(0xFFC9B79C)],
  'Graphit': [Color(0xFF2B2D31), Color(0xFF151618)],
};

/// The mockup picture, also used by tests. Without [bild] a calm
/// placeholder shows where the screenshot goes.
class MockupBild extends StatelessWidget {
  const MockupBild({
    super.key,
    required this.rahmen,
    required this.hintergrund,
    this.bild,
    this.schatten = true,
  });

  final MockupRahmen rahmen;
  final List<Color> hintergrund;
  final Uint8List? bild;
  final bool schatten;

  Widget _inhalt(BoxFit fit) => bild == null
      ? Container(
          color: const Color(0xFF2E3440),
          alignment: Alignment.center,
          child: const Icon(Icons.image_outlined,
              color: Color(0xFF8A93A6), size: 40),
        )
      : Image.memory(bild!, fit: fit, gaplessPlayback: true);

  List<BoxShadow> get _schatten => schatten
      ? const [
          BoxShadow(
              color: Color(0x73000000), blurRadius: 30, offset: Offset(0, 16)),
        ]
      : const [];

  Widget _geraet() {
    switch (rahmen) {
      case MockupRahmen.handy:
        return AspectRatio(
          aspectRatio: 9 / 19.5,
          child: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0xFF0E0F12),
              borderRadius: BorderRadius.circular(38),
              border: Border.all(color: const Color(0xFF3A3C42), width: 2),
              boxShadow: _schatten,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(29),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _inhalt(BoxFit.cover),
                  Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      margin: const EdgeInsets.only(top: 10),
                      width: 70,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      case MockupRahmen.tablet:
        return AspectRatio(
          aspectRatio: 3 / 4,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF16171A),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0xFF3A3C42), width: 2),
              boxShadow: _schatten,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _inhalt(BoxFit.cover),
            ),
          ),
        );
      case MockupRahmen.laptop:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF111215),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(14)),
                  border: Border.all(color: const Color(0xFF44464C), width: 2),
                  boxShadow: _schatten,
                ),
                child: _inhalt(BoxFit.cover),
              ),
            ),
            FractionallySizedBox(
              widthFactor: 1.12,
              child: Container(
                height: 14,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFC9CCD2), Color(0xFF8E9299)],
                  ),
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(12)),
                ),
              ),
            ),
          ],
        );
      case MockupRahmen.browser:
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E1F23),
            borderRadius: BorderRadius.circular(12),
            boxShadow: _schatten,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    for (final c in const [
                      Color(0xFFFF5F57),
                      Color(0xFFFEBC2E),
                      Color(0xFF28C840),
                    ])
                      Container(
                        width: 10,
                        height: 10,
                        margin: const EdgeInsets.only(right: 7),
                        decoration:
                            BoxDecoration(color: c, shape: BoxShape.circle),
                      ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 18,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2C2D32),
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AspectRatio(aspectRatio: 16 / 10, child: _inhalt(BoxFit.cover)),
            ],
          ),
        );
      case MockupRahmen.bilderrahmen:
        return AspectRatio(
          aspectRatio: 4 / 5,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF7A5230), Color(0xFF4A2F1A)],
              ),
              boxShadow: _schatten,
            ),
            child: Container(
              color: const Color(0xFFF4F1EA),
              padding: const EdgeInsets.all(22),
              child: Container(
                decoration: const BoxDecoration(boxShadow: [
                  BoxShadow(color: Color(0x33000000), blurRadius: 3),
                ]),
                child: _inhalt(BoxFit.cover),
              ),
            ),
          ),
        );
      case MockupRahmen.poster:
        return AspectRatio(
          aspectRatio: 2 / 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: _schatten,
                ),
                padding: const EdgeInsets.all(6),
                child: _inhalt(BoxFit.cover),
              ),
              // Two strips of tape hold the poster on the wall.
              for (final a in const [
                Alignment(-0.85, -1.02),
                Alignment(0.85, -1.02)
              ])
                Align(
                  alignment: a,
                  child: Transform.rotate(
                    angle: a.x < 0 ? -0.5 : 0.5,
                    child: Container(
                      width: 46,
                      height: 16,
                      color: const Color(0xCCEDE6D3),
                    ),
                  ),
                ),
            ],
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final breit =
        rahmen == MockupRahmen.laptop || rahmen == MockupRahmen.browser;
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: hintergrund,
          ),
        ),
        padding: EdgeInsets.symmetric(
            horizontal: breit ? 36 : 70, vertical: breit ? 60 : 30),
        alignment: Alignment.center,
        child: _geraet(),
      ),
    );
  }
}

class MockupTool extends StatefulWidget {
  const MockupTool({super.key, this.start});

  /// Screenshot to start with (tests).
  final Uint8List? start;

  @override
  State<MockupTool> createState() => _MockupToolState();
}

class _MockupToolState extends State<MockupTool> {
  final _rahmenKey = GlobalKey();
  late Uint8List? _bild = widget.start;
  MockupRahmen _rahmen = MockupRahmen.handy;
  String _hintergrund = kMockupHintergruende.keys.first;
  bool _schatten = true;

  Future<void> _waehlen() async {
    final b = await freiBildWaehlen(context);
    if (b != null && mounted) setState(() => _bild = b);
  }

  @override
  Widget build(BuildContext context) {
    return FreiSeite(
      titel: 'Mockup',
      kinder: [
        const FreiErklaerung(
          'Setz einen Screenshot oder ein Foto in ein Handy, einen Laptop, '
          'ein Browserfenster, einen Bilderrahmen oder als Poster an die '
          'Wand.',
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: RepaintBoundary(
            key: _rahmenKey,
            child: MockupBild(
              rahmen: _rahmen,
              hintergrund: kMockupHintergruende[_hintergrund]!,
              bild: _bild,
              schatten: _schatten,
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_bild == null)
          FreiKnopf(
              text: 'Bild wählen',
              icon: Icons.photo_library_outlined,
              onPressed: _waehlen)
        else ...[
          FreiKnopf(
            text: 'Als Bild teilen oder speichern',
            icon: Icons.ios_share_rounded,
            onPressed: () => _exportieren(context, _rahmenKey, 'mockup'),
          ),
          TextButton(onPressed: _waehlen, child: const Text('Anderes Bild')),
        ],
        _abschnitt('Rahmen'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in kRahmenNamen.entries)
              ChoiceChip(
                label: Text(e.value),
                selected: _rahmen == e.key,
                onSelected: (_) => setState(() => _rahmen = e.key),
              ),
          ],
        ),
        _abschnitt('Hintergrund'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final h in kMockupHintergruende.keys)
              ChoiceChip(
                label: Text(h),
                selected: _hintergrund == h,
                onSelected: (_) => setState(() => _hintergrund = h),
              ),
          ],
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Schatten',
              style: TextStyle(color: kFreiText, fontSize: 15)),
          value: _schatten,
          onChanged: (v) => setState(() => _schatten = v),
        ),
      ],
    );
  }
}
