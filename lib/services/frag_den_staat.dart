/// Finds public bodies at FragDenStaat and prepares a request there. Sending
/// happens on FragDenStaat by the user.
library;

import 'dart:convert';

import 'package:http/http.dart' as http;

class Behoerde {
  const Behoerde({
    required this.name,
    required this.kuerzel,
    required this.ebene,
    required this.anfragen,
    required this.hinweis,
  });

  final String name;

  /// Name of the body in addresses.
  final String kuerzel;

  /// Federation or state, for example "Bund".
  final String ebene;
  final int anfragen;

  /// What FragDenStaat says about requests to this body.
  final String hinweis;

  static final _slug = RegExp(r'^[a-z0-9-]+$');

  static Behoerde? aus(Object? e) {
    if (e is! Map) return null;
    final name = '${e['name'] ?? ''}'.trim();
    final slug = '${e['slug'] ?? ''}';
    if (name.isEmpty || !_slug.hasMatch(slug)) return null;
    final ort = e['jurisdiction'];
    return Behoerde(
      name: name,
      kuerzel: slug,
      ebene: ort is Map ? '${ort['name'] ?? ''}' : '',
      anfragen: int.tryParse('${e['number_of_requests']}') ?? 0,
      hinweis: '${e['request_note'] ?? ''}'.trim(),
    );
  }
}

class FragDenStaat {
  const FragDenStaat({this.client});
  final http.Client? client;

  Future<List<Behoerde>> suche(String wort) async {
    final uri = Uri.https('fragdenstaat.de', '/api/v1/publicbody/search/',
        {'q': wort, 'limit': '20'});
    final r = await (client?.get(uri) ?? http.get(uri))
        .timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) {
      throw http.ClientException('status ${r.statusCode}', uri);
    }
    final j = jsonDecode(utf8.decode(r.bodyBytes));
    final liste = j is Map ? j['objects'] : null;
    if (liste is! List) throw http.ClientException('unexpected answer', uri);
    return [
      for (final e in liste)
        if (Behoerde.aus(e) case final b?) b,
    ];
  }

  /// The form of FragDenStaat with everything filled in.
  static Uri antrag(Behoerde b, String betreff, String text) => Uri(
        scheme: 'https',
        host: 'fragdenstaat.de',
        path: '/anfrage-stellen/an/${b.kuerzel}/',
        // Spaces as %20: a plus sign would be read differently by some forms.
        query: 'subject=${Uri.encodeComponent(betreff.trim())}'
            '&body=${Uri.encodeComponent(text.trim())}',
      );
}

class AntragsVorlage {
  const AntragsVorlage(this.name, this.betreff, this.text);
  final String name;
  final String betreff;
  final String text;
}

/// FragDenStaat adds greeting and legal grounds itself.
const antragsVorlagen = <AntragsVorlage>[
  AntragsVorlage(
      'Ein bestimmtes Dokument',
      'Gutachten zu …',
      'Bitte senden Sie mir das Gutachten zu … vom …. Falls es geschwärzt '
          'werden muss, nennen Sie mir bitte für jede Stelle den Grund.'),
  AntragsVorlage(
      'Schriftverkehr',
      'Schriftverkehr zu …',
      'Bitte senden Sie mir den Schriftverkehr Ihres Hauses zu … aus der Zeit '
          'von … bis …, mit E-Mails, Vermerken und Protokollen.'),
  AntragsVorlage(
      'Verträge und Kosten',
      'Verträge mit …',
      'Bitte senden Sie mir die Verträge Ihres Hauses mit … seit … und eine '
          'Aufstellung der gezahlten Beträge.'),
  AntragsVorlage(
      'Alte Akten',
      'Akten zu …',
      'Bitte teilen Sie mir mit, welche Akten zu … bei Ihnen liegen und '
          'welche schon an ein Archiv abgegeben wurden. Bitte nennen Sie '
          'Aktenzeichen und Laufzeit.'),
];
