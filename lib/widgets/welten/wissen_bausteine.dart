// Small parts for knowledge from open sources: source link,
// loading and error with a way out.

import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

const _gold = Color(0xFFEBBE3A);

/// Pages open on top of the app, one step back leads out again. Files for
/// other programs (PDF) and video or chat links go to their own app.
LaunchMode quellenModus(Uri uri) {
  const own = ['youtube.com', 'youtu.be', 't.me', 'play.google.com'];
  final host = uri.host.toLowerCase();
  final apart = own.any((h) => host == h || host.endsWith('.$h'));
  return apart || uri.path.toLowerCase().endsWith('.pdf')
      ? LaunchMode.externalApplication
      : LaunchMode.inAppBrowserView;
}

Future<void> oeffneQuelle(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  var ok = false;
  if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
    try {
      ok = await launchUrl(uri, mode: quellenModus(uri));
      if (!ok) {
        ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      ok = false;
    }
  }
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Die Quelle ließ sich nicht öffnen. Bitte versuch es '
            'später noch einmal.')));
  }
}

/// Opens a book at the Internet Archive inside the app. Protected books are
/// borrowed there for an hour or two weeks; the reader signs in himself.
class AusleiheKnopf extends StatelessWidget {
  const AusleiheKnopf(this.archivId, {super.key});
  final String archivId;

  String get url => 'https://archive.org/details/$archivId';

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      OutlinedButton.icon(
        onPressed: () => oeffneQuelle(context, url),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white38),
        ),
        icon: const Icon(Icons.menu_book_rounded, size: 20),
        label: const Text('Ganzes Buch beim Internet Archive lesen',
            textAlign: TextAlign.center),
      ),
      const Padding(
        padding: EdgeInsets.only(top: 6),
        child: Text(
            'Öffnet sich in der App. Ist das Buch gesperrt, leihst du es dort '
            'mit einem kostenlosen Konto aus. Anmelden musst du dich selbst.',
            style: TextStyle(color: Colors.white60, fontSize: 13)),
      ),
    ]);
  }
}

/// "Quelle: Wikipedia" that opens the page.
class QuelleLink extends StatelessWidget {
  const QuelleLink(this.name, this.url, {super.key, this.lizenz = ''});
  final String name;
  final String url;
  final String lizenz;

  @override
  Widget build(BuildContext context) {
    final label = lizenz.isEmpty ? name : '$name · $lizenz';
    return InkWell(
      onTap: url.isEmpty ? null : () => oeffneQuelle(context, url),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          const Icon(Icons.link, size: 16, color: Colors.white54),
          const SizedBox(width: 6),
          Expanded(
            child: Text('Quelle: $label',
                style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 14,
                    decoration: TextDecoration.underline,
                    decorationColor: Colors.white24)),
          ),
        ]),
      ),
    );
  }
}

/// What went wrong and a button to try again.
class WissenFehler extends StatelessWidget {
  const WissenFehler(this.message, {super.key, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(message,
            style: const TextStyle(
                color: Colors.white70, fontSize: 16, height: 1.4)),
        if (onRetry != null) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Noch einmal'),
          ),
        ],
      ]),
    );
  }
}

class WissenLaden extends StatelessWidget {
  const WissenLaden(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Row(children: [
          const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: 12),
          Expanded(
              child: Text(text,
                  style: const TextStyle(color: Colors.white60, fontSize: 15))),
        ]),
      );
}

/// Heading inside a page.
class WissenTitel extends StatelessWidget {
  const WissenTitel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 8),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w600)),
      );
}

/// One point of a line through time: year, text and source.
class ZeitPunktZeile extends StatelessWidget {
  const ZeitPunktZeile({
    super.key,
    required this.label,
    required this.text,
    required this.quelle,
    required this.url,
    this.accent = _gold,
    this.last = false,
  });
  final String label;
  final String text;
  final String quelle;
  final String url;
  final Color accent;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 22,
          child: Column(children: [
            const SizedBox(height: 6),
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
            ),
            if (!last)
              Expanded(
                child: Container(
                    width: 1.5, color: accent.withValues(alpha: 0.35)),
              ),
          ]),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        color: accent,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(text,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 15, height: 1.45)),
                QuelleLink(quelle, url),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}
