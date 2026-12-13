// Source list below a lesson: numbered links that open in the browser.

import 'dart:convert';

import '../wb/wb_material.dart';
import '../welten/wissen_bausteine.dart';

class LektionsQuelle {
  const LektionsQuelle(this.titel, this.url);

  final String titel;
  final Uri url;
}

/// Reads `sources` of a lesson: [{title, url}] as list or as JSON text.
List<LektionsQuelle> leseQuellen(Object? roh) {
  var liste = roh;
  if (liste is String) {
    try {
      liste = jsonDecode(liste);
    } on FormatException {
      return const [];
    }
  }
  if (liste is! List) return const [];
  final quellen = <LektionsQuelle>[];
  for (final e in liste.whereType<Map<dynamic, dynamic>>()) {
    final url = Uri.tryParse('${e['url'] ?? ''}'.trim());
    if (url == null || url.scheme != 'https' || url.host.isEmpty) continue;
    final titel = '${e['title'] ?? ''}'.trim();
    quellen.add(LektionsQuelle(titel.isEmpty ? url.host : titel, url));
  }
  return quellen;
}

class LektionQuellen extends StatelessWidget {
  const LektionQuellen(this.roh, {super.key, required this.farbe});

  /// Field `sources` of the lesson.
  final Object? roh;
  final Color farbe;

  @override
  Widget build(BuildContext context) {
    final quellen = leseQuellen(roh);
    if (quellen.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          'Quellen',
          style: TextStyle(
            color: farbe,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        for (final q in quellen)
          Semantics(
            link: true,
            child: InkWell(
              onTap: () => oeffneQuelle(context, '${q.url}'),
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Icon(Icons.open_in_new, size: 18, color: farbe),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        q.titel,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
