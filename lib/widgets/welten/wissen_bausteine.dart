// Small parts for knowledge from open sources: proof level, source link,
// loading and error with a way out.

import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/welten_wissen_service.dart';

const _gold = Color(0xFFC9A84C);

String belegWort(Beleg b) => switch (b) {
      Beleg.belegt => 'belegt',
      Beleg.berichtet => 'berichtet',
      Beleg.umstritten => 'umstritten',
      Beleg.offen => 'offen',
    };

String belegErklaerung(Beleg b) => switch (b) {
      Beleg.belegt => 'Durch Funde, Urkunden oder Messungen gesichert.',
      Beleg.berichtet => 'So steht es in einer Quelle. Selbst prüfen lohnt.',
      Beleg.umstritten => 'Fachleute sind sich darüber nicht einig.',
      Beleg.offen => 'Erschlossen oder ungeklärt, ohne sicheren Beleg.',
    };

/// Proof level as a small quiet label.
class BelegKurz extends StatelessWidget {
  const BelegKurz(this.beleg, {super.key});
  final Beleg beleg;

  @override
  Widget build(BuildContext context) {
    final strong = beleg == Beleg.belegt;
    final icon = switch (beleg) {
      Beleg.belegt => Icons.verified_outlined,
      Beleg.berichtet => Icons.article_outlined,
      Beleg.umstritten => Icons.help_outline,
      Beleg.offen => Icons.explore_outlined,
    };
    return Tooltip(
      message: belegErklaerung(beleg),
      child: Semantics(
        label: 'Beleg: ${belegWort(beleg)}',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: strong ? _gold : Colors.white.withValues(alpha: 0.25)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 14, color: strong ? _gold : Colors.white60),
            const SizedBox(width: 4),
            Text(belegWort(beleg),
                style: TextStyle(
                    color: strong ? _gold : Colors.white70, fontSize: 13)),
          ]),
        ),
      ),
    );
  }
}

Future<void> oeffneQuelle(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  var ok = false;
  if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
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

/// One point of a line through time: year, text, proof and source.
class ZeitPunktZeile extends StatelessWidget {
  const ZeitPunktZeile({
    super.key,
    required this.label,
    required this.text,
    required this.quelle,
    required this.url,
    required this.beleg,
    this.accent = _gold,
    this.last = false,
  });
  final String label;
  final String text;
  final String quelle;
  final String url;
  final Beleg beleg;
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
                Row(children: [
                  Expanded(
                    child: Text(label,
                        style: TextStyle(
                            color: accent,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                  ),
                  BelegKurz(beleg),
                ]),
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
