// Workshop for secret writing: understand an old cipher, write with it, read
// with it and send the message to friends.

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/vorhang_wissen/geheimschriften.dart';
import '../../../services/vorhang/geheimschrift.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'geheimschrift_zeichen.dart';
import 'original_regal.dart';
import 'schrift_raetsel.dart';

const _icons = {
  Verfahren.caesar: Icons.refresh,
  Verfahren.vigenere: Icons.lock_outline_rounded,
  Verfahren.freimaurer: Icons.edit_note,
  Verfahren.skytale: Icons.history_edu,
  Verfahren.polybios: Icons.touch_app,
  Verfahren.enigma: Icons.psychology,
};

class GeheimschriftScreen extends StatelessWidget {
  const GeheimschriftScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Geheimschriften-Werkstatt',
        children: [
          const Text(
              'Wähle eine alte Geheimschrift, schreibe eine Nachricht und '
              'schicke sie an Freunde. Wer den Schlüssel kennt, kann sie hier '
              'wieder lesen.',
              style: wissenText),
          const SizedBox(height: 10),
          for (final g in geheimschriften)
            WBLinkRow(
              accent: wissenGold,
              link: WBTodayLink(
                icon: _icons[g.art]!,
                label: g.titel,
                sub: g.kurz,
                onTap: () => wissenSeite(context, WerkbankScreen(g)),
              ),
            ),
          const WissenTitel('Buchstaben zählen'),
          const ZaehlWerkzeug(),
          const SizedBox(height: 16),
          const Text(
              'Alte Geheimschriften sind ein Spiel. Für echte Geheimnisse sind '
              'sie nicht sicher. Alles bleibt auf deinem Handy, bis du es '
              'selbst teilst.',
              style: wissenSub),
        ],
      );
}

/// Counts the letters of any text: the oldest way to break a cipher.
class ZaehlWerkzeug extends StatefulWidget {
  const ZaehlWerkzeug({super.key});

  @override
  State<ZaehlWerkzeug> createState() => _ZaehlWerkzeugState();
}

class _ZaehlWerkzeugState extends State<ZaehlWerkzeug> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String _urteil() {
    if (nurBuchstaben(_text.text).length < 30) {
      return 'Ab etwa 30 Buchstaben lässt sich etwas sagen.';
    }
    final k = koinzidenz(_text.text);
    if (k > .062) {
      return 'Einige Buchstaben sind viel häufiger als andere. So sieht '
          'gewöhnliche Sprache aus, auch wenn die Buchstaben nur getauscht '
          'oder verschoben sind.';
    }
    return k < .048
        ? 'Alle Buchstaben sind ähnlich häufig. Das spricht für ein '
            'Schlüsselwort oder eine Maschine.'
        : 'Das liegt dazwischen. Ein längerer Text hilft weiter.';
  }

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextField(
          controller: _text,
          minLines: 2,
          maxLines: 6,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: const InputDecoration(
              labelText: 'Text einfügen', border: OutlineInputBorder()),
          onChanged: (_) => setState(() {}),
        ),
        if (nurBuchstaben(_text.text).isNotEmpty) ...[
          const SizedBox(height: 12),
          HaeufigkeitsBalken(_text.text, zeilen: 10),
          const SizedBox(height: 8),
          Text(_urteil(), style: wissenSub),
        ],
      ]);
}

class WerkbankScreen extends StatefulWidget {
  const WerkbankScreen(this.info, {super.key});
  final GeheimschriftInfo info;

  @override
  State<WerkbankScreen> createState() => _WerkbankScreenState();
}

class _WerkbankScreenState extends State<WerkbankScreen> {
  final _text = TextEditingController(text: 'Treffen um Mitternacht');
  final _wort = TextEditingController(text: 'SCHATZ');
  final _bild = GlobalKey();
  bool _lesen = false;
  bool _mitSchluessel = false;
  int _schritte = 3;
  int _seiten = 4;
  final _walzen = [0, 0, 0];

  Verfahren get _art => widget.info.art;
  String get _stellung => _walzen.map((w) => alphabet[w]).join();

  @override
  void dispose() {
    _text.dispose();
    _wort.dispose();
    super.dispose();
  }

  String get _ergebnis {
    final t = _text.text;
    return switch (_art) {
      Verfahren.caesar => caesar(t, _lesen ? -_schritte : _schritte),
      Verfahren.vigenere => vigenere(t, _wort.text, zurueck: _lesen),
      Verfahren.freimaurer => inGrossbuchstaben(t),
      Verfahren.skytale =>
        _lesen ? skytaleZurueck(t, _seiten) : skytale(t, _seiten),
      Verfahren.polybios => _lesen ? polybiosZurueck(t) : polybios(t),
      Verfahren.enigma => Enigma(_stellung).schreibe(t),
    };
  }

  String get _schluessel => switch (_art) {
        Verfahren.caesar => '$_schritte Schritte',
        Verfahren.vigenere => 'Schlüsselwort ${nurBuchstaben(_wort.text)}',
        Verfahren.skytale => 'Stab mit $_seiten Seiten',
        Verfahren.enigma => 'Walzen auf $_stellung',
        Verfahren.freimaurer || Verfahren.polybios => '',
      };

  void _umschalten(bool lesen) {
    if (lesen == _lesen) return;
    final bisher = _ergebnis;
    setState(() {
      // The result becomes the new input: there and back again.
      if (_art != Verfahren.freimaurer) _text.text = bisher;
      _lesen = lesen;
    });
  }

  Future<void> _teilen() async {
    final kopf = 'Geheime Nachricht (${widget.info.titel})';
    try {
      if (_art == Verfahren.freimaurer) {
        final box =
            _bild.currentContext?.findRenderObject() as RenderRepaintBoundary?;
        if (box == null) return;
        final image = await box.toImage(pixelRatio: 3);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        if (png == null) return;
        await Share.shareXFiles([
          XFile.fromData(Uint8List.sublistView(png),
              name: 'geheimschrift.png', mimeType: 'image/png'),
        ], text: kopf);
      } else {
        await Share.share(
            [
              kopf,
              _ergebnis,
              if (_mitSchluessel && _schluessel.isNotEmpty)
                'Schlüssel: $_schluessel',
            ].join('\n\n'),
            subject: kopf);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Teilen hat nicht geklappt. Bitte versuche es noch '
              'einmal.')));
    }
  }

  Future<void> _kopieren() async {
    await Clipboard.setData(ClipboardData(text: _ergebnis));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Kopiert.')));
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.info;
    final zeichen = _art == Verfahren.freimaurer;
    return WBSubPage(
      world: WBWorld.vorhang,
      title: g.titel,
      children: [
        Text(g.so, style: wissenText),
        const SizedBox(height: 14),
        if (_art == Verfahren.polybios) const PolybiosTafel(),
        if (zeichen) const FreimaurerTafel(),
        if (_art != Verfahren.enigma) ...[
          _umschalter(),
          const SizedBox(height: 14),
        ],
        if (zeichen && _lesen)
          FreimaurerTastatur(_text, () => setState(() {}))
        else ...[
          TextField(
            controller: _text,
            minLines: 1,
            maxLines: 5,
            style: const TextStyle(color: Colors.white, fontSize: 17),
            decoration: InputDecoration(
              labelText: _lesen ? 'Geheimtext' : 'Deine Nachricht',
              helperText: _lesen ? null : 'Aus ä wird AE, aus ß wird SS.',
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          _regler(),
          const SizedBox(height: 12),
          ..._ausgabe(zeichen),
        ],
        if (_art == Verfahren.enigma) EnigmaWeg(_stellung, _text.text),
        if (g.bild.isNotEmpty) ...[
          const SizedBox(height: 18),
          Semantics(
            image: true,
            label: g.bildText,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(8),
              child: WissenBild(g.bild,
                  height: 170, width: double.infinity, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(height: 4),
          Text('${g.bildText}. ${g.bildHerkunft}', style: wissenSub),
        ],
        const WissenTitel('Woher sie kommt'),
        Text(g.geschichte, style: wissenText),
        const WissenTitel('Wie sicher ist sie?'),
        Text(g.sicherheit, style: wissenText),
        const SizedBox(height: 12),
        for (final (name, url) in g.quellen) QuelleLink(name, url),
      ],
    );
  }

  Widget _umschalter() => Row(children: [
        for (final (name, lesen) in const [
          ('Schreiben', false),
          ('Lesen', true),
        ])
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: lesen ? 0 : 8),
              child: Semantics(
                selected: _lesen == lesen,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 50),
                    foregroundColor:
                        _lesen == lesen ? wissenGold : Colors.white70,
                    side: BorderSide(
                        color: _lesen == lesen ? wissenGold : Colors.white24),
                  ),
                  onPressed: () => _umschalten(lesen),
                  child: Text(name),
                ),
              ),
            ),
          ),
      ]);

  List<Widget> _ausgabe(bool zeichen) => [
        if (zeichen)
          RepaintBoundary(key: _bild, child: FreimaurerText(_ergebnis))
        else
          WBPanel(
            world: WBWorld.vorhang,
            child: SizedBox(
              width: double.infinity,
              child: Text(
                _ergebnis.trim().isEmpty
                    ? 'Hier erscheint das Ergebnis.'
                    : _ergebnis,
                style: const TextStyle(
                    color: wissenGold,
                    fontSize: 19,
                    height: 1.5,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
        const SizedBox(height: 12),
        if (_schluessel.isNotEmpty && !_lesen)
          MergeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(children: [
                const Expanded(
                    child: Text('Schlüssel mitschicken', style: wissenText)),
                Switch(
                  value: _mitSchluessel,
                  onChanged: (v) => setState(() => _mitSchluessel = v),
                ),
              ]),
            ),
          ),
        FilledButton.icon(
          onPressed: _ergebnis.trim().isEmpty ? null : _teilen,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            backgroundColor: wissenGold,
            foregroundColor: const Color(0xFF15161A),
          ),
          icon: const Icon(Icons.share, size: 18),
          label: const Text('An Freunde schicken'),
        ),
        if (!zeichen)
          TextButton(
            onPressed: _ergebnis.trim().isEmpty ? null : _kopieren,
            style: TextButton.styleFrom(
                foregroundColor: Colors.white70,
                minimumSize: const Size.fromHeight(48)),
            child: const Text('Kopieren'),
          ),
      ];

  Widget _regler() => switch (_art) {
        Verfahren.caesar => Column(children: [
            _Schieber(
              name: 'Schritte',
              wert: _schritte,
              von: 1,
              bis: 25,
              onWert: (v) => setState(() => _schritte = v),
            ),
            if (_lesen)
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48)),
                onPressed: nurBuchstaben(_text.text).isEmpty
                    ? null
                    : () => setState(() {
                          final n = errateCaesar(_text.text);
                          if (n > 0) _schritte = n;
                        }),
                child: const Text('Knacken ohne Schlüssel'),
              ),
          ]),
        Verfahren.vigenere => TextField(
            controller: _wort,
            textCapitalization: TextCapitalization.characters,
            style: const TextStyle(color: Colors.white, fontSize: 17),
            decoration: const InputDecoration(
                labelText: 'Schlüsselwort', border: OutlineInputBorder()),
            onChanged: (_) => setState(() {}),
          ),
        Verfahren.skytale => _Schieber(
            name: 'Seiten des Stabs',
            wert: _seiten,
            von: 2,
            bis: 10,
            onWert: (v) => setState(() => _seiten = v),
          ),
        Verfahren.enigma => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < 3; i++)
                _Schieber(
                  name: 'Walze ${const ['I', 'II', 'III'][i]}',
                  wert: _walzen[i],
                  von: 0,
                  bis: 25,
                  anzeige: alphabet[_walzen[i]],
                  onWert: (v) => setState(() => _walzen[i] = v),
                ),
              const Text(
                  'Zum Lesen: gleiche Stellung wählen und den Geheimtext '
                  'eintippen.',
                  style: wissenSub),
            ],
          ),
        Verfahren.freimaurer || Verfahren.polybios => const SizedBox.shrink(),
      };
}

class _Schieber extends StatelessWidget {
  const _Schieber({
    required this.name,
    required this.wert,
    required this.von,
    required this.bis,
    required this.onWert,
    this.anzeige,
  });

  final String name;
  final int wert;
  final int von;
  final int bis;
  final ValueChanged<int> onWert;
  final String? anzeige;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$name: ${anzeige ?? wert}', style: wissenText),
        Semantics(
          label: name,
          child: Slider(
            value: wert.toDouble(),
            min: von.toDouble(),
            max: bis.toDouble(),
            divisions: bis - von,
            activeColor: wissenGold,
            semanticFormatterCallback: (_) => anzeige ?? '$wert',
            onChanged: (v) => onWert(v.round()),
          ),
        ),
      ]);
}
