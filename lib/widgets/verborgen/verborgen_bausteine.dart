// Parts the pages on hidden knowledge share.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/verborgen/verborgen_modell.dart';
import '../wb/wb_panel.dart';
import '../welten/wissen_bausteine.dart';

const verborgenGold = Color(0xFFEBBE3A);
const verborgenText = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const verborgenSub =
    TextStyle(color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4);
const verborgenName =
    TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600);

void verborgenGeh(BuildContext context, Widget screen) =>
    Navigator.push<void>(context, MaterialPageRoute(builder: (_) => screen));

/// Row of a list: name, one sentence and what a tap does.
class VerborgenZeile extends StatelessWidget {
  const VerborgenZeile({
    super.key,
    required this.titel,
    required this.satz,
    required this.onTap,
    this.draussen = false,
  });

  final String titel;
  final String satz;
  final VoidCallback onTap;

  /// Opens outside the app.
  final bool draussen;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0x1FFFFFFF))),
            ),
            child: Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titel, style: verborgenName),
                    const SizedBox(height: 3),
                    Text(satz, style: verborgenSub),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                  draussen
                      ? Icons.open_in_new_rounded
                      : Icons.chevron_right_rounded,
                  size: 19,
                  color: Colors.white54),
            ]),
          ),
        ),
      );
}

/// A row that opens the thing itself.
class VerborgenZielZeile extends StatelessWidget {
  const VerborgenZielZeile(this.ziel, {super.key});
  final VerborgenZiel ziel;

  @override
  Widget build(BuildContext context) => VerborgenZeile(
        titel: ziel.name,
        satz: ziel.satz,
        draussen: true,
        onTap: () => oeffneQuelle(context, ziel.url),
      );
}

/// One of the two sides of a story.
class VerborgenSeite extends StatelessWidget {
  const VerborgenSeite(this.titel, this.text, {super.key});
  final String titel;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: WBPanel(
          world: WBWorld.materie,
          child: SizedBox(
            width: double.infinity,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titel,
                  style: verborgenName.copyWith(color: verborgenGold)),
              const SizedBox(height: 8),
              Text(text, style: verborgenText),
            ]),
          ),
        ),
      );
}
