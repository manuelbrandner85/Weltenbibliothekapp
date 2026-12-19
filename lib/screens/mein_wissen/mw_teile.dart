// Small shared pieces of "Mein Wissen": card, section title, world colour,
// a calm error line and a delete question.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/mein_wissen/wissens_profil.dart' show kWeltNamen;

const mwGold = Color(0xFFEBBE3A);
const mwKarte = Color(0xFF15161A);
const mwLinie = Color(0x26FFFFFF);
const mwGrau = TextStyle(color: Colors.white70, fontSize: 14, height: 1.4);
const mwText = TextStyle(color: Colors.white, fontSize: 15, height: 1.45);

/// The colour of a world, as on its start page.
Color weltFarbe(String welt) => switch (welt) {
      'materie' => const Color(0xFF6395FF),
      'energie' => const Color(0xFFBB85FF),
      'vorhang' => const Color(0xFFFFDE66),
      'ursprung' => const Color(0xFF24FFCB),
      _ => Colors.white70,
    };

String weltTitel(String welt) => kWeltNamen[welt] ?? '';

class MwKarte extends StatelessWidget {
  const MwKarte({super.key, required this.child, this.onTap, this.rand});

  final Widget child;
  final VoidCallback? onTap;
  final Color? rand;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: SizedBox(
          width: double.infinity,
          child: Material(
            color: mwKarte,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: rand ?? mwLinie),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(padding: const EdgeInsets.all(14), child: child),
            ),
          ),
        ),
      );
}

class MwTitel extends StatelessWidget {
  const MwTitel(this.text, {super.key, this.unter});
  final String text;
  final String? unter;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(text,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600)),
            ),
            if (unter != null) ...[
              const SizedBox(height: 4),
              Text(unter!, style: mwGrau),
            ],
          ],
        ),
      );
}

/// Small coloured world label.
class MwWelt extends StatelessWidget {
  const MwWelt(this.welt, {super.key});
  final String welt;

  @override
  Widget build(BuildContext context) {
    final name = weltTitel(welt);
    if (name.isEmpty) return const SizedBox.shrink();
    final c = weltFarbe(welt);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.6)),
      ),
      child: Text(name, style: TextStyle(color: c, fontSize: 12)),
    );
  }
}

class MwHinweis extends StatelessWidget {
  const MwHinweis(this.text,
      {super.key, this.icon = Icons.info_outline_rounded});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white54, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: mwGrau)),
          ],
        ),
      );
}

class MwKnopf extends StatelessWidget {
  const MwKnopf(this.text,
      {super.key, required this.onPressed, this.icon, this.busy = false});
  final String text;
  final IconData? icon;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: mwGold,
          side: const BorderSide(color: Color(0xFF6B5A33)),
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        onPressed: busy ? null : onPressed,
        icon: Icon(icon ?? Icons.chevron_right_rounded, size: 18),
        label: Text(busy ? 'Einen Moment …' : text,
            style: const TextStyle(fontSize: 15)),
      );
}

/// "Really delete?" with a clear yes and no. True when confirmed.
Future<bool> mwFrageLoeschen(BuildContext context, String frage,
    {String ja = 'Löschen'}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      backgroundColor: const Color(0xFF1B1C21),
      content: Text(frage, style: mwText),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Abbrechen')),
        TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(ja, style: const TextStyle(color: Color(0xFFFF8A80)))),
      ],
    ),
  );
  return r == true;
}

void mwMeldung(BuildContext context, String text) =>
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(text)));

String mwDatum(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
