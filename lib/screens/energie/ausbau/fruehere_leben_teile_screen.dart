// Small parts shared by the pages about earlier lives, spirit guides, bedtime
// stories, lucid dreams, the inner child and signs.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/akten_modell.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/wb/wb_bild_kachel.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/welten/wissen_bausteine.dart';

const _tinte = Color(0xFF16121C);

/// Large photo at the top of a page, from the page server.
class KopfFoto extends StatelessWidget {
  const KopfFoto(this.datei, this.text, {super.key, this.verhaeltnis = 1.6});

  /// Path below pages_extra/.
  final String datei;

  /// What it shows, for the screen reader.
  final String text;
  final double verhaeltnis;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, c) => WBBildKachel(
          datei,
          breite: c.maxWidth,
          hoehe: c.maxWidth / verhaeltnis,
          radius: 16,
          label: text,
          fallback: const SizedBox.expand(
              child: ColoredBox(color: Color(0xFF15161A))),
        ),
      );
}

/// Panel over the full width with some distance to the next one.
class TeilKarte extends StatelessWidget {
  const TeilKarte({super.key, required this.children, this.onTap});
  final List<Widget> children;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: WBPanel(
          world: WBWorld.energie,
          onTap: onTap,
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      );
}

const teilTitel = TextStyle(
    color: Colors.white,
    fontSize: 17,
    height: 1.35,
    fontWeight: FontWeight.w600);
const teilMarke =
    TextStyle(color: geburtAkzent, fontSize: 14, fontWeight: FontWeight.w600);

final teilKnopf = FilledButton.styleFrom(
  backgroundColor: geburtAkzent,
  foregroundColor: _tinte,
  minimumSize: const Size(0, 48),
);

final teilLeise = TextButton.styleFrom(
  foregroundColor: geburtAkzent,
  minimumSize: const Size(48, 48),
);

final teilRahmen = OutlinedButton.styleFrom(
  foregroundColor: Colors.white,
  side: const BorderSide(color: Colors.white24),
  minimumSize: const Size(0, 52),
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  alignment: Alignment.centerLeft,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
);

InputDecoration teilFeld(String label, {String? hint}) => InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white54),
      hintMaxLines: 3,
      alignLabelWithHint: true,
      counterText: '',
      filled: true,
      fillColor: const Color(0xFF15161A),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );

/// Row that leads to another page, with a small photo if there is one.
class TeilZeile extends StatelessWidget {
  const TeilZeile({
    super.key,
    required this.titel,
    required this.text,
    required this.onTap,
    this.bild,
    this.icon = Icons.article_outlined,
  });

  final String titel;
  final String text;
  final VoidCallback onTap;
  final String? bild;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final leer = Icon(icon, color: Colors.white38, size: 24);
    final foto = bild;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              if (foto != null)
                WBBildKachel(foto,
                    breite: 72, hoehe: 72, radius: 12, fallback: leer)
              else
                SizedBox(width: 40, child: leer),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titel, style: teilTitel),
                    const SizedBox(height: 2),
                    Text(text, style: geburtKlein),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ],
          ),
        ),
      ),
    );
  }
}

/// Heading, text and the pages it rests on.
class TeilAbschnitt extends StatelessWidget {
  const TeilAbschnitt(this.titel, this.text,
      {super.key, this.quellen = const []});
  final String titel;
  final String text;
  final List<AktenQuelle> quellen;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WissenTitel(titel),
          Text(text, style: geburtText),
          if (quellen.isNotEmpty) const SizedBox(height: 6),
          for (final q in quellen) QuelleLink(q.name, q.url),
        ],
      );
}

/// Asks before something is lost.
Future<bool> frageLoeschen(
        BuildContext context, String titel, String text) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(titel),
        content: Text(text),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Behalten')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Löschen')),
        ],
      ),
    ) ??
    false;

void sagKurz(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

const nichtGespeichert =
    'Das Speichern hat nicht geklappt. Bitte versuch es noch einmal.';

/// Opens a page of this feature.
Future<T?> oeffneTeil<T>(BuildContext context, Widget seite) =>
    Navigator.push<T>(context, MaterialPageRoute(builder: (_) => seite));
