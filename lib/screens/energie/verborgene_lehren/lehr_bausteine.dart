// Shared pieces of the pages below "Verborgene Lehren".

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/lehre/lehre_katalog.dart';
import '../../../data/verborgene_lehren/modell.dart';
import '../../../services/original_werk.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../shared/lehre_screens.dart';
import '../../shared/original/original_leser_screen.dart';
import '../../ursprung/grosse_fragen_screen.dart';
import '../../wissen/artikel_verweise.dart';

const lehrText = TextStyle(color: Colors.white70, fontSize: 15, height: 1.45);
const lehrSoft = TextStyle(color: Colors.white54, fontSize: 14, height: 1.4);
const lehrOriginal = TextStyle(color: Colors.white, fontSize: 17, height: 1.5);
const lehrGold = Color(0xFFEBBE3A);

/// Opens a page of this app: 'frage:', 'lehre:' or anything that
/// [oeffneArtikelVerweis] knows.
Future<void> oeffneLehrZiel(BuildContext context, String ziel) async {
  final cut = ziel.indexOf(':');
  final id = ziel.substring(cut + 1);
  Widget? page;
  switch (ziel.substring(0, cut)) {
    case 'frage':
      final f = grosseFrage(id);
      if (f != null) page = GrosseFrageScreen(frage: f);
    case 'lehre':
      for (final l in alleLehren) {
        if (l.id == id) page = LehreScreen(world: WBWorld.energie, lehre: l);
      }
    default:
      return oeffneArtikelVerweis(context, ziel);
  }
  final target = page;
  if (target == null) return;
  await Navigator.push<void>(
      context, MaterialPageRoute(builder: (_) => target));
}

/// Opens the scan at the right page.
class OriginalKnopf extends StatelessWidget {
  const OriginalKnopf(this.werk,
      {super.key, this.text = 'Die alte Seite ansehen'});

  OriginalKnopf.fund(Fund fund,
      {super.key,
      String satz = '',
      this.text = 'Die alte Seite ansehen'})
      : werk = fund.werk(satz: satz);

  final OriginalWerk werk;
  final String text;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: lehrGold,
            minimumSize: const Size(48, 48),
            padding: EdgeInsets.zero,
            alignment: Alignment.centerLeft,
          ),
          onPressed: () => oeffneOriginal(context, WBWorld.energie, werk),
          icon: const Icon(Icons.menu_book_rounded, size: 19),
          label: Text(text, style: const TextStyle(fontSize: 15)),
        ),
      );
}

/// A panel with a small golden line above the text.
class LehrKasten extends StatelessWidget {
  const LehrKasten({
    super.key,
    required this.titel,
    required this.text,
    this.unten,
  });

  final String titel;
  final String text;
  final Widget? unten;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: WBPanel(
          world: WBWorld.energie,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(titel,
                  style: const TextStyle(color: lehrGold, fontSize: 14)),
              const SizedBox(height: 6),
              Text(text, style: lehrText),
              if (unten != null) unten!,
            ],
          ),
        ),
      );
}

/// Big button in the colour of the world.
class LehrKnopf extends StatelessWidget {
  const LehrKnopf(this.text, {super.key, required this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: context.wb.palette(WBWorld.energie).primary,
          foregroundColor: const Color(0xFF16121C),
          disabledBackgroundColor: const Color(0xFF3A3144),
          disabledForegroundColor: Colors.white70,
          minimumSize: const Size(0, 52),
        ),
        onPressed: onTap,
        child: Text(text, textAlign: TextAlign.center),
      );
}

/// Way to another page of the app.
class LehrWeg extends StatelessWidget {
  const LehrWeg(this.text, this.ziel, {super.key});

  final String text;
  final String ziel;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: () => oeffneLehrZiel(context, ziel),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(children: [
              Expanded(
                child: Text(text,
                    style: const TextStyle(color: Colors.white, fontSize: 15)),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ]),
          ),
        ),
      );
}
