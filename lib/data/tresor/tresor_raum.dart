// Rows of the Epstein room: timeline, flights, money, trials and messages.

/// The parts of the room in the order they are shown.
const tresorRaumTeile = <String, String>{
  'zeit': 'Zeitleiste',
  'flug': 'Flüge',
  'geld': 'Geld',
  'prozess': 'Prozesse',
  'mail': 'E-Mails',
};

/// Files of this section are on the shelves of the Epstein room.
const tresorEpsteinRubrik = 'Epstein-Akten';

/// One message of a conversation, in German and as it was written.
class TresorRaumBrief {
  const TresorRaumBrief(this.wer, this.wann, this.deutsch, this.original);
  final String wer;
  final String wann;
  final String deutsch;
  final String original;
}

class TresorRaumZeile {
  const TresorRaumZeile({
    required this.id,
    required this.teil,
    required this.titel,
    required this.text,
    required this.wann,
    required this.quelleTitel,
    required this.quelleUrl,
    this.lat,
    this.lng,
    this.ziele = const [],
    this.von = '',
    this.nach = '',
    this.millionen = 0,
    this.ergebnis = '',
    this.briefe = const [],
    this.beleg = 'belegt',
  });

  final String id;
  final String teil;
  final String titel;
  final String text;
  final String wann;
  final String quelleTitel;
  final String quelleUrl;

  /// Flights: where it is and the places it was connected with.
  final double? lat;
  final double? lng;
  final List<String> ziele;

  /// Money: who paid whom, in millions of dollars.
  final String von;
  final String nach;
  final double millionen;

  /// Trials: how it ended.
  final String ergebnis;

  final List<TresorRaumBrief> briefe;
  final String beleg;

  factory TresorRaumZeile.aus(Map r) {
    final d = r['data'] is Map ? r['data'] as Map : const {};
    final ziele = d['ziele'];
    final teile = d['teile'];
    return TresorRaumZeile(
      id: '${r['id']}',
      teil: '${r['part']}',
      titel: '${r['title']}',
      text: '${r['body'] ?? ''}',
      wann: '${r['date_text'] ?? ''}',
      quelleTitel: '${r['source_title'] ?? ''}',
      quelleUrl: '${r['source_url'] ?? ''}',
      lat: (d['lat'] as num?)?.toDouble(),
      lng: (d['lng'] as num?)?.toDouble(),
      ziele: ziele is List ? [for (final z in ziele) 'epstein-flug-$z'] : [],
      von: '${d['von'] ?? ''}',
      nach: '${d['nach'] ?? ''}',
      millionen: (d['mio'] as num?)?.toDouble() ?? 0,
      ergebnis: '${d['ergebnis'] ?? ''}',
      briefe: [
        if (teile is List)
          for (final t in teile.whereType<Map>())
            TresorRaumBrief(
                '${t['wer']}', '${t['wann']}', '${t['de']}', '${t['en']}'),
      ],
      beleg: '${d['beleg'] ?? 'belegt'}',
    );
  }
}

/// "30,7 Mio. $" or, below one million, "850.000 $".
String tresorBetrag(double millionen) {
  if (millionen < 1) {
    return '${(millionen * 1000).round()}.000 \$';
  }
  final ganz = millionen == millionen.roundToDouble();
  final zahl = millionen.toStringAsFixed(ganz ? 0 : 1).replaceFirst('.', ',');
  return '$zahl Mio. \$';
}
