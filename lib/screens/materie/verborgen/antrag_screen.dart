// A request for files: find the body, fill in, open the form of FragDenStaat
// with everything in place. Sending stays with the user.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/frag_den_staat.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';

class AntragScreen extends StatefulWidget {
  const AntragScreen({super.key, this.dienst = const FragDenStaat()});
  final FragDenStaat dienst;

  @override
  State<AntragScreen> createState() => _AntragScreenState();
}

class _AntragScreenState extends State<AntragScreen> {
  final _wort = TextEditingController();
  List<Behoerde>? _liste;
  bool _laedt = false;
  bool _fehler = false;
  int _lauf = 0;

  @override
  void dispose() {
    _wort.dispose();
    super.dispose();
  }

  Future<void> _suche() async {
    final w = _wort.text.trim();
    if (w.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final lauf = ++_lauf;
    setState(() {
      _laedt = true;
      _fehler = false;
      _liste = null;
    });
    try {
      final l = await widget.dienst.suche(w);
      if (!mounted || lauf != _lauf) return;
      setState(() {
        _liste = l;
        _laedt = false;
      });
    } catch (_) {
      if (!mounted || lauf != _lauf) return;
      setState(() {
        _laedt = false;
        _fehler = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final liste = _liste;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Akten freibekommen',
      children: [
        const Text(
            'Jeder darf Behörden nach Akten fragen. Such die Behörde, den '
            'Antrag bereiten wir vor. Abschicken musst du ihn selbst auf '
            'FragDenStaat.',
            style: verborgenText),
        const SizedBox(height: 14),
        TextField(
          controller: _wort,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => unawaited(_suche()),
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: antragFeld('Behörde, Ministerium oder Stadt').copyWith(
            suffixIcon: IconButton(
              tooltip: 'Behörde suchen',
              icon: const Icon(Icons.search_rounded,
                  size: 19, color: verborgenGold),
              onPressed: () => unawaited(_suche()),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (_laedt) const WissenLaden('Behörden werden gesucht'),
        if (_fehler)
          WissenFehler(
              'FragDenStaat antwortet gerade nicht. Versuch es gleich noch '
              'einmal.',
              onRetry: () => unawaited(_suche())),
        if (liste != null && liste.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
                'Keine Behörde mit diesem Namen gefunden. Versuch ein '
                'kürzeres Wort.',
                style: verborgenText),
          ),
        if (liste != null)
          for (final b in liste)
            VerborgenZeile(
              titel: b.name,
              satz: [
                if (b.ebene.isNotEmpty) b.ebene,
                if (b.anfragen == 1)
                  'eine Anfrage bisher'
                else if (b.anfragen > 1)
                  '${b.anfragen} Anfragen bisher',
              ].join(', '),
              onTap: () => verborgenGeh(context, AntragSchreibenScreen(b)),
            ),
      ],
    );
  }
}

InputDecoration antragFeld(String hinweis) => InputDecoration(
      hintText: hinweis,
      hintStyle: const TextStyle(color: Colors.white60, fontSize: 16),
      filled: true,
      fillColor: const Color(0xFF15161A),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );

class AntragSchreibenScreen extends StatefulWidget {
  const AntragSchreibenScreen(this.behoerde, {super.key});
  final Behoerde behoerde;

  @override
  State<AntragSchreibenScreen> createState() => _AntragSchreibenScreenState();
}

class _AntragSchreibenScreenState extends State<AntragSchreibenScreen> {
  late final _betreff = TextEditingController(text: antragsVorlagen[0].betreff);
  late final _text = TextEditingController(text: antragsVorlagen[0].text);
  int _vorlage = 0;

  @override
  void dispose() {
    _betreff.dispose();
    _text.dispose();
    super.dispose();
  }

  void _nimm(int i) {
    setState(() => _vorlage = i);
    _betreff.text = antragsVorlagen[i].betreff;
    _text.text = antragsVorlagen[i].text;
  }

  Future<void> _oeffnen() async {
    final betreff = _betreff.text.trim();
    final text = _text.text.trim();
    String? fehlt;
    if (betreff.isEmpty || text.isEmpty) {
      fehlt = 'Betreff und Text dürfen nicht leer sein.';
    } else if ('$betreff$text'.contains('…')) {
      fehlt = 'Ersetze erst die Pünktchen durch das, was du suchst.';
    }
    if (fehlt != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(fehlt)));
      return;
    }
    await oeffneQuelle(
        context, '${FragDenStaat.antrag(widget.behoerde, betreff, text)}');
  }

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.materie,
        title: 'Dein Antrag',
        children: [
          Text('An: ${widget.behoerde.name}', style: verborgenName),
          if (widget.behoerde.hinweis.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(widget.behoerde.hinweis, style: verborgenSub),
          ],
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final (i, v) in antragsVorlagen.indexed)
              ChoiceChip(
                label: Text(v.name),
                selected: i == _vorlage,
                onSelected: (_) => _nimm(i),
              ),
          ]),
          const SizedBox(height: 12),
          TextField(
            controller: _betreff,
            maxLength: 200,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: antragFeld('Betreff'),
          ),
          TextField(
            controller: _text,
            minLines: 5,
            maxLines: 12,
            maxLength: 1500,
            style:
                const TextStyle(color: Colors.white, fontSize: 16, height: 1.4),
            decoration: antragFeld('Was möchtest du haben?'),
          ),
          const SizedBox(height: 8),
          const Text(
              'Anrede und Rechtsgrundlage ergänzt FragDenStaat. Die Anfrage '
              'kann dort öffentlich sichtbar sein. Schreib deshalb nichts '
              'Privates hinein.',
              style: verborgenSub),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () => unawaited(_oeffnen()),
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            child: const Text('Auf FragDenStaat öffnen'),
          ),
        ],
      );
}
