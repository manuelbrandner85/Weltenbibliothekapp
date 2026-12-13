// Small shared pieces of "Tiefer graben": a source line with link, cards and
// section titles.

import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

const rtGold = Color(0xFFEBBE3A);
const rtLine = Color(0xFF6B5A33);
const rtCard = Color(0xFF15161A);
const rtGrey = TextStyle(color: Colors.white70, fontSize: 14, height: 1.4);
const rtBody = TextStyle(color: Colors.white, fontSize: 15, height: 1.45);

Future<void> rtOpen(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.isScheme('https') && !uri.isScheme('http')) return;
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    // Nothing to open; the link stays visible as text.
  }
}

/// "Quelle: name ↗" — tapping opens the link outside the app.
class RtSourceLine extends StatelessWidget {
  const RtSourceLine(this.name, this.url,
      {super.key, this.extra = ''});

  final String name;
  final String url;
  final String extra;

  @override
  Widget build(BuildContext context) {
    final label = [name, extra].where((s) => s.isNotEmpty).join(' · ');
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: url.isEmpty ? null : () => rtOpen(url),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Flexible(
                      child: PlainText(
                        label.isEmpty ? 'Quelle' : label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: url.isEmpty ? Colors.white60 : Colors.white70,
                          fontSize: 13,
                          decoration:
                              url.isEmpty ? null : TextDecoration.underline,
                        ),
                      ),
                    ),
                    if (url.isNotEmpty) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.open_in_new,
                          size: 13, color: Colors.white54),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Section heading with an icon.
class RtHeading extends StatelessWidget {
  const RtHeading(this.icon, this.title, {super.key, this.sub = ''});

  final IconData icon;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 26, bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: rtGold, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            if (sub.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(sub, style: rtGrey),
            ],
          ],
        ),
      );
}

/// Quiet card for one entry.
class RtCardBox extends StatelessWidget {
  const RtCardBox({super.key, required this.child, this.highlight = false});

  final Widget child;
  final bool highlight;

  // A Material, not a coloured box: list tiles and ink inside draw on it.
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: SizedBox(
          width: double.infinity,
          child: Material(
            color: rtCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: highlight ? rtLine : Colors.white12),
            ),
            clipBehavior: Clip.antiAlias,
            child: Padding(padding: const EdgeInsets.all(14), child: child),
          ),
        ),
      );
}

/// Grey button used for "load this part".
class RtLoadButton extends StatelessWidget {
  const RtLoadButton(
      {super.key,
      required this.label,
      required this.busy,
      required this.onPressed});

  final String label;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: rtGold,
          side: const BorderSide(color: rtLine),
          minimumSize: const Size.fromHeight(48),
        ),
        onPressed: busy ? null : onPressed,
        child: Text(busy ? 'Einen Moment …' : label,
            style: const TextStyle(fontSize: 15)),
      );
}
