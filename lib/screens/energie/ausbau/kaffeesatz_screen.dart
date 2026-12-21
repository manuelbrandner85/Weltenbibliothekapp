// Reading coffee grounds, tea leaves and poured wax. Start page: how it goes,
// a photo, earlier readings, the shapes and where the custom comes from.

import 'dart:async';
import 'dart:io' if (dart.library.html) '../../../stubs/dart_io_stub.dart';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/akten_modell.dart';
import '../../../data/energie/kaffeesatz.dart';
import '../../../services/energie/kaffeesatz.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../utils/wb_error_text.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/local_file_image.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_remote_picture.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart';
import 'kaffeesatz_lesen_screen.dart';
import 'kaffeesatz_lexikon_screen.dart';

const _bleiBild = AktenBild(
  datei: 'raunaechte/bleigiessen.webp',
  breite: 1055,
  hoehe: 1216,
  text: 'So sah das alte Bleigießen aus: Metall schmilzt auf einem Löffel über '
      'der Kerze.',
  herkunft: 'Micha L. Rieser, frei mit Namensnennung, Wikimedia Commons',
  url: 'https://commons.wikimedia.org/wiki/File:Bleigiessen-Vorgang.jpg',
);

const _schritte = <SatzArt, List<String>>{
  SatzArt.kaffeesatz: [
    'Trink türkischen Kaffee oder losen Tee ohne Sieb. Lass einen kleinen '
        'Schluck in der Tasse und denk an deine Frage.',
    'Nimm die Tasse in die linke Hand und schwenk sie dreimal im Kreis.',
    'Dreh sie langsam auf die Untertasse und warte eine Minute.',
    'Dreh sie um und fotografiere von oben hinein, bei gutem Licht.',
  ],
  SatzArt.wachs: [
    'Stell eine Schüssel mit kaltem Wasser auf eine feste, feuerfeste '
        'Unterlage.',
    'Schmilz ein Stück Bienenwachs auf einem alten Löffel über einer Kerze. '
        'Halte den Löffel mit einem Topflappen.',
    'Gieß das Wachs in einem Zug ins Wasser. Nie Wasser in heißes Wachs '
        'geben, das spritzt.',
    'Nimm die Figur heraus, leg sie auf ein dunkles Tuch und fotografiere '
        'sie.',
  ],
};

class KaffeesatzScreen extends StatefulWidget {
  const KaffeesatzScreen({super.key, this.art = SatzArt.kaffeesatz});

  final SatzArt art;

  @override
  State<KaffeesatzScreen> createState() => _KaffeesatzScreenState();
}

class _KaffeesatzScreenState extends State<KaffeesatzScreen> {
  late SatzArt _art = widget.art;
  List<TassenLesung>? _alle;
  bool _fehler = false;
  bool _holt = false;

  bool get _kaffee => _art == SatzArt.kaffeesatz;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    try {
      final l = await TassenBuch.alle();
      if (mounted) {
        setState(() {
          _alle = l;
          _fehler = false;
        });
      }
    } catch (e) {
      debugPrint('Kaffeesatz: $e');
      if (mounted) setState(() => _fehler = true);
    }
  }

  void _sag(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _oeffne(Widget seite) async {
    await Navigator.push<void>(
        context, MaterialPageRoute<void>(builder: (_) => seite));
    await _lade();
  }

  Future<void> _foto(ImageSource quelle) async {
    if (kIsWeb) {
      _sag('Fotos gehen nur in der App auf dem Handy, nicht im Browser.');
      return;
    }
    if (_holt) return;
    _holt = true;
    try {
      final p = await ImagePicker()
          .pickImage(source: quelle, maxWidth: 1200, imageQuality: 85);
      if (p == null || !mounted) return;
      final bild = await decodeImageFromList(await p.readAsBytes());
      final seiten = bild.height / bild.width;
      bild.dispose();
      if (!mounted) return;
      await _oeffne(KaffeesatzLesenScreen(
        TassenLesung(
          id: '${DateTime.now().microsecondsSinceEpoch}',
          am: DateTime.now(),
          art: _art,
          foto: p.path,
          seiten: seiten,
          tasse: const Tasse(.5, .5, .4, 0),
          marken: const [],
        ),
        start: _kaffee ? KaffeesatzSchritt.tasse : KaffeesatzSchritt.marken,
        neu: true,
      ));
    } catch (e) {
      debugPrint('Kaffeesatz: $e');
      if (mounted) _sag('Das Foto ging nicht auf. ${wbErrorText(e)}');
    } finally {
      _holt = false;
    }
  }

  Future<void> _loesche(TassenLesung l) async {
    final ja = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Deutung löschen?'),
        content: const Text('Foto und Deutung sind dann weg.'),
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
    await TassenBuch.loesche(l.id);
    if (!kIsWeb && l.foto.isNotEmpty) {
      try {
        await File(l.foto).delete();
      } catch (_) {
        // Already gone.
      }
    }
    await _lade();
  }

  @override
  Widget build(BuildContext context) {
    final alle = _alle;
    final schritte = _schritte[_art]!;
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: 'Kaffeesatz und Wachs lesen',
        children: [
          LayoutBuilder(
            builder: (context, c) => ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: WBRemotePicture(
                'pages:energie/kaffeesatz/${_kaffee ? 'kopf' : 'wachs'}.webp',
                width: c.maxWidth,
                height: c.maxWidth * .62,
                fit: BoxFit.cover,
                fallback: SizedBox(
                  width: c.maxWidth,
                  height: c.maxWidth * .62,
                  child: const ColoredBox(color: Color(0xFF15161A)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final a in SatzArt.values)
              ChoiceChip(
                label: Text(a.titel),
                selected: _art == a,
                onSelected: (_) => setState(() => _art = a),
              ),
          ]),
          WissenTitel(_kaffee ? 'So liest du die Tasse' : 'So gießt du Wachs'),
          for (var i = 0; i < schritte.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(
                    width: 26,
                    child: Text('${i + 1}.',
                        style: geburtText.copyWith(color: geburtAkzent))),
                Expanded(child: Text(schritte[i], style: geburtText)),
              ]),
            ),
          if (!_kaffee)
            const OffenHinweis(
                'Lass die Kerze nie allein und Kinder nur mit einem '
                'Erwachsenen gießen.'),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: geburtAkzent,
              foregroundColor: const Color(0xFF16121C),
              minimumSize: const Size.fromHeight(50),
            ),
            onPressed: () => _foto(ImageSource.camera),
            icon: const Icon(Icons.camera_alt),
            label: const Text('Foto machen'),
          ),
          TextButton.icon(
            style: TextButton.styleFrom(
                foregroundColor: geburtAkzent, minimumSize: const Size(48, 48)),
            onPressed: () => _foto(ImageSource.gallery),
            icon: const Icon(Icons.photo_library),
            label: const Text('Foto auswählen'),
          ),
          const WissenTitel('Deine Deutungen'),
          if (_fehler)
            WissenFehler('Deine Deutungen ließen sich gerade nicht öffnen.',
                onRetry: _lade)
          else if (alle == null)
            const WissenLaden('Wird geöffnet …')
          else if (alle.isEmpty)
            const Text(
                'Noch ist hier keine. Mach ein Foto, dann führt dich die App '
                'Schritt für Schritt.',
                style: geburtText)
          else
            for (final l in alle) _zeile(l),
          const WissenTitel('Formen und Bedeutung'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.menu_book_rounded, color: geburtAkzent),
            title: Text('${tassenFormen.length} Formen nachschlagen',
                style: geburtText),
            trailing:
                const Icon(Icons.chevron_right_rounded, color: Colors.white54),
            onTap: () => _oeffne(const KaffeesatzLexikonScreen()),
          ),
          if (_kaffee) ..._herkunftKaffee() else ..._herkunftWachs(),
          const SizedBox(height: 10),
          const OffenHinweis(
              'Deine Fotos und Deutungen bleiben auf diesem Handy. Nur wenn du '
              'die KI mitschauen lässt, geht das eine Foto an sie.'),
        ],
      ),
    );
  }

  List<Widget> _herkunftKaffee() => [
        const WissenTitel('Wo etwas liegt, zählt mit'),
        const Text(
            'Ein altes englisches Buch erklärt es so: Am Rand liegt, was bald '
            'kommt. An der Seite liegt, was noch Zeit hat, und am Boden die '
            'ferne Zukunft. Der Henkel steht für dich und dein Zuhause. Klare '
            'Zeichen, die für sich stehen, zählen mehr als undeutliche.',
            style: geburtText),
        const SizedBox(height: 8),
        const Text(
            'In der Türkei gibt es andere Regeln. Dort steht oft die untere '
            'Hälfte für das, was war, und die obere für das, was kommt.',
            style: geburtText),
        const WissenTitel('Woher der Brauch kommt'),
        const Text(
            'Kaffeesatz wird seit dem Ende des 17. Jahrhunderts gelesen. Als '
            'Erster wird Thomas Tamponelli aus Florenz genannt. In Schweden '
            'wurde später Ulrica Arfvidsson damit bekannt. Dass es '
            'funktioniert, hat nie jemand zeigen können.',
            style: geburtText),
        const SizedBox(height: 8),
        for (final q in tassenQuellen.entries) QuelleLink(q.key, q.value),
      ];

  List<Widget> _herkunftWachs() => [
        const WissenTitel('Warum kein Blei mehr'),
        const AktenBildKarte(WBWorld.energie, _bleiBild),
        const Text(
            'Früher goss man an Silvester Blei. Das ist seit 2018 verboten, '
            'weil Blei giftig ist, besonders für Kinder. Alte Sets gehören zum '
            'Sondermüll. Wachs ist ein guter Ersatz, die Reste dürfen in den '
            'Restmüll.',
            style: geburtText),
        const SizedBox(height: 8),
        const Text(
            'Für die Figuren gibt es keine feste Liste. Ein Herz steht '
            'meistens für Liebe, Blumen für neue Freundschaft. Hier nutzt du '
            'dieselben Bedeutungen wie bei der Tasse.',
            style: geburtText),
        const SizedBox(height: 8),
        for (final q in wachsQuellen.entries) QuelleLink(q.key, q.value),
      ];

  Widget _zeile(TassenLesung l) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: WBPanel(
          world: WBWorld.energie,
          onTap: () => _oeffne(
              KaffeesatzLesenScreen(l, start: KaffeesatzSchritt.deutung)),
          child: Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox.square(
                dimension: 64,
                child: l.foto.isEmpty
                    ? const ColoredBox(color: Color(0xFF15161A))
                    : localFileImage(l.foto,
                        errorWidget:
                            const ColoredBox(color: Color(0xFF15161A))),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(datumLang(l.am),
                      style: geburtText.copyWith(fontWeight: FontWeight.w600)),
                  Text(
                      l.marken.isEmpty
                          ? l.art.titel
                          : l.marken.map((m) => m.form.name).join(', '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: geburtKlein),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Deutung löschen',
              onPressed: () => _loesche(l),
              icon: const Icon(Icons.delete_outline_rounded,
                  color: Colors.white70),
            ),
          ]),
        ),
      );
}
